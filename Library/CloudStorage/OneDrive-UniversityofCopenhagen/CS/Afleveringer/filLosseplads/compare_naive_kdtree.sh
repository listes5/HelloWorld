
#!/bin/bash
set -e
 
# Sammenligner coord_query_naive med coord_query_kdtree på mange tilfældige queries.
# Brug: ./compare_naive_kdtree.sh [datafil] [antal queries]
# Eksempel: ./compare_naive_kdtree.sh 20000records.tsv 100000
 
DATAFILE="${1:-20000records.tsv}"
NUM_QUERIES="${2:-100000}"
 
echo "=========================================="
echo "     Sammenligner naive vs kdtree        "
echo "=========================================="
echo ""
 
# 1. Byg begge programmer
echo "Kompilerer med make..."
make coord_query_naive coord_query_kdtree
echo ""
 
# Tjek om datafilen eksisterer
if [ ! -f "$DATAFILE" ]; then
    echo "Fejl: Kunne ikke finde $DATAFILE i den nuværende mappe!"
    exit 1
fi
 
# 2. Generér tilfældige queries (lon: -180..180, lat: -90..90)
#    Fast seed (42), så testen giver de samme queries hver gang.
echo "Genererer $NUM_QUERIES tilfældige queries..."
awk -v n="$NUM_QUERIES" 'BEGIN {
    srand(42);
    for (i = 0; i < n; i++) {
        printf "%f %f\n", rand() * 360 - 180, rand() * 180 - 90;
    }
}' > queries.txt
echo ""
 
# 3. Kør begge programmer med de samme queries
echo "Kører naive..."
./coord_query_naive "$DATAFILE" < queries.txt > naive_full.txt
echo "Kører kdtree..."
./coord_query_kdtree "$DATAFILE" < queries.txt > kdtree_full.txt
echo ""
 
# 4. Fjern tids-linjerne (de er altid forskellige) og behold kun svarene
grep -v -i "time\|Reading records\|Building index" naive_full.txt  > naive_out.txt
grep -v -i "time\|Reading records\|Building index" kdtree_full.txt > kdtree_out.txt
 
# 5. Sammenlign
MISMATCHES=$(diff naive_out.txt kdtree_out.txt | grep -c "^<" || true)
 
echo "------------------------------------------"
if [ "$MISMATCHES" -eq 0 ]; then
    echo "OK: naive og kdtree er enige om alle $NUM_QUERIES queries."
else
    echo "FEJL: $MISMATCHES ud af $NUM_QUERIES queries er forskellige."
    echo ""
    echo "De første forskelle (< = naive, > = kdtree):"
    diff naive_out.txt kdtree_out.txt | head -20
fi
echo "------------------------------------------"
echo ""
 
# 6. Tider til rapporten
echo "Tider:"
echo -n "  naive:  "; grep "Building index" naive_full.txt
echo -n "  kdtree: "; grep "Building index" kdtree_full.txt
echo -n "  naive:  "; grep "Total query runtime" naive_full.txt
echo -n "  kdtree: "; grep "Total query runtime" kdtree_full.txt
echo ""
 
# Ryd op i midlertidige filer
rm -f naive_full.txt kdtree_full.txt naive_out.txt kdtree_out.txt queries.txt
 
echo "Test afsluttet!"