local ADDON, ns = ...

local function ToggleDebug()
	ns.debugOn = not ns.debugOn
	ns.Print("debug", ns.debugOn and "on" or "off")
	local version, build, _, interface = GetBuildInfo()
	ns.Debug("client", version, build, "interface", interface)
end

local function PrintUsage()
	ns.Print("hover a bag item and press your " .. ADDON .. " key (Key Bindings > AddOns), or Alt + right-click it.")
end

SLASH_ITEMACTIONS1 = "/itemactions"
SlashCmdList.ITEMACTIONS = function(message)
	if message == "debug" then
		ToggleDebug()
	else
		PrintUsage()
	end
end
