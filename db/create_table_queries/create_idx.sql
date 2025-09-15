-- индексы для оптимизации запросов
CREATE INDEX IF NOT EXISTS idx_orders_date ON orders(order_date);
CREATE INDEX IF NOT EXISTS idx_order_items_order_id ON order_items(order_id);
CREATE INDEX IF NOT EXISTS idx_order_items_item_id ON order_items(item_id);
CREATE INDEX IF NOT EXISTS idx_item_categories_item_id ON item_categories(item_id);
CREATE INDEX IF NOT EXISTS idx_item_categories_category_id ON item_categories(category_id);
CREATE INDEX IF NOT EXISTS idx_categories_parent_id ON categories(parent_id);