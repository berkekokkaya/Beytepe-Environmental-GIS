-- GMT 352 Final Project
-- Synthetic test-data expansion for the Beytepe Campus Environmental GIS database.
-- This script aims to bring EACH of the six application tables to at least 200 rows.
-- It does NOT create real observations or real image files. Synthetic rows are clearly
-- marked in names/descriptions/paths and must not be interpreted as measured evidence.
-- Run only after backing up the database. Review table/column names before execution.

BEGIN;

-- 1) Categories: retain the six project categories already present and add test categories.
WITH need AS (
    SELECT GREATEST(200 - COUNT(*), 0)::int AS n, COALESCE(MAX(category_id),0) AS mx
    FROM categories
)
INSERT INTO categories (category_id, category_name)
SELECT need.mx + g, 'Synthetic test category ' || LPAD((need.mx + g)::text, 3, '0')
FROM need, generate_series(1, need.n) AS gs(g);

-- 2) Locations: add synthetic point locations around the existing Beytepe campus point.
WITH need AS (
    SELECT GREATEST(200 - COUNT(*), 0)::int AS n, COALESCE(MAX(location_id),0) AS mx
    FROM locations
)
INSERT INTO locations (location_id, area_name, geom)
SELECT need.mx + g,
       'Synthetic test location ' || LPAD((need.mx + g)::text, 3, '0'),
       ST_SetSRID(
         ST_MakePoint(
           32.733419 + (((g % 21) - 10) * 0.00025),
           39.868469 + (((g % 17) - 8) * 0.00020)
         ), 4326
       )
FROM need, generate_series(1, need.n) AS gs(g);

-- 3) Users: create test accounts using the reserved .invalid domain.
WITH need AS (
    SELECT GREATEST(200 - COUNT(*), 0)::int AS n, COALESCE(MAX(user_id),0) AS mx
    FROM users
)
INSERT INTO users (user_id, name, email, role)
SELECT need.mx + g,
       'Synthetic User ' || LPAD((need.mx + g)::text, 3, '0'),
       'synthetic' || (need.mx + g) || '@example.invalid',
       'user'
FROM need, generate_series(1, need.n) AS gs(g);

-- 4) Reports: link generated reports to existing users/categories/locations.
WITH need AS (
    SELECT GREATEST(200 - COUNT(*), 0)::int AS n, COALESCE(MAX(report_id),0) AS mx
    FROM reports
)
INSERT INTO reports
    (report_id, user_id, category_id, location_id, description, report_date, status)
SELECT
    need.mx + g,
    (SELECT user_id FROM users ORDER BY user_id
       OFFSET ((g - 1) % (SELECT COUNT(*) FROM users)) LIMIT 1),
    (SELECT category_id FROM categories ORDER BY category_id
       OFFSET ((g - 1) % (SELECT COUNT(*) FROM categories)) LIMIT 1),
    (SELECT location_id FROM locations ORDER BY location_id
       OFFSET ((g - 1) % (SELECT COUNT(*) FROM locations)) LIMIT 1),
    'SYNTHETIC TEST REPORT ' || (need.mx + g) ||
       ': generated record for database testing; not a verified campus observation.',
    DATE '2026-01-01' + ((g - 1) % 365),
    (ARRAY['pending','reviewing','resolved']::varchar[])[((g - 1) % 3) + 1]
FROM need, generate_series(1, need.n) AS gs(g);

-- 5) Media metadata: this table has only media_id, report_id and file_path.
-- Paths are placeholders; no physical image files are created.
WITH need AS (
    SELECT GREATEST(200 - COUNT(*), 0)::int AS n, COALESCE(MAX(media_id),0) AS mx
    FROM media
)
INSERT INTO media (media_id, report_id, file_path)
SELECT
    need.mx + g,
    (SELECT report_id FROM reports ORDER BY report_id
       OFFSET ((g - 1) % (SELECT COUNT(*) FROM reports)) LIMIT 1),
    'synthetic/test_media_' || LPAD((need.mx + g)::text, 3, '0') || '.jpg'
FROM need, generate_series(1, need.n) AS gs(g);

-- 6) Verifications: synthetic reviewer decisions for testing workflow queries.
WITH need AS (
    SELECT GREATEST(200 - COUNT(*), 0)::int AS n, COALESCE(MAX(verification_id),0) AS mx
    FROM verifications
)
INSERT INTO verifications
    (verification_id, report_id, reviewer_id, result, verification_date)
SELECT
    need.mx + g,
    (SELECT report_id FROM reports ORDER BY report_id
       OFFSET ((g - 1) % (SELECT COUNT(*) FROM reports)) LIMIT 1),
    (SELECT user_id FROM users WHERE role = 'admin' ORDER BY user_id LIMIT 1),
    (ARRAY['approved','pending','rejected']::varchar[])[((g - 1) % 3) + 1],
    DATE '2026-01-01' + ((g - 1) % 365)
FROM need, generate_series(1, need.n) AS gs(g)
WHERE EXISTS (SELECT 1 FROM users WHERE role = 'admin');

-- Verify the resulting row counts. All six should be >= 200.
SELECT 'categories' AS table_name, COUNT(*) AS total_rows FROM categories
UNION ALL SELECT 'locations', COUNT(*) FROM locations
UNION ALL SELECT 'users', COUNT(*) FROM users
UNION ALL SELECT 'reports', COUNT(*) FROM reports
UNION ALL SELECT 'media', COUNT(*) FROM media
UNION ALL SELECT 'verifications', COUNT(*) FROM verifications
ORDER BY table_name;

COMMIT;

-- NOTE:
-- If your tables use SERIAL/IDENTITY columns and future inserts omit explicit IDs,
-- check/reset their sequences after running this script. The primary-key columns in
-- the supplied screenshots are integer columns; sequence names were not visible.
