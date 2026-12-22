#!/bin/bash
set -e

echo "------starting id_query_binsort_leaks.sh------"
echo ""

echo "executing make"
make id_query_binsort
echo ""

DATAFILE="20000records.tsv"

echo "Running binsort queries in a single session..."
echo "=========================================="

# Sender alle test-inputs adskilt af linjeskift (\n) direkte ind i programmet
printf '65606\ngoofy\n58447\n\n-1\n' |
    leaks --atExit --list -- ./id_query_binsort "$DATAFILE"

echo "=========================================="
echo "slutter programmet"