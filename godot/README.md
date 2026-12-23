# Where Dawn Echoes in Godot

Import **project.godot** from the repository root in Godot 4.8. **F5** runs the campaign. **F6** runs the open scene as a standalone playtest. The Mac launcher **Play Godot.command** starts the campaign with the installed engine.

## Three notes

**Enter** or **A** starts the story. Press again to skip, or use Esc or Menu. The campaign root has a **Show Prologue** option. A standalone room skips the film. You can run [prologue.tscn](prologue.tscn) on its own with F6.

Your companion watches enemy windups, investigates feathers, rests on your shoulder and moves closer when you are hurt. Give it a few seconds near a seal puzzle and it will demonstrate where to go. Only your own Reprise can actually hold the other seal. After spending Echo, the companion gradually brightens as your charge returns.

After the encounter, go to the three lights. Press **E** or **Y** to whistle and **L** or **LB** to shift. The echo replies in the opposite world. Shift during the phrase to queue the reply, or wait as long as you like. Watch the three lights for the rhythm with the sound off. Find all five feathers for an extra answer at the ferry.

The opening and playable rooms share the [harbor illustrations](../ILLUSTRATIONS.md). The prologue combines those layers with a Blender cast, water reflections and a 32-second AnimationPlayer track. The two sound tracks separate the calls and ambience from the score, so **N** keeps the calls audible. **M** mutes both.

## Pick a room

| Scene | Encounter | Try in the Inspector |
|---|---|---|
| [The Sunken Walk](sunken_walk.tscn) | Bronze Stag | Change the center ledge from Moon to Both. |
| [A House of Wings](house_of_wings.tscn) | Singer and beetle | Move the Singer's spawn along the roof. |
| [The Drowned Choir](choir.tscn) | Gilded Sentinel and Echo puzzle | Bring the seals closer together to shorten the replay. |
| [The Empty Ferry](empty_ferry.tscn) | Mirror Hunter and two Singers | Select the root and lower Warning Scale to 0.65. |
| [The Tide Gate](tide_gate.tscn) | Twin Regents | Move the two side ledges and test the escape routes. |

## Build a variation

1. Duplicate a room in the FileSystem dock, give it a new filename and open the copy. The root holds its title, hints, memory line, running speed, jump impulse, attack warning scale and replay duration.
2. Select a ledge under **Platforms**. Drag its left edge in the 2D view and set **Width** and **World** in the Inspector. Its artwork and one-way landing test use those same values. Keep **Floor** in place for the ground and floor overlook interaction.
3. Duplicate a marker under **Guards**. Choose **Kind** in the Inspector. The preview changes immediately. Marker names are cosmetic. Put ground enemies at the height of a platform and use a single warden for a Twin Regents encounter.
4. Move **Guardian**, **Overlook** and **Feather** to set the start and goals. Place the overlook marker at platform height. A room with both **DawnSeal** and **DuskSeal** requires a duet. In a warden encounter it occurs halfway through the fight. Otherwise it follows the last guard. Keep the two seal markers together as a pair or remove both.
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
| Whistle at the overlook | E | Y |
| Pause or cancel Echo | Esc | Menu |
| Cel or Studio rendering | V | Right stick click |
| Toggle shake and vibration | C | D-pad down while paused |
| Toggle music | N | D-pad up while paused |
| Restart, mute, fullscreen | R, M, F | While paused, use X, Y or View respectively |

The title shows the connected controller name. Input works on any controller slot. Disconnecting the active controller during play pauses the room. Reconnect and press A or use Enter to resume.

The Singer and Sentinel are vulnerable to your blade in Dusk. After the fight, stand on the left seal in Dawn for a second. Run right and switch to Dusk. Stop on the right seal and use Reprise immediately. Stay there while your recording lights the left seal. You can retry freely. Double jump onto the right moon ledge in Dusk, then double jump left to the upper overlook. Whistle from anywhere along that ledge, then shift to hear the reply.

## Campaign

Enter or A continues after each answer. Restarting a room restores your hearts and guards. The campaign remembers feathers you already collected during that run, including after a retry. Returning to the title after the finale resets the count. There is no disk save.

The Mirror Hunter rushes when you switch to Dawn and fires when you switch to Dusk. At the Tide Gate, hit each Regent in its own world down to nine health. Light the two seals with Reprise while dodging incoming shots. Finish the twins within ten seconds of each other or the fallen Regent returns with five health. The red columns mark quake damage at every height. Dash through them or move clear.

## Sound

Try opening [The Drowned Choir](choir.tscn) in Godot and pressing **F6**. Listen for the whistle as you shift worlds. Dawn carries it over strings. Dusk answers in a lower register with a pulse underneath. **N** fades out the score so you can hear the water and wingbeats. **M** silences everything. Both settings last through retries and room changes until you quit.

- To change a room, select its root and adjust **Wind**, **Water** and **Voices** under **Atmosphere** in the Inspector. Voices are part of the score. Wind and water remain audible with music off.
- To rebalance the effects, edit the gains in [soundscape.gd](soundscape.gd). The campaign keeps one player per cue and six continuously looping tracks. The mix follows the world, menus and Regent phase. Sealing the twins silences the drums. Completing the duet brings them back at twice their original gain.
- To change the melody or instruments, edit [render.py](../sound_design/render.py). All audio comes from synthesized tones, filtered noise and generated reverb. The repository includes the rendered stereo Vorbis loops and WAV effects in [audio](../audio). Playing or exporting the game requires no Python tooling.

To regenerate the audio from the repository root, use Python 3 with NumPy and SoundFile installed in your Python environment. This overwrites the audio assets. Keep the Godot import settings so the six 64-second tracks loop together.

    python3 sound_design/render.py
    python3 sound_design/prologue.py
    godot --headless --import

## Shared code and tests

- **campaign.gd** advances through the ordered scenes. **room.gd** runs the shared 120 Hz simulation, input, effects, sound, calls and replay. Ghosts retain their recorded blade world.
- **guardian.gd** and **guard.gd** control the characters. **ledge.gd**, **spawn.gd** and **landmark.gd** preview the layout in the editor.
- **companion.gd** directs the little owl. **crossing.gd** handles the whistle, buffered shift and answering phrase. **prologue.tscn** contains the opening timeline.
- **stage.gd** draws the animated cast, HUD and menus. **shift.gdshader** reveals the other sky. The [Blender workflow](../blender/README.md) updates the shared WebP sheets and JSON frame data in **art/**.

Run these commands from the repository root with Godot on the command path.

    godot --headless --import
    godot --headless --script godot/test.gd
    godot --headless --script godot/test_feedback.gd
    godot --headless --script godot/test_kindred.gd
    godot --headless --script godot/test_campaign.gd
    godot --headless --max-fps 60 --script godot/test_audio.gd

The Choir test checks movement, combat and the upper overlook. The campaign test starts each room independently, checks Hunter counters and the Regents' damage and revival rules, then plays through all five encounters, feathers, seals, replies and transitions. Both tests assume the original room layouts.

The audio test uses the silent audio driver to sample the mix and check looping, crossfades, pause, mute, room transitions and the Regent percussion changes.

## Living world

Each room has a **District** node between Sky and Platforms. Choose a place in the Inspector, adjust Parallax to change how far the near scenery follows the player, or set Weather to zero to remove rain. Play the room with **F6** to see the moving layers. District, including its screen-space water reflection, draws before the ledges and characters. None of the scenery participates in collisions.

The Sunken Walk has tiled rooftops and windblown washing. Approach the flock in A House of Wings or switch worlds to scatter it. In the Drowned Choir, four warm panes survive at Dawn. The two missing panes light up at Dusk. The Empty Ferry shares its [painted boat](../art/ferry.png) with the opening. At the Tide Gate, the lantern tied to a red scarf pulses with the call. The distant lighthouse flashes in reply.

- Select a ledge or floor in the editor and change **Surface** to Choir, Roof, Wharf or Seawall. Only **Width**, position and **World** affect the landing test.
- The [sky shader](shift.gdshader) samples the painting at a lower resolution and limits brightness and saturation behind the action. Turn on **Mipmaps → Generate** in the Import dock for new sky textures. Press **F6** to check both worlds at gameplay size.
- [spirit.gd](spirit.gd) uses one [flight sheet](../art/echo-flight.png) in the rooms, menu and story. To change the silhouette, edit [paint_spirit.gd](../tools/paint_spirit.gd). The script draws the crown, feather layers and two scarf tails, checks for clipped poses and bakes the frames into a transparent atlas. Run from the project root.

      godot --headless --script tools/paint_spirit.gd
      godot --headless --import

## Combat and animation

- Tap jump again in midair to unfold both wings. The 13-frame motion, drifting feathers and air sound mark the second jump. Flight distance and collision shapes stay the same. See the [Blender notes](../blender/README.md#editing-the-wingbeat-and-fabric) for the wing controls and packed textures.
- Reflect a shot in the first 50 ms of the active blade to earn up to one quarter of an Echo charge. Later reflections and replayed strikes still return shots. A gold burst marks a perfect parry.
- Hit recoil on enemies is visual. Defeated enemies finish their animation outside the simulation, so they immediately stop dealing damage or blocking the overlook. Camera kick and vibration can be disabled together for the session. Vibration depends on controller support.
- To see the idle clips, stand facing a drop, wait a few seconds on flat ground, stand still after casting Reprise, or rest with one heart.

The feedback test checks jump impulse, the double-jump limit, idle animations, parry rewards, defeat cleanup, and the comfort toggle. It cannot verify the physical feel of a controller.

## Rebuild the story cast

The saved rigs stay intact. The renderer adjusts the proportions, clothing, colors and poses in memory for the younger siblings. The older spirit and perch studies remain on this sheet for reference. The game uses the separate flight sheet described above. The packer checks all 89 frames and creates the shared atlas and pivots. Run from the repository root with Blender, Python and Pillow.

    blender -b blender/OwlGuardian.blend --python-exit-code 1 -P blender/prologue.py
    blender -b blender/Cast.blend --python-exit-code 1 -P blender/prologue.py
    python3 blender/pack_story.py
    godot --headless --import

The kindred test covers opening playback and skip, companion behavior, the muted route, early inputs and delayed answers. The campaign test covers the five-feather path.
