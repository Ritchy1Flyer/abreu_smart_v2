from fastapi import APIRouter
from pydantic import BaseModel
from db import get_pool

router = APIRouter()

class ConfigPayload(BaseModel):
    temp_min:  float
    temp_max:  float
    level_min: float

@router.get("/config")
async def get_config():
    pool = await get_pool()
    async with pool.acquire() as conn:
        rows = await conn.fetch("SELECT key, value FROM config")
    return {row["key"]: float(row["value"]) for row in rows}

@router.post("/config")
async def save_config(payload: ConfigPayload):
    pool = await get_pool()
    async with pool.acquire() as conn:
        for key, value in {
            "temp_min":  payload.temp_min,
            "temp_max":  payload.temp_max,
            "level_min": payload.level_min,
        }.items():
            await conn.execute(
                """
                INSERT INTO config (key, value, updated_at)
                VALUES ($1, $2, NOW())
                ON CONFLICT (key) DO UPDATE
                  SET value=EXCLUDED.value,
                      updated_at=NOW()
                """,
                key, str(value),
            )
    return {"ok": True}
