# Making a game about a second voice

The design question was whether a player could cooperate with someone who no longer exists. The player leaves a short record of where they were and when they struck. One choice turns those movements into an ally. The other spends the same charge on safety. The feathers give the echo a family history.

## What the prototype tests

The first two rooms teach the verbs. In the third, a single body cannot occupy both circles. The player must understand when the recorded path starts. The final fight asks for that same action under fire. A player who prefers healing can still complete the puzzle because the recorder recharges for free there.

On the dawn-dusk branch the two circles belong to different worlds. The same recording can touch both, but the live player and replay still need to light them together. The left circle responds only to Dawn and the right only to Dusk.

Each sample stores the hero pose, world, blade and attack ID. A strike keeps the world where it started even if the player shifts during the swing. A dash similarly keeps its initial length. The two Regents share a position and counter with different moves. Their health is tracked separately, so an echo can attack one while the player attacks the other. A replay follows saved positions, so moving enemies can escape a formerly successful attack. Each enemy remembers the last live and replayed attacks separately. Hit stop pauses the simulation, including the recording. On entering the boss interlude the old recording is cleared, including a replay that might have dealt the triggering hit. A test covers that transition.

## What AI contributed

The brief supplied the intended audience, game references and goal of making design accessible. Codex developed the concept, wrote the game, sound synthesis, editor, packaging and scripted tests. OpenAI's built-in image generation tool produced the illustrations and sprite sheets. The prompts are in ART.md. The character frames are selected at runtime, while code handles motion, collisions, attack timing, lighting and particles. No downloaded game assets, music tracks or game-engine packages are needed.

A useful critique is that the hero still has only a few poses. The run cycle lacks real footfalls, the smaller knight shares an atlas frame with the boss, and two rooms reuse the skyline. The short synthesized score repeats. The editor allows impossible layouts. The simulation can establish that a route works under specified inputs, but cannot tell whether a first-time player reads a warning or finds a fight satisfying. This is a short prototype. A larger production would need additional animation, accessibility work, hardware tests and independent art and rights review.

## An experiment beyond the sliders

Ask a player whether they would rather predict the enemy or coordinate with their past self. Then give a coding assistant this brief in a fresh Git branch.

> Add an optional rule called Counterpoint. When a live strike and an echo strike hit the same enemy within 180 milliseconds, stagger it for half a second. Give this a distinct two-note sound. Keep the default game unchanged. Expose the window in the studio, add tests for both sides of the timing boundary, and preserve the boss transition.

Before playing, predict how that change affects healing decisions. Afterward, ask the player what they actually did. Keep the change only if it makes the decision more interesting.
