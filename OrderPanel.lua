local _, ns = ...

local ROW = { height = 26, gap = 2 }
local LIST_PADDING = 6
local LIST_BACKDROP = {
	bgFile = "Interface\\Buttons\\WHITE8x8",
	edgeFile = "Interface\\Tooltips\\UI-Tooltip-Border",
	edgeSize = 12,
	insets = { left = 3, right = 3, top = 3, bottom = 3 },
}
local UNKNOWN_ICON = 134400
local MOVE_UP, MOVE_DOWN = -1, 1

local panel = CreateFrame("Frame")
local rows = {}
local showRanks = false
local lastMovedID

local function DisplayName(action)
	if action.title then return action.title end
	if type(action.label) == "string" then return action.label end
	return C_Spell.GetSpellName(action.spell) or action.id
end

local function DisplayIcon(action)
	if type(action.icon) ~= "function" and action.icon then return action.icon end
	if action.kind == "spell" then return C_Spell.GetSpellTexture(action.spell) or UNKNOWN_ICON end
	return UNKNOWN_ICON
end

local function FormatRank(rank)
	return ("%g"):format(rank)
end

local Refresh

local function ApplyTypedRank(box)
	local action = box:GetParent().action
	if ns.SetRank(action, tonumber(box:GetText())) then lastMovedID = action.id end
	Refresh()
end

local function CreateArrow(row, direction, texturePrefix)
	local arrow = CreateFrame("Button", nil, row)
	arrow:SetSize(20, 20)
	arrow:SetNormalTexture(texturePrefix .. "-Up")
	arrow:SetPushedTexture(texturePrefix .. "-Down")
	arrow:SetDisabledTexture(texturePrefix .. "-Disabled")
	arrow:SetHighlightTexture("Interface\\Buttons\\UI-Common-MouseHilight", "ADD")
	arrow:SetScript("OnClick", function()
		ns.MoveAction(row.action, direction)
		lastMovedID = row.action.id
		Refresh()
	end)
	return arrow
end

local function CreateRankBox(row)
	local box = CreateFrame("EditBox", nil, row, "InputBoxTemplate")
	box:SetSize(60, 20)
	box:SetAutoFocus(false)
	box:SetScript("OnEnterPressed", function(self) self:ClearFocus() end)
	box:SetScript("OnEscapePressed", function(self)
		self:SetText(FormatRank(ns.RankOf(row.action)))
		self:ClearFocus()
	end)
	box:SetScript("OnEditFocusLost", ApplyTypedRank)
	return box
end

local function ShowToggleTooltip(toggle)
	GameTooltip:SetOwner(toggle, "ANCHOR_RIGHT")
	GameTooltip:SetText("Show in the menu")
	GameTooltip:AddLine("Untick to hide this action. It stays in this list so you can bring it back.", 1, 1, 1, true)
	GameTooltip:Show()
end

local function CreateShowToggle(row)
	local toggle = CreateFrame("CheckButton", nil, row, "UICheckButtonTemplate")
	toggle:SetSize(24, 24)
	toggle:SetScript("OnClick", function(self)
		ns.SetHidden(row.action, not self:GetChecked())
		Refresh()
	end)
	toggle:SetScript("OnEnter", ShowToggleTooltip)
	toggle:SetScript("OnLeave", GameTooltip_Hide)
	return toggle
end

local function CreateRowShade(row, layer, r, g, b, alpha)
	local shade = row:CreateTexture(nil, layer)
	shade:SetAllPoints()
	shade:SetColorTexture(r, g, b, alpha)
	shade:Hide()
	return shade
end

local function CreateRow(index)
	local row = CreateFrame("Frame", nil, panel.list)
	row:SetHeight(ROW.height)
	row:SetPoint("TOPLEFT", LIST_PADDING, -LIST_PADDING - (index - 1) * (ROW.height + ROW.gap))
	row:SetPoint("RIGHT", -LIST_PADDING, 0)
	row:EnableMouse(true)

	row.stripe = CreateRowShade(row, "BACKGROUND", 1, 1, 1, 0.04)
	row.stripe:SetShown(index % 2 == 0)
	row.moved = CreateRowShade(row, "BORDER", 1, 0.82, 0, 0.15)
	row.hover = CreateRowShade(row, "BORDER", 1, 1, 1, 0.08)
	row:SetScript("OnEnter", function() row.hover:Show() end)
	row:SetScript("OnLeave", function() row.hover:Hide() end)

	row.shown = CreateShowToggle(row)
	row.shown:SetPoint("LEFT", 0, 0)

	row.up = CreateArrow(row, MOVE_UP, "Interface\\Buttons\\Arrow-Up")
	row.up:SetPoint("LEFT", row.shown, "RIGHT", 2, 0)
	row.down = CreateArrow(row, MOVE_DOWN, "Interface\\Buttons\\Arrow-Down")
	row.down:SetPoint("LEFT", row.up, "RIGHT", 2, 0)

	row.icon = row:CreateTexture(nil, "ARTWORK")
	row.icon:SetSize(20, 20)
	row.icon:SetPoint("LEFT", row.down, "RIGHT", 8, 0)
	row.icon:SetTexCoord(0.07, 0.93, 0.07, 0.93)

	row.name = row:CreateFontString(nil, "ARTWORK", "GameFontHighlight")
	row.name:SetPoint("LEFT", row.icon, "RIGHT", 8, 0)
	row.name:SetWidth(200)
	row.name:SetJustifyH("LEFT")

	row.rank = CreateRankBox(row)
	row.rank:SetPoint("LEFT", row.name, "RIGHT", 12, 0)

	row.id = row:CreateFontString(nil, "ARTWORK", "GameFontDisableSmall")
	row.id:SetPoint("LEFT", row.rank, "RIGHT", 12, 0)
	row.id:SetJustifyH("LEFT")
	return row
end

local function RowAt(index)
	rows[index] = rows[index] or CreateRow(index)
	return rows[index]
end

local function FillRow(row, action, index, count)
	row.action = action
	local hidden = ns.IsHidden(action)
	row.shown:SetChecked(not hidden)
	row.icon:SetTexture(DisplayIcon(action))
	row.icon:SetDesaturated(hidden)
	row.name:SetText(DisplayName(action))
	row.name:SetFontObject(hidden and "GameFontDisable" or "GameFontHighlight")
	row.up:SetEnabled(index > 1)
	row.down:SetEnabled(index < count)
	row.rank:SetShown(showRanks)
	row.rank:SetText(FormatRank(ns.RankOf(action)))
	row.id:SetShown(showRanks)
	row.id:SetText(action.id .. (ns.IsRankChanged(action) and ("  (default " .. FormatRank(action.rank) .. ")") or ""))
	row.moved:SetShown(action.id == lastMovedID)
	row:Show()
end

Refresh = function()
	local ordered = ns.ActionsInRankOrder()
	for index, action in ipairs(ordered) do
		FillRow(RowAt(index), action, index, #ordered)
	end
	for index = #ordered + 1, #rows do
		rows[index]:Hide()
	end
	panel.list:SetHeight(2 * LIST_PADDING + #ordered * (ROW.height + ROW.gap) - ROW.gap)
end

local title = panel:CreateFontString(nil, "ARTWORK", "GameFontNormalLarge")
title:SetPoint("TOPLEFT", 16, -16)
title:SetText("Action order")

local hint = panel:CreateFontString(nil, "ARTWORK", "GameFontHighlightSmall")
hint:SetPoint("TOPLEFT", title, "BOTTOMLEFT", 0, -8)
hint:SetPoint("RIGHT", -16, 0)
hint:SetJustifyH("LEFT")
hint:SetText("The top action sits next to the item in the list, or leftmost in the icon row. "
	.. "Untick an action to hide it from the menu. "
	.. "Show ranks to edit the numbers directly; addons place their actions by rank.")

local ranksToggle = CreateFrame("CheckButton", nil, panel, "UICheckButtonTemplate")
ranksToggle:SetPoint("TOPLEFT", hint, "BOTTOMLEFT", -4, -8)
ranksToggle:SetScript("OnClick", function(self)
	showRanks = self:GetChecked()
	Refresh()
end)

local ranksLabel = panel:CreateFontString(nil, "ARTWORK", "GameFontHighlight")
ranksLabel:SetPoint("LEFT", ranksToggle, "RIGHT", 2, 0)
ranksLabel:SetText("Show ranks")

local reset = CreateFrame("Button", nil, panel, "UIPanelButtonTemplate")
reset:SetSize(120, 22)
reset:SetPoint("LEFT", ranksLabel, "RIGHT", 24, 0)
reset:SetText("Reset order")
reset:SetScript("OnClick", function()
	ns.ResetRanks()
	lastMovedID = nil
	Refresh()
end)

panel.list = CreateFrame("Frame", nil, panel, "BackdropTemplate")
panel.list:SetPoint("TOPLEFT", ranksToggle, "BOTTOMLEFT", 4, -8)
panel.list:SetPoint("RIGHT", -16, 0)
panel.list:SetBackdrop(LIST_BACKDROP)
panel.list:SetBackdropColor(0, 0, 0, 0.35)
panel.list:SetBackdropBorderColor(0.6, 0.6, 0.6, 1)

panel:SetScript("OnShow", Refresh)
panel:SetScript("OnHide", function() lastMovedID = nil end)

function ns.RegisterOrderPanel(category)
	Settings.RegisterCanvasLayoutSubcategory(category, panel, "Action order")
end
