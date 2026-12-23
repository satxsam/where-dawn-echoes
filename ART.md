# Artwork

The character animations use original procedural models, materials and keyed armatures built with Blender Python. The editable sources are in [blender](blender/README.md). The two guardian sheets are cel.webp and model.webp. The guards use cast-cel.webp and cast-model.webp. All four sheets come from rendering the saved scenes.

The [illustration notes](ILLUSTRATIONS.md) include the cover, the harbor, the Drowned Choir, the Tide Gate, the ferry and the platform textures. The opening uses [additional Blender poses](godot/README.md#rebuild-the-story-cast) packed into **art/story.webp**.

The spirit uses [32 flight and 16 resting poses](art/echo-flight.png) drawn with curves in [Godot](tools/paint_spirit.gd). Its beak, swept crown and trailing scarf follow the silhouette of the title illustration. Both Cel and Studio use the same luminous apparition. See the [rebuild steps](godot/README.md#living-world).

The built-in OpenAI image generator also produced the following assets. The Choir samples just the ledge at the top of the original prop sheet in [ledge.gd](godot/ledge.gd). The rest of that sheet is unused. The original prompts for retired artwork remain in [Git history](https://github.com/satxsam/where-dawn-echoes/blob/089dc194dbf275be7e5ba60845c47c8703f3331a/ART.md).

## art/props.webp

Game assets for a 2D side-scrolling gothic fantasy platformer, transparent sprite sheet, landscape ratio 3:2. Hand-inked cel-shaded rich painterly illustration. EXACTLY FOUR isolated assets separated clearly with blank space. Upper half spanning nearly full width: a SINGLE long horizontal floating platform 7:1 aspect ratio, perfectly straight flat top, ancient cracked blue-black stone masonry with ivory moonlit lip, gothic carved arches with delicate antique gold tracery, tiny tufts of grass, a few little red poppies, a few hanging ivy vines below. Side elevation orthographic. Lower half: three evenly spaced separate items: left a ghostly luminous pale mint turquoise cute little flying owl spirit with swept back wings and long tail streamers, center a golden ornate cathedral bell hanging within a small elegant freestanding dark gothic pointed arch shrine with pedestal, right a tall slender wrought iron gothic lamppost with glowing warm lantern. NO FX outside the silhouettes, no shadows, no text, no frames, transparent background. All items completely visible and never touching.

## Earlier Choir studies

These two paintings are retained as references and excluded from desktop exports.

### art/choir.webp

Wide 16:9 hand painted atmospheric parallax BACKGROUND layer for original side view 2D gothic fantasy platformer. Moonlit interior of a gigantic half-submerged gothic abbey, intricate towering broken stained glass rose window above center sparkling like a luminous pale violet star, great carved organ pipes, vaulted flying buttresses, streaming moonlight, dark blue water, luminous scattered votive candles floating on the water, dusky lavender mist. Detailed pen and ink with painterly gouache anime background, beautifully art directed. Rich dark blue-black low contrast shadowy mist in lower half so characters will be readable. Background ONLY, no platform, no foreground, no floor, no people, no lettering, no UI. Full bleed.

### art/daychoir.webp

Built-in OpenAI image generation with art/choir.webp as the scene reference.

Game background, style-transfer edit of reference. Paint the DAWN parallel world of this exact scene, keeping identical framing and same silhouettes and architecture at precisely the same locations, 16:9 wide full bleed detailed hand-inked painterly anime fantasy game background. Now radiant and hopeful, the lost city before it fell. Through the rose window stream luminous warm golden rays across the organ pipes, radiant jewel-like colored glass, foliage and climbing roses draped down the sides of this holy cathedral, circular sun above, gold sparkles on the water. Retain deep cool desaturated shadows in the lower third for character readability. No text, UI, characters, platforms or frames.
