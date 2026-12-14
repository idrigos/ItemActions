if not Gargul then return end

local ICON = "Interface\\AddOns\\Gargul\\Assets\\Buttons\\minimap"

local function CanBeRolledOut(item)
	return item.link ~= nil and IsInGroup()
end

ItemActions.RegisterAction({
	id = "ItemActions:GargulRollOff",
	order = 91,
	label = "Roll off with Gargul",
	icon = ICON,
	matches = CanBeRolledOut,
	run = function(item) Gargul.MasterLooterUI:draw(item.link) end,
})

ItemActions.RegisterAction({
	id = "ItemActions:GargulAward",
	order = 92,
	label = "Award with Gargul",
	icon = ICON,
	matches = CanBeRolledOut,
	run = function(item) Gargul.Interface.Award.Award:draw(item.link) end,
})
