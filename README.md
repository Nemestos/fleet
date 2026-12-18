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
Since everything else lives in features (the rule: AGENTS.md, Conventions), any app or setting is
one name to add or remove. The host keeps its identity (hostname, platform, state versions) and
what only the whole set can decide: with two coding agents, the one it prefers; the assertions
across features (unknown features, casks without Homebrew).

```nix
# modules/hosts/macbook.nix
features = [ "nix" "fleet-switch" "owner" "security" "home-manager" … "firefox" ];
```

Shared values never go through `specialArgs`. The owner's identity is read by closure from the
flake-parts config (`config.flake.meta.owner`); the macOS account, from `system.primaryUser`, which
the `owner` feature sets; llm-agents.nix's packages come in as the `llmAgents` module argument,
which the `nix` feature sets beside their cache.

### SOLID, the Nix way

- **S**: one feature per file; a feature holds everything about its concern, across classes.
- **O**: adding a feature never modifies another one; a host opts in with one name. What several
  features share is an option they read or fill: the look (`fleet.style`, `features/style.nix`), the
  apps opened at login (`fleet.loginApps`, `features/login-apps.nix`).
- **L**: a feature works on any host of its class. Today `homeManager` means home-manager on macOS:
  features call `dscl`, `osascript`, launchd, `/usr/bin/lockf`, `nh darwin`. The class splits when
  a Linux host arrives, not before.
- **I**: modules are published per class (`darwin`, `homeManager`), so each evaluation only gets what it uses.
- **D**: features depend on upstream options (nix-darwin, home-manager): stable interfaces, never another feature's code.
  Custom options are only added for real shared abstractions. A dependency between features is
  explicit, never a silent no-op: an assertion, a shared list each feature fills (AGENTS.md,
  Conventions), or a module argument (`llmAgents`), whose absence fails evaluation.

## Packages

No package of ours (the rule: AGENTS.md, Conventions): one of ours would be ours to update, and
built here, uncached. No source is preferred; take the one that keeps the tool current, cached and
configurable through its module:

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

Static secrets (API keys) are encrypted in `secrets/secrets.yaml` with [sops](https://github.com/getsops/sops):
`sops secrets/secrets.yaml` edits them. sops-nix decrypts them at activation into `/run/secrets`, and
each feature declares the ones it reads (`features/secrets.nix`). One age key per machine does
both (Usage, step 4). SSH keys stay in 1Password, whose agent serves them and signs commits; sign-ins
that refresh themselves (OAuth: Claude Code, `gh`) stay with their app. Public data (host keys, the
owner's public key) is declared in Nix.

## Tooling

| Command | What it does |
|---|---|
| `nix develop` / direnv | installs the pre-commit hook, provides `treefmt` |
| `nix fmt` | treefmt: the formatters and linters of `flake/formatting.nix` |
| `git commit` | the hooks of `flake/git-hooks.nix`: the same treefmt, plus workflow and lock checks |
| `nix flake check` | builds the host, runs the tests, checks formatting and lints |

CI runs `nix flake check` on Linux on every change (lints and tests only evaluate), then evaluates
the host without building it. Manual runs and the weekly `flake.lock` update also build the host on
Apple Silicon; routine changes rely on the local `nh darwin build`. Superseded runs are cancelled. Actions are pinned to a commit; Dependabot
bumps them (after a 7-day cooldown).

## Tests

Next to the code they test, and run by `nix flake check`:

| Level | Where |
|---|---|
| unit | `flake.tests.<feature>` in the feature's file ([nix-unit](https://github.com/nix-community/nix-unit)) |
| integration | `hosts/macbook-tests.nix` (nix-unit), on the host's evaluated configuration |
| script | `checks.<name>-selftest`, beside the script |
| on the machine | `fleet.checks.<feature>-<what>` (`features/verify.nix`), run by `fleet-verify` after an activation |

What each level checks, TDD, and the commands that run them alone: AGENTS.md.

Coding agents: [AGENTS.md](AGENTS.md) (commands, gotchas, conventions), read by every agent, and
`.agents/`, for any agent too: the skills (`.agents/skills/`, the [Agent Skills](https://agentskills.io)
format: `activate`, `new-feature`, `nix-check` runs the checks and the build, `nix-lookup` reads the
pinned sources, `review` audits the architecture against these rules). Each agent adapts them, never the reverse; on the machine, `features/coding-agents.nix`
declares what any agent provides (the command `wsc` and `wtab` open) and the user-wide
skills every agent gets, each one a feature taken from its upstream repository, pinned by
`flake.lock` (`features/socratic-tutor.nix`: "teach me", "quiz me", "drill me"); each agent's
feature fills it in.

To use another agent, write its feature (`features/<agent>.nix`) and list it in the host, in
place of `claude-code` or beside it:

- install it and set `fleet.codingAgent.command` with `mkDefault`: the worktree shortcuts open it.
  With two agents, the host sets the option to the one it prefers;
- AGENTS.md and `.agents/skills/` need nothing if it reads them, as OpenCode, Oh My Pi and pi
  do; otherwise link the skills from its own directory, as `.claude/skills/` does;
- install `fleet.codingAgent.skills` in its user skills directory (`~/.omp/agent/skills/` for omp);
- if it has subagents, add one per skill that keeps long output out of the session (`nix-check`,
  `nix-lookup`) in its own directory, each loading the skill of its name (see `.claude/agents/`);
  add nixd as its language server if it does not detect nixd on its own.

Claude Code, the agent in use: [CLAUDE.md](CLAUDE.md) adds its specifics to AGENTS.md; `.claude/`
links the skills and turns `nix-check` and `nix-lookup` into
subagents that keep long output out of the session; its settings refuse `git add -A` and
`--no-verify`, ask before an edit of themselves or of the CI, and a Stop hook sends Claude back
while formatting or the unit tests fail on a change to a `.nix` file. User-wide
(`features/claude-code.nix`): a CLAUDE.md for every repository, deny rules for the SSH and age keys
and for git's irreversible commands, auto mode told what fleet is, `Explore` on a cheaper model, nixd as a plugin, Anthropic's plugins pinned by `flake.lock` (their commands,
such as `/hookify`, are listed there), and none of the claude.ai account's connectors, skills or
plugins, which every session would otherwise load. The two files
Claude reads at every session have a size budget, tested (`modules/flake/agents.nix`).

[Oh My Pi](https://omp.sh) (`omp`), beside it (`features/omp.nix`; from llm-agents.nix): it reads AGENTS.md
and the skills as they are; `.omp/agents/` turns `nix-check` and `nix-lookup` into its subagents;
nixd is its Nix language server (`~/.omp/agent/lsp.json`). Its settings (theme, the OpenCode Go
model of each role, limits; the reasons beside each) are a file in the store that the `omp` wrapper
loads above `~/.omp/agent/config.yml` (`PI_CONFIG_FILES`), so `/settings` cannot change them; its
subagents pick their model in `.omp/agents/`. The host keeps Claude Code for the worktree shortcuts. Started in the main
checkout, `omp` moves itself into a worktree of its own (`.omp/config.yml`; `~/.omp/wt`, branch
`wt/<date>`), so its status line shows the task's branch, and removes it on exit
(`.omp/rules/worktree.md` tells it how to merge from there).

## Usage

1. Install Nix with the Determinate installer (it manages Nix: its module, imported by `features/nix.nix`, sets `nix.enable = false`).
   Homebrew is installed by the configuration (nix-homebrew, pinned by `flake.lock`).
2. Put the repo in `~/dev/fleet` (`NH_FLAKE`, used by the shortcuts below, points there).
3. Fill in `modules/meta/owner.nix` (your macOS account is the output of `whoami`, its uid of `id -u`).
4. Restore the age key, the 1Password document **fleet sops age key** (web or phone: the app comes
   with the activation), into `~/Library/Application Support/sops/age/keys.txt`: sops-nix decrypts
   the secrets with it.
5. Lock, format, commit and activate (the first run uses nix-darwin from the registry, not the locked input):

```sh
nix flake lock && nix fmt
git add -A && git commit -m "init"
sudo nix run nix-darwin -- switch --flake .#macbook
```

Afterwards, the fish shortcuts (`features/fleet-switch.nix`, `features/nix.nix`) run [nh](https://github.com/nix-community/nh), which
builds, shows the package diff, then activates with sudo (the host is picked from the hostname):

| Shortcut | What it does |
|---|---|
| `rebuild` | apply main as it is (`fleet-switch`: `nh darwin switch`, refused unless `~/dev/fleet` is clean on main), then `fleet-verify` |
| `fleet-verify` | check the machine against what the features promise (apps installed, settings written, agents loaded) |
| `rebuild-pull` | `git pull`, then `rebuild`: after merging the weekly `flake.lock` pull request |
| `nix-clean` | delete old generations (keeps 5 and the last 14 days), then garbage-collect the store; a launchd daemon also runs it every Sunday at 3:15 |
| `nix-upgrade` | upgrade Determinate Nix itself |

`rebuild`, `nix-clean` and `nix-upgrade` are abbreviations: they expand into the real command before running.
Updates arrive through the weekly pull request, which CI checks and builds before main: for them
now, `gh workflow run update-flake-lock.yml`, merge its pull request, then `rebuild-pull`.

The Dock auto-hides (`features/macos-defaults.nix`) and shows the apps their features pin.
The theme and the font are chosen once, `fleet.style` (`features/style.nix`); each app spells them its own way.
Touch ID authorizes `sudo` once per terminal session, until `sudo -k` or a reboot (`features/security.nix`).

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
- Obsidian: sign in, then Settings → Sync: pick the remote vault and its local folder. Under
  **Vault configuration sync**, turn on the active and installed community plugin lists: the
  vault, its settings and plugins come from Sync, not from Nix.
- Claude Code: run `claude` once to sign in. The Claude desktop app, pinned in the Dock, is its own
  feature (`features/claude-desktop.nix`) and signs in apart.
- Oh My Pi: its OpenCode Go key comes from the secrets (`opencode-api-key`); a key stored by
  `/login` would win over it. In the OpenCode Console, set the workspace's privacy so DeepSeek
  models are allowed (region Global, or training allowed).
- OpenCode (`opencode`): no `/connect`, its OpenCode Go key comes from the secrets
  (`opencode-api-key`). Its models, as omp's: `modules/meta/opencode-go.nix`.
- Capso (screenshots) starts at login (`fleet.loginApps`, `features/login-apps.nix`); leave its own **Launch at login** off.
  Allow **Screen Recording** at the first capture. Its shortcuts come from
  the configuration (macOS's own are turned off): ⌘⇧4 area, ⌘⇧3 full screen, ⌘⇧5 all-in-one
  (window, scrolling, recording…), ⌘⇧2 OCR, ⌘⇧1 area to clipboard, ⌘⇧6 history.
- CodexBar (Claude and OpenCode Go limits in the menu bar) starts at login (`fleet.loginApps`);
  leave its own **Launch at login** off. Claude uses Claude Code's sign-in; `codexbar usage
  --provider claude` prints the same. OpenCode Go uses the API key from the secrets
  (`opencode-api-key`); `codexbar usage --provider opencodego` shows the 5-hour, weekly and
  monthly limits.
- Herdr (`features/herdr.nix`), the agents' desktop app, pinned in the Dock: its terminals live in
  herdr-core (`hc`), so closing the window leaves them running. Claude, OpenCode and omp report
  their state themselves. Claude Code drives the others when asked ("with Herdr, have a reviewer
  look at…": `hc run --bg reviewer …`); the roles, `reviewer` and `implementer` on OpenCode, are
  herdr-core templates (`features/opencode.nix`). Make worktrees with `wtab`, not the app's New
  worktree, which skips worktrunk's hooks (the devShell). Its look follows `fleet.style`, with
  Ghostty's colors; a theme picked in the app wins over it.
- Ghostty: the left Option key is Alt (word moves, shell shortcuts); the right one types what the
  layout puts behind Option, such as `~` (Option+N).

## Worktrees

One task per git worktree, each with its own coding agent, Claude Code for now (`features/worktrees.nix`),
in the Herdr app (open):

| Shortcut | What it does |
|---|---|
| `wtab BRANCH [PROMPT…]` | worktree (and branch if new) in a new Herdr tab, the agent started there |
| `wsc BRANCH -- PROMPT` | the same in the current tab (`wt switch --create -x <agent>`) |
| `wl` / `wr` / `wm` | `wt list` (🤖 working, 💬 waiting) / `wt remove` / `wt merge` |

[Worktrunk](https://worktrunk.dev) also creates Claude Code's own worktrees (`claude -w`).
Claude Code's status line is
[ccstatusline](https://github.com/sirmalloc/ccstatusline) (`features/claude-statusline.nix`, which
lists its segments), with Nerd Font icons (`features/style.nix`), the limits with their reset.

Changes are made in worktrees, and the machine is applied from main only. An activation replaces
the whole configuration: one made from a branch would revert what the others applied (and uninstall
their casks). In a worktree, `nh darwin build .` builds and shows the package diff; `wm` checks the
flake and merges into main; `rebuild` then applies main.

## Extending

- **A feature**: a file in `modules/features/` publishing `flake.modules.<class>.<name>`, then its name in the host
  (Claude Code: the `new-feature` skill).
- **A host**: a file in `modules/hosts/` with its feature list, its own module and its `darwinConfigurations` entry.
- **Linux (NixOS)**: `x86_64-linux` is already in `systems` (CI's checks); publish `flake.modules.nixos.*`,
  split the macOS-only part out of `homeManager` (SOLID, L), build with `nixpkgs.lib.nixosSystem`.
