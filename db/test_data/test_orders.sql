-- Заполнение таблицы 'orders'
INSERT INTO orders (client_id, order_date) VALUES
((SELECT id FROM clients WHERE name = 'Иван Иванов'), '2025-08-10 10:00:00'),
((SELECT id FROM clients WHERE name = 'Петр Петров'), '2025-09-01 12:30:00'),
((SELECT id FROM clients WHERE name = 'Иван Иванов'), '2025-09-05 14:45:00'),
((SELECT id FROM clients WHERE name = 'Мария Сидорова'), '2025-09-12 11:15:00');