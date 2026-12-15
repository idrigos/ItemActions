# ItemActions

A minimal WoW: Forever addon: hover a bag item and get a small menu of the actions that fit it, right above the item. Other addons can add their own actions to it.

Built in:

- **Disenchant**: uncommon to epic weapons and armour
- **Comprehend Scroll**: undeciphered Forever scrolls (`Scroll: …`)
- **Pick Lock**: locked items

Comprehend Scroll and Pick Lock show tinted red when the item's tooltip says you don't meet its requirement yet, such as *Requires Comprehension (15)*.
- **Prospecting**: stacks of 5+ prospectable ore
- **Milling**: stacks of 5+ millable herbs

A built-in spell is only registered on clients that have it, so Prospecting and Milling don't appear on Forever or Classic Era, and Comprehend Scroll only appears on Forever.

Spell actions only show when your character knows the spell.

## Usage

- Bind a key under *Key Bindings → AddOns → ItemActions*, hover an item and press it, or
- Alt + right-click the item.

Pressing the key or Alt + right-clicking the item again closes the menu.

Escape closes just the menu, leaving your bags open. Clicking elsewhere or entering combat also closes it. It can't open in combat.

## Settings

*Options → AddOns → ItemActions*:

- **Icons only**: show just the action icons in a horizontal row above the item; hover an icon for its name.

*Options → AddOns → ItemActions → Action order* lists every registered action. Untick an action's checkbox to hide it from the menu; it stays in the list, greyed out, so you can tick it back. Move one with its up and down arrows; the top action sits next to the item in the list, or leftmost in the icon row. Tick **Show ranks** to see and type each action's rank, its id, and its default when you've changed it. **Reset order** goes back to every addon's own ranks; it doesn't change which actions are hidden. Your changes are saved per action id, so an action you haven't touched keeps the rank its addon gave it.

With [Masque](https://github.com/SFX-WoW/Masque) installed, the action icons follow your Masque skin; pick it under Masque's *ItemActions* group (`/msq`). ItemActions only talks to Masque through LibStub and never bundles it.

*Options → AddOns → ItemActions → About* shows the version and links to the project (GitHub and Wago now; CurseForge once it's published there), each in a box you can click and copy with Ctrl+C.

`/itemactions` opens these settings; `/itemactions help` prints how to use the addon. `/itemactions debug` toggles debug output: each open attempt prints where it stopped.

## Adding your own actions

Add `## OptionalDeps: ItemActions` to your `.toc`, then register actions at load time:

```lua
if not ItemActions then return end

ItemActions.RegisterAction({
	id = "MyAddon:LinkInChat",
	label = "Link in chat",
	rank = 100,
	icon = "Interface\\Icons\\INV_Misc_Note_01",
	matches = function(item) return item.link ~= nil end,
	run = function(item) ChatFrame_OpenChat(item.link) end,
})
```

A full example addon is in [`examples/ItemActions_LinkInChat`](examples/ItemActions_LinkInChat).

An action is a table with:

| Field | Required | Meaning |
|---|---|---|
| `id` | yes | Unique string; prefix it with your addon's name. Registering the same id twice is an error. |
| `matches` | yes | `function(item) → boolean`: whether the action fits this item. |
| `spell` | one of these three | Spell ID to cast on the item. Shown only if the character knows it. |
| `macro` | one of these three | `function(item) → macrotext`, run as a secure macro. |
| `run` | one of these three | `function(item)`, plain Lua run on click. Can't cast spells or use items. |
| `label` | unless `spell` | Text in the menu and the icon tooltip, or `function(item) → text` to vary it per item. Spell actions default to the spell's name. |
| `title` | if `label` is a function | Fixed name shown in the *Action order* settings list, which has no item to pass to a label function. Optional otherwise; defaults to the label or the spell's name. |
| `icon` | no | Texture path or file ID, or `function(item) → texture`. Spell actions default to the spell's icon. |
| `usable` | no | `function(item) → boolean`. Return `false` to show the action tinted red, the way the game marks things you can't use yet (e.g. a skill too low); it stays clickable. |
| `style` | no | `function(item) → { iconColor, labelColor, desaturated }`, each optional. Colours are `{ r, g, b }` tables or color objects such as `RED_FONT_COLOR`. Applied after `usable`, so it can restyle an action freely. |
| `emptySlots` | no | `true` to also be offered on empty bag slots; `matches` then gets an `item` with `isEmpty = true` and only `bag`, `slot`, `count = 0` and `sellPrice = 0` set. Other actions never see empty slots. |
| `rank` | yes | Number, fractions allowed; lower comes first: leftmost in the icon row, next to the item in the list. Equal ranks keep registration order. Built-ins use 10–50 and integrations 60–92; pick a value between two actions to place yours between them. |

`item` is a read-only table: `bag`, `slot`, `isEmpty`, `itemID`, `link`, `count`, `name`, `quality`, `classID`, `subclassID`, `sellPrice` (0 if it can't be sold), `bindType`, `isLockbox`, `isProspectable`, `isMillable`, `startsQuest`, `hasUnmetRequirement` (the tooltip has a red *Requires …* line, such as a skill or level you don't have yet).

`ItemActions.UnregisterAction(id)` removes an action and returns whether it was registered. `ItemActions.API_VERSION` is `1`.

An error inside your `matches`, `macro`, `run`, `label` or `icon` function goes to the game's error handler and doesn't stop the other actions; a failed `label` shows the action's id instead.

## Integrations

Built-in actions that appear when another addon is installed:

- **[Scrap](https://www.curseforge.com/wow/addons/scrap)**: *Mark as junk* / *Unmark junk*, which toggles Scrap's junk mark for that item (every copy of it, as Scrap's own keybind does). Scrap then sells it at the vendor. *Mark as junk* is offered only for items with a sell price that aren't quest items (by Scrap's own quest test), because Scrap deletes marked worthless items by default; *Unmark junk* is always offered for an item that's already marked.
- **[Auctionator](https://www.curseforge.com/wow/addons/auctionator)**: *Search auction house* (exact name, only while the auction house is open) and *Add to / Remove from shopping list*, which keeps an Auctionator shopping list called *ItemActions*. Uses Auctionator's documented `Auctionator.API.v1`.
- **[Pawn](https://www.curseforge.com/wow/addons/pawn)**: *Compare in Pawn* for items Pawn can score, opening Pawn's compare tab against what you have equipped.
- **[RCLootCouncil](https://www.curseforge.com/wow/addons/rclootcouncil)**: *Add to loot council*, only for the master looter; the same as `/rc add <item>`.
- **[Gargul](https://www.curseforge.com/wow/addons/gargul)**: *Roll off with Gargul* and *Award with Gargul* while you're in a group; the same windows Gargul's own item hotkeys open.
- **[AllTheThings](https://www.curseforge.com/wow/addons/all-the-things)**: *Show in AllTheThings*, opening ATT's window for the item: the same as `/att <item link>`.

These only call the other addon's public functions and never include its code.

## How it works

- **Finding the item:** hooks `GameTooltip:SetBagItem(bag, slot)`, which Blizzard's bags and most bag addons call on hover, so it doesn't depend on any one bag addon. Falls back to probing the frame under the mouse (`GetBagID`/`GetID` and similar).
- **Matching:** the item in the slot is read once into a plain value (quality, class, stack size, and whether its tooltip says *Locked*, *Prospectable* or *Millable*). Every action, built-in or not, is a pure check on that value.
- **Casting:** each entry is a `SecureActionButtonTemplate` button. Spell actions use `type = "spell"` with `target-bag` / `target-slot`, so they work by spell ID in any client language. The click on the entry is the hardware event the game requires.
- **Safety:** closes if the item in that slot changes (`BAG_UPDATE_DELAYED`) and before combat lockdown (`PLAYER_REGEN_DISABLED`).

| File | Holds |
|---|---|
| `Log.lua` | chat, debug and error-frame output |
| `Settings.lua` | saved variables and the settings panel |
| `Item.lua` | reading a bag slot into an item value |
| `Registry.lua` | the public `ItemActions` API: registering and judging actions |
| `Ranks.lua` | each action's rank, your saved changes to it, and the resulting order |
| `Hiding.lua` | which actions you've hidden from the menu |
| `OrderPanel.lua` | the *Action order* settings page |
| `AboutPanel.lua` | the *About* settings page: version and links |
| `Textures/` | the addon icon (`Icon.tga`) and the About page's link icons, from Spoken (MIT); see [THIRD_PARTY.md](THIRD_PARTY.md) |
| `logo/` | logo sources: SVGs, the 512 px PNG used on CurseForge and Wago, and the reusable idrigos frame; not packaged |
| `Builtins.lua` | the built-in spell actions, registered through the API |
| `Integrations/*.lua` | one file per supported addon; each does nothing unless that addon is installed |
| `Masque.lua` | optional Masque skinning of the action icons |
| `Menu.lua` | the menu frame: entries, layout, opening and closing |
| `Hover.lua` | knowing which bag slot is hovered; the keybind and Alt + right-click |
| `Commands.lua` | `/itemactions` |

## Install

Copy this folder (the `.toc`, the `.lua` files and `Bindings.xml`) to `World of Warcraft\<Forever client folder>\Interface\AddOns\ItemActions\`, then `/reload` (or log in). Copy `examples/ItemActions_LinkInChat` next to it as its own addon folder if you want the example.

## Status / to verify in game

- [x] Clicking an entry casts the spell on the item
- [x] Item rules match, including Forever scroll names
- [x] Bagnon: keybind and Alt + right-click open the menu
- [ ] Alt + right-click doesn't also use or equip the item (Blizzard bags, Bagnon)
- [ ] `ActionButtonUseKeyDown` on/off: no double casts, menu closes after the cast
- [ ] Pressing the key, or Alt + right-clicking the same item, while the menu is open closes it; Alt + right-click on another item switches to it
- [ ] Action order page: arrows move actions, Show ranks reveals ranks and ids, typed ranks apply, Reset order restores defaults, and the menu follows the new order
- [ ] About page: version and notes show, the GitHub box selects for copying and can't be edited, CurseForge and Wago say *Not published yet*
- [ ] An item whose tooltip has a red *Requires …* line (a scroll above your Comprehension, a lockbox above your Lockpicking) shows its action tinted red, in both layouts
- [ ] `/itemactions` opens the ItemActions settings; `/itemactions help` prints usage; `/itemactions debug` still toggles debug
- [ ] Unticking an action on the Action order page hides it from the menu and greys it in the list; ticking brings it back; it survives `/reload`
- [ ] Icons and rows follow rank order: lowest rank leftmost in the icon row, next to the item in the list
- [x] Masque skins the icons in both layouts, and a skin change applies on the next open
- [x] With Scrap: *Mark as junk* marks the item, reopening shows *Unmark junk*; without Scrap the menu is unchanged
- [x] With Scrap: no *Mark as junk* on quest items or items with no sell price; *Unmark junk* on an item marked with Scrap's own keybind
- [x] Auctionator: search works at the auction house; the shopping-list toggle adds and removes the item
- [ ] Pawn: *Compare in Pawn* opens the compare tab for gear (works), and isn't offered for non-gear such as Stringy Wolf Meat (fixed, retest)
- [ ] RCLootCouncil: *Add to loot council* only as master looter, and adds the item to the session frame
- [ ] Gargul: *Roll off* and *Award* open Gargul's windows while grouped
- [ ] AllTheThings: *Show in AllTheThings* opens ATT's window for the item
- [ ] With EllesmereUI's Quick Actions icon on, its own Alt-click cast catches Alt + right-click on disenchantable and lockable items; the keybind still works

## Releasing

Pushing a tag that starts with `v` runs [`.github/workflows/release.yml`](.github/workflows/release.yml), which packages the addon with the [BigWigs packager](https://github.com/BigWigsMods/packager) and uploads it to CurseForge, Wago and GitHub Releases. The tag becomes the version in the `.toc` and on the About page; an unpackaged copy shows `dev`. A tag containing `beta` or `alpha` uploads as that release type; anything else is a full release.

Add these repository secrets once, under *Settings → Secrets and variables → Actions*:

| Secret | Where to get it |
|---|---|
| `CF_API_TOKEN` | [CurseForge API tokens](https://authors.curseforge.com/#/settings/api-tokens) |
| `WAGO_API_TOKEN` | [Wago API keys](https://addons.wago.io/account/apikeys) |

GitHub Releases use the workflow's own `GITHUB_TOKEN`; nothing to add. The CurseForge upload needs `## X-Curse-Project-ID` in the `.toc`; without it the packager skips CurseForge.

To cut a release:

```sh
git tag v0.1.0-beta1 && git push --tags
```

## Licence

MIT; see [LICENSE](LICENSE). The link icons are third-party; see [THIRD_PARTY.md](THIRD_PARTY.md).
