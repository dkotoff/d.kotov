SELECT DISTINCT train_type
FROM train_route
WHERE is_active = TRUE
ORDER BY train_type;
