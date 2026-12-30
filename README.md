# Fleet

My machines, configured with Nix, [Den](https://den.denful.dev) and flake-parts. There are two:

- `macbook`: an Apple Silicon Mac with nix-darwin and Home Manager.
- `tower`: a desktop PC (Ryzen 7 5700X3D, RTX 5080) with NixOS, KDE Plasma and the CachyOS kernel. Not installed yet.

[AGENTS.md](AGENTS.md) covers the layout, the commands and the conventions.

## Daily use

```bash
nix flake check              # check the code and build the hosts of this system
nix run .#<host> -- switch   # activate the configuration
```

With direnv, the development tools and git hooks load when you enter the directory. Run `direnv allow` once first.

If a `switch` breaks something, go back to the previous generation:

```bash
sudo darwin-rebuild --rollback           # macbook
sudo nixos-rebuild switch --rollback     # tower
```

If the tower no longer boots, pick an older generation in the boot menu.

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

## Installing the tower

NixOS takes a whole SSD. Windows stays on its own disk, which this repository does not declare.

Before you start, in Windows:

- Save the BitLocker recovery key if the disk is encrypted: changing Secure Boot can make Windows ask for it.
- Make Windows read the hardware clock as UTC, as NixOS does. In a terminal opened as administrator: `reg add HKLM\SYSTEM\CurrentControlSet\Control\TimeZoneInformation /v RealTimeIsUniversal /t REG_DWORD /d 1 /f`.
- Write the [NixOS ISO](https://nixos.org/download/) to a USB stick, then turn off Secure Boot in the firmware settings. NixOS does not boot with it here, and some Windows games refuse to start without it.

Then, on the USB stick:

1. Connect with `nmtui`. Use a 2.4 or 5 GHz network, because 6 GHz may not work before the installation.
2. Find the SSD with `lsblk -o NAME,SIZE,MODEL,SERIAL`, then its permanent name with `ls -l /dev/disk/by-id`. Take the name that contains the model and serial number, without `-part`.
3. On the Mac, put that name in `modules/hosts/tower.nix`, then commit and push.
4. Become root with `sudo -i` and clone the repository, which is private:

   ```bash
   nix-shell -p git gh
   gh auth login
   gh repo clone Nemestos/fleet && cd fleet
   ```

5. Partition the SSD. **This erases the disk named in step 3.** Check the name that disko shows before you confirm.

   ```bash
   nix --extra-experimental-features "nix-command flakes" run github:nix-community/disko/latest -- --mode destroy,format,mount --flake .#tower
   ```

6. Install. The two options avoid compiling the kernel, because the USB stick does not know its binary cache yet.

   ```bash
   nixos-install --flake .#tower \
     --option extra-substituters https://cache.lantian.pub/lantian \
     --option extra-trusted-public-keys lantian:WVGO7vsRMSEN+h7Lp7kv6SAmrkEXgUGbbXm7jMDjBuQ=
   ```

7. Set the password of the account, then reboot: `nixos-enter --root /mnt -c 'passwd nemestos'`.
8. Give the tower access to the secrets, as described below.

The tower starts NixOS by default. To start Windows, use the boot menu of the firmware.

### Information still to collect

From the USB stick, before the installation:

- [ ] The permanent name of the NixOS SSD, to replace the placeholder in `modules/hosts/tower.nix`: `lsblk -o NAME,SIZE,MODEL,SERIAL` and `ls -l /dev/disk/by-id`.
- [ ] The Wi-Fi chip: `lspci -nnk -d 14c3:`. The configuration expects a MediaTek MT7925 (`14c3:7925`, driver `mt7925e`).
- [ ] The kernel modules the hardware needs: `nixos-generate-config --no-filesystems --show-hardware-config`. Add to `modules/hosts/tower.nix` any that the configuration lacks.

After the first boot:

- [ ] The tower's public age key, for `.sops.yaml`.
- [ ] Whether the screen comes back after suspend. Black screens are reported with this kernel and NVIDIA driver.

Delete this list once everything is ticked.

## Giving a new machine access to the secrets

Until this is done, the SSH key, the kDrive mount and the OpenCode key are missing.

1. On the new machine, create an age key and copy the public key it prints:

   ```bash
   mkdir -p ~/.config/sops/age
   nix shell nixpkgs#age -c age-keygen -o ~/.config/sops/age/keys.txt
   ```

2. On the Mac, add that public key to `.sops.yaml`, run `sops updatekeys secrets/nemestos.yaml`, then commit and push.
3. On the new machine, clone this repository into `~/fleet` over HTTPS, then run `nix run .#<host> -- switch` from there.

## Adding a NixOS host

Declare the host in `modules/hosts.nix` and create `modules/hosts/<host>.nix` with its state versions and hardware configuration. Include `workstation` for a desktop, or `ssh-server` for a server. SSH only accepts the key, but `sudo` needs a password: set it with `passwd nemestos` as root.
