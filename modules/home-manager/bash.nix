{ config, pkgs, lib, ... }:

# Interactive bash made to feel like fish: ble.sh adds history suggestions
# and syntax colours, fzf adds fuzzy Ctrl+R / Ctrl+T. nix develop sources
# ~/.bashrc, so dev shells get all of this too.
{
  programs.bash = {
    enable = true;
    historyControl = [ "ignoredups" "erasedups" ];
    initExtra = lib.mkMerge [
      # ble.sh loads first and attaches at the first prompt rather than at the
      # end of this file: nix develop sources ~/.bashrc before setting the dev
      # env (IN_NIX_SHELL etc.), and attaching early hid it from the prompt
      (lib.mkOrder 50 ''
        source ${pkgs.blesh}/share/blesh/ble.sh --attach=prompt
      '')
      ''
        set -o vi

        # Colours use the terminal's 16-colour palette (not fixed 256-colour
        # values), so they follow Ghostty's Catppuccin Latte/Mocha switch.
        # Unknown commands: red text instead of a white-on-red block
        ble-face -s syntax_error fg=red
        # History suggestions: dim grey text, like fish
        ble-face -s auto_complete fg=8
        # Text typed while filtering the completion menu: yellow text
        # instead of black on a light yellow block
        ble-face -s menu_filter_input fg=yellow
        # Directories: blue without ble.sh's default underline
        ble-face -s filename_directory fg=blue
        # Completion menu: items packed tightly. The default lines them up in
        # columns, but long names (course folders) spill over and leave them
        # jagged. Ctrl+X ←/→ inside the menu tries the other styles
        bleopt complete_menu_style=dense-nowrap

        # fzf through ble.sh's own bindings. fzf's stock bash ones type the
        # command in with readline macros, which ble.sh doesn't run, so
        # Alt+C left "builtin cd -- ..." on the line and Enter stopped working
        _ble_contrib_fzf_base=${config.programs.fzf.package}/share/fzf
        ble-import -d integration/fzf-completion
        ble-import -d integration/fzf-key-bindings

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
    ];
  };

  programs.fzf = {
    enable = true;
    enableBashIntegration = false; # loaded through ble.sh above instead
  };

  # One-line prompt: folder, git branch, ❄ inside nix develop, then ❯.
  # Colours are terminal palette colours, so it follows the theme too
  programs.starship = {
    enable = true;
    settings = {
      add_newline = false;
      format = "$directory$git_branch$nix_shell$character";
      git_branch.format = "[$symbol$branch]($style) ";
      nix_shell = {
        format = "[$symbol]($style) ";
        # Nerd Font Nix logo; the default "❄️  " has two spaces of padding built in
        symbol = "";
      };
    };
  };
}
