local ADDON, ns = ...

local DEFAULTS = { iconsOnly = false, ranks = {}, hidden = {} }

ns.db = CopyTable(DEFAULTS)

local function LoadSavedVariables()
	ItemActionsDB = ItemActionsDB or {}
	for key, value in pairs(DEFAULTS) do
		if ItemActionsDB[key] == nil then
			ItemActionsDB[key] = type(value) == "table" and CopyTable(value) or value
		end
	end
	ns.db = ItemActionsDB
end

local function SetIconsOnly(value)
	ns.db.iconsOnly = value
	ns.CloseMenu()
end

local function RegisterSettingsPanel()
	local category = Settings.RegisterVerticalLayoutCategory(ADDON)
	local iconsOnly = Settings.RegisterProxySetting(category, "ItemActions_IconsOnly", Settings.VarType.Boolean,
		"Icons only", DEFAULTS.iconsOnly, function() return ns.db.iconsOnly end, SetIconsOnly)
	Settings.CreateCheckbox(category, iconsOnly,
		"Show only the action icons, in a row above the item, instead of a list with names.")
	ns.settingsCategory = category
	ns.RegisterOrderPanel(category)
	ns.RegisterAboutPanel(category)
	Settings.RegisterAddOnCategory(category)
end

local loader = CreateFrame("Frame")
loader:RegisterEvent("ADDON_LOADED")
loader:SetScript("OnEvent", function(self, _, name)
	if name ~= ADDON then return end
	self:UnregisterEvent("ADDON_LOADED")
	LoadSavedVariables()
	RegisterSettingsPanel()
end)
