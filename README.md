# Where Dawn Echoes — Dawn & Dusk

## Godot campaign

Open [project.godot](project.godot) in Godot 4.8 and press **F5**, or double-click **Play Godot.command** on a Mac with Godot installed. Press Enter or A to begin. Ring each bell to advance. Collect all five feathers in one run for the alternate ending.

To edit a single room, open its scene in the Godot editor and press **F6**. Try moving a ledge or changing an enemy's Kind in the Inspector. The [Godot guide](godot/README.md) links all five rooms and explains campaign order, controls and tests. The browser version also includes illustrated mode, the cast gallery and the in-game design studio.

**Audio lab** · Shift with **L** or **LB** to hear Dawn and Dusk trade the same melody. Press **N** to isolate environmental sound and effects, or **M** to mute everything. The [audio guide](godot/README.md#sound) covers per-room ambience, mixing and synthesis.

## Desktop releases

On macOS, double-click **Build Releases.command** to build both desktop versions from the saved project. It uses the installed Godot 4.8 editor and its matching Windows x86_64 and macOS export templates. Install missing templates in **Editor → Manage Export Templates**.

| Output relative to the project | What to share |
|---|---|
| `../dist/windows/WhereDawnEchoes.exe` | The single Windows x64 executable, including Godot and the game data |
| `../dist/macos/WhereDawnEchoes.app` | The whole universal Mac app for Apple silicon and Intel |

Players need no editor or separate runtime. These are local demo builds. Windows is unsigned and the Mac bundle is ad hoc signed without notarization. The operating system may warn when opening a downloaded copy.

To verify the stock campaign against the data in both releases, run the following from the project root on a Mac.

    "./Build Releases.command" --test

The build checks the Windows executable format, embedded game data, Mac architectures, app signature and Mac startup. The optional playthrough runs both packaged campaigns using the Mac editor. Test the Windows executable on a PC to check native launch and input. Set `GODOT` to override the editor path or `WDE_DIST` to choose a different output directory. Rebuilds replace the two named outputs. Keep generated builds outside the source project.

To export a single target in the editor, choose **Project → Export**, select **Windows Desktop** or **macOS**, then **Export Project** with debug disabled.

## Browser campaign

**Animation lab** · Choose **Cast gallery** on the title screen and use the left and right arrows or D-pad to browse all eight characters. Press **V** or click the right stick to compare Cel, Studio and Illustrated. The same switch works in combat. Press **Tab** during play to edit and save a standalone copy with your chosen style.

[Motion guide](blender/README.md) · [OwlGuardian.blend](blender/OwlGuardian.blend) · [Cast.blend](blender/Cast.blend)

*Working title for an AI-assisted game design demo.*

An owl, five roofs, and a ferry that has stopped answering. A short offline action platformer about playing alongside your own recent past.

![Where Dawn Echoes](art/cover.webp)

## Play

Double-click **index.html** in an extracted copy of the project. Current desktop Chrome or Edge is recommended. The file contains the entire game and can travel on its own. Click inside, press F for fullscreen and Enter to start. There are no network requests, accounts or runtime AI calls. Progress lasts until you close or reload. Allow sound by clicking once.

| Action | Keyboard | Xbox layout |
|---|---|---|
| Move | A / D or arrows | Left stick or D-pad |
| Jump, jump again in air | Space | A |
| Strike or reflect incoming shots | J or X, hold to repeat | X |
| Dash through danger | Shift or K | B |
| Shift between worlds | L | LB |
| Freeze and choose an echo action | Q | RB |
| Reprise / world ability | J / K | X / B |
| Ring a liberated bell | E | Y |
| Pause or cancel echo | Esc | Menu ☰ |
| Menu | Up, down, Enter | D-pad, A |
| Guide / restart room | H / R | Pause for menu |
| Studio / mute / fullscreen | Tab / M / F | Use keyboard |

Connect your controller before launching. Focus the game and press a button to switch prompts. The game reads the first controller with a standard browser mapping. If nothing happens, check macOS Bluetooth or Windows settings, reconnect, and try Chrome. For a local server, run `python3 -m http.server 8000 --bind 127.0.0.1` from this folder and open http://127.0.0.1:8000/. The studio uses mouse and keyboard.

## Two worlds

Press **L** or **LB** in play. Each room starts in Dawn. Shifting costs no charge and takes half a second to recharge. Dashed ledges will let you fall through. Match their sun or crescent to make them solid.

| Rule | Dawn | Dusk |
|---|---|---|
| Movement | Higher jumps and slower falls | 45% longer dash |
| Sword | Quick strikes | Slower, longer strikes for double damage |
| Echo menu, K or B | Shelter restores two hearts | Nightfall hits nearby enemies for 5 |
| Threats | Singers become shadows. Sentinels block your sword. | Singers fire back. Sentinels lose their armor. |

Reprise plays back your recorded world as well as your position and attacks. The Mirror Hunter counters a shift with a rush in Dawn or a shot in Dusk.

**The Drowned Choir.** Clear the guards. Stand in the left sun circle in Dawn for a moment. Run right, shifting to Dusk on the way. Stop on the moon and immediately use Q then J (RB then X). Stay there until both circles disappear. Jump via the right moon ledge to the upper bell. During a duet you can retry without spending charge.

**Twin Regents.** One location, two health bars. Hit each in its own world. When both reach nine health, perform the duet again. Finish both within ten seconds of each other or the fallen twin revives with five health. Echo hits keep their recorded blade's allegiance.

## A playtest for two people

1. Play through the choir before opening the studio. Try to describe what the game remembers.
2. Let the other player pick one thing that feels wrong. For example, does the beetle give you too much warning?
3. Open Tab after a run and **Pin as A**. Change only warning time. Playtest the same room, then press Tab and compare hits and time. Faster could mean the player learned the room. Swap the order and try again.
4. Drag the circular handles to move actors, ledges, bells and feathers. Toggle hitboxes to inspect contact. **Playtest** starts the selected room. Applying edits restarts that room. **Save playable HTML** downloads a new standalone game with those rules and rooms. It starts from the title. Edits aren't saved automatically.

Use the Dawn / Dusk preview button to compare layouts. The preview does not change the starting world. Try shortening the world shift cooldown while keeping the attack warnings the same.

## Browser source and sharing

- **index.html** is the generated browser release. Edit the sources below and rebuild it.
- **game.js** holds room layouts, enemy decisions, the 120 Hz simulation, replay history and synthesized music.
- **renderer.js** contains Canvas 2D drawing, atlas frames, effects, HUD and menus.
- **studio.js**, **input.js** and **template.html** handle editing, exporting, player input and page layout.
- **art/** and [ART.md](ART.md) contain the packed assets and prompts. See [DESIGN.md](DESIGN.md) for production notes.

With Node.js 18 or later in this folder, run `node test.mjs` and `node build.mjs`. No npm install. The tests run a deterministic simulation including scripted clears of the default rooms. Changes to timing or layouts may require updating the scripted inputs. Browser rendering, input hardware and balance need separate playtests.

Share **index.html** on its own for offline browser play. The [main branch](https://github.com/satxsam/where-dawn-echoes/tree/main) includes both the Godot and browser sources. For a native desktop copy, use the build instructions above. The generated Windows executable and Mac app stay outside Git.

## License

The [MIT License](LICENSE) covers this project’s code, documentation, and bundled artwork to the extent we hold rights in them. Keep the license notice with copies and substantial portions of the project. The standalone HTML includes the notice so it travels with exported remixes.
