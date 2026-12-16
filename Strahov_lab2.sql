-- Подготовка таблиц из 1-й работы для выполнения 16 варианта
ALTER TABLE "strahovGroups16"
ADD COLUMN "Course" INT,
ADD COLUMN "Study_form" VARCHAR(20);

UPDATE "strahovGroups16" SET "Course" = 1, "Study_form" = 'платная' WHERE "Group_number" IN ('ИС-21', 'ПР-21', 'ВБ-21');
UPDATE "strahovGroups16" SET "Course" = 1, "Study_form" = 'бюджетная' WHERE "Group_number" IN ('ИС-22', 'КБ-21', 'АС-21');
UPDATE "strahovGroups16" SET "Course" = 2, "Study_form" = 'платная' WHERE "Group_number" IN ('ПР-22', 'КБ-22');
UPDATE "strahovGroups16" SET "Course" = 3, "Study_form" = 'бюджетная' WHERE "Group_number" IN ('ВБ-22', 'АС-22');

INSERT INTO "strahovStudents16" ("Last_name", "First_name", "Middle_name", "Dirth_date", "Address", "Phone", "Group_number")
VALUES 
('Новиков', 'Андрей', 'Игоревич', '2005-03-10', 'г. Подольск, ул. Кирова, 7', NULL, 'ИС-21'),
('Морозова', 'Елена', 'Викторовна', '2005-07-19', NULL, '+79005556677', 'ПР-21'),
('Соколов', 'Илья', 'Денисович', '2009-05-12', 'г. Москва, ул. Лесная, 4', '+79008889900', 'ИС-21');

-- 1. Выбрать всех студентов старше 18 лет, обучающихся в платных группах
SELECT s.*
FROM "strahovStudents16" s
JOIN "strahovGroups16" g ON s."Group_number" = g."Group_number"
WHERE AGE(s."Dirth_date") > INTERVAL '18 years'
  AND g."Study_form" = 'платная';

-- 2. Выбрать телефонные номера всех студентов бюджетных групп 1 курса
SELECT s."Last_name", s."First_name", s."Phone"
FROM "strahovStudents16" s
JOIN "strahovGroups16" g ON s."Group_number" = g."Group_number"
WHERE g."Study_form" = 'бюджетная'
  AND g."Course" = 1;

-- 3. Создать таблицу, содержащую данные 1 запроса с указанием номеров телефонов и адресов
SELECT s."Student_ID", s."Last_name", s."First_name", s."Middle_name", s."Dirth_date", s."Phone", s."Address", s."Group_number"
INTO "Paid_students_18_plus"
FROM "strahovStudents16" s
JOIN "strahovGroups16" g ON s."Group_number" = g."Group_number"
WHERE AGE(s."Dirth_date") > INTERVAL '18 years'
  AND g."Study_form" = 'платная';

-- 4. В созданную таблицу добавить студентов, у которых отсутствует номер телефона
INSERT INTO "Paid_students_18_plus" ("Student_ID", "Last_name", "First_name", "Middle_name", "Dirth_date", "Phone", "Address", "Group_number")
SELECT "Student_ID", "Last_name", "First_name", "Middle_name", "Dirth_date", "Phone", "Address", "Group_number"
FROM "strahovStudents16"
WHERE "Phone" IS NULL;

-- 5. В созданной таблице для всех студентов не из Москвы, добавить к адресу «Московская область»
UPDATE "Paid_students_18_plus"
SET "Address" = 'Московская область, ' || "Address"
WHERE "Address" NOT LIKE '%Москва%'
  AND "Address" IS NOT NULL;

-- 6. Удалить из созданной таблицы все записи для студентов, у которых не указан адрес
DELETE FROM "Paid_students_18_plus"
WHERE "Address" IS NULL;

-- 7. Посчитать количество студентов на каждом курсе
SELECT g."Course" AS "Курс", COUNT(s."Student_ID") AS "Количество_студентов"
FROM "strahovGroups16" g
LEFT JOIN "strahovStudents16" s ON g."Group_number" = s."Group_number"
GROUP BY g."Course"
ORDER BY g."Course";
