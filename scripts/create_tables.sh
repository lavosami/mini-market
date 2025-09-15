docker exec -i postgres_db psql -U user -d database < db/create_table_queries/create_table_categories.sql
docker exec -i postgres_db psql -U user -d database < db/create_table_queries/create_table_clients.sql
docker exec -i postgres_db psql -U user -d database < db/create_table_queries/create_table_items.sql
docker exec -i postgres_db psql -U user -d database < db/create_table_queries/create_table_orders.sql
docker exec -i postgres_db psql -U user -d database < db/create_table_queries/create_table_order_items.sql
docker exec -i postgres_db psql -U user -d database < db/create_table_queries/create_table_item_categories.sql
docker exec -i postgres_db psql -U user -d database < db/create_table_queries/create_idx.sql
