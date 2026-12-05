-- Практическое задание: UPDATE и DELETE
-- База данных: test3
-- Выполнять запросы по порядку в phpMyAdmin -> SQL.
-- ВАЖНО: скрипт рассчитан на исходную базу database_test.sql.
-- Задание №10 выполнено ДО №9, потому что №9 удаляет все задачи,
-- а для №10 сначала нужно изменить исполнителя в задачах.
-- После выполнения №9 таблица tasks будет пустой.

USE `test3`;

-- 1. Перевести всех дизайнеров в отдел маркетинга.
-- В исходной базе отдел дизайна имеет id=2, маркетинга — id=3.
UPDATE `workers`
SET `department_id` = 3
WHERE `department_id` = 2;

-- 2. Изменить название тега «саппорт» на «поддержка».
UPDATE `tags`
SET `name` = 'поддержка'
WHERE `name` = 'саппорт';

-- 3. Установить все задачи выполненными по проекту «КайзерДом».
UPDATE `tasks`
SET `done` = 1
WHERE `project_id` = (
    SELECT `id`
    FROM `projects`
    WHERE `name` = 'КайзерДом'
);

-- 4. Увеличить все выплаты после февраля на 200 единиц.
-- «После февраля» трактуется как начиная с 1 марта 2020 года.
UPDATE `salaries`
SET `salary` = `salary` + 200
WHERE `date` >= '2020-03-01';

-- 5. Добавить «(архив)» к названиям проектов со словом «Юнитраст».
UPDATE `projects`
SET `name` = CONCAT(`name`, ' (архив)')
WHERE `name` LIKE '%Юнитраст%';

-- 6. Удалить выполненные задачи, поставленные раньше февраля.
DELETE FROM `tasks`
WHERE `done` = 1
  AND `created_at` < '2020-02-01';

-- 7. Удалить тег «кнопки».
-- Сначала удаляем связи тега с задачами, затем сам тег.
DELETE FROM `tags_tasks`
WHERE `tag_id` = (
    SELECT `id`
    FROM `tags`
    WHERE `name` = 'кнопки'
);

DELETE FROM `tags`
WHERE `name` = 'кнопки';

-- 8. Удалить мартовские выплаты, кроме выплат сотруднику с id=11.
DELETE FROM `salaries`
WHERE `date` >= '2020-03-01'
  AND `date` < '2020-04-01'
  AND `worker_id` <> 11;

-- 10. Заменить Суворова Алексея на Белянина Алексея в задачах,
-- затем удалить запись Суворова из таблицы workers.
-- В исходной базе Суворов имеет id=12, Белянин — id=11.
UPDATE `tasks`
SET `worker_id` = 11
WHERE `worker_id` = 12;

DELETE FROM `workers`
WHERE `id` = 12
  AND `name` = 'Суворов Алексей';

-- 9. Удалить все задачи.
-- Также очищаем таблицу связей тегов с задачами, чтобы не осталось
-- связей с уже удалёнными задачами.
DELETE FROM `tags_tasks`;
DELETE FROM `tasks`;

-- Проверка итогового состояния основных таблиц.
SELECT 'workers' AS `table_name`, COUNT(*) AS `rows_count` FROM `workers`
UNION ALL
SELECT 'projects', COUNT(*) FROM `projects`
UNION ALL
SELECT 'salaries', COUNT(*) FROM `salaries`
UNION ALL
SELECT 'tags', COUNT(*) FROM `tags`
UNION ALL
SELECT 'tags_tasks', COUNT(*) FROM `tags_tasks`
UNION ALL
SELECT 'tasks', COUNT(*) FROM `tasks`;
