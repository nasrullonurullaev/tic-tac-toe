from fastapi.testclient import TestClient

from app.main import app

client = TestClient(app)


def test_healthz():
    r = client.get("/healthz")
    assert r.status_code == 200
    assert r.json() == {"status": "ok"}


def test_version():
    assert "version" in client.get("/version").json()


def test_index_page():
    r = client.get("/")
    assert r.status_code == 200
    assert "Крестики-нолики" in r.text


def test_move():
    r = client.post("/api/move", json={"board": [""] * 9, "position": 4})
    assert r.status_code == 200
    data = r.json()
    assert data["board"][4] == "X"
    assert data["status"] == "in_progress"
    assert data["board"][data["ai_move"]] == "O"


def test_move_occupied_cell_returns_400():
    board = ["X", "O"] + [""] * 7
    r = client.post("/api/move", json={"board": board, "position": 0})
    assert r.status_code == 400


def test_move_validation_error():
    r = client.post("/api/move", json={"board": [""] * 9, "position": 42})
    assert r.status_code == 422
