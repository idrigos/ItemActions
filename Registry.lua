local _, ns = ...

local KINDS = { "spell", "macro", "run" }

local actions = {}
local byId = {}
local registrations = 0

local function Refuse(message)
	error("ItemActions.RegisterAction: " .. message, 0)
end

local function IsOneOf(value, ...)
	local actual = type(value)
	for index = 1, select("#", ...) do
		if actual == select(index, ...) then return true end
	end
	return false
end

local function KindOf(action)
	local found
	for _, kind in ipairs(KINDS) do
		if action[kind] ~= nil then
			if found then Refuse(("action %q sets both %s and %s; give exactly one."):format(action.id, found, kind)) end
			found = kind
		end
	end
	if not found then Refuse(("action %q needs one of spell, macro or run."):format(action.id)) end
	return found
end

local function Validate(action)
	if type(action) ~= "table" then Refuse("expected an action table.") end
	if type(action.id) ~= "string" or action.id == "" then Refuse("the action needs a non-empty string id.") end
	if byId[action.id] then Refuse(("an action with id %q is already registered."):format(action.id)) end
	if type(action.matches) ~= "function" then Refuse(("action %q needs a matches(item) function."):format(action.id)) end
	local kind = KindOf(action)
	if kind == "spell" and type(action.spell) ~= "number" then
		Refuse(("action %q: spell must be a spell ID."):format(action.id))
	end
	if kind ~= "spell" and type(action[kind]) ~= "function" then
		Refuse(("action %q: %s must be a function(item)."):format(action.id, kind))
	end
	if kind ~= "spell" and action.label == nil then
		Refuse(("action %q needs a label; only spell actions take the spell's name."):format(action.id))
	end
	if action.label ~= nil and not IsOneOf(action.label, "string", "function") then
		Refuse(("action %q: label must be a string or a function(item)."):format(action.id))
	end
	if type(action.label) == "function" and type(action.title) ~= "string" then
		Refuse(("action %q has a label function, so it needs a title string for the settings list."):format(action.id))
	end
	if action.title ~= nil and type(action.title) ~= "string" then
		Refuse(("action %q: title must be a string."):format(action.id))
	end
	if action.icon ~= nil and not IsOneOf(action.icon, "number", "string", "function") then
		Refuse(("action %q: icon must be a texture path, a file ID or a function(item)."):format(action.id))
	end
	if action.usable ~= nil and type(action.usable) ~= "function" then
		Refuse(("action %q: usable must be a function(item)."):format(action.id))
	end
	if action.style ~= nil and type(action.style) ~= "function" then
		Refuse(("action %q: style must be a function(item)."):format(action.id))
	end
	if action.emptySlots ~= nil and type(action.emptySlots) ~= "boolean" then
		Refuse(("action %q: emptySlots must be true or false."):format(action.id))
	end
	if type(action.rank) ~= "number" then
		Refuse(("action %q needs a numeric rank; lower ranks come first."):format(action.id))
	end
	return kind
end

local function Copy(action, kind)
	return {
		id = action.id,
		kind = kind,
		label = action.label,
		title = action.title,
		icon = action.icon,
		rank = action.rank,
		emptySlots = action.emptySlots == true,
		sequence = registrations,
		matches = action.matches,
		usable = action.usable,
		style = action.style,
		spell = action.spell,
		macro = action.macro,
		run = action.run,
	}
end

ItemActions = {
	API_VERSION = 1,
}

function ItemActions.RegisterAction(action)
	local valid, kindOrRefusal = pcall(Validate, action)
	if not valid then error(kindOrRefusal, 2) end
	local kind = kindOrRefusal
	registrations = registrations + 1
	local registered = Copy(action, kind)
	actions[#actions + 1] = registered
	byId[registered.id] = registered
end

function ItemActions.UnregisterAction(id)
	local registered = byId[id]
	if not registered then return false end
	byId[id] = nil
	for index, action in ipairs(actions) do
		if action == registered then
			table.remove(actions, index)
			break
		end
	end
	return true
end

local function Matches(action, item)
	local ok, fits = xpcall(action.matches, geterrorhandler(), item)
	return ok and fits and true or false
end

function ns.IsUsable(action, item)
	if not action.usable then return true end
	local ok, usable = xpcall(action.usable, geterrorhandler(), item)
	return not ok or usable ~= false
end

local NO_STYLE = {}

function ns.StyleOf(action, item)
	if not action.style then return NO_STYLE end
	local ok, style = xpcall(action.style, geterrorhandler(), item)
	return ok and type(style) == "table" and style or NO_STYLE
end

function ns.RegisteredActions()
	return actions
end

function ns.JudgeActions(orderedActions, item, knowsSpell)
	local verdicts = {}
	for index, action in ipairs(orderedActions) do
		local known = action.kind ~= "spell" or knowsSpell(action.spell)
		local applies = known and (action.emptySlots or not item.isEmpty)
		verdicts[index] = { action = action, known = known, fits = applies and Matches(action, item) }
	end
	return verdicts
end
