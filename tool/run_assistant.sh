#!/usr/bin/env bash
# Starts the local model runtime (if needed), then Wordly's Python bridge.
set -euo pipefail
ROOT=$(CDPATH= cd -- "$(dirname -- "$0")/.." && pwd)
MODEL="${WORDLY_MODEL:-llama3.2:3b}"
OLLAMA_BIN="$(command -v ollama || true)"
if [[ -z "$OLLAMA_BIN" && -x "$ROOT/.local-assistant/runtime/ollama" ]]; then
  OLLAMA_BIN="$ROOT/.local-assistant/runtime/ollama"
  export OLLAMA_MODELS="${OLLAMA_MODELS:-$ROOT/.local-assistant/models}"
elif [[ -z "$OLLAMA_BIN" && -x /Applications/Ollama.app/Contents/Resources/ollama ]]; then
  OLLAMA_BIN=/Applications/Ollama.app/Contents/Resources/ollama
fi
if [[ -z "$OLLAMA_BIN" ]]; then
  printf '%s\n' 'Ollama kurulu değil. https://ollama.com/download adresinden kurup uygulamayı bir kez açın.' >&2
  exit 1
fi
if ! command -v python3 >/dev/null 2>&1; then
  printf '%s\n' 'Python 3 gerekli.' >&2
  exit 1
fi
RUNTIME_PID=""
cleanup() {
  if [[ -n "$RUNTIME_PID" ]]; then
    kill "$RUNTIME_PID" 2>/dev/null || true
  fi
}
trap cleanup EXIT
# Fix the runtime to localhost even if the shell has other Ollama configuration.
export OLLAMA_HOST=127.0.0.1:11434
if ! curl --noproxy '*' --silent --fail http://127.0.0.1:11434/api/tags >/dev/null; then
  mkdir -p "$ROOT/.local-assistant"
  OLLAMA_NO_CLOUD=1 "$OLLAMA_BIN" serve >"$ROOT/.local-assistant/ollama.log" 2>&1 &
  RUNTIME_PID=$!
  for attempt in {1..30}; do
    if curl --noproxy '*' --silent --fail http://127.0.0.1:11434/api/tags >/dev/null; then
      break
    fi
    sleep 1
  done
  if ! curl --noproxy '*' --silent --fail http://127.0.0.1:11434/api/tags >/dev/null; then
    printf '%s\n' 'Ollama başlatılamadı. .local-assistant/ollama.log dosyasını kontrol edin.' >&2
    exit 1
  fi
fi
if ! "$OLLAMA_BIN" show "$MODEL" >/dev/null 2>&1; then
  printf '%s\n' "İlk kullanım: $MODEL indiriliyor. llama3.2:3b yaklaşık 2 GB disk alanı kullanır."
  "$OLLAMA_BIN" pull "$MODEL"
fi
WORDLY_MODEL="$MODEL" python3 "$ROOT/tools/local_assistant/server.py" "$@"
