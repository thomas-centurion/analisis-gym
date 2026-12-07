-- ============================================================
-- Pregunta 5: ¿Qué plan deja más plata por socio?
-- ============================================================
-- Para qué sirve: decidir qué plan conviene promocionar.
--
-- Cómo: cada socio se agrupa por el plan con el que ENTRÓ
-- (ROW_NUMBER con rn = 1), porque los socios pueden cambiar de
-- plan. Después se suma todo lo que pagó en el año y se
-- promedia por plan inicial.
--
-- Resultado (plata cobrada en 2025 por socio):
--   Anual:      30 socios, $93.000 por socio.
--   Trimestral: 61 socios, $64.262 por socio.
--   Mensual:   127 socios, $45.039 por socio.
--
-- Ojo al interpretar: el anual parece el mejor, pero se cobra por
-- adelantado. Por mes de gimnasio es el más barato ($7.500,
-- contra $8.333 del trimestral y $10.000 del mensual). Lo que
-- aporta el anual no es más plata por mes, sino plata por
-- adelantado y un socio asegurado por 12 meses (en la pregunta 3,
-- 3 de cada 10 socios se van a los 3 meses).
-- Además, quien elige el anual probablemente ya es más
-- comprometido: con estos datos no se puede saber si es el plan
-- el que retiene o el tipo de socio que lo elige.
--
-- Recomendación: promocionar el anual por la retención y la caja,
-- no porque deje más plata por mes.
-- ============================================================

WITH ordenadas AS (
    SELECT
        user_id,
        plan,
        ROW_NUMBER() OVER (PARTITION BY user_id ORDER BY start_date) AS rn
    FROM memberships
),
primer_plan AS (
    SELECT 
		user_id,
		plan AS plan_inicial
    FROM ordenadas
    WHERE (rn = 1)
),
por_socio AS (
    SELECT
        pp.user_id,
        pp.plan_inicial,
        COALESCE(SUM(p.amount), 0) AS pagado
    FROM primer_plan pp
    JOIN memberships m    ON m.user_id = pp.user_id
    LEFT JOIN payments p  ON p.membership_id = m.id
    GROUP BY pp.plan_inicial, pp.user_id
)
SELECT 
    plan_inicial,
    COUNT(*)            AS socios,
    SUM(pagado)            AS ingresos,
    ROUND(AVG(pagado))     AS ingreso_por_socio
FROM por_socio
GROUP BY plan_inicial
ORDER BY ingreso_por_socio DESC;

