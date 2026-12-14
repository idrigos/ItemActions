local ADDON, ns = ...

local Masque = LibStub and LibStub("Masque", true)
local group = Masque and Masque:Group(ADDON)
local skinnedWidth = {}

function ns.SkinIconSlot(slot)
	if not group then return end
	group:AddButton(slot, { Icon = slot.icon, Highlight = slot:GetHighlightTexture() }, "Action")
end

function ns.ReskinIconSlot(slot)
	if not group or skinnedWidth[slot] == slot:GetWidth() then return end
	skinnedWidth[slot] = slot:GetWidth()
	group:ReSkin(slot)
end
