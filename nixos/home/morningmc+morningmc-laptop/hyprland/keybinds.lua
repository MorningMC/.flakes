-- Specify keybinds
-- See https://wiki.hypr.land/Configuring/Basics/Binds

local main_mod = "SUPER"

-- Applications
local terminal = "kitty"
local browser = "brave"
local file_manager = "dolphin"

------------ Helper functions ------------
-- Construct a Noctalia IPC dispatcher
local noctalia_msg = function(command)
	return hl.dsp.exec_cmd("@noctalia@ msg " .. command)
end

-- Construct a Noctalia IPC dispatcher that requests to pipe a regional screenshot to a specific command
local noctalia_pipe_screenshot = function(command)
	return noctalia_msg(
		"screenshot-region "
		.. "--no-save-to-file --no-copy-to-clipboard " -- Do not pollute the screenshot anywhere
		.. "--pipe-to-command --pipe-command '" .. command .. "'" -- Only pipe to the command
	)
end

-- Construct dispatcher that configures the active workspace's layout
local config_layout = function(layout)
	return function()
		hl.workspace_rule({ workspace = hl.get_active_workspace().id, layout = layout })
	end
end

-- Construct dispatcher that triggers a dispatcher on a certain workspace within a group
local dispatch_workspace = function(workspace, action, group_size)
	return function()
		local target_workspace = math.floor((hl.get_active_workspace().id - 1) / group_size) * group_size + workspace
		hl.dispatch(action({ workspace = target_workspace }))
	end
end

------------ Action keybinds ------------
------ General actions
-- Close current window
hl.bind(main_mod .. " + escape", hl.dsp.window.close())

-- Lock screen (global keybind)
hl.bind(main_mod .. " + SHIFT + escape", hl.dsp.exec_cmd("loginctl lock-session"), { locked = true })

-- Exit Hyprland with hyprshutdown (require long press)
hl.bind(main_mod .. " + CTRL + escape", hl.dsp.exec_cmd("@hyprshutdown@"), { long_press = true })

-- Maximize the window
hl.bind(main_mod .. " + F11", hl.dsp.window.fullscreen({ mode = "maximized" }))

-- Open the window in fullscreen
hl.bind(main_mod .. " + SHIFT + F11", hl.dsp.window.fullscreen({ mode = "fullscreen" }))

-- Toggle debug overlay (global keybind)
hl.bind(main_mod .. " + F3", function()
	hl.config({ ["debug.overlay"] = not hl.get_config("debug.overlay") })
end, { locked = true })

------ Application shortcuts
-- Open terminal
hl.bind(main_mod .. " + RETURN", hl.dsp.exec_cmd(terminal))

-- Open application launcher
hl.bind(main_mod .. " + SHIFT + RETURN", noctalia_msg("panel-toggle launcher"))

-- Open clipboard history
hl.bind(main_mod .. " + V", noctalia_msg("panel-toggle clipboard"))

-- Open the browser
hl.bind(main_mod .. " + B", hl.dsp.exec_cmd(browser))

-- Open the file manager
hl.bind(main_mod .. " + E", hl.dsp.exec_cmd(file_manager))

-- Open KDE System Settings
hl.bind(main_mod .. " + I", hl.dsp.exec_cmd("systemsettings"))

-- Open Volume Control
hl.bind(main_mod .. " + P", hl.dsp.exec_cmd("pwvucontrol"))

-- Open PipeWire device control
hl.bind(main_mod .. " + SHIFT + P", hl.dsp.exec_cmd("crosspipe"))

-- Open calculator
hl.bind(main_mod .. " + Q", hl.dsp.exec_cmd("@qalculate-qt@"))

-- Pick color
hl.bind(main_mod .. " + O", hl.dsp.exec_cmd("@hyprpicker@ -a"))

------ Media (Fn) keys (global keybinds)
-- Increase volume (repeat when held)
hl.bind("XF86AudioRaiseVolume", noctalia_msg("volume-up"), { locked = true, repeating = true })

-- Decrease volume (repeat when held)
hl.bind("XF86AudioLowerVolume", noctalia_msg("volume-down"), { locked = true, repeating = true })

-- Increase brightness (repeat when held)
hl.bind("XF86MonBrightnessUp", noctalia_msg("brightness-up"), { locked = true, repeating = true })

-- Decrease brightness (repeat when held)
hl.bind("XF86MonBrightnessDown", noctalia_msg("brightness-down"), { locked = true, repeating = true })

-- Toggle speaker mute
hl.bind("XF86AudioMute", noctalia_msg("volume-mute"), { locked = true })

-- Toggle microphone mute
hl.bind("XF86AudioMicMute", noctalia_msg("mic-mute"), { locked = true })

-- Toggle wifi
hl.bind("XF86WLAN", noctalia_msg("wifi-toggle"), { locked = true })

------ Screenshot actions
-- Enter screenshot submap
hl.bind(main_mod .. " + F2", hl.dsp.submap("screenshot"))

-- Declare screenshot submap
hl.define_submap("screenshot", "reset", function()
	-- Take regional screenshot
	hl.bind("E", noctalia_msg("screenshot-region"))

	-- Take screenshot of the current window
	hl.bind("SHIFT + E", noctalia_msg("screenshot-window"))

	-- Take regional screenshot & search on Google Lens
	hl.bind("R", noctalia_pipe_screenshot("@google-lens-search@"))

	-- Take regional screenshot & extract text to clipboard
	hl.bind("SHIFT + R", noctalia_pipe_screenshot("@ocr-process@"))

	-- Scan QR code on the screen
	hl.bind("CTRL + R", noctalia_pipe_screenshot("@zbarimg@ -q --raw - | @wl-copy@"))

	-- Take regional screenshot & pin it on the screen
	hl.bind("D", noctalia_pipe_screenshot("@feh@ -"))

	-- Take full-screen screenshot for current monitor
	hl.bind("F", noctalia_msg("screenshot-fullscreen"))

	-- Take full-screen screenshot for all monitors
	hl.bind("SHIFT + F", noctalia_msg("screenshot-fullscreen all"))

	-- Annotate live screen
	hl.bind("A", noctalia_msg("annotate"))

	-- Annotate frozen screen
	hl.bind("SHIFT + A", noctalia_msg("screenshot-annotate"))

	-- Escape from screenshot submap (trigger when key release)
	hl.bind("catchall", hl.dsp.submap("reset"), { release = true })
end)

------ Cursor control
-- Enter cursor submap
hl.bind(main_mod .. " + C", function()
	hl.exec_cmd("pkill wl-kbptr") -- Clear already-started wl-kbptr instance
	hl.dispatch(hl.dsp.submap("cursor"))
end)

-- Declare cursor submap
hl.define_submap("cursor", "reset", function()
	-- Define wl-kbptr's modes
	local kbptr_modes = {
		F = "floating",
		D = "floating,bisect",
		R = "tile",
		E = "tile,bisect",
	}

	-- Specify common options
	local common_options = " -o mode_floating.source=detect" -- Automatically detect the clickable areas

	-- Implement the defined keybinds
	for key, modes in pairs(kbptr_modes) do
		-- Normal keybinds only move the cursor
		hl.bind(key, hl.dsp.exec_cmd("@wl-kbptr@ -o modes=" .. modes .. common_options))

		-- Keybinds with SHIFT also triggers a click
		hl.bind("SHIFT + " .. key, hl.dsp.exec_cmd("@wl-kbptr@ -o modes=" .. modes .. ",click" .. common_options))

		-- Keybinds with CTRL simulates a drag
		hl.bind("CTRL + " .. key, hl.dsp.exec_cmd("@wl-kbptr@ -o modes=" .. modes .. " --drag" .. common_options))
	end

	-- Escape from cursor submap (trigger when key release)
	hl.bind("catchall", hl.dsp.submap("reset"), { release = true })
end)

------ Layout selection
-- Enter layout submap
hl.bind(main_mod .. " + SHIFT + C", function()
	hl.notification.create({ text = "Entered layout submap", timeout = 3000 })
	hl.dispatch(hl.dsp.submap("layout"))
end)

-- Declare layout submap
hl.define_submap("layout", "reset", function()
	-- Switch to dwindle layout (ignore modifiers)
	hl.bind("D", config_layout("dwindle"), { ignore_mods = true })

	-- Switch to master layout (ignore modifiers)
	hl.bind("M", config_layout("master"), { ignore_mods = true })

	-- Switch to scrolling layout (ignore modifiers)
	hl.bind("S", config_layout("scrolling"), { ignore_mods = true })

	-- Escape from layout submap (trigger when key release)
	hl.bind("catchall", hl.dsp.submap("reset"), { release = true })
end)

------ Power options
-- Enter power submap
hl.bind(
	main_mod .. " + ALT + escape",
	function()
		hl.notification.create({ text = "Entered power submap", timeout = 3000 })
		hl.dispatch(hl.dsp.submap("power"))
	end,
	{ locked = true }
)

-- Declare power submap
hl.define_submap("power", "reset", function()
	-- All keybinds in this submap are global keybinds & require long press
	local common_flag = { locked = true, long_press = true }

	-- Power-off the system
	hl.bind(
		"P",
		hl.dsp.exec_cmd("@hyprshutdown@ -t 'Shutting down...' --post-cmd 'systemctl poweroff'"),
		common_flag
	)

	-- Power-off the system and enter firmware setup on next boot
	hl.bind(
		"SHIFT + P",
		hl.dsp.exec_cmd("@hyprshutdown@ -t 'Shutting down...' --post-cmd 'systemctl poweroff --firmware-setup'"),
		common_flag
	)

	-- Reboot the system
	hl.bind(
		"R",
		hl.dsp.exec_cmd("@hyprshutdown@ -t 'Rebooting...' --post-cmd 'systemctl reboot'"),
		common_flag
	)

	-- Reboot the system and enter firmware setup on boot
	hl.bind(
		"SHIFT + R",
		hl.dsp.exec_cmd("@hyprshutdown@ -t 'Rebooting...' --post-cmd 'systemctl reboot --firmware-setup'"),
		common_flag
	)

	-- Suspend the system
	hl.bind("S", hl.dsp.exec_cmd("systemctl suspend"), common_flag)

	-- Hibernate the system
	hl.bind("H", hl.dsp.exec_cmd("systemctl hibernate"), common_flag)

	-- Escape from power submap (trigger when key release)
	hl.bind("catchall", hl.dsp.submap("reset"), { locked = true, release = true })
end)

-- Toggle all Hyprland keybinds
hl.bind(main_mod .. " + CTRL + F3", function()
	-- Clear keybinds
	hl.notification.create({ text = "Cleared all keybinds", timeout = 3000 })
	hl.dispatch(hl.dsp.submap("clear"))
end)

hl.define_submap("clear", function()
	hl.bind(main_mod .. " + CTRL + F3", function()
		-- Re-enable keybinds
		hl.notification.create({ text = "Returned to normal keymap", timeout = 3000 })
		hl.dispatch(hl.dsp.submap("reset"))
	end)
end)

------------ Window keybinds ------------
-- Toggles the current window’s floating state
hl.bind(main_mod .. " + T", hl.dsp.window.float())

-- Toggles the current window's opaque state
hl.bind(main_mod .. " + CTRL + T", hl.dsp.window.set_prop({ prop = "opaque", value = "toggle" }))

-- Open window switcher
hl.bind(main_mod .. " + TAB", noctalia_msg("window-switcher"))

------ Move focus / window
local directions = { l = "H", d = "J", u = "K", r = "L" }

for direction, key in pairs(directions) do
	-- Move focus
	hl.bind(main_mod .. " + " .. key, hl.dsp.focus({ direction = direction }))

	-- Move window
	hl.bind(main_mod .. " + SHIFT + " .. key, hl.dsp.window.move({ direction = direction }))

	-- Move window or move into / out of groups
	hl.bind(main_mod .. " + CTRL + " .. key, hl.dsp.window.move({ direction = direction, group_aware = true }))
end

------ Cycle through windows
-- Cycle to previous window
hl.bind(main_mod .. " + semicolon", hl.dsp.window.cycle_next({ next = false }))

-- Cycle to next window
hl.bind(main_mod .. " + apostrophe", hl.dsp.window.cycle_next())

------ Grouped windows
-- Toggles the current active window into a group
hl.bind(main_mod .. " + SHIFT + T", hl.dsp.group.toggle())

-- Switches to the previous window in a group
hl.bind(main_mod .. " + SHIFT + semicolon", hl.dsp.group.prev())

-- Switches to the next window in a group
hl.bind(main_mod .. " + SHIFT + apostrophe", hl.dsp.group.next())

------ Adjust split ratio (repeat when held)
-- Decrease split ratio
hl.bind(main_mod .. " + CTRL + semicolon", hl.dsp.layout("splitratio -0.01"), { repeating = true })

-- Increase split ratio
hl.bind(main_mod .. " + CTRL + apostrophe", hl.dsp.layout("splitratio +0.01"), { repeating = true })

------ Move/resize windows
-- Move window with LMB
hl.bind(main_mod .. " + mouse:272", hl.dsp.window.drag(), { mouse = true })

-- Resize window with RMB
hl.bind(main_mod .. " + mouse:273", hl.dsp.window.resize(), { mouse = true })

------------ Workspace keybinds ------------
-- Switch workspaces in current workspace group
local group_size = 10
local keypad_keys = { "87", "88", "89", "83", "84", "85", "79", "80", "81", "90" }

-- Import split-monitor-workspaces library
local smw = require("plugins.split-monitor-workspaces")

-- Initialize the library
smw.setup({
	-- Number of workspaces assigned to each monitor
	workspace_count = group_size,

	-- Do not create persistent workspaces
	enable_persistent_workspaces = false,
})

for workspace = 1, group_size do
	-- Number keys
	hl.bind(main_mod .. " + " .. workspace % group_size, smw.workspace(workspace))
	hl.bind(main_mod .. " + SHIFT + " .. workspace % group_size, smw.move_to_workspace(workspace))

	-- Keypad numbers
	hl.bind(main_mod .. " + code:" .. keypad_keys[workspace], smw.workspace(workspace))
	hl.bind(main_mod .. " + SHIFT + code:" .. keypad_keys[workspace], smw.move_to_workspace(workspace))
end

------ Scroll through workspaces
-- Scroll to previous workspace
hl.bind(main_mod .. " + mouse_down", smw.workspace("-1"))

-- Scroll to next workspace
hl.bind(main_mod .. " + mouse_up", smw.workspace("+1"))

-- Move window to previous workspace
hl.bind(main_mod .. " + SHIFT + mouse_down", smw.move_to_workspace("-1"))

-- Move window to next workspace
hl.bind(main_mod .. " + SHIFT + mouse_up", smw.move_to_workspace("+1"))

------ Switch between workspace groups
-- Switch to previous workspace group
hl.bind(main_mod .. " + minus", hl.dsp.focus({ workspace = "-10" }))

-- Switch to next workspace group
hl.bind(main_mod .. " + equal", hl.dsp.focus({ workspace = "+10" }))

-- Move window to previous workspace group
hl.bind(main_mod .. " + SHIFT + minus", hl.dsp.window.move({ workspace = "-10" }))

-- Move window to next workspace group
hl.bind(main_mod .. " + SHIFT + equal", hl.dsp.window.move({ workspace = "+10" }))

------ Empty workspace
hl.bind(main_mod .. " + BACKSPACE", smw.workspace("empty"))
hl.bind(main_mod .. " + SHIFT + BACKSPACE", smw.move_to_workspace("empty"))

------ Special workspace
-- Declare the name of the special workspace
local special_name = "scratch"

-- Toggle special workspace
hl.bind(main_mod .. " + grave", hl.dsp.workspace.toggle_special(special_name))

-- Toggle window into/out of special workspace
hl.bind(main_mod .. " + SHIFT + grave", function()
	if hl.get_active_special_workspace() and hl.get_active_special_workspace().name == "special:" .. special_name then
		hl.dispatch(hl.dsp.window.move({ workspace = "+0" }))
	else
		hl.dispatch(hl.dsp.window.move({ workspace = "special:" .. special_name, follow = false }))
	end
end)
