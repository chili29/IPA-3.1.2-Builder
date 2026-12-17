# TouchMusic — iPhone OS 3.1.2 starter source

This is source code, not a compiled IPA. It is written using manual reference counting and old UIKit/MediaPlayer APIs for the ARMv6-era iPod touch.

## Included
- Music / Lyrics / Settings tabs.
- System media-library picker and playback using MediaPlayer.framework.
- Basic LRC timestamp parsing and highlighting synchronized to playback position.
- Settings information screen.

## Build
Create a new iPhone OS Application project in a compatible legacy Xcode version using the iPhone OS 3.1.2 SDK. Add `TouchMusic/main.m`, set `TouchMusic/Info.plist` as the Info.plist, link UIKit.framework and MediaPlayer.framework, set deployment target to 3.1.2, architecture to armv6, and do not enable ARC. The app delegate is declared in main.m.

The project intentionally does not use `UIWindow.rootViewController`, which is not available on iPhone OS 3.x.

## Lyrics
Copy `.lrc` files into the app's Documents directory using your installation/development workflow. Open Lyrics → Load LRC. Supported timestamp format is `[mm:ss.xx] lyric text` (one timestamp per line).

## Current limitations
- Prototype UI, not a pixel-perfect clone of Apple's Music app.
- No access to system-wide Wi-Fi, brightness, date/time or SpringBoard settings from a normal app.
- No modern document picker; LRC files must be copied into Documents.
- LRC parser is basic and does not yet handle multiple timestamps on one line or all metadata directives.
- Settings tab is a placeholder; font-size preference is not yet wired into the lyrics view.
- Media library access is through Apple's picker; it does not import arbitrary audio files.
