{
  den.aspects.claude-code.status-line.homeManager =
    {
      config,
      lib,
      pkgs,
      ...
    }:
    let
      inherit (config.lib.stylix) colors;

      foreground =
        base: "38;2;${colors."${base}-rgb-r"};${colors."${base}-rgb-g"};${colors."${base}-rgb-b"}";

      statusLine = pkgs.writeShellApplication {
        name = "claude-status-line";
        runtimeInputs = [
          pkgs.git
          pkgs.jq
        ];
        text = ''
          paint() { printf '\e[%sm%s\e[0m' "$1" "$2"; }

          level_color() {
            if (($1 >= 80)); then
              echo '${foreground "base08"}'
            elif (($1 >= 60)); then
              echo '${foreground "base0A"}'
            else
              echo '${foreground "base0B"}'
            fi
          }

          bar() {
            local filled=$((($1 + 5) / 10)) cells="" i
            for ((i = 0; i < 10; i++)); do
              if ((i < filled)); then cells+="█"; else cells+="░"; fi
            done
            echo "$cells"
          }

          time_until() {
            local minutes=$((($1 - EPOCHSECONDS) / 60))
            if ((minutes < 0)); then minutes=0; fi
            if ((minutes >= 1440)); then
              echo "$((minutes / 1440))d $((minutes % 1440 / 60))h"
            elif ((minutes >= 60)); then
              echo "$((minutes / 60))h $((minutes % 60))m"
            else
              echo "''${minutes}m"
            fi
          }

          quota() {
            local emoji=$1 used=$2 resets_at=$3
            if [[ -z $used ]]; then return; fi
            line+="  $emoji $(paint "$(level_color "$used")" "$used%")"
            if [[ -n $resets_at ]]; then
              line+=" $(paint '${foreground "base04"}' "($(time_until "$resets_at"))")"
            fi
          }

          mapfile -t fields < <(jq -r '
            [
              .workspace.current_dir // .cwd // "",
              .model.display_name // "Claude",
              .effort.level // "",
              (.context_window.used_percentage // 0 | floor),
              (.rate_limits.five_hour.used_percentage | if . == null then "" else floor end),
              (.rate_limits.five_hour.resets_at | if . == null then "" else floor end),
              (.rate_limits.seven_day.used_percentage | if . == null then "" else floor end),
              (.rate_limits.seven_day.resets_at | if . == null then "" else floor end),
              .transcript_path // ""
            ] | .[] | tostring | gsub("[[:cntrl:]]"; "")
          ')
          directory=''${fields[0]}
          model=''${fields[1]}
          effort=''${fields[2]}
          context=''${fields[3]}

          line="📁 $(paint '${foreground "base06"}' "''${directory##*/}")"

          if git_status=$(git --no-optional-locks -C "$directory" status --porcelain=v2 --branch 2>/dev/null); then
            branch="" ahead=0 behind=0 changes=0
            while read -r marker key value rest; do
              case "$marker $key" in
                "# branch.head") branch=$value ;;
                "# branch.ab") ahead=''${value#+} behind=''${rest#-} ;;
                "# "*) ;;
                *) changes=$((changes + 1)) ;;
              esac
            done <<<"$git_status"
            line+="  🌿 $(paint '${foreground "base0B"}' "$branch")"
            if ((changes > 0)); then line+=" 📝 $(paint '${foreground "base0A"}' "$changes")"; fi
            if ((ahead > 0)); then line+=" 🚀 $(paint '${foreground "base0C"}' "$ahead")"; fi
            if ((behind > 0)); then line+=" 📥 $(paint '${foreground "base09"}' "$behind")"; fi
          fi

          line+="  🤖 $(paint '${foreground "base0D"}' "$model")"
          if [[ -n $effort ]]; then line+="  💭 $(paint '${foreground "base0E"}' "$effort")"; fi
          echo "$line"

          line="🧠 $(paint "$(level_color "$context")" "$(bar "$context") $context%")"
          quota ⏳ "''${fields[4]}" "''${fields[5]}"
          quota 📅 "''${fields[6]}" "''${fields[7]}"
          echo "$line"

          transcript=''${fields[8]}
          if [[ ! -r $transcript ]]; then exit; fi
          mapfile -t activity < <(jq --null-input --raw-input --raw-output --from-file ${./activity.jq} "$transcript")
          running_tool=''${activity[0]:-}
          finished_tools=''${activity[1]:-}
          agents=''${activity[2]:-}
          todos=''${activity[3]:-}

          line=""
          if [[ -n $running_tool ]]; then line+="🔧 $(paint '${foreground "base0A"}' "$running_tool")  "; fi
          if [[ -n $finished_tools ]]; then line+="✅ $(paint '${foreground "base04"}' "$finished_tools")"; fi
          if [[ -n $line ]]; then echo "$line"; fi

          line=""
          if [[ -n $agents ]]; then line+="🐝 $(paint '${foreground "base0E"}' "$agents")  "; fi
          if [[ -n $todos ]]; then line+="📌 $(paint '${foreground "base0C"}' "$todos")"; fi
          if [[ -n $line ]]; then echo "$line"; fi
        '';
      };
    in
    {
      programs.claude-code.settings.statusLine = {
        type = "command";
        command = lib.getExe statusLine;
      };
    };
}
