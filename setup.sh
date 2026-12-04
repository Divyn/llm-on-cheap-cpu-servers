#!/bin/sh
# Build llama.cpp's llama-bench on this server, tuned for its own CPU, and download one small model.
set -e
export DEBIAN_FRONTEND=noninteractive
apt-get update -q
apt-get install -y -q --no-install-recommends build-essential cmake git ca-certificates curl
cd /root/exp
[ -d llama.cpp ] || git clone --depth 1 --branch v1.1.0 https://github.com/ggml-org/llama.cpp
cd llama.cpp
cmake -B build -DGGML_NATIVE=ON -DLLAMA_CURL=OFF -DCMAKE_BUILD_TYPE=Release
cmake --build build --target llama-bench -j "$(nproc)"
cd /root/exp
[ -s model.gguf ] || curl -fsSL -o model.gguf https://huggingface.co/Qwen/Qwen2.5-1.5B-Instruct-GGUF/resolve/main/qwen2.5-1.5b-instruct-q4_k_m.gguf
sha256sum model.gguf > model.sha256
git -C llama.cpp rev-parse HEAD > llama_commit.txt
gcc --version | head -1 > gcc_version.txt
