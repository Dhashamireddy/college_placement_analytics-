-- 16. Seed Skills (18 technical and soft skills)

INSERT INTO skills (skill_name, skill_category)
VALUES
    ('Python', 'Programming Language'),
    ('Java', 'Programming Language'),
    ('JavaScript', 'Programming Language'),
    ('C++', 'Programming Language'),
    ('React', 'Frontend Development'),
    ('Node.js', 'Backend Development'),
    ('Express.js', 'Backend Development'),
    ('PostgreSQL', 'Database'),
    ('MySQL', 'Database'),
    ('Data Structures', 'Computer Science'),
    ('Algorithms', 'Computer Science'),
    ('Machine Learning', 'Artificial Intelligence'),
    ('HTML', 'Frontend Development'),
    ('CSS', 'Frontend Development'),
    ('Communication', 'Soft Skills'),
    ('Embedded C', 'Core Engineering'),
    ('AutoCAD', 'Core Engineering'),
    ('Docker', 'DevOps & Cloud')
ON CONFLICT (skill_name) DO NOTHING;

SELECT * FROM skills ORDER BY skill_id;
