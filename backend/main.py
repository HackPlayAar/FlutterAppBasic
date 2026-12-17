import os
import sqlite3
from contextlib import asynccontextmanager, closing
from pathlib import Path

from fastapi import FastAPI, HTTPException
from pydantic import BaseModel, Field
from datetime import date

DB_PATH = Path(__file__).with_name("offers.db")


def open_db() -> sqlite3.Connection:
    connection = sqlite3.connect(DB_PATH)
    connection.row_factory = sqlite3.Row
    return connection


@asynccontextmanager
async def lifespan(app: FastAPI):
    with closing(open_db()) as db, db:
        db.execute("""
            CREATE TABLE IF NOT EXISTS offers (
                id INTEGER PRIMARY KEY,
                title TEXT NOT NULL,
                brand TEXT NOT NULL,
                category TEXT NOT NULL,
                description TEXT NOT NULL
            )
        """)
        db.execute("""
            CREATE TABLE IF NOT EXISTS demo_offer_days (
                day TEXT PRIMARY KEY
            )
        """)
    yield

def add_daily_demo_offers(db: sqlite3.Connection) -> None:
    today = date.today()
    inserted = db.execute(
        "INSERT OR IGNORE INTO demo_offer_days (day) VALUES (?)",
        (today.isoformat(),),
    )

    if inserted.rowcount == 0:
        return

    brands = [
        ("Subway", "Food", "subs"),
        ("McDonald's", "Food", "meals"),
        ("Swiggy", "Food", "food orders"),
        ("Zomato", "Food", "food orders"),
        ("Grab", "Transport", "rides"),
        ("Uber", "Transport", "rides"),
    ]
    discount = (10, 15, 20, 25)[today.toordinal() % 4]

    db.executemany(
        """
        INSERT INTO offers (title, brand, category, description)
        VALUES (?, ?, ?, ?)
        """,
        [
            (
                f"{discount}% off selected {item}",
                brand,
                category,
                f"Sample offer for {today.isoformat()}. Demo only.",
            )
            for brand, category, item, in brands
        ],
    )

app = FastAPI(title="MyApp Offers API", lifespan=lifespan)


class OfferCreate(BaseModel):
    title: str = Field(min_length=1, max_length=120)
    brand: str = Field(min_length=1, max_length=80)
    category: str = Field(min_length=1, max_length=80)
    description: str = Field(min_length=1, max_length=1000)


class Offer(OfferCreate):
    id: int


@app.get("/health")
def health():
    return {"status": "ok"}


@app.get("/offers", response_model=list[Offer])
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


@app.get("/offers/{offer_id}", response_model=Offer)
def get_offer(offer_id: int):
    with closing(open_db()) as db:
        row = db.execute(
            "SELECT * FROM offers WHERE id = ?", (offer_id,)
        ).fetchone()

    if row is None:
        raise HTTPException(status_code=404, detail="Offer not found")

    return dict(row)


@app.post("/offers", response_model=Offer, status_code=201)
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
