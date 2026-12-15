---
name: nix-lookup
description: Look up Nix options (name, type, default) and package versions in fleet's pinned inputs (nixpkgs, home-manager, nix-darwin, treefmt-nix, git-hooks), never from memory, or read a value of the MacBook's evaluated configuration. Use before writing or changing an option.
---

# Look it up in the pinned sources

Answer from fleet's inputs at the versions in `flake.lock`, and change nothing. Run from the
worktree given, else the current directory.

- An input's source: `nix flake archive --json | jq -r '.inputs["<input>"].path'`. Then
  home-manager: `modules/programs/<name>.nix` or `modules/programs/<name>/`; nix-darwin:
  `modules/`; treefmt-nix: `programs/`; git-hooks: `modules/hooks.nix`.
- A package's version: `nix eval --raw --inputs-from . nixpkgs#<attr>.version`.
- Whether it is cached, or Nix would build it here:
  `nix path-info --store https://cache.nixos.org "$(nix eval --raw --inputs-from . nixpkgs#<attr>.outPath)"`
  (fails if absent).
- A tool's flags: `nix run --inputs-from . nixpkgs#<attr> -- --help`.
- A value on the MacBook: `nix eval .#darwinConfigurations.macbook.config.<option>`; home-manager:
  `nix eval .#darwinConfigurations.macbook.config.home-manager.users.<user>.<option>`, where
  `<user>` is `nix eval --raw .#meta.owner.username`.

Report briefly: the option's full path, type, default and example, with the store `path:line`
where it is declared; or the version and whether it is cached; or the value. If the option does not exist, say so and give
the closest names you found.
