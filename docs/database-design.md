# Database Design Document — College Placement Analytics System

## 1. Overview

The College Placement Analytics System uses a normalized **PostgreSQL** relational database (`college_placement`) designed to manage campus recruitment operations and power accurate, non-misleading placement analytics.

The schema consists of **9 core domain tables** and **2 normalization junction tables** (`job_eligible_departments` and `job_required_skills`) for a total of **11 tables**, plus **4 analytical views** and **24 targeted B-tree indexes**.

---

## 2. Entity-Relationship (ER) Diagram

```mermaid
erDiagram
    DEPARTMENTS ||--o{ STUDENTS : "has"
    STUDENTS ||--o{ APPLICATIONS : "submits"
    COMPANIES ||--o{ JOB_OPENINGS : "posts"
    JOB_OPENINGS ||--o{ APPLICATIONS : "receives"
    APPLICATIONS ||--o{ INTERVIEW_ROUNDS : "undergoes"
    APPLICATIONS ||--o| OFFERS : "results_in"
    STUDENTS ||--o{ STUDENT_SKILLS : "possesses"
    SKILLS ||--o{ STUDENT_SKILLS : "assigned_to"
    JOB_OPENINGS ||--o{ JOB_ELIGIBLE_DEPARTMENTS : "restricts_to"
    DEPARTMENTS ||--o{ JOB_ELIGIBLE_DEPARTMENTS : "eligible_for"
    JOB_OPENINGS ||--o{ JOB_REQUIRED_SKILLS : "requires"
    SKILLS ||--o{ JOB_REQUIRED_SKILLS : "demanded_by"

    DEPARTMENTS {
        int department_id PK
        varchar department_name UK
        varchar department_code UK
    }

    STUDENTS {
        int student_id PK
        varchar usn UK
        varchar first_name
        varchar last_name
        varchar email UK
        varchar phone
        int department_id FK
        int graduation_year
        numeric cgpa
        int backlogs
        date enrollment_date
        timestamp created_at
    }

    COMPANIES {
        int company_id PK
        varchar company_name UK
        varchar industry
        varchar company_website
        varchar location
        varchar company_size
        timestamp created_at
    }

    JOB_OPENINGS {
        int job_id PK
        int company_id FK
        varchar job_title
        text job_description
        varchar job_location
        varchar employment_type
        numeric minimum_cgpa
        int maximum_backlogs
        numeric package_lpa
        date application_deadline
        varchar job_status
        timestamp created_at
    }

    APPLICATIONS {
        int application_id PK
        int student_id FK
        int job_id FK
        date application_date
        varchar application_status
        int current_round
        timestamp created_at
    }

    INTERVIEW_ROUNDS {
        int round_id PK
        int application_id FK
        int round_number
        varchar round_name
        varchar round_type
        date interview_date
        varchar round_status
        text feedback
    }

    OFFERS {
        int offer_id PK
        int application_id PK_FK_UK
        numeric offered_package_lpa
        date offer_date
        date joining_date
        varchar offer_status
        timestamp created_at
    }

    SKILLS {
        int skill_id PK
        varchar skill_name UK
        varchar skill_category
    }

    STUDENT_SKILLS {
        int student_id PK_FK
        int skill_id PK_FK
        varchar proficiency_level
        date acquired_date
    }

    JOB_ELIGIBLE_DEPARTMENTS {
        int job_id PK_FK
        int department_id PK_FK
    }

    JOB_REQUIRED_SKILLS {
        int job_id PK_FK
        int skill_id PK_FK
        boolean is_mandatory
    }
```

---

## 3. Entity Relationships & Cardinality

| Relationship | Cardinality | Implementation |
| --- | --- | --- |
| `departments` → `students` | One-to-Many (1:N) | `students.department_id` references `departments.department_id` |
| `companies` → `job_openings` | One-to-Many (1:N) | `job_openings.company_id` references `companies.company_id` |
| `students` ↔ `job_openings` | Many-to-Many (M:N) via `applications` | `applications(student_id, job_id)` with `UNIQUE(student_id, job_id)` |
| `applications` → `interview_rounds` | One-to-Many (1:N) | `interview_rounds.application_id` with `UNIQUE(application_id, round_number)` |
| `applications` → `offers` | One-to-Zero/One (1:0..1) | `offers.application_id` is `NOT NULL UNIQUE` referencing `applications(application_id)` |
| `students` ↔ `skills` | Many-to-Many (M:N) via `student_skills` | Composite PK `(student_id, skill_id)` |
| `job_openings` ↔ `departments` | Many-to-Many (M:N) via `job_eligible_departments` | Composite PK `(job_id, department_id)` |
| `job_openings` ↔ `skills` | Many-to-Many (M:N) via `job_required_skills` | Composite PK `(job_id, skill_id)` |

---

## 4. Normalization Decisions (1NF, 2NF, 3NF / BCNF)

1. **First Normal Form (1NF) — Atomic Attributes & No Repeating Groups:**
   - **Design Improvement:** Rather than storing a multi-valued `eligible_department` string (e.g., `'CSE, ISE, AIML'`) inside `job_openings`, department eligibility is normalized into `job_eligible_departments(job_id, department_id)`.
   - **Design Improvement:** Job skill requirements are normalized into `job_required_skills(job_id, skill_id, is_mandatory)` rather than comma-separated text in `job_description`, enabling accurate SQL joins for skill-demand and candidate-matching analytics.
   - Student names are stored atomically as `first_name` and `last_name` rather than a single unparsed field.
2. **Second Normal Form (2NF) — No Partial Dependencies:**
   - All single-column surrogate primary keys (`GENERATED ALWAYS AS IDENTITY`) guarantee full functional dependency.
   - All composite-key junction tables (`student_skills`, `job_eligible_departments`, `job_required_skills`) only contain attributes dependent on the full composite key (e.g., `proficiency_level` and `acquired_date` depend on `(student_id, skill_id)`).
3. **Third Normal Form (3NF) — No Transitive Dependencies:**
   - Department details (`department_name`, `department_code`) reside solely in `departments`, not duplicated in `students`.
   - Company attributes (`company_name`, `industry`, `location`, `company_size`) reside solely in `companies`, not duplicated in `job_openings` or `offers`.
   - `offers` references `application_id` rather than duplicating `student_id`, `company_id`, or `job_id`, preventing update anomalies if a job title or student record changes.

---

## 5. Constraints & Referential Integrity

### Primary & Unique Keys
- All entity tables use `INTEGER GENERATED ALWAYS AS IDENTITY PRIMARY KEY`.
- Composite primary keys are enforced on `student_skills(student_id, skill_id)`, `job_eligible_departments(job_id, department_id)`, and `job_required_skills(job_id, skill_id)`.
- Domain uniqueness constraints:
  - `departments(department_name)`, `departments(department_code)`
  - `students(usn)`, `students(email)`
  - `companies(company_name)`
  - `job_openings(company_id, job_title)`
  - `applications(student_id, job_id)` — prevents duplicate applications to the same job
  - `interview_rounds(application_id, round_number)` — prevents duplicate round numbers per application
  - `offers(application_id)` — guarantees at most one offer per application
  - `skills(skill_name)`

### CHECK Constraints
- `students`: `cgpa BETWEEN 0 AND 10`, `backlogs BETWEEN 0 AND 20`, `graduation_year BETWEEN 2000 AND 2035`, `graduation_year >= EXTRACT(YEAR FROM enrollment_date)`, regex validation on `email` and `phone`.
- `companies`: `company_size IN ('Startup', 'Mid-size', 'Large', 'Enterprise')`.
- `job_openings`: `minimum_cgpa BETWEEN 0 AND 10`, `maximum_backlogs >= 0`, `package_lpa > 0`, `employment_type IN ('Full-time', 'Internship', 'Part-time', 'Contract')`, `job_status IN ('Open', 'Closed', 'On Hold')`.
- `applications`: `application_status IN ('Applied', 'Shortlisted', 'Rejected', 'Selected', 'Withdrawn')`, `current_round >= 0`.
- `interview_rounds`: `round_number > 0`, `round_type IN ('Aptitude', 'Coding', 'Technical', 'HR', 'Group Discussion', 'Managerial')`, `round_status IN ('Pending', 'Cleared', 'Rejected')`.
- `offers`: `offered_package_lpa > 0`, `offer_status IN ('Offered', 'Accepted', 'Rejected', 'Withdrawn')`, `joining_date IS NULL OR joining_date >= offer_date`.
- `student_skills`: `proficiency_level IN ('Beginner', 'Intermediate', 'Advanced')`.

### ON DELETE / ON UPDATE Rules
- `students.department_id → departments(department_id)`: `ON UPDATE CASCADE ON DELETE RESTRICT` (prevents deleting an academic department while students belong to it).
- `job_eligible_departments.department_id → departments(department_id)`: `ON UPDATE CASCADE ON DELETE RESTRICT`.
- Child/dependent records (`job_openings → companies`, `applications → students/job_openings`, `interview_rounds → applications`, `offers → applications`, `student_skills → students/skills`, `job_required_skills → job_openings/skills`): `ON UPDATE CASCADE ON DELETE CASCADE` so deleting a parent entity cleanly removes dependent pipeline records without leaving orphans.

---

## 6. Indexing Strategy (`database/09c_indexes.sql`)

PostgreSQL automatically creates indexes for `PRIMARY KEY` and `UNIQUE` constraints, but **does not automatically index foreign key columns**. All foreign keys and high-frequency analytical filter/sort columns have explicit B-tree indexes:

- **Foreign Key Join Indexes:** `students(department_id)`, `job_openings(company_id)`, `applications(student_id)`, `applications(job_id)`, `interview_rounds(application_id)`.
- **Reverse Composite PK Indexes:** `student_skills(skill_id)`, `job_eligible_departments(department_id)`, `job_required_skills(skill_id)` (since composite PKs index the leading column efficiently, reverse lookups on the second column benefit from dedicated indexes).
- **Filter & Sort Indexes:** `students(graduation_year)`, `students(cgpa DESC)`, `students(department_id, graduation_year)`, `job_openings(job_status)`, `job_openings(minimum_cgpa)`, `job_openings(package_lpa DESC)`, `applications(application_status)`, `applications(application_date)`, `interview_rounds(round_status)`, `interview_rounds(round_type)`, `offers(offer_status)`, `offers(offered_package_lpa DESC)`, `offers(offer_date)`.

---

## 7. Placement Analytics Metric Definitions

To prevent misleading statistics:
- **Placed Student:** A distinct student with at least one offer where `offer_status = 'Accepted'`.
- **Placement Percentage:** `100.0 * COUNT(DISTINCT placed student_id) / NULLIF(COUNT(DISTINCT total student_id), 0)`. Counting distinct `student_id` ensures a student receiving multiple offers is never counted more than once in placement rates.
- **Salary Statistics:** Headline averages (`average_salary_lpa`, `min`, `max`, department average) are computed over **Accepted offers** (actual placements), while comparative summaries also show all extended offers separately.
- **Interview Round Success Rate:** Computed over completed rounds (`Cleared / NULLIF(Cleared + Rejected, 0)`) so scheduled `'Pending'` rounds do not artificially deflate pass rates.
