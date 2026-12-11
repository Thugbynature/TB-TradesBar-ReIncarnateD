# [T.H.U.G.] [TB] TradesBar Changelog:

## [2026.12.12]

##
- Full support for **World of Warcraft Retail (12.1.7)** and **Classic Era / Forever (1.15.8 / 1.16.1)**.
- Custom drag-and-drop support for spells, items, toys, mounts, battle pets, and macros with instant icon rendering.
- Minimap button and Addon Compartment integration (`Left-Click`: Toggle Bar, `Right-Click`: Open Settings, `Middle-Click`: Open Keybindings with `TB` filter).
- `Keybindings` button in the settings panel and `/tb keys` slash command.
- `[TB]` prefix for all bindings in the `TradesBar` keybinding category for quick search.
- Complete Russian (`ruRU`) and English (`enUS`) localization with native Cyrillic font rendering (`FRIZQT___CYR.TTF`).
- Preserved the classic standalone configuration window out of respect and in memory of the original addon authors (**CRiSPyToWN**, **Varzof**, **egingell**).
- Fixed secure action button click registration and modifier click handling across Retail and Classic clients.
- Fixed cooldown timer compatibility APIs and secret-value protection.

## [2026.11]

- Rebranded and updated as **TradesBar Re:ViveD** with dual-client support for **WoW Retail (12.0+)** and **Classic Era / Forever** in a single package.
- Replaced deprecated API calls with cross-version `C_Spell`, `C_SpellBook`, `C_Item`, and `C_Container` wrappers.
- Added support for dragging and dropping mounts, battle pets, toys, and macros into the custom panel.
- Fixed cooldown updates to safely handle Retail secret values without taint errors.
- Added `InCombatLockdown()` guards to frame movement and secure button updates.
- Grouped all keybindings under the **TradesBar** category and removed obsolete Rogue Poisons binding.