-- 08. Skills Table
-- Master catalog of technical and soft skills tracked across students and job openings.

CREATE TABLE IF NOT EXISTS skills (
    skill_id INTEGER GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    skill_name VARCHAR(100) NOT NULL UNIQUE,
    skill_category VARCHAR(100) NOT NULL DEFAULT 'Technical'
);
