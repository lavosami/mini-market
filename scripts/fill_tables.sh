docker exec -i postgres_db psql -U user -d database < db/test_data/test_clients.sql
docker exec -i postgres_db psql -U user -d database < db/test_data/test_items.sql
docker exec -i postgres_db psql -U user -d database < db/test_data/test_orders.sql
docker exec -i postgres_db psql -U user -d database < db/test_data/test_order_items.sql
docker exec -i postgres_db psql -U user -d database < db/test_data/test_categories.sql
docker exec -i postgres_db psql -U user -d database < db/test_data/test_item_categories.sql