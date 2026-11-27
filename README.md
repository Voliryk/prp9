# ПЗ 9. Система логіну/реєстрації з JWT

Практична робота з дисципліни «Прикладне програмування» (КН 3/2).
To-do API на Express з реєстрацією, логіном та захистом маршрутів через JWT.
Паролі хешуються bcrypt, дані зберігаються в MongoDB (Atlas), кожен користувач
бачить лише власні завдання.

## Структура

```
models/User.js        # користувач, хешування пароля (bcrypt, pre-save hook)
models/Task.js        # завдання з прив'язкою до userId
middleware/auth.js    # перевірка JWT (Bearer), 401/403
routes/auth.js        # POST /api/auth/register, POST /api/auth/login
routes/tasks.js       # захищені CRUD /api/tasks (лише свої завдання)
server.js             # складання застосунку
test_api.sh           # перевірка сценаріїв через curl
```

## Запуск

```bash
npm install
cp .env.example .env   # DB_URI та JWT_SECRET
node server.js
bash test_api.sh       # перевірка register/login/401/403/ізоляції даних
```

## Маршрути

| Метод | Маршрут | Доступ | Призначення |
|-------|---------|--------|-------------|
| POST | `/api/auth/register` | відкритий | реєстрація, повертає JWT |
| POST | `/api/auth/login` | відкритий | вхід, повертає JWT |
| GET/POST/PUT/DELETE | `/api/tasks` | **JWT** | завдання поточного користувача |

Без токена — `401`, з недійсним токеном — `403`.
