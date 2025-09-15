# 2. SQL-задачи и оптимизации

## 2.1. Сумма заказов по клиентам

Запрос находится в `./db/tasks/get_order_sum_by_client.sql` и возвращает пары: «Наименование клиента, сумма заказа(ов)» с агрегацией по клиенту.

Рекомендации для производительности:
- Индексы: `orders(client_id, order_date)`, `order_items(order_id)`.
- При больших объёмах — партиционирование `orders` по месяцу/дате.

## 2.2. Количество дочерних категорий первого уровня

Запрос находится в `./db/tasks/get_first_leafs.sql` и считает для каждой категории число прямых потомков (`parent_id = category.id`).

Рекомендации:
- Индекс: `categories(parent_id)`.
- Для глубоких и частых выборок дерева — рассмотреть `closure table` или `materialized path`.

## 2.3. Топ-5 покупаемых товаров за последний месяц

- Базовый запрос: `./db/tasks/get_top_five.sql` — формирует «Наименование товара, Категория 1-го уровня, Количество штук» за последние 30 дней.

### 2.3.1. Упрощение через денормализацию

Добавить корневую категорию прямо в `items` для избавления от нескольких JOIN-ов при репортинге:

```sql
ALTER TABLE items
ADD COLUMN root_category_id UUID;

ALTER TABLE items
ADD CONSTRAINT fk_items_root_category
FOREIGN KEY (root_category_id)
REFERENCES categories(id);
```

Тогда представление упрощается:

```sql
CREATE VIEW top_5_best_selling_items AS
SELECT 
    i.name AS item_name,
    c.name AS first_level_category_name,
    SUM(oi.quantity) AS total_sold_quantity
FROM order_items oi
JOIN orders o ON oi.order_id = o.id
JOIN items i ON oi.item_id = i.id
JOIN categories c ON i.root_category_id = c.id
WHERE o.order_date >= NOW() - INTERVAL '1 month'
GROUP BY i.name, c.name
ORDER BY total_sold_quantity DESC
LIMIT 5;
```

### 2.3.2. Оптимизации под рост данных

Проблемы:
- Фильтрация по дате сканирует большие объёмы.
- Много JOIN-ов через `item_categories` и `categories`.
- Обычный VIEW пересчитывается каждый раз.

Решения:
- Партиционирование `orders` (и при необходимости `order_items`) по дате/месяцу.
- Денормализация корневой категории в `items` (см. выше) или кэширование связей в отдельной таблице.
- Использование материализованного представления:

```sql
CREATE MATERIALIZED VIEW top_5_best_selling_items_mv AS
SELECT 
    i.name AS item_name,
    c.name AS first_level_category_name,
    SUM(oi.quantity) AS total_sold_quantity
FROM order_items oi
JOIN orders o ON oi.order_id = o.id
JOIN items i ON oi.item_id = i.id
JOIN categories c ON i.root_category_id = c.id
WHERE o.order_date >= NOW() - INTERVAL '1 month'
GROUP BY i.name, c.name
ORDER BY total_sold_quantity DESC
LIMIT 5;

-- план обновления (по расписанию/триггеру):
-- REFRESH MATERIALIZED VIEW CONCURRENTLY top_5_best_selling_items_mv;
```

Индексы для MV: `CREATE INDEX ON top_5_best_selling_items_mv (total_sold_quantity DESC);`

Итог:
- Схема: добавить `root_category_id` в `items`, партиционировать `orders`/`order_items` по дате.
- Запрос: материализованные представления + план обновления.
