from datetime import date
from pydantic import BaseModel

class Offer(BaseModel):
    id: int
    offer_key: str
    title: str
    brand: str
    category: str
    description: str
    expires_on: date | None = None