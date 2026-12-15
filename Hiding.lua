local _, ns = ...

function ns.IsHidden(action)
	return ns.db.hidden[action.id] == true
end

function ns.SetHidden(action, hidden)
	ns.db.hidden[action.id] = hidden or nil
end

function ns.ShownActionsInRankOrder()
	local shown = {}
	for _, action in ipairs(ns.ActionsInRankOrder()) do
		if not ns.IsHidden(action) then shown[#shown + 1] = action end
	end
	return shown
end
