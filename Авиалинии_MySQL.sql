-- База данных «АВИАЛИНИИ» для MySQL 8.0+
-- Запустите весь скрипт в MySQL Workbench.

CREATE DATABASE IF NOT EXISTS avialinii
    CHARACTER SET utf8mb4
    COLLATE utf8mb4_unicode_ci;

USE avialinii;

CREATE TABLE Маршруты (
    Код_маршрута INT AUTO_INCREMENT PRIMARY KEY,
    Пункт_отправления VARCHAR(100) NOT NULL,
    Пункт_назначения VARCHAR(100) NOT NULL,
    Расстояние INT
) ENGINE=InnoDB;

CREATE TABLE Самолёты (
    Код_самолета INT AUTO_INCREMENT PRIMARY KEY,
    Модель VARCHAR(100) NOT NULL,
    Регистрационный_номер VARCHAR(30) NOT NULL UNIQUE,
    Дата_выпуска DATE,
    Срок_эксплуатации INT
) ENGINE=InnoDB;

CREATE TABLE Командиры_корабля (
    Код_командира INT AUTO_INCREMENT PRIMARY KEY,
    Код_самолета INT NOT NULL UNIQUE,
    Фамилия VARCHAR(50) NOT NULL,
    Имя VARCHAR(50) NOT NULL,
    Отчество VARCHAR(50),
    Стаж INT,
    CONSTRAINT FK_Командир_Самолёт
        FOREIGN KEY (Код_самолета)
        REFERENCES Самолёты (Код_самолета)
        ON UPDATE CASCADE
        ON DELETE RESTRICT
) ENGINE=InnoDB;

CREATE TABLE Рейсы (
    Код_рейса INT AUTO_INCREMENT PRIMARY KEY,
    Код_маршрута INT NOT NULL,
    Код_самолета INT NOT NULL,
    Номер_рейса VARCHAR(20) NOT NULL,
    Дата_вылета DATETIME NOT NULL,
    Дата_прибытия DATETIME NOT NULL,
    Стоимость_билета DECIMAL(10,2) NOT NULL,
    CONSTRAINT FK_Рейс_Маршрут
        FOREIGN KEY (Код_маршрута)
        REFERENCES Маршруты (Код_маршрута)
        ON UPDATE CASCADE
        ON DELETE RESTRICT,
    CONSTRAINT FK_Рейс_Самолёт
        FOREIGN KEY (Код_самолета)
        REFERENCES Самолёты (Код_самолета)
        ON UPDATE CASCADE
        ON DELETE RESTRICT
) ENGINE=InnoDB;

CREATE TABLE Пассажиры (
    Код_пассажира INT AUTO_INCREMENT PRIMARY KEY,
    Фамилия VARCHAR(50) NOT NULL,
    Имя VARCHAR(50) NOT NULL,
    Отчество VARCHAR(50),
    Номер_паспорта VARCHAR(30) NOT NULL UNIQUE,
    Телефон VARCHAR(30)
) ENGINE=InnoDB;

CREATE TABLE Билеты (
    Код_билета INT AUTO_INCREMENT PRIMARY KEY,
    Код_пассажира INT NOT NULL,
    Код_рейса INT NOT NULL,
    Дата_покупки DATETIME,
    Стоимость DECIMAL(10,2) NOT NULL,
    Номер_места VARCHAR(10),
    CONSTRAINT FK_Билет_Пассажир
        FOREIGN KEY (Код_пассажира)
        REFERENCES Пассажиры (Код_пассажира)
        ON UPDATE CASCADE
        ON DELETE RESTRICT,
    CONSTRAINT FK_Билет_Рейс
        FOREIGN KEY (Код_рейса)
        REFERENCES Рейсы (Код_рейса)
        ON UPDATE CASCADE
        ON DELETE RESTRICT,
    CONSTRAINT UQ_Место_На_Рейсе
        UNIQUE (Код_рейса, Номер_места)
) ENGINE=InnoDB;

-- ЗАПРОС 1. Доход каждого рейса по проданным билетам.
SELECT
    Р.Код_рейса,
    Р.Номер_рейса,
    COALESCE(SUM(Б.Стоимость), 0) AS Доход_рейса
FROM Рейсы AS Р
LEFT JOIN Билеты AS Б ON Р.Код_рейса = Б.Код_рейса
GROUP BY Р.Код_рейса, Р.Номер_рейса;

-- ЗАПРОС 2. Дата окончания срока эксплуатации самолёта.
SELECT
    Код_самолета,
    Модель,
    DATE_ADD(Дата_выпуска, INTERVAL Срок_эксплуатации YEAR)
        AS Дата_окончания_эксплуатации
FROM Самолёты;

-- ЗАПРОС 3. Список пассажиров каждого рейса.
SELECT
    Р.Номер_рейса,
    П.Фамилия,
    П.Имя,
    Б.Номер_места
FROM Рейсы AS Р
JOIN Билеты AS Б ON Р.Код_рейса = Б.Код_рейса
JOIN Пассажиры AS П ON Б.Код_пассажира = П.Код_пассажира;

-- ВАЖНО:
-- Внешний ключ гарантирует, что у каждого рейса есть существующий маршрут.
-- Но наличие хотя бы одного рейса для каждого маршрута нужно дополнительно
-- контролировать запросом или логикой приложения.
