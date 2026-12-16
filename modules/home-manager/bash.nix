{ pkgs, lib, ... }:

# Interactive bash made to feel like fish: ble.sh adds history suggestions
# and syntax colours, fzf adds fuzzy Ctrl+R / Ctrl+T. nix develop sources
# ~/.bashrc, so dev shells get all of this too.
{
  programs.bash = {
    enable = true;
    historyControl = [ "ignoredups" "erasedups" ];
    initExtra = lib.mkMerge [
      # ble.sh must load first and attach last (its docs' recommended setup)
      (lib.mkOrder 50 ''
        source ${pkgs.blesh}/share/blesh/ble.sh --noattach
      '')
      ''
        set -o vi

        # Go up N directories (default 1): dn 3 == cd ../../..
        dn() {
          local n=''${1:-1} path=""
          for ((i = 0; i < n; i++)); do path+="../"; done
          cd "$path" || return
        }
      ''
      (lib.mkOrder 2000 ''
        [[ ''${BLE_VERSION-} ]] && ble-attach
      '')
    ];
  };

  programs.fzf.enable = true;
}
