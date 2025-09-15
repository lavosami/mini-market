from fastapi import APIRouter, Depends, HTTPException, status
from sqlalchemy.ext.asyncio import AsyncSession
from sqlalchemy import select, and_

from app.schemas.models import Item, OrderItem
from app.schemas.requests import AddItemToOrderRequest
from app.core.database import get_db_session

router = APIRouter()


@router.post("/add-item-to-order")
async def add_item_to_order(
    request_data: AddItemToOrderRequest, session: AsyncSession = Depends(get_db_session)
):
    """
    Добавляет товар в заказ или обновляет его количество, если он уже есть в заказе.
    """
    quantity_to_add = request_data.quantity

    if quantity_to_add <= 0:
        raise HTTPException(
            status_code=status.HTTP_400_BAD_REQUEST,
            detail="Количество должно быть положительным.",
        )

    # Начать транзакцию
    async with session.begin():
        # Получить товар и заблокировать строку для предотвращения гонок
        result = await session.execute(
            select(Item).where(Item.id == request_data.item_id).with_for_update()
        )
        item = result.scalars().first()

        if not item:
            raise HTTPException(
                status_code=status.HTTP_404_NOT_FOUND, detail="Товар не найден."
            )

        # Проверить остатки на складе
        if item.quantity < quantity_to_add:
            raise HTTPException(
                status_code=status.HTTP_400_BAD_REQUEST,
                detail="Недостаточно товаров на складе.",
            )

        # Проверить наличие позиции товара в заказе
        order_item_query = select(OrderItem).where(
            and_(
                OrderItem.order_id == request_data.order_id,
                OrderItem.item_id == request_data.item_id,
            )
        )
        existing_order_item = (
            (await session.execute(order_item_query)).scalars().first()
        )

        if existing_order_item:
            # Обновить количество, если товар уже есть в заказе
            existing_order_item.quantity += quantity_to_add
        else:
            # Создать новую позицию товара в заказе
            new_order_item = OrderItem(
                order_id=request_data.order_id,
                item_id=request_data.item_id,
                quantity=quantity_to_add,
                price_per_item=item.price,
            )
            session.add(new_order_item)

        # Уменьшить остаток на складе
        item.quantity -= quantity_to_add

    return {"message": "Товар успешно добавлен/обновлён в заказе."}
