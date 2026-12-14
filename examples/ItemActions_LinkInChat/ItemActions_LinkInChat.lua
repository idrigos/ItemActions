if not ItemActions then return end

local function LinkInChat(item)
	if not ChatEdit_InsertLink(item.link) then ChatFrame_OpenChat(item.link) end
end

ItemActions.RegisterAction({
	id = "ItemActions_LinkInChat:Link",
	rank = 100,
	label = "Link in chat",
	icon = "Interface\\Icons\\INV_Misc_Note_01",
	matches = function(item) return item.link ~= nil end,
	run = LinkInChat,
})
