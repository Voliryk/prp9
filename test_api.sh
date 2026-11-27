#!/usr/bin/env bash
# test_api.sh — перевірка JWT-захисту через curl (імітація Postman)
set -e
B=http://localhost:3000/api
field() { node -e "let d='';process.stdin.on('data',c=>d+=c).on('end',()=>{try{console.log((JSON.parse(d)||{})[process.argv[1]]||'')}catch(e){}})" "$1"; }

echo "### 1. Реєстрація (POST /api/auth/register)"
REG=$(curl -s -X POST $B/auth/register -H 'Content-Type: application/json' \
  -d '{"username":"Artem","email":"artem@example.com","password":"secret123"}')
echo "$REG"
TOKEN=$(echo "$REG" | field token)

echo; echo "### 2. Повторна реєстрація того ж email -> 409"
curl -s -o /dev/null -w "HTTP %{http_code}\n" -X POST $B/auth/register -H 'Content-Type: application/json' \
  -d '{"username":"Artem","email":"artem@example.com","password":"secret123"}'

echo; echo "### 3. Доступ до /api/tasks БЕЗ токена -> 401"
curl -s -w "\nHTTP %{http_code}\n" $B/tasks

echo; echo "### 4. Доступ з НЕВІРНИМ токеном -> 403"
curl -s -w "\nHTTP %{http_code}\n" $B/tasks -H "Authorization: Bearer invalid.token.here"

echo; echo "### 5. Логін (POST /api/auth/login)"
LOGIN=$(curl -s -X POST $B/auth/login -H 'Content-Type: application/json' \
  -d '{"email":"artem@example.com","password":"secret123"}')
echo "$LOGIN"
TOKEN=$(echo "$LOGIN" | field token)

echo; echo "### 6. Логін з НЕВІРНИМ паролем -> 401"
curl -s -w "\nHTTP %{http_code}\n" -X POST $B/auth/login -H 'Content-Type: application/json' \
  -d '{"email":"artem@example.com","password":"wrong"}'

echo; echo "### 7. Створення завдань (POST /api/tasks) з токеном"
curl -s -X POST $B/tasks -H "Authorization: Bearer $TOKEN" -H 'Content-Type: application/json' -d '{"title":"Зробити ПЗ9"}'; echo
curl -s -X POST $B/tasks -H "Authorization: Bearer $TOKEN" -H 'Content-Type: application/json' -d '{"title":"Протестувати JWT"}'; echo

echo; echo "### 8. Отримання власних завдань (GET /api/tasks)"
curl -s $B/tasks -H "Authorization: Bearer $TOKEN"; echo

echo; echo "### 9. Ізоляція даних: другий користувач бачить порожній список"
curl -s -X POST $B/auth/register -H 'Content-Type: application/json' \
  -d '{"username":"Olena","email":"olena@example.com","password":"secret123"}' >/dev/null
T2=$(curl -s -X POST $B/auth/login -H 'Content-Type: application/json' \
  -d '{"email":"olena@example.com","password":"secret123"}' | field token)
echo "Завдання користувача Olena:"; curl -s $B/tasks -H "Authorization: Bearer $T2"; echo
