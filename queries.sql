-- Практика модуля 2. Запросы к демонстрационной базе demo (схема bookings).
-- База: демонстрационная база данных «Полёты по России» (демо-база Postgres Professional, demo-20250901-3m).
-- Выгрузка результата запроса № 3 находится в файле pgadmin.csv в корне репозитория.

-- 1) Информация об аэропортах в городе Москве
SELECT *
FROM airports_data
WHERE city->>'ru' = 'Москва';

-- 2) Все самолёты модели Aerobus в отсортированном по полю range виде
-- В задании указано 'Aerobus%', но в актуальной версии демо-базы модели записаны как "Airbus ...",
-- поэтому запрос с 'Aerobus%' возвращает 0 строк. Ниже — запрос с исправленным написанием.
SELECT *
FROM airplanes_data
WHERE model->>'en' LIKE 'Airbus%'
ORDER BY range;

-- 3) Последние 20 полётов со статусом Arrived (сортировка по actual_arrival)
--    с названием аэропорта отправления. Итоговый запрос — результат выгружен в pgadmin.csv.
-- TimeZone = UTC задаётся только для формата вывода timestamptz (+00), чтобы он совпадал с эталоном.
SET TimeZone = 'UTC';

SELECT
    r.route_no,
    r.departure_airport,
    r.arrival_airport,
    a.airport_name->>'ru' AS departure_airport_name,
    f.actual_arrival
FROM routes AS r
JOIN airports_data AS a
    ON a.airport_code = r.departure_airport
JOIN flights AS f
    ON f.route_no = r.route_no
WHERE status = 'Arrived'
ORDER BY f.actual_arrival DESC
LIMIT 20;
