# calamita
dati una serie di punti lungo una grafo stradale, associare ID feature rete ai punti.

## Descrizione della Query (view_1.sql)

La query SQL implementa un algoritmo di map-matching che associa punti geografici agli elementi di un grafo stradale:

### Logica di funzionamento

1. **Buffer sul grafo stradale**
   - Viene creato un buffer di 0.01 unità (probabilmente gradi) attorno a ogni geometria del grafo stradale
   - Questo buffer serve per catturare i punti che sono "vicini" alle feature stradali

2. **Calcolo dei punti più vicini (closestpoint)**
   - Per ogni punto in `pti_pill`, viene calcolato il punto più vicino sul grafo stradale
   - La funzione `closestpoint` trova il punto sulla linea del grafo più vicino al punto di input
   - Il `GROUP BY` con `HAVING min(st_length(shortestline(...)))` garantisce che venga selezionato solo il punto sulla feature più vicina

3. **Intersezione con il buffer**
   - Verifica che il punto calcolato (`closestpoint`) si intersechi con il buffer del grafo
   - `st_intersects = 1` conferma che il punto appartiene effettivamente alla feature stradale

4. **Output**
   - `id_grafo`: ID della feature del grafo stradale associata
   - `pk_uid_pill`: ID univoco del punto originale
   - Risultati ordinati per `pk_uid` del punto

### Tecnologie utilizzate
- PostGIS per le operazioni spaziali
- Funzioni geometriche: `st_buffer`, `st_intersects`, `st_length`, `shortestline`, `closestpoint`

## Query Ottimizzata (view_2_optimized.sql)

Versione migliorata della query originale con focus sulle performance:

### Ottimizzazioni implementate

1. **LATERAL JOIN**
   - Esegue una subquery correlata per ogni punto in modo efficiente
   - Trova immediatamente la feature più vicina senza dover processare tutte le combinazioni

2. **Indice spaziale KNN**
   - Usa l'operatore `<->` (K-Nearest Neighbor) per ordinamento ottimizzato
   - Sfrutta gli indici GiST di PostGIS per ricerche ultra-veloci

3. **Pre-filtro con st_dwithin**
   - Riduce il dataset usando l'indice spaziale prima del calcolo delle distanze
   - Buffer virtuale di 0.01 unità senza creare geometrie intermedie

4. **DISTINCT ON**
   - Più efficiente del `GROUP BY` con `HAVING min()` della query originale
   - Garantisce un solo risultato per punto in modo deterministico

5. **Output arricchito**
   - Aggiunge la distanza calcolata per analisi successive
   - Include il punto esatto sul grafo (`punto_associato`) per visualizzazioni

### Confronto performance

La query ottimizzata è **significativamente più veloce** su dataset di grandi dimensioni grazie a:
- Uso degli indici spaziali in ogni fase
- Riduzione delle operazioni geometriche intermedie
- Eliminazione del buffer materializzato
