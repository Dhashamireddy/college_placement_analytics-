-- 00. Master Database Setup Script (PostgreSQL psql)
-- Usage: psql -d college_placement -v ON_ERROR_STOP=1 -f database/00_setup_all.sql
--
-- Cleanly drops all tables/views in public schema (including legacy typo tables if present),
-- creates the normalized schema, indexes, seeds synthetic data, and creates analytical views.

DROP VIEW IF EXISTS vw_student_placement_summary CASCADE;
DROP VIEW IF EXISTS vw_department_placement_metrics CASCADE;
DROP VIEW IF EXISTS vw_company_hiring_summary CASCADE;
DROP VIEW IF EXISTS vw_job_eligibility_overview CASCADE;

DROP TABLE IF EXISTS depa, departmen, department CASCADE;
DROP TABLE IF EXISTS job_required_skills CASCADE;
DROP TABLE IF EXISTS job_eligible_departments CASCADE;
DROP TABLE IF EXISTS student_skills CASCADE;
DROP TABLE IF EXISTS skills CASCADE;
DROP TABLE IF EXISTS offers CASCADE;
DROP TABLE IF EXISTS interview_rounds CASCADE;
DROP TABLE IF EXISTS applications CASCADE;
DROP TABLE IF EXISTS job_openings CASCADE;
DROP TABLE IF EXISTS companies CASCADE;
DROP TABLE IF EXISTS students CASCADE;
DROP TABLE IF EXISTS departments CASCADE;

\i database/01_departments.sql
\i database/02_students.sql
\i database/03_companies.sql
\i database/04_job_openings.sql
\i database/05_applications.sql
\i database/06_interview_rounds.sql
\i database/07_offers.sql
\i database/08_skills.sql
\i database/09_student_skills.sql
\i database/09b_job_eligibility_and_skills.sql
\i database/09c_indexes.sql

\i database/10_insert_companies.sql
\i database/11_insert_students.sql
\i database/12_insert_job_openings.sql
\i database/13_insert_applications.sql
\i database/14_insert_interview_rounds.sql
\i database/15_insert_offers.sql
\i database/16_insert_skills.sql
\i database/17_insert_student_skills.sql
\i database/17b_insert_job_eligibility_and_skills.sql
\i database/18_verify_database.sql
