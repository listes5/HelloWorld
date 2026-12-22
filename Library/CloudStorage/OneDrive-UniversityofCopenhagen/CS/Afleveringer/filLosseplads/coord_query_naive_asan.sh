#!/bin/bash
set -e

echo "=========================================="
echo "   Kører Memory Corruption Test (ASan)   "
echo "=========================================="
echo ""

DATAFILE="20000records.tsv"

if [ ! -f "$DATAFILE" ]; then
    echo "Fejl: Kunne ikke finde $DATAFILE i den nuværende mappe!"
    exit 1
fi

echo "Kompilerer med AddressSanitizer..."
clang -g -fsanitize=address -o coord_query_naive_asan \
    coord_query_naive.c coord_query.c record.c -lm
echo ""

echo "Sender test-inputs igennem ASan..."
echo "------------------------------------------"

printf "1 1\n1000000 1000000\n12.568 55.676\n \n" | ./coord_query_naive_asan "$DATAFILE"

echo "------------------------------------------"
echo "Ingen corruption fundet - test afsluttet!"