# Fleet

My machines, configured with Nix, [Den](https://den.denful.dev) and flake-parts. There are two:

- `macbook`: an Apple Silicon Mac with nix-darwin and Home Manager.
- `tower`: a desktop PC (Ryzen 7 5700X3D, RTX 5080) with NixOS, KDE Plasma and the CachyOS kernel.

[AGENTS.md](AGENTS.md) covers the layout, the commands and the conventions.

## Daily use

```bash
nix flake check              # check the code and build the hosts of this system
nix run .#<host> -- switch   # activate the configuration
nup                          # fish: update the inputs, activate, then commit and push flake.lock
```

With direnv, the development tools and git hooks load when you enter the directory. Run `direnv allow` once first.

If a `switch` breaks something, go back to the previous generation:

```bash
sudo darwin-rebuild --rollback           # macbook
sudo nixos-rebuild switch --rollback     # tower
```

The tower's boot menu lists the last three generations. If the latest one no longer boots, choose the one before it in the menu, then run the rollback command above.

If none of them boots:

1. In the firmware settings, turn off Secure Boot, then boot the [NixOS ISO](https://nixos.org/download/).
2. Mount the Linux partition of the disk named in `modules/hosts/tower.nix` on `/mnt`, and its EFI partition on `/mnt/boot`.
3. Go back to the previous generation:

   ```bash
   sudo nixos-enter --root /mnt -c 'nix-env -p /nix/var/nix/profiles/system --rollback && /nix/var/nix/profiles/system/bin/switch-to-configuration boot'
   ```

4. Reboot and turn Secure Boot back on.

This does not restore application data, such as the Firefox profile.

## Reinstalling the MacBook

Before wiping the Mac, check that this repository is pushed and that `~/.config/sops/age/keys.txt` is saved somewhere else. Without that file, nothing in `secrets/` can be decrypted, including the SSH key.

1. Create the macOS account `nemestos`. Its uid must be 501, which the first account on a Mac gets; check with `id -u`.
2. Install [Determinate Nix](https://docs.determinate.systems).
3. Clone this repository into `~/fleet` over HTTPS. The SSH key only exists after the first `switch`.
4. Restore the age key to `~/.config/sops/age/keys.txt`, then run `chmod 600` on it.
5. In System Settings, under Privacy & Security, give the terminal **Full Disk Access** (for the Firefox profile) and **App Management** (for 1Password). Restart the terminal.
6. Quit Firefox and 1Password if they are open, then run `nix run .#macbook -- switch` from `~/fleet`.
7. Give Ghostty the same two permissions, since later `switch` commands run from it.
8. Finish by hand:
   - Install Claude Code with its [native installer](https://code.claude.com/docs/en/setup).
   - Connect OpenCode to the ChatGPT plan with `opencode auth login openai`.
   - Sign in to 1Password and turn off its automatic updates: each `switch` reinstalls the pinned version.
   - Sign in to Firefox Sync.

## Reinstalling the tower

NixOS takes a whole SSD. Windows stays on its own disk, which this repository does not declare. The installation runs from the Mac with [nixos-anywhere](https://github.com/nix-community/nixos-anywhere).

Before you start:

- In Windows, save the BitLocker recovery key if the disk is encrypted: changing Secure Boot can make Windows ask for it.
- Clear the Secure Boot keys in the firmware settings. The ISO can then boot, and the installation creates and enrolls new keys next to Microsoft's.
- Boot the tower from a USB stick with the [NixOS ISO](https://nixos.org/download/) and connect it to the network.

1. On the tower, set a temporary password with `passwd` and find the address with `ip -br a`. On the Mac, run `ssh-copy-id nixos@<address>`.
2. Over SSH, check the disks with `lsblk -o NAME,SIZE,MODEL,SERIAL,MOUNTPOINTS`. **The next steps erase the disk named in `modules/hosts/tower.nix`.** Another disk in the tower is the same model, so compare the serial number.
3. Still over SSH, create the age key that decrypts the secrets. It only exists in memory until step 6, so do not reboot before then.

   ```bash
   sudo mkdir -m 700 /root/tower-age
   sudo nix --extra-experimental-features "nix-command flakes" shell nixpkgs#age -c age-keygen -o /root/tower-age/keys.txt
   ```

   On the Mac, replace the `tower` key in `.sops.yaml` with the public key it prints, run `sops updatekeys secrets/nemestos.yaml`, then commit and push.

4. Clear the start of the disk. Otherwise disko can find an old file system there and leave `/boot` unformatted.

   ```bash
   sudo dd if=/dev/zero of=/dev/disk/by-id/<name in tower.nix> bs=1M count=1100 conv=fsync
   ```

5. On the Mac, install from `~/fleet`. Leaving out the `reboot` phase gives you time for step 6.

   ```bash
   nix run nixpkgs#nixos-anywhere -- --flake .#tower --build-on remote \
     --phases kexec,disko,install --target-host nixos@<address>
   ```

6. On the tower, check that `sudo ls /mnt/boot` shows only `EFI` and `limine`, then copy the age key and set the password of the account:

   ```bash
   sudo install -d -m 700 -o 1000 -g 100 /mnt/home/nemestos/.config{,/sops,/sops/age}
   sudo install -m 600 -o 1000 -g 100 /root/tower-age/keys.txt /mnt/home/nemestos/.config/sops/age/
   sudo nixos-enter --root /mnt -c 'passwd nemestos'
   ```

7. Reboot without the USB stick, then run `git clone git@github.com:Nemestos/fleet.git ~/fleet`.

8. Turn on Secure Boot in the firmware settings (on this Asus board, **OS Type** set to **Windows UEFI mode**) and check it with `bootctl status`.

The tower starts NixOS by default, and Windows is in the same menu. If Windows was reinstalled, update the identifier of its EFI partition in `modules/hosts/tower.nix`: `lsblk -o NAME,PARTTYPENAME,PARTUUID` shows it.

## Giving a new machine access to the secrets

Until this is done, the SSH key, the kDrive mount, the OpenCode key and, on NixOS, the Wi-Fi password are missing.

1. On the new machine, create an age key and copy the public key it prints:

   ```bash
   mkdir -p ~/.config/sops/age
   nix shell nixpkgs#age -c age-keygen -o ~/.config/sops/age/keys.txt
   ```

2. On the Mac, add that public key to `.sops.yaml`, run `sops updatekeys secrets/nemestos.yaml`, then commit and push.
3. On the new machine, clone this repository into `~/fleet` over HTTPS, then run `nix run .#<host> -- switch` from there.

## Adding a NixOS host

Declare the host in `modules/hosts.nix` and create `modules/hosts/<host>.nix` with its state versions and hardware configuration. Include `workstation` for a desktop, or `ssh-server` for a server. SSH only accepts the key, but `sudo` needs a password: set it with `passwd nemestos` as root.
