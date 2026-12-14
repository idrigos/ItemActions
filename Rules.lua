local _, ns = ...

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

local RULES = {
	{ spellID = SPELL.DISENCHANT, fits = IsDisenchantable },
	{ spellID = SPELL.COMPREHEND_SCROLL, fits = IsUndecipheredScroll },
	{ spellID = SPELL.PICK_LOCK, fits = IsLockbox },
	{ spellID = SPELL.PROSPECTING, fits = IsProspectableStack },
	{ spellID = SPELL.MILLING, fits = IsMillableStack },
}

function ns.JudgeRules(item, knowsSpell)
	local verdicts = {}
	for i, rule in ipairs(RULES) do
		verdicts[i] = { spellID = rule.spellID, known = knowsSpell(rule.spellID), fits = rule.fits(item) }
	end
	return verdicts
end
