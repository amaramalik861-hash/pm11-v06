# Карта источников. Вариант 06

Рабочий набор — пять CSV из data/variant-06. Порядок полей сохранён. Каждый исходный столбец сначала попадает в одноимённое поле TEXT таблицы stg_*. Все номера ниже относятся к записям с учётом заголовка. Нумерацию ведёт AUTO_INCREMENT с 2. Внешние кавычки вокруг описания с запятой снимает CSV-парсер.

## Соответствие исходной карты и полей варианта

Названия XLSX и листов указывают на происхождение формата из учебного образца. Для импорта варианта используются только CSV. У каждого XLSX имя листа совпадает с именем файла без расширения.

| XLSX образца | CSV и номера | Промежуточная таблица | Назначение |
|---|---|---|---|
| Products_import.xlsx | products.csv, 2–6 | stg_products | category, subcategory, manufacturer, product |
| Sizes_import.xlsx | sizes.csv, 2–3 | stg_sizes | size |
| Stock_Items_import.xlsx | stock.csv, 2–11 | stg_stock | stock_item |
| Users_import.xlsx | users.csv, 2–3 | stg_users | app_role, customer |
| Orders_import.xlsx | orders.csv, 2 | stg_orders | sales_order, order_line |

| Файл | Заголовок в карте XLSX | Поле CSV | Запись или поиск в базе |
|---|---|---|---|
| products | Категория | category | category.name, «Форма» |
| products | Подкатегория | subcategory | subcategory.name в пределах категории |
| products | Изображение | image_path | product.image_path, в наборе пусто |
| products | Наименование товара | name | product.name |
| products | Производство | manufacturer | manufacturer.name и ссылка product.manufacturer_id |
| products | Описание | description | product.description |
| products | Состав | composition | product.composition |
| products | Цена | price | product.price, DECIMAL(12,2) |
| sizes | Размер | label | size.label, строки «140» и «146» |
| stock | Наименование товара | name | первая часть поиска product |
| stock | Производство | manufacturer | вторая часть поиска product |
| stock | Размер | size | size.label даёт size_id |
| stock | Количество доступное для заказа | available | stock_item.available, целое |
| users | Фамилия | last_name | customer.last_name |
| users | Имя | first_name | customer.first_name |
| users | Отчество | patronymic | customer.patronymic, допускается пустая строка |
| users | Логин | login | customer.login |
| users | Роль | role | app_role.name и ссылка customer.role_id |
| orders | Номер заказа | order_id | sales_order.order_id и order_line.order_id |
| orders | Дата заказа | ordered_at | sales_order.ordered_at, YYYY-MM-DD HH:MM:SS |
| orders | ФИО | full_name | однозначный поиск customer по ФИО с пробелами |
| orders | Категория | category | сверка с категорией модели |
| orders | Наименование товара | name | поиск модели |
| orders | Производство | manufacturer | уточнение производителя модели |
| orders | Размер | size | вместе с моделью даёт order_line.item_id |
| orders | Количество | quantity | order_line.quantity |
| orders | Цена за единицу | unit_price | order_line.unit_price, DECIMAL(12,2) |

## Пример пути записи

В записи 2 файла orders.csv указан заказ № 1 от 01.09.2026 10:00:00. ФИО Иванов Иван Иванович соответствует логину client из users.csv, запись 2. «Жакет школьный» производителя «Учебная фабрика» найден в products.csv, запись 2. Маркировка 140 соответствует sizes.csv, запись 2. У этой позиции в stock.csv, запись 2, остаток 5. Заказ содержит одну единицу по 106,00. Загрузка истории повторно не списывает товар.

Подкатегория «Основной ассортимент» принадлежит категории «Форма». Повторяющиеся справочные значения становятся одной записью. Каждому отдельному номеру заказа соответствует один заголовок. В данном наборе одна исходная строка даёт один заголовок и одну позицию заказа. Несовпадений исходных названий нет.
