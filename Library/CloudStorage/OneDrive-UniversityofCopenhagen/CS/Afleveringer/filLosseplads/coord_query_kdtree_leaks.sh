#!/bin/bash
set -e

echo "=========================================="
echo "    Kører Memory Leak Test (macOS)       "
echo "=========================================="
echo ""

# 1. Byg projektet via Makefile
echo "Kompilerer projektet med make..."
make coord_query_kdtree
echo ""

DATAFILE="20000records.tsv"

# Tjek om datafilen eksisterer
if [ ! -f "$DATAFILE" ]; then
    echo "Fejl: Kunne ikke finde $DATAFILE i den nuværende mappe!"
    exit 1
fi

echo "Sender test-inputs igennem leaks..."
echo "------------------------------------------"

# Piber dine tre test-inputs direkte ind i programmet under 'leaks'
# - "1 1"
# - "1000000 1000000"
# - " " (tom linje / enter)

printf "1 1\n1000000 1000000\n \n" | leaks --atExit --list -- ./coord_query_kdtree "$DATAFILE"

echo "------------------------------------------"
echo "Test afsluttet!"