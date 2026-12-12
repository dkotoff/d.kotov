-- за указанный период посчитать по каждому маршруту число проданных билетов и место в рейтинге
-- сортировка по номеру маршрута

WITH period_sales AS (
    SELECT tr.route_id,
           tr.number,
           tr.title,
           COUNT(*) AS tickets_sold
    FROM train_route AS tr
    JOIN train_trip AS tt ON tt.route_id = tr.route_id
    JOIN ticket AS t
         ON t.trip_id = tt.trip_id
        AND t.ticket_status IN ('booked', 'used')
        AND t.purchased_at >= TIMESTAMPTZ '2025-01-01 00:00+03'
        AND t.purchased_at <  TIMESTAMPTZ '2026-01-01 00:00+03'
    GROUP BY tr.route_id, tr.number, tr.title
)

SELECT number,
       title,
       tickets_sold,
       RANK() OVER (ORDER BY tickets_sold DESC) AS sales_place
FROM period_sales
ORDER BY sales_place, number;
