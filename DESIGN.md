# Making a game about a second voice

The design question was whether a player could cooperate with someone who no longer exists. The player leaves a short record of where they were and when they struck. One choice turns those movements into an ally. The other spends the same charge on safety. The feathers give the echo a family history.

## The call and the reply

Each room ends with a choice of when to shift. At the three lights the guardian whistles the siblings’ tune. The player can shift during the call or let the silence stretch. In the other world the little owl answers. The three notes illuminate in opposite directions so the exchange is readable with sound off. At the Tide Gate, the lantern by the red scarf flashes with the call and the distant lighthouse answers. Finding all five feathers adds one final phrase.

The little owl watches for danger and demonstrates a seal when the player hesitates. It cannot hold the seal on its own. Spending a recording on Reprise turns the owl into the second voice the puzzle requires.

## What the prototype tests

The first two rooms teach the verbs. In the third, a single body cannot occupy both circles. The player must understand when the recorded path starts. The final fight asks for that same action under fire. A player who prefers healing can still complete the puzzle because the recorder recharges for free there.

The two circles belong to different worlds. The same recording can touch both, but the live player and replay still need to light them together. The left circle responds only to Dawn and the right only to Dusk.

Each sample stores the hero pose, world, blade and attack ID. A strike keeps the world where it started even if the player shifts during the swing. A dash similarly keeps its initial length. The two Regents share a position and counter with different moves. Their health is tracked separately, so an echo can attack one while the player attacks the other. A replay follows saved positions, so moving enemies can escape a formerly successful attack. Each enemy remembers the last live and replayed attacks separately. Hit stop pauses the simulation, including the recording. On entering the boss interlude the old recording is cleared, including a replay that might have dealt the triggering hit. A test covers that transition.

## What AI contributed

The brief supplied the intended audience, game references and goal of making design accessible. Codex developed the concept, wrote the game, sound synthesis, Godot scene tools, packaging and scripted tests. OpenAI's built-in image generation tool produced the illustrations and sprite sheets. See [art sources](ART.md) and [illustration prompts](ILLUSTRATIONS.md). The character frames are selected at runtime, while code handles motion, collisions, attack timing, lighting and particles. The project includes its own artwork, animation atlases and synthesized music. Godot runs the game without a live AI service.

The harbor appears from several angles, and the short score loops. An edited room can still become impossible. Automated playthroughs check a route under specified inputs. Watching someone play is how we find out whether a first-time player reads a warning or enjoys the fight.

## A design experiment

Ask a player whether they would rather predict the enemy or coordinate with their past self. Then give a coding assistant this brief in a fresh Git branch.

> Add an optional rule called Counterpoint. When a live strike and an echo strike hit the same enemy within 180 milliseconds, stagger it for half a second. Give this a distinct two-note sound. Keep the default game unchanged. Expose the timing window in the Godot Inspector, add tests for both sides of the timing boundary, and preserve the boss transition.

Before playing, predict how that change affects healing decisions. Afterward, ask the player what they actually did. Keep the change only if it makes the decision more interesting.
