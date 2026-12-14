if not Scrap then return end

local function IsMarkedJunk(item)
	return Scrap:IsJunk(item.itemID, item.bag, item.slot)
end

ItemActions.RegisterAction({
	id = "ItemActions:Scrap",
	order = 60,
	label = function(item) return IsMarkedJunk(item) and "Unmark junk" or "Mark as junk" end,
	icon = "Interface\\Icons\\INV_Misc_Coin_01",
	matches = function(item) return item.itemID ~= nil end,
	run = function(item) Scrap:ToggleJunk(item.itemID) end,
})
