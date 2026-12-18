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

## Getting started with Ollama and Pi

The setup I use: Qwen4 35B-A3B on Ollama, with Pi as the coding agent. This script sets it up on macOS with Homebrew and Node.js. It overwrites Pi's `models.json` and `settings.json`.

```sh
#!/bin/sh
set -e
brew install ollama
brew services start ollama
until curl -s localhost:11434 >/dev/null; do sleep 1; done
ollama pull qwen4:35b-a3b-nvfp4

npm install -g @earendil-works/pi-coding-agent
mkdir -p ~/.pi/agent
cat > ~/.pi/agent/models.json <<'EOF'
{
  "providers": {
    "ollama": {
      "baseUrl": "http://localhost:11434/v1",
      "api": "openai-completions",
      "apiKey": "ollama",
      "models": [{ "id": "qwen4:35b-a3b-nvfp4", "reasoning": true, "input": ["text", "image"], "contextWindow": 262144, "maxTokens": 32768 }]
    }
  }
}
EOF
echo '{ "defaultProvider": "ollama", "defaultModel": "qwen4:35b-a3b-nvfp4" }' > ~/.pi/agent/settings.json
```

Then run `pi`.

## Test

```sh
swift test
```
