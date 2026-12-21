# Owl Guardian • Animation lab

Open **OwlGuardian.blend** in Blender 5.3.1. Press Space to play. F12 renders the current pose with studio lighting. The model uses built-in materials and editable geometry.

For a local demo, open **renders/OwlGuardian.html** or **renders/OwlGuardian.mp4**. The interactive viewer supports Space to pause, arrow keys to step, and a speed control. These generated previews are ignored by Git.

| Study | Loop frames at 24 fps | Detail |
|---|---|---|
| Breathe | 1–48 | Chest, head turn, scarf and blink |
| Sprint | 50–65 | One in-place stride |
| Vault | 67–102 | Crouch, takeoff and landing |
| Lunge | 104–135 | Weight transfer and rapier thrust |
| Turnaround | 137–208 | Full turn under fixed lights |

Five ranges share a single action with matching endpoint keys just beyond each loop. Save a copy before editing. Select OWL in the Outliner, enable viewport overlays and enter Pose Mode. Try changing Rapier's local Y rotation on frame 117 and key it. Compare with the windup on frame 113. The 25 short bones are joint pivots. Hips controls translation, Root controls facing and Blink scales along Z. A two-link leg solve is baked into rotation keys. The scarf has six weighted joints. The mantle moves as a rigid group. The game still uses its original sprites.

## Reproduce

Run from the blender folder. To recreate the original model, copy guardian.py into an empty directory and run the first command there. The script refuses to replace an existing project without explicit permission. Regeneration cannot preserve hand edits. To render an existing model skip the first command.

    blender -b --factory-startup --python-exit-code 1 -P guardian.py
    blender -b OwlGuardian.blend --python-exit-code 1 -P floor.py
    blender -b OwlGuardian.blend --python-exit-code 1 --python-expr "import bpy; s=bpy.context.scene; s.render.resolution_percentage=75; s.cycles.samples=4; s.render.use_persistent_data=True" -o //renders/f_#### -a
    blender -b --factory-startup --python-exit-code 1 -P reel.py
    python3 package.py

The last command uses Pillow with WebP support to make the HTML viewer. The others only need Blender. Backups and renders are ignored. Codex built the model and motion procedurally from the existing owl design.
