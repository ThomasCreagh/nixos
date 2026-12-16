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

        # Colours use the terminal's 16-colour palette (not fixed 256-colour
        # values), so they follow Ghostty's Catppuccin Latte/Mocha switch.
        # Unknown commands: red text instead of a white-on-red block
        ble-face -s syntax_error fg=red
        # History suggestions: dim grey text, like fish
        ble-face -s auto_complete fg=8

        # Show the vi mode with the cursor shape (block = normal, bar =
        # insert) instead of ble.sh's mode line under the prompt. Runs once
        # ble.sh has loaded its vi keymap, since these don't exist before
        vi_cursor_shapes() {
          bleopt keymap_vi_mode_show=
          ble-bind -m vi_nmap --cursor 2
          ble-bind -m vi_imap --cursor 6
          ble-bind -m vi_omap --cursor 4
          ble-bind -m vi_xmap --cursor 2
          ble-bind -m vi_cmap --cursor 0
        }
        blehook/eval-after-load keymap_vi vi_cursor_shapes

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

  # Prompt: shows the folder, git branch and a ❄ inside nix develop. Its
  # default colours are terminal palette colours, so it follows the theme too
  programs.starship = {
    enable = true;
    settings.add_newline = false;
  };
}
