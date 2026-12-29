-- Hyprland config, loaded from the hyprland.lua that Home Manager generates.
-- API reference: share/hypr/stubs/hl.meta.lua in the Hyprland package.

local mod = "SUPER"
local terminal = "ghostty"
local fileManager = "dolphin"
local webBrowser = "firefox"
local menu = "wofi --show drun"

local laptop = "eDP-1"
local laptopWorkspaces = { 3, 4, 5, 10 }
local externalWorkspaces = { 1, 2, 6, 7, 8, 9 }

------------------------------------------------------------------------------
-- Monitors
------------------------------------------------------------------------------

-- The laptop stays at the origin and any external display is stacked above
-- it, centred horizontally.
hl.monitor({ output = laptop, mode = "preferred", position = "0x0", scale = 1 })
hl.monitor({ output = "", mode = "preferred", position = "auto-center-up", scale = 1 })

------------------------------------------------------------------------------
-- Workspaces
------------------------------------------------------------------------------

-- The rule and monitor each workspace is currently assigned to
local workspaceRules = {}
local workspaceMonitors = {}

-- Assign a workspace to a monitor: replace its rule (used whenever it's
-- created) and move it there now if it already exists.
local function assignWorkspace(ws, monitor, default)
	if workspaceRules[ws] then
		workspaceRules[ws]:set_enabled(false)
	end
	workspaceRules[ws] = hl.workspace_rule({ workspace = tostring(ws), monitor = monitor, default = default })
	workspaceMonitors[ws] = monitor
	if hl.get_workspace(ws) then
		hl.dispatch(hl.dsp.workspace.move({ workspace = ws, monitor = monitor }))
	end
end

for i, ws in ipairs(laptopWorkspaces) do
	assignWorkspace(ws, laptop, i == 1)
end

-- Pin externalWorkspaces to the first non-laptop monitor and move any that
-- already exist onto it. Without an external monitor they fall back to the
-- laptop. Runs on every config load and whenever a monitor is plugged in.
local function pinExternalWorkspaces()
	local external
	for _, m in ipairs(hl.get_monitors()) do
		if m.name ~= laptop then
			external = m.name
			break
		end
	end
	if not external then
		return
	end

	for i, ws in ipairs(externalWorkspaces) do
		assignWorkspace(ws, external, i == 1)
	end
end

pinExternalWorkspaces()
hl.on("monitor.added", pinExternalWorkspaces)

-- Move a workspace to the next monitor in ID order, wrapping round to the
-- first. Lasts until the config reloads or a monitor is plugged in, which
-- put the defaults above back.
local function cycleWorkspaceMonitor(ws)
	local monitors = hl.get_monitors()
	if #monitors < 2 then
		return
	end
	table.sort(monitors, function(a, b)
		return a.id < b.id
	end)

	local existing = hl.get_workspace(ws)
	local current = existing and existing.monitor and existing.monitor.name
		or workspaceMonitors[ws]
		or hl.get_active_monitor().name

	local target = monitors[1]
	for i, m in ipairs(monitors) do
		if m.name == current then
			target = monitors[i % #monitors + 1]
			break
		end
	end
	assignWorkspace(ws, target.name, false)
end

------------------------------------------------------------------------------
-- Look and feel
------------------------------------------------------------------------------

hl.config({
	general = {
		gaps_in = 3,
		gaps_out = 4,
	},
	decoration = {
		rounding = 6,
		blur = {
			enabled = true,
			size = 8,
			passes = 2,
		},
	},
	animations = {
		enabled = false,
	},
	input = {
		kb_layout = "us",
		-- Right Alt is a Compose key: tap it, then e.g. - - . for an en dash.
		-- Print Screen is a Greek dead key: tap it, then a letter (a -> α);
		-- the greekdead option is defined in hyprland.nix
		kb_options = "compose:ralt,greekdead:prsc",
		touchpad = {
			natural_scroll = true,
		},
	},
	-- Keep a split's direction once set, so Super+I (togglesplit) sticks;
	-- otherwise dwindle re-picks it from the window's shape straight away
	dwindle = {
		preserve_split = true,
	},
	misc = {
		force_default_wallpaper = 0,
		disable_hyprland_logo = true,
	},
})

------------------------------------------------------------------------------
-- Window rules
------------------------------------------------------------------------------

-- claude-desktop runs inside a bwrap FHS wrapper, so the startup rule below
-- doesn't reliably catch its window; match on class instead.
hl.window_rule({
	name = "claude-workspace",
	match = { class = "^(com\\.anthropic\\.Claude)$" },
	workspace = "4 silent",
})

-- nmtui/bluetui opened from waybar
hl.window_rule({
	name = "floating-tuis",
	match = { class = "^(tui\\..*)$" },
	float = true,
	size = "1000 650",
	center = true,
})

------------------------------------------------------------------------------
-- Startup
------------------------------------------------------------------------------

hl.on("hyprland.start", function()
	hl.exec_cmd("wbg ~/.dotfiles/wallpapers/3.jpg")
	hl.exec_cmd("ai")
	hl.exec_cmd("mako")
	hl.exec_cmd("fcitx5 -d --replace") -- input method, for Compose in Claude
	-- These rules only apply to the window spawned here, so later windows
	-- open on whatever workspace is active.
	hl.exec_cmd(terminal, { workspace = "1 silent" })
	hl.exec_cmd(webBrowser, { workspace = "2 silent" })
	hl.exec_cmd("thunderbird", { workspace = "3 silent" })
	-- Same flags as the desktop entry in hyprland.nix (Compose via fcitx5)
	hl.exec_cmd("claude-desktop --enable-wayland-ime --wayland-text-input-version=3", { workspace = "4 silent" })
	hl.exec_cmd("signal-desktop", { workspace = "5 silent" })
	hl.exec_cmd("obsidian", { workspace = "6 silent" })
end)

------------------------------------------------------------------------------
-- Keybinds
------------------------------------------------------------------------------

local function bind(keys, dispatcher, opts)
	hl.bind(mod .. " + " .. keys, dispatcher, opts)
end

-- Apps
bind("Q", hl.dsp.exec_cmd(terminal))
bind("W", hl.dsp.exec_cmd(webBrowser))
bind("Y", hl.dsp.exec_cmd("spotify"))
bind("O", hl.dsp.exec_cmd("obsidian"))
bind("D", hl.dsp.exec_cmd("discord"))
bind("T", hl.dsp.exec_cmd("thunderbird"))
bind("G", hl.dsp.exec_cmd("thunar"))
bind("E", hl.dsp.exec_cmd(fileManager))
bind("R", hl.dsp.exec_cmd(menu))
bind("S", hl.dsp.exec_cmd("signal-desktop"))
bind("U", hl.dsp.exec_cmd("hyprlock"))
-- Suspending locks first (hypridle's before_sleep_cmd)
bind("SHIFT + U", hl.dsp.exec_cmd("systemctl suspend"))
bind("N", hl.dsp.exec_cmd("read-selection")) -- press again to stop

-- Windows
bind("C", hl.dsp.window.close())
bind("M", hl.dsp.exit())
bind("V", hl.dsp.window.float({ action = "toggle" }))
bind("P", hl.dsp.window.pseudo())
bind("I", hl.dsp.layout("togglesplit"))
bind("F", hl.dsp.window.fullscreen({ mode = "maximized" }))
bind("SHIFT + F", hl.dsp.window.fullscreen({ mode = "fullscreen" }))

-- SUPER+` takes a region screenshot, saves to Pictures, copies to clipboard
-- (Print Screen is the Greek dead key instead, see kb_options).
-- CTRL+SUPER+` does the active window, CTRL+SHIFT+SUPER+` every monitor
bind(
	"grave",
	hl.dsp.exec_cmd(
		"grimblast save area - | tee ~/Pictures/screenshots/screenshot-$(date +%Y%m%d-%H%M%S).png | wl-copy"
	)
)
bind(
	"CTRL + grave",
	hl.dsp.exec_cmd(
		"grimblast save active - | tee ~/Pictures/screenshots/screenshot-$(date +%Y%m%d-%H%M%S).png | wl-copy"
	)
)
bind(
	"CTRL + SHIFT + grave",
	hl.dsp.exec_cmd(
		"grimblast save screen - | tee ~/Pictures/screenshots/screenshot-$(date +%Y%m%d-%H%M%S).png | wl-copy"
	)
)

-- Move focus
bind("H", hl.dsp.focus({ direction = "left" }))
bind("L", hl.dsp.focus({ direction = "right" }))
bind("K", hl.dsp.focus({ direction = "up" }))
bind("J", hl.dsp.focus({ direction = "down" }))

-- Switch workspaces / move the active window to one / move the workspace to
-- the next monitor (0 is workspace 10)
for i = 1, 10 do
	local key = i % 10
	bind(key, hl.dsp.focus({ workspace = i }))
	bind("SHIFT + " .. key, hl.dsp.window.move({ workspace = i }))
	bind("CTRL + SHIFT + " .. key, function()
		cycleWorkspaceMonitor(i)
	end)
end

-- Left drag moves windows, right drag resizes them
bind("mouse:272", hl.dsp.window.drag(), { mouse = true })
bind("mouse:273", hl.dsp.window.resize(), { mouse = true })

-- Media keys (work on the lock screen; volume/brightness repeat when held)
local held = { locked = true, repeating = true }
hl.bind("XF86AudioRaiseVolume", hl.dsp.exec_cmd("wpctl set-volume -l 1 @DEFAULT_AUDIO_SINK@ 5%+"), held)
hl.bind("XF86AudioLowerVolume", hl.dsp.exec_cmd("wpctl set-volume @DEFAULT_AUDIO_SINK@ 5%-"), held)
hl.bind("XF86AudioMute", hl.dsp.exec_cmd("wpctl set-mute @DEFAULT_AUDIO_SINK@ toggle"), held)
hl.bind("XF86AudioMicMute", hl.dsp.exec_cmd("wpctl set-mute @DEFAULT_AUDIO_SOURCE@ toggle"), held)
hl.bind("XF86MonBrightnessUp", hl.dsp.exec_cmd("brightnessctl -e4 -n2 set 5%+"), held)
hl.bind("XF86MonBrightnessDown", hl.dsp.exec_cmd("brightnessctl -e4 -n2 set 5%-"), held)

hl.bind("XF86AudioNext", hl.dsp.exec_cmd("playerctl next"), { locked = true })
hl.bind("XF86AudioPause", hl.dsp.exec_cmd("playerctl play-pause"), { locked = true })
hl.bind("XF86AudioPlay", hl.dsp.exec_cmd("playerctl play-pause"), { locked = true })
hl.bind("XF86AudioPrev", hl.dsp.exec_cmd("playerctl previous"), { locked = true })
