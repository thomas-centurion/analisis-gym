-- Cuántas filas tiene cada tabla?

SELECT 'users' AS tabla, COUNT(*) FROM users
UNION ALL
SELECT 'memberships', COUNT(*) FROM memberships
UNION ALL
SELECT 'payments', COUNT (*) FROM payments
UNION ALL
SELECT 'attendances', COUNT (*) FROM attendances;


-- Membresías por plan y estado.

SELECT 
	plan,
	status,
	COUNT (*) AS membresias 
FROM memberships
GROUP BY plan, status
ORDER BY plan DESC;


-- ¿Hay algún pago cuyo monto NO coincida con el precio de su plan?

SELECT 
	p.id,
	m.plan,
	p.amount,
	CASE m.plan
	   WHEN 'monthly'   THEN 10000
	   WHEN 'quarterly' THEN 25000
	   WHEN 'annual'    THEN 90000
	END AS precio_esperado
FROM payments p
JOIN memberships m ON m.id = p.membership_id
WHERE p.amount <>
	CASE m.plan
		WHEN 'monthly'   THEN 10000
	    WHEN 'quarterly' THEN 25000
	    WHEN 'annual'    THEN 90000
	END;


-- hay membresías activas sin exactamente 1 pago, o pendientes que tengan pagos?

SELECT 
	m.id,
	m.status,
	COUNT(p.id) AS pagos
FROM memberships m
LEFT JOIN payments p ON p.membership_id = m.id
GROUP BY m.id, m.status
HAVING (m.status = 'active'  AND COUNT(p.id) <> 1)
    OR (m.status = 'pending' AND COUNT(p.id) <> 0)
ORDER BY pagos;




