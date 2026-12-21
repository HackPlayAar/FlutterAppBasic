import sqlite3
from contextlib import asynccontextmanager, closing
from datetime import date
from pathlib import Path

from fastapi import FastAPI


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
            for brand, category, item in brands
        ],
    )
