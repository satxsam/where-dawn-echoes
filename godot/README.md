# Where Dawn Echoes in Godot

Import **project.godot** from the repository root in Godot 4.8. **F5** runs the campaign. **F6** runs the open scene as a standalone playtest. The Mac launcher **Play Godot.command** starts the campaign with the installed engine. The browser game uses the same artwork and has its own separate room data.

## Pick a room

| Scene | Encounter | Try in the Inspector |
|---|---|---|
| [The Sunken Walk](sunken_walk.tscn) | Bronze Stag | Change the center ledge from Moon to Both. |
| [A House of Wings](house_of_wings.tscn) | Singer and beetle | Move the Singer's spawn along the roof. |
| [The Drowned Choir](choir.tscn) | Gilded Sentinel and Echo puzzle | Bring the seals closer together to shorten the replay. |
| [The Empty Ferry](empty_ferry.tscn) | Mirror Hunter and two Singers | Select the root and lower Warning Scale to 0.65. |
| [The High Belfry](high_belfry.tscn) | Twin Regents | Move the two side ledges and test the escape routes. |

## Build a variation

1. Duplicate a room in the FileSystem dock, give it a new filename and open the copy. The root holds its title, hints, memory line, running speed, jump impulse, attack warning scale and replay duration.
2. Select a ledge under **Platforms**. Drag its left edge in the 2D view and set **Width** and **World** in the Inspector. Its artwork and one-way landing test use those same values. Keep **Floor** in place for the ground and floor bell interaction.
3. Duplicate a marker under **Guards**. Choose **Kind** in the Inspector. The preview changes immediately. Marker names are cosmetic. Put ground enemies at the height of a platform and use a single warden for a Twin Regents encounter.
4. Move **Guardian**, **Bell** and **Feather** to set the start and goals. Place the base of the bell at platform height. A room with both **DawnSeal** and **DuskSeal** requires a duet. In a warden encounter it occurs halfway through the fight. Otherwise it follows the last guard. Keep the two seal markers together as a pair or remove both.
5. Save and press **F6**. Completing a standalone room lets you replay it. To add your variation to the campaign, open [campaign.tscn](campaign.tscn), select **Campaign**, and add the new scene to **Rooms** in the Inspector. Array order is play order. Press **F5** to test it.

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
| Toggle shake and vibration | C | D-pad down while paused |
| Toggle music | N | D-pad up while paused |
| Restart, mute, fullscreen | R, M, F | While paused, use X, Y or View respectively |

The title shows the connected controller name. Input works on any controller slot. Disconnecting the active controller during play pauses the room. Reconnect and press A or use Enter to resume.

The Singer and Sentinel are vulnerable to your blade in Dusk. After the fight, stand on the left seal in Dawn for a second. Run right and switch to Dusk. Stop on the right seal and use Reprise immediately. Stay there while your recording lights the left seal. You can retry freely. Double jump onto the right moon ledge in Dusk, then double jump left to the upper bell. Ring it from anywhere along that ledge.

## Campaign

Enter or A continues after each bell. Restarting a room restores your hearts and guards. The campaign remembers feathers you already collected during that run, including after a retry. Returning to the title after the finale resets the count. There is no disk save.

The Mirror Hunter rushes when you switch to Dawn and fires when you switch to Dusk. In the Belfry, hit each Regent in its own world down to nine health. Light the two seals with Reprise while dodging incoming shots. Finish the twins within ten seconds of each other or the fallen Regent returns with five health. The red columns mark quake damage at every height. Dash through them or move clear.

## Sound

Try opening [The Drowned Choir](choir.tscn) in Godot and pressing **F6**. Listen for the whistle as you shift worlds. Dawn carries it over strings. Dusk answers in a lower register with a pulse underneath. **N** fades out the score so you can hear the water and wingbeats. **M** silences everything. Both settings last through retries and room changes until you quit.

- To change a room, select its root and adjust **Wind**, **Water** and **Voices** under **Atmosphere** in the Inspector. Voices are part of the score. Wind and water remain audible with music off.
- To rebalance the effects, edit the gains in [soundscape.gd](soundscape.gd). The campaign keeps one player per cue and six continuously looping tracks. The mix follows the world, menus and Regent phase. Sealing the twins silences the drums. Completing the duet brings them back at twice their original gain.
- To change the melody or instruments, edit [render.py](../sound_design/render.py). All audio comes from synthesized tones, filtered noise and generated reverb. The repository includes the rendered stereo Vorbis loops and mono WAV effects in [audio](../audio). Playing or exporting the game requires no Python tooling.

To regenerate the audio from the repository root, use Python 3 with NumPy and SoundFile installed in your Python environment. This overwrites the audio assets. Keep the Godot import settings so the six 64-second tracks loop together.

    python3 sound_design/render.py
    godot --headless --import

## Shared code and tests

- **campaign.gd** advances through the ordered scenes. **room.gd** runs the shared 120 Hz simulation, input, effects, sound, bell and replay. Ghosts retain their recorded blade world.
- **guardian.gd** and **guard.gd** control the characters. **ledge.gd**, **spawn.gd** and **landmark.gd** preview the layout in the editor.
- **stage.gd** draws the animated cast, HUD and menus. **shift.gdshader** reveals the other sky. The [Blender workflow](../blender/README.md) updates the shared WebP sheets and JSON frame data in **art/**.

Run these commands from the repository root with Godot on the command path.

    godot --headless --import
    godot --headless --script godot/test.gd
    godot --headless --script godot/test_feedback.gd
    godot --headless --script godot/test_campaign.gd
    godot --headless --max-fps 60 --script godot/test_audio.gd

The Choir test checks movement, combat and the upper bell. The campaign test starts each room independently, checks Hunter counters and the Regents' damage and revival rules, then plays through all five encounters, feathers, seals, bells and transitions. Both tests assume the original room layouts.

The audio test uses the silent audio driver to sample the mix and check looping, crossfades, pause, mute, room transitions and the Regent percussion changes.

## Living world

Each room has a **District** node between Sky and Platforms. Choose a place in the Inspector, adjust Parallax to change how far the near scenery follows the player, or set Weather to zero to remove rain and lightning. Play the room with **F6** to see the moving layers. District, including its screen-space water reflection, draws before the ledges and characters. None of the scenery participates in collisions.

The Sunken Walk has flooded rooftops and windblown washing. In A House of Wings, approach the flock or switch worlds to scatter it. The Drowned Choir catches stray light through the rose window. The Empty Ferry has its own [boat illustration](ferry.svg), mooring lines and lanterns. The High Belfry animates the bells in the sky shader between two moving gear wheels.

## Combat and animation

- Tap jump again in midair to unfold both wings. The 13-frame motion, drifting feathers and air sound mark the second jump. Flight distance and collision shapes stay the same. See the [Blender notes](../blender/README.md#editing-the-wingbeat-and-fabric) for the wing controls and packed textures.
- Reflect a shot in the first 50 ms of the active blade to earn up to one quarter of an Echo charge. Later reflections and replayed strikes still return shots. A gold burst marks a perfect parry.
- Hit recoil on enemies is visual. Defeated enemies finish their animation outside the simulation, so they immediately stop dealing damage or blocking the bell. Camera kick and vibration can be disabled together for the session. Vibration depends on controller support.
- To see the idle clips, stand facing a drop, wait a few seconds on flat ground, stand still after casting Reprise, or rest with one heart.

The feedback test checks jump impulse, the double-jump limit, idle animations, parry rewards, defeat cleanup, and the comfort toggle. It cannot verify the physical feel of a controller.
