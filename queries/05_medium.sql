
-- для каждого рейса показать номер маршрута, код состава и количество станций в расписании (trip_stop)
-- сортировка по числу остановок по убыванию затем по номеру маршрута и trip_id
SELECT tr.number,
       tt.train_code,
       tt.trip_id,
       COUNT(ts.station_id) AS stops_count
FROM train_trip AS tt
JOIN train_route AS tr ON tr.route_id = tt.route_id
LEFT JOIN trip_stop AS ts ON ts.trip_id = tt.trip_id
GROUP BY tt.trip_id, tr.number, tt.train_code
ORDER BY stops_count DESC, tr.number, tt.trip_id;
