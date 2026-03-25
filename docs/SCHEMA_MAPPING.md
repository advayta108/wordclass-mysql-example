# Сопоставление полей и связей (по `db/club-trim.dump`)

## Таблицы и ключевые поля
- `r_people`: `ID`, `STATUS`, `ASK_NAME`
- `st_contracts`: `PEOPLE_ID`, `CONTRACT_ID`, `STATUS_TYPE_ID`
- `st_sales`: `CONTRACT_ID`, `SALE_DOC_ID`, `SUMMA`
- `st_services`: `CONTRACT_ID`, `SALE_DOC_ID`, `ITEM_UID`, `QUA`, `SUMMA`, `DEADLINE_DAY`
- `r_items`: `UID`, `TYPE_ID`, `STATUS`, `NAME`
- `r_item_types`: `ID`, `STATUS`, `NAME`
- `st_operations` (дополнительно): `ID`, `DATEOF`

## Рабочие связи для SQL-запросов
1. Клиент контракта:
   - `st_contracts.PEOPLE_ID = r_people.ID`
   - актуальная версия клиента: `r_people.STATUS = 1`
2. Долг по контракту:
   - `st_sales.CONTRACT_ID = st_contracts.CONTRACT_ID`
3. Остатки услуг по контракту:
   - `st_services.CONTRACT_ID = st_contracts.CONTRACT_ID`
4. Номенклатура услуги:
   - `st_services.ITEM_UID = r_items.UID`
5. Тип услуги:
   - `r_items.TYPE_ID = r_item_types.ID`
6. Дата документа продажи (доп. задание):
   - `st_sales.SALE_DOC_ID = st_operations.ID`
   - `st_services.SALE_DOC_ID = st_operations.ID`

## Принятые фильтры в решении
- Актуальные контракты: `st_contracts.STATUS_TYPE_ID = 101`
- Задолженность: `st_sales.SUMMA > 0`
- Остатки услуг: `(st_services.SUMMA > 0 OR st_services.QUA > 0)`
