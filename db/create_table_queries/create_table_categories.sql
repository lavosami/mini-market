-- создание таблицы Каталог номенклатуры/Дерево категорий
CREATE TABLE IF NOT EXISTS categories (
  id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  name VARCHAR(255) NOT NULL,
  parent_id UUID,
  FOREIGN KEY (parent_id) REFERENCES categories(id)
);