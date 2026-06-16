# 📚 Library Management System — DBMS Project

> **Normalized Relational Database | MySQL | 3NF | CRUD Operations**

---

## 🗂️ Project Files

| File | Purpose |
|------|---------|
| `schema.sql` | Database schema (CREATE statements, views, indexes) |
| `seed_data.sql` | Sample data for all 10 tables |
| `crud_operations.sql` | Full CRUD + Advanced queries |
| `index.html` | Interactive web dashboard |
| `styles.css` | Dashboard styling |
| `app.js` | Dashboard interactivity |

---

## ⚡ How to Run (Step-by-Step)

### Prerequisites
- MySQL 8.0+ (or XAMPP / WAMP / MySQL Workbench)

### Step 1 — Start MySQL
```bash
# If using XAMPP: Start Apache + MySQL from XAMPP Control Panel
# If using MySQL directly:
mysql -u root -p
```

### Step 2 — Run Schema
```sql
SOURCE C:/Users/User/OneDrive/Desktop/DBMS_project/schema.sql;
```
*Or in MySQL Workbench: File → Open SQL Script → Run*

### Step 3 — Insert Sample Data
```sql
SOURCE C:/Users/User/OneDrive/Desktop/DBMS_project/seed_data.sql;
```

### Step 4 — Run CRUD Operations
```sql
SOURCE C:/Users/User/OneDrive/Desktop/DBMS_project/crud_operations.sql;
```

### Step 5 — Open Web Dashboard
Just double-click `index.html` to open in your browser.
*(No server needed — it's pure HTML/CSS/JS)*

---

## 🏗️ Database Schema Overview

### Tables (10 total)

| Table | Type | Description |
|-------|------|-------------|
| `publishers` | Lookup | Book publisher details |
| `categories` | Lookup | Book genre/category |
| `books` | Core Entity | Main book catalog |
| `authors` | Core Entity | Author information |
| `book_authors` | Junction (M:N) | Books ↔ Authors relationship |
| `members` | Core Entity | Library card holders |
| `staff` | Core Entity | Library employees |
| `loans` | Transaction | Book borrowing records |
| `fines` | Dependent | Overdue/lost book penalties |
| `reservations` | Transaction | Book hold requests |

### Views (2)
- `book_catalog_view` — Full catalog with authors + publisher + category
- `active_loans_view` — Active/overdue loans with member & book info

---

## 📐 Normalization Proof

### 1NF — Atomic Values
- No multi-valued columns. Authors stored in separate `authors` table.
- Junction table `book_authors` handles multiple authors per book.
- All attributes are atomic and single-valued.

### 2NF — No Partial Dependencies
- All non-key attributes fully depend on the primary key.
- `book_authors(book_id, author_id)` has composite PK; only `role` depends on both.
- Book title moved out to `books` table — not partially dependent on author.

### 3NF — No Transitive Dependencies
- `publisher_name`, `publisher_country` extracted to `publishers` table.
- `category_description` extracted to `categories` table.
- No non-key attribute depends on another non-key attribute.

---

## 🔗 Entity Relationships

```
publishers ──(1:N)──► books ◄──(N:1)── categories
                        │
                       (1:N)
                        │
                      loans ◄──(N:1)── members
                        │               │
                       (1:1)           (1:N)
                        │               │
                      fines        reservations ◄── books
                        
books ◄──(M:N via book_authors)──► authors
loans ◄──(N:1)── staff
```

---

## 📋 CRUD Quick Reference

### CREATE
- `C1` — Register new member
- `C2` — Add new book
- `C3` — Issue a book (loan)
- `C4` — Create reservation

### READ
- `R1` — Full book catalog (via VIEW)
- `R2` — Active/overdue loans (via VIEW)
- `R3` — Search by title keyword
- `R4` — Unpaid fines report

### UPDATE
- `U1` — Return a book + restore copy count
- `U2` — Pay a fine
- `U3` — Batch mark overdue loans
- `U4` — Add more book copies

### DELETE
- `D1` — Cancel reservation
- `D2` — Remove expired member (safe delete)
- `D3` — Decommission a book

---

## 🧠 Advanced Queries

| Query | Concept |
|-------|---------|
| Top borrowed books | GROUP BY + COUNT + ORDER |
| Member activity summary | CASE + SUM + COALESCE |
| Low availability books | Arithmetic + WHERE filter |
| Books never borrowed | LEFT JOIN + IS NULL |
| Category statistics | LEFT JOIN + GROUP BY |
| Staff performance | LEFT JOIN + COUNT |

---

## 🛡️ Integrity Constraints

- **PRIMARY KEY** on all tables
- **FOREIGN KEY** with ON DELETE rules (CASCADE / RESTRICT / SET NULL)
- **UNIQUE** constraints on ISBN, email
- **CHECK** constraints (available_copies ≥ 0, due_date > issue_date)
- **ENUM** types for controlled values (status, role, membership_type)
- **Indexes** on frequently queried columns

---

## 📊 Sample Data

| Table | Records |
|-------|---------|
| publishers | 8 |
| categories | 8 |
| books | 12 |
| authors | 15 |
| book_authors | 17 |
| staff | 5 |
| members | 10 |
| loans | 10 |
| fines | 3 |
| reservations | 4 |
