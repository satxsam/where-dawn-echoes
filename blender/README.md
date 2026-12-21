# Owl Guardian • playable animation lab

Open the parent folder’s **index.html**. Start a room and press **V** or click the right stick (R3) to cycle the three renderers. Tab opens the studio. Choose a style, then use Back to resume or Save playable HTML to share the selected style. Cel is the initial setting. Both Blender renderers share the same poses, origin, attack timings and collision geometry. The illustrated option retains the original three poses.

## Edit and rebuild

Open **OwlGuardian.blend** in Blender 5.3.1. Press Space to play. F12 renders the current pose. The model has editable geometry, a 25-bone rig and materials without external textures. Select OWL in the Outliner, enable viewport overlays and enter Pose Mode. Try changing the Rapier bone's local Y rotation on frame 117, insert a key, and compare with frame 113. Save the file. From the repository root run

    node build.mjs --blender

This loads your saved file in background mode, checks blade clearance, renders two passes, packs WebP atlases with a shared pivot and rebuilds the self-contained game. It never saves over the Blender project. Reload index.html. Normal builds and tests use the committed atlases and require only Node 18 or later. Rerendering also requires Blender and Python 3 with Pillow and WebP support. Override the BLENDER or PYTHON environment variables for custom executable paths. For example, on macOS the Blender executable may be /Applications/Blender.app/Contents/MacOS/Blender.

The build renders the frames listed in render_game.py. Studio uses the saved materials under studio lights. Cel replaces materials in memory with three light bands based on surface normals, then pack_game.py adds an ink outline. Use material diffuse colors to set the cel palette. Leave the rig origin, projected floor and object names intact. A failed trim check means a pose reached the camera edge. The vault's authored vertical trajectory is removed at render time so jumping follows the game physics.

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

The studies share a marked timeline at 24 fps. Shots in the game are retimed by the simulation. The rig uses baked two-link leg keys and six weighted scarf joints. The cloak moves as a group. A single full-body pose plays at a time, so an attack can interrupt the visible run cycle. Blade effects represent the reach beyond the physical rapier. Test balance and leg sliding after major pose edits.

## Optional original five-study viewer

The separate showreel covers only the first five studies. Run the following from this blender directory to refresh the local MP4 and HTML viewer.

    blender -b OwlGuardian.blend --python-exit-code 1 --python-expr "import bpy; s=bpy.context.scene; s.render.resolution_percentage=75; s.cycles.samples=4; s.render.use_persistent_data=True" -o //renders/f_#### -s 1 -e 208 -a
    blender -b --factory-startup --python-exit-code 1 -P reel.py
    python3 package.py

Codex built the model and poses procedurally from the existing owl design. For a pristine reconstruction, copy guardian.py and moves.py to an empty folder and run the two commands below in order. This recreates the original authoring state and cannot retain manual edits. Normal exports never invoke these scripts.

    blender -b --factory-startup --python-exit-code 1 -P guardian.py
    blender -b OwlGuardian.blend --python-exit-code 1 -P moves.py
