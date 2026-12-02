{ ... }:

{
  # Lock and suspend after 2 minutes idle. Apps playing video (Firefox, mpv,
  # VLC) ask the system not to go idle, and hypridle respects that.
  services.hypridle = {
    enable = true;
    settings = {
      general = {
        # Only one hyprlock, even if several things ask to lock
        lock_cmd = "pidof hyprlock || hyprlock";
        # Lock before any suspend, so it wakes up locked
        before_sleep_cmd = "loginctl lock-session";
      };
      listener = [
        {
          timeout = 120;
          on-timeout = "systemctl suspend";
        }
      ];
    };
  };
}
