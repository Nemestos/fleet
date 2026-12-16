# fleet

Declarative configuration for my machines (macOS for now) with Nix, nix-darwin and home-manager,
organized with the **dendritic pattern**.

## Layout

```
flake.nix                 inputs + `import-tree ./modules`, nothing else
modules/
  meta/meta.nix           declares `flake.meta`, the values shared by all modules, typed
  meta/owner.nix          who owns the fleet (username, uid, name, email), defined once
  features/               one feature per file, publishing modules per class
  hosts/macbook.nix       the MacBook: imports the features it wants
  flake/                  flake-parts setup, formatting, git hooks, devShell
```

Every file under `modules/` is a flake-parts module loaded by import-tree.
Paths containing `/_` are ignored.

## How it works

A **feature** publishes a module for each class it touches, with flake-parts' `flake.modules`:

```nix
# modules/features/firefox.nix
{
  flake.modules.darwin.firefox.homebrew.casks = [ "firefox" ];        # system side: the app
  flake.modules.homeManager.firefox.programs.firefox.policies = …;    # user side: the policies
}
```

A **host** lists the features it wants by name; each one brings its `darwin` module and its
`homeManager` module (wired into home-manager), whichever it has. An unknown name fails the build.
A host holds nothing else but its identity (hostname, platform, state versions): even a single
cask is a feature.

```nix
# modules/hosts/macbook.nix
features = [ "base" "nix" "owner" "security" "home-manager" … "firefox" ];
```

Shared values (the owner) live in the flake-parts config and are read by closure
(`config.flake.meta.owner`), not passed through `specialArgs`.

### SOLID, the Nix way

- **S**: one feature per file; a feature holds everything about its concern, across classes.
- **O**: adding a feature never modifies another one; a host opts in with one name.
- **L**: a feature works on any host of its class.
- **I**: modules are published per class (`darwin`, `homeManager`), so each evaluation only gets what it uses.
- **D**: features depend on upstream options (nix-darwin, home-manager): stable interfaces, never another feature's code.
  Custom options are only added for real shared abstractions. A feature that only works with another
  one asserts it (`assertions`), rather than doing nothing silently.

## Packages

Never a package of ours: an existing, maintained one, configured through its module when there is
one. No source is preferred; take the one that keeps the tool current, cached and configurable:

- **nixpkgs** (`environment.systemPackages`, `home.packages`, or a nix-darwin/home-manager module),
  pinned by `flake.lock` and cached by cache.nixos.org (the `nix-lookup` skill checks). Example: the
  1Password CLI via `programs._1password`.
- **A maintained flake with a binary cache**, as an input: coding agents and their tools from
  [llm-agents.nix](https://github.com/numtide/llm-agents.nix) (Claude Code, `omp`, `ccstatusline`),
  updated daily where nixpkgs lags, its cache declared in `features/nix.nix`. Its nixpkgs is not
  made to follow ours, or the cache misses. A home-manager module still configures the tool:
  `programs.claude-code.package` takes the flake's package.
- **Homebrew casks** for apps nixpkgs does not package well on macOS (`homebrew.casks`), and for
  apps that update themselves: a store copy cannot, and once one has, macOS forbids the activation
  to overwrite it (1Password). Homebrew itself comes from nix-homebrew. Anything not declared is
  uninstalled (`cleanup = "uninstall"`; `zap` would also delete app data).

Unfree packages are allowed by name: `nixpkgs.config.allowUnfreePackages`. The weekly lock update
brings new versions. A tool none of these has goes upstream (nixpkgs, or the project's flake), not
here.

An app's settings, in this order:

1. its home-manager or nix-darwin module (`programs.<name>.settings`);
2. a file in the store (`home.file`, `xdg.configFile`), when the app only reads it;
3. the app's own way of loading settings from elsewhere (an overlay file, a variable or a flag,
   set by a wrapper, as `features/omp.nix` does), when it rewrites its own file;
4. last, an activation script that merges into the app's file, with the reason in the commit.

## Secrets

None in the repo: SSH keys stay in 1Password, whose agent serves them and signs commits. Public data
(host keys, the owner's public key) is declared in Nix. sops-nix comes with the first host that cannot
unlock 1Password (a NixOS server).

## Tooling

| Command | What it does |
|---|---|
| `nix develop` / direnv | installs the pre-commit hook, provides `treefmt` |
| `nix fmt` | treefmt: **nixfmt**, **deadnix**, **statix**, **nixf-diagnose**, **actionlint**, **typos** |
| `git commit` | the hook runs the same treefmt, plus **zizmor** (workflow security) and **flake-checker** |
| `nix flake check` | builds the host, runs the tests, checks formatting and lints |

CI runs `nix flake check` on Linux on every change (lints and tests only evaluate). Manual runs and
the weekly `flake.lock` update also build the host on Apple Silicon; routine changes rely on the
local `nh darwin build`. Superseded runs are cancelled. Actions are pinned to a commit; Dependabot
bumps them (after a 7-day cooldown).

## Tests

Written first (TDD: AGENTS.md), next to the code they test, and run by `nix flake check`:

| Level | Where | What it checks |
|---|---|---|
| unit | `flake.tests.<feature>` in the feature's file ([nix-unit](https://github.com/nix-community/nix-unit)) | a feature's helpers, pure functions of the file's own `let` |
| integration | `hosts/macbook-tests.nix` (nix-unit) | the host's evaluated configuration: what features add up to, nothing built |
| end to end | `fleet.checks.<feature>-<what>` (`features/verify.nix`), run by `fleet-verify` | the machine after an activation: what evaluation cannot see |

`nix run --inputs-from . nixpkgs#nix-unit -- --flake .#tests.systems.aarch64-darwin` runs the
nix-unit tests alone, one line per test.

The E2E workflow (`.github/workflows/e2e.yml`, on demand: `gh workflow run e2e.yml`) activates
the configuration on a fresh macOS runner, for the runner's user instead of the owner, then runs
`fleet-verify`.

Coding agents: [AGENTS.md](AGENTS.md) (commands, gotchas, conventions), read by every agent, and
`.agents/`, for any agent too: the skills (`.agents/skills/`, the [Agent Skills](https://agentskills.io)
format: `activate`, `new-feature`, `nix-check` runs the checks and the build, `nix-lookup` reads the
pinned sources). Each agent adapts them, never the reverse; on the machine, `features/coding-agents.nix`
declares what any agent provides (the command `wsc`, `wtab` and `wsplit` open), and each agent's
feature fills it in.

To use another agent, write its feature (`features/<agent>.nix`) and list it in the host, in
place of `claude-code` or beside it:

- install it and set `fleet.codingAgent.command` with `mkDefault`: the worktree shortcuts open it.
  With two agents, the host sets the option to the one it prefers;
- AGENTS.md and `.agents/skills/` need nothing if it reads them, as OpenCode, Oh My Pi and pi
  do; otherwise link the skills from its own directory, as `.claude/skills/` does;
- if it has subagents, add one per skill that keeps long output out of the session (`nix-check`,
  `nix-lookup`) in its own directory, each loading the skill of its name (see `.claude/agents/`);
  add nixd as its language server if it does not detect nixd on its own.

Claude Code, the agent in use: [CLAUDE.md](CLAUDE.md) adds its specifics to AGENTS.md; `.claude/`
links the skills and turns `nix-check` and `nix-lookup` into
subagents that keep long output out of the session. User-wide (`features/claude-code.nix`):
`Explore` on Haiku; plugins: `nixd-lsp` (Nix diagnostics after each edit, go-to-definition), and
from Anthropic's marketplace, pinned by `flake.lock`, `claude-md-management` (`/revise-claude-md`,
a CLAUDE.md audit), `hookify` (`/hookify`: a correction becomes an enforced rule) and
`pr-review-toolkit` (review agents, `comment-analyzer` included); and none of the claude.ai
account's connectors, skills or plugins, which every session would otherwise load. The two files
Claude reads at every session have a size budget, tested (`modules/flake/agents.nix`).

[Oh My Pi](https://omp.sh) (`omp`), beside it (`features/omp.nix`; from llm-agents.nix): it reads AGENTS.md
and the skills as they are; `.omp/agents/` turns `nix-check` and `nix-lookup` into its subagents;
nixd is its Nix language server (`~/.omp/agent/lsp.json`). Its settings, a file in the
store that the `omp` wrapper loads above `~/.omp/agent/config.yml` (`PI_CONFIG_FILES`), so
`/settings` cannot change them: the gruvbox theme, Nerd Font icons, the GitHub tool, no update
check (Nix provides it), and the model of each role, from OpenCode Go: Kimi K3.1 Pro leads and
plans, DeepSeek V4.1 Flash does the subtasks, the small jobs and the `nix-check` and
`nix-lookup` subagents, DeepSeek V4 Pro advises; subagents think at most `high`, and no
prediction of the next message; the context compacts at 200k tokens, and DeepSeek V4 Pro takes
over when Kimi fails. The host keeps Claude Code for the worktree shortcuts. Started in the main
checkout, `omp` moves itself into a worktree of its own (`.omp/config.yml`; `~/.omp/wt`, branch
`wt/<date>`), so its status line shows the task's branch, and removes it on exit
(`.omp/rules/worktree.md` tells it how to merge from there).

## Usage

1. Install Nix with the Determinate installer (it manages Nix: `nix.enable = false` in `features/nix.nix`).
   Homebrew is installed by the configuration (nix-homebrew, pinned by `flake.lock`).
2. Put the repo in `~/dev/fleet` (`NH_FLAKE`, used by the shortcuts below, points there).
3. Fill in `modules/meta/owner.nix` (your macOS account is the output of `whoami`, its uid of `id -u`).
4. Lock, format, commit and activate (the first run uses nix-darwin from the registry, not the locked input):

```sh
nix flake lock && nix fmt
git add -A && git commit -m "init"
sudo nix run nix-darwin -- switch --flake .#macbook
```

Afterwards, the fish shortcuts (`features/nix.nix`) run [nh](https://github.com/nix-community/nh), which
builds, shows the package diff, then activates with sudo (the host is picked from the hostname):

| Shortcut | What it does |
|---|---|
| `rebuild` | apply main as it is (`fleet-switch`: `nh darwin switch`, refused unless `~/dev/fleet` is clean on main), then `fleet-verify` |
| `fleet-verify` | check the machine against what the features promise (apps installed, settings written, agents loaded) |
| `rebuild-pull` | `git pull`, then `rebuild`: after merging the weekly `flake.lock` pull request |
| `upgrade` | `git pull`, update every input, apply, commit `flake.lock`, `brew upgrade --cask` |
| `nix-clean` | delete old generations (keeps 5 and the last 14 days), then garbage-collect the store; a launchd daemon also runs it every Sunday at 3:15 |
| `nix-upgrade` | upgrade Determinate Nix itself |

`rebuild`, `nix-clean` and `nix-upgrade` are abbreviations: they expand into the real command before running.
Updates normally arrive through the weekly pull request (CI builds it first); `upgrade` is for when you want
them now. Push afterwards, and the next weekly pull request starts from your lock.

The auto-hiding Dock pins Ghostty, Zed, Firefox, Claude, 1Password and Stremio, in that order.

After the first activation:

- 1Password: sign in, then Settings → Developer → **Use the SSH agent**.
  Put the output of `SSH_AUTH_SOCK=~/.1password/agent.sock ssh-add -L` (plain `ssh-add` asks
  macOS's empty agent) in `sshPublicKey` (`modules/meta/owner.nix`) and rebuild: commits are
  then signed by 1Password (`op-ssh-sign`). These settings live in 1Password's UI and in macOS's
  privacy settings, which Nix cannot declare:
  - Developer: **Integrate with 1Password CLI**; SSH key approval **once for all applications**,
    valid **until 1Password quits**, so a commit does not ask for Touch ID each time.
  - Security: a longer auto-lock delay: a locked 1Password asks for Touch ID even with a valid
    approval.
  - System Settings → Privacy & Security → Files & Folders → Ghostty (and each terminal or editor
    running `op`): **Data shared by 1Password**, or `op` finds no account
    (`op account list --debug`: `settings.json: operation not permitted`).
- Firefox: check `about:policies` lists the extensions.
- Claude Code: run `claude` once to sign in.
- Oh My Pi: run `omp`, then `/login` to sign in to OpenCode Go. In the OpenCode Console, set the
  workspace's privacy so DeepSeek models are allowed (region Global, or training allowed).
- Capso (screenshots) starts at login (a launchd agent); leave its own **Launch at login** off.
  Allow **Screen Recording** at the first capture. Its shortcuts come from
  the configuration (macOS's own are turned off): ⌘⇧4 area, ⌘⇧3 full screen, ⌘⇧5 all-in-one
  (window, scrolling, recording…), ⌘⇧2 OCR, ⌘⇧1 area to clipboard, ⌘⇧6 history.
- CodexBar (Claude limits in the menu bar) starts at login (a launchd agent); leave its own
  **Launch at login** off. Claude uses Claude Code's sign-in; `codexbar usage --provider claude`
  prints the same.
- Ghostty: the left Option key is Alt (word moves, shell shortcuts); the right one types what the
  layout puts behind Option, such as `~` (Option+N).

## Worktrees

One task per git worktree, each with its own coding agent, Claude Code for now (`features/worktrees.nix`):

| Shortcut | What it does |
|---|---|
| `wtab BRANCH [PROMPT…]` | worktree (and branch if new) in a new Ghostty tab, the agent started there |
| `wsplit BRANCH [PROMPT…]` | the same in a split to the right |
| `wsc BRANCH -- PROMPT` | the same in the current tab (`wt switch --create -x <agent>`) |
| `wl` / `wr` / `wm` | `wt list` (🤖 working, 💬 waiting) / `wt remove` / `wt merge` |
| `ghostty-tab [--split] DIR [CMD]` | the Ghostty helper behind `wtab`, for any directory and command |

[Worktrunk](https://worktrunk.dev) also creates Claude Code's own worktrees (`claude -w`).
Ghostty asks once to allow automation. Claude Code's status line is
[ccstatusline](https://github.com/sirmalloc/ccstatusline) (`features/claude-statusline.nix`), with
Nerd Font icons (Hack Nerd Font, `features/fonts.nix`): folder, branch, model, effort, context
used, then the 5-hour and weekly limits with the time to their reset.

Changes are made in worktrees, and the machine is applied from main only. An activation replaces
the whole configuration: one made from a branch would revert what the others applied (and uninstall
their casks). In a worktree, `nh darwin build .` builds and shows the package diff; `wm` checks the
flake and merges into main; `rebuild` then applies main. The main checkout (`~/dev/fleet`) stays
clean on main, or `rebuild` refuses.

## Extending

- **A feature**: a file in `modules/features/` publishing `flake.modules.<class>.<name>`, then its name in the host
  (Claude Code: the `new-feature` skill).
- **A host**: a file in `modules/hosts/` with its feature list, its own module and its `darwinConfigurations` entry.
- **Linux (NixOS)**: add `x86_64-linux` to `systems`, publish `flake.modules.nixos.*`, build with `nixpkgs.lib.nixosSystem`.
