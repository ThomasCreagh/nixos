{ ... }:

{
  # hyprland
  wayland.windowManager.hyprland = {
    enable = true;
    configType = "lua";

    # The config itself is plain Lua so it can be edited with Hyprland's API
    # stubs; Home Manager links it in and require()s it from hyprland.lua.
    extraLuaFiles.user = ../../extra-config/hypr/user.lua;
  };

  # Claude desktop (claude-desktop-fhs in the nix profile, not declared here)
  # only reads ~/.XCompose through an input method, so start it with Wayland
  # IME support. Written to ~/.local/share/applications, which takes
  # precedence over the profile's copy of the same entry; xdg.desktopEntries
  # would put it in the profile too and clash with that copy.
  # Keep the flags in sync with the startup line in user.lua.
  xdg.dataFile."applications/com.anthropic.Claude.desktop".text =
    let
      claude = "claude-desktop --enable-wayland-ime --wayland-text-input-version=3";
    in
    ''
      [Desktop Entry]
      Name=Claude
      Comment=Desktop application for Claude.ai
      GenericName=AI Assistant
      Keywords=AI;Chat;Assistant;Claude;Code;LLM;
      Exec=${claude} %U
      Icon=claude-desktop
      Type=Application
      StartupNotify=true
      StartupWMClass=com.anthropic.Claude
      SingleMainWindow=true
      Categories=Utility;Development;
      MimeType=x-scheme-handler/claude;application/vnd.anthropic.mcpb;application/vnd.anthropic.skill;
      Actions=NewChat;NewCode;

      [Desktop Action NewChat]
      Name=New Chat
      Exec=${claude} "claude://claude.ai/new?surface=chat&source=desktop_action"

      [Desktop Action NewCode]
      Name=New Claude Code Session
      Exec=${claude} "claude://code/new?source=desktop_action"
    '';

  # Print Screen as a Greek dead key: press it, then a letter (a -> α, l -> λ).
  # xkbcommon reads ~/.config/xkb, so this adds a "greekdead:prsc" option,
  # turned on in user.lua's kb_options. An unknown option is just ignored,
  # so a missing file can't break the keyboard.
  xdg.configFile."xkb/symbols/greekdead".text = ''
    partial modifier_keys
    xkb_symbols "prsc" {
      key <PRSC> { type = "ONE_LEVEL", symbols[Group1] = [ dead_greek ] };
    };
  '';
  xdg.configFile."xkb/rules/evdev".text = ''
    ! include %S/evdev

    ! option = symbols
      greekdead:prsc = +greekdead(prsc)
  '';

  # Extra Compose (Right Alt) sequences for logic and set symbols, on top of
  # the default table. Checked against it so none clash or shadow a default.
  # Apps read this when they start.
  home.file.".XCompose".text = ''
    include "%L"

    <Multi_key> <slash> <backslash>  : "∧"  # and
    <Multi_key> <backslash> <slash>  : "∨"  # or
    <Multi_key> <n> <o>              : "¬"  # not
    <Multi_key> <i> <f>              : "↔"  # iff
    <Multi_key> <I> <F>              : "⇔"  # iff (double)
    <Multi_key> <t> <s>              : "⊢"  # turnstile (proves)
    <Multi_key> <m> <o>              : "⊨"  # models
    <Multi_key> <f> <a>              : "∀"  # for all
    <Multi_key> <t> <e>              : "∃"  # there exists
    <Multi_key> <n> <e>              : "∄"  # there does not exist
    <Multi_key> <T> <T>              : "⊤"  # top / true
    <Multi_key> <underscore> <bar>   : "⊥"  # bottom / false
    <Multi_key> <i> <n>              : "∈"  # in
    <Multi_key> <u> <n>              : "∪"  # union
    <Multi_key> <n> <n>              : "∩"  # intersection
    <Multi_key> <bar> <greater>      : "↦"  # maps to (looks like |>)
    <Multi_key> <s> <t>              : "⊣"  # reversed turnstile (ts backwards)
    <Multi_key> <M> <O>              : "⟚"  # models both ways
    <Multi_key> <T> <S>              : "⟛"  # proves both ways
    <Multi_key> <f> <o>              : "⊩"  # forces
    <Multi_key> <p> <r>              : "′"  # prime
    <Multi_key> <equal> <equal>      : "≡"  # equivalent (default = _ also works)
    # Whole subscript words, for ⊢par / ⊢tot (single "_ a" etc. are macrons)
    <Multi_key> <underscore> <p> <a> <r> : "ₚₐᵣ"
    <Multi_key> <underscore> <t> <o> <t> : "ₜₒₜ"
  '';
}
