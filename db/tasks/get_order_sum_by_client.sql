-- 2.1. Получение информации о сумме товаров заказанных под каждого клиента (Наименование клиента, сумма)
SELECT c.name AS client_name,
  SUM(oi.quantity * oi.price_per_item) AS total_amount
FROM clients c
  JOIN orders o ON c.id = o.client_id
  JOIN order_items oi ON o.id = oi.order_id
GROUP BY c.name;