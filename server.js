require('dotenv').config();
const express = require('express');
const { Pool, types } = require('pg');
types.setTypeParser(1082, v => v); // DATE -> строка 'YYYY-MM-DD', без сдвига часовых поясов
const pool = new Pool({ connectionString: process.env.DATABASE_URL });
const app = express();
app.use(express.json());
app.use(express.static('public'));

const q = (sql, p = []) => pool.query(sql, p).then(r => r.rows);
const h = fn => (req, res) => fn(req, res).catch(e => res.status(400).json({ error: e.message }));

// ---------- справочники ----------
app.get('/api/lookups', h(async (_, res) => res.json({
  hotels: await q('SELECT hotel_id, name, city FROM hotels ORDER BY name'),
  guests: await q("SELECT guest_id, first_name || ' ' || last_name AS name FROM guests ORDER BY last_name"),
  services: await q('SELECT service_id, name, price FROM services ORDER BY name'),
  discounts: await q('SELECT code, description FROM discounts WHERE is_active ORDER BY code'),
})));

// ---------- 1. Поиск свободных номеров (по датам) ----------
app.get('/api/rooms/available', h(async (req, res) => {
  const { city, max_price, check_in, check_out } = req.query;
  res.json(await q(`
    SELECT r.room_id, h.name AS hotel, h.city, r.room_number, rt.name AS type,
           rt.base_price, rt.max_occupancy
    FROM rooms r
    JOIN hotels h ON r.hotel_id = h.hotel_id
    JOIN room_types rt ON r.room_type_id = rt.room_type_id
    WHERE r.status <> 'maintenance'
      AND ($1::text IS NULL OR h.city = $1)
      AND ($2::numeric IS NULL OR rt.base_price <= $2)
      AND NOT EXISTS (
        SELECT 1 FROM bookings b
        WHERE b.room_id = r.room_id
          AND b.status IN ('pending','confirmed','checked_in')
          AND b.check_in_date < $4::date AND b.check_out_date > $3::date)
    ORDER BY rt.base_price, h.name`,
    [city || null, max_price || null, check_in, check_out]));
}));

// ---------- 2. Создать бронь ----------
app.post('/api/bookings', h(async (req, res) => {
  const { room_id, guest_id, check_in, check_out, discount_code, adults = 1, children = 0 } = req.body;
  const c = await pool.connect();
  try {
    await c.query('BEGIN');
    const busy = await c.query(`SELECT 1 FROM bookings WHERE room_id=$1
      AND status IN ('pending','confirmed','checked_in')
      AND check_in_date < $3::date AND check_out_date > $2::date`, [room_id, check_in, check_out]);
    if (busy.rowCount) throw new Error('Номер уже занят на эти даты');
    const room = (await c.query(`SELECT rt.base_price, (($3::date) - ($2::date)) AS nights
      FROM rooms r JOIN room_types rt ON r.room_type_id = rt.room_type_id
      WHERE r.room_id=$1`, [room_id, check_in, check_out])).rows[0];
    if (!room || room.nights <= 0) throw new Error('Проверь даты и номер');
    let total = room.base_price * room.nights, discount_id = null;
    if (discount_code) {
      const d = (await c.query(`SELECT * FROM discounts WHERE code=$1 AND is_active
        AND (valid_from IS NULL OR valid_from <= $2::date) AND (valid_to IS NULL OR valid_to >= $2::date)`,
        [discount_code, check_in])).rows[0];
      if (!d) throw new Error('Промокод недействителен на эти даты');
      discount_id = d.discount_id;
      total = d.discount_type === 'percentage' ? total * (1 - d.value / 100) : Math.max(total - d.value, 0);
    }
    const b = (await c.query(`INSERT INTO bookings
      (room_id, guest_id, check_in_date, check_out_date, status, total_amount, discount_id, adults, children)
      VALUES ($1,$2,$3,$4,'confirmed',$5,$6,$7,$8) RETURNING *`,
      [room_id, guest_id, check_in, check_out, total.toFixed(2), discount_id, adults, children])).rows[0];
    await c.query('INSERT INTO booking_guests (booking_id, guest_id, is_primary) VALUES ($1,$2,TRUE)', [b.booking_id, guest_id]);
    await c.query('COMMIT');
    res.json(b);
  } catch (e) { await c.query('ROLLBACK'); throw e; } finally { c.release(); }
}));

app.get('/api/bookings', h(async (_, res) => res.json(await q(`
  SELECT b.booking_id, g.first_name || ' ' || g.last_name AS guest, h.name AS hotel,
         r.room_number, rt.name AS room_type, b.check_in_date, b.check_out_date,
         b.status, b.total_amount
  FROM bookings b
  JOIN guests g ON b.guest_id = g.guest_id
  JOIN rooms r ON b.room_id = r.room_id
  JOIN hotels h ON r.hotel_id = h.hotel_id
  JOIN room_types rt ON r.room_type_id = rt.room_type_id
  ORDER BY b.booking_id DESC`))));

// ---------- 3. Check-in / Check-out / Отмена ----------
async function moveBooking(id, from, to, roomStatus) {
  const c = await pool.connect();
  try {
    await c.query('BEGIN');
    const b = (await c.query('UPDATE bookings SET status=$3 WHERE booking_id=$1 AND status=$2 RETURNING room_id',
      [id, from, to])).rows[0];
    if (!b) throw new Error(`Бронь должна быть в статусе "${from}"`);
    if (roomStatus) await c.query('UPDATE rooms SET status=$2 WHERE room_id=$1', [b.room_id, roomStatus]);
    if (to === 'checked_out') // после выезда автоматически создаём задачу на уборку
      await c.query("INSERT INTO housekeeping (room_id, cleaning_date, status, notes) VALUES ($1, CURRENT_DATE, 'scheduled', 'После выезда')", [b.room_id]);
    await c.query('COMMIT');
  } catch (e) { await c.query('ROLLBACK'); throw e; } finally { c.release(); }
}
app.post('/api/bookings/:id/checkin',  h(async (r, s) => { await moveBooking(r.params.id, 'confirmed', 'checked_in', 'occupied'); s.json({ ok: 1 }); }));
app.post('/api/bookings/:id/checkout', h(async (r, s) => { await moveBooking(r.params.id, 'checked_in', 'checked_out', 'cleaning'); s.json({ ok: 1 }); }));
app.post('/api/bookings/:id/cancel',   h(async (r, s) => { await moveBooking(r.params.id, 'confirmed', 'cancelled', null); s.json({ ok: 1 }); }));

// ---------- 4. Доп. услуги ----------
app.post('/api/bookings/:id/services', h(async (req, res) => {
  const { service_id, quantity = 1 } = req.body;
  const row = (await q(`INSERT INTO booking_services (booking_id, service_id, quantity, service_date, amount)
    SELECT $1, s.service_id, $3, CURRENT_DATE, s.price * $3 FROM services s WHERE s.service_id=$2 RETURNING amount`,
    [req.params.id, service_id, quantity]))[0];
  await q('UPDATE bookings SET total_amount = COALESCE(total_amount,0) + $2 WHERE booking_id=$1', [req.params.id, row.amount]);
  res.json(row);
}));

// ---------- 5. Уборка ----------
app.get('/api/housekeeping', h(async (_, res) => res.json(await q(`
  SELECT hk.housekeeping_id, h.name AS hotel, rm.room_number, rm.status AS room_status,
         COALESCE(e.first_name || ' ' || e.last_name, '—') AS cleaner,
         hk.cleaning_date, hk.status, hk.notes
  FROM housekeeping hk
  JOIN rooms rm ON hk.room_id = rm.room_id
  JOIN hotels h ON rm.hotel_id = h.hotel_id
  LEFT JOIN employees e ON hk.employee_id = e.employee_id
  ORDER BY (hk.status = 'completed'), hk.cleaning_date DESC`))));
app.post('/api/housekeeping/:id/status', h(async (req, res) => {
  const { status } = req.body;
  const r = (await q('UPDATE housekeeping SET status=$2 WHERE housekeeping_id=$1 RETURNING room_id', [req.params.id, status]))[0];
  if (status === 'completed') await q("UPDATE rooms SET status='available' WHERE room_id=$1 AND status='cleaning'", [r.room_id]);
  res.json({ ok: 1 });
}));

// ---------- 6. Аналитика (твои запросы из 06_business_analysis.sql) ----------
app.get('/api/analytics', h(async (_, res) => res.json({
  occupancy: await q(`SELECT h.name AS hotel, h.city, COUNT(r.room_id) AS total_rooms,
      SUM(CASE WHEN r.status='occupied' THEN 1 ELSE 0 END) AS occupied_rooms,
      ROUND(100.0 * SUM(CASE WHEN r.status='occupied' THEN 1 ELSE 0 END) / NULLIF(COUNT(r.room_id),0), 2) AS occupancy_rate_pct
    FROM hotels h JOIN rooms r ON h.hotel_id = r.hotel_id
    GROUP BY h.hotel_id, h.name, h.city ORDER BY occupancy_rate_pct DESC`),
  stay: (await q(`SELECT ROUND(AVG(check_out_date - check_in_date), 2) AS avg_nights FROM bookings WHERE status != 'cancelled'`))[0],
  cancel: (await q(`SELECT COUNT(*) FILTER (WHERE status='cancelled') AS cancelled_count, COUNT(*) AS total_bookings,
      ROUND(100.0 * COUNT(*) FILTER (WHERE status='cancelled') / COUNT(*), 2) AS cancellation_rate_pct FROM bookings`))[0],
  revenue: await q(`SELECT TO_CHAR(payment_date,'YYYY-MM') AS month,
      ROUND(SUM(amount) FILTER (WHERE status='completed'),2) AS completed,
      ROUND(SUM(amount) FILTER (WHERE status='pending'),2) AS pending,
      ROUND(SUM(amount) FILTER (WHERE status='refunded'),2) AS refunded
    FROM payments GROUP BY 1 ORDER BY 1`),
})));

app.listen(process.env.PORT || 3000, () => console.log('http://localhost:' + (process.env.PORT || 3000)));
