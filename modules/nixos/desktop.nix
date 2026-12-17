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
}
