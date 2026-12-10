# ПМ.11 · Вариант 06 · Магазин школьной формы

Проект базы данных и проверяемого импорта для учебной практики ПМ.11 «Разработка, администрирование и защита баз данных».

Студент: Ахмедов Сиёвуш Шухратович, группа ДКИП402-прог.

## Имя собственной БД

- `pm11_v06` — рабочая принятая БД;
- `pm11_check_v06` — проверочная копия для опытов с ошибками и ограничениями;
- `pm11_restore_v06` — чистое развёртывание из файлов этого репозитория.

Все три создаются с сопоставлением `utf8mb4_bin`.

## Среда

XAMPP (Apache 2.4.58, PHP 8.2.12), MariaDB 10.4.32, phpMyAdmin 5.2.1.

## Состав

| Путь | Содержимое |
| --- | --- |
| sql/01_schema.sql | десять предметных таблиц, ключи и ограничения |
| sql/02_staging.sql | пять stg_таблиц с координатами строк и журнал import_issue |
| sql/03_import.sql | процедура import_checked(): проверка, транзакционный перенос и вызов |
| sql/04_queries.sql | представления catalog и order_totals, контрольные выборки |
| sql/09_checks_walkthrough.sql | проверочные запросы (выполнять отдельными блоками на pm11_check_v06) |
| data/variant-06 | пять исходных CSV и context.json без изменений |
| er/ER.pdf | ER-диаграмма предметных таблиц из Дизайнера phpMyAdmin |
| docs/DATA_DICTIONARY.md | словарь полей |
| docs/INPUT_MAPPING.md | карта источников и подстановок |
| docs/HANDOFF.md | требования к передаче из комплекта варианта |
| checks/control.json | ожидаемые и фактические счётчики и суммы |
| checks/rejections-before.csv | журнал отклонений до исправления (проверочная БД) |
| checks/import-issues.csv | полный журнал после принятого импорта (пуст: отклонений нет) |

## Порядок развёртывания

1. В phpMyAdmin создать свободную БД `pm11_restore_v06` (или `pm11_v06`) с сопоставлением `utf8mb4_bin`.
2. Открыть эту БД → SQL. Выполнить `sql/01_schema.sql` один раз.
3. Выполнить `sql/02_staging.sql` один раз.
4. Загрузить пять CSV из `data/variant-06` через «Импорт» соответствующей stg_таблицы: формат CSV, кодировка UTF-8, «Пропустить запросов» = 1, разделитель «,», обрамление «"», в «Названия столбцов» — явный список полей:
   - stg_products ← products.csv: `category,subcategory,image_path,name,manufacturer,description,composition,price`
   - stg_sizes ← sizes.csv: `label`
   - stg_stock ← stock.csv: `name,manufacturer,size,available`
   - stg_users ← users.csv: `last_name,first_name,patronymic,login,role`
   - stg_orders ← orders.csv: `order_id,ordered_at,full_name,category,name,manufacturer,size,quantity,unit_price`

   source_file и source_row не указывать — их заполняет СУБД.
5. БД → «Импорт» → `sql/03_import.sql`: формат SQL, пропуск 0, частичный импорт выключен, проверка внешних ключей включена.
6. Прочитать результат до конца. Ошибка `#1644 Import rejected` означает отказ переноса: прочитать `import_issue`, исправить stg_строки и повторить только `CALL import_checked();`.
7. Выполнить `sql/04_queries.sql`.
8. Сверить счётчики и суммы с `checks/control.json`: 5, 2, 10, 2, 1, 1; остатки 19; история 106.00; отклонений 0.

## Работа с журналом

`import_issue` хранит файл, номер исходной записи (`source_row`, начиная с 2), код и причину. Перед каждым вызовом `import_checked()` строки с `disposition='отклонено'` пересчитываются, поэтому журнал до исправления сохранён отдельно как `checks/rejections-before.csv`. После успешного импорта журнал пуст (`checks/import-issues.csv`).

## Ссылка на ER

`er/ER.pdf` построен из рабочей `pm11_v06` до создания stg_таблиц и показывает все атрибуты, ключи и связи предметной схемы.
