from fastapi import FastAPI

from database import lifespan
from offers import router as offers_router

app = FastAPI(
    title="MyApp Offers API",
    lifespan=lifespan
)

app.include_router(offers_router)

@app.get("/health")
def health():
    return {"status": "ok"}