-- Placement + Resume database setup for Pinesphere ERP
-- Run this in PostgreSQL after creating/selecting your database (erp_ai).

CREATE EXTENSION IF NOT EXISTS "uuid-ossp";

CREATE TABLE IF NOT EXISTS placement_companies (
    id VARCHAR(120) PRIMARY KEY,
    name VARCHAR(180) NOT NULL,
    status VARCHAR(40) NOT NULL DEFAULT 'Upcoming',
    drive_date_text VARCHAR(120) DEFAULT '',
    package_text VARCHAR(80) DEFAULT '',
    job_description TEXT DEFAULT '',
    color VARCHAR(40) DEFAULT 'blue',
    sort_order INT DEFAULT 0,
    is_active BOOLEAN DEFAULT TRUE,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

CREATE TABLE IF NOT EXISTS placement_company_roles (
    id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
    company_id VARCHAR(120) NOT NULL REFERENCES placement_companies(id) ON DELETE CASCADE,
    role_name VARCHAR(180) NOT NULL,
    sort_order INT DEFAULT 0,
    UNIQUE (company_id, role_name)
);

CREATE TABLE IF NOT EXISTS placement_interview_rounds (
    id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
    company_id VARCHAR(120) NOT NULL REFERENCES placement_companies(id) ON DELETE CASCADE,
    round_title VARCHAR(220) NOT NULL,
    sort_order INT DEFAULT 0,
    UNIQUE (company_id, round_title)
);

CREATE TABLE IF NOT EXISTS placement_student_applications (
    id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
    student_id VARCHAR(80) NOT NULL DEFAULT 'STU-1024',
    company_id VARCHAR(120) NOT NULL REFERENCES placement_companies(id) ON DELETE CASCADE,
    applied BOOLEAN NOT NULL DEFAULT FALSE,
    applied_at TIMESTAMP,
    cancelled_at TIMESTAMP,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    UNIQUE (student_id, company_id)
);

CREATE TABLE IF NOT EXISTS placement_resume_uploads (
    id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
    student_id VARCHAR(80) NOT NULL DEFAULT 'STU-1024',
    company_id VARCHAR(120) NOT NULL REFERENCES placement_companies(id) ON DELETE CASCADE,
    file_name VARCHAR(260) NOT NULL,
    upload_type VARCHAR(40) NOT NULL DEFAULT 'pdf',
    source VARCHAR(80) NOT NULL DEFAULT 'Computer / PC',
    link TEXT,
    local_path TEXT,
    resume_url TEXT,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    UNIQUE (student_id, company_id)
);

CREATE TABLE IF NOT EXISTS placement_resume_templates (
    id VARCHAR(120) PRIMARY KEY,
    title VARCHAR(160) NOT NULL,
    detail TEXT DEFAULT '',
    file_name VARCHAR(260) NOT NULL,
    template_lines JSONB NOT NULL DEFAULT '[]'::jsonb,
    sort_order INT DEFAULT 0,
    is_active BOOLEAN DEFAULT TRUE,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

CREATE TABLE IF NOT EXISTS placement_ai_resumes (
    id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
    student_id VARCHAR(80) NOT NULL DEFAULT 'STU-1024',
    name VARCHAR(180) DEFAULT '',
    target_role VARCHAR(180) DEFAULT '',
    skills TEXT DEFAULT '',
    projects TEXT DEFAULT '',
    education TEXT DEFAULT '',
    certifications TEXT DEFAULT '',
    resume_text TEXT NOT NULL,
    file_name VARCHAR(260),
    downloaded_at TIMESTAMP,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

CREATE INDEX IF NOT EXISTS idx_placement_companies_status
    ON placement_companies(status);

CREATE INDEX IF NOT EXISTS idx_placement_applications_student
    ON placement_student_applications(student_id);

CREATE INDEX IF NOT EXISTS idx_placement_resume_uploads_student
    ON placement_resume_uploads(student_id);

DELETE FROM placement_resume_templates
WHERE id IN ('modern-fresher', 'technical-project', 'ats-simple');

INSERT INTO placement_companies (
    id, name, status, drive_date_text, package_text, job_description, color, sort_order
) VALUES
(
    'infosys-springboard',
    'Infosys Springboard',
    'Ongoing',
    'Applications close: 18 Jun',
    '3.6 - 5 LPA',
    'Build mobile screens, connect REST APIs, fix UI bugs, write basic widget tests, and document delivery status.',
    'blue',
    1
),
(
    'tcs-ion',
    'TCS iON',
    'Ongoing',
    'Drive date: 22 Jun',
    '3 - 4.5 LPA',
    'Work on Python scripts, SQL reports, dashboards, data cleaning, and client support under a senior engineer.',
    'green',
    2
),
(
    'zoho-schools-partner-drive',
    'Zoho Schools Partner Drive',
    'Upcoming',
    'Expected: 30 Jun',
    '4 - 6 LPA',
    'Solve programming problems, understand product workflows, troubleshoot customer cases, and communicate solutions clearly.',
    'orange',
    3
),
(
    'pinesphere-partner-network',
    'Pinesphere Partner Network',
    'Upcoming',
    'Expected: 5 Jul',
    'Internship + PPO',
    'Create AI-assisted workflows, prepare prompts, design responsive Flutter UI, and present weekly progress.',
    'purple',
    4
)
ON CONFLICT (id) DO UPDATE SET
    name = EXCLUDED.name,
    status = EXCLUDED.status,
    drive_date_text = EXCLUDED.drive_date_text,
    package_text = EXCLUDED.package_text,
    job_description = EXCLUDED.job_description,
    color = EXCLUDED.color,
    sort_order = EXCLUDED.sort_order,
    updated_at = CURRENT_TIMESTAMP;

INSERT INTO placement_company_roles (company_id, role_name, sort_order) VALUES
('infosys-springboard', 'Junior Flutter Developer', 1),
('infosys-springboard', 'QA Automation Trainee', 2),
('tcs-ion', 'Python Developer Trainee', 1),
('tcs-ion', 'Data Analyst Intern', 2),
('zoho-schools-partner-drive', 'Software Engineer Trainee', 1),
('zoho-schools-partner-drive', 'Technical Support Engineer', 2),
('pinesphere-partner-network', 'AI Tools Intern', 1),
('pinesphere-partner-network', 'Frontend Developer Intern', 2)
ON CONFLICT DO NOTHING;

INSERT INTO placement_interview_rounds (company_id, round_title, sort_order) VALUES
('infosys-springboard', 'Aptitude and logical reasoning', 1),
('infosys-springboard', 'Coding task or debugging round', 2),
('infosys-springboard', 'Technical interview', 3),
('infosys-springboard', 'HR discussion', 4),
('tcs-ion', 'Online aptitude test', 1),
('tcs-ion', 'Python and SQL assessment', 2),
('tcs-ion', 'Project explanation round', 3),
('tcs-ion', 'Managerial and HR interview', 4),
('zoho-schools-partner-drive', 'Programming basics test', 1),
('zoho-schools-partner-drive', 'Advanced coding or case study', 2),
('zoho-schools-partner-drive', 'Technical panel', 3),
('zoho-schools-partner-drive', 'Culture and HR round', 4),
('pinesphere-partner-network', 'Resume shortlisting', 1),
('pinesphere-partner-network', 'Portfolio or project demo', 2),
('pinesphere-partner-network', 'Technical interview', 3),
('pinesphere-partner-network', 'Final HR discussion', 4)
ON CONFLICT DO NOTHING;

INSERT INTO placement_resume_templates (
    id, title, detail, file_name, template_lines, sort_order
) VALUES
(
    'developer-showcase',
    'Developer Showcase',
    'Project-first resume with tech stack, GitHub, APIs, and impact',
    'developer-showcase-resume-template.pdf',
    '["Developer Showcase Resume Template","Name | Phone | Email | LinkedIn | GitHub | Portfolio","Professional Summary","Technical Skills: Languages, Frameworks, Databases, Tools","Featured Project: Problem, tech stack, APIs, database, result","Second Project: UI, state management, testing, deployment","Training / Internship","Education and Certifications"]'::jsonb,
    1
),
(
    'campus-premium',
    'Campus Premium',
    'Polished placement format with summary, skills, training, and achievements',
    'campus-premium-resume-template.pdf',
    '["Campus Premium Resume Template","Name | Contact | Email | Location","Placement Objective","Core Strengths","Skills and Tools","Academic Projects","Course / Training Details","Achievements, Workshops, and Certifications"]'::jsonb,
    2
),
(
    'internship-portfolio',
    'Internship Portfolio',
    'Strong visual structure for internships, live projects, and certifications',
    'internship-portfolio-resume-template.pdf',
    '["Internship Portfolio Resume Template","Name | Role Target | Portfolio | GitHub","Profile Snapshot","Portfolio Projects","Internship Readiness Skills","Certifications and Badges","Education","Availability and Preferred Role"]'::jsonb,
    3
),
(
    'data-analyst-pro',
    'Data Analyst Pro',
    'Built for Python, SQL, dashboards, reports, and analytics roles',
    'data-analyst-pro-resume-template.pdf',
    '["Data Analyst Pro Resume Template","Name | Email | Phone | LinkedIn","Analytics Summary","Skills: Python, SQL, Excel, Power BI, Statistics","Dashboard Project","Data Cleaning / Reporting Project","Education","Certifications"]'::jsonb,
    4
)
ON CONFLICT (id) DO UPDATE SET
    title = EXCLUDED.title,
    detail = EXCLUDED.detail,
    file_name = EXCLUDED.file_name,
    template_lines = EXCLUDED.template_lines,
    sort_order = EXCLUDED.sort_order;

SELECT 'Placement resume database setup completed' AS status;
