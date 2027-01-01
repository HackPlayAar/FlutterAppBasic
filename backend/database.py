import re
import sqlite3
from contextlib import asynccontextmanager, closing
from datetime import date, datetime, timezone
from pathlib import Path
from uuid import NAMESPACE_URL, uuid5

from fastapi import FastAPI

DB_PATH = Path(__file__).with_name("offers.db")


def open_db() -> sqlite3.Connection:
    db = sqlite3.connect(DB_PATH, timeout=15)
    db.row_factory = sqlite3.Row
    return db


def make_key(value: str) -> str:
    return str(uuid5(NAMESPACE_URL, value))


@asynccontextmanager
async def lifespan(app: FastAPI):
    with closing(open_db()) as db, db:
        db.execute("""
            CREATE TABLE IF NOT EXISTS offers (
                id INTEGER PRIMARY KEY,
                title TEXT NOT NULL,
                brand TEXT NOT NULL,
                category TEXT NOT NULL,
                description TEXT NOT NULL,
                offer_key TEXT,
                expires_on TEXT
            )
        """)

        db.execute("""
            CREATE TABLE IF NOT EXISTS demo_offer_days (
                day TEXT PRIMARY KEY
            )
        """)

        # Add new columns to an existing database.
        columns = {
            row["name"]
            for row in db.execute("PRAGMA table_info(offers)")
        }

        if "offer_key" not in columns:
            db.execute(
                "ALTER TABLE offers ADD COLUMN offer_key TEXT"
            )

        if "expires_on" not in columns:
            db.execute(
                "ALTER TABLE offers ADD COLUMN expires_on TEXT"
            )

        # Give existing offers stable identifiers.
        rows = db.execute("""
            SELECT * FROM offers
            WHERE offer_key IS NULL
        """).fetchall()

        for row in rows:
            key = make_key(
                f"myapp-legacy:{row['id']}:"
                f"{row['brand']}:{row['title']}:"
                f"{row['description']}"
            )

            expires_on = None

            # Old demo offers contain their creation date.
            match = re.search(
                r"Sample offer for (\\d{4}-\\d{2}-\\d{2})",
                row["description"]
            )

            if match:
                try:
                    expires_on = date.fromisoformat(
                        match.group(1)
                    ).isoformat()
                except ValueError:
                    pass

            db.execute("""
                UPDATE offers
                SET offer_key = ?,
                    expires_on = COALESCE(expires_on, ?)
                WHERE id = ?
            """, (key, expires_on, row["id"]))

        db.execute("""
            CREATE UNIQUE INDEX IF NOT EXISTS
            offers_key_index ON offers (offer_key)
        """)

    yield


def utc_today() -> date:
    return datetime.now(timezone.utc).date()


def add_daily_demo_offers(db: sqlite3.Connection):
    today = utc_today()
    day = today.isoformat()

    inserted = db.execute("""
        INSERT OR IGNORE INTO demo_offer_days (day)
        VALUES (?)
    """, (day,))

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

    for brand, category, item in brands:
        key = make_key(
            f"myapp-demo:{day}:{brand}"
        )

        db.execute("""
            INSERT OR IGNORE INTO offers (
                title,
                brand,
                category,
                description,
                offer_key,
                expires_on
            )
            VALUES (?, ?, ?, ?, ?, ?)
        """, (
            f"{discount}% off selected {item}",
            brand,
            category,
            f"Demo offer for {day}. "
            "This is a sample discount for testing.",
            key,
            day
        ))