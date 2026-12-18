"""HTTP API для игры. Запуск: uvicorn app.main:app --reload"""

import os
from pathlib import Path
from typing import Literal, Optional

from fastapi import FastAPI, HTTPException
from fastapi.responses import FileResponse
from fastapi.staticfiles import StaticFiles
from pydantic import BaseModel, Field

from app.game import InvalidMove, play_turn

# Версию будет подставлять CI/CD (например, git SHA) через переменную окружения.
APP_VERSION = os.getenv("APP_VERSION", "dev")
STATIC_DIR = Path(__file__).parent / "static"

app = FastAPI(title="Tic-Tac-Toe", version=APP_VERSION)
app.mount("/static", StaticFiles(directory=STATIC_DIR), name="static")


class MoveRequest(BaseModel):
    board: list[str] = Field(min_length=9, max_length=9)
    position: int = Field(ge=0, le=8)
    difficulty: Literal["easy", "hard"] = "hard"


class MoveResponse(BaseModel):
    board: list[str]
    status: Literal["in_progress", "x_won", "o_won", "draw"]
    ai_move: Optional[int]


@app.get("/", include_in_schema=False)
def index():
    return FileResponse(STATIC_DIR / "index.html")


@app.post("/api/move", response_model=MoveResponse)
def move(req: MoveRequest):
    try:
        return play_turn(req.board, req.position, req.difficulty)
    except InvalidMove as e:
        raise HTTPException(status_code=400, detail=str(e))


# Для Kubernetes liveness/readiness probes.
@app.get("/healthz")
def healthz():
    return {"status": "ok"}


@app.get("/version")
def version():
    return {"version": APP_VERSION}
