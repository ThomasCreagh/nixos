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

  # GTK apps handle the Compose key themselves (reading ~/.XCompose). Without
  # this, GTK 4 sees Hyprland's text-input protocol and switches to its
  # "wayland" input method, which expects a separate IME and skips Compose
  environment.sessionVariables.GTK_IM_MODULE = "simple";

  # Input method for apps that don't do Compose themselves. Chromium/Electron
  # apps (Claude) only know the built-in Compose table; started with
  # --enable-wayland-ime they hand keys to fcitx5, which reads ~/.XCompose.
  # waylandFrontend keeps it from overriding GTK_IM_MODULE above.
  i18n.inputMethod = {
    enable = true;
    type = "fcitx5";
    fcitx5.waylandFrontend = true;
  };
}
