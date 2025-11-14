-- Query ottimizzata per associare punti geografici al grafo stradale
-- Migliorie rispetto a view_1.sql:
-- 1. Uso di LATERAL JOIN per migliori performance
-- 2. Eliminazione del buffer intermedio
-- 3. Uso di DISTINCT ON invece di GROUP BY + HAVING
-- 4. Calcolo della distanza più efficiente

SELECT DISTINCT ON (pt.pk_uid)
    gs.id AS id_grafo,
    pt.pk_uid AS pk_uid_pill,
    st_distance(pt.geom, gs.geom) AS distanza,
    st_closestpoint(gs.geom, pt.geom) AS punto_associato
FROM pti_pill pt
CROSS JOIN LATERAL (
    -- Trova la feature più vicina per ogni punto usando l'indice spaziale
    SELECT
        l.id,
        l.geom,
        st_distance(pt.geom, l.geom) AS dist
    FROM grafo_stradale l
    WHERE st_dwithin(l.geom, pt.geom, 0.01)  -- Pre-filtro con buffer per usare indice spaziale
    ORDER BY pt.geom <-> l.geom  -- Operatore di distanza KNN per performance ottimali
    LIMIT 1
) gs
ORDER BY pt.pk_uid, st_distance(pt.geom, gs.geom);

-- Note sull'ottimizzazione:
-- - CROSS JOIN LATERAL permette di eseguire una subquery correlata per ogni riga
-- - st_dwithin() usa l'indice spaziale per pre-filtrare i candidati
-- - Operatore <-> (KNN) ordina per distanza usando l'indice GiST
-- - DISTINCT ON garantisce un solo risultato per punto
-- - LIMIT 1 nella subquery trova immediatamente la feature più vicina
