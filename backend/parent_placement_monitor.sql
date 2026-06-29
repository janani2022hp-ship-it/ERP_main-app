CREATE EXTENSION IF NOT EXISTS pgcrypto;

CREATE TABLE IF NOT EXISTS parent_student_links (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    parent_name VARCHAR(120) NOT NULL,
    parent_email VARCHAR(160),
    student_id VARCHAR(50) NOT NULL,
    student_name VARCHAR(120) NOT NULL,
    course_name VARCHAR(160),
    relation VARCHAR(40) DEFAULT 'Parent',
    created_at TIMESTAMP DEFAULT NOW()
);

CREATE TABLE IF NOT EXISTS student_placement_performance (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    student_id VARCHAR(50) NOT NULL,
    placement_status VARCHAR(60) DEFAULT 'Preparing',
    resume_readiness INT DEFAULT 0 CHECK (resume_readiness BETWEEN 0 AND 100),
    interview_readiness INT DEFAULT 0 CHECK (interview_readiness BETWEEN 0 AND 100),
    technical_score INT DEFAULT 0 CHECK (technical_score BETWEEN 0 AND 100),
    placement_attendance INT DEFAULT 0 CHECK (placement_attendance BETWEEN 0 AND 100),
    course_progress INT DEFAULT 0 CHECK (course_progress BETWEEN 0 AND 100),
    updated_at TIMESTAMP DEFAULT NOW()
);

CREATE TABLE IF NOT EXISTS placement_drives (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    company_code VARCHAR(80) UNIQUE NOT NULL,
    company_name VARCHAR(160) NOT NULL,
    drive_status VARCHAR(50) NOT NULL,
    drive_date_text VARCHAR(120),
    package_text VARCHAR(80),
    roles TEXT[] DEFAULT '{}',
    rounds TEXT[] DEFAULT '{}',
    created_at TIMESTAMP DEFAULT NOW()
);

CREATE TABLE IF NOT EXISTS student_placement_applications (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    student_id VARCHAR(50) NOT NULL,
    drive_id UUID NOT NULL REFERENCES placement_drives(id) ON DELETE CASCADE,
    application_status VARCHAR(60) DEFAULT 'Not Applied',
    applied_at TIMESTAMP,
    trainer_feedback TEXT,
    created_at TIMESTAMP DEFAULT NOW()
);

CREATE TABLE IF NOT EXISTS parent_placement_actions (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    student_id VARCHAR(50) NOT NULL,
    action_text TEXT NOT NULL,
    completed BOOLEAN DEFAULT FALSE,
    created_at TIMESTAMP DEFAULT NOW()
);

CREATE TABLE IF NOT EXISTS parent_placement_alerts (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    student_id VARCHAR(50) NOT NULL,
    alert_text TEXT NOT NULL,
    priority VARCHAR(30) DEFAULT 'Medium',
    resolved BOOLEAN DEFAULT FALSE,
    created_at TIMESTAMP DEFAULT NOW()
);

INSERT INTO parent_student_links (
    parent_name,
    parent_email,
    student_id,
    student_name,
    course_name,
    relation
)
VALUES (
    'Parent User',
    'parent@test.com',
    'STU-1024',
    'Arjun Kumar',
    'AI & Robotics - Batch A',
    'Parent'
)
ON CONFLICT DO NOTHING;

INSERT INTO student_placement_performance (
    student_id,
    placement_status,
    resume_readiness,
    interview_readiness,
    technical_score,
    placement_attendance,
    course_progress
)
VALUES (
    'STU-1024',
    'Preparing',
    72,
    64,
    78,
    92,
    78
);

INSERT INTO placement_drives (
    company_code,
    company_name,
    drive_status,
    drive_date_text,
    package_text,
    roles,
    rounds
)
VALUES
    (
        'infosys-springboard',
        'Infosys Springboard',
        'Ongoing',
        'Applications close: 18 Jun',
        '3.6 - 5 LPA',
        ARRAY['Junior Flutter Developer', 'QA Automation Trainee'],
        ARRAY[
            'Aptitude and logical reasoning',
            'Coding task or debugging round',
            'Technical interview',
            'HR discussion'
        ]
    ),
    (
        'tcs-ion',
        'TCS iON',
        'Ongoing',
        'Drive date: 22 Jun',
        '3 - 4.5 LPA',
        ARRAY['Python Developer Trainee', 'Data Analyst Intern'],
        ARRAY[
            'Online aptitude test',
            'Python and SQL assessment',
            'Project explanation round',
            'Managerial and HR interview'
        ]
    ),
    (
        'zoho-schools-partner-drive',
        'Zoho Schools Partner Drive',
        'Upcoming',
        'Expected: 30 Jun',
        '4 - 6 LPA',
        ARRAY['Software Engineer Trainee', 'Technical Support Engineer'],
        ARRAY[
            'Programming basics test',
            'Advanced coding or case study',
            'Technical panel',
            'Culture and HR round'
        ]
    )
ON CONFLICT (company_code) DO NOTHING;

INSERT INTO student_placement_applications (
    student_id,
    drive_id,
    application_status,
    applied_at,
    trainer_feedback
)
SELECT
    'STU-1024',
    id,
    CASE
        WHEN company_code = 'infosys-springboard' THEN 'Applied'
        ELSE 'Not Applied'
    END,
    CASE
        WHEN company_code = 'infosys-springboard' THEN NOW()
        ELSE NULL
    END,
    'Improve project explanation and revise REST API basics.'
FROM placement_drives
WHERE company_code IN (
    'infosys-springboard',
    'tcs-ion',
    'zoho-schools-partner-drive'
);

INSERT INTO parent_placement_actions (student_id, action_text)
VALUES
    ('STU-1024', 'Review resume checklist with student'),
    ('STU-1024', 'Encourage one mock interview this week'),
    ('STU-1024', 'Track applications before closing dates'),
    ('STU-1024', 'Ask trainer for feedback after technical round');

INSERT INTO parent_placement_alerts (student_id, alert_text, priority)
VALUES
    ('STU-1024', 'Resume readiness should reach 80% before the next drive.', 'High'),
    ('STU-1024', 'Interview readiness needs mock interview practice.', 'Medium');

SELECT
    psl.parent_name,
    psl.parent_email,
    psl.student_id,
    psl.student_name,
    psl.course_name,
    spp.placement_status,
    spp.resume_readiness,
    spp.interview_readiness,
    spp.technical_score,
    spp.placement_attendance,
    spp.course_progress,
    COUNT(spa.id) FILTER (WHERE spa.application_status = 'Applied') AS applications_submitted,
    COUNT(pd.id) FILTER (WHERE pd.drive_status = 'Ongoing') AS eligible_drives,
    COUNT(pd.id) FILTER (WHERE pd.drive_status = 'Upcoming') AS upcoming_drives
FROM parent_student_links psl
LEFT JOIN student_placement_performance spp
    ON spp.student_id = psl.student_id
LEFT JOIN student_placement_applications spa
    ON spa.student_id = psl.student_id
LEFT JOIN placement_drives pd
    ON pd.id = spa.drive_id
WHERE psl.student_id = 'STU-1024'
GROUP BY
    psl.parent_name,
    psl.parent_email,
    psl.student_id,
    psl.student_name,
    psl.course_name,
    spp.placement_status,
    spp.resume_readiness,
    spp.interview_readiness,
    spp.technical_score,
    spp.placement_attendance,
    spp.course_progress;

SELECT
    pd.company_name,
    pd.drive_status,
    pd.drive_date_text,
    pd.package_text,
    pd.roles,
    pd.rounds,
    COALESCE(spa.application_status, 'Not Applied') AS application_status,
    spa.applied_at,
    spa.trainer_feedback
FROM placement_drives pd
LEFT JOIN student_placement_applications spa
    ON spa.drive_id = pd.id
    AND spa.student_id = 'STU-1024'
ORDER BY
    CASE pd.drive_status
        WHEN 'Ongoing' THEN 1
        WHEN 'Upcoming' THEN 2
        ELSE 3
    END,
    pd.company_name;
