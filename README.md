# The same AI model on 5 cheap CPU servers

How fast does a small AI model write on a rented CPU server with no GPU, and does paying more help?

## Setup

- 5 Vultr servers, Seattle, Debian 13 (kernel 6.12.118), created fresh for the test and deleted after.
- Test run on 2026-12-04, 07:04 to 07:11 UTC.
- llama.cpp tag v1.1.0 (commit 1715275), built on each server with `GGML_NATIVE=ON` so it is tuned to that CPU, gcc 14.2.0, CPU backend only.
- Model: Qwen2.5 1.5B Instruct, Q4_K_M GGUF (1.11 GB), from https://huggingface.co/Qwen/Qwen2.5-1.5B-Instruct-GGUF , same sha256 on every server.
- `llama-bench -t <every vCPU> -p 512 -n 128 -r 1`, run 3 separate times; the median is reported.
- Score, chosen before the run: tokens per second writing 128 tokens (tg128). Reading a 512 token prompt (pp512) is shown too.
- Everything else at defaults.

## Results

Tokens per second, median of 3 runs, higher is faster.

| Server | vCPU | $/month | CPU | Writing (tg128) | Reading (pp512) |
| --- | --- | --- | --- | --- | --- |
| High Performance AMD | 2 | 24 | AMD EPYC Genoa | 40.12 | 124.39 |
| High Performance AMD | 4 | 48 | AMD EPYC Rome | 33.13 | 99.44 |
| High Frequency | 2 | 24 | Intel Skylake | 18.79 | 61.66 |
| High Performance Intel | 2 | 24 | Intel Xeon Cascade Lake | 13.05 | 79.51 |
| Regular Performance | 2 | 20 | Intel Xeon Skylake | 9.38 | 52.47 |

- The fastest wrote 4.28 times as fast as the slowest.
- The 4 vCPU, $48 AMD server wrote 17% slower than the 2 vCPU, $24 one. It was given an older EPYC chip (Rome, against Genoa). Both plans are called High Performance; the plan does not name the chip.
- The two $24 Intel servers flip: High Performance Intel reads prompts faster, High Frequency writes faster.
- Not measured: why each chip is faster, GPUs, bigger models, answer quality.

Raw files per server are in `results/<server>/` (each llama-bench run as JSONL, `hardware.txt`, `cpu_flags.txt`, llama.cpp commit, gcc version, model checksum). `results/summary.csv` has every run.

## Run it

On a fresh Debian 13 server, as root, from this folder:

```
sh run.sh
```

Then read `/root/exp/run1.jsonl` to `run3.jsonl`. Check your chip with `lscpu | grep 'Model name'`.
