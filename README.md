# Hotel Booking Management System

**Case 04 – SQL Course Project**
Управление международной сетью отелей: база данных PostgreSQL (Neon.tech) и веб-сайт, который работает поверх неё.

**Автор:** Akbota Aitzhan, 2026

## Что умеет система

| Функция | Где в сайте |
|---|---|
| Поиск свободных номеров по датам, городу и цене | «Поиск и бронь» |
| Создание брони с расчётом суммы и промокодом | «Поиск и бронь» |
| Check-in / Check-out и отмена брони | «Брони» |
| Дополнительные услуги (добавляются в счёт) | «Брони», кнопка «+ Услуга» |
| Контроль уборки номеров | «Уборка» |
| Аналитика: Occupancy Rate, средняя длительность проживания, отмены, доход по месяцам | «Аналитика» |

После выезда гостя автоматически создаётся задача на уборку, а когда уборка отмечена как выполненная, номер снова становится доступным.

## Технологии

- **База данных:** PostgreSQL на Neon.tech (15 таблиц, ограничения, представления)
- **Сервер:** Node.js, Express, библиотека `pg`
- **Сайт:** HTML, CSS, JavaScript (адаптивный, работает на телефоне)

## Структура проекта

```
hotel-site/
  database/
    01_create_tables.sql   создание 15 таблиц и индексов
    02_insert_data.sql     тестовые данные
    03_constraints.sql     ограничения и представления (views)
  public/
    index.html             страница сайта
  server.js                сервер и SQL-запросы
  package.json
  .env.example             пример настроек подключения
```

## Как запустить

1. Установить Node.js (nodejs.org, версия LTS).
2. Создать проект на Neon.tech. В SQL Editor по очереди выполнить `database/01_create_tables.sql`, `02_insert_data.sql`, `03_constraints.sql`.
3. Скопировать `.env.example` в `.env` и вставить свою строку подключения из Neon (Connect):
   ```
   DATABASE_URL=postgresql://USER:PASSWORD@HOST/neondb?sslmode=require
   ```
4. В терминале, в папке проекта:
   ```
   npm install
   npm start
   ```
5. Открыть в браузере http://localhost:3000

Файл `.env` содержит пароль от базы, его нельзя выкладывать на GitHub.

## Как устроена работа

```
Браузер  →  server.js (Express)  →  Neon (PostgreSQL)
```

Страница отправляет запросы на сервер, сервер выполняет SQL и возвращает результат. Браузер напрямую к базе не подключается.

### Основные запросы сервера

| Запрос | Что делает |
|---|---|
| `GET /api/rooms/available` | свободные номера на выбранные даты |
| `POST /api/bookings` | создание брони в транзакции (проверка пересечения дат, скидка, итоговая сумма) |
| `POST /api/bookings/:id/checkin` | статус брони `checked_in`, номер `occupied` |
| `POST /api/bookings/:id/checkout` | статус брони `checked_out`, номер `cleaning`, задача на уборку |
| `POST /api/bookings/:id/cancel` | отмена брони |
| `POST /api/bookings/:id/services` | добавление услуги в счёт |
| `GET /api/housekeeping` | задачи по уборке |
| `GET /api/analytics` | аналитические отчёты |

## Аналитические отчёты

- **Occupancy Rate** = занятые номера / все номера × 100
- **Средняя длительность проживания** = среднее значение `check_out_date - check_in_date` по неотменённым броням
- **Отменённые брони** = доля броней со статусом `cancelled`
- **Сезонный доход** = платежи, сгруппированные по месяцам (оплачено, в ожидании, возвраты)

Те же запросы без сайта находятся в файлах `queries/01`–`06`.

## База данных

Основные связи: `hotels → rooms → bookings → guests`, `bookings → payments`, `rooms → housekeeping / maintenance`.

Таблицы: guests, hotels, room_types, rooms, bookings, booking_guests, services, booking_services, payments, employees, departments, housekeeping, maintenance, reviews, discounts.
