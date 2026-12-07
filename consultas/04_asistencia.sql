-- ============================================================
-- Pregunta 4a: ¿Qué días de la semana viene más gente?
-- ============================================================
-- Para qué sirve: organizar el personal, los turnos de limpieza
-- y las clases según la demanda real de cada día.
--
-- Cómo: promedio de asistencias por día (no el total), porque
-- 2025 tuvo 53 miércoles y 52 de cada uno de los otros días.
-- Un calendario (generate_series) a la izquierda con LEFT JOIN y
-- COALESCE hace que aparezca el domingo, aunque no tenga
-- asistencias.
--
-- Resultado: el lunes es el día pico (37,5 personas por día) y
-- la asistencia baja a lo largo de la semana, hasta 24,2 el
-- viernes: el lunes viene un 55% más de gente. El miércoles hay
-- un repunte (34,2). El sábado viene poca gente (14,4) y el
-- domingo el gimnasio está cerrado.
--
-- Recomendación: reforzar el personal los lunes y miércoles, y
-- usar los viernes y sábados para promociones o mantenimiento.
--
-- Limitación: la tabla de asistencias guarda solo la fecha, no la
-- hora. No se pueden analizar horarios pico. Agregar la hora de
-- ingreso al sistema permitiría hacerlo.
-- ============================================================

WITH dias_del_anio AS (
    SELECT EXTRACT(ISODOW FROM d) AS dia, COUNT(*) AS cantidad_de_dias
    FROM generate_series(DATE '2025-01-01', DATE '2025-12-31', INTERVAL '1 day') AS d
    GROUP BY dia
),
asistencias_dia AS (
    SELECT EXTRACT(ISODOW FROM attendance_date) AS dia, COUNT(*) AS asistencias
    FROM attendances
    GROUP BY dia
)
SELECT
    d.dia,
    CASE d.dia WHEN 1 THEN 'lunes' WHEN 2 THEN 'martes' WHEN 3 THEN 'miercoles' WHEN 4 THEN 'jueves' WHEN 5 THEN 'viernes' WHEN 6 THEN 'sabado' ELSE 'domingo' END AS nombre,
    COALESCE(a.asistencias, 0) AS asistencias,
    ROUND(COALESCE(a.asistencias, 0) * 1.0 / d.cantidad_de_dias, 1) AS promedio_por_dia
FROM dias_del_anio d
LEFT JOIN asistencias_dia a ON a.dia = d.dia
ORDER BY d.dia;



-- ============================================================
-- Pregunta 4b: ¿Cómo evoluciona la asistencia mes a mes?
-- ============================================================
-- Para qué sirve: ver la estacionalidad del uso del gimnasio
-- y anticipar los meses de más y menos demanda.
--
-- Cómo: cantidad de asistencias por mes (DATE_TRUNC + COUNT).
--
-- Resultado: la asistencia crece casi todo el año, de 209 en
-- enero a 1.126 en octubre (el pico). Marzo duplica a febrero
-- (vuelta de las vacaciones, igual que en los ingresos de la
-- pregunta 1). En noviembre y diciembre baja un 14%.
--
-- Ojo al interpretar: en estos datos todos los socios se anotaron
-- en 2025, así que buena parte del crecimiento es porque el
-- gimnasio suma socios, no porque cada uno venga más. Para medir
-- eso habría que calcular asistencias por socio activo.
-- ============================================================

SELECT
	DATE_TRUNC('month', attendance_date)::date AS mes,
	COUNT(*) AS asistencias
FROM attendances
GROUP BY mes
ORDER BY mes;

