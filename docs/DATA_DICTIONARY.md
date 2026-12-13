# Словарь данных магазина школьной формы

Все таблицы используют InnoDB и utf8mb4_bin. PK обозначает первичный ключ, FK — внешний ключ. В предметных таблицах все поля обязательны (NOT NULL). Для image_path и patronymic по умолчанию используется пустая строка. Если из CSV не получены описание или состав, при загрузке также записывается пустая строка. Тип всех идентификаторов в этом разделе — BIGINT. Одиночные PK получают AUTO_INCREMENT, при импорте заголовка заказа сохраняется номер из CSV.

## Справочники

| Таблица | Первичный ключ | Поля и ограничения |
|---|---|---|
| category | category_id | name VARCHAR(120), уникальное непустое название категории «Форма» |
| subcategory | subcategory_id | category_id FK на category, name VARCHAR(120) — «Основной ассортимент». Уникальна пара (category_id, name) |
| manufacturer | manufacturer_id | name VARCHAR(120), уникальное наименование «Учебная фабрика» |
| size | size_id | label VARCHAR(30), уникальная маркировка «140» или «146». Значение хранится как строка |
| app_role | role_id | name VARCHAR(80), уникальное название роли «Клиент». Роль не предоставляет права на сервере |

## Каталог и склад

| Таблица и поле | Тип | Значение и правило |
|---|---|---|
| product.product_id | BIGINT | PK модели |
| product.subcategory_id | BIGINT | FK на subcategory |
| product.manufacturer_id | BIGINT | FK на manufacturer |
| product.name | VARCHAR(200) | Название модели. Уникально в пределах производителя |
| product.image_path | VARCHAR(255) | Относительный путь, для пяти моделей пуст |
| product.description | TEXT | Описание назначения и свойств |
| product.composition | TEXT | Состав материала |
| product.price | DECIMAL(12,2) | Действующая цена, строго больше нуля |
| stock_item.item_id | BIGINT | PK складской позиции |
| stock_item.product_id | BIGINT | FK на product |
| stock_item.size_id | BIGINT | FK на size. Пара (product_id, size_id) уникальна |
| stock_item.available | INT | Остаток в штуках, не меньше нуля |

## Клиенты и история

| Таблица и поле | Тип | Значение и правило |
|---|---|---|
| customer.customer_id | BIGINT | PK клиента |
| customer.login | VARCHAR(80) | Уникальный логин исходной системы |
| customer.last_name | VARCHAR(80) | Фамилия |
| customer.first_name | VARCHAR(80) | Имя |
| customer.patronymic | VARCHAR(80) | Отчество при наличии |
| customer.role_id | BIGINT | FK на app_role |
| sales_order.order_id | BIGINT | PK, номер заказа 1 из orders.csv |
| sales_order.customer_id | BIGINT | FK на customer |
| sales_order.ordered_at | DATETIME | Время заказа из источника, по умолчанию CURRENT_TIMESTAMP |
| order_line.order_id | BIGINT | FK на sales_order, первая часть PK |
| order_line.item_id | BIGINT | FK на stock_item, вторая часть PK |
| order_line.quantity | INT | Количество в штуках, строго больше нуля |
| order_line.unit_price | DECIMAL(12,2) | Цена единицы при покупке, строго больше нуля |

## Зависимости и удаление

В третьей нормальной форме признак зависит от ключа своей сущности. Категорию модели определяет подкатегория. Название производителя зависит только от manufacturer_id. Повторять эти сведения в product не требуется. Один жакет имеет остаток 5 в размере 140 и 3 в размере 146. Поэтому available зависит от всей пары модели и размера. Сведения о покупателе относятся к customer, дата и покупатель заказа зависят от order_id, а количество и цена покупки относятся к паре заказа и позиции.

Восемь внешних ключей с ON DELETE RESTRICT защищают используемые записи. Единственный ON DELETE CASCADE удаляет строки order_line вместе с заголовком sales_order. При этом остатки не меняются. Представление catalog объединяет позиции с карточками моделей и справочниками. order_totals вычисляет SUM(quantity × unit_price) по номеру заказа. Изменение прайса не пересчитывает историю.

## Промежуточный слой и журнал

Исходные поля пяти таблиц stg_products, stg_sizes, stg_stock, stg_users и stg_orders перечислены в [карте](INPUT_MAPPING.md). Для них допускается NULL до проверки. Служебные поля обязательны. source_file VARCHAR(80) получает имя CSV по умолчанию. source_row BIGINT UNSIGNED — PK с AUTO_INCREMENT от 2. Заголовок занимает первую запись.

В import_issue составной PK включает source_file VARCHAR(80), source_row BIGINT UNSIGNED и issue_code VARCHAR(40). Для проверки всего файла номер 1 относится к заголовку. reason TEXT хранит причину, disposition VARCHAR(20) — решение, по умолчанию «отклонено». Эти поля обязательны. old_value и new_value имеют тип TEXT, допускают NULL при отсутствии автоматической замены. Для подсчёта строк берутся различные пары файла и номера, для подсчёта причин — все записи журнала.
