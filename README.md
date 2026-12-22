# Where Dawn Echoes

![A red-scarfed owl calling to its echo across the flooded harbor](art/answer.png)

Two siblings used to whistle their address to call the ferry. Years after the flood, something on the other side of the water whistles back.

## Play the Godot campaign

Open [project.godot](project.godot) in Godot 4.8 and press **F5**, or double-click **Play Godot.command** on a Mac with Godot installed. Press Enter or A to begin. The 32-second opening can be skipped with Enter, A, Esc or Menu. After clearing the guards and any seals, find the three lights. Whistle with **E / Y** and shift with **L / LB** to hear the answer in the other world. There is no timing requirement. Collect all five feathers in one run for the alternate ending.

To edit a single room, open its scene in the Godot editor and press **F6**. Try moving a ledge or changing an enemy's Kind in the Inspector. The [Godot guide](godot/README.md) links all five rooms and explains campaign order, controls and tests.

**Listen for the shift** · Shift with **L** or **LB** to hear Dawn and Dusk trade the same melody. Press **N** to isolate environmental sound and effects, or **M** to mute everything. The [audio guide](godot/README.md#sound) covers per-room ambience, mixing and synthesis.

| Action | Keyboard | Xbox |
|---|---|---|
| Move and double jump | A / D or arrows, Space twice | Stick or D-pad, A twice |
| Strike or parry, dash | J, Shift | X, B |
| Shift Dawn and Dusk | L | LB |
| Open Echo, then choose Reprise | Q then J | RB then X |
| Heal in Dawn or blast in Dusk | Q then K | RB then B |
| Whistle, then listen across worlds | E then L | Y then LB |

**The Drowned Choir.** Clear the guards. Stand on the left seal in Dawn for a second. Run right, shifting to Dusk on the way. Stop on the moon seal and immediately use Reprise. Stay there until both circles disappear. Jump via the right moon ledge to the three lights above. Whistle from anywhere on that ledge and shift again for the reply.

**The Tide Gate.** Strike each Regent in its own world. When both reach nine health, perform the duet under fire. Finish both within ten seconds of each other to prevent revival. The last call takes place at the center of the floor.

## Try a design change

1. Open [The Empty Ferry](godot/empty_ferry.tscn) and press **F6**. Shift near the Mirror Hunter. Notice how much time you have to dodge.
2. Select the room root in the Scene tree. In the Inspector under **Tuning**, change **Warning Scale** from 1 to 0.65 and play again. Which attack becomes harder to read?
3. Restore the setting or duplicate the room to keep both versions. The same panel controls run speed, jump impulse and replay duration. Move a ledge in the 2D view to change a route. See [Build a variation](godot/README.md#build-a-variation) for the markers and campaign order.

Godot is the single playable project. The [earlier browser prototype](https://github.com/satxsam/where-dawn-echoes/tree/089dc194dbf275be7e5ba60845c47c8703f3331a) remains in Git history with its original controls, artwork and objectives.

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

## Behind the game

- [Design notes](DESIGN.md) explain the two voices, what AI contributed and an experiment to try.
- [Godot guide](godot/README.md) covers room editing, keyboard and controller inputs, audio generation and automated tests.
- [Blender guide](blender/README.md) covers the [guardian](blender/OwlGuardian.blend), [supporting cast](blender/Cast.blend) and texture workflow.
- [Artwork notes](ART.md) and [illustration prompts](ILLUSTRATIONS.md) document the game art.
- [MIT license](LICENSE)
