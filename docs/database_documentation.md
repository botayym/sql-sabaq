# Database Documentation
## Дерекқор құжаттамасы

## Негізгі кестелер

| Кесте | Мақсаты |
|-------|---------|
| hotels | Қонақүйлер |
| room_types | Бөлме түрлері (Standard, Deluxe...) |
| rooms | Нақты бөлмелер |
| guests | Қонақтар |
| bookings | Брондаулар |
| booking_guests | Брондаудағы қосымша қонақтар |
| services | Қосымша қызметтер |
| booking_services | Брондауға қосылған қызметтер |
| payments | Төлемдер |
| departments | Бөлімшелер |
| employees | Қызметкерлер |
| housekeeping | Тазалық жұмыстары |
| maintenance | Жөндеу жұмыстары |
| reviews | Пікірлер |
| discounts | Жеңілдіктер / промокодтар |

## Негізгі байланыстар (Relationships)

```
hotels ──< rooms ──< bookings >── guests
                │
                ├── housekeeping
                └── maintenance

bookings ──< payments
bookings ──< booking_services >── services
bookings ──< booking_guests >── guests
bookings ──< reviews

hotels ──< departments ──< employees
```

## Views (көріністер)

| View | Не көрсетеді |
|------|--------------|
| v_available_rooms | Қазір бос бөлмелер |
| v_current_occupancy | Әр қонақүйдің толу пайызы |
| v_guest_history | Қонақтардың брондау тарихы |
| v_revenue_by_hotel | Қонақүй бойынша табыс |

## Негізгі бизнес ережелер

- Шығу күні кіру күнінен кейін болуы керек (`check_out_date > check_in_date`)
- Бөлме мәртебесі тек: available / occupied / maintenance / cleaning
- Рейтинг 1-ден 5-ке дейін
- Төлем сомасы оң болуы керек
- Бір қонақүйде бөлме нөмірлері бірегей
