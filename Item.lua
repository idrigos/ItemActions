local _, ns = ...

local REQUIRES_PREFIX = ITEM_MIN_SKILL:match("^(.-)%%")

local function IsRed(color)
	return color ~= nil and color.r > 0.9 and color.g < 0.3 and color.b < 0.3
end

local function TooltipLines(bag, slot)
	local lines = {}
	local tooltip = C_TooltipInfo.GetBagItem(bag, slot)
	for _, line in ipairs(tooltip and tooltip.lines or {}) do
		if line.leftText then lines[#lines + 1] = { text = line.leftText, isRed = IsRed(line.leftColor) } end
	end
	return lines
end

local function HasLine(lines, text)
	for _, line in ipairs(lines) do
		if line.text == text then return true end
	end
	return false
end

local function HasLineContaining(lines, text)
	for _, line in ipairs(lines) do
		if line.text:find(text, 1, true) then return true end
	end
	return false
end

local function HasUnmetRequirement(lines)
	for _, line in ipairs(lines) do
		if line.isRed and line.text:sub(1, #REQUIRES_PREFIX) == REQUIRES_PREFIX then return true end
	end
	return false
end

function ns.SlotItemID(bag, slot)
	local info = C_Container.GetContainerItemInfo(bag, slot)
	return info and info.itemID
end

local function EmptySlot(bag, slot)
	return {
		bag = bag,
		slot = slot,
		isEmpty = true,
		count = 0,
		sellPrice = 0,
		isLockbox = false,
		isProspectable = false,
		isMillable = false,
		startsQuest = false,
		hasUnmetRequirement = false,
	}
end

function ns.ReadItem(bag, slot)
	local info = C_Container.GetContainerItemInfo(bag, slot)
	if not info then return EmptySlot(bag, slot) end
	local name, _, quality, _, _, _, _, _, _, _, sellPrice, classID, subclassID, bindType =
		C_Item.GetItemInfo(info.hyperlink or info.itemID)
	local tooltip = TooltipLines(bag, slot)
	return {
		bag = bag,
		slot = slot,
		isEmpty = false,
		itemID = info.itemID,
		link = info.hyperlink,
		count = info.stackCount or 1,
		name = name,
		quality = quality,
		classID = classID,
		subclassID = subclassID,
		sellPrice = sellPrice or 0,
		bindType = bindType,
		isLockbox = HasLine(tooltip, LOCKED),
		isProspectable = HasLine(tooltip, ITEM_PROSPECTABLE),
		isMillable = HasLine(tooltip, ITEM_MILLABLE),
		startsQuest = HasLineContaining(tooltip, ITEM_STARTS_QUEST),
		hasUnmetRequirement = HasUnmetRequirement(tooltip),
	}
end
