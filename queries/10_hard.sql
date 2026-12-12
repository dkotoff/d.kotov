-- для каждого маршрута определить трёх пассажиров с наибольшим числом использованных билетов на рейсах этого маршрута
-- при равенстве — сортировка по фио

WITH trips_per_passenger AS (
    SELECT tr.route_id,
           tr.number,
           p.passenger_id,
           p.full_name,
           COUNT(*) AS trips_count
    FROM train_route AS tr
    JOIN train_trip AS tt ON tt.route_id = tr.route_id
    JOIN ticket AS t
         ON t.trip_id = tt.trip_id
        AND t.ticket_status = 'used'
    JOIN passenger AS p ON p.passenger_id = t.passenger_id
    GROUP BY tr.route_id, tr.number, p.passenger_id, p.full_name
),
ranked AS (
    SELECT route_id,
           number,
           passenger_id,
           full_name,
           trips_count,
           ROW_NUMBER() OVER (
               PARTITION BY route_id
               ORDER BY trips_count DESC, full_name
           ) AS rn
    FROM trips_per_passenger
)
SELECT number,
       rn AS place,
       full_name,
       trips_count
FROM ranked
WHERE rn <= 3
ORDER BY number, rn;
