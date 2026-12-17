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
  '';
}
