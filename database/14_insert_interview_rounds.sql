-- 14. Seed Interview Rounds (multi-round interview progression across applications)

INSERT INTO interview_rounds (
    application_id,
    round_number,
    round_name,
    round_type,
    interview_date,
    round_status,
    feedback
)
SELECT
    a.application_id,
    v.round_number,
    v.round_name,
    v.round_type,
    v.interview_date,
    v.round_status,
    v.feedback
FROM (
    VALUES
    -- Batch 2027 rounds
    ('NST001', 'Google', 'Software Engineer', 1, 'Online Assessment', 'Coding', DATE '2026-11-08', 'Cleared', 'Strong problem-solving skills'),
    ('NST001', 'Google', 'Software Engineer', 2, 'Technical Interview', 'Technical', DATE '2026-11-10', 'Cleared', 'Clean system design and concurrency knowledge'),
    ('NST001', 'Google', 'Software Engineer', 3, 'Hiring Manager Round', 'HR', DATE '2026-11-12', 'Cleared', 'Strong ownership and communication'),
    ('NST001', 'Microsoft', 'Software Engineer', 1, 'Coding Round', 'Coding', DATE '2026-11-06', 'Cleared', 'Optimal DSA solutions'),
    ('NST001', 'Microsoft', 'Software Engineer', 2, 'Technical Interview', 'Technical', DATE '2026-11-09', 'Cleared', 'Solid cloud fundamentals'),

    ('NST004', 'Google', 'Software Engineer', 1, 'Online Assessment', 'Coding', DATE '2026-11-09', 'Cleared', 'Excellent coding performance'),
    ('NST004', 'Google', 'ML Engineer', 1, 'ML Coding Assessment', 'Coding', DATE '2026-11-14', 'Cleared', 'Strong linear algebra and PyTorch'),
    ('NST004', 'Google', 'ML Engineer', 2, 'ML System Design', 'Technical', DATE '2026-11-16', 'Cleared', 'Great ranking architecture'),

    ('NST008', 'Microsoft', 'Software Engineer', 1, 'Coding Round', 'Coding', DATE '2026-11-09', 'Cleared', 'Good algorithmic understanding'),
    ('NST008', 'Microsoft', 'Software Engineer', 2, 'Technical Interview', 'Technical', DATE '2026-11-15', 'Pending', 'Interview scheduled'),
    ('NST008', 'Google', 'ML Engineer', 1, 'ML Coding Assessment', 'Coding', DATE '2026-11-14', 'Cleared', 'High accuracy and clean code'),
    ('NST008', 'Google', 'ML Engineer', 2, 'Technical Interview', 'Technical', DATE '2026-11-17', 'Cleared', 'Strong deep learning depth'),

    ('NST003', 'Microsoft', 'Software Engineer', 1, 'Coding Round', 'Coding', DATE '2026-11-08', 'Rejected', 'Insufficient test case coverage'),
    ('NST002', 'Amazon', 'SDE Intern', 1, 'Online Assessment', 'Coding', DATE '2026-11-09', 'Cleared', 'Good performance'),
    ('NST002', 'Amazon', 'SDE Intern', 2, 'Technical Interview', 'Technical', DATE '2026-11-16', 'Pending', 'Interview scheduled'),

    ('NST003', 'Infosys', 'Systems Engineer', 1, 'Aptitude Test', 'Aptitude', DATE '2026-11-09', 'Cleared', 'Top quartile score'),
    ('NST003', 'Infosys', 'Systems Engineer', 2, 'Technical Round', 'Technical', DATE '2026-11-10', 'Cleared', 'Good technical fundamentals'),
    ('NST010', 'Infosys', 'Systems Engineer', 1, 'Technical Round', 'Technical', DATE '2026-11-10', 'Rejected', 'Needs improvement in programming'),
    ('NST007', 'TCS', 'Assistant Systems Engineer', 1, 'Technical Round', 'Technical', DATE '2026-11-10', 'Cleared', 'Good technical knowledge'),
    ('NST007', 'TCS', 'Assistant Systems Engineer', 2, 'HR Interview', 'HR', DATE '2026-11-11', 'Cleared', 'Strong teamwork'),
    ('NST011', 'Wipro', 'Project Engineer', 1, 'Coding Round', 'Coding', DATE '2026-11-10', 'Cleared', 'Passed coding assessment'),
    ('NST011', 'Wipro', 'Project Engineer', 2, 'HR Interview', 'HR', DATE '2026-11-11', 'Cleared', 'Clear career goals'),
    ('NST012', 'Flipkart', 'Frontend Developer', 1, 'Technical Round', 'Technical', DATE '2026-11-10', 'Cleared', 'Strong React fundamentals'),
    ('NST012', 'Flipkart', 'Frontend Developer', 2, 'UI Architecture Round', 'Managerial', DATE '2026-11-11', 'Cleared', 'Clean component architecture'),
    ('NST013', 'Razorpay', 'Backend Developer', 1, 'Technical Round', 'Technical', DATE '2026-11-11', 'Rejected', 'Limited backend knowledge'),
    ('NST012', 'Accenture', 'Associate Software Engineer', 1, 'Technical Round', 'Technical', DATE '2026-11-10', 'Cleared', 'Good problem-solving skills'),
    ('NST012', 'Accenture', 'Associate Software Engineer', 2, 'HR Interview', 'HR', DATE '2026-11-11', 'Cleared', 'Great communication'),
    ('NST051', 'Zoho', 'Member Technical Staff', 1, 'Programming Round', 'Coding', DATE '2026-11-14', 'Cleared', 'Zero-bug implementation'),
    ('NST051', 'Zoho', 'Member Technical Staff', 2, 'Technical Interview', 'Technical', DATE '2026-11-15', 'Cleared', 'Strong OS and DB fundamentals'),
    ('NST052', 'Zoho', 'QA Automation Engineer', 1, 'Aptitude Test', 'Aptitude', DATE '2026-11-15', 'Cleared', 'Good analytical logic'),
    ('NST052', 'Zoho', 'QA Automation Engineer', 2, 'Technical Interview', 'Technical', DATE '2026-11-18', 'Pending', 'Scheduled for automation demo'),
    ('NST053', 'Swiggy', 'Data Analyst', 1, 'SQL & Analytics Test', 'Aptitude', DATE '2026-11-15', 'Cleared', 'Accurate cohort queries'),
    ('NST053', 'Swiggy', 'Data Analyst', 2, 'Case Study Interview', 'Technical', DATE '2026-11-17', 'Cleared', 'Insightful funnel breakdown'),
    ('NST054', 'Bosch', 'Embedded Systems Engineer', 1, 'Embedded C Test', 'Coding', DATE '2026-11-15', 'Cleared', 'Strong microcontroller basics'),
    ('NST014', 'Bosch', 'CAD & Simulation Trainee', 1, 'Technical Round', 'Technical', DATE '2026-11-16', 'Cleared', 'Solid FEA knowledge'),
    ('NST015', 'Bosch', 'CAD & Simulation Trainee', 1, 'Technical Round', 'Technical', DATE '2026-11-16', 'Rejected', 'Weak thermodynamics concepts'),

    -- Batch 2025 rounds
    ('NST016', 'Amazon', 'SDE-1', 1, 'Online Assessment', 'Coding', DATE '2024-10-08', 'Cleared', 'Passed all test cases'),
    ('NST016', 'Amazon', 'SDE-1', 2, 'Technical Interview', 'Technical', DATE '2024-10-12', 'Cleared', 'Strong distributed systems'),
    ('NST016', 'Amazon', 'SDE-1', 3, 'Bar Raiser Round', 'Managerial', DATE '2024-10-15', 'Cleared', 'Leadership principles demonstrated'),
    ('NST016', 'Infosys', 'Systems Engineer', 1, 'Technical Round', 'Technical', DATE '2024-10-10', 'Cleared', 'Strong fundamentals'),
    ('NST017', 'Microsoft', 'Software Engineer', 1, 'Coding Round', 'Coding', DATE '2024-10-10', 'Cleared', 'Great DP solutions'),
    ('NST017', 'Microsoft', 'Software Engineer', 2, 'Technical Interview', 'Technical', DATE '2024-10-14', 'Cleared', 'Strong API design'),
    ('NST017', 'Zoho', 'Member Technical Staff', 1, 'Programming Round', 'Coding', DATE '2024-10-11', 'Cleared', 'Fast problem solver'),
    ('NST018', 'TCS', 'Assistant Systems Engineer', 1, 'Aptitude Test', 'Aptitude', DATE '2024-10-12', 'Cleared', 'Qualified'),
    ('NST018', 'TCS', 'Assistant Systems Engineer', 2, 'HR Interview', 'HR', DATE '2024-10-15', 'Cleared', 'Selected'),
    ('NST018', 'Wipro', 'Project Engineer', 1, 'Coding Round', 'Coding', DATE '2024-10-13', 'Rejected', 'Timed out on second problem'),
    ('NST019', 'Google', 'ML Engineer', 1, 'ML Coding Assessment', 'Coding', DATE '2024-10-15', 'Cleared', 'Strong modeling skills'),
    ('NST019', 'Google', 'ML Engineer', 2, 'Technical Interview', 'Technical', DATE '2024-10-19', 'Cleared', 'Great evaluation metrics'),
    ('NST020', 'Swiggy', 'Data Analyst', 1, 'SQL & Analytics Test', 'Aptitude', DATE '2024-10-16', 'Cleared', 'Strong SQL'),
    ('NST020', 'Swiggy', 'Data Analyst', 2, 'HR Interview', 'HR', DATE '2024-10-19', 'Cleared', 'Good product sense'),
    ('NST021', 'Razorpay', 'Backend Developer', 1, 'Coding Round', 'Coding', DATE '2024-10-17', 'Cleared', 'Clean REST API design'),
    ('NST021', 'Razorpay', 'Backend Developer', 2, 'Technical Interview', 'Technical', DATE '2024-10-20', 'Cleared', 'Strong PostgreSQL indexing knowledge'),
    ('NST021', 'Swiggy', 'Data Analyst', 1, 'SQL & Analytics Test', 'Aptitude', DATE '2024-10-18', 'Cleared', 'Excellent window functions'),
    ('NST022', 'Flipkart', 'Frontend Developer', 1, 'Technical Round', 'Technical', DATE '2024-10-19', 'Cleared', 'Strong JS & DOM'),
    ('NST023', 'Bosch', 'Embedded Systems Engineer', 1, 'Embedded C Test', 'Coding', DATE '2024-10-20', 'Cleared', 'Strong RTOS concepts'),
    ('NST024', 'Accenture', 'Associate Software Engineer', 1, 'Group Discussion', 'Group Discussion', DATE '2024-10-21', 'Rejected', 'Low participation'),
    ('NST025', 'Infosys', 'Systems Engineer', 1, 'Technical Round', 'Technical', DATE '2024-10-22', 'Cleared', 'Good Java skills'),
    ('NST026', 'Bosch', 'CAD & Simulation Trainee', 1, 'Technical Round', 'Technical', DATE '2024-10-23', 'Rejected', 'Incomplete CAD analysis'),
    ('NST027', 'Accenture', 'Associate Software Engineer', 1, 'HR Interview', 'HR', DATE '2024-10-24', 'Cleared', 'Confident communication'),
    ('NST028', 'Accenture', 'Associate Software Engineer', 1, 'Aptitude Test', 'Aptitude', DATE '2024-10-25', 'Rejected', 'Below cutoff'),
    ('NST029', 'TCS', 'Assistant Systems Engineer', 1, 'Technical Round', 'Technical', DATE '2024-10-26', 'Cleared', 'Good database basics'),

    -- Batch 2026 rounds
    ('NST031', 'Google', 'Software Engineer', 1, 'Online Assessment', 'Coding', DATE '2025-10-05', 'Cleared', 'Top score'),
    ('NST031', 'Google', 'Software Engineer', 2, 'Technical Interview', 'Technical', DATE '2025-10-09', 'Cleared', 'Strong graph algorithms'),
    ('NST031', 'Zoho', 'Member Technical Staff', 1, 'Programming Round', 'Coding', DATE '2025-10-06', 'Cleared', 'Clean modular design'),
    ('NST032', 'Microsoft', 'Cloud Support Engineer', 1, 'Technical Round', 'Technical', DATE '2025-10-07', 'Cleared', 'Strong networking'),
    ('NST033', 'Amazon', 'SDE-1', 1, 'Online Assessment', 'Coding', DATE '2025-10-08', 'Rejected', 'Edge case failures'),
    ('NST033', 'Zoho', 'Member Technical Staff', 1, 'Programming Round', 'Coding', DATE '2025-10-09', 'Cleared', 'Solid C++ and Java'),
    ('NST034', 'TCS', 'Assistant Systems Engineer', 1, 'Aptitude Test', 'Aptitude', DATE '2025-10-09', 'Rejected', 'Quant score low'),
    ('NST035', 'Google', 'ML Engineer', 1, 'ML Coding Assessment', 'Coding', DATE '2025-10-10', 'Cleared', 'Strong Python'),
    ('NST035', 'Google', 'ML Engineer', 2, 'Technical Interview', 'Technical', DATE '2025-10-14', 'Pending', 'Awaiting panel feedback'),
    ('NST035', 'Razorpay', 'Backend Developer', 1, 'Technical Round', 'Technical', DATE '2025-10-12', 'Cleared', 'Good concurrency design'),
    ('NST036', 'Flipkart', 'Frontend Developer', 1, 'Technical Round', 'Technical', DATE '2025-10-13', 'Cleared', 'Good React state management'),
    ('NST038', 'Microsoft', 'Cloud Support Engineer', 1, 'Technical Round', 'Technical', DATE '2025-10-14', 'Rejected', 'Weak Linux debugging'),
    ('NST038', 'Accenture', 'Associate Software Engineer', 1, 'Technical Round', 'Technical', DATE '2025-10-16', 'Cleared', 'Good full-stack overview'),
    ('NST039', 'Zoho', 'QA Automation Engineer', 1, 'Coding Round', 'Coding', DATE '2025-10-17', 'Cleared', 'Good test automation scripts'),
    ('NST040', 'Wipro', 'Project Engineer', 1, 'Aptitude Test', 'Aptitude', DATE '2025-10-17', 'Rejected', 'Did not clear cutoff'),
    ('NST041', 'Bosch', 'Embedded Systems Engineer', 1, 'Embedded C Test', 'Coding', DATE '2025-10-19', 'Cleared', 'Good pointer handling'),
    ('NST043', 'Infosys', 'Systems Engineer', 1, 'Technical Round', 'Technical', DATE '2025-10-20', 'Rejected', 'Weak OOP concepts'),
    ('NST044', 'Bosch', 'CAD & Simulation Trainee', 1, 'Technical Round', 'Technical', DATE '2025-10-21', 'Cleared', 'Strong SolidWorks skills'),
    ('NST046', 'TCS', 'Assistant Systems Engineer', 1, 'Aptitude Test', 'Aptitude', DATE '2025-10-22', 'Rejected', 'Low verbal score'),
    ('NST049', 'Amazon', 'SDE-1', 1, 'Online Assessment', 'Coding', DATE '2025-10-26', 'Cleared', 'Optimal tree traversal'),
    ('NST049', 'Amazon', 'SDE-1', 2, 'Technical Interview', 'Technical', DATE '2025-10-29', 'Cleared', 'Great system design'),
    ('NST050', 'Swiggy', 'Data Analyst', 1, 'SQL & Analytics Test', 'Aptitude', DATE '2025-10-28', 'Rejected', 'Incorrect joins in SQL test')

) AS v(
    usn,
    company_name,
    job_title,
    round_number,
    round_name,
    round_type,
    interview_date,
    round_status,
    feedback
)
JOIN students s ON s.usn = v.usn
JOIN companies c ON c.company_name = v.company_name
JOIN job_openings j ON j.company_id = c.company_id AND j.job_title = v.job_title
JOIN applications a ON a.student_id = s.student_id AND a.job_id = j.job_id
ON CONFLICT (application_id, round_number) DO NOTHING;

-- Synchronize current_round on applications
UPDATE applications a
SET current_round = (
    SELECT COALESCE(MAX(ir.round_number), 0)
    FROM interview_rounds ir
    WHERE ir.application_id = a.application_id
);

SELECT round_type, round_status, COUNT(*) AS total_rounds
FROM interview_rounds
GROUP BY round_type, round_status
ORDER BY round_type, round_status;
