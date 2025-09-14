-- 2.3.1. Написать текст запроса для отчета (view)
-- «Топ-5 самых покупаемых товаров за последний месяц» (по количеству штук в заказах).
-- В отчете должны быть:
--  Наименование товара,
--  Категория 1-го уровня
--  Общее количество проданных штук
CREATE VIEW top_5_best_selling_items AS
SELECT i.name AS item_name,
  c.name AS first_level_category_name,
  SUM(oi.quantity) AS total_sold_quantity
FROM order_items oi
  JOIN orders o ON oi.order_id = o.id
  JOIN items i ON oi.item_id = i.id
  JOIN item_categories ic ON i.id = ic.item_id
  JOIN categories c ON ic.category_id = c.id
WHERE o.order_date >= NOW() - INTERVAL '1 month'
  AND c.parent_id IS NULL
GROUP BY i.name,
  c.name
ORDER BY total_sold_quantity DESC
LIMIT 5;