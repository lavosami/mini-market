# mini-market

# Первый запуск

1. Запустить скрипт `./scripts/runserver.sh`
2. Запустить скрипт `./scripts/create_tables.sh`
3. Запустить скрипт `./scripts/fill_tables.sh`

# Пример использования API

```bash
curl -X POST http://localhost:8000/api/add-item-to-order \
  -H "Content-Type: application/json" \
  -d '{
        "order_id": "7b82fb68-e264-414b-a2c2-0ada69887f6b",
        "item_id": "18fc8c85-4d83-4f82-abf1-04c2c6cb6a88",
        "quantity": 3
      }'
```

# Документация

## Документация по заданиям

Директория `docs/`
1. `first_task/`. Здесь же находится ERD-диаграмма
2. `second_task/`
3. `third_task/`

## Документация API

`http://<host>/docs`