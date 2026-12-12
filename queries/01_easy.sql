SELECT route_id, number, title, base_fare
FROM train_route
WHERE is_active = TRUE
    AND train_type = 'express'
ORDER BY base_fare DESC, number;
