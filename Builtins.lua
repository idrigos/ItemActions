local SPELL = {
	DISENCHANT = 13262,
	COMPREHEND_SCROLL = 1296017,
	PICK_LOCK = 1804,
	PROSPECTING = 31252,
	MILLING = 51005,
}

local MIN_STACK_TO_PROCESS = 5

local function IsDisenchantable(item)
	return (item.classID == Enum.ItemClass.Weapon or item.classID == Enum.ItemClass.Armor)
		and item.quality ~= nil
		and item.quality >= Enum.ItemQuality.Uncommon
		and item.quality <= Enum.ItemQuality.Epic
end

local function MeetsRequirements(item)
	return not item.hasUnmetRequirement
end

local function IsUndecipheredScroll(item)
	return item.name ~= nil and item.name:find("^Scroll: ") ~= nil
end

local function IsLockbox(item)
	return item.isLockbox
end

local function IsProspectableStack(item)
	return item.isProspectable and item.count >= MIN_STACK_TO_PROCESS
end

local function IsMillableStack(item)
	return item.isMillable and item.count >= MIN_STACK_TO_PROCESS
end

local BUILTINS = {
	{ id = "ItemActions:Disenchant", spell = SPELL.DISENCHANT, matches = IsDisenchantable },
	{
		id = "ItemActions:ComprehendScroll",
		spell = SPELL.COMPREHEND_SCROLL,
		matches = IsUndecipheredScroll,
		usable = MeetsRequirements,
	},
	{ id = "ItemActions:PickLock", spell = SPELL.PICK_LOCK, matches = IsLockbox, usable = MeetsRequirements },
	{ id = "ItemActions:Prospecting", spell = SPELL.PROSPECTING, matches = IsProspectableStack },
	{ id = "ItemActions:Milling", spell = SPELL.MILLING, matches = IsMillableStack },
}

local function ClientHasSpell(spellID)
	return C_Spell.GetSpellInfo(spellID) ~= nil
end

for index, action in ipairs(BUILTINS) do
	action.rank = index * 10
	if ClientHasSpell(action.spell) then ItemActions.RegisterAction(action) end
end
