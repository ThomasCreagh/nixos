{ config, pkgs, ... }:

# OpenCloud sync client for files.0x74.net.
# The account and the ~/Sync folder pair are set up once in the client's
# wizard; it keeps them (and the login token) in ~/.config/OpenCloud.
{
  home.packages = [ pkgs.opencloud-desktop ];

  # Home Manager has no OpenCloud module, so start it like its owncloud-client one
  systemd.user.services.opencloud-client = {
    Unit = {
      Description = "OpenCloud Client";
      After = [ "graphical-session.target" ];
      PartOf = [ "graphical-session.target" ];
    };
    Service = {
      Environment = [ "PATH=${config.home.profileDirectory}/bin" ];
      ExecStart = "${pkgs.opencloud-desktop}/bin/opencloud";
      Restart = "on-failure";
    };
    Install.WantedBy = [ "graphical-session.target" ];
  };
}
