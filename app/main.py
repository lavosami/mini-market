from fastapi import FastAPI
from app.api import endpoints

app = FastAPI()

app.include_router(endpoints.router, prefix="/api")


@app.get("/")
async def root():
    return {"message": "Добро пожаловать в API!"}
