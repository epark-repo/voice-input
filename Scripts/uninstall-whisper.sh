#!/bin/bash
set -euo pipefail

WHISPER_HOME="$HOME/.voiceinput"
MODEL_NAME="${1:-}"

if [ -n "$MODEL_NAME" ]; then
    # Remove a specific model only
    MODEL_FILE="$WHISPER_HOME/models/ggml-$MODEL_NAME.bin"
    if [ -f "$MODEL_FILE" ]; then
        rm -f "$MODEL_FILE"
        echo "Removed model: $MODEL_FILE"
    else
        echo "Model not found: $MODEL_FILE"
    fi
else
    # Remove everything
    if [ -d "$WHISPER_HOME" ]; then
        echo "Removing $WHISPER_HOME..."
        rm -rf "$WHISPER_HOME"
        echo "Done. Whisper has been completely removed."
    else
        echo "Nothing to remove. $WHISPER_HOME does not exist."
    fi
fi
