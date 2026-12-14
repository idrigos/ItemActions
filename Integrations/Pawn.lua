if not (PawnUI_SetCompareItemAndShow and PawnCanItemHaveStats) then return end

local COMPARED_ITEM_SLOT = 2

ItemActions.RegisterAction({
	id = "ItemActions:PawnCompare",
	order = 80,
	label = "Compare in Pawn",
	icon = "Interface\\AddOns\\Pawn\\Textures\\PawnIcon",
	matches = function(item) return item.link ~= nil and PawnCanItemHaveStats(item.link) end,
	run = function(item) PawnUI_SetCompareItemAndShow(COMPARED_ITEM_SLOT, item.link) end,
})
