{ ... }:

# Syncs ~/Documents/notes with h-server
{
  services.syncthing = {
    enable = true;
    user = "tom";
    dataDir = "/home/tom";
    configDir = "/home/tom/.config/syncthing";
    settings = {
      options.urAccepted = -1;
      devices.h-server = {
        id = "CDM3JCS-P4YIGVC-UFD2RCE-J6ROK57-JM7OZND-NXK6YEW-DLNS45E-ZFDQGAA";
        addresses = [ "tcp://0x74.net:22000" "quic://0x74.net:22000" "dynamic" ];
      };
      # The folder ID defaults to the name ("notes"); it must match h-server's
      folders.notes = {
        path = "/home/tom/Documents/notes";
        devices = [ "h-server" ];
        # Obsidian rewrites its workspace files on every note switch
        ignorePatterns = [ ".obsidian/workspace.json" ".obsidian/workspace-mobile.json" ".trash" ];
      };
    };
  };
}
