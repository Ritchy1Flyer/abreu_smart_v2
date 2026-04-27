import logging
from contextlib import asynccontextmanager
from fastapi import FastAPI
from fastapi.middleware.cors import CORSMiddleware

from db import get_pool, close_pool
from mqtt_listener import start_mqtt_listener
from routes.history import router as history_router
from routes.alerts  import router as alerts_router
from routes.config  import router as config_router

logging.basicConfig(
    level=logging.INFO,
    format="%(asctime)s [%(levelname)s] %(name)s: %(message)s",
)

# ── Cycle de vie ──────────────────────────────────────────────────────────

@asynccontextmanager
async def lifespan(app: FastAPI):
    # Démarrage
    await get_pool()
    mqtt_client = start_mqtt_listener()
    yield
    # Arrêt
    mqtt_client.loop_stop()
    await close_pool()

# ── Application ───────────────────────────────────────────────────────────

app = FastAPI(
    title="AbreuSmart API",
    description="API de monitoring IoT pour abreuvoirs de poulailler",
    version="2.0.0",
    lifespan=lifespan,
)

app.add_middleware(
    CORSMiddleware,
    allow_origins=["*"],
    allow_methods=["*"],
    allow_headers=["*"],
)

# ── Routes ────────────────────────────────────────────────────────────────

app.include_router(history_router, prefix="/api")
app.include_router(alerts_router,  prefix="/api")
app.include_router(config_router,  prefix="/api")

@app.get("/health")
async def health():
    return {"status": "ok", "service": "abreusmart-backend"}
