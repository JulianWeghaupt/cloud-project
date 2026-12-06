
#!/usr/bin/env bash

set -e

echo "Inserting calendar dummy data..."

psql -v ON_ERROR_STOP=1 \
    --username "$POSTGRES_USER" \
    --dbname "$POSTGRES_DB" <<'SQL'

BEGIN;

WITH new_users AS (
    INSERT INTO "user" (first_name, last_name)
    VALUES
        ('Max', 'Mustermann'),
        ('Jane', 'Doe')
    RETURNING id
),
new_event AS (
    INSERT INTO event (event_name, event_description, date)
    VALUES
	('Welcome Party Jane',
	'We welcome our newest member Jane!', 
	'2027-04-22')
    RETURNING id
)
INSERT INTO user_lists (event_id, userid)
SELECT
    new_event.id,
    new_users.id
FROM new_event
CROSS JOIN new_users;

COMMIT;

SQL

echo "Calendar dummy data inserted successfully!"

