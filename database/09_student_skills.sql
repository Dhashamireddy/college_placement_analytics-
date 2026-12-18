-- 09. Student Skills Junction Table
-- Implements M:N relationship between students and skills using a composite primary key.

CREATE TABLE IF NOT EXISTS student_skills (
    student_id INTEGER NOT NULL,
    skill_id INTEGER NOT NULL,
    proficiency_level VARCHAR(30) NOT NULL DEFAULT 'Beginner'
        CHECK (
            proficiency_level IN (
                'Beginner',
                'Intermediate',
                'Advanced'
            )
        ),
    acquired_date DATE,

    PRIMARY KEY (student_id, skill_id),

    CONSTRAINT fk_student_skill_student
        FOREIGN KEY (student_id)
        REFERENCES students(student_id)
        ON UPDATE CASCADE
        ON DELETE CASCADE,

    CONSTRAINT fk_student_skill_skill
        FOREIGN KEY (skill_id)
        REFERENCES skills(skill_id)
        ON UPDATE CASCADE
        ON DELETE CASCADE
);
