-- Student, parent, and admin profile database setup for PostgreSQL.
-- Run this against the same database used by DATABASE_URL.

CREATE EXTENSION IF NOT EXISTS pgcrypto;

CREATE TABLE IF NOT EXISTS users (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    name VARCHAR(100) NOT NULL,
    email VARCHAR(150) UNIQUE NOT NULL,
    password_hash TEXT NOT NULL,
    role VARCHAR(30) NOT NULL DEFAULT 'student',
    profile_image VARCHAR,
    total_xp INTEGER DEFAULT 0,
    level INTEGER DEFAULT 1,
    streak INTEGER DEFAULT 0,
    hearts INTEGER DEFAULT 5,
    gems INTEGER DEFAULT 0
);

ALTER TABLE users
    ADD COLUMN IF NOT EXISTS role VARCHAR(30) NOT NULL DEFAULT 'student';

ALTER TABLE users
    ALTER COLUMN id SET DEFAULT gen_random_uuid();

UPDATE users
SET role = 'student'
WHERE role IS NULL OR role = '';

CREATE TABLE IF NOT EXISTS students (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    user_id UUID REFERENCES users(id),
    student_code VARCHAR(50) UNIQUE,
    branch_id UUID,
    course_id UUID,
    admission_date DATE,
    created_at TIMESTAMP DEFAULT now()
);

ALTER TABLE students
    ALTER COLUMN id SET DEFAULT gen_random_uuid();

CREATE TABLE IF NOT EXISTS parent_profiles (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    user_id UUID UNIQUE REFERENCES users(id),
    parent_code VARCHAR(50) UNIQUE,
    phone VARCHAR(30),
    relation VARCHAR(50) DEFAULT 'Parent',
    student_id UUID REFERENCES students(id),
    created_at TIMESTAMP DEFAULT now()
);

ALTER TABLE parent_profiles
    ALTER COLUMN id SET DEFAULT gen_random_uuid();

CREATE TABLE IF NOT EXISTS admin_profiles (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    user_id UUID UNIQUE REFERENCES users(id),
    employee_code VARCHAR(50) UNIQUE,
    designation VARCHAR(100) DEFAULT 'Administrator',
    access_level VARCHAR(50) DEFAULT 'full',
    created_at TIMESTAMP DEFAULT now()
);

ALTER TABLE admin_profiles
    ALTER COLUMN id SET DEFAULT gen_random_uuid();

INSERT INTO users (
    name,
    email,
    password_hash,
    role,
    total_xp,
    level,
    streak,
    hearts,
    gems
)
VALUES
    ('Arjun Kumar', 'student@test.com', 'student123', 'student', 1280, 4, 5, 5, 120),
    ('Meera Kumar', 'parent@test.com', 'parent123', 'parent', 0, 1, 0, 5, 0),
    ('ERP Admin', 'admin@test.com', 'admin123', 'admin', 0, 1, 0, 5, 0)
ON CONFLICT (email) DO UPDATE SET
    name = EXCLUDED.name,
    password_hash = EXCLUDED.password_hash,
    role = EXCLUDED.role,
    total_xp = EXCLUDED.total_xp,
    level = EXCLUDED.level,
    streak = EXCLUDED.streak,
    hearts = EXCLUDED.hearts,
    gems = EXCLUDED.gems;

INSERT INTO students (
    user_id,
    student_code,
    admission_date
)
SELECT
    id,
    'STU-1024',
    CURRENT_DATE
FROM users
WHERE email = 'student@test.com'
ON CONFLICT (student_code) DO UPDATE SET
    user_id = EXCLUDED.user_id,
    admission_date = EXCLUDED.admission_date;

INSERT INTO parent_profiles (
    user_id,
    parent_code,
    phone,
    relation,
    student_id
)
SELECT
    parent_user.id,
    'PAR-1024',
    '+91-90000-00000',
    'Mother',
    student.id
FROM users parent_user
CROSS JOIN students student
WHERE parent_user.email = 'parent@test.com'
  AND student.student_code = 'STU-1024'
ON CONFLICT (parent_code) DO UPDATE SET
    user_id = EXCLUDED.user_id,
    phone = EXCLUDED.phone,
    relation = EXCLUDED.relation,
    student_id = EXCLUDED.student_id;

INSERT INTO admin_profiles (
    user_id,
    employee_code,
    designation,
    access_level
)
SELECT
    id,
    'ADM-0001',
    'System Administrator',
    'full'
FROM users
WHERE email = 'admin@test.com'
ON CONFLICT (employee_code) DO UPDATE SET
    user_id = EXCLUDED.user_id,
    designation = EXCLUDED.designation,
    access_level = EXCLUDED.access_level;

-- Student profile query.
SELECT
    u.id AS user_id,
    u.name,
    u.email,
    u.role,
    s.id AS student_id,
    s.student_code,
    s.admission_date,
    u.total_xp,
    u.level,
    u.streak,
    u.hearts,
    u.gems
FROM users u
JOIN students s ON s.user_id = u.id
WHERE u.role = 'student';

-- Parent profile query.
SELECT
    u.id AS user_id,
    u.name,
    u.email,
    u.role,
    p.id AS parent_id,
    p.parent_code,
    p.phone,
    p.relation,
    s.id AS student_id,
    s.student_code
FROM users u
JOIN parent_profiles p ON p.user_id = u.id
LEFT JOIN students s ON s.id = p.student_id
WHERE u.role = 'parent';

-- Admin profile query.
SELECT
    u.id AS user_id,
    u.name,
    u.email,
    u.role,
    a.id AS admin_id,
    a.employee_code,
    a.designation,
    a.access_level
FROM users u
JOIN admin_profiles a ON a.user_id = u.id
WHERE u.role = 'admin';
