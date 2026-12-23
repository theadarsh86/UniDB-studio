# UniDB Studio — Interactive University DBMS Workbench (26ECSC201)

A zero-backend, GitHub Pages–ready interactive web studio demonstrating **every major Database Management System (DBMS) concept** (Chapters 1–8, CO1–CO5) on a real, prebuilt **1,007-row BCNF University Database** running live in the browser via **SQLite WebAssembly (`sql.js`)**.

---

## Direct Reference Database Downloads

Visitors to this repository can download the prebuilt **1,007-record University Reference Database** directly in multiple formats:

| Format | File Path | Description |
| :--- | :--- | :--- |
| **SQLite Binary (`.sqlite`)** | [`database/university.sqlite`](database/university.sqlite) | Prebuilt SQLite 3 binary (9 BCNF tables, 1,007 rows, 4 Views, 5 Indexes, 1 Trigger) — open directly in DB Browser for SQLite or VS Code |
| **MySQL 8 SQL Dump (`.sql`)** | [`database/university_mysql.sql`](database/university_mysql.sql) | Ready for `mysql -u root -p < university_mysql.sql` or MySQL Workbench import |
| **SQLite SQL Dump (`.sql`)** | [`database/university_sqlite.sql`](database/university_sqlite.sql) | Complete SQLite DDL + DML script |
| **Complete JSON (`.json`)** | [`database/university_dataset.json`](database/university_dataset.json) | Full structured JSON dataset for NoSQL / API labs |
| **CSV Tables (`csv/`)** | [`database/csv/`](database/csv/) | Individual CSV exports for all 9 relational tables (`students.csv`, `enrollments.csv`, `courses.csv`, etc.) |

---

## Prebuilt University Schema Summary (1,007 Rows, BCNF)

| Table | Rows | Primary Key | Key Foreign Keys & Purpose |
| :--- | ---: | :--- | :--- |
| `departments` | 8 | `dept_id` | Academic departments, buildings, annual budgets |
| `classrooms` | 20 | `room_id` | Lecture halls, DBMS/OS/GPU labs, capacities |
| `professors` | 32 | `prof_id` | `dept_id` → `departments` (designations, salaries, research areas) |
| `courses` | 48 | `course_code` | `dept_id` → `departments` (includes `26ECSC201`, credits, semesters) |
| `prerequisites` | 35 | `(course_code, prereq_code)` | Self-referencing DAG of course prerequisites |
| `students` | 160 | `student_id` (unique `usn`) | `dept_id` → `departments` (CGPA, semester, city, scholarship tier) |
| `sections` | 64 | `section_id` | `course_code`, `prof_id`, `room_id` (class schedules & capacities) |
| `enrollments` | 480 | `enrollment_id` | `student_id`, `section_id` (attendance, ISA1/ISA2/TW&SL/ESA marks, grades) |
| `fee_accounts` | 160 | `account_id` | `student_id` (wallet balance, tuition due, scholarship credits for ACID lab) |

**Prebuilt Views:** `v_attendance_eligibility`, `v_department_analytics`, `v_student_transcript`, `v_honors_roll`  
**Prebuilt Indexes:** `idx_students_dept_cgpa`, `idx_students_city`, `idx_enrollments_student`, `idx_enrollments_grade`, `idx_professors_salary`  
**Prebuilt Trigger:** `trg_validate_attendance_insert`

---

## Complete Syllabus Coverage (Chapters 1–8)

1. **Ch 1 — Introduction & ER Model:** Interactive Elmasri-Navathe ER Diagram (strong/weak entities, cardinalities, composite/multivalued/derived attributes) + Three-Schema Architecture & Data Independence Explorer.
2. **Ch 2 — Relational Model & Relational Algebra:** 7-step ER-to-Relational Mapping walkthrough, Live Relational Algebra Evaluator (`σ, π, ⋈, ⟕, ⟖, ⟗, ∪, −, ∩, ×, ÷`) running on the 1,007-row DB, and Live Constraint Violation Sandbox (Domain, Entity, Key, Referential Integrity).
3. **Ch 3 — SQL Studio, CRUD & Query Optimization:** Full live SQLite WebAssembly IDE with 18+ syllabus presets, Visual CRUD Manager, Selinger Cost-Based Query Optimizer Tree Comparator, and real `EXPLAIN QUERY PLAN`.
4. **Ch 4 — Database Design & Normalization:** Live Update/Insert/Delete Anomaly demo (`UNI_FLAT` vs BCNF) + Full Algorithmic Functional Dependency Engine (Attribute Closure `X+`, Candidate/Super Keys, Minimal Cover, FD Equivalence, and Step-by-Step 1NF → 2NF → 3NF → BCNF Decomposition).
5. **Ch 5 — Data Organization, Indexing & Hashing:** Animated B+ Tree Visualizer (insert, search, node splits, range scans via leaf pointers), Live SQLite Index vs Full Scan Benchmark, and Hashing & Collision Resolution Simulator (Separate Chaining, Linear/Quadratic Probing, Double Hashing).
6. **Ch 6 — Transaction Processing:** Live ACID SQLite Transaction Transfer Lab with Crash/Rollback injection, Interactive Transaction State Machine, and Precedence Graph Serializability & Recoverability (Strict / Cascadeless / Recoverable) Analyzer.
7. **Ch 7 — Concurrency Control:** Interactive 2PL Simulator (Basic / Strict / Conservative 2PL, Lock Conversion, Wait-For Graph Deadlock Detection, Wait-Die/Wound-Wait) + Timestamp Ordering (TSO) Protocol Tracer.
8. **Ch 8 — NoSQL & CAP Theorem:** Live Polyglot Explorer over the University dataset across all 4 models (Key-Value Redis, Document MongoDB, Column-Family Cassandra, Interactive SVG Graph Neo4j) + 3-Node Distributed CAP Theorem Partition Simulator.

---

## 30-Second Deployment to GitHub Pages

1. Create a new public GitHub repository (e.g., `unidb-studio`).
2. Unzip `UniDB_Studio_GitHubPages.zip` and upload all files/folders directly to the repository root (`index.html` must sit at the root).
3. Go to **Settings → Pages → Build and deployment → Source: Deploy from a branch (`main` / `root`) → Save**.
4. Your interactive DBMS workbench will be live at `https://<your-username>.github.io/<repo-name>/` within ~60 seconds.
