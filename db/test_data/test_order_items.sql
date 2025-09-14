-- Заполнение таблицы 'order_items'
INSERT INTO order_items (order_id, item_id, quantity, price_per_item) VALUES
((SELECT id FROM orders WHERE client_id = (SELECT id FROM clients WHERE name = 'Иван Иванов') AND order_date = '2025-08-10 10:00:00'), (SELECT id FROM items WHERE name = 'Ноутбук Lenovo IdeaPad'), 1, 45000.00),
((SELECT id FROM orders WHERE client_id = (SELECT id FROM clients WHERE name = 'Петр Петров') AND order_date = '2025-09-01 12:30:00'), (SELECT id FROM items WHERE name = 'Монитор LG 27"'), 2, 25000.00),
((SELECT id FROM orders WHERE client_id = (SELECT id FROM clients WHERE name = 'Иван Иванов') AND order_date = '2025-09-05 14:45:00'), (SELECT id FROM items WHERE name = 'Смартфон Xiaomi Redmi'), 1, 15000.00),
((SELECT id FROM orders WHERE client_id = (SELECT id FROM clients WHERE name = 'Иван Иванов') AND order_date = '2025-09-05 14:45:00'), (SELECT id FROM items WHERE name = 'Беспроводная мышь Logitech'), 2, 1500.00),
((SELECT id FROM orders WHERE client_id = (SELECT id FROM clients WHERE name = 'Мария Сидорова') AND order_date = '2025-09-12 11:15:00'), (SELECT id FROM items WHERE name = 'Ноутбук Lenovo IdeaPad'), 1, 45000.00),
((SELECT id FROM orders WHERE client_id = (SELECT id FROM clients WHERE name = 'Мария Сидорова') AND order_date = '2025-09-12 11:15:00'), (SELECT id FROM items WHERE name = 'Смартфон Xiaomi Redmi'), 1, 15000.00);