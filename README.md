# mini-market

## Первый запуск

Вариант A: Docker Compose

```bash
docker-compose up --build
```

Переменные окружения для приложения:
- `DATABASE_URL=postgresql+asyncpg://user:password@db:5432/database` (задано в `docker-compose.yml`)

Вариант B: Локально

```bash
pip install -r requirements.txt
export DATABASE_URL="postgresql+asyncpg://user:password@localhost:5432/database"
uvicorn app.main:app --reload
```

Инициализация БД (при необходимости):
1. Запустить скрипт `./scripts/create_tables.sh`
2. Заполнить тестовыми данными `./scripts/fill_tables.sh`

Альтернатива: быстрый запуск dev
1. `./scripts/runserver.sh`

## Пример использования API

```bash
curl -X POST http://localhost:8000/api/add-item-to-order \
  -H "Content-Type: application/json" \
  -d '{
        "order_id": "7b82fb68-e264-414b-a2c2-0ada69887f6b",
        "item_id": "18fc8c85-4d83-4f82-abf1-04c2c6cb6a88",
        "quantity": 3
      }'
```

## Документация

### Документация по заданиям

Директория `docs`
1. `/first_task/` - документация к первому заданию, здесь же находится ERD-диаграмма
2. `/second_task.md` - документация ко второму заданию
3. `/third_task.md` - документация к третьему заданию

#### Документация API

Swagger UI: `http://localhost:8000/docs`
OpenAPI JSON: `http://localhost:8000/openapi.json`

## Структура проекта (основное)

```
app/
  api/endpoints.py        # эндпоинты FastAPI
  core/database.py        # конфиг и сессии БД (SQLAlchemy async)
  main.py                 # точка входа FastAPI
  schemas/models.py       # ORM-модели SQLAlchemy
  schemas/requests.py     # pydantic-схемы запросов
db/
  create_table_queries/   # DDL-скрипты
  tasks/                  # SQL-запросы для задания 2
  test_data/              # тестовые данные
scripts/                  # утилитарные скрипты запуска/инициализации
```