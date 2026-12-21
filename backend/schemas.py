from pydantic import BaseModel, Field


class OfferCreate(BaseModel):
    title: str = Field(min_length=1, max_length=120)
    brand: str = Field(min_length=1, max_length=80)
    category: str = Field(min_length=1, max_length=80)
    description: str = Field(min_length=1, max_length=1000)


class Offer(OfferCreate):
    id: int
