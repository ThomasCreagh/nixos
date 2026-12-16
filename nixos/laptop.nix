{ config, pkgs, inputs, ... }:

let
  mesaPkgs = import inputs.nixpkgs-mesa {
    system = pkgs.stdenv.hostPlatform.system;
  };
in
{
  imports =
    [
      ./laptop-hardware.nix
    ];

  boot.loader.systemd-boot.enable = true;
  boot.loader.efi.canTouchEfiVariables = true;

#boot.kernelParams = [
#  "amdgpu.runpm=0"
#  "amdgpu.deep_color=0"
#];

# Testing: the SSD drops off after suspend ("command not found" for
# everything). Keep it out of its deepest power-saving states.
boot.kernelParams = [ "nvme_core.default_ps_max_latency_us=0" ];

#hardware.enableRedistributableFirmware = true;

  hardware = {
    graphics = {
      enable = true;
      enable32Bit = true;

      package = mesaPkgs.mesa;
      package32 = mesaPkgs.pkgsi686Linux.mesa;
    };

    amdgpu.opencl.enable = true;
  };

  environment.sessionVariables.NIXOS_OZONE_WL = "1";

  networking.firewall = {
    allowedUDPPorts = [ 51820 ]; # Clients and peers can use the same port, see listenport
  };

  services.logind.settings.Login.HandleLidSwitch = "ignore";
  services.logind.settings.Login.HandleLidSwitchDocked = "ignore";
  # Suspend breaks this laptop (see journal), so the Fn sleep key does nothing
  services.logind.settings.Login.HandleSuspendKey = "ignore";
  services.power-profiles-daemon.enable = true;
  services.xserver.xkb = {
    layout = "us";
    variant = "";
  };
  swapDevices = [
    {
      device = "/swapfile";
      size = 16384;
    }
  ];
  programs.gamemode.enable = true;

  console.keyMap = "us";
}
