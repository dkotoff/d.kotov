--  найти пассажиров, у которых есть билеты более чем на два разных рейса
--  показать фио, емаил и число рейсов
--  сортировка по числу рейсов по убыванию, затем по фио

SELECT p.passenger_id,
       p.full_name,
       p.email,
       COUNT(DISTINCT t.trip_id) AS trips_count
FROM passenger AS p
JOIN ticket AS t ON t.passenger_id = p.passenger_id
WHERE t.ticket_status <> 'cancelled'
GROUP BY p.passenger_id, p.full_name, p.email
HAVING COUNT(DISTINCT t.trip_id) >= 3
ORDER BY trips_count DESC, p.full_name;
