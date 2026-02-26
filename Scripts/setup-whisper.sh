#!/bin/bash
set -euo pipefail

WHISPER_HOME="$HOME/.voiceinput"
WHISPER_SRC="$WHISPER_HOME/whisper.cpp"
MODEL_DIR="$WHISPER_HOME/models"
MODEL_NAME="${1:-base}"

echo "==> Whisper.cpp setup"
echo "    Install directory: $WHISPER_HOME"
echo "    Model: $MODEL_NAME"
echo ""

mkdir -p "$WHISPER_HOME" "$MODEL_DIR"

# Clone or update whisper.cpp
if [ -d "$WHISPER_SRC/.git" ]; then
    echo "==> Updating whisper.cpp..."
    cd "$WHISPER_SRC"
    git pull --quiet
else
    echo "==> Cloning whisper.cpp..."
    git clone --depth 1 https://github.com/ggerganov/whisper.cpp "$WHISPER_SRC"
fi

# Build with cmake (Metal acceleration is automatic on macOS)
echo "==> Building whisper.cpp..."
cd "$WHISPER_SRC"
cmake -B build 2>&1 | tail -3
cmake --build build --config Release -j"$(sysctl -n hw.ncpu)" 2>&1 | tail -5

# Find the built binary (cmake puts it in build/bin/)
BINARY=""
for dir in build/bin bin ""; do
    for name in whisper-cli main; do
        candidate="$WHISPER_SRC${dir:+/$dir}/$name"
        if [ -x "$candidate" ]; then
            BINARY="$candidate"
            break 2
        fi
    done
done

if [ -z "$BINARY" ]; then
    echo "ERROR: Could not find whisper binary after build"
    echo "Searched: build/bin/, bin/, and root of $WHISPER_SRC"
    exit 1
fi

echo "==> Binary: $BINARY"

# Download model
MODEL_FILE="$MODEL_DIR/ggml-$MODEL_NAME.bin"
if [ -f "$MODEL_FILE" ]; then
    echo "==> Model already downloaded: $MODEL_FILE"
else
    echo "==> Downloading ggml-$MODEL_NAME.bin (~150MB)..."
    curl -L --progress-bar \
        "https://huggingface.co/ggerganov/whisper.cpp/resolve/main/ggml-$MODEL_NAME.bin" \
        -o "$MODEL_FILE"
fi

echo ""
echo "==> Setup complete!"
echo "    Binary: $BINARY"
echo "    Model:  $MODEL_FILE"
echo ""
echo "    To remove everything: rm -rf $WHISPER_HOME"
echo "    Or run: make uninstall-whisper"
