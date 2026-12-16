{ config, pkgs, inputs, ... }:

let
  c = import ./colors.nix;
in
{
  # application search
  programs.wofi = {
    enable = true;
    style = ''
      window {
        background-color: ${c.background};
        color: ${c.text};
      }
      #input {
        background-color: ${c.background};
        color: ${c.text};
        border: none;
      }
    '';
  };
}
