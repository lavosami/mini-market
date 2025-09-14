-- Заполнение таблицы 'item_categories'
INSERT INTO item_categories (item_id, category_id) VALUES
((SELECT id FROM items WHERE name = 'Ноутбук Lenovo IdeaPad'), (SELECT id FROM categories WHERE name = 'Ноутбуки')),
((SELECT id FROM items WHERE name = 'Ноутбук Lenovo IdeaPad'), (SELECT id FROM categories WHERE name = 'Компьютеры')),
((SELECT id FROM items WHERE name = 'Смартфон Xiaomi Redmi'), (SELECT id FROM categories WHERE name = 'Смартфоны')),
((SELECT id FROM items WHERE name = 'Смартфон Xiaomi Redmi'), (SELECT id FROM categories WHERE name = 'Мобильные устройства')),
((SELECT id FROM items WHERE name = 'Монитор LG 27"'), (SELECT id FROM categories WHERE name = 'Комплектующие')),
((SELECT id FROM items WHERE name = 'Беспроводная мышь Logitech'), (SELECT id FROM categories WHERE name = 'Аксессуары'));
