if not Scrap then return end

local function IsMarkedJunk(item)
	return Scrap:IsJunk(item.itemID, item.bag, item.slot)
end

local function IsQuestItem(item)
	return item.classID == Enum.ItemClass.Questitem or item.bindType == Enum.ItemBind.Quest or item.startsQuest
end

local function IsSafeToMark(item)
	return item.sellPrice > 0 and not IsQuestItem(item)
end

ItemActions.RegisterAction({
	id = "ItemActions:Scrap",
	rank = 60,
	title = "Mark as junk",
	label = function(item) return IsMarkedJunk(item) and "Unmark junk" or "Mark as junk" end,
	icon = "Interface\\Icons\\INV_Misc_Coin_01",
	matches = function(item) return IsMarkedJunk(item) or IsSafeToMark(item) end,
	run = function(item) Scrap:ToggleJunk(item.itemID) end,
})
