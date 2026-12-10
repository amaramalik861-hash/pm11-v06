# Словарь полей · вариант 06 «Магазин школьной формы»

БД: `pm11_v06`, сопоставление `utf8mb4_bin`, движок InnoDB. PK — первичный ключ; FK — внешний ключ. Полные типы и ограничения — в `sql/01_schema.sql`.

## category — Категория
category_id — PK, BIGINT AUTO_INCREMENT; name — VARCHAR(120), уникальное непустое название (CHECK TRIM(name)<>''). В наборе одна категория: «Форма».

## subcategory — Подкатегория
subcategory_id — PK; category_id — FK → category, ON DELETE RESTRICT; name — VARCHAR(120). Пара category_id,name уникальна. В наборе: «Основной ассортимент».

## manufacturer — Производитель
manufacturer_id — PK; name — VARCHAR(120), уникальное. В наборе: «Учебная фабрика».

## size — Маркировка (ростовка)
size_id — PK; label — VARCHAR(30), уникальная строковая маркировка. В наборе ростовки школьной формы «140» и «146» хранятся строками, а не числами: в других областях встречаются буквенные размеры.

## product — Модель формы
product_id — PK; subcategory_id → subcategory и manufacturer_id → manufacturer (FK, RESTRICT). name — VARCHAR(200) модель («Жакет школьный», «Жилет школьный» и их варианты); image_path — относительный путь к изображению или пустая строка; description, composition — TEXT; price — текущая положительная цена DECIMAL(12,2), CHECK(price>0). Пара name,manufacturer_id уникальна.

## stock_item — Размерная позиция
item_id — PK; product_id → product и size_id → size (FK, RESTRICT); available — INT, неотрицательный остаток, CHECK(available>=0). Пара product_id,size_id уникальна: одна модель в одной ростовке имеет один остаток.

## app_role — Роль клиента в исходной системе
role_id — PK; name — VARCHAR(80), уникальное («Клиент»). Это роль предметной области, а не учётная запись сервера СУБД.

## customer — Клиент
customer_id — PK; login — VARCHAR(80), уникальный; last_name, first_name — фамилия и имя; patronymic — отчество или пустая строка; role_id → app_role (FK, RESTRICT). Пароля клиента в исходниках нет.

## sales_order — Исторический заказ
order_id — PK, номер из orders.csv; customer_id → customer (FK, RESTRICT); ordered_at — DATETIME. Общая сумма заказа не хранится, а вычисляется из строк (представление order_totals).

## order_line — Историческая строка заказа
order_id → sales_order (ON DELETE CASCADE) и item_id → stock_item (ON DELETE RESTRICT) образуют составной PK. quantity — INT, CHECK(quantity>0); unit_price — DECIMAL(12,2), CHECK(unit_price>0) — цена покупки, зафиксированная в момент заказа и не зависящая от текущей product.price.

## Где хранится цена
- Текущая цена прайса — `product.price`.
- Цена совершённой покупки — `order_line.unit_price`. Изменение `product.price` не пересчитывает историю (проверено опытом с ROLLBACK: 106.00 → 123.00 → 106.00, history_total всё время 106.00).

## Промежуточный слой и журнал
Пять stg_таблиц (stg_products, stg_sizes, stg_stock, stg_users, stg_orders) повторяют поля CSV как TEXT до проверки. source_file — имя исходного CSV (значение по умолчанию); source_row — номер исходной записи с учётом заголовка, начинается с 2 (AUTO_INCREMENT=2). import_issue хранит source_file, source_row, issue_code, reason, disposition, old_value, new_value; PK(source_file,source_row,issue_code). Одна строка может иметь несколько причин; число отклонённых записей считают по различным координатам.

## Правила удаления
RESTRICT сохраняет используемые справочники, модели, позиции и клиентов. CASCADE действует только от заголовка заказа к его строкам и не возвращает остатки.
