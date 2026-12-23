{ pkgs, ... }:

{

  # user packages
  users.users.tom.packages = with pkgs; [
    # music
    # JACK apps get PipeWire's JACK library per app instead of the
    # deprecated system-wide services.pipewire.jack.enable
    (reaper.override { jackLibrary = pipewire.jack; })
    vital
    surge-xt
    (symlinkJoin {
      name = "helm";
      paths = [ helm ];
      nativeBuildInputs = [ makeWrapper ];
      postBuild = ''
        wrapProgram $out/bin/helm --prefix LD_LIBRARY_PATH : ${pipewire.jack}/lib
      '';
    })
    pipewire.jack # pw-jack, for running any other JACK app through PipeWire
    airwindows
    # programming
    python3
    libgcc
    clang
    swi-prolog
    wineWow64Packages.stable
    ollama
    uv
    opencv4
    jq
    # cli tools
    ripgrep
    unzip
    unixtools.netstat
    usbutils
    file
    p7zip
    pandoc
    traceroute
    texliveSmall
    netcat
    xautomation
    htop
    dig
    pwgen
    wget
    exfat
    pomodoro
    nmap
    codex
    screen
    wakeonlan
    # system
    pavucontrol
    home-manager
    libnotify
    grimblast
    wl-clipboard
    openvpn
    bluetui
    alsa-utils
    hyprlock
    # desktop apps
    thunar
    obsidian
    discord
    spotify
    discord
    steam
    vlc
    gimp
    thunderbird
    signal-desktop
    bitwarden-desktop
    obs-studio
    pcmanfm
    ungoogled-chromium
    tor-browser
    inkscape
    qalculate-qt
    prismlauncher # Minecraft
    # AI
    claude-code
    bubblewrap
    socat
    poppler-utils
    #opencode
    # last
  ];

  environment.systemPackages = with pkgs; [
    networkmanager
    fastfetch
    neovim
    bash
    egl-wayland
    tree
    git
    dnsmasq
    openssl
  ];
}
