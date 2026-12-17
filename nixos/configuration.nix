{ pkgs, ... }:

{
  imports = [
    ../modules/nixos/audio.nix
    ../modules/nixos/desktop.nix
    ../modules/nixos/networking.nix
    ../modules/nixos/claude-code.nix
    ../modules/nixos/packages.nix
    ../modules/nixos/postgresql.nix
    ../modules/nixos/speech.nix
    ../modules/nixos/syncthing.nix
    ../modules/nixos/virtulisation.nix
  ];

  nix.settings.experimental-features = [ "nix-command" "flakes" ];

  # Weekly clean-up of old system generations and unused store paths
  nix.gc = {
    automatic = true;
    dates = "weekly";
    options = "--delete-older-than 15d";
  };
  nixpkgs.config.allowUnfree = true;

  users.users = {
    tom = {
      shell = pkgs.bashInteractive; # fish config kept in case I switch back
      isNormalUser = true;
      description = "tom";
      extraGroups = [
        "networkmanager"
        "wheel"
        "audio"
        "kvm"
        "libvirtd"
        "docker"
        "realtime"
        "jackaudio"
      ];
    };
  };
  users.groups.libvirtd.members = ["tom"];

  services = {
    dbus.enable = true;
    displayManager.ly = {
      enable = true;
      settings = {
        animation = "matrix"; # fallback; a random one is picked at each start
        animation_frame_delay = 30;
        animation_timeout_sec = 0;
      };
    };
  };

  # Random ly animation: copy the config instead of linking it so it can be
  # edited, then swap the animation line before ly starts. "|| true" means a
  # failed swap just leaves the fallback above, never a broken login screen.
  environment.etc."ly/config.ini".mode = "0644";
  systemd.services.display-manager.preStart = ''
    animations=(doom matrix colormix gameoflife)
    pick=''${animations[RANDOM % ''${#animations[@]}]}
    ${pkgs.gnused}/bin/sed -i "s/^animation *=.*/animation=$pick/" /etc/ly/config.ini || true
  '';

  programs = {
    hyprland = {
      enable = true;
      xwayland.enable = true;
    };
    fish.enable = true;
    git.enable = true;
    tmux.enable = true;
    nix-ld.enable = true;
  };

  time.timeZone = "Europe/Dublin";
  i18n.defaultLocale = "en_GB.UTF-8";
  i18n.extraLocaleSettings = {
    LC_ADDRESS = "en_IE.UTF-8";
    LC_IDENTIFICATION = "en_IE.UTF-8";
    LC_MEASUREMENT = "en_IE.UTF-8";
    LC_MONETARY = "en_IE.UTF-8";
    LC_NAME = "en_IE.UTF-8";
    LC_NUMERIC = "en_IE.UTF-8";
    LC_PAPER = "en_IE.UTF-8";
    LC_TELEPHONE = "en_IE.UTF-8";
    LC_TIME = "en_IE.UTF-8";
  };

  system.stateVersion = "25.05";
}
