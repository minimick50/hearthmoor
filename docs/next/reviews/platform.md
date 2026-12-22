# Platform notes: Windows, Linux, browser

Everything was run on copies. Machine: 4 x Xeon 2.1 GHz, shared, software drawing. Browser: Chromium only (no Firefox, Safari or real phone). No Windows machine was available, so the exe was inspected, not run. docs.godotengine.org could not be opened; its text comes from search summaries.
Scripts and pictures: platform_work/ (web*.js are the browser tests, *.log their output, shots/ the pictures).

## What the zips hold
| Zip | Size | Files |
|---|---|---|
| windows | 41.3 MB | Hearthmoor.exe (109 MB) only |
| linux | 34.2 MB | Hearthmoor.x86_64 (81 MB, still marked runnable) only |
| web | 13.7 MB (37.2 MB unpacked, wasm 32.0 MB, game data 4.7 MB) | 9 files, index.html at the top |
| project | 6.6 MB | imports from scratch in 9 s with no errors |
- No README, licence or credits file in the three play zips. The font licences are inside the game pack only (assets/fonts/OFL-*.txt).
- Game pack: 2,106 files, 4.5 MB: models 2.7 MB, sound 0.63 MB, pictures 0.44 MB. No tests, tools or docs leaked in.
- Exe: 6 icons, all the Godot robot. Version text: FileDescription "Godot Engine", FileVersion "4.8". Certificate table 0,0 (not signed). Subsystem 2 (no console window).
- Fix tried in a copy: application/modify_resources=true plus product_name, file_description and versions. Exported on Linux without extra tools; the exe then had the sword icon and "Hearthmoor 0.1.0.0".

## Start-up and memory
| | CPU time | Memory |
|---|---|---|
| Linux build, no screen | 2.0 to 2.2 s | 175 MB |
| Linux build, software drawing | 4.9 s | 412 MB (includes the software renderer) |
| Browser, main thread to title | 3.8 to 4.0 s | 138 MB wasm memory, 166 MB after heavy bank use |
| Quit to title and back | 1.7 to 2.3 s | no growth |

## On screen (default view / zoomed right out at the lowest angle, worst of 4 directions)
| Place | Draw calls | Triangles |
|---|---|---|
| Town | 385 / 1,246 | 37k / 96k |
| Square, east side | 290 / 1,390 | 34k / 108k |
| Greyoak Forest | 242 / 1,373 | 22k / 104k |
| Mine | 121 / 1,035 | 9k / 78k |
| Farm | 281 / 1,390 | 37k / 114k |
| Docks | 201 / 1,358 | 22k / 95k |
| Trapper's Camp | 326 / 1,243 | 33k / 114k |
| Gull Rock | 197 / 541 | 11k / 36k |
| Coconut Key | 205 / 354 | 13k / 25k |
| Frostholm | 251 / 436 | 15k / 28k |
| Cinder Isle | 209 / 531 | 9k / 36k |
| Dungeon | 142 / 321 | 15k / 31k |
| Boss room | 119 / 333 | 13k / 31k |
| At sea by the docks (zoom 30) | 1,131 | 81k |
| Open sea | 365 to 668 | 25k to 41k |
Video memory 38 MB. Not a problem on a PC.

## CPU
- One tick: 0.5 to 0.6 ms (boss room 1.0 ms). Mouse pick, every frame: 0.7 to 0.9 ms. Browser: tick 1.0 ms, pick 1.4 ms.
- One frame without drawing, native, in town: 5.9 ms playing, 3.9 ms at rest. With no character animation 1.0 ms. Only those within 30 tiles animated: 1.8 ms. 166 of the 188 people and animals are on the surface; 46 of those are farther away than the fog ends (58 tiles).
- Browser main thread, town, 480x270: 12.2 and 11.9 ms a frame. Only within 30 tiles animated: 9.2 and 8.5 ms. 3D drawing off: 9.8 ms, or 6.4 ms with the 30 tile limit.
- stats_changed 2.0 to 4.4 ms, add_xp 2.5 ms, save 0.3 to 0.9 ms (2 to 13 KB), sea course 0 to 8 ms, slowest walk 72 ms (to an island you cannot walk to).
- Deposit bag, 28 different items: native 252 ms with 353 kinds in the bank. Browser 60 ms (60 kinds), 242 ms (150), 376 ms (353).

## Long play
300 x five windows opened and closed, 300 cut-short talks, an hour of bow fights, an hour of drops and fires, 10 quits to title: nodes stay at 5,170 to 5,390, no orphans, memory 117 to 127 MB, timers and ground items go back to normal. Nothing grows.

## Saving
| Case | Result |
|---|---|
| Browser, tab closed 12 s after starting (shipped build) | those 12 s are lost |
| Browser, 5,000 XP earned just before an autosave, tab closed | saved XP is 0. A copy put in localStorage on "pagehide" did keep the 5,000 |
| Browser, page loses focus | engine sends WM_WINDOW_FOCUS_OUT; the game only listens for APPLICATION_FOCUS_OUT (main.gd:65), so no save |
| Two tabs | B plays an hour (clock 3,636 s, 50,000 XP) and saves. A's next autosave writes clock 60 s, 0 XP over it |
| Tab in the background | 3 ticks in 15 s, clock +1.8 s, nothing added on return |
| Browser storage blocked | save_game() returns true; only the developer console says "IndexedDB not available" |
| Saving made impossible on a PC for 500 ticks | no message at all; file still old |
| Empty, cut-off, blank or non-dictionary save | refused with "This save file could not be read." No other copy exists |
| Only hearthmoor_save.json.new left | not used, the title offers a new game |
| Disk trace of one save | write, close, rename; 0 fsync calls |
| One double-click on New game | 500,000 XP becomes 0, no copy kept |
| Die, then quit and Continue | ground is empty: helm, 10 sharks and 500 death runes gone |
| Close the window within 3 s of dying | Continue gives 1 hp and every item back, at the same place |
| Save marked version 99 with an unknown item | loads; the bank then gives script errors |
| Music 0 and sounds 0.1 saved, program started again | title plays at 0.35; after Continue the volume is right but the sliders show 0.35 and 0.70 |
Shop stock is not saved either, so a quit and Continue refills every shop.

## Touch (Chromium, 844x390, touch only)
Tap = left click: Play and walking work. Long press 1.5 s: no menu. One finger drag: camera does not turn. Pinch: no zoom. Tap or long press on a shop item: only "Bucket: costs 2 coins.", coins unchanged. No on-screen keyboard for the name or search boxes (experimentalVK false). Text is 9.8 px tall there, 8.8 px on an upright phone (390x844).

## Window sizes
640x480, 800x600, 1024x768, 1366x768, 1920x1080, 2560x1080, 3840x2160, 390x844, 844x390: bank, chat, tabs and minimap never overlap and always fit. Fullscreen works in the browser.

## Keyboard
Tab, Enter, Space and arrows cannot start the game from the title. Space does not close the level-up box.

## Sound
Every file: 22,050 Hz, one channel, no clipped samples, no leading silence over 66 ms. Peaks -3.0 to -6.2 dB. Loop joins are smooth. The music does loop in the browser (checked for 100 s).
| Music | Length | Loudness | Times an hour |
|---|---|---|---|
| town | 36.9 s | -19.0 LUFS | 97 |
| wilds | 34.3 s | -18.4 | 105 |
| depths | 32.0 s | -18.3 | 112 |
| sea | 40.0 s | -18.9 | 90 |

In-game loudness with the default sliders and each call's own volume (loudest 400 ms, LUFS). Music sits at -25 to -26.
| Sound | Level | Sound | Level |
|---|---|---|---|
| hit | -30.7 | bow | -25.4 |
| chop | -30.3 | hurt | -25.1 |
| craft | -30.3 | magic | -23.2 |
| splash | -28.8 | saw | -22.8 |
| mine | -28.4 | cook | -19.4 |
| smith | -27.0 | level up | -17.7 |
| smelt (fire) | -26.0 | teleport | -16.9 |

Music restarts (track cut, new one from second 0) on the game's own paths: finch snare round 4 times in 18 steps; bank, sawmill, house, bank 2 times in 67 steps; round the house 2 times in 22 steps; bank to the river and back 1 time.
