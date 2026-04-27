from fastapi import APIRouter
from db import get_pool

router = APIRouter()

@router.get("/alerts")
async def get_alerts(limit: int = 50):
    pool = await get_pool()
    async with pool.acquire() as conn:
        rows = await conn.fetch(
            """
            SELECT id, time, title, message, level, is_read
            FROM alerts
            ORDER BY time DESC
            LIMIT $1
            """,
            limit,
        )
    return [
        {
            "id":        str(row["id"]),
            "timestamp": row["time"].isoformat(),
            "title":     row["title"],
            "message":   row["message"] or "",
            "level":     row["level"],
            "is_read":   row["is_read"],
        }
        for row in rows
    ]

@router.patch("/alerts/{alert_id}/read")
async def mark_read(alert_id: int):
    pool = await get_pool()
    async with pool.acquire() as conn:
        await conn.execute(
            "UPDATE alerts SET is_read=TRUE WHERE id=$1", alert_id
        )
    return {"ok": True}

@router.delete("/alerts")
async def clear_alerts():
    pool = await get_pool()
    async with pool.acquire() as conn:
        await conn.execute("DELETE FROM alerts WHERE is_read=TRUE")
    return {"ok": True}
