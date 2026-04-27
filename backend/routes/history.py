from fastapi import APIRouter, Query
from db import get_pool

router = APIRouter()

@router.get("/history")
async def get_history(hours: int = Query(default=24, ge=1, le=168)):
    pool = await get_pool()
    async with pool.acquire() as conn:
        rows = await conn.fetch(
            """
            SELECT
                time_bucket('15 minutes', time) AS time,
                AVG(temperature)  AS temperature,
                AVG(water_level)  AS water_level
            FROM measurements
            WHERE time > NOW() - ($1 * INTERVAL '1 hour')
            GROUP BY 1
            ORDER BY 1 ASC
            """,
            hours,
        )
    return [
        {
            "time":        row["time"].isoformat(),
            "temperature": round(row["temperature"] or 0, 2),
            "water_level": round(row["water_level"]  or 0, 2),
        }
        for row in rows
    ]

@router.get("/latest")
async def get_latest():
    pool = await get_pool()
    async with pool.acquire() as conn:
        row = await conn.fetchrow(
            """
            SELECT time, temperature, water_level
            FROM measurements
            ORDER BY time DESC
            LIMIT 1
            """
        )
    if not row:
        return {"temperature": None, "water_level": None}
    return {
        "time":        row["time"].isoformat(),
        "temperature": row["temperature"],
        "water_level": row["water_level"],
    }
