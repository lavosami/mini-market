from fastapi import APIRouter, Depends, HTTPException, status
from sqlalchemy.ext.asyncio import AsyncSession
from sqlalchemy import select, and_

from app.schemas.models import Item, OrderItem
from app.schemas.requests import AddItemToOrderRequest
from app.core.database import get_db_session

router = APIRouter()


@router.post("/add_item_to_order")
async def add_item_to_order(
    request_data: AddItemToOrderRequest, session: AsyncSession = Depends(get_db_session)
):
    """
    Adds a product to an order or updates its quantity if it already exists.
    """
    quantity_to_add = request_data.quantity

    if quantity_to_add <= 0:
        raise HTTPException(
            status_code=status.HTTP_400_BAD_REQUEST, detail="Quantity must be positive."
        )

    # Start a transaction
    async with session.begin():
        # Get item and lock the row to prevent race conditions
        result = await session.execute(
            select(Item).where(Item.id == request_data.item_id).with_for_update()
        )
        item = result.scalars().first()

        if not item:
            raise HTTPException(
                status_code=status.HTTP_404_NOT_FOUND, detail="Item not found."
            )

        # Check stock
        if item.quantity < quantity_to_add:
            raise HTTPException(
                status_code=status.HTTP_400_BAD_REQUEST,
                detail="Not enough items in stock.",
            )

        # Check for existing order item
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
            # Update quantity if the item already exists in the order
            existing_order_item.quantity += quantity_to_add
        else:
            # Create a new order item entry
            new_order_item = OrderItem(
                order_id=request_data.order_id,
                item_id=request_data.item_id,
                quantity=quantity_to_add,
                price_per_item=item.price,
            )
            session.add(new_order_item)

        # Decrease inventory quantity
        item.quantity -= quantity_to_add

    return {"message": "Product successfully added/updated in order."}
