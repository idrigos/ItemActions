local ADDON, ns = ...

local function ToggleDebug()
	ns.debugOn = not ns.debugOn
	ns.Print("debug", ns.debugOn and "on" or "off")
	local version, build, _, interface = GetBuildInfo()
	ns.Debug("client", version, build, "interface", interface)
end

local function PrintUsage()
	ns.Print("hover a bag item and press your " .. ADDON .. " key (Key Bindings > AddOns), or Alt + right-click it.")
	ns.Print("/itemactions opens the settings, /itemactions debug toggles debug output.")
end

local function OpenSettings()
	if InCombatLockdown() then
		ns.Warn("settings can't open in combat.")
		return
	end
	Settings.OpenToCategory(ns.settingsCategory:GetID())
end

local COMMANDS = {
	[""] = OpenSettings,
	debug = ToggleDebug,
	help = PrintUsage,
}

SLASH_ITEMACTIONS1 = "/itemactions"
SlashCmdList.ITEMACTIONS = function(message)
	local command = COMMANDS[strtrim(message):lower()] or PrintUsage
	command()
end
