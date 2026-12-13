# fleet

Declarative configuration for my machines (macOS for now) with Nix, nix-darwin and home-manager,
organized with the **dendritic pattern**.

## Layout

```
flake.nix                 inputs + `import-tree ./modules`, nothing else
modules/
  meta/meta.nix           declares `flake.meta`, the values shared by all modules
  meta/owner.nix          who owns the fleet (username, uid, name, email), defined once
  features/               one feature per file, publishing modules per class
  hosts/macbook.nix       the MacBook: imports the features it wants
  flake/                  flake-parts setup, formatting, git hooks, devShell
```

Every file under `modules/` is a flake-parts module loaded by import-tree.
Paths containing `/_` are ignored.

## How it works

A **feature** publishes modules for each class it touches, with flake-parts' `flake.modules`:

```nix
# modules/features/firefox.nix
{
  flake.modules.darwin.firefox = {                # system side: the app
    homebrew = { enable = true; casks = [ "firefox" ]; };
    home-manager.sharedModules = [ <homeManager.firefox> ];
  };
  flake.modules.homeManager.firefox = {           # user side: the policies
    programs.firefox.policies = …;
  };
}
```

A **host** imports the features it wants and builds the system:

```nix
# modules/hosts/macbook.nix
flake.darwinConfigurations.macbook = inputs.nix-darwin.lib.darwinSystem {
  modules = with config.flake.modules.darwin; [ base nix owner security home-manager … macbook ];
};
```

Shared values (the owner) live in the flake-parts config and are read by closure
(`config.flake.meta.owner`), not passed through `specialArgs`.

### SOLID, the Nix way

- **S**: one feature per file; a feature holds everything about its concern, across classes.
- **O**: adding a feature never modifies another one; a host opts in with one line.
- **L**: a feature works on any host of its class.
- **I**: modules are published per class (`darwin`, `homeManager`), so each evaluation only gets what it uses.
- **D**: features depend on upstream options (nix-darwin, home-manager): stable interfaces, never another feature's code.
  Custom options are only added for real shared abstractions.

## Packages

1. **nixpkgs first** (`environment.systemPackages`, `home.packages`, or a nix-darwin/home-manager module),
   pinned by `flake.lock`. Example: 1Password via `programs._1password-gui` and `programs._1password`.
2. **Homebrew casks** only for apps nixpkgs does not package well on macOS (`homebrew.casks`).
   Anything not declared is uninstalled (`cleanup = "uninstall"`; `zap` would also delete app data).
3. **Unfree packages** are allowed by name: `nixpkgs.config.allowUnfreePackages`.

## Tooling

| Command | What it does |
|---|---|
| `nix develop` / direnv | installs the pre-commit hook, provides `nixd` (language server) |
| `nix fmt` | treefmt: **nixfmt**, **deadnix**, **statix** |
| `git commit` | the hook runs the same treefmt configuration |
| `nix flake check` | builds the host and checks formatting and lints |

CI runs `nix flake check` on an Apple Silicon runner.

## Usage

1. Install Nix with the Determinate installer (it manages Nix: `nix.enable = false` in `features/nix.nix`), then Homebrew.
2. Put the repo in `~/dev/fleet` (the `rebuild` abbreviation points there).
3. Fill in `modules/meta/owner.nix` (your macOS account is the output of `whoami`, its uid of `id -u`).
4. Lock, format, commit and activate (the first run uses nix-darwin from the registry, not the locked input):

```sh
nix flake lock && nix fmt
git add -A && git commit -m "init"
sudo nix run nix-darwin -- switch --flake .#macbook
```

Afterwards: `rebuild` in fish (`sudo darwin-rebuild switch --flake ~/dev/fleet`; the host is picked from
the hostname).

After the first activation:

- 1Password: sign in, then Settings → Developer → **Use the SSH agent**.
- Firefox: check `about:policies` lists the extensions.
- Claude Code: run `claude` once to sign in.

## Extending

- **A feature**: a file in `modules/features/` publishing `flake.modules.<class>.<name>`, then one line in the host.
- **A host**: a file in `modules/hosts/` with its own module and `darwinConfigurations` entry.
- **Linux (NixOS)**: add `x86_64-linux` to `systems`, publish `flake.modules.nixos.*`, build with `nixpkgs.lib.nixosSystem`.
