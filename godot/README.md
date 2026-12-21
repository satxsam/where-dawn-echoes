# The Drowned Choir in Godot

This branch keeps the browser game intact for comparison. The native room runs in Godot 4.8 using GDScript and the shared WebP sheets and JSON frame data in **art/**. The Mac launcher opens the game with the installed engine. To work in the editor on Mac or Windows, import **project.godot** from the repository root. Open **godot/choir.tscn** and press F5.

## Try a change

Select **DrownedChoir** in the Scene tree. In the Inspector, try changing **Warning Scale** from 1 to 0.65. Play the room and watch how much time you have to react to the beetle. The windup animation and the warning zone follow the same timer. Reset the property to compare. The other exposed settings control running speed, jump impulse and replay duration.

Select **Platforms → Moon** to adjust its width, position or world. The left edge is its origin. The artwork and one-way landing test both use these settings. The two seals and guard spawn points are markers. Keep the guard names, which select their behavior and atlas entries. The bell, seals and spawn markers have independent positions. Move them along with their supporting platforms when editing the room.

## Play

| Action | Keyboard | Xbox layout |
|---|---|---|
| Begin, confirm or retry | Enter | A |
| Move | A / D or arrows | Left stick or D-pad |
| Double jump | Space twice | A twice |
| Strike or reflect | J | X |
| Dash | Shift | B |
| Switch Dawn and Dusk | L | LB |
| Open Echo menu | Q | RB |
| Reprise | J | X |
| Shelter in Dawn or Nightfall in Dusk | K | B |
| Ring the bell | E | Y |
| Pause or cancel Echo | Esc | Menu |
| Cel or Studio rendering | V | Right stick click |
| Restart, mute, fullscreen | R, M, F | While paused, use X, Y or View respectively |

The title shows the connected controller name. Input works on any controller slot. Disconnecting the active controller during play pauses the room. Reconnect and press A or use Enter to resume.

The Singer and Sentinel are vulnerable to your blade in Dusk. After the fight, stand on the left seal in Dawn for a second. Run right and switch to Dusk. Stop on the right seal and use Reprise immediately. Stay there while your recording lights the left seal. You can retry freely. Double jump onto the right moon ledge in Dusk, then double jump left to the upper bell. Ring it from anywhere along that ledge.

## How the port works

- **choir.gd** runs combat, sound, controls and Reprise. It records one pose per 120 Hz tick. The ghost uses those poses and the recorded blade world, so it can strike across worlds without rerunning movement physics.
- **guardian.gd** and **guard.gd** hold movement, attacks and animation state. **ledge.gd** draws each platform in the editor and at runtime.
- **stage.gd** draws the animated cast, HUD, effects and menus. **shift.gdshader** blends the backgrounds outward from the shift location.
- The shared [Blender workflow](../blender/README.md) regenerates the artwork. After a rebuild let Godot reimport the changed textures.

From the repository root, run the following commands with Godot on the command path.

    godot --headless --import
    godot --headless --script godot/test.gd

The test uses a scripted sequence of movement and combat inputs to defeat the guards, light both seals, reach the upper ledge and ring the bell. Separate checks exercise reflection, movement, Shelter, seal allegiance and the last replay frame. Run against the default room settings. Custom layouts may need different inputs.
