# Where Dawn Echoes • playable animation lab

Open the parent folder’s **index.html**. Start a room and press **V** or click the right stick (R3) to cycle the three renderers. Tab opens the studio. Choose a style, then use Back to resume or Save playable HTML to share the selected style. Cel is the initial setting. Both Blender renderers share the same poses, origin, attack timings and collision geometry. The illustrated option retains the original three poses.

## Supporting cast

Open **Cast.blend** and press Space to play all seven studies together. Select an armature in the Outliner, enable overlays and use Pose Mode. Each character has its own action. The two flyers share a wing layout and the four armored figures share a skeleton layout. Try changing the Sentinel's GripR rotation at frame 30, then save and run `node build.mjs --cast` from the repository root. Reload **index.html** and choose **Cast gallery** to compare the hammer windup in both styles.

| Frames | Purpose |
|---|---|
| 1–16 | Walk and wing cycles |
| 17–32 | Windup |
| 33–40 | Impact or dive |
| 41–48 | Recovery |
| 49–56 | Armored figures draw back for a shot or rush |
| 57–64 | Release and return |
| 65–80 | Defeat |

Enemy warning time in the design studio stretches the windup. The red markers still show the actual danger area. Defeated enemies finish their animation outside the combat simulation. The twins appear in the same place, with Dawn and Dusk selecting different armatures. Illustrated mode keeps the shared original armored sprite.

The exporter isolates each top-level character collection in memory. Keep the armature's actor property and collection membership intact. The sprite pivot is at the feet for walkers and the body center for flyers. In art/cast.json, each frame stores x, y, width, height, then the two offsets from that pivot. Both WebP atlases use identical rectangles. The game scales each character by its intended height divided by pixels in the manifest. Source reconstruction uses `blender -b --factory-startup --python-exit-code 1 -P cast.py` in an empty directory containing a copy of cast.py. Rebuilding sprites from a saved scene never runs the reconstruction script.

## Guardian and full rebuild

Open **OwlGuardian.blend** in Blender 5.3.1. Press Space to play. F12 renders the current pose. The model has editable geometry, a 29-bone rig and two packed texture maps. Select OWL in the Outliner, enable viewport overlays and enter Pose Mode. Try changing the Rapier bone's local Y rotation on frame 117, insert a key, and compare with frame 113. Save the file. From the repository root run

    node build.mjs --blender

This loads both saved scenes in background mode, checks blade clearance, renders two passes, packs WebP atlases with a shared pivot and rebuilds the self-contained game. It never saves over the Blender project. Reload index.html. Normal builds and tests use the committed atlases and require only Node 18 or later. Rerendering also requires Blender and Python 3 with Pillow and WebP support. Override the BLENDER or PYTHON environment variables for custom executable paths. For example, on macOS the Blender executable may be /Applications/Blender.app/Contents/MacOS/Blender.

The build renders the frames listed in render_game.py. Studio uses the saved materials under studio lights. Cel rebuilds the lights in memory as three bands based on surface normals. It retains an image node named **Woven detail**, multiplying it over the bands before pack_game.py adds an ink outline. Use material diffuse colors to set the cel palette. Leave the rig origin, projected floor and object names intact. A failed trim check means a pose reached the camera edge. The vault's authored vertical trajectory is removed at render time so jumping follows the game physics.

| Study | Frames | Game use |
|---|---|---|
| Breathe | 1–48 | Idle, including blink |
| Sprint | 50–65 | One cycle per 90 pixels of running |
| Vault | 67–102 | Rising and landing sections |
| Lunge | 104–135 | Dusk heavy strike |
| Turnaround | 137–208 | Preview only |
| Fall | 211–219 | Descent |
| Wingbeat | 221–233 | Second jump with game-rendered feather burst |
| Dash | 235–245 | Directional dash |
| Quick cut | 247–257 | Dawn light strike |
| Recoil | 259–269 | Damage reaction |
| Kneel | 271–294 | Defeat |
| Peer over edge | 300–328 | Face the drop at the end of a ledge |
| Listen for echo | 332–360 | Cast Reprise while standing still |
| Preen | 364–392 | Remain idle for a few seconds |
| Last heart | 396–424 | Rest with one heart |

### Editing the wingbeat and fabric

Scrub frames **221–233**. Frame 223 shows the open wings and 225–227 the power stroke. In Pose Mode, **Wing.L** and **Wing.R** sweep the two sides of the cloak, with **Fan.L** and **Fan.R** spreading the outer feathers. The cloak is their common parent. The wing controls return to rest before and after this clip. Godot plays the motion in 0.32 seconds, independently of the jump impulse.

Select **Ribbon** and switch to Material Preview or Rendered view. Open the **Pinion** UV layer in UV Editing. The two packed images are **Ferryman braid** on the scarf tails and **Barred down** on the crest, cheeks and mantle. The material-color solid view hides the maps. Keep the name of the image node if you replace its image. Render both styles and check gameplay size before adding finer details.

To refresh the Godot guardian only, run from the project root with the same Blender and Pillow dependencies as the full export.

    blender -b blender/OwlGuardian.blend --python-exit-code 1 -P blender/floor.py -P blender/render_game.py
    python3 blender/pack_game.py
    godot --headless --import

The render exports projected rapier tips alongside the poses. The Godot blade trail follows those points while the glow extends to combat range. If you change the rapier length, update the tip in render_game.py.

The studies share a marked timeline at 24 fps. Shots in the game are retimed by the simulation. The rig uses baked two-link leg keys and six weighted scarf joints. The cloak moves as a group. A single full-body pose plays at a time, so an attack can interrupt the visible run cycle. Blade effects represent the reach beyond the physical rapier. Test balance and leg sliding after major pose edits.

## Optional original five-study viewer

The separate showreel covers only the first five studies. Run the following from this blender directory to refresh the local MP4 and HTML viewer.

    blender -b OwlGuardian.blend --python-exit-code 1 --python-expr "import bpy; s=bpy.context.scene; s.render.resolution_percentage=75; s.cycles.samples=4; s.render.use_persistent_data=True" -o //renders/f_#### -s 1 -e 208 -a
    blender -b --factory-startup --python-exit-code 1 -P reel.py
    python3 package.py

Codex built the model and poses procedurally from the existing owl design. For a pristine reconstruction, copy guardian.py, moves.py, details.py and wings.py to an empty folder and run the commands below in order. This recreates the original authoring state and cannot retain manual edits. Normal exports never invoke these scripts.

    blender -b --factory-startup --python-exit-code 1 -P guardian.py
    blender -b OwlGuardian.blend --python-exit-code 1 -P moves.py
    blender -b OwlGuardian.blend --python-exit-code 1 -P details.py
    blender -b OwlGuardian.blend --python-exit-code 1 -P wings.py
