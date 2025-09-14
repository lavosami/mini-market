-- 2.2. Найти количество дочерних элементов первого уровня вложенности для категорий номенклатуры
SELECT parent.name AS parent_category,
  COUNT(child.id) AS child_count
FROM categories AS parent
  LEFT JOIN categories AS child ON parent.id = child.parent_id
GROUP BY parent.name;