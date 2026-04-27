import os
import asyncpg

_pool: asyncpg.Pool | None = None

async def get_pool() -> asyncpg.Pool:
    global _pool
    if _pool is None:
        _pool = await asyncpg.create_pool(
            host=os.getenv("DB_HOST", "timescaledb"),
            port=int(os.getenv("DB_PORT", 5432)),
            database=os.getenv("POSTGRES_DB", "abreusmart"),
            user=os.getenv("POSTGRES_USER", "abreuuser"),
            password=os.getenv("POSTGRES_PASSWORD", "abreupass"),
            min_size=2,
            max_size=10,
        )
    return _pool

async def close_pool():
    global _pool
    if _pool:
        await _pool.close()
        _pool = None
