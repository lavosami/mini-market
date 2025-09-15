from pydantic import BaseModel
from uuid import UUID


class AddItemToOrderRequest(BaseModel):
    order_id: UUID
    item_id: UUID
    quantity: int
