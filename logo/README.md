# ItemActions logo

Design direction "M4": flat dark tile, scales fading in from the bottom-right corner,
flat ice-white item slot with three dots, cyan spark with a soft glow.

| File | Use |
| --- | --- |
| `ItemActions-512.png` | Master, 512x512, transparent outside the tile. For CurseForge and the README. |
| `ItemActions-64.png` | 64x64, tuned for small sizes: thicker strokes, larger dots and spark, no scale texture. |
| `ItemActions-64.tga` | The same 64x64 image as uncompressed 32-bit TGA, for `## IconTexture` in the .toc. Not yet copied into `Textures/` or referenced from the .toc. |
| `idrigos-frame-512.png` | The empty house frame, 512x512, for future idrigos addons. Only the centre symbol changes. |
| `ItemActions.svg`, `ItemActions-small.svg`, `idrigos-frame.svg` | Vector sources for the three images above. |

Colours: tile `#102A6E` to `#060F2E`, border `#3C74D6`, scales `#5C9BFF`, symbol `#EEF8FF`, spark `#7FE3FF`, glow `#2FA8FF`.

This folder is design source. Exclude it from the packaged addon (`.pkgmeta` ignore) unless the files are wanted in the release zip.
