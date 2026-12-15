local _, ns = ...

local ROW = { width = 150, height = 22, gap = 1 }
local ICON = { size = 32, gap = 2 }
local UNKNOWN_ICON = 134400
local USABLE_LOOK = { iconColor = WHITE_FONT_COLOR, labelColor = HIGHLIGHT_FONT_COLOR, desaturated = false }
local UNUSABLE_LOOK = { iconColor = { r = 1, g = 0.1, b = 0.1 }, labelColor = RED_FONT_COLOR, desaturated = false }
local SECURE_ATTRIBUTES = { "type", "spell", "target-bag", "target-slot", "macrotext" }

local menu = CreateFrame("Frame", "ItemActionsMenu", UIParent)
menu:SetSize(1, 1)
menu:SetFrameStrata("DIALOG")
menu:EnableMouse(true)
menu:Hide()

local shown = { bag = nil, slot = nil, itemID = nil, owner = nil }

function ns.CloseMenu()
	if menu:IsShown() and not InCombatLockdown() then menu:Hide() end
end

local escapeCloser = CreateFrame("Button", "ItemActionsMenuEscape", menu)
escapeCloser:SetScript("OnClick", ns.CloseMenu)

menu:SetScript("OnShow", function(self)
	SetOverrideBindingClick(self, true, "ESCAPE", escapeCloser:GetName())
end)
menu:SetScript("OnHide", ClearOverrideBindings)

local function ShowNameTooltip(entry)
	entry.slot:LockHighlight()
	if not ns.db.iconsOnly or not entry.labelText then return end
	GameTooltip:SetOwner(entry, "ANCHOR_TOP")
	GameTooltip:SetText(entry.labelText)
	GameTooltip:Show()
end

local function HideOwnTooltip(entry)
	entry.slot:UnlockHighlight()
	if GameTooltip:GetOwner() == entry then GameTooltip:Hide() end
end

local function OnFiringPress(entry, _, down)
	if (down == true) ~= GetCVarBool("ActionButtonUseKeyDown") then return end
	if entry.action.kind == "run" then xpcall(entry.action.run, geterrorhandler(), entry.item) end
	ns.CloseMenu()
end

local function CreateIconSlot(entry)
	local slot = CreateFrame("Button", nil, entry)
	slot:EnableMouse(false)

	slot.icon = slot:CreateTexture(nil, "ARTWORK")
	slot.icon:SetAllPoints()
	slot.icon:SetTexCoord(0.07, 0.93, 0.07, 0.93)

	local highlight = slot:CreateTexture(nil, "HIGHLIGHT")
	highlight:SetAllPoints()
	highlight:SetColorTexture(1, 0.82, 0, 0.25)
	slot:SetHighlightTexture(highlight)

	ns.SkinIconSlot(slot)
	return slot
end

local function CreateEntry(index)
	local entry = CreateFrame("Button", "ItemActionsEntry" .. index, menu, "SecureActionButtonTemplate")
	entry:RegisterForClicks("AnyUp", "AnyDown")

	local background = entry:CreateTexture(nil, "BACKGROUND")
	background:SetAllPoints()
	background:SetColorTexture(0, 0, 0, 0.85)

	local highlight = entry:CreateTexture(nil, "HIGHLIGHT")
	highlight:SetAllPoints()
	highlight:SetColorTexture(1, 0.82, 0, 0.25)

	entry.slot = CreateIconSlot(entry)

	entry.label = entry:CreateFontString(nil, "ARTWORK", "GameFontHighlightSmall")
	entry.label:SetPoint("LEFT", entry.slot, "RIGHT", 6, 0)
	entry.label:SetPoint("RIGHT", -6, 0)
	entry.label:SetJustifyH("LEFT")

	entry:SetScript("OnEnter", ShowNameTooltip)
	entry:SetScript("OnLeave", HideOwnTooltip)
	entry:SetScript("PostClick", OnFiringPress)
	return entry
end

local entries = {}

local function EntryAt(index)
	entries[index] = entries[index] or CreateEntry(index)
	return entries[index]
end

local function PlaceInIconRow(entry, index, count)
	local rowWidth = count * ICON.size + (count - 1) * ICON.gap
	entry:SetSize(ICON.size, ICON.size)
	entry:SetPoint("BOTTOMLEFT", menu, "BOTTOM", -rowWidth / 2 + (index - 1) * (ICON.size + ICON.gap), 0)
	entry.slot:SetSize(ICON.size - 2, ICON.size - 2)
	entry.slot:SetPoint("CENTER")
	entry.label:Hide()
end

local function PlaceInList(entry, index)
	entry:SetSize(ROW.width, ROW.height)
	entry:SetPoint("BOTTOM", menu, "BOTTOM", 0, (index - 1) * (ROW.height + ROW.gap))
	entry.slot:SetSize(ROW.height - 4, ROW.height - 4)
	entry.slot:SetPoint("LEFT", 2, 0)
	entry.label:Show()
end

local function PlaceEntry(entry, index, count)
	entry:ClearAllPoints()
	entry.slot:ClearAllPoints()
	if ns.db.iconsOnly then
		PlaceInIconRow(entry, index, count)
	else
		PlaceInList(entry, index)
	end
	ns.ReskinIconSlot(entry.slot)
end

local function ResolveFor(item, value, fallback)
	if type(value) ~= "function" then return value end
	local ok, result = xpcall(value, geterrorhandler(), item)
	if ok then return result end
	return fallback
end

local function LabelAndIcon(action, item)
	local label = ResolveFor(item, action.label, action.id)
	local icon = ResolveFor(item, action.icon, UNKNOWN_ICON)
	if action.kind ~= "spell" then return label or action.id, icon or UNKNOWN_ICON end
	local spell = C_Spell.GetSpellInfo(action.spell)
	return label or spell.name, icon or spell.iconID
end

local function MacroText(action, item)
	local ok, text = xpcall(action.macro, geterrorhandler(), item)
	return ok and text or nil
end

local function ArmSecureAction(entry, action, item)
	for _, attribute in ipairs(SECURE_ATTRIBUTES) do
		entry:SetAttribute(attribute, nil)
	end
	if action.kind == "spell" then
		entry:SetAttribute("type", "spell")
		entry:SetAttribute("spell", action.spell)
		entry:SetAttribute("target-bag", item.bag)
		entry:SetAttribute("target-slot", item.slot)
	elseif action.kind == "macro" then
		entry:SetAttribute("type", "macro")
		entry:SetAttribute("macrotext", MacroText(action, item))
	end
end

local function ApplyLook(entry, base, style)
	local iconColor = style.iconColor or base.iconColor
	local labelColor = style.labelColor or base.labelColor
	local desaturated = style.desaturated
	if desaturated == nil then desaturated = base.desaturated end
	entry.slot.icon:SetVertexColor(iconColor.r, iconColor.g, iconColor.b)
	entry.slot.icon:SetDesaturated(desaturated)
	entry.label:SetTextColor(labelColor.r, labelColor.g, labelColor.b)
end

local function FillEntry(entry, action, item)
	ArmSecureAction(entry, action, item)
	local label, icon = LabelAndIcon(action, item)
	entry.action, entry.item, entry.labelText = action, item, label
	entry.label:SetText(label)
	entry.slot.icon:SetTexture(icon)
	ApplyLook(entry, ns.IsUsable(action, item) and USABLE_LOOK or UNUSABLE_LOOK, ns.StyleOf(action, item))
end

local function SizeMenuTo(count)
	if ns.db.iconsOnly then
		menu:SetSize(count * ICON.size + (count - 1) * ICON.gap, ICON.size)
	else
		menu:SetSize(ROW.width, count * ROW.height + (count - 1) * ROW.gap)
	end
end

local function ShowEntries(actions, item)
	SizeMenuTo(#actions)
	for index, action in ipairs(actions) do
		local entry = EntryAt(index)
		PlaceEntry(entry, index, #actions)
		FillEntry(entry, action, item)
		entry:Show()
	end
	for index = #actions + 1, #entries do
		entries[index]:Hide()
	end
end

local function AnchorAbove(owner)
	menu:ClearAllPoints()
	if owner and owner.GetCenter and owner:GetCenter() then
		menu:SetPoint("BOTTOM", owner, "TOP", 0, 4)
	else
		local x, y = GetCursorPosition()
		local scale = UIParent:GetEffectiveScale()
		menu:SetPoint("BOTTOM", UIParent, "BOTTOMLEFT", x / scale, y / scale + 12)
	end
end

local function FittingActions(item)
	ns.Debug("item:", item.itemID, item.name, "quality", item.quality, "class", item.classID, item.subclassID,
		"count", item.count)
	local fitting = {}
	for _, verdict in ipairs(ns.JudgeActions(ns.ShownActionsInRankOrder(), item, IsPlayerSpell)) do
		ns.Debug("  ", verdict.action.id, "known:", verdict.known, "fits:", verdict.fits)
		if verdict.fits then fitting[#fitting + 1] = verdict.action end
	end
	return fitting
end

function ns.OpenMenu(bag, slot, owner)
	if InCombatLockdown() then
		ns.Warn("can't open in combat.")
		return
	end
	ns.Debug("open bag", bag, "slot", slot, "owner", ns.FrameName(owner))
	if not bag or not slot then return end

	local item = ns.ReadItem(bag, slot)
	local actions = FittingActions(item)
	if #actions == 0 then
		ns.Warn("no actions you know fit this item.")
		return
	end

	AnchorAbove(owner)
	ShowEntries(actions, item)
	shown.bag, shown.slot, shown.itemID, shown.owner = bag, slot, item.itemID, owner
	menu:Show()
end

function ns.ToggleMenu(bag, slot, owner)
	if menu:IsShown() then
		ns.CloseMenu()
	else
		ns.OpenMenu(bag, slot, owner)
	end
end

local function IsTogglingClickOnShownItem(button)
	return ns.IsPlainAltRightClick(button) and shown.owner ~= nil and shown.owner:IsMouseOver()
end

local CLOSE_WHEN = {
	PLAYER_REGEN_DISABLED = function() return true end,
	BAG_UPDATE_DELAYED = function() return ns.SlotItemID(shown.bag, shown.slot) ~= shown.itemID end,
	GLOBAL_MOUSE_DOWN = function(button)
		return not menu:IsMouseOver() and not IsTogglingClickOnShownItem(button)
	end,
}

local closer = CreateFrame("Frame")
for event in pairs(CLOSE_WHEN) do
	closer:RegisterEvent(event)
end
closer:SetScript("OnEvent", function(_, event, ...)
	if menu:IsShown() and CLOSE_WHEN[event](...) then ns.CloseMenu() end
end)
