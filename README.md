# ItemActions

A minimal WoW: Forever addon: hover a bag item and get a small list of the actions that fit it, right above the item.

- **Disenchant**: uncommon to epic weapons and armour
- **Comprehend Scroll**: undeciphered Forever scrolls (`Scroll: …`)
- **Pick Lock**: locked items
- **Prospecting**: stacks of 5+ ore
- **Milling**: stacks of 5+ herbs

Only actions your character knows are shown.

## Usage

- Bind a key under *Key Bindings → AddOns → ItemActions*, hover an item and press it, or
- Alt + right-click the item.

Escape, clicking elsewhere, or entering combat closes the list. It can't open in combat.

## Settings

*Options → AddOns → ItemActions*:

- **Icons only**: show just the action icons in a horizontal row above the item; hover an icon for its name.

`/itemactions debug` toggles debug output: each open attempt prints where it stopped.

## How it works

- **Finding the item:** hooks `GameTooltip:SetBagItem(bag, slot)`, which Blizzard's bags and most bag addons call on hover, so it doesn't depend on any one bag addon. Falls back to probing the frame under the mouse (`GetBagID`/`GetID` and similar).
- **Matching:** the item in the slot is read once into a plain value (quality, class, stack size, and whether its tooltip says *Locked*, *Prospectable* or *Millable*). Each rule in `Rules.lua` is a pure check on that value, keyed by spell ID, so it works in any client language.
- **Casting:** each entry is a `SecureActionButtonTemplate` button with a `/cast <Spell>` + `/use <bag> <slot>` macro, using the spell's name in the client's language. The click on the entry is the hardware event the game requires.
- **Safety:** closes if the item in that slot changes (`BAG_UPDATE_DELAYED`) and before combat lockdown (`PLAYER_REGEN_DISABLED`).

| File | Holds |
|---|---|
| `Log.lua` | chat, debug and error-frame output |
| `Settings.lua` | saved variables and the settings panel |
| `Item.lua` | reading a bag slot into an item value |
| `Rules.lua` | which spell fits which item |
| `Menu.lua` | the menu frame: entries, layout, opening and closing |
| `Hover.lua` | knowing which bag slot is hovered; the keybind and Alt + right-click |
| `Commands.lua` | `/itemactions` |

## Install

Copy this folder (the `.toc`, the `.lua` files and `Bindings.xml`) to `World of Warcraft\<Forever client folder>\Interface\AddOns\ItemActions\`, then `/reload` (or log in).

## Status / to verify in game

- [x] Clicking an entry casts the spell on the item
- [ ] Alt + right-click opens without also using the item (Blizzard bags, EllesmereUI, Bagnon)
- [ ] Keybind works while hovering in EllesmereUI and Bagnon
- [ ] Item rules match, especially scroll names
- [ ] `ActionButtonUseKeyDown` on/off: no double casts, list closes after the cast
