local _, ns = ...

local function TooltipTexts(bag, slot)
	local texts = {}
	local tooltip = C_TooltipInfo.GetBagItem(bag, slot)
	for _, line in ipairs(tooltip and tooltip.lines or {}) do
		if line.leftText then texts[line.leftText] = true end
	end
	return texts
end

function ns.SlotItemID(bag, slot)
	local info = C_Container.GetContainerItemInfo(bag, slot)
	return info and info.itemID
end

function ns.ReadItem(bag, slot)
	local info = C_Container.GetContainerItemInfo(bag, slot)
	if not info then return nil end
	local name, _, quality, _, _, _, _, _, _, _, _, classID, subclassID =
		C_Item.GetItemInfo(info.hyperlink or info.itemID)
	local tooltip = TooltipTexts(bag, slot)
	return {
		bag = bag,
		slot = slot,
		itemID = info.itemID,
		link = info.hyperlink,
		count = info.stackCount or 1,
		name = name,
		quality = quality,
		classID = classID,
		subclassID = subclassID,
		isLockbox = tooltip[LOCKED] == true,
		isProspectable = tooltip[ITEM_PROSPECTABLE] == true,
		isMillable = tooltip[ITEM_MILLABLE] == true,
	}
end
