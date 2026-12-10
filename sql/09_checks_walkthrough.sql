-- ПМ.11 · Вариант 06 · проверочные запросы
-- Выполнять только отдельные указанные блоки на проверочной копии pm11_check_v06.
-- Ожидаемые ошибки прерывают пакет, поэтому весь файл сразу не запускать.

-- Счётчики промежуточного слоя (ожидается 5, 2, 10, 2, 1; first_row = 2)
SELECT 'products.csv' AS source, COUNT(*) AS rows_loaded,
 MIN(source_row) AS first_row FROM stg_products
UNION ALL SELECT 'sizes.csv',COUNT(*),MIN(source_row) FROM stg_sizes
UNION ALL SELECT 'stock.csv',COUNT(*),MIN(source_row) FROM stg_stock
UNION ALL SELECT 'users.csv',COUNT(*),MIN(source_row) FROM stg_users
UNION ALL SELECT 'orders.csv',COUNT(*),MIN(source_row) FROM stg_orders;

-- Сумма исходных остатков до переноса (ожидается 19)
SELECT SUM(CAST(available AS SIGNED)) AS source_stock_total FROM stg_stock;

-- Диагностика связей: остатки без найденной модели (для variant-06 пусто)
SELECT s.source_file,s.source_row,s.name,s.manufacturer
FROM stg_stock s LEFT JOIN stg_products p
 ON p.name=s.name AND p.manufacturer=s.manufacturer
WHERE p.name IS NULL ORDER BY s.source_row;

-- Опыт отказа: значения до изменения
SELECT source_row,name FROM stg_stock WHERE source_row=2;
SELECT source_row,quantity FROM stg_orders WHERE source_row=2;
-- Две ошибки только в проверочной БД
UPDATE stg_stock SET name='Несуществующая модель' WHERE source_row=2;
UPDATE stg_orders SET quantity='0' WHERE source_row=2;
-- затем выполнить полный 03_import.sql: ожидается #1644 Import rejected
SELECT source_file,source_row,issue_code,reason
FROM import_issue WHERE disposition='отклонено'
ORDER BY source_file,source_row;
SELECT (SELECT COUNT(*) FROM product) AS models,
 (SELECT COUNT(*) FROM stock_item) AS positions,
 (SELECT COUNT(*) FROM customer) AS customers,
 (SELECT COUNT(*) FROM sales_order) AS orders,
 (SELECT COUNT(*) FROM order_line) AS order_lines;
-- Восстановление сохранённых значений своего набора и повтор
UPDATE stg_stock SET name='Жакет школьный' WHERE source_row=2;
UPDATE stg_orders SET quantity='1' WHERE source_row=2;
CALL import_checked();
SELECT COUNT(*) AS rejected_now FROM import_issue WHERE disposition='отклонено';

-- Контроль принятой БД (ожидается 5, 2, 10, 2, 1, 1; остатки 19; история 106.00)
SELECT (SELECT COUNT(*) FROM product) AS models,
 (SELECT COUNT(*) FROM size) AS sizes,
 (SELECT COUNT(*) FROM stock_item) AS positions,
 (SELECT COUNT(*) FROM customer) AS customers,
 (SELECT COUNT(*) FROM sales_order) AS orders,
 (SELECT COUNT(*) FROM order_line) AS order_lines,
 (SELECT SUM(available) FROM stock_item) AS stock_total,
 (SELECT SUM(quantity*unit_price) FROM order_line) AS history_total;

-- Историческая цена: весь блок от START до последнего SELECT целиком
START TRANSACTION;
SET @pid := (SELECT s.product_id FROM stock_item s
 JOIN order_line l USING(item_id) ORDER BY l.order_id,l.item_id LIMIT 1);
SELECT 'before' AS phase,price AS current_price,
 (SELECT SUM(quantity*unit_price) FROM order_line) AS history_total
FROM product WHERE product_id=@pid;
UPDATE product SET price=price+17 WHERE product_id=@pid;
SELECT 'after' AS phase,price AS current_price,
 (SELECT SUM(quantity*unit_price) FROM order_line) AS history_total
FROM product WHERE product_id=@pid;
ROLLBACK;
SELECT 'restored' AS phase,price AS current_price,
 (SELECT SUM(quantity*unit_price) FROM order_line) AS history_total
FROM product WHERE product_id=@pid;

-- Опыт 1: ожидается #1062
INSERT INTO stock_item(product_id,size_id,available)
SELECT product_id,size_id,available FROM stock_item ORDER BY item_id LIMIT 1;

-- Опыт 2: ожидается #4025
UPDATE stock_item SET available=-1 ORDER BY item_id LIMIT 1;

-- Опыт 3: ожидается #1452
INSERT INTO stock_item(product_id,size_id,available)
SELECT MAX(product_id)+1000,(SELECT MIN(size_id) FROM size),0 FROM product;

-- Допустимый опыт: весь блок целиком
START TRANSACTION;
SELECT item_id,available FROM stock_item ORDER BY item_id LIMIT 1;
UPDATE stock_item SET available=available+1 ORDER BY item_id LIMIT 1;
SELECT item_id,available FROM stock_item ORDER BY item_id LIMIT 1;
ROLLBACK;
