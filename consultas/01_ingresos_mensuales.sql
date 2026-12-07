-- ============================================================
-- Pregunta 1: ¿Cuánto factura el gimnasio cada mes y cómo evoluciona?
-- ============================================================
-- Para qué sirve: ver la estacionalidad (qué meses entra más plata
-- y cuáles caen) para planificar promociones y gastos.
--
-- Cómo: total de pagos por mes (DATE_TRUNC + SUM) y variación %
-- contra el mes anterior (LAG).
--
-- Resultado: $12.430.000 en el año. Mejor mes: octubre ($1.330.000).
-- Marzo crece +65,7% por la vuelta de las vacaciones.
--
-- Limitación: se cuenta la plata cuando entra (criterio de caja).
-- Los pagos de diciembre que cubren enero 2026 quedan en diciembre.
-- ============================================================

WITH ingresos_mes AS (
	SELECT
		DATE_TRUNC('month', payment_date)::date AS mes,
		SUM(amount) AS ingresos
	FROM payments
	GROUP BY mes
)
SELECT
	mes,
    ingresos,
    LAG(ingresos) OVER (ORDER BY mes) AS mes_anterior,
    ROUND( (ingresos - (LAG(ingresos) OVER (ORDER BY mes) ) ) * 100.0 / LAG(ingresos) OVER (ORDER BY mes) , 1) AS var_pct,
	SUM(ingresos) OVER (ORDER BY mes) AS acumulado
FROM ingresos_mes
ORDER BY mes;

-- ============================================================
-- Pregunta 1b: ¿De qué planes viene la plata de cada mes?
-- ============================================================
-- Para qué sirve: saber qué plan sostiene la facturación y
-- explicar los saltos de un mes a otro (por ejemplo, si un mes
-- sube porque muchos socios pagaron el plan anual de una vez).
--
-- Cómo: JOIN de pagos con membresías para traer el plan, y
-- agregación condicional (SUM + CASE WHEN) para separar cada
-- plan en su propia columna.
--
-- Resultado: el plan trimestral es el que más aporta (40,6% del año),
-- seguido del mensual (33,3%) y el anual (26,1%). El anual es muy
-- variable porque son pocos pagos (36 en el año): en septiembre no
-- hubo ninguno, mientras que el trimestral tuvo su mejor mes.
--
-- Control: mensual + trimestral + anual = ingresos del mes de la
-- pregunta 1 (octubre: $1.330.000).
-- ============================================================

SELECT
    DATE_TRUNC('month', p.payment_date)::date AS mes,
    SUM(CASE WHEN m.plan = 'monthly'   THEN p.amount ELSE 0 END) AS mensual,
    SUM(CASE WHEN m.plan = 'quarterly' THEN p.amount ELSE 0 END) AS trimestral,
    SUM(CASE WHEN m.plan = 'annual'    THEN p.amount ELSE 0 END) AS anual
FROM payments p
JOIN memberships m ON m.id = p.membership_id
GROUP BY mes
ORDER BY mes;
