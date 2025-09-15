## Задание 1: Проектирование схемы БД

### Требования

- Реляционная модель данных.
- Сущности:
  - Номенклатура: наименование, количество, цена
  - Каталог номенклатуры (дерево категорий) с неограниченной глубиной вложенности
  - Клиенты: наименование, адрес
  - Заказы покупателей с произвольным набором товаров

### Выбранная модель

Используется классический набор таблиц для e-commerce:

- `items` — товары
- `categories` — категории (дерево по self-reference)
- `item_categories` — связь «многие-ко-многим» между товарами и категориями
- `clients` — клиенты
- `orders` — заказы
- `order_items` — позиции заказа (товары в заказе)

### Схема таблиц (DDL-уровень, кратко)

- `items`
  - `id UUID PK`
  - `name VARCHAR(255) NOT NULL`
  - `quantity INT NOT NULL`
  - `price DECIMAL(10,2) NOT NULL`

- `categories`
  - `id UUID PK`
  - `name VARCHAR(255) NOT NULL`
  - `parent_id UUID NULL FK -> categories.id`

- `item_categories`
  - `item_id UUID FK -> items.id`
  - `category_id UUID FK -> categories.id`
  - `PRIMARY KEY (item_id, category_id)`

- `clients`
  - `id UUID PK`
  - `name VARCHAR(255) NOT NULL`
  - `address VARCHAR(255)`

- `orders`
  - `id UUID PK`
  - `client_id UUID FK -> clients.id`
  - `order_date TIMESTAMP`

- `order_items`
  - `order_id UUID FK -> orders.id`
  - `item_id UUID FK -> items.id`
  - `quantity INT NOT NULL`
  - `price_per_item DECIMAL(10,2) NOT NULL`
  - `PRIMARY KEY (order_id, item_id)`

### Модель дерева категорий: причины выбора

Для хранения категорий с неограниченной глубиной выбрана модель «adjacency list» (самоссылки через `parent_id`). Плюсы:
- Простота вставки/обновления: добавление новой категории — одна запись.
- Отсутствие ограничений на глубину дерева.
- Хорошо поддерживается ORM и SQL (FK на ту же таблицу).

Альтернативы и когда их рассматривать:
- «Materialized Path» — удобно для быстрых выборок путей/потомков; требуется поддерживать строковое поле с путём (перегенерация при перемещениях узлов).
- «Closure Table» — отдельная таблица всех пар предок–потомок; лучшие агрегирующие запросы по дереву, но сложнее при изменениях.
- «Nested Sets» — быстрые выборки поддеревьев, но дорогие обновления; полезно для статичных деревьев.

Для текущего задания «adjacency list» даёт гибкость при минимальной сложности. При повышенных требованиях к выборкам по дереву можно расширить схему до «closure table» без изменения существующих сущностей.

### Ключевые индексы

- `items(name)` — поиск товаров по имени
- `categories(parent_id)` — быстрые выборки потомков/листов
- `item_categories(item_id, category_id)` — PK покрывает связь; дополнительно `category_id, item_id` для обратного поиска
- `orders(client_id, order_date)` — отбор заказов клиента по времени
- `order_items(order_id)` — выборка состава заказа

### Инварианты и ограничения

- `items.quantity >= 0`
- Цена `items.price` — неотрицательная (`CHECK price >= 0`)
- `order_items.quantity > 0`
- Составной PK в `order_items` предотвращает дубли позиций одного товара в одном заказе

### Типовые запросы

- Выборка всех дочерних категорий первого уровня:
```sql
SELECT * FROM categories WHERE parent_id = :parent;
```

- Получить все товары категории (включая связь через `item_categories`):
```sql
SELECT i.*
FROM items i
JOIN item_categories ic ON ic.item_id = i.id
WHERE ic.category_id = :category_id;
```

- Получить сумму заказа:
```sql
SELECT SUM(oi.quantity * oi.price_per_item) AS total
FROM order_items oi
WHERE oi.order_id = :order_id;
```

### Масштабирование и конкуренция

- При оформлении заказа списание остатков выполняется транзакционно; на уровне приложения используется блокировка строки товара (`SELECT ... FOR UPDATE`) для предотвращения гонок.
- Денормализованная цена в `order_items.price_per_item` фиксирует цену на момент покупки.

### Соответствие коду

- SQLAlchemy модели расположены в `app/schemas/models.py` и соответствуют описанной схеме.
- DDL-скрипты находятся в `db/create_table_queries/`.


