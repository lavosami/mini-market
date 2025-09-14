# 2. Написать следующие SQL запросы:
   
## 2.1. Получение информации о сумме товаров заказанных под каждого клиента (Наименование клиента, сумма)

Запрос реализован в файле `./db/tasks/get_order_sum_by_client.sql`

## 2.2. Найти количество дочерних элементов первого уровня вложенности для категорий номенклатуры.

Запрос реализован в файле `./db/tasks/get_first_leafs.sql`

## 2.3.

### 2.3.1. Написать текст запроса для отчета (view) «Топ-5 самых покупаемых товаров за последний месяц» (по количеству штук в заказах). В отчете должны быть: Наименование товара, Категория 1-го уровня, Общее количество проданных штук.

Запрос реализован в файле `./db/tasks/get_top_five.sql`

### 2.3.2. Проанализировать написанный в п. 2.3.1 запрос и структуру БД. Предложить варианты оптимизации этого запроса и общей схемы данных для повышения производительности системы в условиях роста данных (тысячи заказов в день).

#### Проблемы при росте данных:

1. Фильтрация по дате: при большом количестве заказов PostgreSQL будет вынужден каждый раз пересматривать сотни тысяч строк

2. Много JOINов: связь через item_categories и categories добавляет лишнюю работу, особенно если у товара несколько категорий

3. VIEW пересчитывается каждый раз с нуля, следовательно нагрузка растёт линейно с объёмом данных

#### Решение проблем:

1. Добавить партиционирование по месяцам: тогда условие `WHERE order_date >= NOW() - INTERVAL '1 month'` будет использовать последний раздел

2. Хранить идентификатор корневой категории прямо в items:

```
ALTER TABLE items
ADD COLUMN root_category_id UUID;

ALTER TABLE items
ADD CONSTRAINT fk_items_root_category
FOREIGN KEY (root_category_id)
REFERENCES categories(id);
```

Тогда запрос упростится:

```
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

3. Материализованные представления

Вместо обычного VIEW, который надо будет вычислять каждый раз заново, используем `CREATE MATERIALIZED VIEW top_5_best_selling_items_mv AS
...`

#### Итог:

1. Схема БД:
-	добавить root_category_id в items и убрать лишние JOIN-ы
-	партиционировать orders/order_items по дате
2. Запрос:
-	использовать MATERIALIZED VIEW
