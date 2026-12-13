-- 08_clean_payments.sql
-- Vista de la capa clean para los pagos.
-- Grano: una fila por pago; un pedido puede tener varios (máximo 29).
-- Conversiones: payment_sequential y payment_installments a int,
-- payment_value a decimal(10,2). Antes se comprobó que ningún valor no vacío
-- se pierde en la conversión (resultado: 0 en cada columna).
-- Nota: hay pagos con monto 0.00 (vouchers y not_defined); se conservan aquí
-- y se tratan en la capa model (ver docs/hallazgos.md).
-- Resultado esperado: 103,886 filas.

USE Olist;
GO

-- Validación: valores que no se pueden convertir (esperado 0 en cada columna)
SELECT COUNT(*) AS no_convertibles FROM raw.payments
WHERE payment_sequential IS NOT NULL
  AND TRY_CAST(payment_sequential AS int) IS NULL;

SELECT COUNT(*) AS no_convertibles FROM raw.payments
WHERE payment_installments IS NOT NULL
  AND TRY_CAST(payment_installments AS int) IS NULL;

SELECT COUNT(*) AS no_convertibles FROM raw.payments
WHERE payment_value IS NOT NULL
  AND TRY_CAST(payment_value AS decimal(10,2)) IS NULL;
GO

CREATE VIEW clean.payments AS
SELECT order_id,
       TRY_CAST(payment_sequential   AS int)           AS pago_num,
       payment_type                                    AS tipo_pago,
       TRY_CAST(payment_installments AS int)           AS cuotas,
       TRY_CAST(payment_value        AS decimal(10,2)) AS monto
FROM raw.payments;
GO

-- Comprobación (esperado 103,886)
SELECT COUNT(*) AS filas FROM clean.payments;
