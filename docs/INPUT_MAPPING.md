# Карта источников · вариант 06 «Магазин школьной формы»

Для индивидуальной работы используются только файлы `data/variant-06`. Преобразование XLSX → CSV для варианта уже выполнено в выданном комплекте; CSV в UTF-8, разделитель — запятая, обрамление — двойные кавычки, первая строка — заголовок. `source_row=2` — первая запись после заголовка.

## Подстановки «образец → свой вариант»

| В образце | В варианте 06 | Где используется |
| --- | --- | --- |
| Магазин «Пара» | Магазин школьной формы | отчёт, README |
| pm11_demo_visual | pm11_v06 (рабочая), pm11_check_v06 (проверочная), pm11_restore_v06 (развёртывание) | phpMyAdmin |
| data/demo | data/variant-06 | импорт CSV |
| expected.json | context.json | контрольные значения |
| Маркировки и названия образца | ростовки 140/146; «Жакет школьный», «Жилет школьный» и их варианты; «Учебная фабрика» | stg_таблицы, каталог |
| 31, 35, 92, 20, 10, 30; 1274; 341770.00 | 5, 2, 10, 2, 1, 1; 19; 106.00 | checks/control.json |

## Файлы и таблицы назначения

| CSV | Строк данных | Поля CSV (явный список при импорте) | stg_таблица | Предметные таблицы |
| --- | --- | --- | --- | --- |
| products.csv | 5 | category,subcategory,image_path,name,manufacturer,description,composition,price | stg_products | category, subcategory, manufacturer, product |
| sizes.csv | 2 | label | stg_sizes | size |
| stock.csv | 10 | name,manufacturer,size,available | stg_stock | stock_item |
| users.csv | 2 | last_name,first_name,patronymic,login,role | stg_users | app_role, customer |
| orders.csv | 1 | order_id,ordered_at,full_name,category,name,manufacturer,size,quantity,unit_price | stg_orders | sales_order, order_line |

Поля source_file и source_row в список столбцов не входят: их заполняет СУБД.

## Контроль преобразований

5 моделей, 2 маркировки, 10 размерных позиций, 2 клиента, 1 строка одного заказа. Сумма остатков из stg_stock — 19. Историческая сумма — 106 (historical_order_total из context.json); она вычисляется из quantity × unit_price в orders.csv, а не из текущего прайса.

Справочники категорий, подкатегорий, производителей и ролей получаются из уникальных значений. Строки orders.csv с одним номером дают один sales_order; каждая исходная строка сохраняется в order_line. Размерная позиция сопоставляется по модели, производителю и маркировке. ФИО заказа («Иванов Иван Иванович») определяет ровно одного клиента.

## Исправления

Диагностика `stg_stock LEFT JOIN stg_products` вернула пустой результат: в наборе варианта 06 несовпадающих названий, неразрывных пробелов и сокращённых названий нет. Исправления перед переносом не потребовались, исходные CSV не изменялись.
