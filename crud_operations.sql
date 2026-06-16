-- ============================================================
-- LIBRARY MANAGEMENT SYSTEM — CRUD Operations (crud_operations.sql)
-- ============================================================
USE LibraryDB;

-- ==================================================
-- ██████  CREATE (INSERT) Operations
-- ==================================================

-- C1: Add a new publisher
INSERT INTO publishers (name, country, email, phone)
VALUES ('Tata McGraw-Hill', 'India', 'info@tatamgh.com', '+91-11-66671111');

-- C2: Add a new category
INSERT INTO categories (name, description)
VALUES ('Philosophy', 'Ethics, logic, metaphysics and epistemology');

-- C3: Register a new member
INSERT INTO members (first_name, last_name, email, phone, membership_type, membership_start, membership_end)
VALUES ('Ananya', 'Desai', 'ananya.desai@email.com', '+91-9011234567', 'Student', '2026-06-16', '2028-06-15');

-- C4: Add a new book
INSERT INTO books (isbn, title, publisher_id, category_id, publication_year, edition, total_copies, available_copies, shelf_location)
VALUES ('978-0-13-468599-1', 'The Pragmatic Programmer', 1, 1, 2019, '2nd', 3, 3, 'A-107');

-- C5: Add a new author
INSERT INTO authors (first_name, last_name, nationality, birth_year)
VALUES ('David', 'Thomas', 'British', 1956);

-- C6: Link new author to new book (Many-to-Many)
INSERT INTO book_authors (book_id, author_id, role)
VALUES (
    (SELECT book_id FROM books WHERE isbn = '978-0-13-468599-1'),
    (SELECT author_id FROM authors WHERE last_name = 'Thomas' AND first_name = 'David'),
    'Primary'
);

-- C7: Issue a book (create a loan)
INSERT INTO loans (book_id, member_id, staff_id, issue_date, due_date)
VALUES (
    (SELECT book_id FROM books WHERE isbn = '978-0-13-468599-1'),
    (SELECT member_id FROM members WHERE email = 'ananya.desai@email.com'),
    2,
    CURRENT_DATE,
    DATE_ADD(CURRENT_DATE, INTERVAL 14 DAY)
);

-- C8: Make a reservation
INSERT INTO reservations (book_id, member_id, expiry_date)
VALUES (
    1,
    (SELECT member_id FROM members WHERE email = 'ananya.desai@email.com'),
    DATE_ADD(NOW(), INTERVAL 7 DAY)
);


-- ==================================================
-- ██████  READ (SELECT) Operations
-- ==================================================

-- R1: View full book catalog with authors and categories
SELECT * FROM book_catalog_view;

-- R2: View all active/overdue loans
SELECT * FROM active_loans_view;

-- R3: Search books by title keyword
SELECT book_id, isbn, title, edition, available_copies, shelf_location
FROM books
WHERE title LIKE '%Algorithm%';

-- R4: List all members with their membership status
SELECT member_id,
       CONCAT(first_name,' ', last_name) AS full_name,
       email, membership_type, status,
       membership_start, membership_end
FROM members
ORDER BY membership_type;

-- R5: Check all unpaid fines with member info
SELECT
    f.fine_id,
    CONCAT(m.first_name,' ',m.last_name) AS member_name,
    m.email,
    b.title AS book_title,
    f.fine_amount,
    f.reason,
    f.issued_date
FROM fines f
JOIN members m ON f.member_id = m.member_id
JOIN loans   l ON f.loan_id   = l.loan_id
JOIN books   b ON l.book_id   = b.book_id
WHERE f.paid = FALSE
ORDER BY f.fine_amount DESC;

-- R6: Most borrowed books (Top 5)
SELECT
    b.title,
    COUNT(l.loan_id) AS times_borrowed
FROM loans l
JOIN books b ON l.book_id = b.book_id
GROUP BY b.book_id, b.title
ORDER BY times_borrowed DESC
LIMIT 5;

-- R7: Books available for borrowing right now
SELECT title, isbn, available_copies, shelf_location, category
FROM book_catalog_view
WHERE available_copies > 0
ORDER BY category, title;

-- R8: Members who have overdue books
SELECT DISTINCT
    m.member_id,
    CONCAT(m.first_name,' ',m.last_name) AS member_name,
    m.email,
    m.phone
FROM loans l
JOIN members m ON l.member_id = m.member_id
WHERE l.status = 'Overdue';

-- R9: Get loan history for a specific member
SELECT
    b.title, l.issue_date, l.due_date, l.return_date, l.status
FROM loans l
JOIN books b ON l.book_id = b.book_id
WHERE l.member_id = 1
ORDER BY l.issue_date DESC;

-- R10: List all staff and their roles
SELECT CONCAT(first_name,' ',last_name) AS name, role, hire_date, salary
FROM staff
ORDER BY role, hire_date;

-- R11: Category-wise book count
SELECT c.name AS category, COUNT(b.book_id) AS total_books, SUM(b.available_copies) AS available
FROM categories c
LEFT JOIN books b ON c.category_id = b.category_id
GROUP BY c.category_id, c.name
ORDER BY total_books DESC;

-- R12: Pending reservations with book & member details
SELECT
    r.reservation_id,
    b.title AS book_title,
    CONCAT(m.first_name,' ',m.last_name) AS member_name,
    r.reserved_date,
    r.expiry_date,
    r.status
FROM reservations r
JOIN books   b ON r.book_id   = b.book_id
JOIN members m ON r.member_id = m.member_id
WHERE r.status = 'Pending'
ORDER BY r.reserved_date;


-- ==================================================
-- ██████  UPDATE Operations
-- ==================================================

-- U1: Return a book (mark loan as returned + restore copy count)
UPDATE loans
SET return_date = CURRENT_DATE,
    status      = 'Returned'
WHERE loan_id = 1;                    -- loan that was overdue

UPDATE books
SET available_copies = available_copies + 1
WHERE book_id = (SELECT book_id FROM loans WHERE loan_id = 1);

-- U2: Pay a fine
UPDATE fines
SET paid      = TRUE,
    paid_date = CURRENT_DATE
WHERE fine_id = 1;

-- U3: Suspend a member
UPDATE members
SET status = 'Suspended'
WHERE member_id = 5;

-- U4: Update book shelf location
UPDATE books
SET shelf_location = 'A-108'
WHERE isbn = '978-0-07-352332-3';

-- U5: Update member contact info
UPDATE members
SET phone = '+91-9999999999',
    email = 'arjun.kapoor.new@email.com'
WHERE member_id = 1;

-- U6: Mark overdue loans (automated update — run periodically)
UPDATE loans
SET status = 'Overdue'
WHERE status = 'Active'
  AND due_date < CURRENT_DATE
  AND return_date IS NULL;

-- U7: Increase total copies for a popular book
UPDATE books
SET total_copies     = total_copies + 2,
    available_copies = available_copies + 2
WHERE isbn = '978-0-262-03384-8';   -- CLRS

-- U8: Expire old reservations
UPDATE reservations
SET status = 'Expired'
WHERE status = 'Pending'
  AND expiry_date < NOW();


-- ==================================================
-- ██████  DELETE Operations
-- ==================================================

-- D1: Cancel a reservation
DELETE FROM reservations
WHERE reservation_id = 4;

-- D2: Remove an expired/inactive member (no active loans)
DELETE FROM members
WHERE member_id = 8                      -- Divya Bhatia — Expired
  AND member_id NOT IN (
      SELECT DISTINCT member_id FROM loans WHERE status = 'Active'
  );

-- D3: Remove a book that is no longer in the library
DELETE FROM books
WHERE isbn = '978-0-13-110362-7'
  AND available_copies = total_copies;   -- All copies in, none borrowed

-- D4: Delete a staff record (only if no loans were processed by them)
-- (Safe delete — only removes if no associated loans)
DELETE FROM staff
WHERE staff_id = 5
  AND staff_id NOT IN (
      SELECT DISTINCT staff_id FROM loans WHERE staff_id IS NOT NULL
  );


-- ==================================================
-- ██████  ADVANCED QUERIES (Bonus for Panel)
-- ==================================================

-- AQ1: Members with outstanding fines greater than ₹10
SELECT
    CONCAT(m.first_name,' ',m.last_name) AS member,
    SUM(f.fine_amount) AS total_due
FROM fines f
JOIN members m ON f.member_id = m.member_id
WHERE f.paid = FALSE
GROUP BY m.member_id, member
HAVING total_due > 10
ORDER BY total_due DESC;

-- AQ2: Books never borrowed (possibly understocked or unpopular)
SELECT b.book_id, b.title, b.isbn
FROM books b
LEFT JOIN loans l ON b.book_id = l.book_id
WHERE l.loan_id IS NULL;

-- AQ3: Member activity summary
SELECT
    m.member_id,
    CONCAT(m.first_name,' ',m.last_name) AS member,
    m.membership_type,
    COUNT(l.loan_id)                           AS total_loans,
    SUM(CASE WHEN l.status='Active'   THEN 1 ELSE 0 END) AS active,
    SUM(CASE WHEN l.status='Returned' THEN 1 ELSE 0 END) AS returned,
    SUM(CASE WHEN l.status='Overdue'  THEN 1 ELSE 0 END) AS overdue,
    COALESCE(SUM(f.fine_amount),0)             AS total_fines
FROM members m
LEFT JOIN loans l  ON m.member_id = l.member_id
LEFT JOIN fines f  ON l.loan_id   = f.loan_id
GROUP BY m.member_id, member, m.membership_type
ORDER BY total_loans DESC;

-- AQ4: Staff performance — books issued per staff member
SELECT
    CONCAT(s.first_name,' ',s.last_name) AS staff_name,
    s.role,
    COUNT(l.loan_id) AS books_issued
FROM staff s
LEFT JOIN loans l ON s.staff_id = l.staff_id
GROUP BY s.staff_id, staff_name, s.role
ORDER BY books_issued DESC;

-- AQ5: Books with low availability (< 30% copies available)
SELECT
    title, isbn, total_copies, available_copies,
    ROUND((available_copies / total_copies) * 100, 1) AS availability_pct
FROM books
WHERE (available_copies / total_copies) < 0.30
ORDER BY availability_pct ASC;
