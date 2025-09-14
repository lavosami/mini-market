-- Создание таблицы Заказы покупателей
CREATE TABLE IF NOT EXISTS orders (
  id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  client_id UUID,
  order_date TIMESTAMP NOT NULL,
  FOREIGN KEY (client_id) REFERENCES clients(id)
);