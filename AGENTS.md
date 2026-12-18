# AGENTS.md

Commit straight to `main`. Don't create branches or pull requests unless asked.

To try a code change in the installed app, quit it, copy `.build/release/OllamaMonitor` from `swift build -c release` into `/Applications/OllamaMonitor.app/Contents/MacOS/`, re-sign with `codesign --force --sign - /Applications/OllamaMonitor.app` and reopen it. Run `scripts/build-app.sh` only when the bundle itself changes, such as `Info.plist` or the icon.
