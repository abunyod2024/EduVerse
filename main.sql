-- O'quv markaz uchun SQLite3 ma'lumotlar bazasi

-- 1. O'qituvchilar jadvali
CREATE TABLE teachers (
    id INTEGER PRIMARY KEY AUTOINCREMENT,
    full_name TEXT NOT NULL,
    phone TEXT NOT NULL,
    email TEXT,
    subject TEXT NOT NULL,
    hire_date DATE NOT NULL,
    salary REAL,
    status TEXT DEFAULT 'active' CHECK(status IN ('active', 'inactive')),
    created_at DATETIME DEFAULT CURRENT_TIMESTAMP
);

-- 2. O'quvchilar jadvali
CREATE TABLE students (
    id INTEGER PRIMARY KEY AUTOINCREMENT,
    full_name TEXT NOT NULL,
    birth_date DATE,
    phone TEXT NOT NULL,
    parent_phone TEXT NOT NULL,
    address TEXT,
    enrollment_date DATE NOT NULL,
    status TEXT DEFAULT 'active' CHECK(status IN ('active', 'graduated', 'dropped')),
    created_at DATETIME DEFAULT CURRENT_TIMESTAMP
);

-- 3. Kurslar jadvali
CREATE TABLE courses (
    id INTEGER PRIMARY KEY AUTOINCREMENT,
    course_name TEXT NOT NULL,
    description TEXT,
    duration_months INTEGER,
    price REAL NOT NULL,
    status TEXT DEFAULT 'active' CHECK(status IN ('active', 'inactive')),
    created_at DATETIME DEFAULT CURRENT_TIMESTAMP
);

-- 4. Guruhlar jadvali
CREATE TABLE groups (
    id INTEGER PRIMARY KEY AUTOINCREMENT,
    group_name TEXT NOT NULL,
    course_id INTEGER NOT NULL,
    teacher_id INTEGER NOT NULL,
    start_date DATE NOT NULL,
    end_date DATE,
    schedule TEXT, -- Masalan: "Du, Chor, Ju 14:00-16:00"
    max_students INTEGER DEFAULT 15,
    status TEXT DEFAULT 'active' CHECK(status IN ('active', 'completed', 'cancelled')),
    FOREIGN KEY (course_id) REFERENCES courses(id),
    FOREIGN KEY (teacher_id) REFERENCES teachers(id)
);

-- 5. Guruh a'zolari (O'quvchilarning guruhlarga bog'lanishi)
CREATE TABLE group_members (
    id INTEGER PRIMARY KEY AUTOINCREMENT,
    group_id INTEGER NOT NULL,
    student_id INTEGER NOT NULL,
    enrollment_date DATE NOT NULL,
    status TEXT DEFAULT 'active' CHECK(status IN ('active', 'completed', 'dropped')),
    FOREIGN KEY (group_id) REFERENCES groups(id),
    FOREIGN KEY (student_id) REFERENCES students(id),
    UNIQUE(group_id, student_id)
);

-- 6. To'lovlar jadvali
CREATE TABLE payments (
    id INTEGER PRIMARY KEY AUTOINCREMENT,
    student_id INTEGER NOT NULL,
    group_id INTEGER NOT NULL,
    amount REAL NOT NULL,
    payment_date DATE NOT NULL,
    payment_method TEXT CHECK(payment_method IN ('cash', 'card', 'transfer')),
    description TEXT,
    created_at DATETIME DEFAULT CURRENT_TIMESTAMP,
    FOREIGN KEY (student_id) REFERENCES students(id),
    FOREIGN KEY (group_id) REFERENCES groups(id)
);

-- 7. Davomat jadvali
CREATE TABLE attendance (
    id INTEGER PRIMARY KEY AUTOINCREMENT,
    group_id INTEGER NOT NULL,
    student_id INTEGER NOT NULL,
    attendance_date DATE NOT NULL,
    status TEXT NOT NULL CHECK(status IN ('present', 'absent', 'late', 'excused')),
    notes TEXT,
    FOREIGN KEY (group_id) REFERENCES groups(id),
    FOREIGN KEY (student_id) REFERENCES students(id),
    UNIQUE(group_id, student_id, attendance_date)
);

-- 8. Baholar jadvali
CREATE TABLE grades (
    id INTEGER PRIMARY KEY AUTOINCREMENT,
    group_id INTEGER NOT NULL,
    student_id INTEGER NOT NULL,
    grade_date DATE NOT NULL,
    grade INTEGER CHECK(grade >= 0 AND grade <= 100),
    exam_type TEXT, -- Masalan: "quiz", "midterm", "final"
    notes TEXT,
    FOREIGN KEY (group_id) REFERENCES groups(id),
    FOREIGN KEY (student_id) REFERENCES students(id)
);

-- 9. Xonalar jadvali
CREATE TABLE rooms (
    id INTEGER PRIMARY KEY AUTOINCREMENT,
    room_name TEXT NOT NULL,
    capacity INTEGER,
    equipment TEXT, -- Masalan: "Proyektor, Doska, Kompyuterlar"
    status TEXT DEFAULT 'available' CHECK(status IN ('available', 'maintenance', 'unavailable'))
);

-- 10. Dars jadvali
CREATE TABLE schedule (
    id INTEGER PRIMARY KEY AUTOINCREMENT,
    group_id INTEGER NOT NULL,
    room_id INTEGER NOT NULL,
    day_of_week TEXT NOT NULL CHECK(day_of_week IN ('Monday', 'Tuesday', 'Wednesday', 'Thursday', 'Friday', 'Saturday', 'Sunday')),
    start_time TIME NOT NULL,
    end_time TIME NOT NULL,
    FOREIGN KEY (group_id) REFERENCES groups(id),
    FOREIGN KEY (room_id) REFERENCES rooms(id)
);

-- Namunaviy ma'lumotlar qo'shish

-- O'qituvchilar
INSERT INTO teachers (full_name, phone, email, subject, hire_date, salary) VALUES
('Aliyev Sardor', '+998901234567', 'sardor@educentr.uz', 'Matematika', '2023-01-15', 5000000),
('Karimova Dilnoza', '+998901234568', 'dilnoza@educentr.uz', 'Ingliz tili', '2023-03-20', 4500000),
('Toshmatov Aziz', '+998901234569', 'aziz@educentr.uz', 'Fizika', '2023-06-10', 4800000);

-- Kurslar
INSERT INTO courses (course_name, description, duration_months, price) VALUES
('Matematika (Boshlang''ich)', 'Asosiy matematika kursi', 6, 500000),
('Ingliz tili (A1-A2)', 'Ingliz tili boshlang''ich daraja', 8, 600000),
('Fizika (8-9 sinf)', 'Maktab fizikasi mustahkamlash', 5, 450000);

-- Xonalar
INSERT INTO rooms (room_name, capacity, equipment) VALUES
('101-xona', 20, 'Proyektor, Doska, Konditsioner'),
('102-xona', 15, 'Smart doska, Kompyuterlar'),
('103-xona', 25, 'Doska, Konditsioner');

-- O'quvchilar
INSERT INTO students (full_name, birth_date, phone, parent_phone, address, enrollment_date) VALUES
('Ismailov Javohir', '2010-05-15', '+998901111111', '+998902222222', 'Toshkent, Yunusobod', '2024-01-10'),
('Rahimova Madina', '2011-08-22', '+998903333333', '+998904444444', 'Toshkent, Chilonzor', '2024-01-12'),
('Salimov Bobur', '2010-03-18', '+998905555555', '+998906666666', 'Toshkent, Mirzo Ulug''bek', '2024-01-15');

-- Guruhlar
INSERT INTO groups (group_name, course_id, teacher_id, start_date, schedule, max_students) VALUES
('MAT-101', 1, 1, '2024-02-01', 'Dushanba, Chorshanba, Juma 14:00-16:00', 15),
('ENG-101', 2, 2, '2024-02-05', 'Seshanba, Payshanba, Shanba 10:00-12:00', 12),
('PHY-101', 3, 3, '2024-02-10', 'Dushanba, Chorshanba 16:00-18:00', 15);

-- Guruh a'zolari
INSERT INTO group_members (group_id, student_id, enrollment_date) VALUES
(1, 1, '2024-02-01'),
(2, 2, '2024-02-05'),
(3, 3, '2024-02-10');

-- To'lovlar
INSERT INTO payments (student_id, group_id, amount, payment_date, payment_method, description) VALUES
(1, 1, 500000, '2024-02-01', 'cash', 'Fevral oyi uchun to''lov'),
(2, 2, 600000, '2024-02-05', 'transfer', 'Fevral oyi uchun to''lov'),
(3, 3, 450000, '2024-02-10', 'card', 'Fevral oyi uchun to''lov');

-- Foydali so'rovlar (Query'lar)

-- 1. Barcha aktiv guruhlar va ularning o'qituvchilari
-- SELECT g.group_name, c.course_name, t.full_name as teacher, g.schedule, g.start_date
-- FROM groups g
-- JOIN courses c ON g.course_id = c.id
-- JOIN teachers t ON g.teacher_id = t.id
-- WHERE g.status = 'active';

-- 2. Har bir guruhdagi o'quvchilar soni
-- SELECT g.group_name, COUNT(gm.student_id) as student_count, g.max_students
-- FROM groups g
-- LEFT JOIN group_members gm ON g.id = gm.group_id AND gm.status = 'active'
-- GROUP BY g.id;

-- 3. O'quvchining to'lovlar tarixi
-- SELECT s.full_name, p.payment_date, p.amount, p.payment_method, g.group_name
-- FROM payments p
-- JOIN students s ON p.student_id = s.id
-- JOIN groups g ON p.group_id = g.id
-- WHERE s.id = 1
-- ORDER BY p.payment_date DESC;

-- 4. O'qituvchining guruhlari va talabalar soni
-- SELECT t.full_name, g.group_name, COUNT(gm.student_id) as student_count
-- FROM teachers t
-- JOIN groups g ON t.id = g.teacher_id
-- LEFT JOIN group_members gm ON g.id = gm.group_id AND gm.status = 'active'
-- WHERE t.status = 'active'
-- GROUP BY t.id, g.id;

-- 5. Oylik daromad hisoboti
-- SELECT 
--     strftime('%Y-%m', payment_date) as month,
--     SUM(amount) as total_income,
--     COUNT(*) as payment_count
-- FROM payments
-- GROUP BY month
-- ORDER BY month DESC;
