def clean: tostring | gsub("[[:cntrl:]]+"; " ");
def shorten($length): clean | if length > $length then .[:$length - 1] + "…" else . end;
def short_name: split("__") | last;
def blocks($kind): .message.content | if type == "array" then .[] | select(.type? == $kind) else empty end;

def is_prompt:
  .type == "user"
  and (.isMeta or .isCompactSummary | not)
  and .origin.kind != "task-notification"
  and ([blocks("tool_result")] | length == 0);

def notice:
  if .type == "queue-operation" and .operation == "enqueue" then .content
  elif .type == "attachment" and .attachment.type == "queued_command" then .attachment.prompt
  elif .type == "user" and .origin.kind == "task-notification" then .message.content
  else empty end
  | strings
  | capture("<task-id>(?<id>[^<]+)</task-id>").id;

def target:
  .description // .file_path // .pattern // .query // .skill // .url // ""
  | tostring
  | if startswith("/") then split("/") | last else . end;

def elapsed:
  (now - (sub("\\.[0-9]+Z$"; "Z") | fromdateiso8601)) / 60
  | floor
  | if . >= 60 then "\(. / 60 | floor)h \(. % 60)m" else "\(.)m" end;

def start($call; $timestamp):
  if $call.name == "Agent" or $call.name == "Task" then
    .agents[$call.id] = { description: $call.input.description, $timestamp }
  elif $call.name == "TaskStop" then
    .agents |= with_entries(select(.value.id != $call.input.task_id))
  elif $call.name == "TodoWrite" then
    .todos = ($call.input.todos // [] | map({ content, status }))
  elif $call.name == "TaskCreate" then
    .todos += [{ content: $call.input.subject, status: "pending" }]
  elif $call.name == "TaskUpdate" then
    (try ($call.input.taskId | tonumber - 1) catch -1) as $index
    | if $index >= 0 and $index < (.todos | length) then
        .todos[$index] |= {
          content: ($call.input.subject // .content),
          status: ($call.input.status // .status)
        }
      else . end
  elif $call.name | IN("TaskList", "TaskGet", "Yield") then .
  else
    .running[$call.id] = { name: ($call.name | short_name), target: ($call.input | target) }
  end;

def finish($id; $result):
  if .running[$id] then
    .done[.running[$id].name] += 1 | del(.running[$id])
  elif .agents[$id] then
    if $result.isAsync? then .agents[$id].id = $result.agentId else del(.agents[$id]) end
  else . end;

reduce (inputs | fromjson? | select(.isSidechain != true)) as $entry (
  { running: {}, done: {}, agents: {}, todos: [] };
  if $entry | is_prompt then .running = {} | .done = {} else . end
  | reduce ($entry | select(.type == "assistant") | blocks("tool_use")) as $call (.; start($call; $entry.timestamp))
  | reduce ($entry | select(.type == "user") | blocks("tool_result")) as $result (.;
      finish($result.tool_use_id; $entry.toolUseResult | objects // {}))
  | reduce ($entry | notice) as $id (.; .agents |= with_entries(select(.value.id != $id)))
)
| (.todos | map(select(.status != "deleted"))) as $todos
| ($todos | map(select(.status == "completed")) | length) as $completed
| (.running | [.[]] | last // empty | .name + (if .target == "" then "" else ": " + .target end) | shorten(50)) // "",
  (.done | to_entries | sort_by(-.value) | .[:4] | map("\(.key) ×\(.value)") | join(", ") | clean),
  (.agents | [.[]] | .[-3:] | map("\(.description // "agent" | shorten(40)) (\(.timestamp | elapsed))") | join(", ")),
  (if $completed == ($todos | length) then ""
   else "\($completed)/\($todos | length) "
     + (first($todos[] | select(.status == "in_progress")) // first($todos[] | select(.status == "pending")) | .content | shorten(50))
   end)
