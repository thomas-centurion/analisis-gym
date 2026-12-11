# Análisis de negocio de un gimnasio con SQL y Power BI

Análisis de ingresos, morosidad, retención y asistencia de un gimnasio, hecho con SQL (PostgreSQL) sobre la base de datos de [Gym Management](https://github.com/thomas-centurion/gym-management), un sistema de gestión que desarrollé. El hallazgo principal: **los socios que se van avisan**. En su último mes vienen 2,9 veces, contra 7,9 de los que renuevan.

Después convertí el análisis en un **tablero de Power BI** de 3 páginas para el dueño del gimnasio. La última página transforma ese hallazgo en una acción: **la lista de socios a los que hay que llamar**.

> Desarrollé el sistema, analicé sus datos con SQL y armé el tablero en Power BI.

## Tablero en Power BI

Archivo: [`tablero/tablero_gimnasio.pbix`](tablero/tablero_gimnasio.pbix) · versión en PDF: [`tablero/tablero_gimnasio.pdf`](tablero/tablero_gimnasio.pdf)

### 1. Resumen: ¿cómo está el gimnasio?
Ingresos, socios en cartera, morosidad y retención a 3 meses; ingresos por mes y por plan, y retención por cohorte con el bloque de invierno destacado.

![Página Resumen](tablero/resumen.png)

### 2. Asistencia y planes: ¿cuándo viene la gente y qué plan conviene?
Promedio de asistencias por día de la semana, asistencias por mes e ingreso por socio según el plan con el que se anotó.

![Página Asistencia y planes](tablero/asistencia.png)

### 3. Alertas: ¿a quién hay que llamar?
- **Morosos:** 10 socios deben $220.000, ordenados por días de atraso (en rojo, más de 45 días).
- **Vigentes que casi no vienen:** 19 socios con 3 asistencias o menos en los últimos 30 días, para contactarlos antes de que termine su membresía.

El análisis en SQL encontró la señal; esta página la convierte en una acción.

![Página Alertas](tablero/alertas.png)

### Cómo está armado
- **Modelo:** las 4 tablas del sistema y una tabla calendario de 2025 marcada como tabla de fechas. Revisé a mano las relaciones, porque Power BI las detecta por nombre de columna y relacionaba entre sí las columnas `id` de tablas distintas. Todas las relaciones son \*:1 con filtro en una sola dirección. El modelo no es una estrella perfecta: `users → memberships → payments` forma una cadena, porque así está diseñado el sistema.
- **Medidas DAX:** ingresos, socios en cartera, % de morosos, monto adeudado, promedio de asistencias por día, ingreso por socio y asistencias en los últimos 30 días. Esta última suma `+ 0` para que los socios que no vinieron nunca aparezcan con 0 y no queden fuera del filtro "3 o menos".
- **Columnas calculadas:** el **estado de cada socio** (vigente, moroso o baja) según su membresía actual, el plan inicial, el plan actual y los días de atraso. Son columnas y no medidas porque son atributos fijos de cada fila que se usan para filtrar.
- **Retención por cohorte:** reutilicé la consulta SQL de la pregunta 3 y calculé el porcentaje con una medida (socios que siguen ÷ altas), así el total da 70,2% (suma sobre suma) y no el promedio de los porcentajes.
- **Segmentador de plan:** filtra solo los ingresos, porque los socios y la retención no dependen del plan de cada pago. Lo aclara su etiqueta.
- **Control:** todas las cifras del tablero coinciden con las consultas SQL.

## Preguntas

1. ¿Cuánto se factura por mes y cómo varía contra el mes anterior?
2. ¿Cuántos socios tienen la cuota vencida y cuánto deben?
3. De los socios que se anotan cada mes, ¿cuántos siguen 3 meses después?
4. ¿Qué días viene más gente?
5. ¿Qué plan deja más plata por socio?
6. ¿Se puede anticipar qué socios no van a renovar?

## Datos

- **Esquema:** el mismo de Gym Management (`users`, `memberships`, `payments`, `attendances`).
- **Datos ficticios** generados para este análisis: un año (2025) con 218 socios, 662 membresías, 652 pagos y 8.861 asistencias. Siguen las reglas reales del sistema: períodos por mes calendario, precios por plan (mensual $10.000, trimestral $25.000, anual $90.000), renovaciones y membresías pendientes de pago.
- **Fecha de corte:** 31/12/2025.

## Proceso

1. **Control de calidad** (`consultas/00_control_calidad.sql`). Antes de analizar, verifiqué que:
   - la cantidad de filas de cada tabla coincide con lo esperado;
   - **todos los pagos coinciden con el precio de su plan** (0 diferencias);
   - **cada membresía activa tiene exactamente un pago y cada pendiente, ninguno** (0 excepciones).
2. **Análisis** (`consultas/01` a `06`), una pregunta por archivo y cada consulta comentada con qué responde, cómo y qué dio. Técnicas usadas:
   - CTEs encadenadas para dividir cada problema en pasos;
   - funciones de ventana (`LAG`, `SUM() OVER`, `ROW_NUMBER`);
   - `EXISTS` para retención y renovaciones;
   - `generate_series` como calendario, con `LEFT JOIN` y `COALESCE` para no perder días sin datos;
   - agregación condicional (`SUM(CASE WHEN …)`, `COUNT(*) FILTER`).
3. **Controles cruzados:** cada resultado se comparó contra otro cálculo. Por ejemplo, los ingresos por plan suman lo mismo que los ingresos por mes, y la retención total coincide con la suma de las cohortes.
4. **Tablero** (`tablero/`): los mismos datos en Power BI, verificados contra los resultados de SQL (ver [Tablero en Power BI](#tablero-en-power-bi)).

## Resultados

### 1. Ingresos mensuales

| Mes | Pagos | Ingresos | Var. % |
|---|---|---|---|
| Ene | 40 | $855.000 | — |
| Feb | 34 | $670.000 | −21,6% |
| Mar | 51 | $1.110.000 | **+65,7%** |
| Abr | 65 | $1.140.000 | +2,7% |
| May | 58 | $920.000 | −19,3% |
| Jun | 60 | $1.095.000 | +19,0% |
| Jul | 65 | $1.205.000 | +10,0% |
| Ago | 47 | $890.000 | −26,1% |
| Sep | 65 | $1.085.000 | +21,9% |
| Oct | 68 | **$1.330.000** | +22,6% |
| Nov | 47 | $960.000 | −27,8% |
| Dic | 52 | $1.170.000 | +21,9% |
| **Total** | **652** | **$12.430.000** | |

Por plan: trimestral 40,6% de los ingresos, mensual 33,3% y anual 26,1%.

### 2. Morosidad

| Socios en cartera | Con cuota vencida | Tasa de morosidad | Monto adeudado |
|---|---|---|---|
| 134 | 10 | **7,5%** | $220.000 |

Los más atrasados llevan 60 días. Además, de 434 renovaciones, **55 se pagaron más de 10 días tarde (12,7%)**.

### 3. Retención por cohorte (a 3 meses)

| Mes de alta | Altas | Siguen | Retención |
|---|---|---|---|
| Ene | 32 | 25 | 78,1% |
| Feb | 20 | 14 | 70,0% |
| Mar | 28 | 20 | 71,4% |
| Abr | 22 | 15 | 68,2% |
| May | 18 | 15 | 83,3% |
| Jun | 15 | 8 | 53,3% |
| Jul | 13 | 8 | 61,5% |
| Ago | 14 | 9 | 64,3% |
| Sep | 16 | 11 | 68,8% |
| **Total** | **178** | **125** | **70,2%** |

Las cohortes de octubre en adelante no se incluyen porque todavía no cumplieron 3 meses al corte.

### 4. Asistencia por día de la semana

| Día | Promedio de asistencias por día |
|---|---|
| Lunes | **37,5** |
| Martes | 30,2 |
| Miércoles | 34,2 |
| Jueves | 29,4 |
| Viernes | 24,2 |
| Sábado | 14,4 |
| Domingo | 0 (cerrado) |

Por mes, la asistencia crece de 209 en enero a 1.126 en octubre, en buena parte porque el gimnasio va sumando socios durante el año.

### 5. Valor por plan

| Plan inicial | Socios | Cobrado por socio en 2025 | Precio por mes |
|---|---|---|---|
| Anual | 30 | $93.000 | $7.500 |
| Trimestral | 61 | $64.262 | $8.333 |
| Mensual | 127 | $45.039 | $10.000 |

### 6. Señal de baja

| Resultado | Membresías | Asistencias promedio en los últimos 30 días |
|---|---|---|
| Se fue | 84 | **2,9** |
| Renovó | 429 | **7,9** |

## Conclusiones

1. **Los socios que se van avisan.** En su último mes vienen 2,9 veces, casi 3 veces menos que los que renuevan (7,9). Probablemente vienen menos porque ya decidieron irse, pero igual es una señal temprana. **Qué haría:** una alerta semanal con los socios vigentes que casi no vienen, para llamarlos antes de que termine su membresía.
2. **7 de cada 10 socios siguen a los 3 meses, pero en invierno retienen peor.** Las cohortes de enero a mayo retienen 74,2% y las de junio a septiembre, 62,1%. En invierno además entra menos gente. **Qué haría:** reforzar el seguimiento de los socios nuevos que se anotan en invierno durante sus primeros meses.
3. **El plan anual parece el más rentable, pero no lo es por mes.** Deja $93.000 por socio porque se cobra por adelantado, aunque por mes es el más barato ($7.500). Su valor real es asegurar al socio por 12 meses. **Qué haría:** promocionarlo por la retención y la caja, no por la rentabilidad.
4. **La morosidad es baja (7,5%), pero 1 de cada 8 renovaciones se paga tarde.** **Qué haría:** un recordatorio automático unos días antes del vencimiento.

## Limitaciones

- Los datos son ficticios: las conclusiones muestran el método, no la realidad de un gimnasio concreto.
- `attendances` no guarda la hora: no se pueden analizar horarios pico. **Recomendación:** registrar la hora de ingreso en el sistema.
- Los ingresos están por fecha de pago (criterio de caja): los pagos de diciembre incluyen renovaciones de enero 2026.
- Las cohortes son chicas (13 a 32 socios): un mes aislado puede variar mucho por casualidad, por eso las conclusiones comparan bloques de meses.
- El monto adeudado usa los precios actuales de cada plan, porque la tabla no guarda el precio de una membresía sin pagar.
- Correlación no es causalidad: la señal de baja muestra que las dos cosas van juntas, no que una cause la otra.
- En el tablero, la ventana de "últimos 30 días" está fija al corte (2 al 31 de diciembre de 2025). En uso real se calcularía desde la fecha del día, para que la lista de alertas se actualice sola.
- La asistencia por mes crece en buena parte porque el gimnasio suma socios. Para saber si cada socio viene más seguido, habría que medir asistencias por socio activo en cada mes.

## Cómo reproducirlo

1. Crear una base `gym_analisis` en PostgreSQL y ejecutar `datos/gym_analisis.sql`.
2. Ejecutar las consultas de `consultas/` en orden.
3. Abrir `tablero/tablero_gimnasio.pbix` con Power BI Desktop (gratis). El archivo ya trae los datos importados; para actualizarlos hay que apuntar los orígenes a las tablas de la base.

## Herramientas

PostgreSQL · SQL (CTEs, funciones de ventana, EXISTS, generate_series) · pgAdmin · Power BI (Power Query, modelado, DAX)

## Autor

Thomas Centurión · [LinkedIn](https://www.linkedin.com/in/thomascenturion/)
