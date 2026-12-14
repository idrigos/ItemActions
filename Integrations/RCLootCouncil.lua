if not RCLootCouncil then return end

ItemActions.RegisterAction({
	id = "ItemActions:RCLootCouncilAdd",
	order = 90,
	label = "Add to loot council",
	icon = "Interface\\AddOns\\RCLootCouncil\\Media\\logo",
	matches = function(item) return item.link ~= nil and RCLootCouncil.isMasterLooter end,
	run = function(item) RCLootCouncil:ChatCmdAdd({ item.link }) end,
})
