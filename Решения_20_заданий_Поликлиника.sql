-- ПРАКТИЧЕСКАЯ РАБОТА: БАЗА ДАННЫХ ПОЛИКЛИНИКИ
-- 20 решений по четырём файлам Excel.
-- Сначала импортируйте hospital_db.sql в базу hospital_db.
-- Затем откройте эту базу в phpMyAdmin -> SQL и выполняйте запросы.
-- Запросы можно запускать по одному, выделяя нужный блок.

USE hospital_db;

/* ============================================================
   1. SELECT 1. WHERE, ORDER BY, LIMIT
   ============================================================ */

-- Задание 1. Приёмы терапевтов (id врача 1, 2, 3) за ноябрь 2026.
SELECT *
FROM appointments
WHERE id_doctor IN (1, 2, 3)
  AND appointment_date >= '2026-11-01'
  AND appointment_date < '2026-12-01'
ORDER BY appointment_date, appointment_time;

-- Задание 2. Все сотрудники, кроме пациентов (id_role = 4).
SELECT surname, name, patronymic, login
FROM users
WHERE id_role <> 4
ORDER BY id_role ASC, surname ASC;

-- Задание 3. Диагнозы МКБ-10, код которых начинается с I.
SELECT *
FROM diagnoses
WHERE code LIKE 'I%'
ORDER BY code;

-- Задание 4. Три самые дорогие медицинские услуги.
SELECT *
FROM services
ORDER BY price DESC
LIMIT 3;

-- Задание 5. Отменённые приёмы и неявки за октябрь–ноябрь 2026.
SELECT *
FROM appointments
WHERE id_status IN (3, 4)
  AND appointment_date >= '2026-10-01'
  AND appointment_date < '2026-12-01'
ORDER BY appointment_date;


/* ============================================================
   2. CROSS JOIN, INNER JOIN
   ============================================================ */

-- Задание 1. Каждая из специальностей 1, 2, 3 в сочетании с каждым статусом.
SELECT s.id AS id_specialization,
       s.name AS specialization,
       st.id AS id_status,
       st.name AS status
FROM specializations AS s
CROSS JOIN appointment_statuses AS st
WHERE s.id IN (1, 2, 3)
ORDER BY s.id, st.id;

-- Задание 2. Пациенты 65 лет и старше на 1 декабря 2026 года.
SELECT u.surname, u.name, u.patronymic,
       p.phone, p.birth_date
FROM patients AS p
INNER JOIN users AS u ON p.id_user = u.id
WHERE p.birth_date <= '1961-12-01'
ORDER BY p.birth_date;

-- Задание 3. ФИО врачей со стажем более 15 лет.
SELECT u.surname, u.name, u.patronymic,
       d.experience_years
FROM doctors AS d
INNER JOIN users AS u ON d.id_user = u.id
WHERE d.experience_years > 15
ORDER BY d.experience_years DESC;

-- Задание 4. Количество услуг и средняя цена по специальностям.
SELECT sp.name AS specialization,
       COUNT(s.id) AS services_count,
       ROUND(AVG(s.price)) AS average_price
FROM specializations AS sp
LEFT JOIN services AS s ON s.id_specialization = sp.id
GROUP BY sp.id, sp.name
ORDER BY average_price DESC;

-- Задание 5. Три наиболее частых диагноза по приёмам.
SELECT dg.code, dg.name,
       COUNT(a.id) AS cases_count
FROM diagnoses AS dg
INNER JOIN appointments AS a ON a.id_diagnosis = dg.id
GROUP BY dg.id, dg.code, dg.name
ORDER BY cases_count DESC
LIMIT 3;


/* ============================================================
   3. GROUP BY, HAVING
   ============================================================ */

-- Задание 1. ID врачей, у которых есть запланированные приёмы, без повторов.
SELECT DISTINCT id_doctor
FROM appointments
WHERE id_status = 1
ORDER BY id_doctor;

-- Задание 2. Количество записей за ноябрь и количество разных пациентов.
SELECT COUNT(*) AS appointments_count,
       COUNT(DISTINCT id_patient) AS patients_count
FROM appointments
WHERE appointment_date >= '2026-11-01'
  AND appointment_date < '2026-12-01';

-- Задание 3. Завершённые приёмы каждого врача за октябрь.
SELECT id_doctor,
       COUNT(*) AS completed_appointments
FROM appointments
WHERE id_status = 2
  AND appointment_date >= '2026-10-01'
  AND appointment_date < '2026-11-01'
GROUP BY id_doctor
ORDER BY completed_appointments DESC;

-- Задание 4. Услуги, оказанные 5 и более раз с учётом amount.
SELECT id_service,
       SUM(amount) AS total_amount
FROM appointment_services
GROUP BY id_service
HAVING SUM(amount) >= 5
ORDER BY total_amount DESC;

-- Задание 5. Количество записей по статусам для врачей-терапевтов 1, 2, 3.
SELECT id_doctor, id_status,
       COUNT(*) AS appointments_count
FROM appointments
WHERE id_doctor IN (1, 2, 3)
GROUP BY id_doctor, id_status
ORDER BY id_doctor, id_status;


/* ============================================================
   4. SELECT 2. ФУНКЦИИ, AS, UNION
   ============================================================ */

-- Задание 1. Короткое ФИО врачей.
SELECT CONCAT(surname, ' ', LEFT(name, 1), '.', LEFT(patronymic, 1), '.') AS short_name
FROM users
WHERE id_role = 3
ORDER BY surname;

-- Задание 2. Количество услуг, минимальная, максимальная и средняя цена.
SELECT COUNT(*) AS services_count,
       MIN(price) AS min_price,
       MAX(price) AS max_price,
       ROUND(AVG(price)) AS average_price
FROM services;

-- Задание 3. Прайс-лист кардиолога для пенсионеров со скидкой 15%.
SELECT REPLACE(name, 'врача-', '') AS service_name,
       price AS regular_price,
       ROUND(price * 0.15, 2) AS discount_amount,
       ROUND(price * 0.85) AS discounted_price
FROM services
WHERE id_specialization = 4;

-- Задание 4. Количество завершённых приёмов в ноябре 2026.
SELECT COUNT(*) AS completed_appointments
FROM appointments
WHERE id_status = 2
  AND appointment_date >= '2026-11-01'
  AND appointment_date < '2026-12-01';

-- Задание 5. Сводка по количеству пациентов, врачей и услуг одним столбцом.
SELECT CONCAT('Пациентов: ', COUNT(*)) AS summary
FROM patients
UNION ALL
SELECT CONCAT('Врачей: ', COUNT(*))
FROM doctors
UNION ALL
SELECT CONCAT('Услуг: ', COUNT(*))
FROM services;

-- КОНЕЦ РАБОТЫ
