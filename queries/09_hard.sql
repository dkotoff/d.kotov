-- для каждого неотменённого рейса показать вместимость число проданных билетов и процент загрузки
--
-- LATERAL чтобы посчитать билеты по рейсу без раздувания группировки
-- cортировка по проценту загрузки по убыванию, затем по trip_id

SELECT tt.trip_id,
       tr.number,
       tt.train_code,
       tt.capacity_limit,
       sold.tickets_sold,
       ROUND(100.0 * sold.tickets_sold / tt.capacity_limit, 1) AS load_percent -- процент загрузки
FROM train_trip AS tt
JOIN train_route AS tr ON tr.route_id = tt.route_id
CROSS JOIN LATERAL (
    SELECT COUNT(*) FILTER (
               WHERE t.ticket_status IN ('booked', 'used')
           ) AS tickets_sold
    FROM ticket AS t
    WHERE t.trip_id = tt.trip_id
) AS sold
WHERE tt.status <> 'cancelled'
ORDER BY load_percent DESC, tt.trip_id;
