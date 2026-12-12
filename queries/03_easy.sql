SELECT passenger_id, full_name, email, birth_date
FROM passenger
WHERE fare_class = 'student'
  AND birth_date > DATE '2000-01-01'
ORDER BY birth_date DESC, full_name
LIMIT 20;
