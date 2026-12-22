#!/bin/bash
set -e

echo "=========================================="
echo "    Kører Memory Leak Test (macOS)       "
echo "=========================================="
echo ""

# 1. Byg projektet via Makefile
echo "Kompilerer projektet med make..."
make coord_query_naive
echo ""

DATAFILE="20000records.tsv"

# Tjek om datafilen eksisterer
if [ ! -f "$DATAFILE" ]; then
    echo "Fejl: Kunne ikke finde $DATAFILE i den nuværende mappe!"
    exit 1
fi

echo "Sender test-inputs igennem leaks..."
echo "------------------------------------------"

# Test-inputs:
# - "1 1"
# - "1000000 1000000"  (langt fra alt)
# - "12.568 55.676"    (København)
# - " " (tom linje / enter)

printf "1 1\n1000000 1000000\n12.568 55.676\nsuliersexy nielserikkesexy\n" | leaks --atExit --list -- ./coord_query_naive "$DATAFILE"

echo "------------------------------------------"
echo "Test afsluttet!"