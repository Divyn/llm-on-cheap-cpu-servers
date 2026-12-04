#!/bin/sh
# Run on a fresh Debian 13 server from the repo folder: records hardware, builds llama-bench, runs the benchmark.
set -e
{ lscpu | grep -E 'Model name|^CPU\(s\)'; free -m | sed -n 2p; . /etc/os-release; echo "$PRETTY_NAME"; uname -r; } > hardware.txt 2>&1
mkdir -p /root/exp && cp setup.sh bench.sh /root/exp/ && cd /root/exp
sh setup.sh > setup.log 2>&1
sh bench.sh > run.log 2>&1
echo done
