-- World Class test task
-- DB: MySQL (localhost)
-- Source schema: db/club-trim.dump

/* ============================================================
   1) Задолженность клиентов
   Поля:
   - fio
   - contract_number
   - debt_amount
   ============================================================ */
SELECT
    rp.ASK_NAME AS fio,
    sc.CONTRACT_ID AS contract_number,
    ROUND(SUM(ss.SUMMA), 2) AS debt_amount
FROM st_sales ss
JOIN st_contracts sc
    ON sc.CONTRACT_ID = ss.CONTRACT_ID
JOIN r_people rp
    ON rp.ID = sc.PEOPLE_ID
   AND rp.STATUS = 1
WHERE ss.SUMMA > 0
  AND sc.STATUS_TYPE_ID = 101
GROUP BY
    rp.ASK_NAME,
    sc.CONTRACT_ID
ORDER BY
    debt_amount DESC,
    rp.ASK_NAME;


/* ============================================================
   2) Остаток неиспользованных услуг клиентов
   Поля:
   - fio
   - contract_number
   - service_name
   - service_type
   - service_qty
   - service_balance_sum
   ============================================================ */
SELECT
    rp.ASK_NAME AS fio,
    sc.CONTRACT_ID AS contract_number,
    ri.NAME AS service_name,
    rit.NAME AS service_type,
    SUM(sv.QUA) AS service_qty,
    ROUND(SUM(sv.SUMMA), 2) AS service_balance_sum
FROM st_services sv
JOIN st_contracts sc
    ON sc.CONTRACT_ID = sv.CONTRACT_ID
JOIN r_people rp
    ON rp.ID = sc.PEOPLE_ID
   AND rp.STATUS = 1
JOIN r_items ri
    ON ri.UID = sv.ITEM_UID
JOIN r_item_types rit
    ON rit.ID = ri.TYPE_ID
WHERE (sv.SUMMA > 0 OR sv.QUA > 0)
  AND sc.STATUS_TYPE_ID = 101
GROUP BY
    rp.ASK_NAME,
    sc.CONTRACT_ID,
    ri.NAME,
    rit.NAME
ORDER BY
    rp.ASK_NAME,
    sc.CONTRACT_ID,
    ri.NAME;


/* ============================================================
   3) Дополнительно: дата возникновения задолженности
   Логика:
   - debt_start_date = MIN(st_operations.DATEOF)
   - связь документа продажи: st_sales.SALE_DOC_ID = st_operations.ID
   ============================================================ */
SELECT
    rp.ASK_NAME AS fio,
    sc.CONTRACT_ID AS contract_number,
    ROUND(SUM(ss.SUMMA), 2) AS debt_amount,
    MIN(DATE(op.DATEOF)) AS debt_start_date
FROM st_sales ss
JOIN st_contracts sc
    ON sc.CONTRACT_ID = ss.CONTRACT_ID
JOIN r_people rp
    ON rp.ID = sc.PEOPLE_ID
   AND rp.STATUS = 1
LEFT JOIN st_operations op
    ON op.ID = ss.SALE_DOC_ID
WHERE ss.SUMMA > 0
  AND sc.STATUS_TYPE_ID = 101
GROUP BY
    rp.ASK_NAME,
    sc.CONTRACT_ID
ORDER BY
    debt_start_date,
    rp.ASK_NAME;


/* ============================================================
   4) Дополнительно: дата покупки услуги
   Логика:
   - service_purchase_date = MIN(st_operations.DATEOF)
   - связь документа продажи: st_services.SALE_DOC_ID = st_operations.ID
   ============================================================ */
SELECT
    rp.ASK_NAME AS fio,
    sc.CONTRACT_ID AS contract_number,
    ri.NAME AS service_name,
    rit.NAME AS service_type,
    SUM(sv.QUA) AS service_qty,
    ROUND(SUM(sv.SUMMA), 2) AS service_balance_sum,
    MIN(DATE(op.DATEOF)) AS service_purchase_date
FROM st_services sv
JOIN st_contracts sc
    ON sc.CONTRACT_ID = sv.CONTRACT_ID
JOIN r_people rp
    ON rp.ID = sc.PEOPLE_ID
   AND rp.STATUS = 1
JOIN r_items ri
    ON ri.UID = sv.ITEM_UID
JOIN r_item_types rit
    ON rit.ID = ri.TYPE_ID
LEFT JOIN st_operations op
    ON op.ID = sv.SALE_DOC_ID
WHERE (sv.SUMMA > 0 OR sv.QUA > 0)
  AND sc.STATUS_TYPE_ID = 101
GROUP BY
    rp.ASK_NAME,
    sc.CONTRACT_ID,
    ri.NAME,
    rit.NAME
ORDER BY
    rp.ASK_NAME,
    sc.CONTRACT_ID,
    ri.NAME;
