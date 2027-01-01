from contextlib import closing

from fastapi import APIRouter, HTTPException

from database import (
    open_db,
    add_daily_demo_offers,
    utc_today,
)

from schemas import Offer

router = APIRouter()


@router.get("/offers", response_model=list[Offer])
def list_offers(category: str | None = None):
    today = utc_today().isoformat()

    with closing(open_db()) as db, db:
        add_daily_demo_offers(db)

        query = """
            SELECT * FROM offers
            WHERE (
                expires_on IS NULL
                OR expires_on >= ?
            )
        """

        params = [today]

        if category:
            query += """
                AND category = ? COLLATE NOCASE
            """
            params.append(category.strip())

        query += " ORDER BY id DESC"

        rows = db.execute(
            query, params
        ).fetchall()

    return [dict(row) for row in rows]


@router.get(
    "/offers/{offer_id}",
    response_model=Offer
)
def get_offer(offer_id: int):
    today = utc_today().isoformat()

    with closing(open_db()) as db:
        row = db.execute("""
            SELECT * FROM offers
            WHERE id = ?
            AND (
                expires_on IS NULL
                OR expires_on >= ?
            )
        """, (offer_id, today)).fetchone()

    if row is None:
        raise HTTPException(
            status_code=404,
            detail="Offer not found or expired"
        )

    return dict(row)