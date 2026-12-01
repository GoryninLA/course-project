# MySQL Audit System

A course project on designing and implementing a full data-change audit system for a relational database. The system automatically captures every `INSERT`, `UPDATE` and `DELETE` operation on business tables, stores old and new values, and supports reporting and archival of audit history.

## Problem

Most DBMS provide built-in logging (binary log, general log, pgAudit), but they do not store old/new values in a queryable, business-friendly form and are hard to adapt to a specific schema. The goal of this project was to build a custom audit system tailored to a real business domain — an electronics retailer ("TechnoMarket") — with automatic change tracking, reporting views, and cold-storage archival.

## Features

- Automatic change tracking via MySQL triggers (`AFTER INSERT`, `AFTER UPDATE`, `AFTER DELETE`)
- Storage of old and new row values, operation type, user, and timestamp
- Immutable audit log (write-only, protected from edits and deletes)
- SQL views for reporting: change history per record, per user, per period
- Indexing and query optimization for large audit tables
- Transactional integrity (ACID) between source tables and the audit log
- Concept for archiving old audit records to MongoDB

## Tech Stack

- **MySQL** — main database, triggers, views, indexes
- **SQL** — DDL, DML, stored logic
- **MongoDB** — archival storage (concept / prototype)
- **ER modeling** — conceptual and logical schema design
- **Python** *(optional — if you used it for testing/scripts)*

## Database Schema (core entities)

| Entity | Description |
|---|---|
| `products` | Product catalog |
| `clients` | Customers |
| `employees` | Company staff |
| `orders` | Customer orders |
| `order_items` | Order line items |
| `audit_log` | Central audit table for all changes |

## How It Works

1. A user performs `INSERT` / `UPDATE` / `DELETE` on a business table.
2. A MySQL trigger fires and writes a record to `audit_log` with:
   - table name
   - operation type
   - old and new values (JSON / column-level)
   - user ID and timestamp
3. Reports are generated via SQL views.
4. Old audit records can be moved to MongoDB for long-term storage.

## Results

- Audit triggers capture 100% of `INSERT` / `UPDATE` / `DELETE` operations
- Query performance validated on large datasets (see report, ch. 6–7)
- Reporting views reduce time to answer audit questions from manual queries to a single `SELECT`

## What I Learned

- Designing ER models and translating them into a normalized relational schema
- Writing MySQL triggers with old/new value capture
- Optimizing audit queries with indexes and analyzing execution plans
- Ensuring ACID properties for audit operations
- Designing a hybrid SQL + NoSQL architecture for hot/cold data

## Author

**Leonid Gorynin** — Business Informatics student, RANEPA  
[GitHub](https://github.com/GoryninLA) · goryninl@bk.ru
