#!/usr/bin/env bash

# Requires:
#   llmfit
#   llama-cpp (for 'llmfit run --server ...')
#   curl

repo="unsloth/Qwen3-4B-Instruct-2507-GGUF"
quant="Q4_K_M"
model="Qwen3-4B-Instruct-2507-$quant"
port=8080
log="${XDG_STATE_HOME:-$HOME/.local/state}/llmfit__serve.log"

curl -sf "http://127.0.0.1:$port/health" >/dev/null && exit 0

mkdir -p "$(dirname "$log")"
exec >"$log" 2>&1

if [[ ! -f "$HOME/.cache/llmfit/models/$model.gguf" ]]; then
	llmfit download "$repo" --quant "$quant" || exit 1
fi

export LLAMA_ARG_CACHE_RAM=1024
exec llmfit run "$model" --server --port "$port" --ctx-size 8192 --no-dashboard
