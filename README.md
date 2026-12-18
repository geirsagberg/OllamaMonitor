# OllamaMonitor

A tiny macOS menu bar icon that shows whether Ollama has a model loaded.

![The menu, showing memory pressure and a loaded model](docs/menu.webp)

- **Outlined chip:** no model is loaded, or Ollama is not running.
- **Solid chip:** a model is loaded.

Click the icon to see the system memory pressure (green, yellow or red, as in Activity Monitor) and each loaded model's memory use, GPU share, maximum context and unload time. **Unload now** frees its memory.

It reads Ollama's local API at `127.0.0.1:11434` every two seconds. This does not keep models loaded.

## Install

Needs macOS 14 and Swift 6.2 or later.

```sh
./scripts/build-app.sh
cp -R .build/OllamaMonitor.app /Applications/
open /Applications/OllamaMonitor.app
```

To start it at login, add it in **System Settings > General > Login Items**.

## Test

```sh
swift test
```
