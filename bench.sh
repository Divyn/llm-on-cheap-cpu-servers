#!/bin/sh
# Same model, same llama.cpp, every vCPU used. 3 separate runs; the median is taken on the Mac.
# pp512: reading a 512 token prompt. tg128: writing 128 new tokens. Score is tokens per second.
set -e
cd /root/exp
T=$(nproc)
for i in 1 2 3; do
  ./llama.cpp/build/bin/llama-bench -m model.gguf -t "$T" -p 512 -n 128 -r 1 -o jsonl > "run$i.jsonl"
done
grep -o 'avx512[a-z_0-9]*\|avx2\|amx[a-z_0-9]*' /proc/cpuinfo | sort -u > cpu_flags.txt
