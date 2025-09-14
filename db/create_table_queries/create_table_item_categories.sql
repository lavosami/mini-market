-- создание таблицы item_category для many-to-many связи товаров и категорий
CREATE TABLE item_categories (
  item_id INT,
  category_id INT,
  PRIMARY KEY (item_id, category_id),
  FOREIGN KEY (item_id) REFERENCES items(id),
  FOREIGN KEY (category_id) REFERENCES categories(id)
);