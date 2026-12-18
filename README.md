# College Placement Analytics System

A relational database-centric **College Placement Analytics System** built with **PostgreSQL**, **SQL**, a lightweight **Node.js + Express** backend, and a clean, responsive **HTML/CSS/JavaScript** dashboard.

---

## 1. Project Introduction

The College Placement Analytics System helps a university's Training & Placement (T&P) Cell manage end-to-end campus recruitment workflows—from student profiles, skills, and company job openings to applications, multi-round interviews, and placement offers—while generating accurate, real-time placement analytics directly from PostgreSQL.

---

## 2. Problem Statement

Campus placement departments frequently manage student eligibility, company drives, interview rounds, and offers across disconnected spreadsheets, leading to:
- Duplicate applications and inconsistent eligibility checks.
- Misleading placement percentages caused by double-counting students who receive multiple job offers.
- Lack of visibility into interview-round bottlenecks, department-wise salary averages, and skill supply-vs-demand gaps.

---

## 3. Objectives

- Design and enforce a **3NF-normalized PostgreSQL relational schema** with strict `PRIMARY KEY`, `FOREIGN KEY`, `UNIQUE`, `NOT NULL`, `CHECK`, and `ON DELETE`/`ON UPDATE` constraints.
- Demonstrate practical SQL mastery across **basic, intermediate, and advanced SQL** (CTEs, window functions, `RANK`, `DENSE_RANK`, `ROW_NUMBER`, views, transactions, B-tree indexing, and `EXPLAIN ANALYZE`).
- Deliver **12 accurate placement analytics reports** handling `NULL` values, `NULLIF` division-by-zero protection, and `COUNT(DISTINCT student_id)` deduplication.
- Provide a clean, functional web dashboard connected directly to live PostgreSQL data (no hardcoded metrics).

---

## 4. Technology Stack

| Layer | Technology |
| --- | --- |
| Database | PostgreSQL (tested on PostgreSQL 18.6) |
| Database Administration | pgAdmin 4 / `psql` CLI |
| Query Language | SQL (PL/pgSQL & PostgreSQL Analytical SQL) |
| Backend API | Node.js + Express + `pg` (`node-postgres`) |
| Frontend UI | Semantic HTML5, CSS3, Vanilla JavaScript |
| Editor | Visual Studio Code |

---

## 5. Database Architecture & Project Structure

```text
college-placement-analytics/
├── README.md
├── .gitignore
├── database/
│   ├── 00_setup_all.sql                        # Master psql setup script (schema + indexes + seeds + verify)
│   ├── 01_departments.sql                      # Departments DDL + 6 departments seed
│   ├── 02_students.sql                         # Students DDL with CHECK & FK constraints
│   ├── 03_companies.sql                        # Companies DDL
│   ├── 04_job_openings.sql                     # Job Openings DDL
│   ├── 05_applications.sql                     # Applications DDL
│   ├── 06_interview_rounds.sql                 # Interview Rounds DDL
│   ├── 07_offers.sql                           # Offers DDL
│   ├── 08_skills.sql                           # Skills DDL
│   ├── 09_student_skills.sql                   # Student-Skills M:N composite PK table
│   ├── 09b_job_eligibility_and_skills.sql      # Normalized job_eligible_departments & job_required_skills
│   ├── 09c_indexes.sql                         # 24 targeted B-tree indexes
│   ├── 10_insert_companies.sql                 # 12 recruiting companies
│   ├── 11_insert_students.sql                  # 60 synthetic students across 2025/2026/2027 batches
│   ├── 12_insert_job_openings.sql              # 18 job openings (Open, Closed, On Hold)
│   ├── 13_insert_applications.sql              # 76 applications across all statuses
│   ├── 14_insert_interview_rounds.sql          # 83 interview rounds + current_round sync
│   ├── 15_insert_offers.sql                    # 37 offers (Accepted, Offered, Rejected, Withdrawn)
│   ├── 16_insert_skills.sql                    # 18 technical & soft skills
│   ├── 17_insert_student_skills.sql            # 127 student-skill mappings
│   ├── 17b_insert_job_eligibility_and_skills.sql # 60 dept eligibility + 41 required skill links
│   ├── 18_verify_database.sql                  # Schema & FK verification
│   ├── 19_department_placement_analysis.sql    # Department placement CTE query
│   ├── 20_company_hiring_analysis.sql          # Company hiring breakdown
│   ├── 21_top_students_analysis.sql            # Top performing students
│   ├── 22_interview_round_analysis.sql         # Round-name & type pass rates
│   ├── 23_salary_analysis.sql                  # Company salary stats
│   ├── 24_skills_demand_analysis.sql           # Student skill distribution
│   ├── 25_application_status_analysis.sql      # Application status breakdown
│   ├── 26_job_opening_analysis.sql             # Job opening funnel metrics
│   ├── 27_placement_trends.sql                 # Department + graduation year trends
│   ├── 28_student_performance.sql              # CGPA tier vs placement rate
│   ├── 29_company_salary_comparison.sql        # Company offer vs accepted salary comparison
│   ├── 30_final_dashboard_queries.sql          # Consolidated dashboard SQL queries
│   └── queries/
│       ├── 01_basic_queries.sql                # SELECT, WHERE, ORDER BY, DISTINCT, LIMIT, INSERT/UPDATE/DELETE
│       ├── 02_intermediate_queries.sql         # INNER/LEFT/RIGHT JOIN, GROUP BY, HAVING, Subqueries, CASE
│       ├── 03_advanced_queries.sql             # CTEs, Window functions, RANK, DENSE_RANK, ROW_NUMBER, Percentiles
│       ├── 04_views_and_transactions.sql       # 4 SQL Views + atomic BEGIN/COMMIT/SAVEPOINT/ROLLBACK demos
│       ├── 05_indexing_and_explain.sql         # Index catalog inspection + EXPLAIN ANALYZE plans
│       └── 06_placement_analytics_reports.sql  # All 12 core analytical placement reports
├── backend/
│   ├── .env.example
│   ├── package.json
│   └── src/
│       ├── db.js                               # PostgreSQL connection pool
│       ├── server.js                           # Express app, static UI, error handling
│       └── routes/
│           ├── analytics.js                    # /api/dashboard & /api/analytics endpoints
│           └── management.js                   # CRUD + search/filter endpoints for all entities
├── frontend/
│   ├── index.html                              # Responsive placement dashboard & management UI
│   ├── styles.css                              # Clean academic UI styling
│   └── app.js                                  # Live fetch integration & dynamic charts/tables
└── docs/
    └── database-design.md                      # Detailed schema, normalization, constraints & index docs
```

---

## 6. ER Diagram

```mermaid
erDiagram
    DEPARTMENTS ||--o{ STUDENTS : "belongs_to"
    STUDENTS ||--o{ APPLICATIONS : "submits"
    COMPANIES ||--o{ JOB_OPENINGS : "posts"
    JOB_OPENINGS ||--o{ APPLICATIONS : "receives"
    APPLICATIONS ||--o{ INTERVIEW_ROUNDS : "has"
    APPLICATIONS ||--o| OFFERS : "produces"
    STUDENTS ||--o{ STUDENT_SKILLS : "has"
    SKILLS ||--o{ STUDENT_SKILLS : "tagged_on"
    JOB_OPENINGS ||--o{ JOB_ELIGIBLE_DEPARTMENTS : "allows"
    DEPARTMENTS ||--o{ JOB_ELIGIBLE_DEPARTMENTS : "eligible_for"
    JOB_OPENINGS ||--o{ JOB_REQUIRED_SKILLS : "requires"
    SKILLS ||--o{ JOB_REQUIRED_SKILLS : "required_by"
```

---

## 7. Database Table Descriptions

| Table | Purpose | Primary Key |
| --- | --- | --- |
| `departments` | Academic departments (`CSE`, `ECE`, `AIML`, `ISE`, `ME`, `CE`) | `department_id` |
| `students` | Student profile, USN, email, CGPA, backlogs, graduation year | `student_id` |
| `companies` | Recruiting companies, industry, location, size | `company_id` |
| `job_openings` | Job roles, CGPA/backlog cutoffs, package (LPA), status | `job_id` |
| `applications` | Student applications per job (`UNIQUE(student_id, job_id)`) | `application_id` |
| `interview_rounds` | Multi-stage interview rounds & outcomes (`UNIQUE(application_id, round_number)`) | `round_id` |
| `offers` | Formal job offers (`UNIQUE(application_id)`, `Accepted`/`Offered`/`Rejected`/`Withdrawn`) | `offer_id` |
| `skills` | Master catalog of technical & soft skills | `skill_id` |
| `student_skills` | M:N student-skill mapping with proficiency level | `(student_id, skill_id)` |
| `job_eligible_departments` | Normalized 1NF M:N eligible departments per job opening | `(job_id, department_id)` |
| `job_required_skills` | Normalized M:N required skills per job opening | `(job_id, skill_id)` |

---

## 8. Relationship Explanations

- **1:N Relationships:** One department has many students; one company posts many job openings; one application progresses through many ordered interview rounds.
- **1:0..1 Relationship:** Each application can result in at most one offer (`offers.application_id` is `UNIQUE`).
- **M:N Relationships:** Students apply to many job openings (`applications`), students possess many skills (`student_skills`), job openings target many departments (`job_eligible_departments`), and job openings require many skills (`job_required_skills`).

See [docs/database-design.md](docs/database-design.md) for full normalization, `CHECK` constraints, `ON DELETE`/`ON UPDATE` rules, and indexing rationale.

---

## 9. SQL Concepts Demonstrated

Organized across `database/queries/`:
- **Basic (`01_basic_queries.sql`):** `SELECT`, `WHERE`, `ORDER BY`, `DISTINCT`, `LIMIT`, `INSERT`, `UPDATE`, `DELETE` (demonstrated safely inside rollback transactions).
- **Intermediate (`02_intermediate_queries.sql`):** `INNER JOIN`, `LEFT JOIN`, `RIGHT JOIN`, `GROUP BY`, `HAVING`, `COUNT`/`AVG`/`MIN`/`MAX`, correlated & `NOT EXISTS` subqueries, `CASE` expressions.
- **Advanced (`03_advanced_queries.sql`):** Multi-stage `WITH` CTEs, window functions (`OVER (PARTITION BY ...)`), `RANK()`, `DENSE_RANK()`, `ROW_NUMBER()`, cumulative sums, and `PERCENTILE_CONT` median/quartiles.
- **Views & Transactions (`04_views_and_transactions.sql`):** 4 reusable `CREATE OR REPLACE VIEW` objects and atomic `BEGIN` / `SAVEPOINT` / `COMMIT` / `ROLLBACK` workflows.
- **Indexing & Performance (`05_indexing_and_explain.sql`):** `pg_indexes` audit and `EXPLAIN ANALYZE` execution plans.

---

## 10. Analytics Features

Implemented in `database/queries/06_placement_analytics_reports.sql` and exposed via `/api/analytics` + the web UI:
1. Department-wise placement percentage (`COUNT(DISTINCT placed student_id) / NULLIF(COUNT(DISTINCT total student_id), 0)`).
2. Company-wise hiring statistics (openings, applications, offers, accepted hires, acceptance rate).
3. Average, minimum, and maximum salary packages (separating **Accepted Offers** from **All Extended Offers**).
4. Highest-paying companies ranked with `DENSE_RANK()`.
5. Students who have not received any offers (including unapplied students).
6. Students who received multiple offers with per-company offer breakdowns.
7. Application-to-selection and application-to-placement conversion rates.
8. Interview-round success rates (computed over completed rounds so `'Pending'` interviews do not skew pass rates).
9. Most demanded student skills (job requirement demand vs student supply vs placed-student possession).
10. Department-wise average, min, and max accepted salary packages.
11. Number of students placed and average salary by graduation year (`2025`, `2026`, `2027`).
12. Companies with the highest number of successful hires.

---

## 11. Installation Instructions

### Prerequisites
- **PostgreSQL 14+** (`psql` and server running on port `5432`)
- **Node.js 18+** and `npm`
- **pgAdmin 4** (optional, for GUI inspection)

### Step 1: Clone the Repository
```bash
git clone https://github.com/Dhashamireddy/college_placement_analytics-.git
cd college_placement_analytics-
```

### Step 2: Create & Populate the PostgreSQL Database
```bash
createdb college_placement
psql -d college_placement -v ON_ERROR_STOP=1 -f database/00_setup_all.sql
```

### Step 3: Run Analytical & Practice SQL Scripts (Optional Verification)
```bash
psql -d college_placement -v ON_ERROR_STOP=1 -f database/queries/01_basic_queries.sql
psql -d college_placement -v ON_ERROR_STOP=1 -f database/queries/02_intermediate_queries.sql
psql -d college_placement -v ON_ERROR_STOP=1 -f database/queries/03_advanced_queries.sql
psql -d college_placement -v ON_ERROR_STOP=1 -f database/queries/04_views_and_transactions.sql
psql -d college_placement -v ON_ERROR_STOP=1 -f database/queries/05_indexing_and_explain.sql
psql -d college_placement -v ON_ERROR_STOP=1 -f database/queries/06_placement_analytics_reports.sql
```

---

## 12. PostgreSQL and pgAdmin 4 Setup

To connect and inspect `college_placement` in **pgAdmin 4**:
1. Open **pgAdmin 4** and right-click **Servers** → **Register** → **Server...**
2. Under the **General** tab, set Name to `Local PostgreSQL`.
3. Under the **Connection** tab:
   - **Host name/address:** `localhost`
   - **Port:** `5432`
   - **Maintenance database:** `college_placement` (or `postgres`)
   - **Username:** your PostgreSQL role (e.g., `postgres` or your macOS username on Homebrew installs)
   - **Password:** your PostgreSQL password (if configured)
4. Click **Save**, then expand **Databases → college_placement → Schemas → public → Tables** (11 tables) and **Views** (4 analytical views after running `04_views_and_transactions.sql`).
5. Open **Tools → Query Tool** to run any file from `database/queries/` interactively or generate pgAdmin's visual **ERD** via right-click on `college_placement` → **ERD for Database**.

---

## 13. How to Run the Application

```bash
cd backend
cp .env.example .env   # Edit PGUSER / PGPASSWORD if needed
npm install
npm start
```

Then open **http://localhost:3000** in your browser.

---

## 14. Screenshots

- **Dashboard View:** Live KPI cards (`Total Students`, `Companies`, `Job Openings`, `Applications`, `Placed Students`, `Placement Rate`, `Avg Salary`) and 4 dynamic charts.
- **Analytics Reports View:** All 12 analytical reports rendered directly from PostgreSQL.
- **Management Views:** Interactive search, filtering, creation, status updates, and deletion for Students, Companies, Job Openings, Applications, Interview Rounds, and Offers.

---

## 15. Future Improvements

- Role-based authentication (Placement Officer, Student, Recruiter portals).
- Automated eligibility enforcement trigger/API check when students apply to job openings (`CGPA >= minimum_cgpa`, `backlogs <= maximum_backlogs`, and `department_id` in `job_eligible_departments`).
- CSV/PDF export of placement reports for annual accreditation audits.
- Placement drive calendar notifications and interview scheduling reminders.
