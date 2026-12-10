{ config, pkgs, ... }:

# OpenCloud sync client for files.0x74.net.
# The account and the ~/Sync folder pair are set up once in the client's
# wizard; it keeps them (and the login token) in ~/.config/OpenCloud.
let
  # Our Qt style is Breeze, which has no Qt Quick version, so the client's
  # QML panels fail to load; give them Qt's built-in Fusion style instead.
  # QT_STYLE_OVERRIDE must go too: Qt Quick checks it before QT_QUICK_CONTROLS_STYLE
  opencloud = pkgs.symlinkJoin {
    name = "opencloud-desktop";
    paths = [ pkgs.opencloud-desktop ];
    nativeBuildInputs = [ pkgs.makeWrapper ];
    postBuild = ''
      wrapProgram $out/bin/opencloud \
        --unset QT_STYLE_OVERRIDE \
        --set QT_QUICK_CONTROLS_STYLE Fusion
    '';
  };
in
{
  home.packages = [ opencloud ];

  # Home Manager has no OpenCloud module, so start it like its owncloud-client one
  systemd.user.services.opencloud-client = {
    Unit = {
      Description = "OpenCloud Client";
      After = [ "graphical-session.target" ];
      PartOf = [ "graphical-session.target" ];
    };
    Service = {
      Environment = [ "PATH=${config.home.profileDirectory}/bin" ];
      ExecStart = "${opencloud}/bin/opencloud";
      Restart = "on-failure";
    };
    Install.WantedBy = [ "graphical-session.target" ];
  };
}
