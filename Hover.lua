local _, ns = ...

BINDING_HEADER_ITEMACTIONS = "ItemActions"
BINDING_NAME_ITEMACTIONS_OPEN = "Show actions for hovered bag item"

local hovered = { bag = nil, slot = nil, owner = nil }
local hookedOwners = {}

local function IsPlainAltRightClick(button)
	return button == "RightButton" and IsAltKeyDown() and not IsShiftKeyDown() and not IsControlKeyDown()
end

local function OpenOnAltRightClick(owner, button)
	ns.Debug("click", button, "alt", IsAltKeyDown(), "on", ns.FrameName(owner),
		"hovered owner matches:", hovered.owner == owner)
	if IsPlainAltRightClick(button) and hovered.owner == owner then
		ns.OpenMenu(hovered.bag, hovered.slot, owner)
	end
end

local function HookClicks(owner)
	if not owner or hookedOwners[owner] or InCombatLockdown() then return end
	if owner.IsObjectType and owner:IsObjectType("Button") then
		owner:HookScript("OnClick", OpenOnAltRightClick)
		hookedOwners[owner] = true
		ns.Debug("hooked clicks on", ns.FrameName(owner))
	end
end

hooksecurefunc(GameTooltip, "SetBagItem", function(tooltip, bag, slot)
	hovered.bag, hovered.slot, hovered.owner = bag, slot, tooltip:GetOwner()
	HookClicks(hovered.owner)
end)

local function BagSlotOf(frame)
	local bag = (frame.GetBagID and frame:GetBagID()) or (frame.GetBag and frame:GetBag()) or frame.bagID or frame.bag
	local slot = (frame.GetSlotIndex and frame:GetSlotIndex()) or (frame.GetID and frame:GetID())
	if type(bag) == "number" and type(slot) == "number" and slot > 0 then return bag, slot end
end

local function BagSlotUnderMouse()
	local frame = GetMouseFoci()[1]
	for _ = 1, 2 do
		if not frame then return end
		local bag, slot = BagSlotOf(frame)
		if bag then return bag, slot, frame end
		frame = frame:GetParent()
	end
end

local function IsTooltipStillOnHovered()
	local owner = hovered.owner
	return owner ~= nil and GameTooltip:IsShown() and GameTooltip:GetOwner() == owner and owner:IsMouseOver()
end

function ItemActions_OpenHovered()
	ns.Debug("key: last hovered bag", hovered.bag, "slot", hovered.slot, "owner", ns.FrameName(hovered.owner),
		"tooltip still on it:", IsTooltipStillOnHovered())
	if IsTooltipStillOnHovered() then
		ns.OpenMenu(hovered.bag, hovered.slot, hovered.owner)
		return
	end
	local bag, slot, frame = BagSlotUnderMouse()
	ns.Debug("key: under mouse bag", bag, "slot", slot, "frame", ns.FrameName(frame))
	if bag then ns.OpenMenu(bag, slot, frame) end
end
