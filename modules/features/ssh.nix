# SSH client: options for every host, and host keys pinned in the repo instead of trusted on first use.
{
  # Written to /etc/ssh/ssh_known_hosts, which ssh reads as GlobalKnownHostsFile.
  # https://docs.github.com/en/authentication/keeping-your-account-and-data-secure/githubs-ssh-key-fingerprints
  flake.modules.darwin.ssh.programs.ssh.knownHosts.github = {
    hostNames = [ "github.com" ];
    publicKey = "ssh-ed25519 AAAAC3NzaC1lZDI1NTE5AAAAIOMqqnkVzrm0SdG6UOoqKLsabgH5C9okWi0dh2l9GKJl";
  };

  flake.modules.homeManager.ssh = {
    # ssh does not create the ControlPath folder.
    home.file.".ssh/control/.keep".text = "";

    programs.ssh = {
      enable = true;
      enableDefaultConfig = false;
      settings = {
        "github.com" = {
          User = "git";
          StrictHostKeyChecking = true; # its key is pinned above
        };

        # Rendered last: the values of a more specific block win.
        "*" = {
          ServerAliveInterval = 60;
          ServerAliveCountMax = 3;
          # One connection per host, reused by later sessions.
          ControlMaster = "auto";
          ControlPath = "~/.ssh/control/%C";
          ControlPersist = "10m";
          HashKnownHosts = false;
        };
      };
    };
  };
}
