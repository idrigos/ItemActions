if not (Auctionator and Auctionator.API and Auctionator.API.v1) then return end

local API = Auctionator.API.v1
local CALLER = "ItemActions"
local SHOPPING_LIST = "ItemActions"
local ICON = "Interface\\AddOns\\Auctionator\\Images\\Logo"

local function IsAuctionHouseOpen()
	return (AuctionHouseFrame ~= nil and AuctionHouseFrame:IsShown())
		or (AuctionFrame ~= nil and AuctionFrame:IsShown())
end

local function SearchString(item)
	return API.ConvertToSearchString(CALLER, { searchString = item.name, isExact = true })
end

local function ShoppingListItems()
	local ok, items = pcall(API.GetShoppingListItems, CALLER, SHOPPING_LIST)
	return ok and items or {}
end

local function IsOnShoppingList(item)
	return tContains(ShoppingListItems(), SearchString(item))
end

local function ToggleOnShoppingList(item)
	if IsOnShoppingList(item) then
		API.DeleteShoppingListItem(CALLER, SHOPPING_LIST, SearchString(item))
		return
	end
	local items = ShoppingListItems()
	items[#items + 1] = SearchString(item)
	API.CreateShoppingList(CALLER, SHOPPING_LIST, items)
end

ItemActions.RegisterAction({
	id = "ItemActions:AuctionatorSearch",
	rank = 70,
	label = "Search auction house",
	icon = ICON,
	matches = function(item) return item.name ~= nil and IsAuctionHouseOpen() end,
	run = function(item) API.MultiSearchExact(CALLER, { item.name }) end,
})

ItemActions.RegisterAction({
	id = "ItemActions:AuctionatorShoppingList",
	rank = 71,
	title = "Add to shopping list",
	label = function(item)
		return IsOnShoppingList(item) and "Remove from shopping list" or "Add to shopping list"
	end,
	icon = ICON,
	matches = function(item) return item.name ~= nil end,
	run = ToggleOnShoppingList,
})
