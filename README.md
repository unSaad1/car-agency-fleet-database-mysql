Car Agency Fleet Rental and Maintenance Database
A MySQL 8.0 relational database project designed for the Database Systems course at Nanjing University of Information Science & Technology (NUIST) (School of Computer Science — Computer Science and Technology).

Project Overview
This repository contains the complete SQL implementation, 26-page main course report, and 8-page verification and test appendix for car_agency_management, a Third Normal Form (3NF) fleet rental and maintenance database built with MySQL 8.0.44 (InnoDB, utf8mb4).

The schema models branch locations, employees, customers, vehicle categories, physical vehicles, multi-vehicle rental agreements, and maintenance records while enforcing conflict-free scheduling under concurrent access.

Repository Contents
File	Description
car_agency_management.sql	Complete, comment-free, DEFINER-free MySQL 8.0+ script (tables, constraints, triggers, procedures, seed data)
Car_Agency_Main_Report.pdf	26-page NUIST Database Systems Course Report with ER diagrams, SQL execution captures, and benchmarks
Car_Agency_Appendix_Verification_and_Test.pdf	8-page companion appendix covering Appendices A–F, verification logs (T01–T12), data dictionary, and management queries
mysql_verification_results.json	Raw verified output captured from MySQL 8.0.44 on macOS arm64
README.md	Project overview, setup instructions, and verification summary
Database Architecture
8 Normalized Tables (3NF): branches, employees, customers, vehicle_categories, vehicles, rentals, rental_items, maintenance_records
12 Enforced Foreign Keys: ON DELETE RESTRICT across operational parents and ON DELETE SET NULL for optional mechanic assignment
Domain & CHECK Constraints: Unique plate numbers, VINs, emails, driver licenses, and branch names/addresses; positive rates/capacities; valid time intervals (end_at > start_at); non-negative maintenance costs; resolved repairs requiring closed_at
3 Row-Locking Triggers: trg_rental_items_bi, trg_rental_items_bu, and trg_rentals_bu using FOR UPDATE and FOR SHARE to prevent overlapping active bookings (PENDING, CONFIRMED, ACTIVE) under half-open interval logic [start_at, end_at)
2 Stored Procedures:
sp_create_rental(...): Atomic multi-vehicle booking from a JSON array of vehicle IDs with full rollback on error
sp_monthly_vehicle_utilization(p_month_date): Boundary-clipped monthly booked hours, rental counts, and estimated revenue
Covering Secondary Index: idx_rental_item_vehicle (vehicle_id, rental_id) for fast vehicle-specific lookups (type = ref, Using index)
Quick Start (MySQL 8.0 / MySQL Workbench)
Open MySQL Workbench or the MySQL CLI connected to a MySQL 8.0+ server.
Run the script to create and populate car_agency_management:
SQL
复制
SOURCE car_agency_management.sql;
Run a sample monthly utilization report:
SQL
复制
USE car_agency_management;
CALL sp_monthly_vehicle_utilization('2026-11-01');
Test atomic multi-vehicle booking:
SQL
复制
CALL sp_create_rental(
  1, 2, 1, 1,
  '2027-05-01 09:00:00', '2027-05-03 09:00:00',
  'CONFIRMED', 'Weekend corporate rental', '[1, 3]', @new_rental_id
);
SELECT @new_rental_id;
Verification & Benchmark Summary
All checks were executed directly against MySQL Community Server 8.0.44 (macOS 15, arm64):

Seed Dataset (T01): 61 rows across 8 tables
Referential Audit (T02): 0 orphan relationships across all 12 foreign keys
Active Overlap Audit (T03): 0 conflicting active vehicle rentals
Monthly Utilization (T04, Nov 2026): 7 vehicles, 11 associations, 576.00 booked hours, $2,142.00 estimated revenue
Negative, Rollback & Concurrency Tests (T05–T12): All passed (overlap insert/update rejection, boundary-touch acceptance, FK/CHECK enforcement, multi-item rollback, reschedule clash rejection, and two-session concurrent booking contention)
10,000-Row EXPLAIN ANALYZE Benchmark: Lookup latency dropped from 1.71 ms (PRIMARY scan, 10,000 rows) to 0.0219 ms (idx_bench_vehicle covering lookup, 50 rows) — a 78.1× speedup
