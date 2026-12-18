# Крестики-нолики (учебный DevOps-проект)

Веб-игра на FastAPI. Человек играет за X, компьютер за O (minimax на «сложном» уровне, случайные ходы на «лёгком»).

Сервер **не хранит состояние**: браузер присылает доску целиком. Поэтому приложение можно запускать в Kubernetes в нескольких репликах без общей базы.

## Запуск локально

```powershell
python -m venv .venv
.venv\Scripts\Activate.ps1
pip install -r requirements-dev.txt
uvicorn app.main:app --reload
```

Открыть http://localhost:8000. Документация API: http://localhost:8000/docs

## Тесты и линтер

```powershell
pytest
ruff check .
```

## Эндпоинты

| Метод | Путь | Назначение |
|---|---|---|
| GET | `/` | страница игры |
| POST | `/api/move` | ход игрока + ответ компьютера |
| GET | `/healthz` | health check для Kubernetes |
| GET | `/version` | версия из переменной `APP_VERSION` (её будет ставить CI/CD) |

Пример запроса:

```json
POST /api/move
{"board": ["", "", "", "", "", "", "", "", ""], "position": 4, "difficulty": "hard"}
```
