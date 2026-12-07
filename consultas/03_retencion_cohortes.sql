-- ============================================================
-- Pregunta 3a: De los socios que se anotan cada mes, ¿cuántos
-- siguen viniendo 3 meses después?
-- ============================================================
-- Para qué sirve: el total de socios esconde cuántos se van,
-- porque mezcla las altas nuevas con las bajas. La cohorte sigue
-- al mismo grupo de personas en el tiempo y muestra la
-- retención real: si el gimnasio logra que la gente se quede.
--
-- Cómo:
--   1. cohortes: el mes de alta de cada socio (su primera
--      membresía, con MIN).
--   2. retencion: para cada socio, si existe una membresía
--      activa que cubra la fecha alta + 3 meses (EXISTS).
--   3. Agrupado por mes de alta: altas, cuántos siguen y el %.
--
-- Resultado: la cohorte de enero retiene 78,1% (25 de 32).
-- Hay dos bloques: las cohortes de enero a mayo retienen 74,2%
-- y las de junio a septiembre, 62,1%. En invierno entra menos
-- gente y además se queda menos. La peor cohorte es junio (53,3%),
-- pero son solo 15 socios: con uno más que siguiera, daría 60%.
-- Hipótesis (no se puede confirmar con estos datos): el invierno
-- atrae socios menos comprometidos o desalienta la continuidad.
--
-- Decisiones:
--   - Solo cohortes de enero a septiembre: las de octubre en
--     adelante todavía no cumplieron 3 meses al 31/12/2025.
--   - En estos datos las membresías empiezan siempre el día 1,
--     así que MIN(start_date) ya es el mes. Con datos reales
--     habría que usar DATE_TRUNC('month', ...).
-- ============================================================

WITH cohortes AS (
    SELECT user_id, MIN(start_date) AS mes_alta
    FROM memberships
    GROUP BY user_id
),
retencion AS (
    SELECT
        c.mes_alta,
        c.user_id,
        EXISTS (
            SELECT 1
            FROM memberships m
            WHERE m.user_id = c.user_id
              AND m.status = 'active'
              AND (c.mes_alta + INTERVAL '3 months')::date BETWEEN m.start_date AND m.end_date
        ) AS sigue
    FROM cohortes c
)
SELECT
    mes_alta,
    COUNT(*) AS altas,
    SUM(CASE WHEN sigue THEN 1 ELSE 0 END) AS siguen,
    ROUND(SUM(CASE WHEN sigue THEN 1 ELSE 0 END) * 100.0 / COUNT(*), 1) AS retencion_pct
FROM retencion
WHERE mes_alta <= '2025-09-01'
GROUP BY mes_alta
ORDER BY mes_alta;


-- ============================================================
-- Pregunta 3b: En general, ¿qué % de los socios sigue a los
-- 3 meses de anotarse?
-- ============================================================
-- Para qué sirve: un solo número para resumir la retención,
-- comparable con otros períodos o con otros gimnasios.
--
-- Cómo: las mismas CTEs de la 3a, sin agrupar por mes.
-- COUNT(*) FILTER (WHERE sigue) cuenta los que siguen; es lo
-- mismo que SUM(CASE WHEN sigue THEN 1 ELSE 0 END).
--
-- Resultado: 7 de cada 10 socios siguen a los 3 meses
-- (125 de 178, 70,2%; cohortes de enero a septiembre).
--
-- Control: altas y siguen coinciden con la suma de la 3a.
-- ============================================================

WITH cohortes AS (
    SELECT user_id, MIN(start_date) AS mes_alta
    FROM memberships
    GROUP BY user_id
),
retencion AS (
    SELECT
        c.mes_alta,
        c.user_id,
        EXISTS (
            SELECT 1
            FROM memberships m
            WHERE m.user_id = c.user_id
              AND m.status = 'active'
              AND (c.mes_alta + INTERVAL '3 months')::date BETWEEN m.start_date AND m.end_date
        ) AS sigue
    FROM cohortes c
)
SELECT
    COUNT(*)                          AS altas,
    COUNT(*) FILTER (WHERE sigue)       AS siguen,
    ROUND(COUNT(*) FILTER (WHERE sigue) * 100.0 / COUNT(*), 1) AS retencion_pct
FROM retencion
WHERE mes_alta <= '2025-09-01';


