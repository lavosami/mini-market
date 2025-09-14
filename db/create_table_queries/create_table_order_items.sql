-- создание таблицы 'order_items' для хранения деталей заказа (возможность делать заказ из разного набора товаров)
CREATE TABLE IF NOT EXISTS order_items (
  order_id UUID,
  item_id UUID,
  quantity INT NOT NULL,
  price_per_item DECIMAL(10, 2) NOT NULL,
  PRIMARY KEY (order_id, item_id),
  FOREIGN KEY (order_id) REFERENCES orders(id),
  FOREIGN KEY (item_id) REFERENCES items(id)
);