local _, ns = ...

local function Overrides()
	return ns.db.ranks
end

local function IsFiniteNumber(value)
	return type(value) == "number" and value == value and value ~= math.huge and value ~= -math.huge
end

function ns.RankOf(action)
	return Overrides()[action.id] or action.rank
end

function ns.IsRankChanged(action)
	return Overrides()[action.id] ~= nil
end

local function ComesFirst(a, b)
	local rankA, rankB = ns.RankOf(a), ns.RankOf(b)
	if rankA ~= rankB then return rankA < rankB end
	return a.sequence < b.sequence
end

function ns.ActionsInRankOrder()
	local ordered = { unpack(ns.RegisteredActions()) }
	table.sort(ordered, ComesFirst)
	return ordered
end

function ns.SetRank(action, rank)
	if not IsFiniteNumber(rank) then return false end
	Overrides()[action.id] = rank ~= action.rank and rank or nil
	return true
end

local function IndexOf(list, wanted)
	for index, value in ipairs(list) do
		if value == wanted then return index end
	end
end

function ns.MoveAction(action, step)
	local ordered = ns.ActionsInRankOrder()
	local neighbour = ordered[IndexOf(ordered, action) + step]
	if not neighbour then return end
	local mine, theirs = ns.RankOf(action), ns.RankOf(neighbour)
	ns.SetRank(action, mine == theirs and theirs + step / 2 or theirs)
	ns.SetRank(neighbour, mine)
end

function ns.ResetRanks()
	wipe(Overrides())
end
