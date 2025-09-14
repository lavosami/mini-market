-- создание таблицы item_category для many-to-many связи товаров и категорий
CREATE TABLE IF NOT EXISTS item_categories (
  item_id UUID,
  category_id UUID,
  PRIMARY KEY (item_id, category_id),
  FOREIGN KEY (item_id) REFERENCES items(id),
  FOREIGN KEY (category_id) REFERENCES categories(id)
);