-- ItemActions: a minimal list of actions above a bag item.
--
-- How it finds the item, without depending on any bag addon:
--   Almost every bag addon (and Blizzard's bags) calls GameTooltip:SetBagItem(bag, slot)
--   when you hover a slot. We hook that to know which bag/slot is under the mouse.
-- How it opens:
--   * a keybind (Key Bindings > AddOns > ItemActions) while hovering an item, works everywhere
--   * Alt + right-click on the item (hooked on whatever button showed the tooltip)
-- How it casts:
--   Each list entry is a SecureActionButton running "/cast <Spell>" + "/use <bag> <slot>".
--   Your click on the list entry is the hardware event the game requires.

local ADDON = ...

-------------------------------------------------------------------------------
-- Config
-------------------------------------------------------------------------------
local ROW_WIDTH  = 150
local ROW_HEIGHT = 22
local MAX_BTNS   = 6
local ICON_SIZE  = 32 -- icons-only mode
local ICON_GAP   = 2
local OPEN_ON_ALT_RIGHTCLICK = true

-- Saved per account in ItemActionsDB (see the .toc); filled in on ADDON_LOADED.
local DEFAULTS = { iconsOnly = false }
local db = CopyTable(DEFAULTS)

BINDING_HEADER_ITEMACTIONS = "ItemActions"
_G["BINDING_NAME_ITEMACTIONS_OPEN"] = "Show actions for hovered bag item"

-- /itemactions debug toggles this: every open attempt prints where it stopped.
local debugOn = false
local function Dbg(...)
	if debugOn then print("|cff88ccffItemActions|r", ...) end
end
local function FrameName(f)
	return f and (f.GetName and f:GetName() or tostring(f)) or "nil"
end

-------------------------------------------------------------------------------
-- Settings (Options > AddOns > ItemActions)
-------------------------------------------------------------------------------
local onSettingChanged -- set once the action list exists: closes it so the new layout applies

local function RegisterSettings()
	local category = Settings.RegisterVerticalLayoutCategory("ItemActions")
	local variable, label = "ItemActions_IconsOnly", "Icons only"
	local tooltip = "Show only the action icons, in a row above the item, instead of a list with names."
	local function Get() return db.iconsOnly end
	local function Set(value)
		db.iconsOnly = value
		if onSettingChanged then onSettingChanged() end
	end

	local setting
	if Settings.RegisterProxySetting then
		setting = Settings.RegisterProxySetting(category, variable, Settings.VarType.Boolean, label,
			DEFAULTS.iconsOnly, Get, Set)
	else -- older Settings API: the setting holds its own value
		setting = Settings.RegisterAddOnSetting(category, label, variable, Settings.VarType.Boolean,
			DEFAULTS.iconsOnly)
		setting:SetValue(Get())
		Settings.SetOnValueChangedCallback(variable, function(_, _, value) Set(value) end)
	end
	;(Settings.CreateCheckbox or Settings.CreateCheckBox)(category, setting, tooltip)
	Settings.RegisterAddOnCategory(category)
end

local loader = CreateFrame("Frame")
loader:RegisterEvent("ADDON_LOADED")
loader:SetScript("OnEvent", function(self, _, name)
	if name ~= ADDON then return end
	self:UnregisterEvent("ADDON_LOADED")
	ItemActionsDB = ItemActionsDB or {}
	for k, v in pairs(DEFAULTS) do
		if ItemActionsDB[k] == nil then ItemActionsDB[k] = v end
	end
	db = ItemActionsDB

	if not (Settings and Settings.RegisterVerticalLayoutCategory) then
		print("|cffffd200ItemActions|r: this client has no Settings panel API; options unavailable.")
		return
	end
	local ok, err = pcall(RegisterSettings)
	if not ok then print("|cffffd200ItemActions|r: couldn't add the settings panel:", err) end
end)

-------------------------------------------------------------------------------
-- Item helpers
-------------------------------------------------------------------------------
local function GetSlotInfo(bag, slot)
	if C_Container and C_Container.GetContainerItemInfo then
		local info = C_Container.GetContainerItemInfo(bag, slot)
		if info then return info.itemID, info.hyperlink, info.stackCount or 1 end
	elseif GetContainerItemInfo then
		local _, count, _, _, _, _, link, _, _, itemID = GetContainerItemInfo(bag, slot)
		return itemID, link, count or 1
	end
end

local scanTip = CreateFrame("GameTooltip", "ItemActionsScanTip", nil, "GameTooltipTemplate")
local function IsLocked(bag, slot)
	scanTip:SetOwner(WorldFrame, "ANCHOR_NONE")
	scanTip:ClearLines()
	scanTip:SetBagItem(bag, slot)
	for i = 2, scanTip:NumLines() do
		local fs = _G["ItemActionsScanTipTextLeft" .. i]
		if fs and fs:GetText() == LOCKED then return true end
	end
	return false
end

-- The Forever client has the modern API (C_Item / C_Spell) and lacks the old globals;
-- keep the globals as a fallback for older clients.
local GetItemInfo = (C_Item and C_Item.GetItemInfo) or GetItemInfo

-- Returns the spell's name, icon and ID, or nil if the client can't resolve the name.
local function SpellInfo(spell)
	if C_Spell and C_Spell.GetSpellInfo then
		local info = C_Spell.GetSpellInfo(spell)
		if info then return info.name, info.iconID, info.spellID end
	elseif GetSpellInfo then
		local name, _, icon, _, _, _, spellID = GetSpellInfo(spell)
		return name, icon, spellID
	end
end

local function Knows(spell)
	local name, _, spellID = SpellInfo(spell)
	if not name then return false end
	if spellID and IsPlayerSpell then return IsPlayerSpell(spellID) end
	return true
end

-------------------------------------------------------------------------------
-- Rules: which actions fit which item. Add your own here.
-------------------------------------------------------------------------------
local RULES = {
	{
		spell = "Disenchant",
		test = function(it)
			return (it.classID == 2 or it.classID == 4) and it.quality and it.quality >= 2 and it.quality <= 4
		end,
	},
	{
		spell = "Comprehend Scroll",
		test = function(it)
			-- Undeciphered Forever scrolls are named like "Scroll: KEEP CLEF FOCI"
			return it.name and it.name:find("^Scroll: ") ~= nil
		end,
	},
	{
		spell = "Pick Lock",
		test = function(it) return IsLocked(it.bag, it.slot) end,
	},
	{
		spell = "Prospecting",
		test = function(it)
			return it.classID == 7 and it.count >= 5 and it.name and it.name:find("Ore") ~= nil
		end,
	},
	{
		spell = "Milling",
		test = function(it)
			return it.classID == 7 and it.subclassID == 9 and it.count >= 5
		end,
	},
}

local function ActionsFor(bag, slot)
	local itemID, link, count = GetSlotInfo(bag, slot)
	if not itemID then return {} end
	local name, _, quality, _, _, _, _, _, _, _, _, classID, subclassID = GetItemInfo(link or itemID)
	local it = {
		bag = bag, slot = slot, itemID = itemID, count = count,
		name = name, quality = quality, classID = classID, subclassID = subclassID,
	}
	Dbg("item:", itemID, name, "quality", quality, "class", classID, subclassID, "count", count)
	local out = {}
	for _, rule in ipairs(RULES) do
		local knows = Knows(rule.spell)
		local fits = rule.test(it) and true or false
		Dbg("  ", rule.spell, "known:", knows, "fits:", fits)
		if knows and fits then
			out[#out + 1] = rule.spell
		end
	end
	return out, itemID
end

-------------------------------------------------------------------------------
-- The action list
-------------------------------------------------------------------------------
local panel = CreateFrame("Frame", "ItemActionsFrame", UIParent)
panel:SetSize(1, 1)
panel:SetFrameStrata("DIALOG")
panel:Hide()
tinsert(UISpecialFrames, "ItemActionsFrame") -- Escape closes it

local useKeyDown = GetCVarBool and GetCVarBool("ActionButtonUseKeyDown")

local buttons = {}
for i = 1, MAX_BTNS do
	local b = CreateFrame("Button", "ItemActionsButton" .. i, panel, "SecureActionButtonTemplate")
	b:RegisterForClicks("AnyUp", "AnyDown")

	local bg = b:CreateTexture(nil, "BACKGROUND")
	bg:SetAllPoints()
	bg:SetColorTexture(0, 0, 0, 0.85)

	local hl = b:CreateTexture(nil, "HIGHLIGHT")
	hl:SetAllPoints()
	hl:SetColorTexture(1, 0.82, 0, 0.25)

	b.icon = b:CreateTexture(nil, "ARTWORK")
	b.icon:SetTexCoord(0.07, 0.93, 0.07, 0.93)

	b.text = b:CreateFontString(nil, "ARTWORK", "GameFontHighlightSmall")
	b.text:SetPoint("LEFT", b.icon, "RIGHT", 6, 0)
	b.text:SetPoint("RIGHT", -6, 0)
	b.text:SetJustifyH("LEFT")

	-- In icons-only mode the name is gone, so show it on hover.
	b:SetScript("OnEnter", function(self)
		if not db.iconsOnly or not self.spell then return end
		GameTooltip:SetOwner(self, "ANCHOR_TOP")
		GameTooltip:SetText(self.spell)
		GameTooltip:Show()
	end)
	b:SetScript("OnLeave", function(self)
		if GameTooltip:GetOwner() == self then GameTooltip:Hide() end
	end)

	b:SetScript("PostClick", function(_, _, down)
		-- Close only on the press that actually fired the action.
		if (down and true or false) == (useKeyDown and true or false) and not InCombatLockdown() then
			panel:Hide()
		end
	end)

	buttons[i] = b
end

-- Size and place the i-th of n shown buttons for the current mode, relative to the panel,
-- which sits just above the item.
local function LayoutButton(btn, i, n)
	btn:ClearAllPoints()
	btn.icon:ClearAllPoints()
	if db.iconsOnly then
		-- A horizontal row of icons, centred over the item.
		local rowWidth = n * ICON_SIZE + (n - 1) * ICON_GAP
		btn:SetSize(ICON_SIZE, ICON_SIZE)
		btn:SetPoint("BOTTOMLEFT", panel, "BOTTOM", -rowWidth / 2 + (i - 1) * (ICON_SIZE + ICON_GAP), 0)
		btn.icon:SetPoint("TOPLEFT", 1, -1)
		btn.icon:SetPoint("BOTTOMRIGHT", -1, 1)
		btn.text:Hide()
	else
		-- A vertical list; the first action sits closest to the item and it grows upward.
		btn:SetSize(ROW_WIDTH, ROW_HEIGHT)
		btn:SetPoint("BOTTOM", panel, "BOTTOM", 0, (i - 1) * (ROW_HEIGHT + 1))
		btn.icon:SetSize(ROW_HEIGHT - 4, ROW_HEIGHT - 4)
		btn.icon:SetPoint("LEFT", 2, 0)
		btn.text:Show()
	end
end

onSettingChanged = function()
	if panel:IsShown() and not InCombatLockdown() then panel:Hide() end
end

local current = { bag = nil, slot = nil, itemID = nil }

local function Message(text)
	UIErrorsFrame:AddMessage("ItemActions: " .. text, 1, 0.3, 0.3)
end

function ItemActions_Open(bag, slot, owner)
	if InCombatLockdown() then Message("can't open in combat.") return end
	Dbg("open bag", bag, "slot", slot, "owner", FrameName(owner))
	if not bag or not slot then return end

	local actions, itemID = ActionsFor(bag, slot)
	if #actions == 0 then Message("no actions you know fit this item.") return end

	useKeyDown = GetCVarBool and GetCVarBool("ActionButtonUseKeyDown")
	panel:ClearAllPoints()
	if owner and owner.GetCenter and owner:GetCenter() then
		panel:SetPoint("BOTTOM", owner, "TOP", 0, 4)
	else
		local x, y = GetCursorPosition()
		local sc = UIParent:GetEffectiveScale()
		panel:SetPoint("BOTTOM", UIParent, "BOTTOMLEFT", x / sc, y / sc + 12)
	end

	local n = math.min(#actions, MAX_BTNS)
	for i, btn in ipairs(buttons) do
		if i <= n then
			local spell = actions[i]
			LayoutButton(btn, i, n)
			btn:SetAttribute("type", "macro")
			btn:SetAttribute("macrotext", "/cast " .. spell .. "\n/use " .. bag .. " " .. slot)
			btn.spell = spell
			btn.text:SetText(spell)
			btn.icon:SetTexture((select(2, SpellInfo(spell))))
			btn:Show()
		else
			btn:Hide()
		end
	end

	current.bag, current.slot, current.itemID = bag, slot, itemID
	panel:Show()
end

-------------------------------------------------------------------------------
-- Finding the hovered item (bag-addon independent)
-------------------------------------------------------------------------------
local hovered = { bag = nil, slot = nil, owner = nil }
local hookedOwners = {}

local function OnItemClick(self, button)
	if not OPEN_ON_ALT_RIGHTCLICK then return end
	Dbg("click", button, "alt", IsAltKeyDown(), "on", FrameName(self), "hovered owner matches:", hovered.owner == self)
	if button == "RightButton" and IsAltKeyDown() and not IsShiftKeyDown() and not IsControlKeyDown()
		and hovered.owner == self then
		ItemActions_Open(hovered.bag, hovered.slot, self)
	end
end

local function TryHookOwner(owner)
	if not owner or hookedOwners[owner] or InCombatLockdown() then return end
	if owner.IsObjectType and owner:IsObjectType("Button") and owner.HookScript then
		owner:HookScript("OnClick", OnItemClick)
		hookedOwners[owner] = true
		Dbg("hooked clicks on", FrameName(owner))
	end
end

hooksecurefunc(GameTooltip, "SetBagItem", function(tip, bag, slot)
	hovered.bag, hovered.slot, hovered.owner = bag, slot, tip:GetOwner()
	TryHookOwner(hovered.owner)
end)

-- Fallback for bag addons that draw their own tooltips: probe the frame under the mouse.
local function ProbeMouseFocus()
	local f = (GetMouseFoci and GetMouseFoci()[1]) or (GetMouseFocus and GetMouseFocus())
	for _ = 1, 2 do
		if not f then return end
		local bag = (f.GetBagID and f:GetBagID()) or (f.GetBag and f:GetBag()) or f.bagID or f.bag
		local slot = (f.GetSlotIndex and f:GetSlotIndex()) or (f.GetID and f:GetID())
		if type(bag) == "number" and type(slot) == "number" and slot > 0 then
			return bag, slot, f
		end
		f = f.GetParent and f:GetParent()
	end
end

function ItemActions_OpenHovered()
	local owner = hovered.owner
	Dbg("key: last hovered bag", hovered.bag, "slot", hovered.slot, "owner", FrameName(owner),
		"tooltip shown", GameTooltip:IsShown(), "tooltip owner matches", GameTooltip:GetOwner() == owner,
		"mouse over owner", owner and owner:IsMouseOver() or false)
	if owner and GameTooltip:IsShown() and GameTooltip:GetOwner() == owner and owner:IsMouseOver() then
		ItemActions_Open(hovered.bag, hovered.slot, owner)
		return
	end
	local bag, slot, f = ProbeMouseFocus()
	Dbg("key: probe under mouse found bag", bag, "slot", slot, "frame", FrameName(f))
	if bag then ItemActions_Open(bag, slot, f) end
end

-------------------------------------------------------------------------------
-- Closing
-------------------------------------------------------------------------------
local events = CreateFrame("Frame")
events:RegisterEvent("PLAYER_REGEN_DISABLED")  -- fires just before combat lockdown
events:RegisterEvent("BAG_UPDATE_DELAYED")
events:RegisterEvent("GLOBAL_MOUSE_DOWN")
events:SetScript("OnEvent", function(_, event)
	if not panel:IsShown() then return end
	if event == "PLAYER_REGEN_DISABLED" then
		panel:Hide()
	elseif event == "BAG_UPDATE_DELAYED" then
		-- The item moved or was consumed: never cast on whatever is in that slot now.
		local itemID = GetSlotInfo(current.bag, current.slot)
		if itemID ~= current.itemID and not InCombatLockdown() then panel:Hide() end
	elseif event == "GLOBAL_MOUSE_DOWN" then
		for _, b in ipairs(buttons) do
			if b:IsShown() and b:IsMouseOver() then return end
		end
		if not InCombatLockdown() then panel:Hide() end
	end
end)

SLASH_ITEMACTIONS1 = "/itemactions"
SlashCmdList.ITEMACTIONS = function(msg)
	if msg == "debug" then
		debugOn = not debugOn
		print("|cffffd200ItemActions|r debug", debugOn and "on" or "off")
		if debugOn then
			local version, build, _, toc = GetBuildInfo()
			Dbg("client", version, build, "interface", toc)
			Dbg("APIs: GetSpellInfo", GetSpellInfo ~= nil, "C_Spell", C_Spell ~= nil,
				"C_Container", C_Container ~= nil, "GetMouseFoci", GetMouseFoci ~= nil)
		end
		return
	end
	print("|cffffd200ItemActions|r: hover a bag item and press your ItemActions key (Key Bindings > AddOns),"
		.. " or Alt + right-click it.")
end
