-- ლექცია 33 — ბიბლიოთეკის წიგნები
-- ბაზა: lesson33

-- ===== ნაწილი 1 — ცხრილის შექმნა =====

DROP TABLE IF EXISTS books;

CREATE TABLE books (
    id       SERIAL PRIMARY KEY,
    title    VARCHAR(200)  NOT NULL,
    author   VARCHAR(100)  NOT NULL,
    year     SMALLINT,
    price    NUMERIC(6, 2) NOT NULL,
    in_stock BOOLEAN       NOT NULL DEFAULT TRUE
);

-- ===== ნაწილი 2 — მონაცემების ჩაწერა და წაკითხვა =====

-- 1. 6 წიგნი ერთი INSERT-ით
INSERT INTO books (title, author, year, price, in_stock) VALUES
    ('ვეფხისტყაოსანი',      'შოთა რუსთაველი',          1966, 25.00, TRUE),
    ('დათა თუთაშხია',       'ჭაბუა ამირეჯიბი',         1975, 32.50, TRUE),
    ('მთვარის მოტაცება',    'კონსტანტინე გამსახურდია', 1935, 28.90, FALSE),
    ('ჯაყოს ხიზნები',       'მიხეილ ჯავახიშვილი',      1925, 18.00, TRUE),
    ('Clean Code',          'Robert C. Martin',        2008, 89.99, TRUE),
    ('Python Crash Course', 'Eric Matthes',            2019, 75.50, FALSE);

-- 2. Fluent Python — წლისა და in_stock-ის გარეშე
INSERT INTO books (title, author, price)
VALUES ('Fluent Python', 'Luciano Ramalho', 95.00)
RETURNING id, year, in_stock;

-- 3. ყველა წიგნი, გამოცემის წლით დალაგებული
SELECT id, title, author, year, price, in_stock
FROM books
ORDER BY year;

-- ===== ნაწილი 3 — განახლება (UPDATE) =====

-- 1. Fluent Python-ს წელი 2015
SELECT id, title, year FROM books WHERE id = 7;

UPDATE books
SET year = 2015
WHERE id = 7
RETURNING id, title, year;

-- 2. 1980 წლამდე გამოცემულ წიგნებს ფასი -10%
SELECT title, price FROM books WHERE year < 1980;

UPDATE books
SET price = price * 0.9
WHERE year < 1980
RETURNING title, price;

-- 3. Python Crash Course მარაგში დაბრუნდა ახალი ფასით
SELECT * FROM books WHERE id = 6;

UPDATE books
SET in_stock = TRUE,
    price = 70.00
WHERE id = 6
RETURNING *;

-- ===== ნაწილი 4 — წაშლა (DELETE) და საბოლოო მდგომარეობა =====

-- 1. მარაგში არარსებული წიგნების წაშლა
SELECT id, title FROM books WHERE in_stock = FALSE;

DELETE FROM books
WHERE in_stock = FALSE
RETURNING id, title;

-- 2. დარჩენილი წიგნები id-ით დალაგებული
SELECT id, title, year, price, in_stock
FROM books
ORDER BY id;

-- ===== კითხვები =====

-- 1. რატომ აღმოჩნდა Fluent Python სიის ბოლოს?
--    მას წელი არ მივუთითეთ, ამიტომ year არის NULL. PostgreSQL-ში ზრდადობით (ASC)
--    დალაგებისას NULL მნიშვნელობები ნაგულისხმევად ბოლოში ხვდება (NULLS LAST),
--    რადგან NULL ითვლება ყველა რიცხვზე „დიდად“.

-- 2. რა მოხდებოდა, ფასდაკლების UPDATE-ში WHERE რომ დაგვავიწყებოდა?
--    ფასი 10%-ით ყველა წიგნს შეუმცირდებოდა (7-ვე მწკრივს), არა მხოლოდ 1980 წლამდე
--    გამოცემულებს. ამიტომ UPDATE/DELETE-მდე ჯერ SELECT-ით ვამოწმებთ იმავე WHERE-ს.

-- 3. წაშლის შემდეგ id = 3 აღარ არსებობს. ახალი წიგნი რომელ id-ს მიიღებს და რატომ?
--    ახალი წიგნი მიიღებს id = 8-ს. SERIAL იყენებს მიმდევრობას (sequence), რომელიც
--    მხოლოდ იზრდება და წაშლილ ნომრებს თავიდან არ იყენებს — ბოლოს გაცემული იყო 7.
