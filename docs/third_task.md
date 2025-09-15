## Документация API

### Базовый URL

- Локально: `http://localhost:8000`
- В Docker Compose: порт проброшен на `8000`

### Быстрый старт

- Swagger UI: `http://localhost:8000/docs`
- OpenAPI JSON: `http://localhost:8000/openapi.json`

### Аутентификация

- На текущем этапе аутентификация не используется.

## Эндпоинты

### GET `/`

- **Назначение**: Health-check/приветствие сервиса
- **Ответ 200**:
```json
{ "message": "Добро пожаловать в API!" }
```

### POST `/api/add-item-to-order`

- **Назначение**: Добавляет товар в заказ или обновляет его количество, если он уже есть в заказе. Операция выполняется транзакционно с блокировкой строки товара для предотвращения гонок.

#### Тело запроса

```json
{
  "order_id": "UUID",
  "item_id": "UUID",
  "quantity": 1
}
```

- **Поля**:
  - `order_id` (UUID) — идентификатор заказа
  - `item_id` (UUID) — идентификатор товара
  - `quantity` (int) — количество для добавления, должно быть > 0

#### Ответы

- **200 OK**:
```json
{ "message": "Товар успешно добавлен/обновлён в заказе." }
```

- **400 Bad Request**:
  - `{"detail": "Количество должно быть положительным."}` — при `quantity <= 0`
  - `{"detail": "Недостаточно товаров на складе."}` — если не хватает остатков

- **404 Not Found**:
  - `{"detail": "Товар не найден."}` — если товар отсутствует в БД

#### Пример запроса (cURL)

```bash
curl -X POST "http://localhost:8000/api/add-item-to-order" \
  -H "Content-Type: application/json" \
  -d '{
    "order_id": "7b82fb68-e264-414b-a2c2-0ada69887f6b",
    "item_id": "18fc8c85-4d83-4f82-abf1-04c2c6cb6a88",
    "quantity": 3
  }'
```

## Схемы данных

### Запрос AddItemToOrderRequest

Источник: `app/schemas/requests.py`

```python
class AddItemToOrderRequest(BaseModel):
    order_id: UUID
    item_id: UUID
    quantity: int
```

### Основные модели

Источник: `app/schemas/models.py`. Ключевые таблицы:
- `items(id, name, quantity, price)`
- `orders(id, client_id, order_date)`
- `order_items(order_id, item_id, quantity, price_per_item)` — составной PK `(order_id, item_id)`

## Развёртывание и окружение

### В Docker Compose

1) Запуск:
```bash
docker-compose up --build
```

2) Переменная окружения для приложения:
- `DATABASE_URL=postgresql+asyncpg://user:password@db:5432/database`

### Локально (без Docker)

1) Установить зависимости:
```bash
pip install -r requirements.txt
```

2) Указать переменные окружения и запустить:
```bash
export DATABASE_URL="postgresql+asyncpg://user:password@localhost:5432/database"
export DEBUG_SQL=1  # опционально, подробный вывод SQL
uvicorn app.main:app --reload
```

## Примечания по конкурентности

- При добавлении товара используется `SELECT ... FOR UPDATE` для блокировки строки товара, что предотвращает одновременное списание сверх остатка при конкурентных запросах.

## Тестирование

- Рекомендуется сначала создать таблицы и заполнить тестовыми данными из каталога `db/`.
- Быстрый тест: выполнить CURL-запрос к `/api/add-item-to-order` и убедиться, что количество товара уменьшается, а позиция в `order_items` создаётся или обновляется.
