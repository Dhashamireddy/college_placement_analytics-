-- 02. Students Table
-- Stores student profiles, academic performance (CGPA, backlogs), and department membership.

CREATE TABLE IF NOT EXISTS students (
    student_id INTEGER GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    usn VARCHAR(30) NOT NULL UNIQUE,
    first_name VARCHAR(100) NOT NULL,
    last_name VARCHAR(100) NOT NULL,
    email VARCHAR(150) NOT NULL UNIQUE
        CHECK (email ~* '^[A-Za-z0-9._%+-]+@[A-Za-z0-9.-]+\.[A-Za-z]{2,}$'),
    phone VARCHAR(20)
        CHECK (phone IS NULL OR phone ~ '^[0-9+\-\s]{7,20}$'),
    department_id INTEGER NOT NULL,
    graduation_year INTEGER NOT NULL
        CHECK (graduation_year BETWEEN 2000 AND 2035),
    cgpa NUMERIC(3,2) NOT NULL
        CHECK (cgpa BETWEEN 0 AND 10),
    backlogs INTEGER NOT NULL DEFAULT 0
        CHECK (backlogs BETWEEN 0 AND 20),
    enrollment_date DATE NOT NULL,
    created_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,

    CONSTRAINT chk_student_grad_after_enroll
        CHECK (graduation_year >= EXTRACT(YEAR FROM enrollment_date)),

    CONSTRAINT fk_student_department
        FOREIGN KEY (department_id)
        REFERENCES departments(department_id)
        ON UPDATE CASCADE
        ON DELETE RESTRICT
);
