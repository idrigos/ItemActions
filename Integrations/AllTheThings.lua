if not (AllTheThings and AllTheThings.CreatePopoutForSearch) then return end

ItemActions.RegisterAction({
	id = "ItemActions:AllTheThings",
	rank = 95,
	label = "Show in AllTheThings",
	icon = "Interface\\AddOns\\AllTheThings\\assets\\logo_32x32",
	matches = function(item) return item.link ~= nil end,
	run = function(item) AllTheThings.CreatePopoutForSearch(item.link) end,
})
