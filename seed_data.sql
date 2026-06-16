-- ============================================================
-- LIBRARY MANAGEMENT SYSTEM — Sample Data (seed_data.sql)
-- ============================================================
USE LibraryDB;

-- ── Publishers ──────────────────────────────────────────────
INSERT INTO publishers (name, country, email, phone) VALUES
('Pearson Education',      'USA',      'info@pearson.com',    '+1-800-922-0579'),
('Oxford University Press','UK',       'info@oup.com',        '+44-1865-556767'),
('McGraw-Hill',            'USA',      'cs@mheducation.com',  '+1-800-338-3987'),
('Penguin Random House',   'USA',      'info@penguinrh.com',  '+1-212-366-2000'),
('HarperCollins',          'USA',      'info@harpercollins.com','+1-212-207-7000'),
('Wiley',                  'USA',      'info@wiley.com',      '+1-201-748-6000'),
('Springer',               'Germany',  'info@springer.com',   '+49-6221-345-0'),
('O\'Reilly Media',        'USA',      'info@oreilly.com',    '+1-707-827-7000');

-- ── Categories ──────────────────────────────────────────────
INSERT INTO categories (name, description) VALUES
('Computer Science',  'Programming, algorithms, databases, AI/ML'),
('Mathematics',       'Calculus, algebra, statistics, discrete math'),
('Literature',        'Novels, poetry, drama, classic literature'),
('Science',           'Physics, chemistry, biology, earth science'),
('History',           'World history, ancient civilizations, modern era'),
('Self-Help',         'Personal development, productivity, mindset'),
('Business',          'Management, economics, entrepreneurship'),
('Medicine',          'Anatomy, pharmacology, clinical sciences');

-- ── Authors ──────────────────────────────────────────────────
INSERT INTO authors (first_name, last_name, nationality, birth_year, email) VALUES
('Abraham',    'Silberschatz',  'American',   1952, 'silberschatz@yale.edu'),
('Henry',      'Korth',         'American',   1954, 'korth@lehigh.edu'),
('S.',         'Sudarshan',     'Indian',      1966, 'sudarshan@iitb.ac.in'),
('George',     'Orwell',        'British',     1903, NULL),
('Harper',     'Lee',           'American',   1926, NULL),
('J.K.',       'Rowling',       'British',     1965, NULL),
('Donald',     'Knuth',         'American',   1938, 'knuth@stanford.edu'),
('Thomas',     'Cormen',        'American',   1956, 'cormen@dartmouth.edu'),
('Charles',    'Leiserson',     'American',   1953, 'leiserson@mit.edu'),
('Ronald',     'Rivest',        'American',   1947, 'rivest@mit.edu'),
('Clifford',   'Stein',         'American',   1965, 'stein@columbia.edu'),
('James',      'Stewart',       'Canadian',   1941, NULL),
('Stephen',    'Hawking',       'British',     1942, NULL),
('Dale',       'Carnegie',      'American',   1888, NULL),
('Robert',     'Martin',        'American',   1952, 'unclebob@cleancoder.com');

-- ── Books ────────────────────────────────────────────────────
INSERT INTO books (isbn, title, publisher_id, category_id, publication_year, edition, total_copies, available_copies, shelf_location) VALUES
('978-0-07-352332-3', 'Database System Concepts',       3, 1, 2019, '7th', 5, 3, 'A-101'),
('978-0-13-110362-7', 'The C Programming Language',     1, 1, 1988, '2nd', 4, 4, 'A-102'),
('978-0-262-03384-8', 'Introduction to Algorithms',     7, 1, 2009, '3rd', 6, 2, 'A-103'),
('978-0-00-716023-0', '1984',                            5, 3, 1949, '1st', 7, 7, 'C-201'),
('978-0-06-112008-4', 'To Kill a Mockingbird',           5, 3, 1960, '1st', 5, 5, 'C-202'),
('978-0-439-70818-8', 'Harry Potter & the Philosopher''s Stone', 4, 3, 1997, '1st', 8, 6, 'C-203'),
('978-0-201-89683-1', 'The Art of Computer Programming',1, 1, 2011, '4th', 3, 3, 'A-104'),
('978-0-13-235088-4', 'Clean Code',                     1, 1, 2008, '1st', 4, 4, 'A-105'),
('978-0-538-49785-3', 'Calculus: Early Transcendentals',3, 2, 2015, '8th', 6, 5, 'B-101'),
('978-0-553-38016-3', 'A Brief History of Time',        4, 4, 1988, '1st', 5, 5, 'D-101'),
('978-0-671-72765-9', 'How to Win Friends and Influence People', 5, 6, 1936, '1st', 6, 6, 'E-101'),
('978-0-470-12741-5', 'Database Design for Mere Mortals',6, 1, 2013, '3rd', 3, 2, 'A-106');

-- ── Book-Authors (M:N) ────────────────────────────────────────
INSERT INTO book_authors (book_id, author_id, role) VALUES
(1,  1, 'Primary'),    -- Database System Concepts → Silberschatz
(1,  2, 'Co-author'),  -- Korth
(1,  3, 'Co-author'),  -- Sudarshan
(2,  10,'Primary'),    -- C Lang → Rivest (just example reuse)
(3,  8, 'Primary'),    -- CLRS → Cormen
(3,  9, 'Co-author'),  -- Leiserson
(3,  10,'Co-author'),  -- Rivest
(3,  11,'Co-author'),  -- Stein
(4,  4, 'Primary'),    -- 1984 → Orwell
(5,  5, 'Primary'),    -- TKAM → Lee
(6,  6, 'Primary'),    -- HP → Rowling
(7,  7, 'Primary'),    -- TAOCP → Knuth
(8,  15,'Primary'),    -- Clean Code → Robert Martin
(9,  12,'Primary'),    -- Calculus → Stewart
(10, 13,'Primary'),    -- Brief History → Hawking
(11, 14,'Primary'),    -- How to Win Friends → Carnegie
(12, 1, 'Editor');     -- DB Design

-- ── Staff ────────────────────────────────────────────────────
INSERT INTO staff (first_name, last_name, email, phone, role, hire_date, salary) VALUES
('Priya',  'Sharma',   'priya.sharma@library.org',  '+91-9876543210', 'Manager',    '2018-03-15', 75000.00),
('Rahul',  'Mehta',    'rahul.mehta@library.org',   '+91-9812345678', 'Librarian',  '2020-07-01', 45000.00),
('Anjali', 'Singh',    'anjali.singh@library.org',  '+91-9823456789', 'Assistant',  '2021-01-10', 35000.00),
('Vikram', 'Nair',     'vikram.nair@library.org',   '+91-9834567890', 'Librarian',  '2019-05-20', 48000.00),
('Sneha',  'Patel',    'sneha.patel@library.org',   '+91-9845678901', 'Admin',      '2022-03-01', 40000.00);

-- ── Members ──────────────────────────────────────────────────
INSERT INTO members (first_name, last_name, email, phone, membership_type, membership_start, membership_end, status) VALUES
('Arjun',    'Kapoor',   'arjun.kapoor@email.com',   '+91-9001234567', 'Student',  '2024-01-01', '2026-12-31', 'Active'),
('Meera',    'Iyer',     'meera.iyer@email.com',     '+91-9002345678', 'Faculty',  '2023-06-15', '2027-06-14', 'Active'),
('Rohan',    'Gupta',    'rohan.gupta@email.com',    '+91-9003456789', 'Student',  '2024-03-10', '2026-03-09', 'Active'),
('Kavya',    'Reddy',    'kavya.reddy@email.com',    '+91-9004567890', 'Premium',  '2023-01-01', '2027-12-31', 'Active'),
('Aditya',   'Kumar',    'aditya.kumar@email.com',   '+91-9005678901', 'Public',   '2025-01-01', '2026-12-31', 'Active'),
('Preethi',  'Nair',     'preethi.nair@email.com',   '+91-9006789012', 'Student',  '2024-09-01', '2026-08-31', 'Active'),
('Manish',   'Joshi',    'manish.joshi@email.com',   '+91-9007890123', 'Faculty',  '2022-08-01', '2025-07-31', 'Suspended'),
('Divya',    'Bhatia',   'divya.bhatia@email.com',   '+91-9008901234', 'Public',   '2024-11-01', '2025-10-31', 'Expired'),
('Nikhil',   'Verma',    'nikhil.verma@email.com',   '+91-9009012345', 'Student',  '2025-01-15', '2027-01-14', 'Active'),
('Sanya',    'Malhotra', 'sanya.malhotra@email.com', '+91-9010123456', 'Premium',  '2024-06-01', '2028-05-31', 'Active');

-- ── Loans ────────────────────────────────────────────────────
INSERT INTO loans (book_id, member_id, staff_id, issue_date, due_date, return_date, status) VALUES
(1,  1, 2, '2026-06-01', '2026-06-15', NULL,         'Overdue'),
(3,  2, 2, '2026-05-20', '2026-06-03', '2026-06-03', 'Returned'),
(4,  3, 3, '2026-06-10', '2026-06-24', NULL,         'Active'),
(6,  4, 4, '2026-06-05', '2026-06-19', NULL,         'Overdue'),
(8,  5, 2, '2026-06-12', '2026-06-26', NULL,         'Active'),
(10, 6, 3, '2026-05-25', '2026-06-08', '2026-06-07', 'Returned'),
(2,  9, 4, '2026-06-14', '2026-06-28', NULL,         'Active'),
(9,  10,2, '2026-06-01', '2026-06-15', NULL,         'Overdue'),
(11, 1, 3, '2026-05-15', '2026-05-29', '2026-05-28', 'Returned'),
(5,  2, 2, '2026-06-13', '2026-06-27', NULL,         'Active');

-- ── Fines ─────────────────────────────────────────────────────
INSERT INTO fines (loan_id, member_id, fine_amount, reason, issued_date, paid_date, paid) VALUES
(1, 1, 10.00, 'Overdue', '2026-06-16', NULL,         FALSE),
(4, 4, 14.00, 'Overdue', '2026-06-16', NULL,         FALSE),
(8, 10, 7.00, 'Overdue', '2026-06-16', NULL,         FALSE);

-- ── Reservations ─────────────────────────────────────────────
INSERT INTO reservations (book_id, member_id, reserved_date, expiry_date, status) VALUES
(1,  3, '2026-06-15 10:00:00', '2026-06-22 10:00:00', 'Pending'),
(3,  5, '2026-06-14 14:00:00', '2026-06-21 14:00:00', 'Pending'),
(6,  9, '2026-06-10 09:00:00', '2026-06-17 09:00:00', 'Pending'),
(1,  6, '2026-06-01 11:00:00', '2026-06-08 11:00:00', 'Expired');
