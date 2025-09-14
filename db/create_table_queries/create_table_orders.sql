-- Создание таблицы Заказы покупателей
CREATE TABLE orders (
  id INT PRIMARY KEY,
  client_id INT,
  order_date DATETIME NOT NULL,
  FOREIGN KEY (client_id) REFERENCES clients(id)
);