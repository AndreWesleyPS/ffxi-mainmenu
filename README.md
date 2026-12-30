# Main Menu

A main menu on **Start**, in the style of the menus of FINAL FANTASY XI, made for the controller. For Ashita v4
and XI on Anything.

<img src="docs/screenshots/main-menu.jpg" alt="The main menu open on the Character category" width="800">

`/addon load mainmenu` (or `/mainmenu` to open it without a controller).

| Button | What it does |
|---|---|
| Start | opens and closes |
| Left, Right, L1, R1 | category |
| Up, Down | entry |
| Cross | opens the entry |
| Circle | back, then closes |

With L2 or R2 held the buttons are the hotbar's, and the menu ignores them. It closes when you change zones.

## Install

Download the repository (**Code > Download ZIP**), and put the files in a folder named `mainmenu` inside `Ashita\addons\`. Then type `/addon load mainmenu`.

## Entries

| Entry | Needs |
|---|---|
| Inventory | XIUI with the Satchel |
| Equipment | XIUI with the equipment window |
| Skill Book | `skillbook` |
| Map, Journal | [`journal`](https://github.com/AndreWesleyPS/ffxi-journal) |
| Camera | `softcam` |
| Mog Profiles | `mogprofiles` |
| Log Out, Exit Game | nothing (both ask first) |

An entry whose addon is missing or not loaded stays gray, and the line on top says what to install or load.

While this menu is loaded, a Journal that knows it (it listens for `mainmenu_present`) leaves Start to the menu when
it is closed. With an older Journal, Start keeps opening the Journal.

Fonts: see `assets/fonts/README-fonts.txt`. The fonts are under the SIL Open Font License 1.1.

## License and credits

GPL-3.0, as the Journal: see `LICENSE`. Credits in `NOTICE.md`.
