#!/bin/bash
set -e

echo "------starting memory_leaks.sh------"
echo ""

echo "executing make"
make id_query_naive id_query_binsort
echo ""

DATAFILE="20000records.tsv"

echo "Running naive queries in a single session..."
echo "=========================================="

# Sender alle test-inputs adskilt af linjeskift (\n) direkte ind i programmet
printf '65606\ngoofy\n58447\n\n0000010010100111001011011\n' |
    leaks --atExit --list -- ./id_query_naive "$DATAFILE"

echo "=========================================="
echo "Running binsort queries in a single session..."
echo "=========================================="

# Sender alle test-inputs adskilt af linjeskift (\n) direkte ind i programmet
printf '65606\ngoofy\n58447\n\n0000010010100111001011011\n' |
    leaks --atExit --list -- ./id_query_binsort "$DATAFILE"

echo "=========================================="
echo "slutter programmet"