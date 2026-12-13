# SeaPower.AlternativeBase

Code that is the same in the rgreat Sea Power mods (Alternative Game Interface, Alternative Weapons Control, Alternative Damage Model,
Alternative Special Effects). The mods stay independent: they do not need each other or this repository at run time. The files here are shared
source, copied into each mod (as SettingsHub.cs always was) and compiled into its own dll. No shared dll on purpose: the mods are installed
in any combination.

| File | What it is |
| --- | --- |
| src/SettingsKit.cs | `WinStyle` (the colours of the settings windows, small helpers) and `WinFrame`: the window itself - putting it into the panel of the screen (or a Popup), the size in screen pixels cut to the screen and centred, dragging, resizing by edges and corners, title bar, help pane, footer, the game's hot keys off while typing, and the editors of a row (number - / box / +, check box, drop-down, reset arrow, help of the row under the mouse) |
| src/TabScroll.cs | the strip of tabs of a settings window as one line: scrolled by the arrow buttons (visible only while the tabs do not fit) and the wheel; the chosen tab is kept in view |
| src/SettingsShotKit.cs | screenshots of every tab of a settings window, the window fitted to each tab; IShotWindow is what a mod implements for its window |
| src/SettingsHub.cs | one menu entry (main menu / pause menu) for the settings of all installed rgreat mods (protocol v1) |
| src/StatusHub.cs | the data layer of the state of weapons (protocol `rgreat.status.v1`): fixed categories, providers (each mod; the most detailed answers first), the game's own state for the providers, ready data for drawing (Line, Group), a shared palette, one owner of the bottom panel. Only in Weapons Control and Damage Model |
| src/StatusPanel.cs | draws the colours of the game's bottom panel of weapons and of their tooltips from StatusHub's ready data (no logic of its own): installed by each mod, painted by one (StatusHub.Panel); one shared on/off setting, like the language. Only in Weapons Control and Damage Model |
| src/DeckPoints.cs | the exact deck points of a ship's hull (one port/starboard pair per damage-model section, from the ship's own coll_hull* collider meshes; the whole algorithm, no game logic, no settings): `PointsOf` gives them to a mod, `Init(Assembly)` binds the game. A ship whose Compartments are not wired yet (during Compartments.Init the game's property still reads null) is NOT cached: the next call recomputes it. Only in Damage Model (flooding over the deck edge, the debug visualisation) and Special Effects (fire / smoke points placed on the deck) |

tools/sync.sh copies the files into the sibling folders seapower.alternativegameinterface (or seapower.smartwindows), seapower.alternativeweaponscontrol,
seapower.alternativedamagemodel, seapower.alternativespecialeffects (src/); each file only to the mods that use it (the lists in the script).
Change a file here, run the script, build the mods. Never edit a copy inside a mod.

Push rule (the owner's word, 2026-12-12): the canon is pushed **only together with a release of the mods that use the change** — in the same chain as the new mod zips (build → zip → commit+push the mods and the canon → issue), never earlier and never on its own: a canon ahead of the mods breaks the owner's builds (sync.sh brings in a kit his csproj / code do not expect yet).

## Shipped in

The Workshop release of 2026-12-12 (Alternative Game Interface 2.10.0, Alternative Weapons Control 2.1.0, Alternative Damage Model 2.4.0,
Alternative Special Effects 1.7.0) compiles exactly the kit in `src/` as of this state. The kit copies in the mods' release repositories
(`SeaPower.<Mod>`, `src/`) were checked against this canon byte for byte on 2026-12-13: all seven files match. This entry is a
documentation-only record: `src/` and `tools/` are untouched, so the owner's build chain is unaffected.

## Switch between the mods' windows

The mods keep separate settings windows. `WinFrame.ModRow` puts a row with the names of the installed mods at the top of each; a click hides the
current window with its edits and opens the other mod's window at the same place and size. Apply / OK apply the edits of all mods, Cancel / ✕ drop
them; a yellow dot on a mod's name marks edits not applied. The hub registry (`SettingsHub.Register`, extended fields) carries the delegates.

## What a mod keeps

The list of its options and where a value is read from / written to, the tabs and their pages, the texts (Loc.cs), what Apply / OK do,
the rows that are special (lists, tables, pads, ship pickers, profiles). A mod's SettingsWindow makes one `WinFrame` (`_f`) with its size
in screen pixels, its Trace, and - when its English text is the key of the translation (ADM) - `Tr`; the thin forwarders `Text`, `Btn`,
`Edit`, `Typing` in it call the frame.

## Not moved yet

Loc.cs (ADM uses the English text as the key, the others use `lbl.` / `help.` keys: one scheme first), the row layout of each window
(the columns differ), Apply / OK logic (what a value is stored in differs).

## Help pane

`WinFrame.HelpPane` is a fixed-height pane with a ScrollViewer: a long hint scrolls with the wheel over the pane (the text stays when the mouse leaves the row). Every mod shows a hint only through `WinFrame.ShowHelp(label, text, extra)` (or `Hover`, which calls it); it scrolls the pane back to the top. Tooltips (e.g. AGI's link hints) are not part of it: a tooltip cannot be scrolled.

## Tabs, search, revert (WinFrame)

- `TabButton` / `PageButton`: the tab strip and the second row of pages (yellow dot first, so a mod can add / remove it in place).
- `ToolRow(strip, hint, changed, tabChanged, revertTab, tip)`: returns the strip of tabs; the search box goes to the footer, leftmost; the revert button of the tab sits next to Cancel and is hidden while the tab has no edits (Footer, built after ToolRow). `Query` is the text; `Match(texts...)` tells whether a row fits (every word in some text). The search filters the current tab (its pages one under the other); tabs with nothing found are hidden, and the current one moves to the first tab with a hit.
- `GroupHeader(title, changed, revert, tip)`: a group title with ↺ that takes back the group's edits. The revert is to the values SAVED before editing (ADM: the profile's), like Cancel without closing - never to the defaults. `UpdateTools()` refreshes the buttons (call it where the dots are updated).
- `KeepScroll(scroll, rebuild)`: a page built again in place (a switch clicked, search) keeps its scroll position.

## Ctrl+C copies the text under the mouse (kit)
While the settings window is on a screen, Ctrl+C copies the help text (name - text, and the yellow extra line) of the row under the mouse, or what is written in the help pane while the mouse is over it (`GUIUtility.systemCopyBuffer`); a small "✓" shows in the pane after the copy. It does nothing while the text box that has the keyboard has text selected (its own Ctrl+C copies that; note a box selects all of its text when it gets focus). Done by `CopyPoll`, a MonoBehaviour created in `Mount` and destroyed in `Unmount` (polls `Input.GetKeyDown(C)`), no per-mod hook. The kit now needs the references `UnityEngine.InputLegacyModule` and `UnityEngine.IMGUIModule` in the csproj of every mod. Not verified in game.

## One shared Language (hub + kit)
The Language setting is no longer a row of each mod: it is a drop-down at the right of the mods' row (kit `ModRow`; the row is shown also with one mod), "Default" = the game's own language. The hub holds the value (`SettingsHub.SharedLanguage` / `SetLanguage` / `JoinLanguage`, AppDomain data `rgreat.settings.v1.lang` and `.langsinks`): every mod joins at start with a sink that stores the code in its own `[General] Language` and refreshes `Loc`; the first mod to start brings its stored value, the others take the shared one. A change is applied at once (not with Apply) and the window rebuilds itself (`WinFrame.LanguageChanged`, supplied by each mod: AGI `RebuildAfterLayout`, AWC / ASE `_redraw`, ADM `RebuildAfterLanguage`, which puts the window back in the middle). The mods give the list (`WinFrame.Languages`) and the caption (`LanguageLabel`). The window is at least as wide as the row needs for up to 4 mod names plus the language (`_rowW`; wider windows wrap when there are more mods). Not verified in game.

## Search box: clear button and carry-over (kit)
- The box has a ✕ at its right (shown while there is text): clears it.
- Switching to another mod's window carries the typed text: `SettingsKit.SwitchTo` -> `SettingsHub.CarryQuery(Query)`, the next `ToolRow` takes it once (`TakeQuery`). A plain reopen starts empty; an in-place rebuild (language change) keeps `Query`.
- Search matches the names of the options only (not the descriptions, tabs, groups).

## Last active mod (kit + hub)
`ModRow()` calls `SettingsHub.MarkLast(Id)` every time a mod's settings window is built, so the hub's `last` (AppDomain data `rgreat.settings.v1.last`) is always the mod whose window was on the screen last, however it was opened (menu button, a gear, the row of the mods). The menu button opens that mod's window; the gear of the World View window uses `SettingsHub.OpenLastOther(anchor, ownId)` (another active mod used last -> its window, else the caller opens its own). Not verified in game.

## Weapon status (StatusHub, StatusPanel)

`StatusHub` is the data layer of the state of weapons, `StatusPanel` a display of it (the game's bottom panel of weapons and its tooltips; the
Weapons tab of Weapons Control is another one). The mods prepare the data, a display only draws what comes ready from the hub.

Categories: 0 ready, 1 engaging, 2 reload, 3 damaged, 4 off / empty, 5 waiting, 6 sensors off, 7 sensors lost, 8 partly damaged (groups only);
-1 unknown. The numbers are the protocol and never change.

Providers (`Register`): every mod that knows the state of systems. The order is the detail, lower first: Weapons Control 20 (its categories:
queues, warm-up, magazines, which launcher needs directors), Damage Model 30 (`GameCategory`: the game's own state). `Category` takes the answer
of the first active provider that answers; a provider uses `GameCategory` for what it has nothing more to say, so each mod alone covers every system.
For drawing: `Line(system)` - category, colour (0 = the game's look) and the provider's text; `Group(entry)` - category and colour of an entry
(all damaged, some damaged, none damaged but some off). Weapons Control gives the palette (`SetPalette`, order 20).
The lists in AppDomain (providers, panel candidates) are replaced at a registration, never changed in place: each copy keeps a snapshot
while the list is the same object, so a lookup allocates nothing. `Line(..., out own)` tells a provider's text from the game's: the panel writes
only the provider's own text into the tooltip, the game's stays bound.
`StatusPanel` walks no tree: it follows the game's layout (MainGameView.xaml: the selection's ContentControl, row 2 column 0 of the view's Grid ->
ObjectEffectors -> the ItemsControl of WeaponEntries -> the containers; the tooltip: its Grid -> the ItemsControl of WeaponSystems, row 5), once,
and then only compares references each second. When the game changes that layout it logs it once and leaves the panel uncoloured: check the
XAML of a new game version against this way.

`StatusPanel`: every mod that has it installs it and ticks it; the one `StatusHub.Panel` names (the active candidate of the lowest order) paints,
the other keeps still, so the panel works with either mod alone and is painted once with both. Its on/off is one setting for both mods
(`JoinSetting` / `SetSetting`, like the language).
