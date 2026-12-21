# Where Dawn Echoes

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
| Freeze and choose an echo action | Q | RB |
| Replay / heal | J / K | X / B |
| Ring a liberated bell | E | Y |
| Pause or cancel echo | Esc | Menu ☰ |
| Menu | Up, down, Enter | D-pad, A |
| Guide / restart room | H / R | Pause for menu |
| Studio / mute / fullscreen | Tab / M / F | Use keyboard |

Connect your controller before launching. Focus the game and press a button to switch prompts. The game reads the first controller with a standard browser mapping. If nothing happens, check macOS Bluetooth or Windows settings, reconnect, and try Chrome. For a local server, run `python3 -m http.server 8000 --bind 127.0.0.1` from this folder and open http://127.0.0.1:8000/. The studio uses mouse and keyboard.

## A playtest for two people

1. Play through the choir before opening the studio. Try to describe what the game remembers.
2. Let the other player pick one thing that feels wrong. For example, does the beetle give you too much warning?
3. Open Tab after a run and **Pin as A**. Change only warning time. Playtest the same room, then press Tab and compare hits and time. Faster could mean the player learned the room. Swap the order and try again.
4. Drag the circular handles to move actors, ledges, bells and feathers. Toggle hitboxes to inspect contact. **Playtest** starts the selected room. Applying edits restarts that room. **Save playable HTML** downloads a new standalone game with those rules and rooms. It starts from the title. Edits aren't saved automatically.

A hint for the choir if you get stuck: stand in one floor circle, run to the other, press Q then J and stay there. The replay must include time in the first circle. You get unlimited attempts during the puzzle. The Keeper will remember this lesson.

## Source and sharing

- **index.html** is the generated release. Edit the sources below and rebuild it.
- **game.js** holds room layouts, enemy decisions, the 120 Hz simulation, replay history and synthesized music.
- **renderer.js** contains Canvas 2D drawing, atlas frames, effects, HUD and menus.
- **studio.js**, **input.js** and **template.html** handle editing, exporting, player input and page layout.
- **art/** and [ART.md](ART.md) contain the packed assets and prompts. See [DESIGN.md](DESIGN.md) for production notes.

With Node.js 18 or later in this folder, run `node test.mjs` and `node build.mjs`. No npm install. The tests run a deterministic simulation including scripted clears of the default rooms. Changes to timing or layouts may require updating the scripted inputs. Browser rendering, input hardware and balance need separate playtests.

Share just index.html to play, or send the source ZIP and extract first. To publish from the local Git checkout, create an empty repository on GitHub, copy its URL, then run `git remote add origin YOUR_REPO_URL` and `git push -u origin main`. For a hosted game, serve the repository root as a static site. The ZIP is a source snapshot. A Git bundle can be cloned with `git clone where-dawn-echoes.bundle where-dawn-echoes` to keep commit history.

## License

The [MIT License](LICENSE) covers this project’s code, documentation, and bundled artwork to the extent we hold rights in them. Keep the license notice with copies and substantial portions of the project. The standalone HTML includes the notice so it travels with exported remixes.
