-- ============================================================
-- Pregunta 2a: ¿Quiénes están usando el gimnasio sin haber pagado?
-- ============================================================
-- Para qué sirve: tener la lista concreta de socios a contactar,
-- empezando por los más atrasados.
--
-- Cómo: un socio es moroso si su membresía actual está pendiente
-- de pago y ya empezó al día de corte (31/12/2025). El monto
-- adeudado sale del precio del plan (CASE) y los días de atraso,
-- de restar las fechas.
--
-- Resultado: 10 socios con pagos pendientes. Los más atrasados llevan 60 días.
--
-- Limitación: el monto adeudado usa los precios actuales del plan,
-- porque la tabla no guarda el precio de una membresía sin pagar.
-- ============================================================

SELECT
    u.id,
    u.first_name || ' ' || u.last_name AS socio,
    m.plan,
    m.start_date,
    CASE m.plan WHEN 'monthly'   THEN 10000
                WHEN 'quarterly' THEN 25000
                ELSE 90000 END AS adeudado,
    DATE '2025-12-31' - m.start_date AS dias_de_atraso
FROM memberships m
JOIN users u ON u.id = m.user_id
WHERE m.is_current
  AND m.status = 'pending'
  AND m.start_date <= '2025-12-31'
ORDER BY dias_de_atraso DESC;

-- ============================================================
-- Pregunta 2b: ¿Qué tan grande es el problema de la morosidad?
-- ============================================================
-- Para qué sirve: poner la lista de la 2a en contexto. No es lo
-- mismo 10 socios con cuota vencida en una cartera de 50 que
-- en una de 500.
--
-- Cómo: la cartera son los socios que siguen siendo clientes al
-- día de corte (membresía paga que cubre el 31/12, o pendiente).
-- A cada uno se le marca 1/0 si debe (CASE) y se resume todo en
-- una fila con COUNT y SUM.
--
-- Resultado: 134 socios en cartera, 10 con la cuota vencida.
-- Tasa de morosidad: 7,5%. Monto adeudado: $220.000.
--
-- Control: los 10 morosos coinciden con las 10 filas de la 2a.
-- ============================================================

WITH cartera AS (
    SELECT
        m.user_id,
        CASE WHEN m.status = 'pending' THEN 1 ELSE 0 END AS moroso,
        CASE WHEN m.status = 'pending'
             THEN CASE m.plan WHEN 'monthly'   THEN 10000
                              WHEN 'quarterly' THEN 25000
                              ELSE 90000 END
             ELSE 0 END AS adeudado
    FROM memberships m
    WHERE m.is_current
      AND (m.status = 'pending' OR m.end_date >= '2025-12-31')
)
SELECT
    COUNT(*)                               AS socios_en_cartera,
    SUM(moroso)                            AS morosos,
    ROUND(SUM(moroso) * 100.0 / COUNT(*), 1)  AS pct_morosidad,
    SUM(adeudado)                          AS monto_adeudado
FROM cartera;

-- ============================================================
-- Pregunta 2c: ¿Los socios pagan a tiempo cuando renuevan?
-- ============================================================
-- Para qué sirve: detectar el atraso "invisible". Un socio que
-- paga 15 días tarde no figura como moroso, pero es plata que
-- entra tarde y puede ser una señal de que está por irse.
--
-- Cómo: un pago es tardío si se hizo más de 10 días después de
-- que empezó la membresía. Se excluye la primera membresía de
-- cada socio (CTE con MIN), porque esa se paga el día que se
-- anota y siempre es puntual.
--
-- Resultado: 434 renovaciones, 55 pagadas tarde (12,7%).
-- Más de 1 de cada 10 renovaciones se cobra con atraso.
--
-- Limitación: el margen de 10 días es un criterio propio; con
-- otro margen el % cambia. En un caso real se acordaría con el
-- dueño del gimnasio.
-- ============================================================

WITH primera AS (
    SELECT user_id, MIN(start_date) AS primera_fecha
    FROM memberships
    GROUP BY user_id
)
SELECT
    COUNT(*) AS renovaciones,
    SUM(CASE WHEN p.payment_date > m.start_date + 10 THEN 1 ELSE 0 END) AS tardios,
    ROUND(SUM(CASE WHEN p.payment_date > m.start_date + 10 THEN 1 ELSE 0 END) * 100.0 / COUNT(*), 1) AS pct_tardios
FROM payments p
JOIN memberships m ON m.id = p.membership_id
JOIN primera pr    ON pr.user_id = m.user_id
WHERE m.start_date > pr.primera_fecha; 

