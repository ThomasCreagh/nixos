{ config, pkgs, ... }:

{
  xdg.portal = {
    enable = true;
    xdgOpenUsePortal = true;
    extraPortals = with pkgs; [
      xdg-desktop-portal-hyprland
      xdg-desktop-portal-gtk
    ];
    config.common = {
      default = [ "hyprland" "gtk" ];
      "org.freedesktop.portal.FileChooser" = [ "gtk" ];
    };
  };

  # Thumbnails for images, videos and PDFs in Thunar and file pickers
  services.tumbler.enable = true;

  # Input method, so the Compose key (and ~/.XCompose) works everywhere.
  # GTK 4 apps see Hyprland's text-input protocol and hand keys to it, and
  # Chromium/Electron apps (Claude) do the same when started with
  # --enable-wayland-ime; otherwise they only know the built-in Compose table.
  # waylandFrontend: talk over Wayland and leave GTK_IM_MODULE/QT_IM_MODULE
  # unset, as fcitx5 recommends on Wayland
  i18n.inputMethod = {
    enable = true;
    type = "fcitx5";
    fcitx5.waylandFrontend = true;
    # One group with the same layout as Hyprland (us). fcitx5 had made a
    # second "gb" group itself, and differing layouts set off its "Wayland
    # Diagnose" tip at every login. Written to /etc/xdg/fcitx5/profile, which
    # ~/.config/fcitx5/profile overrides if it exists
    fcitx5.settings.inputMethod = {
      "Groups/0" = {
        Name = "Default";
        "Default Layout" = "us";
        DefaultIM = "keyboard-us";
      };
      "Groups/0/Items/0".Name = "keyboard-us";
      GroupOrder."0" = "Default";
    };
  };
}
