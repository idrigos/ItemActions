local ADDON, ns = ...

local NOT_PUBLISHED = "Not published yet"
local TEXTURES = "Interface\\AddOns\\" .. ADDON .. "\\Textures\\"
local LINKS = {
	{ name = "GitHub", icon = TEXTURES .. "LinkGitHub", url = "https://github.com/idrigos/ItemActions" },
	{ name = "CurseForge", icon = TEXTURES .. "LinkCurseForge", url = nil },
	{ name = "Wago", icon = TEXTURES .. "LinkWago", url = "https://addons.wago.io/addons/itemactions" },
}

local panel = CreateFrame("Frame")

local function KeepShowing(box, text)
	if box:GetText() ~= text then
		box:SetText(text)
		box:HighlightText()
	end
end

local function CreateCopyBox(url, label)
	local box = CreateFrame("EditBox", nil, panel, "InputBoxTemplate")
	box:SetSize(360, 20)
	box:SetPoint("LEFT", label, "RIGHT", 12, 0)
	box:SetAutoFocus(false)
	local function FillOnceLaidOut(self)
		if not self:GetLeft() then return end
		self:SetScript("OnUpdate", nil)
		self:SetText("")
		self:SetText(url)
		self:SetCursorPosition(0)
	end
	box:SetScript("OnShow", function(self) self:SetScript("OnUpdate", FillOnceLaidOut) end)
	box:SetScript("OnTextChanged", function(self, userInput)
		if userInput then KeepShowing(self, url) end
	end)
	box:SetScript("OnEditFocusGained", function(self) self:HighlightText() end)
	box:SetScript("OnEditFocusLost", function(self) self:SetCursorPosition(0) end)
	box:SetScript("OnEnterPressed", function(self) self:ClearFocus() end)
	box:SetScript("OnEscapePressed", function(self) self:ClearFocus() end)
end

local function CreateNotPublishedText(label)
	local text = panel:CreateFontString(nil, "ARTWORK", "GameFontDisable")
	text:SetPoint("LEFT", label, "RIGHT", 12, 0)
	text:SetText(NOT_PUBLISHED)
end

local function CreateLinkRow(link, anchor)
	local icon = panel:CreateTexture(nil, "ARTWORK")
	icon:SetSize(24, 24)
	icon:SetPoint("TOPLEFT", anchor, "BOTTOMLEFT", 0, -12)
	icon:SetTexture(link.icon)
	icon:SetDesaturated(link.url == nil)

	local label = panel:CreateFontString(nil, "ARTWORK", "GameFontNormal")
	label:SetPoint("LEFT", icon, "RIGHT", 8, 0)
	label:SetWidth(100)
	label:SetJustifyH("LEFT")
	label:SetText(link.name)

	if link.url then
		CreateCopyBox(link.url, label)
	else
		CreateNotPublishedText(label)
	end
	return icon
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
