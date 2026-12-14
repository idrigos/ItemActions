local ADDON, ns = ...

local NOT_PUBLISHED = "Not published yet"
local LINKS = {
	{ name = "GitHub", url = "https://github.com/dobergit/ItemActions" },
	{ name = "CurseForge", url = nil },
	{ name = "Wago", url = nil },
}

local panel = CreateFrame("Frame")

local function KeepShowing(box, text)
	if box:GetText() ~= text then
		box:SetText(text)
		box:HighlightText()
	end
end

local function CreateLinkRow(link, anchor)
	local label = panel:CreateFontString(nil, "ARTWORK", "GameFontNormal")
	label:SetPoint("TOPLEFT", anchor, "BOTTOMLEFT", 0, -14)
	label:SetWidth(100)
	label:SetJustifyH("LEFT")
	label:SetText(link.name)

	local text = link.url or NOT_PUBLISHED
	local box = CreateFrame("EditBox", nil, panel, "InputBoxTemplate")
	box:SetSize(360, 20)
	box:SetPoint("LEFT", label, "RIGHT", 12, 0)
	box:SetAutoFocus(false)
	box:SetEnabled(link.url ~= nil)
	box:SetScript("OnShow", function(self)
		self:SetText(text)
		self:SetCursorPosition(0)
	end)
	box:SetScript("OnTextChanged", function(self) KeepShowing(self, text) end)
	box:SetScript("OnEditFocusGained", function(self) self:HighlightText() end)
	box:SetScript("OnEnterPressed", function(self) self:ClearFocus() end)
	box:SetScript("OnEscapePressed", function(self) self:ClearFocus() end)
	return label
end

local title = panel:CreateFontString(nil, "ARTWORK", "GameFontNormalLarge")
title:SetPoint("TOPLEFT", 16, -16)
title:SetText(ADDON .. " " .. (C_AddOns.GetAddOnMetadata(ADDON, "Version") or ""))

local notes = panel:CreateFontString(nil, "ARTWORK", "GameFontHighlight")
notes:SetPoint("TOPLEFT", title, "BOTTOMLEFT", 0, -8)
notes:SetPoint("RIGHT", -16, 0)
notes:SetJustifyH("LEFT")
notes:SetText(C_AddOns.GetAddOnMetadata(ADDON, "Notes") or "")

local linksTitle = panel:CreateFontString(nil, "ARTWORK", "GameFontNormalLarge")
linksTitle:SetPoint("TOPLEFT", notes, "BOTTOMLEFT", 0, -20)
linksTitle:SetText("Links")

local copyHint = panel:CreateFontString(nil, "ARTWORK", "GameFontHighlightSmall")
copyHint:SetPoint("TOPLEFT", linksTitle, "BOTTOMLEFT", 0, -6)
copyHint:SetText("Click an address to select it, then press Ctrl+C to copy it.")

local previous = copyHint
for _, link in ipairs(LINKS) do
	previous = CreateLinkRow(link, previous)
end

function ns.RegisterAboutPanel(category)
	Settings.RegisterCanvasLayoutSubcategory(category, panel, "About")
end
