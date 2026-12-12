SELECT station_id, code, title, latitude, longitude
FROM station
WHERE region = 'Московская область'
ORDER BY title, code;
