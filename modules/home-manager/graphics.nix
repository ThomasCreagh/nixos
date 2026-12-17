{ config, pkgs, lib, inputs, ... }:

let
  # Centre of Ireland, near Athlone
  lat = "53.42";
  lng = "-7.94";

  # Theme mode: adaptive (follow the sun), light or dark. darkman only
  # switches automatically when it knows a location, so the fixed modes
  # start it without one and then set the mode once.
  themeMode = pkgs.writeShellApplication {
    name = "theme-mode";
    runtimeInputs = [ config.services.darkman.package pkgs.procps pkgs.systemd ];
    text = ''
      state="''${XDG_STATE_HOME:-$HOME/.local/state}/theme-mode"
      mode=$(cat "$state" 2>/dev/null || echo adaptive)

      switch() {
        mkdir -p "$(dirname "$state")"
        echo "$1" > "$state"
        systemctl --user restart darkman
        pkill -RTMIN+9 waybar || true
      }

      case "''${1:-}" in
        "") echo "$mode" ;;
        run) # darkman's ExecStart
          if [ "$mode" = adaptive ]; then
            export DARKMAN_LAT=${lat} DARKMAN_LNG=${lng}
          fi
          exec darkman run ;;
        apply) # darkman's ExecStartPost
          if [ "$mode" != adaptive ]; then darkman set "$mode"; fi ;;
        cycle)
          case "$mode" in
            adaptive) switch light ;;
            light) switch dark ;;
            *) switch adaptive ;;
          esac ;;
        adaptive|light|dark) switch "$1" ;;
        waybar)
          current=$(darkman get 2>/dev/null || echo unknown)
          if [ "$mode" = adaptive ]; then
            tip="Adaptive: follows the sun (now $current)"
          else
            tip="Fixed $mode mode"
          fi
          printf '{"alt": "%s", "class": "%s", "tooltip": "%s. Click to cycle"}\n' \
            "$mode" "$mode" "$tip" ;;
        *) echo "usage: theme-mode [adaptive|light|dark|cycle]" >&2; exit 1 ;;
      esac
    '';
  };
in
{
  home.pointerCursor = {
    enable = true;
    package = pkgs.vanilla-dmz;
    name = "DMZ-White";
    size = 24;
    gtk.enable = true;
  };
  programs.feh.enable = true; # image viewer

  gtk = {
    enable = true;
    theme.name = "Adwaita";
    # Papirus with Catppuccin-coloured folders. Dark here; the darkman
    # scripts below swap to Papirus-Light in light mode
    iconTheme = {
      name = "Papirus-Dark";
      package = pkgs.catppuccin-papirus-folders.override {
        flavor = "mocha";
        accent = "blue";
      };
    };
    font = {
      # NL = no ligatures: Claude (Chromium) draws "..." and "->" ligatures badly
      name = "JetBrainsMonoNL Nerd Font";
      size = 14;
      package = pkgs.nerd-fonts.jetbrains-mono;
    };
    gtk4.theme = null;
  };
  # In adaptive mode: light from sunrise to sunset, dark otherwise. Sun times
  # are calculated locally from fixed coordinates (passed in by theme-mode),
  # so no location lookup or network is needed. Apps that follow the system
  # theme pick up the change through the settings portal.
  services.darkman = {
    enable = true;
    settings.usegeoclue = false;
    lightModeScripts.color-scheme = ''
      ${pkgs.dconf}/bin/dconf write /org/gnome/desktop/interface/color-scheme "'default'"
      ${pkgs.dconf}/bin/dconf write /org/gnome/desktop/interface/icon-theme "'Papirus-Light'"
    '';
    darkModeScripts.color-scheme = ''
      ${pkgs.dconf}/bin/dconf write /org/gnome/desktop/interface/color-scheme "'prefer-dark'"
      ${pkgs.dconf}/bin/dconf write /org/gnome/desktop/interface/icon-theme "'Papirus-Dark'"
    '';
  };
  systemd.user.services.darkman.Service = {
    ExecStart = lib.mkForce "${lib.getExe themeMode} run";
    ExecStartPost = "${lib.getExe themeMode} apply";
  };
  home.packages = [ themeMode ];
  qt = {
    enable = true;
    platformTheme.name = "adwaita";
    style.name = "Breeze";
  };
  xresources.properties = {
    "Xft.dpi" = 144;
  };
}
