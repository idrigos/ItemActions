<img src="logo/ItemActions-512.png" alt="ItemActions logo" width="128" align="right">

# ItemActions

Hover a bag item, press a key, and a small menu of every action that fits it opens right above the item. Disenchant, Pick Lock, Comprehend Scroll, search the auction house, mark as junk, and anything other addons add.

For **WoW: Forever**. Download from [CurseForge](https://www.curseforge.com/wow/addons/itemactions), [Wago](https://addons.wago.io/addons/itemactions) or [GitHub Releases](https://github.com/idrigos/ItemActions/releases).

## Screenshots

<p align="center">
  <img src="docs/screenshots/02-list-menu.png" alt="The ItemActions menu above a green item, listing Show in AllTheThings, Compare in Pawn, Add to shopping list, Mark as junk and Disenchant" width="500"><br>
  <em>Every action that fits the item, right above it.</em>
</p>

<table>
  <tr>
    <td align="center" valign="top">
      <img src="docs/screenshots/03-icons-only.png" alt="The same actions as a row of icons above the item" width="400"><br>
      <em>Prefer icons? One toggle.</em>
    </td>
    <td align="center" valign="top">
      <img src="docs/screenshots/04-comprehend-scroll.png" alt="Comprehend Scroll offered on an undeciphered Forever scroll" width="400"><br>
      <em>Comprehend Forever scrolls in one click.</em>
    </td>
  </tr>
  <tr>
    <td align="center" valign="top" colspan="2">
      <img src="docs/screenshots/07-mark-as-junk.png" alt="Mark as junk offered on a grey item" width="350"><br>
      <em>Works with Scrap: mark junk without leaving your bags.</em>
    </td>
  </tr>
  <tr>
    <td align="center" valign="top">
      <img src="docs/screenshots/08-bagnon.png" alt="The menu open over Bagnon's bag window" width="400">
    </td>
    <td align="center" valign="top">
      <img src="docs/screenshots/08-ellesmereui.png" alt="The icon row with the Disenchant tooltip inside EllesmereUI's bag window" width="400">
    </td>
  </tr>
  <tr>
    <td align="center" colspan="2">
      <em>Works with Blizzard's bags, Bagnon, EllesmereUI and most bag addons.</em>
    </td>
  </tr>
</table>

<p align="center">
  <img src="docs/screenshots/09-action-order.png" alt="The Action order settings page with show checkboxes, arrows and ranks" width="700"><br>
  <em>Put actions in your order, hide the ones you don't use, or type exact ranks.</em>
</p>

## What's in the menu

Built in, shown only when your character knows the spell:

- **Disenchant**: uncommon to epic weapons and armour
- **Comprehend Scroll**: undeciphered Forever scrolls (`Scroll: …`)
- **Pick Lock**: lockboxes
- **Prospecting**: stacks of 5+ prospectable ore, on clients that have it
- **Milling**: stacks of 5+ millable herbs, on clients that have it

When an item's tooltip says you don't meet its requirement yet, such as *Requires Comprehension (15)*, its action shows tinted red, the way the game marks things you can't use yet.

With these addons installed, their actions appear too:

- **[Auctionator](https://www.curseforge.com/wow/addons/auctionator)**: *Search auction house* (while it's open) and *Add to / Remove from shopping list*, on a shopping list called *ItemActions*.
- **[Scrap](https://www.curseforge.com/wow/addons/scrap)**: *Mark as junk* / *Unmark junk*, for every copy of the item. Only offered for items with a sell price that aren't quest items, because Scrap deletes marked worthless items by default.
- **[Pawn](https://www.curseforge.com/wow/addons/pawn)**: *Compare in Pawn* for gear.
- **[AllTheThings](https://www.curseforge.com/wow/addons/all-the-things)**: *Show in AllTheThings*.
- **[Gargul](https://www.curseforge.com/wow/addons/gargul)**: *Roll off* and *Award* while you're in a group.
- **[RCLootCouncil](https://www.curseforge.com/wow/addons/rclootcouncil)**: *Add to loot council* when you're the master looter.

ItemActions only calls these addons' public functions and never includes their code.

## How to use

- Bind a key under *Key Bindings → AddOns → ItemActions*, hover an item in your bags and press it, or
- Alt + right-click the item.

Click an action to do it. Pressing the key or Alt + right-clicking the item again closes the menu, and so does Escape, without closing your bags. It also closes when you click elsewhere or enter combat, and it can't open in combat.

It works with Blizzard's bags, Bagnon, EllesmereUI's bags and most bag addons.

## Settings

`/itemactions` opens *Options → AddOns → ItemActions*:

- **Icons only**: show the actions as a row of icons above the item instead of a list with names; hover an icon for its name.
- **Action order**: every action, in the order the menu shows them. Untick one to hide it from the menu, move it with the arrows, or tick **Show ranks** to type exact positions. **Reset order** goes back to the defaults.
- **About**: the version and links to the project.

With [Masque](https://github.com/SFX-WoW/Masque) installed, the action icons follow your Masque skin; pick one under Masque's *ItemActions* group (`/msq`).

`/itemactions help` prints how to use it, and `/itemactions debug` prints why the menu did or didn't open.

## Install

Install it with the CurseForge or Wago app, or download a release and copy the `ItemActions` folder to `World of Warcraft\<Forever client folder>\Interface\AddOns\`, then `/reload`.

---

# For addon developers

Any addon can add its own actions to the menu. ItemActions decides when to show them, in which order, how they look and when the menu closes; you say which items an action fits and what it does.

## A minimal integration

1. In your addon's `.toc`, load after ItemActions when it's installed:

   ```
   ## OptionalDeps: ItemActions
   ```

2. Register your action at load time:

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

That's all: hover any item, open the menu, and *Link in chat* is there. Your addon still works without ItemActions, because the first line returns early when it's missing.

A complete example addon is in [`examples/ItemActions_LinkInChat`](examples/ItemActions_LinkInChat), and every built-in integration in [`Integrations/`](Integrations) is a real one to copy from.

To cast a spell on the item instead, give `spell = <spellID>` in place of `run`; ItemActions casts it through a secure button, shows it only when the character knows it, and takes its name and icon from the spell.

## Action fields

| Field | Required | Meaning |
|---|---|---|
| `id` | yes | Unique string; prefix it with your addon's name. Registering the same id twice is an error. |
| `rank` | yes | Number, fractions allowed. Lower comes first: next to the item in the list, leftmost in the icon row. Equal ranks keep registration order. Built-ins use 10–50 and the built-in integrations 60–95; pick a value between two actions to place yours between them. Players can override it in settings. |
| `matches` | yes | `function(item) → boolean`: whether the action fits this item. |
| `spell` | one of these three | Spell ID to cast on the item. Shown only if the character knows it. |
| `macro` | one of these three | `function(item) → macrotext`, run as a secure macro. |
| `run` | one of these three | `function(item)`, plain Lua run on click. Can't cast spells or use items. |
| `label` | unless `spell` | Text in the menu and the icon tooltip, or `function(item) → text` to vary it per item. Spell actions default to the spell's name. |
| `title` | if `label` is a function | Fixed name for the *Action order* settings list, which has no item to pass to a label function. |
| `icon` | no | Texture path or file ID, or `function(item) → texture`. Spell actions default to the spell's icon. |
| `usable` | no | `function(item) → boolean`. Return `false` to show the action tinted red; it stays clickable. |
| `style` | no | `function(item) → { iconColor, labelColor, desaturated }`, each optional. Colours are `{ r, g, b }` tables or color objects such as `RED_FONT_COLOR`. Applied after `usable`. |
| `emptySlots` | no | `true` to also be offered on empty bag slots; `item` then has `isEmpty = true` and only `bag`, `slot`, `count = 0` and `sellPrice = 0`. Other actions never see empty slots. |

## The item

Every function gets the same read-only `item` table:

`bag`, `slot`, `isEmpty`, `itemID`, `link`, `count` (this stack), `name`, `quality`, `classID`, `subclassID`, `sellPrice` (0 if it can't be sold), `bindType`, `isLockbox`, `isProspectable`, `isMillable`, `startsQuest`, `hasUnmetRequirement` (the tooltip has a red *Requires …* line, such as a skill or level you don't have yet).

## Errors and versions

- Mistakes in a registration, such as a missing `id` or `rank`, or both `spell` and `run`, raise an error that points at your call.
- An error inside your `matches`, `macro`, `run`, `label`, `icon`, `usable` or `style` goes to the game's error handler and doesn't stop the other actions; a failed `label` shows the action's id.
- `ItemActions.UnregisterAction(id)` removes an action and returns whether it was registered.
- `ItemActions.API_VERSION` is `1`.

## How it works

- **Finding the item:** hooks `GameTooltip:SetBagItem(bag, slot)`, which Blizzard's bags and most bag addons call on hover, so it doesn't depend on any one bag addon. Falls back to the frame under the mouse (`GetBagID`/`GetID` and similar).
- **Matching:** the slot is read once into the `item` value; every action, built-in or not, is a check on that value.
- **Casting:** each entry is a `SecureActionButtonTemplate` button. Spell actions use `type = "spell"` with `target-bag` / `target-slot`, so they work by spell ID in any client language. The click on the entry is the hardware event the game requires.
- **Safety:** the menu closes if the item in that slot changes (`BAG_UPDATE_DELAYED`) and before combat lockdown (`PLAYER_REGEN_DISABLED`).

| File | Holds |
|---|---|
| `Log.lua` | chat, debug and error-frame output |
| `Settings.lua` | saved variables and the settings panel |
| `Item.lua` | reading a bag slot into the item value |
| `Registry.lua` | the public `ItemActions` API: registering and judging actions |
| `Ranks.lua` | each action's rank, the player's changes to it, and the resulting order |
| `Hiding.lua` | which actions the player has hidden |
| `Builtins.lua` | the built-in spell actions, registered through the API |
| `Integrations/*.lua` | one file per supported addon; each does nothing unless that addon is installed |
| `Masque.lua` | optional Masque skinning of the action icons |
| `OrderPanel.lua` | the *Action order* settings page |
| `AboutPanel.lua` | the *About* settings page |
| `Menu.lua` | the menu frame: entries, layout, opening and closing |
| `Hover.lua` | knowing which bag slot is hovered; the keybind and Alt + right-click |
| `Commands.lua` | `/itemactions` |
| `Textures/` | the addon icon and the About page's link icons (from Spoken, MIT; see [THIRD_PARTY.md](THIRD_PARTY.md)) |
| `logo/` | logo sources; not packaged |
| `examples/` | the example integration addon; not packaged |

## Developing

The repository folder can be linked straight into `Interface\AddOns\ItemActions` (a directory junction on Windows), so a `/reload` picks up every change. An unpackaged copy shows its version as `dev` on the About page.

### Releasing

Pushing a tag that starts with `v` runs [`.github/workflows/release.yml`](.github/workflows/release.yml), which packages the addon with the [BigWigs packager](https://github.com/BigWigsMods/packager) and uploads it to CurseForge, Wago and GitHub Releases. The tag becomes the version; a tag containing `beta` or `alpha` uploads as that release type.

It needs two repository secrets, under *Settings → Secrets and variables → Actions*:

| Secret | Where to get it |
|---|---|
| `CF_API_TOKEN` | [CurseForge API tokens](https://authors.curseforge.com/#/settings/api-tokens) |
| `WAGO_API_TOKEN` | [Wago API keys](https://addons.wago.io/account/apikeys) |

The project IDs come from `## X-Curse-Project-ID` and `## X-Wago-ID` in the `.toc`.

```sh
git tag v0.1.0-beta1 && git push --tags
```

### Still to verify in game

- [ ] `ActionButtonUseKeyDown` on and off: one cast per click, and the menu closes after it
- [ ] RCLootCouncil: *Add to loot council* only as master looter, adding the item to the session
- [ ] Gargul: *Roll off* and *Award* open Gargul's windows while grouped
- [x] EllesmereUI: the menu opens from its bags
- [ ] EllesmereUI with its Quick Actions icon on: its own Alt-click cast may take Alt + right-click on disenchantable and lockable items; the keybind should still work

## Licence

MIT; see [LICENSE](LICENSE). The link icons are third-party; see [THIRD_PARTY.md](THIRD_PARTY.md).
