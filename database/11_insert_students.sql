-- 11. Seed Students (60 synthetic student profiles across 6 departments and 3 graduation batches)
-- Includes edge cases: high/low CGPA, active backlogs, and students with zero applications (NST055-NST060).

INSERT INTO students (
    usn,
    first_name,
    last_name,
    email,
    phone,
    department_id,
    graduation_year,
    cgpa,
    backlogs,
    enrollment_date
)
SELECT
    v.usn,
    v.first_name,
    v.last_name,
    v.email,
    v.phone,
    d.department_id,
    v.graduation_year,
    v.cgpa,
    v.backlogs,
    v.enrollment_date
FROM (
    VALUES
    -- Original 15 students (Batch 2027)
    ('NST001', 'Aarav', 'Sharma', 'aarav.sharma@college.edu', '9876500001', 'CSE', 2027, 9.10, 0, DATE '2023-08-01'),
    ('NST002', 'Ananya', 'Reddy', 'ananya.reddy@college.edu', '9876500002', 'CSE', 2027, 8.75, 0, DATE '2023-08-01'),
    ('NST003', 'Rahul', 'Verma', 'rahul.verma@college.edu', '9876500003', 'CSE', 2027, 7.80, 1, DATE '2023-08-01'),
    ('NST004', 'Priya', 'Nair', 'priya.nair@college.edu', '9876500004', 'CSE', 2027, 9.45, 0, DATE '2023-08-01'),
    ('NST005', 'Karthik', 'Rao', 'karthik.rao@college.edu', '9876500005', 'ECE', 2027, 8.20, 0, DATE '2023-08-01'),
    ('NST006', 'Sneha', 'Patel', 'sneha.patel@college.edu', '9876500006', 'ECE', 2027, 7.50, 0, DATE '2023-08-01'),
    ('NST007', 'Arjun', 'Kumar', 'arjun.kumar@college.edu', '9876500007', 'ECE', 2027, 8.90, 0, DATE '2023-08-01'),
    ('NST008', 'Meera', 'Iyer', 'meera.iyer@college.edu', '9876500008', 'AIML', 2027, 9.30, 0, DATE '2023-08-01'),
    ('NST009', 'Rohan', 'Das', 'rohan.das@college.edu', '9876500009', 'AIML', 2027, 8.10, 0, DATE '2023-08-01'),
    ('NST010', 'Divya', 'Shetty', 'divya.shetty@college.edu', '9876500010', 'AIML', 2027, 7.20, 2, DATE '2023-08-01'),
    ('NST011', 'Vikram', 'Singh', 'vikram.singh@college.edu', '9876500011', 'ISE', 2027, 8.60, 0, DATE '2023-08-01'),
    ('NST012', 'Pooja', 'Menon', 'pooja.menon@college.edu', '9876500012', 'ISE', 2027, 9.00, 0, DATE '2023-08-01'),
    ('NST013', 'Aditya', 'Joshi', 'aditya.joshi@college.edu', '9876500013', 'ISE', 2027, 7.90, 1, DATE '2023-08-01'),
    ('NST014', 'Sanjay', 'Gupta', 'sanjay.gupta@college.edu', '9876500014', 'ME', 2027, 8.00, 0, DATE '2023-08-01'),
    ('NST015', 'Neha', 'Kulkarni', 'neha.kulkarni@college.edu', '9876500015', 'ME', 2027, 8.70, 0, DATE '2023-08-01'),

    -- Batch 2025 (15 students)
    ('NST016', 'Siddharth', 'Malhotra', 'siddharth.m@college.edu', '9876500016', 'CSE', 2025, 9.25, 0, DATE '2021-08-01'),
    ('NST017', 'Kavya', 'Krishnan', 'kavya.k@college.edu', '9876500017', 'CSE', 2025, 8.85, 0, DATE '2021-08-01'),
    ('NST018', 'Nikhil', 'Bhat', 'nikhil.bhat@college.edu', '9876500018', 'CSE', 2025, 7.65, 0, DATE '2021-08-01'),
    ('NST019', 'Ishita', 'Agarwal', 'ishita.a@college.edu', '9876500019', 'AIML', 2025, 9.05, 0, DATE '2021-08-01'),
    ('NST020', 'Varun', 'Chopra', 'varun.chopra@college.edu', '9876500020', 'AIML', 2025, 8.40, 0, DATE '2021-08-01'),
    ('NST021', 'Riya', 'Deshmukh', 'riya.d@college.edu', '9876500021', 'ISE', 2025, 9.15, 0, DATE '2021-08-01'),
    ('NST022', 'Pranav', 'Hegde', 'pranav.hegde@college.edu', '9876500022', 'ISE', 2025, 8.30, 0, DATE '2021-08-01'),
    ('NST023', 'Tanvi', 'Saxena', 'tanvi.s@college.edu', '9876500023', 'ECE', 2025, 8.55, 0, DATE '2021-08-01'),
    ('NST024', 'Harsh', 'Vardhan', 'harsh.v@college.edu', '9876500024', 'ECE', 2025, 7.40, 1, DATE '2021-08-01'),
    ('NST025', 'Shreya', 'Banerjee', 'shreya.b@college.edu', '9876500025', 'ECE', 2025, 8.15, 0, DATE '2021-08-01'),
    ('NST026', 'Manish', 'Tiwari', 'manish.t@college.edu', '9876500026', 'ME', 2025, 7.95, 0, DATE '2021-08-01'),
    ('NST027', 'Akshata', 'Kamath', 'akshata.k@college.edu', '9876500027', 'ME', 2025, 8.25, 0, DATE '2021-08-01'),
    ('NST028', 'Gaurav', 'Mishra', 'gaurav.m@college.edu', '9876500028', 'CE', 2025, 7.60, 0, DATE '2021-08-01'),
    ('NST029', 'Poojitha', 'Gowda', 'poojitha.g@college.edu', '9876500029', 'CE', 2025, 8.05, 0, DATE '2021-08-01'),
    ('NST030', 'Deepak', 'Yadav', 'deepak.y@college.edu', '9876500030', 'CE', 2025, 6.45, 2, DATE '2021-08-01'),

    -- Batch 2026 (20 students)
    ('NST031', 'Abhishek', 'Rajan', 'abhishek.r@college.edu', '9876500031', 'CSE', 2026, 9.60, 0, DATE '2022-08-01'),
    ('NST032', 'Nandini', 'Subramanian', 'nandini.s@college.edu', '9876500032', 'CSE', 2026, 8.95, 0, DATE '2022-08-01'),
    ('NST033', 'Kiran', 'Desai', 'kiran.desai@college.edu', '9876500033', 'CSE', 2026, 8.35, 0, DATE '2022-08-01'),
    ('NST034', 'Saurabh', 'Kulkarni', 'saurabh.k@college.edu', '9876500034', 'CSE', 2026, 7.10, 1, DATE '2022-08-01'),
    ('NST035', 'Aditi', 'Nambiar', 'aditi.n@college.edu', '9876500035', 'AIML', 2026, 9.35, 0, DATE '2022-08-01'),
    ('NST036', 'Yash', 'Trivedi', 'yash.trivedi@college.edu', '9876500036', 'AIML', 2026, 8.65, 0, DATE '2022-08-01'),
    ('NST037', 'Bhavana', 'Ramesh', 'bhavana.r@college.edu', '9876500037', 'AIML', 2026, 7.90, 0, DATE '2022-08-01'),
    ('NST038', 'Rishabh', 'Jain', 'rishabh.j@college.edu', '9876500038', 'ISE', 2026, 8.80, 0, DATE '2022-08-01'),
    ('NST039', 'Swathi', 'Babu', 'swathi.babu@college.edu', '9876500039', 'ISE', 2026, 8.45, 0, DATE '2022-08-01'),
    ('NST040', 'Tejas', 'Prasad', 'tejas.p@college.edu', '9876500040', 'ISE', 2026, 6.85, 1, DATE '2022-08-01'),
    ('NST041', 'Pallavi', 'Murthy', 'pallavi.m@college.edu', '9876500041', 'ECE', 2026, 8.70, 0, DATE '2022-08-01'),
    ('NST042', 'Vivek', 'Srinivas', 'vivek.s@college.edu', '9876500042', 'ECE', 2026, 8.10, 0, DATE '2022-08-01'),
    ('NST043', 'Chaitra', 'Pai', 'chaitra.pai@college.edu', '9876500043', 'ECE', 2026, 7.35, 0, DATE '2022-08-01'),
    ('NST044', 'Akash', 'Chatterjee', 'akash.c@college.edu', '9876500044', 'ME', 2026, 8.50, 0, DATE '2022-08-01'),
    ('NST045', 'Nithya', 'Venkatesh', 'nithya.v@college.edu', '9876500045', 'ME', 2026, 7.75, 0, DATE '2022-08-01'),
    ('NST046', 'Suraj', 'Naik', 'suraj.naik@college.edu', '9876500046', 'ME', 2026, 6.30, 2, DATE '2022-08-01'),
    ('NST047', 'Komal', 'Shinde', 'komal.s@college.edu', '9876500047', 'CE', 2026, 7.85, 0, DATE '2022-08-01'),
    ('NST048', 'Tarun', 'Bansal', 'tarun.b@college.edu', '9876500048', 'CE', 2026, 7.25, 0, DATE '2022-08-01'),
    ('NST049', 'Lavanya', 'Mohan', 'lavanya.m@college.edu', '9876500049', 'CSE', 2026, 9.12, 0, DATE '2022-08-01'),
    ('NST050', 'Omkar', 'Patil', 'omkar.patil@college.edu', '9876500050', 'AIML', 2026, 8.55, 0, DATE '2022-08-01'),

    -- Additional Batch 2027 (10 students, including students with 0 applications: NST055-NST060)
    ('NST051', 'Devika', 'Suresh', 'devika.s@college.edu', '9876500051', 'CSE', 2027, 8.92, 0, DATE '2023-08-01'),
    ('NST052', 'Shashank', 'Roy', 'shashank.r@college.edu', '9876500052', 'ISE', 2027, 8.40, 0, DATE '2023-08-01'),
    ('NST053', 'Meghana', 'Rao', 'meghana.rao@college.edu', '9876500053', 'AIML', 2027, 8.88, 0, DATE '2023-08-01'),
    ('NST054', 'Prateek', 'Sinha', 'prateek.s@college.edu', '9876500054', 'ECE', 2027, 8.05, 0, DATE '2023-08-01'),
    ('NST055', 'Aishwarya', 'Kini', 'aishwarya.k@college.edu', '9876500055', 'CSE', 2027, 6.75, 1, DATE '2023-08-01'),
    ('NST056', 'Raghav', 'Menon', 'raghav.m@college.edu', '9876500056', 'ECE', 2027, 5.85, 3, DATE '2023-08-01'),
    ('NST057', 'Simran', 'Kaur', 'simran.kaur@college.edu', '9876500057', 'ME', 2027, 7.15, 0, DATE '2023-08-01'),
    ('NST058', 'Mohit', 'Chauhan', 'mohit.c@college.edu', '9876500058', 'CE', 2027, 6.60, 1, DATE '2023-08-01'),
    ('NST059', 'Keerthi', 'Narayanan', 'keerthi.n@college.edu', '9876500059', 'ISE', 2027, 7.45, 0, DATE '2023-08-01'),
    ('NST060', 'Nitin', 'Garg', 'nitin.garg@college.edu', '9876500060', 'CE', 2027, 5.65, 3, DATE '2023-08-01')

) AS v(
    usn,
    first_name,
    last_name,
    email,
    phone,
    department_code,
    graduation_year,
    cgpa,
    backlogs,
    enrollment_date
)
JOIN departments d
    ON d.department_code = v.department_code
ON CONFLICT (usn) DO NOTHING;

SELECT COUNT(*) AS total_students FROM students;
