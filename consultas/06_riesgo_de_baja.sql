-- ============================================================
-- Pregunta 6: ¿Se puede anticipar quién se va?
-- ============================================================
-- Para qué sirve: si los socios que no renuevan ya venían menos
-- en su último mes, el gimnasio puede detectarlos y contactarlos
-- ANTES de que se vayan, en vez de enterarse cuando ya no están.
--
-- Cómo:
--   1. membresias_terminadas: membresías pagas que terminaron
--      hasta el 30/11, y si el socio renovó (EXISTS una membresía
--      posterior). Se excluyen las que terminan en diciembre
--      porque todavía no tuvieron oportunidad de renovarse.
--   2. asistencia_final: asistencias en los últimos 30 días de
--      cada membresía. El filtro de fechas va en el ON del LEFT
--      JOIN (no en el WHERE) para no perder a los socios que no
--      fueron ninguna vez; COUNT(a.id) los deja en 0.
--   3. Promedio de asistencias, separando renovó / se fue.
--
-- Resultado: en su último mes, los socios que se fueron vinieron
-- 2,9 veces en promedio; los que renovaron, 7,9. Los que se van
-- vienen casi 3 veces menos: dejan de venir antes de irse.
--
-- Recomendación: armar una alerta con los socios vigentes que
-- vinieron muy poco en el último mes, para llamarlos u ofrecerles
-- algo antes de que termine su membresía.
--
-- Limitación: muestra que las dos cosas van juntas, no que una
-- cause la otra. Es probable que el socio venga menos porque ya
-- decidió irse, pero igual sirve como señal temprana.
-- ============================================================

WITH membresias_terminadas AS (
    SELECT
        m.id, m.user_id, m.start_date, m.end_date,
        EXISTS (
            SELECT 1 FROM memberships m2
            WHERE m2.user_id = m.user_id
              AND m2.start_date > m.start_date
        ) AS renovo
    FROM memberships m
    WHERE m.status = 'active'
      AND m.end_date <= '2025-11-30'
),
asistencia_final AS (
    SELECT
        mt.id,
        mt.renovo,
        COUNT(a.id) AS asistencias_ultimos_30
    FROM membresias_terminadas mt
    LEFT JOIN attendances a
           ON a.user_id = mt.user_id
          AND a.attendance_date BETWEEN mt.end_date - 29 AND mt.end_date
    GROUP BY mt.id, mt.renovo
)
SELECT
    CASE WHEN renovo THEN 'renovó' ELSE 'se fue' END AS resultado,
    COUNT(*) AS membresias,
    ROUND(AVG(asistencias_ultimos_30), 1) AS asistencias_promedio_ultimo_mes
FROM asistencia_final
GROUP BY renovo;