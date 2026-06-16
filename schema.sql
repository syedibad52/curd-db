-- ============================================================
-- LIBRARY MANAGEMENT SYSTEM — Normalized Database Schema
-- Normalization: 1NF → 2NF → 3NF
-- Author: DBMS Project
-- ============================================================

-- Drop database if exists (for fresh setup)
DROP DATABASE IF EXISTS LibraryDB;
CREATE DATABASE LibraryDB;
USE LibraryDB;

-- ============================================================
-- TABLE 1: publishers
-- Stores publisher details (extracted to avoid redundancy)
-- ============================================================
CREATE TABLE publishers (
    publisher_id   INT AUTO_INCREMENT PRIMARY KEY,
    name           VARCHAR(150) NOT NULL,
    country        VARCHAR(100),
    email          VARCHAR(150) UNIQUE,
    phone          VARCHAR(20),
    created_at     TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

-- ============================================================
-- TABLE 2: categories
-- Book genre/category lookup table
-- ============================================================
CREATE TABLE categories (
    category_id    INT AUTO_INCREMENT PRIMARY KEY,
    name           VARCHAR(100) NOT NULL UNIQUE,
    description    TEXT
);

-- ============================================================
-- TABLE 3: books
-- Core book entity (1 row per unique book title/edition)
-- ============================================================
CREATE TABLE books (
    book_id        INT AUTO_INCREMENT PRIMARY KEY,
    isbn           VARCHAR(20) NOT NULL UNIQUE,
    title          VARCHAR(255) NOT NULL,
    publisher_id   INT,
    category_id    INT,
    publication_year YEAR,
    edition        VARCHAR(20) DEFAULT '1st',
    language       VARCHAR(50) DEFAULT 'English',
    total_copies   INT NOT NULL DEFAULT 1,
    available_copies INT NOT NULL DEFAULT 1,
    shelf_location VARCHAR(50),
    created_at     TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    CONSTRAINT fk_book_publisher FOREIGN KEY (publisher_id) REFERENCES publishers(publisher_id) ON DELETE SET NULL,
    CONSTRAINT fk_book_category  FOREIGN KEY (category_id)  REFERENCES categories(category_id) ON DELETE SET NULL,
    CONSTRAINT chk_copies CHECK (available_copies >= 0 AND available_copies <= total_copies)
);

-- ============================================================
-- TABLE 4: authors
-- Author details (separate from books for M:N relationship)
-- ============================================================
CREATE TABLE authors (
    author_id      INT AUTO_INCREMENT PRIMARY KEY,
    first_name     VARCHAR(100) NOT NULL,
    last_name      VARCHAR(100) NOT NULL,
    nationality    VARCHAR(100),
    birth_year     YEAR,
    email          VARCHAR(150) UNIQUE,
    biography      TEXT,
    created_at     TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

-- ============================================================
-- TABLE 5: book_authors (Junction Table — M:N)
-- A book can have multiple authors; an author can write multiple books
-- ============================================================
CREATE TABLE book_authors (
    book_id        INT NOT NULL,
    author_id      INT NOT NULL,
    role           ENUM('Primary', 'Co-author', 'Editor', 'Translator') DEFAULT 'Primary',
    PRIMARY KEY (book_id, author_id),
    CONSTRAINT fk_ba_book   FOREIGN KEY (book_id)   REFERENCES books(book_id)   ON DELETE CASCADE,
    CONSTRAINT fk_ba_author FOREIGN KEY (author_id) REFERENCES authors(author_id) ON DELETE CASCADE
);

-- ============================================================
-- TABLE 6: members
-- Library card holders / registered members
-- ============================================================
CREATE TABLE members (
    member_id      INT AUTO_INCREMENT PRIMARY KEY,
    first_name     VARCHAR(100) NOT NULL,
    last_name      VARCHAR(100) NOT NULL,
    email          VARCHAR(150) NOT NULL UNIQUE,
    phone          VARCHAR(20),
    address        TEXT,
    membership_type ENUM('Student', 'Faculty', 'Public', 'Premium') DEFAULT 'Public',
    membership_start DATE NOT NULL DEFAULT (CURRENT_DATE),
    membership_end   DATE,
    status         ENUM('Active', 'Suspended', 'Expired') DEFAULT 'Active',
    created_at     TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

-- ============================================================
-- TABLE 7: staff
-- Library employees who manage operations
-- ============================================================
CREATE TABLE staff (
    staff_id       INT AUTO_INCREMENT PRIMARY KEY,
    first_name     VARCHAR(100) NOT NULL,
    last_name      VARCHAR(100) NOT NULL,
    email          VARCHAR(150) NOT NULL UNIQUE,
    phone          VARCHAR(20),
    role           ENUM('Librarian', 'Assistant', 'Admin', 'Manager') DEFAULT 'Librarian',
    hire_date      DATE,
    salary         DECIMAL(10,2),
    created_at     TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

-- ============================================================
-- TABLE 8: loans
-- Tracks book borrowing (issued → returned)
-- ============================================================
CREATE TABLE loans (
    loan_id        INT AUTO_INCREMENT PRIMARY KEY,
    book_id        INT NOT NULL,
    member_id      INT NOT NULL,
    staff_id       INT,                        -- Staff who issued the book
    issue_date     DATE NOT NULL DEFAULT (CURRENT_DATE),
    due_date       DATE NOT NULL,
    return_date    DATE,                       -- NULL means not yet returned
    status         ENUM('Active', 'Returned', 'Overdue', 'Lost') DEFAULT 'Active',
    created_at     TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    CONSTRAINT fk_loan_book   FOREIGN KEY (book_id)   REFERENCES books(book_id)   ON DELETE RESTRICT,
    CONSTRAINT fk_loan_member FOREIGN KEY (member_id) REFERENCES members(member_id) ON DELETE RESTRICT,
    CONSTRAINT fk_loan_staff  FOREIGN KEY (staff_id)  REFERENCES staff(staff_id)  ON DELETE SET NULL,
    CONSTRAINT chk_dates CHECK (due_date > issue_date)
);

-- ============================================================
-- TABLE 9: fines
-- Penalties for overdue / lost books (1:1 with loan)
-- ============================================================
CREATE TABLE fines (
    fine_id        INT AUTO_INCREMENT PRIMARY KEY,
    loan_id        INT NOT NULL UNIQUE,
    member_id      INT NOT NULL,
    fine_amount    DECIMAL(10,2) NOT NULL DEFAULT 0.00,
    reason         ENUM('Overdue', 'Lost', 'Damaged') DEFAULT 'Overdue',
    issued_date    DATE NOT NULL DEFAULT (CURRENT_DATE),
    paid_date      DATE,
    paid           BOOLEAN DEFAULT FALSE,
    CONSTRAINT fk_fine_loan   FOREIGN KEY (loan_id)   REFERENCES loans(loan_id)   ON DELETE CASCADE,
    CONSTRAINT fk_fine_member FOREIGN KEY (member_id) REFERENCES members(member_id) ON DELETE CASCADE
);

-- ============================================================
-- TABLE 10: reservations
-- Members can reserve books that are currently on loan
-- ============================================================
CREATE TABLE reservations (
    reservation_id INT AUTO_INCREMENT PRIMARY KEY,
    book_id        INT NOT NULL,
    member_id      INT NOT NULL,
    reserved_date  DATETIME DEFAULT CURRENT_TIMESTAMP,
    expiry_date    DATETIME,
    status         ENUM('Pending', 'Fulfilled', 'Cancelled', 'Expired') DEFAULT 'Pending',
    CONSTRAINT fk_res_book   FOREIGN KEY (book_id)   REFERENCES books(book_id)   ON DELETE CASCADE,
    CONSTRAINT fk_res_member FOREIGN KEY (member_id) REFERENCES members(member_id) ON DELETE CASCADE
);

-- ============================================================
-- INDEXES for query optimization
-- ============================================================
CREATE INDEX idx_books_isbn         ON books(isbn);
CREATE INDEX idx_books_title        ON books(title);
CREATE INDEX idx_loans_member       ON loans(member_id);
CREATE INDEX idx_loans_status       ON loans(status);
CREATE INDEX idx_loans_due_date     ON loans(due_date);
CREATE INDEX idx_members_email      ON members(email);
CREATE INDEX idx_members_status     ON members(status);
CREATE INDEX idx_fines_paid         ON fines(paid);
CREATE INDEX idx_reservations_status ON reservations(status);

-- ============================================================
-- VIEW: active_loans_view
-- Convenient view joining loans with member and book info
-- ============================================================
CREATE VIEW active_loans_view AS
SELECT
    l.loan_id,
    CONCAT(m.first_name, ' ', m.last_name) AS member_name,
    m.email AS member_email,
    b.title AS book_title,
    b.isbn,
    l.issue_date,
    l.due_date,
    DATEDIFF(CURRENT_DATE, l.due_date) AS days_overdue,
    l.status
FROM loans l
JOIN members m ON l.member_id = m.member_id
JOIN books   b ON l.book_id   = b.book_id
WHERE l.status IN ('Active', 'Overdue');

-- ============================================================
-- VIEW: book_catalog_view
-- Full book catalog with author and category info
-- ============================================================
CREATE VIEW book_catalog_view AS
SELECT
    b.book_id,
    b.isbn,
    b.title,
    b.edition,
    b.publication_year,
    b.language,
    b.shelf_location,
    b.total_copies,
    b.available_copies,
    c.name   AS category,
    p.name   AS publisher,
    GROUP_CONCAT(
        CONCAT(a.first_name, ' ', a.last_name)
        ORDER BY ba.role SEPARATOR ', '
    ) AS authors
FROM books b
LEFT JOIN categories  c  ON b.category_id  = c.category_id
LEFT JOIN publishers  p  ON b.publisher_id = p.publisher_id
LEFT JOIN book_authors ba ON b.book_id     = ba.book_id
LEFT JOIN authors      a  ON ba.author_id  = a.author_id
GROUP BY b.book_id, b.isbn, b.title, b.edition, b.publication_year,
         b.language, b.shelf_location, b.total_copies, b.available_copies,
         c.name, p.name;
