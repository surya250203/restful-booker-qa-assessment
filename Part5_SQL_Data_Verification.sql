-- ============================================================================
-- PART 5: SQL DATA VERIFICATION (PostgreSQL v16)
-- Reference Timestamp ("Now"): 2026-03-01 00:00:00
-- ============================================================================

-- ----------------------------------------------------------------------------
-- SECTION 1: REQUIRED QUERIES
-- ----------------------------------------------------------------------------

-- 1A: Lists every room with its confirmed booking count and total booked value (showing 0 for rooms with none).
SELECT
    r.id AS room_id,
    r.room_number,
    r.room_type,
    COUNT(b.id) AS confirmed_bookings,
    COALESCE(SUM(b.totalprice), 0) AS total_booked_value
FROM rooms r
LEFT JOIN bookings b
    ON r.id = b.room_id
    AND LOWER(b.status) = 'confirmed'
GROUP BY r.id, r.room_number, r.room_type
ORDER BY r.id;

-- 1B: Finds guests with more than one booking using GROUP BY and HAVING.
SELECT
    g.id AS guest_id,
    g.firstname,
    g.lastname,
    g.email,
    COUNT(b.id) AS booking_count
FROM guests g
JOIN bookings b ON g.id = b.guest_id
GROUP BY g.id, g.firstname, g.lastname, g.email
HAVING COUNT(b.id) > 1
ORDER BY booking_count DESC, g.id;

-- 1C: Identifies rooms free for every night from 2026-03-12 to the morning of 2026-03-14.
SELECT
    r.id AS room_id,
    r.room_number,
    r.room_type
FROM rooms r
WHERE NOT EXISTS (
    SELECT 1
    FROM bookings b
    WHERE b.room_id = r.id
      AND LOWER(b.status) = 'confirmed'
      AND b.checkin < DATE '2026-03-14'
      AND b.checkout > DATE '2026-03-12'
)
ORDER BY r.id;

-- 1D: Calculates total valid nights booked per room during March 2026.
SELECT
    r.id AS room_id,
    r.room_number,
    r.room_type,
    COALESCE(SUM(
        GREATEST(
            0,
            LEAST(b.checkout, DATE '2026-04-01') - GREATEST(b.checkin, DATE '2026-03-01')
        )
    ), 0) AS march_2026_nights_booked
FROM rooms r
LEFT JOIN bookings b
    ON r.id = b.room_id
    AND LOWER(b.status) = 'confirmed'
    AND b.checkout > DATE '2026-03-01'
    AND b.checkin < DATE '2026-04-01'
GROUP BY r.id, r.room_number, r.room_type
ORDER BY r.id;

-- ----------------------------------------------------------------------------
-- SECTION 2: DATA AUDIT QUERIES (11 DATA INTEGRITY & BUSINESS LOGIC DEFECTS)
-- ----------------------------------------------------------------------------

-- Audit 1: Detects duplicate room numbers across separate room records (room_number '101' on IDs 1 and 6).
SELECT room_number, COUNT(*) AS occurrences, ARRAY_AGG(id ORDER BY id) AS room_ids
FROM rooms
GROUP BY room_number
HAVING COUNT(*) > 1;

-- Audit 2: Finds rooms with missing (NULL) or non-positive (<= 0) nightly rates.
SELECT id, room_number, room_type, price_per_night
FROM rooms
WHERE price_per_night IS NULL OR price_per_night <= 0;

-- Audit 3: Identifies duplicate guest profiles sharing identical phone and case-insensitive email.
SELECT LOWER(email) AS normalized_email, phone, COUNT(*) AS duplicate_count, ARRAY_AGG(id ORDER BY id) AS guest_ids
FROM guests
GROUP BY LOWER(email), phone
HAVING COUNT(*) > 1;

-- Audit 4: Flags guests with malformed email addresses lacking '@' or missing phone numbers.
SELECT id, firstname, lastname, email, phone
FROM guests
WHERE email IS NULL OR email NOT LIKE '%_@_%._%' OR phone IS NULL;

-- Audit 5: Detects double-booked confirmed reservations overlapping on the same room.
SELECT
    b1.id AS booking_1_id, b2.id AS booking_2_id, b1.room_id,
    b1.checkin AS b1_checkin, b1.checkout AS b1_checkout,
    b2.checkin AS b2_checkin, b2.checkout AS b2_checkout
FROM bookings b1
JOIN bookings b2
    ON b1.room_id = b2.room_id
    AND b1.id < b2.id
WHERE LOWER(b1.status) = 'confirmed'
  AND LOWER(b2.status) = 'confirmed'
  AND b1.checkin < b2.checkout
  AND b1.checkout > b2.checkin;

-- Audit 6: Finds bookings with invalid date ranges where checkout is on or before checkin.
SELECT id, room_id, guest_id, checkin, checkout, (checkout - checkin) AS nights, totalprice
FROM bookings
WHERE checkout <= checkin;

-- Audit 7: Flags backdated bookings created after the stay had already started or ended.
SELECT id, room_id, guest_id, checkin, checkout, created_at
FROM bookings
WHERE created_at::date > checkin;

-- Audit 8: Identifies orphaned bookings referencing non-existent room_id or guest_id records.
SELECT
    b.id AS booking_id,
    b.room_id,
    CASE WHEN r.id IS NULL THEN 'MISSING_ROOM' ELSE 'OK' END AS room_fk_status,
    b.guest_id,
    CASE WHEN g.id IS NULL THEN 'MISSING_GUEST' ELSE 'OK' END AS guest_fk_status
FROM bookings b
LEFT JOIN rooms r ON b.room_id = r.id
LEFT JOIN guests g ON b.guest_id = g.id
WHERE r.id IS NULL OR g.id IS NULL;

-- Audit 9: Detects inconsistent casing in booking status values ('Confirmed' vs 'confirmed').
SELECT status, COUNT(*) AS row_count
FROM bookings
GROUP BY status
ORDER BY status;

-- Audit 10: Flags bookings whose stored totalprice does not match (nights * room price_per_night).
SELECT
    b.id AS booking_id, b.room_id,
    (b.checkout - b.checkin) AS nights,
    r.price_per_night,
    ((b.checkout - b.checkin) * r.price_per_night) AS expected_price,
    b.totalprice AS actual_price
FROM bookings b
JOIN rooms r ON b.room_id = r.id
WHERE (b.checkout - b.checkin) > 0
  AND b.totalprice <> ((b.checkout - b.checkin) * r.price_per_night);

-- Audit 11: Identifies duplicate captured payments, orphaned payments, or mismatched payment amounts.
SELECT
    p.id AS payment_id,
    p.booking_id,
    p.amount AS paid_amount,
    p.status AS payment_status,
    p.paid_at,
    b.totalprice AS booking_totalprice,
    b.status AS booking_status
FROM payments p
LEFT JOIN bookings b ON p.booking_id = b.id
WHERE b.id IS NULL
   OR p.amount <> b.totalprice
   OR p.booking_id IN (
       SELECT booking_id
       FROM payments
       WHERE status = 'captured'
       GROUP BY booking_id
       HAVING COUNT(*) > 1
   );