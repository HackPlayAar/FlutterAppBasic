import os
from contextlib import closing

from fastapi import APIRouter, HTTPException

from database import add_daily_demo_offers, open_db
from schemas import Offer, OfferCreate

router = APIRouter()


@router.get("/offers", response_model=list[Offer])
def list_offers(category: str | None = None):
    with closing(open_db()) as db, db:
        add_daily_demo_offers(db)
        if category is None:
            rows = db.execute("SELECT * FROM offers ORDER BY id DESC").fetchall()
        else:
            rows = db.execute(
                """
                SELECT * FROM offers
                WHERE category = ? COLLATE NOCASE
                ORDER BY id DESC
                """,
                (category,),
            ).fetchall()

    return [dict(row) for row in rows]


@router.get("/offers/{offer_id}", response_model=Offer)
def get_offer(offer_id: int):
    with closing(open_db()) as db:
        row = db.execute(
            "SELECT * FROM offers WHERE id = ?", (offer_id,)
        ).fetchone()

    if row is None:
        raise HTTPException(status_code=404, detail="Offer not found")

    return dict(row)


@router.post("/offers", response_model=Offer, status_code=201)
def create_offer(offer: OfferCreate):
    if os.getenv("ALLOW_OFFER_WRITES") != "true":
        raise HTTPException(status_code=403, detail="Manual offer creation is disabled")
    with closing(open_db()) as db, db:
        result = db.execute(
            """
            INSERT INTO offers (title, brand, category, description)
            VALUES (?, ?, ?, ?)
            """,
            (offer.title, offer.brand, offer.category, offer.description),
        )
        return {"id": result.lastrowid, **offer.model_dump()}
