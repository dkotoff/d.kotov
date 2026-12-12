--  По каждому маршруту посчитать средний рейтинг среди билетов со статусом used
--  Сортировка по среднему рейтингу по убыванию

SELECT tr.number,
       tr.title,
       COUNT(t.trip_id)        AS used_tickets,
       ROUND(AVG(t.rating), 2) AS avg_rating
FROM train_route AS tr
LEFT JOIN train_trip AS tt ON tt.route_id = tr.route_id
LEFT JOIN ticket AS t
       ON t.trip_id = tt.trip_id
      AND t.ticket_status = 'used'
GROUP BY tr.route_id, tr.number, tr.title
ORDER BY avg_rating DESC NULLS LAST, tr.number;
