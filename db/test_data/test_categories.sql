-- Заполнение таблицы 'categories'
INSERT INTO categories (name) VALUES
('Электроника'),
('Аксессуары');

INSERT INTO categories (name, parent_id) VALUES
('Компьютеры', (SELECT id FROM categories WHERE name = 'Электроника')),
('Мобильные устройства', (SELECT id FROM categories WHERE name = 'Электроника'));

INSERT INTO categories (name, parent_id) VALUES
('Комплектующие', (SELECT id FROM categories WHERE name = 'Компьютеры')),
('Ноутбуки', (SELECT id FROM categories WHERE name = 'Компьютеры')),
('Смартфоны', (SELECT id FROM categories WHERE name = 'Мобильные устройства'));