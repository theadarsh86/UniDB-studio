-- UniDB Studio Reference University Database (MySQL 8.0+ Compatible Dump)
-- Course: 26ECSC201 Database Management System | 1,004 Normalized Records (BCNF)
-- Import via: mysql -u root -p < university_mysql.sql

CREATE DATABASE IF NOT EXISTS UniversityDB;
USE UniversityDB;

SET FOREIGN_KEY_CHECKS = 0;
DROP VIEW IF EXISTS v_honors_roll, v_student_transcript, v_department_analytics, v_attendance_eligibility;
DROP TABLE IF EXISTS fee_accounts, enrollments, sections, students, prerequisites, courses, professors, classrooms, departments;
SET FOREIGN_KEY_CHECKS = 1;

CREATE TABLE departments (
    dept_id INT PRIMARY KEY,
    dept_code VARCHAR(10) UNIQUE NOT NULL,
    dept_name VARCHAR(80) NOT NULL,
    building VARCHAR(60) NOT NULL,
    annual_budget INT NOT NULL CHECK (annual_budget > 0),
    established_year INT NOT NULL CHECK (established_year >= 1947)
) ENGINE=InnoDB;

CREATE TABLE classrooms (
    room_id VARCHAR(15) PRIMARY KEY,
    building VARCHAR(60) NOT NULL,
    room_number INT NOT NULL,
    capacity INT NOT NULL CHECK (capacity > 0),
    room_type VARCHAR(40) NOT NULL
) ENGINE=InnoDB;

CREATE TABLE professors (
    prof_id INT PRIMARY KEY,
    full_name VARCHAR(80) NOT NULL,
    dept_id INT NOT NULL,
    designation VARCHAR(40) NOT NULL,
    salary INT NOT NULL CHECK (salary >= 40000),
    hire_year INT NOT NULL,
    email VARCHAR(100) UNIQUE NOT NULL,
    research_area VARCHAR(80) NOT NULL,
    FOREIGN KEY (dept_id) REFERENCES departments(dept_id) ON UPDATE CASCADE
) ENGINE=InnoDB;

CREATE TABLE courses (
    course_code VARCHAR(15) PRIMARY KEY,
    title VARCHAR(100) NOT NULL,
    dept_id INT NOT NULL,
    credits INT NOT NULL CHECK (credits BETWEEN 1 AND 5),
    recommended_sem INT NOT NULL CHECK (recommended_sem BETWEEN 1 AND 8),
    FOREIGN KEY (dept_id) REFERENCES departments(dept_id) ON UPDATE CASCADE
) ENGINE=InnoDB;

CREATE TABLE prerequisites (
    course_code VARCHAR(15) NOT NULL,
    prereq_code VARCHAR(15) NOT NULL,
    PRIMARY KEY (course_code, prereq_code),
    FOREIGN KEY (course_code) REFERENCES courses(course_code) ON DELETE CASCADE,
    FOREIGN KEY (prereq_code) REFERENCES courses(course_code) ON DELETE CASCADE
) ENGINE=InnoDB;

CREATE TABLE students (
    student_id INT PRIMARY KEY,
    usn VARCHAR(20) UNIQUE NOT NULL,
    full_name VARCHAR(80) NOT NULL,
    gender CHAR(1) NOT NULL CHECK (gender IN ('M', 'F', 'O')),
    dept_id INT NOT NULL,
    semester INT NOT NULL CHECK (semester BETWEEN 1 AND 8),
    admission_year INT NOT NULL,
    cgpa DECIMAL(4,2) NOT NULL CHECK (cgpa BETWEEN 0.00 AND 10.00),
    email VARCHAR(100) UNIQUE NOT NULL,
    city VARCHAR(50) NOT NULL,
    residence_type VARCHAR(20) NOT NULL,
    scholarship_tier VARCHAR(30) NOT NULL,
    FOREIGN KEY (dept_id) REFERENCES departments(dept_id) ON UPDATE CASCADE
) ENGINE=InnoDB;

CREATE TABLE sections (
    section_id INT PRIMARY KEY,
    course_code VARCHAR(15) NOT NULL,
    section_letter VARCHAR(5) NOT NULL,
    prof_id INT NOT NULL,
    room_id VARCHAR(15) NOT NULL,
    term VARCHAR(20) NOT NULL,
    time_slot VARCHAR(40) NOT NULL,
    max_capacity INT NOT NULL CHECK (max_capacity > 0),
    UNIQUE (course_code, section_letter, term),
    FOREIGN KEY (course_code) REFERENCES courses(course_code) ON UPDATE CASCADE,
    FOREIGN KEY (prof_id) REFERENCES professors(prof_id) ON UPDATE CASCADE,
    FOREIGN KEY (room_id) REFERENCES classrooms(room_id) ON UPDATE CASCADE
) ENGINE=InnoDB;

CREATE TABLE enrollments (
    enrollment_id INT PRIMARY KEY,
    student_id INT NOT NULL,
    section_id INT NOT NULL,
    classes_held INT NOT NULL CHECK (classes_held > 0),
    classes_attended INT NOT NULL CHECK (classes_attended >= 0 AND classes_attended <= classes_held),
    isa1 INT NOT NULL CHECK (isa1 BETWEEN 0 AND 20),
    isa2 INT NOT NULL CHECK (isa2 BETWEEN 0 AND 20),
    tw_sl INT NOT NULL CHECK (tw_sl BETWEEN 0 AND 10),
    esa INT NOT NULL CHECK (esa BETWEEN 0 AND 50),
    total_marks INT NOT NULL CHECK (total_marks BETWEEN 0 AND 100),
    grade VARCHAR(2) NOT NULL,
    grade_points INT NOT NULL CHECK (grade_points BETWEEN 0 AND 10),
    status VARCHAR(20) NOT NULL,
    UNIQUE (student_id, section_id),
    FOREIGN KEY (student_id) REFERENCES students(student_id) ON DELETE CASCADE,
    FOREIGN KEY (section_id) REFERENCES sections(section_id) ON DELETE CASCADE
) ENGINE=InnoDB;

CREATE TABLE fee_accounts (
    account_id INT PRIMARY KEY,
    student_id INT UNIQUE NOT NULL,
    wallet_balance INT NOT NULL CHECK (wallet_balance >= 0),
    tuition_due INT NOT NULL CHECK (tuition_due >= 0),
    scholarship_credit INT NOT NULL DEFAULT 0,
    account_status VARCHAR(20) NOT NULL,
    FOREIGN KEY (student_id) REFERENCES students(student_id) ON DELETE CASCADE
) ENGINE=InnoDB;

-- Secondary & Composite Indexes
CREATE INDEX idx_students_dept_cgpa ON students(dept_id, cgpa DESC);
CREATE INDEX idx_students_city ON students(city);
CREATE INDEX idx_enrollments_student ON enrollments(student_id);
CREATE INDEX idx_enrollments_grade ON enrollments(grade);
CREATE INDEX idx_professors_salary ON professors(salary DESC);

-- Seed Data (1,004 Records)
INSERT INTO `departments` VALUES (1, 'CSE', 'Computer Science & Engineering', 'Tech Park Block A', 4500000, 1985);
INSERT INTO `departments` VALUES (2, 'ECE', 'Electronics & Communication', 'Main Academic Block B', 3800000, 1982);
INSERT INTO `departments` VALUES (3, 'AIDS', 'Artificial Intelligence & Data Science', 'Innovation Hub C', 4200000, 2020);
INSERT INTO `departments` VALUES (4, 'MECH', 'Mechanical Engineering', 'Workshop Complex D', 3400000, 1965);
INSERT INTO `departments` VALUES (5, 'CIVIL', 'Civil & Infrastructure Engineering', 'Heritage Block E', 2900000, 1960);
INSERT INTO `departments` VALUES (6, 'ROBO', 'Robotics & Automation', 'Mechatronics Wing F', 3950000, 2019);
INSERT INTO `departments` VALUES (7, 'BIOT', 'Biotechnology & Bioengineering', 'Life Sciences Center G', 3100000, 2004);
INSERT INTO `departments` VALUES (8, 'ARCH', 'School of Architecture', 'Design Studio H', 2750000, 1995);
INSERT INTO `classrooms` VALUES ('CR101', 'Tech Park Block A', 101, 70, 'Smart Lecture Hall');
INSERT INTO `classrooms` VALUES ('CR102', 'Tech Park Block A', 102, 70, 'Smart Lecture Hall');
INSERT INTO `classrooms` VALUES ('LAB-DBMS', 'Tech Park Block A', 204, 40, 'Database Systems Lab');
INSERT INTO `classrooms` VALUES ('LAB-OS', 'Tech Park Block A', 205, 40, 'Systems & OS Lab');
INSERT INTO `classrooms` VALUES ('CR201', 'Main Academic Block B', 201, 65, 'Lecture Hall');
INSERT INTO `classrooms` VALUES ('LAB-VLSI', 'Main Academic Block B', 210, 35, 'VLSI & Embedded Lab');
INSERT INTO `classrooms` VALUES ('CR301', 'Innovation Hub C', 301, 80, 'AI Amphitheater');
INSERT INTO `classrooms` VALUES ('LAB-GPU', 'Innovation Hub C', 305, 36, 'Deep Learning GPU Lab');
INSERT INTO `classrooms` VALUES ('CR401', 'Workshop Complex D', 104, 60, 'CAD Lecture Hall');
INSERT INTO `classrooms` VALUES ('LAB-THERM', 'Workshop Complex D', 112, 30, 'Thermodynamics Lab');
INSERT INTO `classrooms` VALUES ('CR501', 'Heritage Block E', 105, 65, 'Structural Hall');
INSERT INTO `classrooms` VALUES ('LAB-GEO', 'Heritage Block E', 110, 30, 'Geotechnical Lab');
INSERT INTO `classrooms` VALUES ('CR601', 'Mechatronics Wing F', 201, 55, 'Automation Studio');
INSERT INTO `classrooms` VALUES ('LAB-ROS', 'Mechatronics Wing F', 208, 32, 'ROS & Kinematics Lab');
INSERT INTO `classrooms` VALUES ('CR701', 'Life Sciences Center G', 102, 50, 'Bio Seminar Hall');
INSERT INTO `classrooms` VALUES ('LAB-GEN', 'Life Sciences Center G', 109, 28, 'Genomics Lab');
INSERT INTO `classrooms` VALUES ('CR801', 'Design Studio H', 101, 45, 'Drafting Studio');
INSERT INTO `classrooms` VALUES ('CR802', 'Design Studio H', 202, 45, 'Urban Design Studio');
INSERT INTO `classrooms` VALUES ('AUD-MAIN', 'Central Auditorium', 100, 300, 'Main Auditorium');
INSERT INTO `classrooms` VALUES ('SEM-01', 'Central Library Wing', 302, 120, 'Executive Seminar Hall');
INSERT INTO `professors` VALUES (101, 'Dr. Manjunath Gonal', 1, 'Professor & HOD', 162000, 2007, 'manjunath.gonal@unidb.edu.in', 'Distributed Databases');
INSERT INTO `professors` VALUES (102, 'Dr. Guruprasad Konnurmath', 1, 'Professor', 146000, 2013, 'guruprasad.konnurmath@unidb.edu.in', 'Query Optimization');
INSERT INTO `professors` VALUES (103, 'Dr. Siddharth Hugar', 1, 'Associate Professor', 124000, 2016, 'siddharth.hugar@unidb.edu.in', 'Systems & OS');
INSERT INTO `professors` VALUES (104, 'Prof. Karibasappa Deshpande', 1, 'Assistant Professor', 91000, 2023, 'karibasappa.deshpande@unidb.edu.in', 'Cryptography & Security');
INSERT INTO `professors` VALUES (105, 'Dr. Ashraf Unnisa', 2, 'Professor & HOD', 170000, 2008, 'ashraf.unnisa@unidb.edu.in', 'VLSI Design');
INSERT INTO `professors` VALUES (106, 'Dr. Nivedita Kulkarni', 2, 'Professor', 144000, 2013, 'nivedita.kulkarni@unidb.edu.in', '5G Signal Processing');
INSERT INTO `professors` VALUES (107, 'Dr. Rajeshwari Patil', 2, 'Associate Professor', 122000, 2018, 'rajeshwari.patil@unidb.edu.in', 'IoT Embedded Systems');
INSERT INTO `professors` VALUES (108, 'Prof. Prakash Joshi', 2, 'Assistant Professor', 95000, 2023, 'prakash.joshi@unidb.edu.in', 'RF Photonics');
INSERT INTO `professors` VALUES (109, 'Dr. Sandeep Rao', 3, 'Professor & HOD', 168000, 2006, 'sandeep.rao@unidb.edu.in', 'Large Language Models');
INSERT INTO `professors` VALUES (110, 'Dr. Meenakshi Bhat', 3, 'Professor', 138000, 2013, 'meenakshi.bhat@unidb.edu.in', 'Graph Neural Networks');
INSERT INTO `professors` VALUES (111, 'Dr. Arvind Shetty', 3, 'Associate Professor', 115000, 2016, 'arvind.shetty@unidb.edu.in', 'Causal Inference');
INSERT INTO `professors` VALUES (112, 'Prof. Kavitha Hegde', 3, 'Assistant Professor', 92000, 2021, 'kavitha.hegde@unidb.edu.in', 'Computer Vision');
INSERT INTO `professors` VALUES (113, 'Dr. Raghavendra Naik', 4, 'Professor & HOD', 168000, 2006, 'raghavendra.naik@unidb.edu.in', 'Computational Fluid Dynamics');
INSERT INTO `professors` VALUES (114, 'Dr. Shruti Kamat', 4, 'Professor', 148000, 2012, 'shruti.kamat@unidb.edu.in', 'Additive Manufacturing');
INSERT INTO `professors` VALUES (115, 'Dr. Vinayak Reddy', 4, 'Associate Professor', 124000, 2017, 'vinayak.reddy@unidb.edu.in', 'Thermal Systems');
INSERT INTO `professors` VALUES (116, 'Prof. Deepa Hiremath', 4, 'Assistant Professor', 91000, 2022, 'deepa.hiremath@unidb.edu.in', 'Composite Materials');
INSERT INTO `professors` VALUES (117, 'Dr. Harish Jadhav', 5, 'Professor & HOD', 165000, 2007, 'harish.jadhav@unidb.edu.in', 'Earthquake Engineering');
INSERT INTO `professors` VALUES (118, 'Dr. Sunita Chavan', 5, 'Professor', 143000, 2012, 'sunita.chavan@unidb.edu.in', 'Smart Transportation');
INSERT INTO `professors` VALUES (119, 'Dr. Nagaraj Savadatti', 5, 'Associate Professor', 122000, 2018, 'nagaraj.savadatti@unidb.edu.in', 'Sustainable Concrete');
INSERT INTO `professors` VALUES (120, 'Prof. Priyanka Angadi', 5, 'Assistant Professor', 89000, 2023, 'priyanka.angadi@unidb.edu.in', 'Hydrology');
INSERT INTO `professors` VALUES (121, 'Dr. Mahesh Bellad', 6, 'Professor & HOD', 166000, 2006, 'mahesh.bellad@unidb.edu.in', 'Autonomous Navigation');
INSERT INTO `professors` VALUES (122, 'Dr. Anitha Shirur', 6, 'Professor', 146000, 2013, 'anitha.shirur@unidb.edu.in', 'Soft Robotics');
INSERT INTO `professors` VALUES (123, 'Dr. Basavaraj Biradar', 6, 'Associate Professor', 118000, 2017, 'basavaraj.biradar@unidb.edu.in', 'SLAM & Perception');
INSERT INTO `professors` VALUES (124, 'Prof. Lakshmi Nadkarni', 6, 'Assistant Professor', 95000, 2021, 'lakshmi.nadkarni@unidb.edu.in', 'Control Theory');
INSERT INTO `professors` VALUES (125, 'Dr. Girish Goudar', 7, 'Professor & HOD', 171000, 2008, 'girish.goudar@unidb.edu.in', 'Synthetic Biology');
INSERT INTO `professors` VALUES (126, 'Dr. Padma Mathad', 7, 'Professor', 147000, 2012, 'padma.mathad@unidb.edu.in', 'Bioinformatics');
INSERT INTO `professors` VALUES (127, 'Dr. Santosh Pawar', 7, 'Associate Professor', 114000, 2018, 'santosh.pawar@unidb.edu.in', 'Bioprocess Engineering');
INSERT INTO `professors` VALUES (128, 'Prof. Rekha Katti', 7, 'Assistant Professor', 93000, 2022, 'rekha.katti@unidb.edu.in', 'Tissue Modeling');
INSERT INTO `professors` VALUES (129, 'Dr. Chetan Shinde', 8, 'Professor & HOD', 168000, 2007, 'chetan.shinde@unidb.edu.in', 'Bioclimatic Architecture');
INSERT INTO `professors` VALUES (130, 'Dr. Vandana Malagi', 8, 'Professor', 139000, 2012, 'vandana.malagi@unidb.edu.in', 'Urban Resilience');
INSERT INTO `professors` VALUES (131, 'Dr. Prashant Kamble', 8, 'Associate Professor', 123000, 2018, 'prashant.kamble@unidb.edu.in', 'Parametric Design');
INSERT INTO `professors` VALUES (132, 'Prof. Swati Vyas', 8, 'Assistant Professor', 95000, 2021, 'swati.vyas@unidb.edu.in', 'Heritage Conservation');
INSERT INTO `courses` VALUES ('26ECSC101', 'Data Structures & Algorithms', 1, 4, 2);
INSERT INTO `courses` VALUES ('26ECSC102', 'Discrete Mathematical Structures', 1, 4, 2);
INSERT INTO `courses` VALUES ('26ECSC201', 'Database Management System', 1, 4, 3);
INSERT INTO `courses` VALUES ('26ECSC202', 'Operating Systems Principles', 1, 4, 3);
INSERT INTO `courses` VALUES ('26ECSC301', 'Computer Networks & Protocols', 1, 3, 5);
INSERT INTO `courses` VALUES ('26ECSC401', 'Distributed Database Systems', 1, 4, 7);
INSERT INTO `courses` VALUES ('26EECE101', 'Digital Logic Design', 2, 4, 2);
INSERT INTO `courses` VALUES ('26EECE102', 'Signals & Systems', 2, 4, 3);
INSERT INTO `courses` VALUES ('26EECE201', 'Microcontrollers & Embedded IoT', 2, 4, 4);
INSERT INTO `courses` VALUES ('26EECE202', 'Analog Communication Systems', 2, 3, 4);
INSERT INTO `courses` VALUES ('26EECE301', 'CMOS VLSI Design', 2, 4, 6);
INSERT INTO `courses` VALUES ('26EECE401', 'Wireless 5G Networks', 2, 3, 7);
INSERT INTO `courses` VALUES ('26EADS101', 'Linear Algebra for Data Science', 3, 4, 2);
INSERT INTO `courses` VALUES ('26EADS102', 'Probability & Statistical Inference', 3, 4, 3);
INSERT INTO `courses` VALUES ('26EADS201', 'Machine Learning Foundations', 3, 4, 4);
INSERT INTO `courses` VALUES ('26EADS202', 'Data Mining & Warehousing', 3, 3, 5);
INSERT INTO `courses` VALUES ('26EADS301', 'Deep Learning Architectures', 3, 4, 6);
INSERT INTO `courses` VALUES ('26EADS401', 'Big Data & NoSQL Analytics', 3, 4, 7);
INSERT INTO `courses` VALUES ('26EMEC101', 'Engineering Mechanics', 4, 4, 2);
INSERT INTO `courses` VALUES ('26EMEC102', 'Engineering Thermodynamics', 4, 4, 3);
INSERT INTO `courses` VALUES ('26EMEC201', 'Fluid Mechanics & Machinery', 4, 4, 4);
INSERT INTO `courses` VALUES ('26EMEC202', 'Kinematics of Machines', 4, 3, 4);
INSERT INTO `courses` VALUES ('26EMEC301', 'Finite Element Analysis', 4, 4, 6);
INSERT INTO `courses` VALUES ('26EMEC401', 'Additive Manufacturing Systems', 4, 3, 7);
INSERT INTO `courses` VALUES ('26ECIV101', 'Strength of Materials', 5, 4, 2);
INSERT INTO `courses` VALUES ('26ECIV102', 'Surveying & Geomatics', 5, 3, 3);
INSERT INTO `courses` VALUES ('26ECIV201', 'Structural Analysis', 5, 4, 4);
INSERT INTO `courses` VALUES ('26ECIV202', 'Geotechnical Engineering', 5, 4, 5);
INSERT INTO `courses` VALUES ('26ECIV301', 'Transportation Planning', 5, 3, 6);
INSERT INTO `courses` VALUES ('26ECIV401', 'Smart Urban Infrastructure', 5, 3, 7);
INSERT INTO `courses` VALUES ('26EROB101', 'Sensors & Actuators', 6, 4, 2);
INSERT INTO `courses` VALUES ('26EROB102', 'Control Systems Engineering', 6, 4, 3);
INSERT INTO `courses` VALUES ('26EROB201', 'Robot Kinematics & Dynamics', 6, 4, 4);
INSERT INTO `courses` VALUES ('26EROB202', 'Embedded ROS Programming', 6, 4, 5);
INSERT INTO `courses` VALUES ('26EROB301', 'Autonomous Perception & SLAM', 6, 4, 6);
INSERT INTO `courses` VALUES ('26EROB401', 'Human-Robot Interaction', 6, 3, 7);
INSERT INTO `courses` VALUES ('26EBIO101', 'Cell Biology & Genetics', 7, 4, 2);
INSERT INTO `courses` VALUES ('26EBIO102', 'Biochemistry & Metabolism', 7, 4, 3);
INSERT INTO `courses` VALUES ('26EBIO201', 'Molecular Biology Techniques', 7, 4, 4);
INSERT INTO `courses` VALUES ('26EBIO202', 'Bioinformatics & Genomics', 7, 4, 5);
INSERT INTO `courses` VALUES ('26EBIO301', 'Bioprocess Engineering', 7, 3, 6);
INSERT INTO `courses` VALUES ('26EBIO401', 'Computational Systems Biology', 7, 4, 7);
INSERT INTO `courses` VALUES ('26EARC101', 'Architectural Design Studio I', 8, 4, 2);
INSERT INTO `courses` VALUES ('26EARC102', 'History of Built Environment', 8, 3, 3);
INSERT INTO `courses` VALUES ('26EARC201', 'Building Construction & Materials', 8, 4, 4);
INSERT INTO `courses` VALUES ('26EARC202', 'Climatology & Green Buildings', 8, 3, 5);
INSERT INTO `courses` VALUES ('26EARC301', 'Urban Design & Spatial Planning', 8, 4, 6);
INSERT INTO `courses` VALUES ('26EARC401', 'Parametric Architectural Systems', 8, 4, 7);
INSERT INTO `prerequisites` VALUES ('26ECSC201', '26ECSC101');
INSERT INTO `prerequisites` VALUES ('26ECSC201', '26ECSC102');
INSERT INTO `prerequisites` VALUES ('26ECSC202', '26ECSC101');
INSERT INTO `prerequisites` VALUES ('26ECSC301', '26ECSC202');
INSERT INTO `prerequisites` VALUES ('26ECSC401', '26ECSC201');
INSERT INTO `prerequisites` VALUES ('26ECSC401', '26ECSC301');
INSERT INTO `prerequisites` VALUES ('26EECE201', '26EECE101');
INSERT INTO `prerequisites` VALUES ('26EECE202', '26EECE102');
INSERT INTO `prerequisites` VALUES ('26EECE301', '26EECE101');
INSERT INTO `prerequisites` VALUES ('26EECE301', '26EECE201');
INSERT INTO `prerequisites` VALUES ('26EECE401', '26EECE202');
INSERT INTO `prerequisites` VALUES ('26EADS201', '26EADS101');
INSERT INTO `prerequisites` VALUES ('26EADS201', '26EADS102');
INSERT INTO `prerequisites` VALUES ('26EADS202', '26ECSC201');
INSERT INTO `prerequisites` VALUES ('26EADS301', '26EADS201');
INSERT INTO `prerequisites` VALUES ('26EADS401', '26EADS202');
INSERT INTO `prerequisites` VALUES ('26EADS401', '26ECSC201');
INSERT INTO `prerequisites` VALUES ('26EMEC201', '26EMEC101');
INSERT INTO `prerequisites` VALUES ('26EMEC202', '26EMEC101');
INSERT INTO `prerequisites` VALUES ('26EMEC301', '26EMEC201');
INSERT INTO `prerequisites` VALUES ('26EMEC401', '26EMEC301');
INSERT INTO `prerequisites` VALUES ('26ECIV201', '26ECIV101');
INSERT INTO `prerequisites` VALUES ('26ECIV202', '26ECIV101');
INSERT INTO `prerequisites` VALUES ('26ECIV301', '26ECIV102');
INSERT INTO `prerequisites` VALUES ('26ECIV401', '26ECIV201');
INSERT INTO `prerequisites` VALUES ('26EROB201', '26EROB102');
INSERT INTO `prerequisites` VALUES ('26EROB202', '26EROB101');
INSERT INTO `prerequisites` VALUES ('26EROB301', '26EROB201');
INSERT INTO `prerequisites` VALUES ('26EROB401', '26EROB301');
INSERT INTO `prerequisites` VALUES ('26EBIO201', '26EBIO101');
INSERT INTO `prerequisites` VALUES ('26EBIO202', '26EBIO102');
INSERT INTO `prerequisites` VALUES ('26EBIO401', '26EBIO202');
INSERT INTO `prerequisites` VALUES ('26EARC201', '26EARC101');
INSERT INTO `prerequisites` VALUES ('26EARC301', '26EARC202');
INSERT INTO `prerequisites` VALUES ('26EARC401', '26EARC301');
INSERT INTO `students` VALUES (1001, '01FE26BCS001', 'Deepak Mittal', 'M', 1, 2, 2026, 5.67, '01fe26bcs001@unidb.edu.in', 'Kalaburagi', 'Day Scholar', 'Standard');
INSERT INTO `students` VALUES (1002, '01FE23BCS002', 'Priya Hegde', 'F', 1, 7, 2023, 7.09, '01fe23bcs002@unidb.edu.in', 'Vijayapura', 'Day Scholar', 'Standard');
INSERT INTO `students` VALUES (1003, '01FE26BCS003', 'Akash Shetty', 'M', 1, 2, 2026, 7.76, '01fe26bcs003@unidb.edu.in', 'Kalaburagi', 'Day Scholar', 'Standard');
INSERT INTO `students` VALUES (1004, '01FE25BCS004', 'Mansi Gowda', 'F', 1, 4, 2025, 7.44, '01fe25bcs004@unidb.edu.in', 'Hubballi', 'Hosteller', 'Standard');
INSERT INTO `students` VALUES (1005, '01FE26BCS005', 'Parth Savadatti', 'M', 1, 2, 2026, 7.77, '01fe26bcs005@unidb.edu.in', 'Shivamogga', 'Day Scholar', 'Standard');
INSERT INTO `students` VALUES (1006, '01FE25BCS006', 'Archana Patil', 'F', 1, 4, 2025, 7.15, '01fe25bcs006@unidb.edu.in', 'Gadag', 'Hosteller', 'Standard');
INSERT INTO `students` VALUES (1007, '01FE26BCS007', 'Suraj Desai', 'M', 1, 2, 2026, 9.43, '01fe26bcs007@unidb.edu.in', 'Vijayapura', 'Day Scholar', 'Merit Gold');
INSERT INTO `students` VALUES (1008, '01FE26BCS008', 'Meghana Gowda', 'F', 1, 2, 2026, 7.65, '01fe26bcs008@unidb.edu.in', 'Gadag', 'Hosteller', 'Standard');
INSERT INTO `students` VALUES (1009, '01FE23BCS009', 'Ritesh Pillai', 'M', 1, 7, 2023, 7.0, '01fe23bcs009@unidb.edu.in', 'Davangere', 'Hosteller', 'Standard');
INSERT INTO `students` VALUES (1010, '01FE23BCS010', 'Keerthi Naik', 'F', 1, 8, 2023, 7.06, '01fe23bcs010@unidb.edu.in', 'Haveri', 'Hosteller', 'Standard');
INSERT INTO `students` VALUES (1011, '01FE25BCS011', 'Samarth Hegde', 'M', 1, 3, 2025, 9.68, '01fe25bcs011@unidb.edu.in', 'Vijayapura', 'Hosteller', 'Merit Gold');
INSERT INTO `students` VALUES (1012, '01FE24BCS012', 'Harshita Angadi', 'F', 1, 5, 2024, 7.49, '01fe24bcs012@unidb.edu.in', 'Udupi', 'Hosteller', 'Standard');
INSERT INTO `students` VALUES (1013, '01FE25BCS013', 'Karthik Deshpande', 'M', 1, 4, 2025, 7.31, '01fe25bcs013@unidb.edu.in', 'Hubballi', 'Hosteller', 'Standard');
INSERT INTO `students` VALUES (1014, '01FE26BCS014', 'Spoorthi Shetty', 'F', 1, 2, 2026, 8.09, '01fe26bcs014@unidb.edu.in', 'Mangaluru', 'Hosteller', 'Standard');
INSERT INTO `students` VALUES (1015, '01FE26BCS015', 'Aryan Pawar', 'M', 1, 2, 2026, 9.49, '01fe26bcs015@unidb.edu.in', 'Bengaluru', 'Day Scholar', 'Merit Gold');
INSERT INTO `students` VALUES (1016, '01FE26BCS016', 'Pragati Deshpande', 'F', 1, 2, 2026, 8.44, '01fe26bcs016@unidb.edu.in', 'Haveri', 'Hosteller', 'Standard');
INSERT INTO `students` VALUES (1017, '01FE24BCS017', 'Kiran Reddy', 'M', 1, 5, 2024, 7.98, '01fe24bcs017@unidb.edu.in', 'Mangaluru', 'Day Scholar', 'Standard');
INSERT INTO `students` VALUES (1018, '01FE25BCS018', 'Bhavana Tambe', 'F', 1, 3, 2025, 9.31, '01fe25bcs018@unidb.edu.in', 'Kalaburagi', 'Day Scholar', 'Merit Gold');
INSERT INTO `students` VALUES (1019, '01FE24BCS019', 'Abhishek Savadatti', 'M', 1, 6, 2024, 9.39, '01fe24bcs019@unidb.edu.in', 'Haveri', 'Day Scholar', 'Merit Gold');
INSERT INTO `students` VALUES (1020, '01FE23BCS020', 'Divya Sharma', 'F', 1, 7, 2023, 9.31, '01fe23bcs020@unidb.edu.in', 'Gadag', 'Day Scholar', 'Merit Gold');
INSERT INTO `students` VALUES (1021, '01FE25BEC001', 'Rahul Kulkarni', 'M', 2, 3, 2025, 9.31, '01fe25bec001@unidb.edu.in', 'Hyderabad', 'Hosteller', 'Merit Gold');
INSERT INTO `students` VALUES (1022, '01FE25BEC002', 'Nandini Nair', 'F', 2, 3, 2025, 9.11, '01fe25bec002@unidb.edu.in', 'Belagavi', 'Day Scholar', 'Merit Silver');
INSERT INTO `students` VALUES (1023, '01FE23BEC003', 'Kushal Bhat', 'M', 2, 8, 2023, 7.39, '01fe23bec003@unidb.edu.in', 'Mangaluru', 'Hosteller', 'Standard');
INSERT INTO `students` VALUES (1024, '01FE25BEC004', 'Spoorthi Siddiqa', 'F', 2, 4, 2025, 8.12, '01fe25bec004@unidb.edu.in', 'Bengaluru', 'Hosteller', 'Standard');
INSERT INTO `students` VALUES (1025, '01FE23BEC005', 'Manoj Nandi', 'M', 2, 7, 2023, 7.99, '01fe23bec005@unidb.edu.in', 'Davangere', 'Hosteller', 'Standard');
INSERT INTO `students` VALUES (1026, '01FE23BEC006', 'Apeksha Kini', 'F', 2, 8, 2023, 8.54, '01fe23bec006@unidb.edu.in', 'Pune', 'Hosteller', 'Merit Silver');
INSERT INTO `students` VALUES (1027, '01FE25BEC007', 'Siddharth Katti', 'M', 2, 4, 2025, 9.56, '01fe25bec007@unidb.edu.in', 'Ballari', 'Day Scholar', 'Merit Gold');
INSERT INTO `students` VALUES (1028, '01FE23BEC008', 'Sahana Hiremath', 'F', 2, 8, 2023, 8.68, '01fe23bec008@unidb.edu.in', 'Vijayapura', 'Day Scholar', 'Merit Silver');
INSERT INTO `students` VALUES (1029, '01FE23BEC009', 'Omkar Gowda', 'M', 2, 7, 2023, 8.51, '01fe23bec009@unidb.edu.in', 'Mangaluru', 'Hosteller', 'Merit Silver');
INSERT INTO `students` VALUES (1030, '01FE26BEC010', 'Bhavana Kulkarni', 'F', 2, 2, 2026, 8.48, '01fe26bec010@unidb.edu.in', 'Hyderabad', 'Day Scholar', 'Standard');
INSERT INTO `students` VALUES (1031, '01FE24BEC011', 'Shreyas Biradar', 'M', 2, 5, 2024, 6.98, '01fe24bec011@unidb.edu.in', 'Mangaluru', 'Hosteller', 'Standard');
INSERT INTO `students` VALUES (1032, '01FE23BEC012', 'Shreya Sharma', 'F', 2, 7, 2023, 6.26, '01fe23bec012@unidb.edu.in', 'Kalaburagi', 'Day Scholar', 'Standard');
INSERT INTO `students` VALUES (1033, '01FE23BEC013', 'Suhas Hegde', 'M', 2, 7, 2023, 7.53, '01fe23bec013@unidb.edu.in', 'Dharwad', 'Day Scholar', 'Standard');
INSERT INTO `students` VALUES (1034, '01FE26BEC014', 'Ananya Verma', 'F', 2, 2, 2026, 9.12, '01fe26bec014@unidb.edu.in', 'Davangere', 'Hosteller', 'Merit Silver');
INSERT INTO `students` VALUES (1035, '01FE25BEC015', 'Nitin Sharma', 'M', 2, 4, 2025, 7.29, '01fe25bec015@unidb.edu.in', 'Shivamogga', 'Day Scholar', 'Standard');
INSERT INTO `students` VALUES (1036, '01FE24BEC016', 'Sinchana Jadhav', 'F', 2, 5, 2024, 9.2, '01fe24bec016@unidb.edu.in', 'Vijayapura', 'Hosteller', 'Merit Gold');
INSERT INTO `students` VALUES (1037, '01FE26BEC017', 'Chaitanya Agarwal', 'M', 2, 2, 2026, 7.79, '01fe26bec017@unidb.edu.in', 'Mangaluru', 'Hosteller', 'Standard');
INSERT INTO `students` VALUES (1038, '01FE24BEC018', 'Meghana Kulkarni', 'F', 2, 6, 2024, 9.29, '01fe24bec018@unidb.edu.in', 'Dharwad', 'Day Scholar', 'Merit Gold');
INSERT INTO `students` VALUES (1039, '01FE23BEC019', 'Kiran Siddiqa', 'M', 2, 7, 2023, 7.78, '01fe23bec019@unidb.edu.in', 'Mysuru', 'Day Scholar', 'Standard');
INSERT INTO `students` VALUES (1040, '01FE25BEC020', 'Neha Siddiqa', 'F', 2, 4, 2025, 8.79, '01fe25bec020@unidb.edu.in', 'Ballari', 'Day Scholar', 'Merit Silver');
INSERT INTO `students` VALUES (1041, '01FE26BAD001', 'Darshan Nandi', 'M', 3, 2, 2026, 8.11, '01fe26bad001@unidb.edu.in', 'Hyderabad', 'Hosteller', 'Standard');
INSERT INTO `students` VALUES (1042, '01FE23BAD002', 'Shreya Siddiqa', 'F', 3, 7, 2023, 7.92, '01fe23bad002@unidb.edu.in', 'Hubballi', 'Day Scholar', 'Standard');
INSERT INTO `students` VALUES (1043, '01FE24BAD003', 'Yash Reddy', 'M', 3, 5, 2024, 9.24, '01fe24bad003@unidb.edu.in', 'Mysuru', 'Hosteller', 'Merit Gold');
INSERT INTO `students` VALUES (1044, '01FE25BAD004', 'Tanvi Shenoy', 'F', 3, 3, 2025, 8.05, '01fe25bad004@unidb.edu.in', 'Hyderabad', 'Day Scholar', 'Standard');
INSERT INTO `students` VALUES (1045, '01FE24BAD005', 'Anirudh Agarwal', 'M', 3, 6, 2024, 9.58, '01fe24bad005@unidb.edu.in', 'Gadag', 'Day Scholar', 'Merit Gold');
INSERT INTO `students` VALUES (1046, '01FE24BAD006', 'Bhavana Desai', 'F', 3, 5, 2024, 8.97, '01fe24bad006@unidb.edu.in', 'Pune', 'Day Scholar', 'Merit Silver');
INSERT INTO `students` VALUES (1047, '01FE25BAD007', 'Vishal Bellad', 'M', 3, 3, 2025, 8.42, '01fe25bad007@unidb.edu.in', 'Shivamogga', 'Day Scholar', 'Standard');
INSERT INTO `students` VALUES (1048, '01FE26BAD008', 'Harshita Pillai', 'F', 3, 2, 2026, 9.58, '01fe26bad008@unidb.edu.in', 'Mysuru', 'Day Scholar', 'Merit Gold');
INSERT INTO `students` VALUES (1049, '01FE23BAD009', 'Harsha Pawar', 'M', 3, 8, 2023, 8.05, '01fe23bad009@unidb.edu.in', 'Kalaburagi', 'Day Scholar', 'Standard');
INSERT INTO `students` VALUES (1050, '01FE23BAD010', 'Sahana Naik', 'F', 3, 8, 2023, 9.34, '01fe23bad010@unidb.edu.in', 'Ballari', 'Day Scholar', 'Merit Gold');
INSERT INTO `students` VALUES (1051, '01FE25BAD011', 'Vivaan Menon', 'M', 3, 4, 2025, 7.22, '01fe25bad011@unidb.edu.in', 'Pune', 'Hosteller', 'Standard');
INSERT INTO `students` VALUES (1052, '01FE23BAD012', 'Keerthi Pawar', 'F', 3, 8, 2023, 6.21, '01fe23bad012@unidb.edu.in', 'Mangaluru', 'Hosteller', 'Standard');
INSERT INTO `students` VALUES (1053, '01FE25BAD013', 'Gaurav Hegde', 'M', 3, 4, 2025, 8.01, '01fe25bad013@unidb.edu.in', 'Haveri', 'Day Scholar', 'Standard');
INSERT INTO `students` VALUES (1054, '01FE25BAD014', 'Pooja Kamat', 'F', 3, 3, 2025, 8.37, '01fe25bad014@unidb.edu.in', 'Shivamogga', 'Day Scholar', 'Standard');
INSERT INTO `students` VALUES (1055, '01FE24BAD015', 'Nitin Rao', 'M', 3, 5, 2024, 7.83, '01fe24bad015@unidb.edu.in', 'Belagavi', 'Hosteller', 'Standard');
INSERT INTO `students` VALUES (1056, '01FE25BAD016', 'Bhoomika Siddiqa', 'F', 3, 3, 2025, 8.74, '01fe25bad016@unidb.edu.in', 'Vijayapura', 'Hosteller', 'Merit Silver');
INSERT INTO `students` VALUES (1057, '01FE23BAD017', 'Harsha Biradar', 'M', 3, 7, 2023, 7.68, '01fe23bad017@unidb.edu.in', 'Davangere', 'Day Scholar', 'Standard');
INSERT INTO `students` VALUES (1058, '01FE25BAD018', 'Bhoomika Vyas', 'F', 3, 4, 2025, 7.42, '01fe25bad018@unidb.edu.in', 'Pune', 'Day Scholar', 'Standard');
INSERT INTO `students` VALUES (1059, '01FE23BAD019', 'Vishal Hegde', 'M', 3, 8, 2023, 8.7, '01fe23bad019@unidb.edu.in', 'Hyderabad', 'Day Scholar', 'Merit Silver');
INSERT INTO `students` VALUES (1060, '01FE25BAD020', 'Simran Bellad', 'F', 3, 3, 2025, 7.24, '01fe25bad020@unidb.edu.in', 'Dharwad', 'Day Scholar', 'Standard');
INSERT INTO `students` VALUES (1061, '01FE25BME001', 'Suraj Iyer', 'M', 4, 4, 2025, 6.76, '01fe25bme001@unidb.edu.in', 'Bengaluru', 'Day Scholar', 'Standard');
INSERT INTO `students` VALUES (1062, '01FE24BME002', 'Kavya Menon', 'F', 4, 6, 2024, 8.24, '01fe24bme002@unidb.edu.in', 'Udupi', 'Hosteller', 'Standard');
INSERT INTO `students` VALUES (1063, '01FE24BME003', 'Sagar Verma', 'M', 4, 6, 2024, 8.35, '01fe24bme003@unidb.edu.in', 'Mysuru', 'Hosteller', 'Standard');
INSERT INTO `students` VALUES (1064, '01FE25BME004', 'Archana Chavan', 'F', 4, 4, 2025, 7.42, '01fe25bme004@unidb.edu.in', 'Shivamogga', 'Hosteller', 'Standard');
INSERT INTO `students` VALUES (1065, '01FE23BME005', 'Arjun Nair', 'M', 4, 7, 2023, 8.71, '01fe23bme005@unidb.edu.in', 'Kalaburagi', 'Day Scholar', 'Merit Silver');
INSERT INTO `students` VALUES (1066, '01FE26BME006', 'Keerthi Hegde', 'F', 4, 2, 2026, 7.93, '01fe26bme006@unidb.edu.in', 'Mangaluru', 'Hosteller', 'Standard');
INSERT INTO `students` VALUES (1067, '01FE26BME007', 'Varun Biradar', 'M', 4, 2, 2026, 6.17, '01fe26bme007@unidb.edu.in', 'Ballari', 'Hosteller', 'Standard');
INSERT INTO `students` VALUES (1068, '01FE25BME008', 'Harshita Naik', 'F', 4, 3, 2025, 7.97, '01fe25bme008@unidb.edu.in', 'Dharwad', 'Day Scholar', 'Standard');
INSERT INTO `students` VALUES (1069, '01FE25BME009', 'Nikhil Shinde', 'M', 4, 4, 2025, 6.23, '01fe25bme009@unidb.edu.in', 'Hubballi', 'Hosteller', 'Standard');
INSERT INTO `students` VALUES (1070, '01FE24BME010', 'Ayesha Verma', 'F', 4, 6, 2024, 8.11, '01fe24bme010@unidb.edu.in', 'Shivamogga', 'Day Scholar', 'Standard');
INSERT INTO `students` VALUES (1071, '01FE26BME011', 'Deepak Goudar', 'M', 4, 2, 2026, 7.45, '01fe26bme011@unidb.edu.in', 'Shivamogga', 'Day Scholar', 'Standard');
INSERT INTO `students` VALUES (1072, '01FE23BME012', 'Divya Gowda', 'F', 4, 7, 2023, 7.41, '01fe23bme012@unidb.edu.in', 'Hyderabad', 'Hosteller', 'Standard');
INSERT INTO `students` VALUES (1073, '01FE24BME013', 'Tejas Goudar', 'M', 4, 6, 2024, 6.89, '01fe24bme013@unidb.edu.in', 'Hubballi', 'Hosteller', 'Standard');
INSERT INTO `students` VALUES (1074, '01FE23BME014', 'Vaishnavi Bellad', 'F', 4, 8, 2023, 6.46, '01fe23bme014@unidb.edu.in', 'Gadag', 'Day Scholar', 'Standard');
INSERT INTO `students` VALUES (1075, '01FE24BME015', 'Arjun Bhat', 'M', 4, 5, 2024, 7.18, '01fe24bme015@unidb.edu.in', 'Hyderabad', 'Day Scholar', 'Standard');
INSERT INTO `students` VALUES (1076, '01FE26BME016', 'Tanvi Rao', 'F', 4, 2, 2026, 9.09, '01fe26bme016@unidb.edu.in', 'Hyderabad', 'Hosteller', 'Merit Silver');
INSERT INTO `students` VALUES (1077, '01FE23BME017', 'Aditya Rao', 'M', 4, 7, 2023, 7.12, '01fe23bme017@unidb.edu.in', 'Gadag', 'Hosteller', 'Standard');
INSERT INTO `students` VALUES (1078, '01FE23BME018', 'Chitra Iyer', 'F', 4, 7, 2023, 9.05, '01fe23bme018@unidb.edu.in', 'Pune', 'Hosteller', 'Merit Silver');
INSERT INTO `students` VALUES (1079, '01FE24BME019', 'Tanmay Rao', 'M', 4, 6, 2024, 8.15, '01fe24bme019@unidb.edu.in', 'Hubballi', 'Hosteller', 'Standard');
INSERT INTO `students` VALUES (1080, '01FE26BME020', 'Shreya Jadhav', 'F', 4, 2, 2026, 7.79, '01fe26bme020@unidb.edu.in', 'Pune', 'Day Scholar', 'Standard');
INSERT INTO `students` VALUES (1081, '01FE25BCV001', 'Shreyas Mittal', 'M', 5, 4, 2025, 8.15, '01fe25bcv001@unidb.edu.in', 'Dharwad', 'Day Scholar', 'Standard');
INSERT INTO `students` VALUES (1082, '01FE26BCV002', 'Sinchana Vyas', 'F', 5, 2, 2026, 8.76, '01fe26bcv002@unidb.edu.in', 'Hubballi', 'Day Scholar', 'Merit Silver');
INSERT INTO `students` VALUES (1083, '01FE26BCV003', 'Aditya Agarwal', 'M', 5, 2, 2026, 8.68, '01fe26bcv003@unidb.edu.in', 'Ballari', 'Hosteller', 'Merit Silver');
INSERT INTO `students` VALUES (1084, '01FE24BCV004', 'Diya Shinde', 'F', 5, 5, 2024, 7.52, '01fe24bcv004@unidb.edu.in', 'Hyderabad', 'Hosteller', 'Standard');
INSERT INTO `students` VALUES (1085, '01FE26BCV005', 'Kushal Savadatti', 'M', 5, 2, 2026, 8.07, '01fe26bcv005@unidb.edu.in', 'Belagavi', 'Day Scholar', 'Standard');
INSERT INTO `students` VALUES (1086, '01FE25BCV006', 'Tanvi Siddiqa', 'F', 5, 4, 2025, 8.21, '01fe25bcv006@unidb.edu.in', 'Bengaluru', 'Day Scholar', 'Standard');
INSERT INTO `students` VALUES (1087, '01FE23BCV007', 'Tejas Menon', 'M', 5, 8, 2023, 9.95, '01fe23bcv007@unidb.edu.in', 'Dharwad', 'Day Scholar', 'Merit Gold');
INSERT INTO `students` VALUES (1088, '01FE26BCV008', 'Isha Gowda', 'F', 5, 2, 2026, 7.49, '01fe26bcv008@unidb.edu.in', 'Ballari', 'Hosteller', 'Standard');
INSERT INTO `students` VALUES (1089, '01FE24BCV009', 'Karthik Kamat', 'M', 5, 5, 2024, 7.43, '01fe24bcv009@unidb.edu.in', 'Ballari', 'Hosteller', 'Standard');
INSERT INTO `students` VALUES (1090, '01FE24BCV010', 'Nikita Pillai', 'F', 5, 6, 2024, 8.28, '01fe24bcv010@unidb.edu.in', 'Dharwad', 'Day Scholar', 'Standard');
INSERT INTO `students` VALUES (1091, '01FE23BCV011', 'Tanmay Savadatti', 'M', 5, 7, 2023, 7.11, '01fe23bcv011@unidb.edu.in', 'Dharwad', 'Hosteller', 'Standard');
INSERT INTO `students` VALUES (1092, '01FE24BCV012', 'Nidhi Tambe', 'F', 5, 5, 2024, 8.78, '01fe24bcv012@unidb.edu.in', 'Mangaluru', 'Hosteller', 'Merit Silver');
INSERT INTO `students` VALUES (1093, '01FE26BCV013', 'Harsha Siddiqa', 'M', 5, 2, 2026, 9.57, '01fe26bcv013@unidb.edu.in', 'Hubballi', 'Day Scholar', 'Merit Gold');
INSERT INTO `students` VALUES (1094, '01FE24BCV014', 'Shreya Chavan', 'F', 5, 6, 2024, 8.87, '01fe24bcv014@unidb.edu.in', 'Belagavi', 'Hosteller', 'Merit Silver');
INSERT INTO `students` VALUES (1095, '01FE26BCV015', 'Pranav Kamble', 'M', 5, 2, 2026, 8.09, '01fe26bcv015@unidb.edu.in', 'Hyderabad', 'Hosteller', 'Standard');
INSERT INTO `students` VALUES (1096, '01FE24BCV016', 'Pooja Angadi', 'F', 5, 6, 2024, 6.88, '01fe24bcv016@unidb.edu.in', 'Mangaluru', 'Day Scholar', 'Standard');
INSERT INTO `students` VALUES (1097, '01FE26BCV017', 'Omkar Tambe', 'M', 5, 2, 2026, 8.15, '01fe26bcv017@unidb.edu.in', 'Davangere', 'Day Scholar', 'Standard');
INSERT INTO `students` VALUES (1098, '01FE23BCV018', 'Kavya Hegde', 'F', 5, 8, 2023, 7.59, '01fe23bcv018@unidb.edu.in', 'Mysuru', 'Day Scholar', 'Standard');
INSERT INTO `students` VALUES (1099, '01FE25BCV019', 'Ritesh Kini', 'M', 5, 3, 2025, 7.7, '01fe25bcv019@unidb.edu.in', 'Udupi', 'Hosteller', 'Standard');
INSERT INTO `students` VALUES (1100, '01FE26BCV020', 'Srushti Joshi', 'F', 5, 2, 2026, 8.32, '01fe26bcv020@unidb.edu.in', 'Gadag', 'Day Scholar', 'Standard');
INSERT INTO `students` VALUES (1101, '01FE26BRB001', 'Ritesh Shenoy', 'M', 6, 2, 2026, 8.33, '01fe26brb001@unidb.edu.in', 'Ballari', 'Day Scholar', 'Standard');
INSERT INTO `students` VALUES (1102, '01FE26BRB002', 'Divya Hiremath', 'F', 6, 2, 2026, 7.75, '01fe26brb002@unidb.edu.in', 'Pune', 'Hosteller', 'Standard');
INSERT INTO `students` VALUES (1103, '01FE25BRB003', 'Vikram Hegde', 'M', 6, 4, 2025, 9.15, '01fe25brb003@unidb.edu.in', 'Shivamogga', 'Day Scholar', 'Merit Silver');
INSERT INTO `students` VALUES (1104, '01FE26BRB004', 'Tanvi Shinde', 'F', 6, 2, 2026, 7.53, '01fe26brb004@unidb.edu.in', 'Mangaluru', 'Day Scholar', 'Standard');
INSERT INTO `students` VALUES (1105, '01FE24BRB005', 'Darshan Jadhav', 'M', 6, 6, 2024, 9.5, '01fe24brb005@unidb.edu.in', 'Mysuru', 'Day Scholar', 'Merit Gold');
INSERT INTO `students` VALUES (1106, '01FE25BRB006', 'Bhavana Patil', 'F', 6, 4, 2025, 8.04, '01fe25brb006@unidb.edu.in', 'Vijayapura', 'Hosteller', 'Standard');
INSERT INTO `students` VALUES (1107, '01FE25BRB007', 'Aryan Mittal', 'M', 6, 4, 2025, 9.31, '01fe25brb007@unidb.edu.in', 'Udupi', 'Hosteller', 'Merit Gold');
INSERT INTO `students` VALUES (1108, '01FE26BRB008', 'Vaishnavi Verma', 'F', 6, 2, 2026, 8.25, '01fe26brb008@unidb.edu.in', 'Hubballi', 'Hosteller', 'Standard');
INSERT INTO `students` VALUES (1109, '01FE26BRB009', 'Rahul Kamble', 'M', 6, 2, 2026, 7.23, '01fe26brb009@unidb.edu.in', 'Mangaluru', 'Day Scholar', 'Standard');
INSERT INTO `students` VALUES (1110, '01FE26BRB010', 'Pooja Reddy', 'F', 6, 2, 2026, 8.07, '01fe26brb010@unidb.edu.in', 'Gadag', 'Day Scholar', 'Standard');
INSERT INTO `students` VALUES (1111, '01FE25BRB011', 'Shreyas Chavan', 'M', 6, 3, 2025, 8.25, '01fe25brb011@unidb.edu.in', 'Belagavi', 'Hosteller', 'Standard');
INSERT INTO `students` VALUES (1112, '01FE23BRB012', 'Harshita Bhat', 'F', 6, 7, 2023, 6.76, '01fe23brb012@unidb.edu.in', 'Haveri', 'Day Scholar', 'Standard');
INSERT INTO `students` VALUES (1113, '01FE24BRB013', 'Pranav Shinde', 'M', 6, 5, 2024, 9.95, '01fe24brb013@unidb.edu.in', 'Gadag', 'Day Scholar', 'Merit Gold');
INSERT INTO `students` VALUES (1114, '01FE26BRB014', 'Aishwarya Kulkarni', 'F', 6, 2, 2026, 7.5, '01fe26brb014@unidb.edu.in', 'Bengaluru', 'Day Scholar', 'Standard');
INSERT INTO `students` VALUES (1115, '01FE25BRB015', 'Ritesh Vyas', 'M', 6, 3, 2025, 8.72, '01fe25brb015@unidb.edu.in', 'Dharwad', 'Day Scholar', 'Merit Silver');
INSERT INTO `students` VALUES (1116, '01FE24BRB016', 'Pragati Agarwal', 'F', 6, 6, 2024, 9.38, '01fe24brb016@unidb.edu.in', 'Belagavi', 'Day Scholar', 'Merit Gold');
INSERT INTO `students` VALUES (1117, '01FE25BRB017', 'Varun Kini', 'M', 6, 4, 2025, 7.84, '01fe25brb017@unidb.edu.in', 'Vijayapura', 'Hosteller', 'Standard');
INSERT INTO `students` VALUES (1118, '01FE25BRB018', 'Aishwarya Nair', 'F', 6, 4, 2025, 7.3, '01fe25brb018@unidb.edu.in', 'Vijayapura', 'Day Scholar', 'Standard');
INSERT INTO `students` VALUES (1119, '01FE26BRB019', 'Kiran Tambe', 'M', 6, 2, 2026, 7.38, '01fe26brb019@unidb.edu.in', 'Dharwad', 'Day Scholar', 'Standard');
INSERT INTO `students` VALUES (1120, '01FE24BRB020', 'Sinchana Mathad', 'F', 6, 6, 2024, 8.02, '01fe24brb020@unidb.edu.in', 'Ballari', 'Day Scholar', 'Standard');
INSERT INTO `students` VALUES (1121, '01FE23BBT001', 'Parth Verma', 'M', 7, 7, 2023, 7.82, '01fe23bbt001@unidb.edu.in', 'Pune', 'Day Scholar', 'Standard');
INSERT INTO `students` VALUES (1122, '01FE26BBT002', 'Sahana Bellad', 'F', 7, 2, 2026, 5.76, '01fe26bbt002@unidb.edu.in', 'Udupi', 'Hosteller', 'Standard');
INSERT INTO `students` VALUES (1123, '01FE26BBT003', 'Suhas Nair', 'M', 7, 2, 2026, 7.48, '01fe26bbt003@unidb.edu.in', 'Hubballi', 'Day Scholar', 'Standard');
INSERT INTO `students` VALUES (1124, '01FE26BBT004', 'Ananya Katti', 'F', 7, 2, 2026, 8.73, '01fe26bbt004@unidb.edu.in', 'Dharwad', 'Hosteller', 'Merit Silver');
INSERT INTO `students` VALUES (1125, '01FE23BBT005', 'Dev Deshpande', 'M', 7, 8, 2023, 6.58, '01fe23bbt005@unidb.edu.in', 'Vijayapura', 'Day Scholar', 'Standard');
INSERT INTO `students` VALUES (1126, '01FE23BBT006', 'Divya Reddy', 'F', 7, 7, 2023, 9.55, '01fe23bbt006@unidb.edu.in', 'Davangere', 'Hosteller', 'Merit Gold');
INSERT INTO `students` VALUES (1127, '01FE26BBT007', 'Nitin Shenoy', 'M', 7, 2, 2026, 9.5, '01fe26bbt007@unidb.edu.in', 'Dharwad', 'Day Scholar', 'Merit Gold');
INSERT INTO `students` VALUES (1128, '01FE23BBT008', 'Kavya Bhat', 'F', 7, 8, 2023, 9.53, '01fe23bbt008@unidb.edu.in', 'Dharwad', 'Hosteller', 'Merit Gold');
INSERT INTO `students` VALUES (1129, '01FE26BBT009', 'Vivaan Hiremath', 'M', 7, 2, 2026, 9.04, '01fe26bbt009@unidb.edu.in', 'Gadag', 'Hosteller', 'Merit Silver');
INSERT INTO `students` VALUES (1130, '01FE26BBT010', 'Pragati Siddiqa', 'F', 7, 2, 2026, 7.74, '01fe26bbt010@unidb.edu.in', 'Bengaluru', 'Day Scholar', 'Standard');
INSERT INTO `students` VALUES (1131, '01FE23BBT011', 'Ritesh Naik', 'M', 7, 8, 2023, 7.47, '01fe23bbt011@unidb.edu.in', 'Belagavi', 'Hosteller', 'Standard');
INSERT INTO `students` VALUES (1132, '01FE24BBT012', 'Nidhi Naik', 'F', 7, 6, 2024, 8.47, '01fe24bbt012@unidb.edu.in', 'Mangaluru', 'Day Scholar', 'Standard');
INSERT INTO `students` VALUES (1133, '01FE26BBT013', 'Darshan Savadatti', 'M', 7, 2, 2026, 9.95, '01fe26bbt013@unidb.edu.in', 'Hyderabad', 'Day Scholar', 'Merit Gold');
INSERT INTO `students` VALUES (1134, '01FE25BBT014', 'Rakshitha Rao', 'F', 7, 3, 2025, 7.77, '01fe25bbt014@unidb.edu.in', 'Shivamogga', 'Day Scholar', 'Standard');
INSERT INTO `students` VALUES (1135, '01FE23BBT015', 'Yash Iyer', 'M', 7, 7, 2023, 6.59, '01fe23bbt015@unidb.edu.in', 'Davangere', 'Day Scholar', 'Standard');
INSERT INTO `students` VALUES (1136, '01FE25BBT016', 'Shreya Gowda', 'F', 7, 3, 2025, 7.55, '01fe25bbt016@unidb.edu.in', 'Udupi', 'Day Scholar', 'Standard');
INSERT INTO `students` VALUES (1137, '01FE24BBT017', 'Darshan Gowda', 'M', 7, 6, 2024, 9.23, '01fe24bbt017@unidb.edu.in', 'Haveri', 'Hosteller', 'Merit Gold');
INSERT INTO `students` VALUES (1138, '01FE25BBT018', 'Sneha Menon', 'F', 7, 3, 2025, 7.46, '01fe25bbt018@unidb.edu.in', 'Kalaburagi', 'Day Scholar', 'Standard');
INSERT INTO `students` VALUES (1139, '01FE26BBT019', 'Varun Kamat', 'M', 7, 2, 2026, 7.89, '01fe26bbt019@unidb.edu.in', 'Belagavi', 'Hosteller', 'Standard');
INSERT INTO `students` VALUES (1140, '01FE25BBT020', 'Chitra Chavan', 'F', 7, 4, 2025, 8.84, '01fe25bbt020@unidb.edu.in', 'Mysuru', 'Hosteller', 'Merit Silver');
INSERT INTO `students` VALUES (1141, '01FE24BAR001', 'Deepak Rao', 'M', 8, 5, 2024, 8.79, '01fe24bar001@unidb.edu.in', 'Hubballi', 'Hosteller', 'Merit Silver');
INSERT INTO `students` VALUES (1142, '01FE26BAR002', 'Tanvi Kamble', 'F', 8, 2, 2026, 8.09, '01fe26bar002@unidb.edu.in', 'Davangere', 'Hosteller', 'Standard');
INSERT INTO `students` VALUES (1143, '01FE26BAR003', 'Hrishikesh Kamble', 'M', 8, 2, 2026, 8.6, '01fe26bar003@unidb.edu.in', 'Dharwad', 'Day Scholar', 'Merit Silver');
INSERT INTO `students` VALUES (1144, '01FE26BAR004', 'Nikita Shinde', 'F', 8, 2, 2026, 7.7, '01fe26bar004@unidb.edu.in', 'Hubballi', 'Day Scholar', 'Standard');
INSERT INTO `students` VALUES (1145, '01FE23BAR005', 'Rohan Kini', 'M', 8, 8, 2023, 6.92, '01fe23bar005@unidb.edu.in', 'Mysuru', 'Day Scholar', 'Standard');
INSERT INTO `students` VALUES (1146, '01FE24BAR006', 'Tanvi Shetty', 'F', 8, 6, 2024, 9.01, '01fe24bar006@unidb.edu.in', 'Davangere', 'Hosteller', 'Merit Silver');
INSERT INTO `students` VALUES (1147, '01FE23BAR007', 'Sagar Nandi', 'M', 8, 7, 2023, 9.11, '01fe23bar007@unidb.edu.in', 'Haveri', 'Day Scholar', 'Merit Silver');
INSERT INTO `students` VALUES (1148, '01FE24BAR008', 'Bhoomika Jadhav', 'F', 8, 6, 2024, 9.95, '01fe24bar008@unidb.edu.in', 'Vijayapura', 'Day Scholar', 'Merit Gold');
INSERT INTO `students` VALUES (1149, '01FE24BAR009', 'Anirudh Goudar', 'M', 8, 5, 2024, 9.28, '01fe24bar009@unidb.edu.in', 'Udupi', 'Day Scholar', 'Merit Gold');
INSERT INTO `students` VALUES (1150, '01FE25BAR010', 'Spoorthi Verma', 'F', 8, 3, 2025, 6.58, '01fe25bar010@unidb.edu.in', 'Shivamogga', 'Day Scholar', 'Standard');
INSERT INTO `students` VALUES (1151, '01FE24BAR011', 'Sagar Tambe', 'M', 8, 5, 2024, 7.13, '01fe24bar011@unidb.edu.in', 'Ballari', 'Day Scholar', 'Standard');
INSERT INTO `students` VALUES (1152, '01FE23BAR012', 'Nandini Rao', 'F', 8, 8, 2023, 8.37, '01fe23bar012@unidb.edu.in', 'Gadag', 'Day Scholar', 'Standard');
INSERT INTO `students` VALUES (1153, '01FE26BAR013', 'Kiran Mittal', 'M', 8, 2, 2026, 9.21, '01fe26bar013@unidb.edu.in', 'Vijayapura', 'Hosteller', 'Merit Gold');
INSERT INTO `students` VALUES (1154, '01FE24BAR014', 'Sneha Agarwal', 'F', 8, 5, 2024, 9.14, '01fe24bar014@unidb.edu.in', 'Pune', 'Day Scholar', 'Merit Silver');
INSERT INTO `students` VALUES (1155, '01FE23BAR015', 'Aryan Kamat', 'M', 8, 8, 2023, 8.28, '01fe23bar015@unidb.edu.in', 'Mangaluru', 'Day Scholar', 'Standard');
INSERT INTO `students` VALUES (1156, '01FE25BAR016', 'Riya Kamat', 'F', 8, 4, 2025, 7.39, '01fe25bar016@unidb.edu.in', 'Hubballi', 'Hosteller', 'Standard');
INSERT INTO `students` VALUES (1157, '01FE26BAR017', 'Aryan Katti', 'M', 8, 2, 2026, 8.31, '01fe26bar017@unidb.edu.in', 'Hubballi', 'Hosteller', 'Standard');
INSERT INTO `students` VALUES (1158, '01FE23BAR018', 'Spoorthi Hegde', 'F', 8, 7, 2023, 8.21, '01fe23bar018@unidb.edu.in', 'Haveri', 'Hosteller', 'Standard');
INSERT INTO `students` VALUES (1159, '01FE23BAR019', 'Nikhil Mathad', 'M', 8, 7, 2023, 8.35, '01fe23bar019@unidb.edu.in', 'Mysuru', 'Day Scholar', 'Standard');
INSERT INTO `students` VALUES (1160, '01FE26BAR020', 'Isha Jadhav', 'F', 8, 2, 2026, 8.79, '01fe26bar020@unidb.edu.in', 'Belagavi', 'Day Scholar', 'Merit Silver');
INSERT INTO `sections` VALUES (501, '26ECSC101', 'A', 101, 'LAB-DBMS', 'Fall 2026', 'Mon/Wed/Fri 09:00', 65);
INSERT INTO `sections` VALUES (502, '26ECSC102', 'A', 102, 'LAB-OS', 'Fall 2026', 'Mon/Wed/Fri 10:15', 65);
INSERT INTO `sections` VALUES (503, '26ECSC201', 'A', 103, 'LAB-DBMS', 'Fall 2026', 'Mon/Wed/Fri 11:30', 65);
INSERT INTO `sections` VALUES (504, '26ECSC201', 'B', 104, 'LAB-OS', 'Fall 2026', 'Tue/Thu/Sat 11:30', 65);
INSERT INTO `sections` VALUES (505, '26ECSC202', 'A', 104, 'LAB-OS', 'Fall 2026', 'Tue/Thu/Sat 09:00', 65);
INSERT INTO `sections` VALUES (506, '26ECSC202', 'B', 101, 'LAB-OS', 'Fall 2026', 'Mon/Wed 14:00 (Lab)', 65);
INSERT INTO `sections` VALUES (507, '26ECSC301', 'A', 101, 'LAB-DBMS', 'Fall 2026', 'Tue/Thu/Sat 10:15', 65);
INSERT INTO `sections` VALUES (508, '26ECSC401', 'A', 102, 'LAB-OS', 'Fall 2026', 'Tue/Thu/Sat 11:30', 65);
INSERT INTO `sections` VALUES (509, '26EECE101', 'A', 107, 'CR201', 'Fall 2026', 'Mon/Wed 14:00 (Lab)', 65);
INSERT INTO `sections` VALUES (510, '26EECE102', 'A', 108, 'LAB-VLSI', 'Fall 2026', 'Tue/Thu 14:00 (Lab)', 65);
INSERT INTO `sections` VALUES (511, '26EECE201', 'A', 105, 'CR201', 'Fall 2026', 'Mon/Wed/Fri 09:00', 65);
INSERT INTO `sections` VALUES (512, '26EECE201', 'B', 106, 'LAB-VLSI', 'Fall 2026', 'Tue/Thu/Sat 09:00', 65);
INSERT INTO `sections` VALUES (513, '26EECE202', 'A', 106, 'LAB-VLSI', 'Fall 2026', 'Mon/Wed/Fri 10:15', 65);
INSERT INTO `sections` VALUES (514, '26EECE202', 'B', 107, 'LAB-VLSI', 'Fall 2026', 'Tue/Thu/Sat 10:15', 65);
INSERT INTO `sections` VALUES (515, '26EECE301', 'A', 107, 'CR201', 'Fall 2026', 'Mon/Wed/Fri 11:30', 65);
INSERT INTO `sections` VALUES (516, '26EECE401', 'A', 108, 'LAB-VLSI', 'Fall 2026', 'Tue/Thu/Sat 09:00', 65);
INSERT INTO `sections` VALUES (517, '26EADS101', 'A', 109, 'CR301', 'Fall 2026', 'Tue/Thu/Sat 10:15', 65);
INSERT INTO `sections` VALUES (518, '26EADS102', 'A', 110, 'LAB-GPU', 'Fall 2026', 'Tue/Thu/Sat 11:30', 65);
INSERT INTO `sections` VALUES (519, '26EADS201', 'A', 111, 'CR301', 'Fall 2026', 'Mon/Wed 14:00 (Lab)', 65);
INSERT INTO `sections` VALUES (520, '26EADS201', 'B', 112, 'LAB-GPU', 'Fall 2026', 'Mon/Wed/Fri 10:15', 65);
INSERT INTO `sections` VALUES (521, '26EADS202', 'A', 112, 'LAB-GPU', 'Fall 2026', 'Tue/Thu 14:00 (Lab)', 65);
INSERT INTO `sections` VALUES (522, '26EADS202', 'B', 109, 'LAB-GPU', 'Fall 2026', 'Mon/Wed/Fri 11:30', 65);
INSERT INTO `sections` VALUES (523, '26EADS301', 'A', 109, 'CR301', 'Fall 2026', 'Mon/Wed/Fri 09:00', 65);
INSERT INTO `sections` VALUES (524, '26EADS401', 'A', 110, 'LAB-GPU', 'Fall 2026', 'Mon/Wed/Fri 10:15', 65);
INSERT INTO `sections` VALUES (525, '26EMEC101', 'A', 115, 'CR401', 'Fall 2026', 'Mon/Wed/Fri 11:30', 65);
INSERT INTO `sections` VALUES (526, '26EMEC102', 'A', 116, 'LAB-THERM', 'Fall 2026', 'Tue/Thu/Sat 09:00', 65);
INSERT INTO `sections` VALUES (527, '26EMEC201', 'A', 113, 'CR401', 'Fall 2026', 'Tue/Thu/Sat 10:15', 65);
INSERT INTO `sections` VALUES (528, '26EMEC201', 'B', 114, 'LAB-THERM', 'Fall 2026', 'Tue/Thu 14:00 (Lab)', 65);
INSERT INTO `sections` VALUES (529, '26EMEC202', 'A', 114, 'LAB-THERM', 'Fall 2026', 'Tue/Thu/Sat 11:30', 65);
INSERT INTO `sections` VALUES (530, '26EMEC202', 'B', 115, 'LAB-THERM', 'Fall 2026', 'Mon/Wed/Fri 09:00', 65);
INSERT INTO `sections` VALUES (531, '26EMEC301', 'A', 115, 'CR401', 'Fall 2026', 'Mon/Wed 14:00 (Lab)', 65);
INSERT INTO `sections` VALUES (532, '26EMEC401', 'A', 116, 'LAB-THERM', 'Fall 2026', 'Tue/Thu 14:00 (Lab)', 65);
INSERT INTO `sections` VALUES (533, '26ECIV101', 'A', 117, 'CR501', 'Fall 2026', 'Mon/Wed/Fri 09:00', 65);
INSERT INTO `sections` VALUES (534, '26ECIV102', 'A', 118, 'LAB-GEO', 'Fall 2026', 'Mon/Wed/Fri 10:15', 65);
INSERT INTO `sections` VALUES (535, '26ECIV201', 'A', 119, 'CR501', 'Fall 2026', 'Mon/Wed/Fri 11:30', 65);
INSERT INTO `sections` VALUES (536, '26ECIV201', 'B', 120, 'LAB-GEO', 'Fall 2026', 'Tue/Thu/Sat 11:30', 65);
INSERT INTO `sections` VALUES (537, '26ECIV202', 'A', 120, 'LAB-GEO', 'Fall 2026', 'Tue/Thu/Sat 09:00', 65);
INSERT INTO `sections` VALUES (538, '26ECIV202', 'B', 117, 'LAB-GEO', 'Fall 2026', 'Mon/Wed 14:00 (Lab)', 65);
INSERT INTO `sections` VALUES (539, '26ECIV301', 'A', 117, 'CR501', 'Fall 2026', 'Tue/Thu/Sat 10:15', 65);
INSERT INTO `sections` VALUES (540, '26ECIV401', 'A', 118, 'LAB-GEO', 'Fall 2026', 'Tue/Thu/Sat 11:30', 65);
INSERT INTO `sections` VALUES (541, '26EROB101', 'A', 123, 'CR601', 'Fall 2026', 'Mon/Wed 14:00 (Lab)', 65);
INSERT INTO `sections` VALUES (542, '26EROB102', 'A', 124, 'LAB-ROS', 'Fall 2026', 'Tue/Thu 14:00 (Lab)', 65);
INSERT INTO `sections` VALUES (543, '26EROB201', 'A', 121, 'CR601', 'Fall 2026', 'Mon/Wed/Fri 09:00', 65);
INSERT INTO `sections` VALUES (544, '26EROB201', 'B', 122, 'LAB-ROS', 'Fall 2026', 'Tue/Thu/Sat 09:00', 65);
INSERT INTO `sections` VALUES (545, '26EROB202', 'A', 122, 'LAB-ROS', 'Fall 2026', 'Mon/Wed/Fri 10:15', 65);
INSERT INTO `sections` VALUES (546, '26EROB202', 'B', 123, 'LAB-ROS', 'Fall 2026', 'Tue/Thu/Sat 10:15', 65);
INSERT INTO `sections` VALUES (547, '26EROB301', 'A', 123, 'CR601', 'Fall 2026', 'Mon/Wed/Fri 11:30', 65);
INSERT INTO `sections` VALUES (548, '26EROB401', 'A', 124, 'LAB-ROS', 'Fall 2026', 'Tue/Thu/Sat 09:00', 65);
INSERT INTO `sections` VALUES (549, '26EBIO101', 'A', 125, 'CR701', 'Fall 2026', 'Tue/Thu/Sat 10:15', 65);
INSERT INTO `sections` VALUES (550, '26EBIO102', 'A', 126, 'LAB-GEN', 'Fall 2026', 'Tue/Thu/Sat 11:30', 65);
INSERT INTO `sections` VALUES (551, '26EBIO201', 'A', 127, 'CR701', 'Fall 2026', 'Mon/Wed 14:00 (Lab)', 65);
INSERT INTO `sections` VALUES (552, '26EBIO201', 'B', 128, 'LAB-GEN', 'Fall 2026', 'Mon/Wed/Fri 10:15', 65);
INSERT INTO `sections` VALUES (553, '26EBIO202', 'A', 128, 'LAB-GEN', 'Fall 2026', 'Tue/Thu 14:00 (Lab)', 65);
INSERT INTO `sections` VALUES (554, '26EBIO202', 'B', 125, 'LAB-GEN', 'Fall 2026', 'Mon/Wed/Fri 11:30', 65);
INSERT INTO `sections` VALUES (555, '26EBIO301', 'A', 125, 'CR701', 'Fall 2026', 'Mon/Wed/Fri 09:00', 65);
INSERT INTO `sections` VALUES (556, '26EBIO401', 'A', 126, 'LAB-GEN', 'Fall 2026', 'Mon/Wed/Fri 10:15', 65);
INSERT INTO `sections` VALUES (557, '26EARC101', 'A', 131, 'CR801', 'Fall 2026', 'Mon/Wed/Fri 11:30', 65);
INSERT INTO `sections` VALUES (558, '26EARC102', 'A', 132, 'CR802', 'Fall 2026', 'Tue/Thu/Sat 09:00', 65);
INSERT INTO `sections` VALUES (559, '26EARC201', 'A', 129, 'CR801', 'Fall 2026', 'Tue/Thu/Sat 10:15', 65);
INSERT INTO `sections` VALUES (560, '26EARC201', 'B', 130, 'CR802', 'Fall 2026', 'Tue/Thu 14:00 (Lab)', 65);
INSERT INTO `sections` VALUES (561, '26EARC202', 'A', 130, 'CR802', 'Fall 2026', 'Tue/Thu/Sat 11:30', 65);
INSERT INTO `sections` VALUES (562, '26EARC202', 'B', 131, 'CR802', 'Fall 2026', 'Mon/Wed/Fri 09:00', 65);
INSERT INTO `sections` VALUES (563, '26EARC301', 'A', 131, 'CR801', 'Fall 2026', 'Mon/Wed 14:00 (Lab)', 65);
INSERT INTO `sections` VALUES (564, '26EARC401', 'A', 132, 'CR802', 'Fall 2026', 'Tue/Thu 14:00 (Lab)', 65);
INSERT INTO `enrollments` VALUES (1, 1001, 502, 40, 33, 10, 9, 5, 33, 57, 'D', 6, 'Completed');
INSERT INTO `enrollments` VALUES (2, 1001, 503, 40, 35, 11, 9, 6, 28, 54, 'D', 6, 'Completed');
INSERT INTO `enrollments` VALUES (3, 1001, 528, 40, 34, 10, 12, 4, 28, 54, 'D', 6, 'Completed');
INSERT INTO `enrollments` VALUES (4, 1002, 508, 45, 34, 14, 13, 8, 33, 68, 'C', 7, 'Completed');
INSERT INTO `enrollments` VALUES (5, 1002, 501, 40, 35, 12, 14, 7, 34, 67, 'C', 7, 'Completed');
INSERT INTO `enrollments` VALUES (6, 1002, 559, 36, 29, 13, 16, 7, 32, 68, 'C', 7, 'Completed');
INSERT INTO `enrollments` VALUES (7, 1003, 508, 42, 37, 12, 15, 8, 31, 66, 'C', 7, 'Completed');
INSERT INTO `enrollments` VALUES (8, 1003, 501, 40, 36, 15, 16, 8, 48, 87, 'A', 9, 'Completed');
INSERT INTO `enrollments` VALUES (9, 1003, 558, 45, 40, 16, 13, 9, 38, 76, 'B', 8, 'Completed');
INSERT INTO `enrollments` VALUES (10, 1004, 507, 36, 33, 18, 18, 7, 35, 78, 'B', 8, 'Completed');
INSERT INTO `enrollments` VALUES (11, 1004, 501, 42, 42, 15, 15, 7, 33, 70, 'B', 8, 'Completed');
INSERT INTO `enrollments` VALUES (12, 1004, 526, 42, 35, 15, 18, 8, 44, 85, 'A', 9, 'Completed');
INSERT INTO `enrollments` VALUES (13, 1005, 504, 36, 27, 18, 15, 8, 38, 79, 'B', 8, 'Completed');
INSERT INTO `enrollments` VALUES (14, 1005, 507, 45, 40, 14, 15, 8, 45, 82, 'A', 9, 'Completed');
INSERT INTO `enrollments` VALUES (15, 1005, 524, 36, 20, 15, 17, 8, 40, 80, 'A', 9, 'Completed');
INSERT INTO `enrollments` VALUES (16, 1006, 504, 45, 36, 13, 16, 6, 36, 71, 'B', 8, 'Completed');
INSERT INTO `enrollments` VALUES (17, 1006, 507, 40, 40, 13, 14, 6, 37, 70, 'B', 8, 'Completed');
INSERT INTO `enrollments` VALUES (18, 1006, 550, 40, 37, 15, 13, 8, 34, 70, 'B', 8, 'Completed');
INSERT INTO `enrollments` VALUES (19, 1007, 504, 36, 31, 18, 16, 7, 40, 81, 'A', 9, 'Completed');
INSERT INTO `enrollments` VALUES (20, 1007, 508, 45, 45, 18, 20, 10, 50, 98, 'S', 10, 'Completed');
INSERT INTO `enrollments` VALUES (21, 1007, 547, 45, 40, 16, 19, 10, 46, 91, 'S', 10, 'Completed');
INSERT INTO `enrollments` VALUES (22, 1008, 501, 40, 34, 16, 15, 8, 43, 82, 'A', 9, 'Completed');
INSERT INTO `enrollments` VALUES (23, 1008, 507, 42, 39, 13, 15, 8, 33, 69, 'C', 7, 'Completed');
INSERT INTO `enrollments` VALUES (24, 1008, 509, 40, 37, 12, 16, 6, 36, 70, 'B', 8, 'Completed');
INSERT INTO `enrollments` VALUES (25, 1009, 502, 45, 36, 12, 15, 6, 31, 64, 'C', 7, 'Completed');
INSERT INTO `enrollments` VALUES (26, 1009, 506, 45, 39, 13, 13, 6, 36, 68, 'C', 7, 'Completed');
INSERT INTO `enrollments` VALUES (27, 1009, 557, 45, 45, 14, 15, 7, 31, 67, 'C', 7, 'Completed');
INSERT INTO `enrollments` VALUES (28, 1010, 504, 40, 27, 14, 14, 6, 34, 68, 'C', 7, 'Completed');
INSERT INTO `enrollments` VALUES (29, 1010, 503, 36, 33, 17, 15, 7, 44, 83, 'A', 9, 'Completed');
INSERT INTO `enrollments` VALUES (30, 1010, 517, 36, 23, 16, 13, 8, 36, 73, 'B', 8, 'Completed');
INSERT INTO `enrollments` VALUES (31, 1011, 508, 36, 34, 20, 19, 9, 50, 98, 'S', 10, 'Completed');
INSERT INTO `enrollments` VALUES (32, 1011, 501, 42, 39, 19, 17, 10, 50, 96, 'S', 10, 'Completed');
INSERT INTO `enrollments` VALUES (33, 1011, 564, 45, 39, 17, 19, 9, 48, 93, 'S', 10, 'Completed');
INSERT INTO `enrollments` VALUES (34, 1012, 504, 36, 36, 13, 14, 7, 42, 76, 'B', 8, 'Completed');
INSERT INTO `enrollments` VALUES (35, 1012, 501, 42, 37, 13, 12, 7, 40, 72, 'B', 8, 'Completed');
INSERT INTO `enrollments` VALUES (36, 1012, 527, 36, 34, 14, 17, 9, 36, 76, 'B', 8, 'Completed');
INSERT INTO `enrollments` VALUES (37, 1013, 505, 40, 32, 18, 15, 7, 38, 78, 'B', 8, 'Completed');
INSERT INTO `enrollments` VALUES (38, 1013, 507, 45, 38, 13, 14, 6, 35, 68, 'C', 7, 'Completed');
INSERT INTO `enrollments` VALUES (39, 1013, 510, 36, 32, 13, 13, 8, 34, 68, 'C', 7, 'Completed');
INSERT INTO `enrollments` VALUES (40, 1014, 507, 45, 36, 14, 16, 8, 40, 78, 'B', 8, 'Completed');
INSERT INTO `enrollments` VALUES (41, 1014, 502, 40, 33, 17, 17, 9, 41, 84, 'A', 9, 'Completed');
INSERT INTO `enrollments` VALUES (42, 1014, 534, 40, 33, 19, 18, 8, 44, 89, 'A', 9, 'Completed');
INSERT INTO `enrollments` VALUES (43, 1015, 503, 45, 35, 20, 20, 10, 49, 99, 'S', 10, 'Completed');
INSERT INTO `enrollments` VALUES (44, 1015, 505, 36, 28, 20, 18, 9, 50, 97, 'S', 10, 'Completed');
INSERT INTO `enrollments` VALUES (45, 1015, 554, 40, 33, 18, 18, 8, 48, 92, 'S', 10, 'Completed');
INSERT INTO `enrollments` VALUES (46, 1016, 505, 42, 36, 17, 14, 8, 42, 81, 'A', 9, 'Completed');
INSERT INTO `enrollments` VALUES (47, 1016, 508, 45, 38, 16, 19, 9, 42, 86, 'A', 9, 'Completed');
INSERT INTO `enrollments` VALUES (48, 1016, 528, 40, 28, 19, 16, 8, 46, 89, 'A', 9, 'Completed');
INSERT INTO `enrollments` VALUES (49, 1017, 507, 42, 31, 14, 15, 8, 45, 82, 'A', 9, 'Completed');
INSERT INTO `enrollments` VALUES (50, 1017, 503, 40, 38, 15, 15, 8, 40, 78, 'B', 8, 'Completed');
INSERT INTO `enrollments` VALUES (51, 1017, 519, 45, 45, 16, 15, 8, 37, 76, 'B', 8, 'Completed');
INSERT INTO `enrollments` VALUES (52, 1018, 507, 45, 37, 17, 18, 9, 37, 81, 'A', 9, 'Completed');
INSERT INTO `enrollments` VALUES (53, 1018, 503, 40, 40, 18, 20, 9, 47, 94, 'S', 10, 'Completed');
INSERT INTO `enrollments` VALUES (54, 1018, 508, 40, 34, 20, 19, 9, 40, 88, 'A', 9, 'Completed');
INSERT INTO `enrollments` VALUES (55, 1019, 506, 45, 38, 20, 20, 10, 41, 91, 'S', 10, 'Completed');
INSERT INTO `enrollments` VALUES (56, 1019, 502, 45, 37, 17, 20, 8, 46, 91, 'S', 10, 'Completed');
INSERT INTO `enrollments` VALUES (57, 1019, 549, 40, 38, 14, 14, 9, 43, 80, 'A', 9, 'Completed');
INSERT INTO `enrollments` VALUES (58, 1020, 507, 42, 30, 20, 19, 9, 50, 98, 'S', 10, 'Completed');
INSERT INTO `enrollments` VALUES (59, 1020, 505, 45, 37, 16, 16, 7, 39, 78, 'B', 8, 'Completed');
INSERT INTO `enrollments` VALUES (60, 1020, 512, 36, 34, 16, 17, 8, 39, 80, 'A', 9, 'Completed');
INSERT INTO `enrollments` VALUES (61, 1021, 513, 36, 27, 19, 19, 10, 44, 92, 'S', 10, 'Completed');
INSERT INTO `enrollments` VALUES (62, 1021, 510, 40, 35, 18, 17, 9, 47, 91, 'S', 10, 'Completed');
INSERT INTO `enrollments` VALUES (63, 1021, 503, 42, 28, 20, 20, 8, 45, 93, 'S', 10, 'Completed');
INSERT INTO `enrollments` VALUES (64, 1022, 514, 40, 34, 19, 19, 10, 42, 90, 'S', 10, 'Completed');
INSERT INTO `enrollments` VALUES (65, 1022, 515, 45, 40, 16, 18, 8, 44, 86, 'A', 9, 'Completed');
INSERT INTO `enrollments` VALUES (66, 1022, 503, 40, 23, 15, 16, 10, 44, 85, 'A', 9, 'Completed');
INSERT INTO `enrollments` VALUES (67, 1023, 513, 42, 31, 11, 14, 6, 28, 59, 'D', 6, 'Completed');
INSERT INTO `enrollments` VALUES (68, 1023, 514, 40, 33, 14, 13, 7, 35, 69, 'C', 7, 'Completed');
INSERT INTO `enrollments` VALUES (69, 1023, 506, 45, 43, 16, 13, 7, 33, 69, 'C', 7, 'Completed');
INSERT INTO `enrollments` VALUES (70, 1024, 510, 42, 33, 15, 18, 9, 42, 84, 'A', 9, 'Completed');
INSERT INTO `enrollments` VALUES (71, 1024, 512, 42, 30, 18, 18, 10, 50, 96, 'S', 10, 'Completed');
INSERT INTO `enrollments` VALUES (72, 1024, 516, 42, 30, 15, 12, 8, 36, 71, 'B', 8, 'Completed');
INSERT INTO `enrollments` VALUES (73, 1025, 515, 42, 32, 15, 15, 9, 47, 86, 'A', 9, 'Completed');
INSERT INTO `enrollments` VALUES (74, 1025, 511, 42, 34, 14, 16, 6, 35, 71, 'B', 8, 'Completed');
INSERT INTO `enrollments` VALUES (75, 1025, 537, 36, 35, 15, 17, 8, 44, 84, 'A', 9, 'Completed');
INSERT INTO `enrollments` VALUES (76, 1026, 509, 40, 37, 13, 17, 8, 39, 77, 'B', 8, 'Completed');
INSERT INTO `enrollments` VALUES (77, 1026, 511, 45, 45, 16, 16, 8, 50, 90, 'S', 10, 'Completed');
INSERT INTO `enrollments` VALUES (78, 1026, 502, 42, 33, 13, 13, 7, 34, 67, 'C', 7, 'Completed');
INSERT INTO `enrollments` VALUES (79, 1027, 510, 45, 34, 20, 19, 9, 50, 98, 'S', 10, 'Completed');
INSERT INTO `enrollments` VALUES (80, 1027, 511, 36, 29, 19, 15, 10, 43, 87, 'A', 9, 'Completed');
INSERT INTO `enrollments` VALUES (81, 1027, 504, 40, 40, 20, 20, 10, 38, 88, 'A', 9, 'Completed');
INSERT INTO `enrollments` VALUES (82, 1028, 509, 40, 39, 14, 14, 8, 40, 76, 'B', 8, 'Completed');
INSERT INTO `enrollments` VALUES (83, 1028, 511, 40, 34, 20, 19, 10, 41, 90, 'S', 10, 'Completed');
INSERT INTO `enrollments` VALUES (84, 1028, 524, 42, 36, 18, 16, 8, 39, 81, 'A', 9, 'Completed');
INSERT INTO `enrollments` VALUES (85, 1029, 511, 36, 29, 19, 19, 8, 40, 86, 'A', 9, 'Completed');
INSERT INTO `enrollments` VALUES (86, 1029, 516, 45, 34, 17, 18, 10, 42, 87, 'A', 9, 'Completed');
INSERT INTO `enrollments` VALUES (87, 1029, 519, 40, 34, 16, 16, 8, 38, 78, 'B', 8, 'Completed');
INSERT INTO `enrollments` VALUES (88, 1030, 510, 40, 33, 19, 16, 8, 48, 91, 'S', 10, 'Completed');
INSERT INTO `enrollments` VALUES (89, 1030, 513, 42, 31, 17, 18, 9, 38, 82, 'A', 9, 'Completed');
INSERT INTO `enrollments` VALUES (90, 1030, 529, 42, 39, 20, 20, 10, 39, 89, 'A', 9, 'Completed');
INSERT INTO `enrollments` VALUES (91, 1031, 510, 40, 39, 12, 14, 6, 39, 71, 'B', 8, 'Completed');
INSERT INTO `enrollments` VALUES (92, 1031, 514, 36, 26, 14, 14, 6, 33, 67, 'C', 7, 'Completed');
INSERT INTO `enrollments` VALUES (93, 1031, 516, 45, 37, 11, 13, 8, 33, 65, 'C', 7, 'Completed');
INSERT INTO `enrollments` VALUES (94, 1032, 513, 36, 32, 12, 10, 6, 30, 58, 'D', 6, 'Completed');
INSERT INTO `enrollments` VALUES (95, 1032, 509, 42, 33, 12, 11, 7, 32, 62, 'C', 7, 'Completed');
INSERT INTO `enrollments` VALUES (96, 1032, 555, 42, 42, 9, 13, 5, 30, 57, 'D', 6, 'Completed');
INSERT INTO `enrollments` VALUES (97, 1033, 516, 36, 32, 14, 15, 7, 35, 71, 'B', 8, 'Completed');
INSERT INTO `enrollments` VALUES (98, 1033, 515, 42, 42, 14, 15, 9, 40, 78, 'B', 8, 'Completed');
INSERT INTO `enrollments` VALUES (99, 1033, 531, 42, 33, 14, 16, 6, 35, 71, 'B', 8, 'Completed');
INSERT INTO `enrollments` VALUES (100, 1034, 511, 45, 38, 16, 17, 7, 36, 76, 'B', 8, 'Completed');
INSERT INTO `enrollments` VALUES (101, 1034, 514, 45, 34, 20, 19, 10, 44, 93, 'S', 10, 'Completed');
INSERT INTO `enrollments` VALUES (102, 1034, 543, 45, 38, 19, 18, 9, 38, 84, 'A', 9, 'Completed');
INSERT INTO `enrollments` VALUES (103, 1035, 514, 45, 42, 14, 16, 6, 34, 70, 'B', 8, 'Completed');
INSERT INTO `enrollments` VALUES (104, 1035, 511, 45, 32, 15, 16, 7, 33, 71, 'B', 8, 'Completed');
INSERT INTO `enrollments` VALUES (105, 1035, 529, 40, 40, 15, 15, 9, 37, 76, 'B', 8, 'Completed');
INSERT INTO `enrollments` VALUES (106, 1036, 516, 40, 31, 17, 17, 8, 49, 91, 'S', 10, 'Completed');
INSERT INTO `enrollments` VALUES (107, 1036, 509, 36, 27, 16, 19, 8, 42, 85, 'A', 9, 'Completed');
INSERT INTO `enrollments` VALUES (108, 1036, 519, 40, 34, 14, 16, 9, 42, 81, 'A', 9, 'Completed');
INSERT INTO `enrollments` VALUES (109, 1037, 509, 42, 34, 16, 12, 6, 35, 69, 'C', 7, 'Completed');
INSERT INTO `enrollments` VALUES (110, 1037, 512, 36, 36, 17, 17, 6, 33, 73, 'B', 8, 'Completed');
INSERT INTO `enrollments` VALUES (111, 1037, 532, 40, 33, 9, 9, 5, 28, 51, 'D', 6, 'Completed');
INSERT INTO `enrollments` VALUES (112, 1038, 510, 42, 37, 14, 13, 7, 36, 70, 'B', 8, 'Completed');
INSERT INTO `enrollments` VALUES (113, 1038, 512, 36, 34, 20, 20, 10, 45, 95, 'S', 10, 'Completed');
INSERT INTO `enrollments` VALUES (114, 1038, 520, 40, 30, 19, 20, 8, 46, 93, 'S', 10, 'Completed');
INSERT INTO `enrollments` VALUES (115, 1039, 513, 36, 33, 17, 16, 9, 42, 84, 'A', 9, 'Completed');
INSERT INTO `enrollments` VALUES (116, 1039, 512, 45, 35, 16, 15, 8, 36, 75, 'B', 8, 'Completed');
INSERT INTO `enrollments` VALUES (117, 1039, 503, 36, 28, 19, 18, 9, 40, 86, 'A', 9, 'Completed');
INSERT INTO `enrollments` VALUES (118, 1040, 511, 36, 36, 15, 16, 9, 41, 81, 'A', 9, 'Completed');
INSERT INTO `enrollments` VALUES (119, 1040, 513, 36, 33, 15, 18, 7, 39, 79, 'B', 8, 'Completed');
INSERT INTO `enrollments` VALUES (120, 1040, 503, 42, 32, 15, 14, 7, 33, 69, 'C', 7, 'Completed');
INSERT INTO `enrollments` VALUES (121, 1041, 518, 45, 31, 18, 15, 8, 45, 86, 'A', 9, 'Completed');
INSERT INTO `enrollments` VALUES (122, 1041, 523, 42, 34, 15, 14, 7, 38, 74, 'B', 8, 'Completed');
INSERT INTO `enrollments` VALUES (123, 1041, 563, 42, 37, 16, 14, 8, 38, 76, 'B', 8, 'Completed');
INSERT INTO `enrollments` VALUES (124, 1042, 522, 40, 32, 15, 14, 9, 38, 76, 'B', 8, 'Completed');
INSERT INTO `enrollments` VALUES (125, 1042, 521, 45, 34, 18, 15, 8, 42, 83, 'A', 9, 'Completed');
INSERT INTO `enrollments` VALUES (126, 1042, 503, 42, 42, 19, 16, 7, 41, 83, 'A', 9, 'Completed');
INSERT INTO `enrollments` VALUES (127, 1043, 517, 36, 29, 19, 19, 10, 47, 95, 'S', 10, 'Completed');
INSERT INTO `enrollments` VALUES (128, 1043, 523, 40, 33, 17, 19, 9, 39, 84, 'A', 9, 'Completed');
INSERT INTO `enrollments` VALUES (129, 1043, 531, 40, 40, 17, 19, 10, 46, 92, 'S', 10, 'Completed');
INSERT INTO `enrollments` VALUES (130, 1044, 522, 40, 34, 17, 16, 8, 44, 85, 'A', 9, 'Completed');
INSERT INTO `enrollments` VALUES (131, 1044, 519, 42, 38, 12, 15, 6, 37, 70, 'B', 8, 'Completed');
INSERT INTO `enrollments` VALUES (132, 1044, 503, 40, 36, 17, 16, 8, 42, 83, 'A', 9, 'Completed');
INSERT INTO `enrollments` VALUES (133, 1045, 521, 42, 35, 19, 17, 10, 50, 96, 'S', 10, 'Completed');
INSERT INTO `enrollments` VALUES (134, 1045, 524, 42, 41, 17, 19, 10, 39, 85, 'A', 9, 'Completed');
INSERT INTO `enrollments` VALUES (135, 1045, 553, 40, 33, 18, 18, 7, 36, 79, 'B', 8, 'Completed');
INSERT INTO `enrollments` VALUES (136, 1046, 524, 45, 40, 20, 19, 8, 41, 88, 'A', 9, 'Completed');
INSERT INTO `enrollments` VALUES (137, 1046, 517, 36, 28, 15, 17, 9, 39, 80, 'A', 9, 'Completed');
INSERT INTO `enrollments` VALUES (138, 1046, 513, 36, 28, 20, 17, 9, 47, 93, 'S', 10, 'Completed');
INSERT INTO `enrollments` VALUES (139, 1047, 518, 40, 35, 15, 15, 6, 32, 68, 'C', 7, 'Completed');
INSERT INTO `enrollments` VALUES (140, 1047, 522, 40, 31, 20, 17, 9, 42, 88, 'A', 9, 'Completed');
INSERT INTO `enrollments` VALUES (141, 1047, 538, 45, 36, 15, 18, 8, 44, 85, 'A', 9, 'Completed');
INSERT INTO `enrollments` VALUES (142, 1048, 517, 45, 43, 17, 17, 9, 47, 90, 'S', 10, 'Completed');
INSERT INTO `enrollments` VALUES (143, 1048, 521, 42, 37, 18, 17, 8, 44, 87, 'A', 9, 'Completed');
INSERT INTO `enrollments` VALUES (144, 1048, 503, 45, 33, 17, 16, 7, 44, 84, 'A', 9, 'Completed');
INSERT INTO `enrollments` VALUES (145, 1049, 517, 45, 39, 15, 15, 8, 42, 80, 'A', 9, 'Completed');
INSERT INTO `enrollments` VALUES (146, 1049, 519, 36, 32, 13, 16, 9, 38, 76, 'B', 8, 'Completed');
INSERT INTO `enrollments` VALUES (147, 1049, 507, 42, 31, 16, 15, 8, 39, 78, 'B', 8, 'Completed');
INSERT INTO `enrollments` VALUES (148, 1050, 517, 36, 26, 18, 20, 10, 40, 88, 'A', 9, 'Completed');
INSERT INTO `enrollments` VALUES (149, 1050, 519, 40, 26, 20, 20, 10, 38, 88, 'A', 9, 'Completed');
INSERT INTO `enrollments` VALUES (150, 1050, 561, 36, 34, 16, 20, 8, 44, 88, 'A', 9, 'Completed');
INSERT INTO `enrollments` VALUES (151, 1051, 520, 36, 36, 11, 11, 6, 36, 64, 'C', 7, 'Completed');
INSERT INTO `enrollments` VALUES (152, 1051, 517, 45, 45, 12, 12, 6, 28, 58, 'D', 6, 'Completed');
INSERT INTO `enrollments` VALUES (153, 1051, 534, 45, 41, 14, 15, 8, 30, 67, 'C', 7, 'Completed');
INSERT INTO `enrollments` VALUES (154, 1052, 518, 45, 37, 11, 10, 5, 30, 56, 'D', 6, 'Completed');
INSERT INTO `enrollments` VALUES (155, 1052, 520, 45, 35, 15, 15, 6, 33, 69, 'C', 7, 'Completed');
INSERT INTO `enrollments` VALUES (156, 1052, 548, 40, 29, 14, 13, 6, 30, 63, 'C', 7, 'Completed');
INSERT INTO `enrollments` VALUES (157, 1053, 524, 45, 35, 15, 17, 8, 38, 78, 'B', 8, 'Completed');
INSERT INTO `enrollments` VALUES (158, 1053, 519, 40, 28, 15, 14, 8, 44, 81, 'A', 9, 'Completed');
INSERT INTO `enrollments` VALUES (159, 1053, 504, 42, 31, 14, 14, 9, 45, 82, 'A', 9, 'Completed');
INSERT INTO `enrollments` VALUES (160, 1054, 520, 36, 30, 16, 18, 7, 40, 81, 'A', 9, 'Completed');
INSERT INTO `enrollments` VALUES (161, 1054, 518, 42, 36, 19, 18, 7, 39, 83, 'A', 9, 'Completed');
INSERT INTO `enrollments` VALUES (162, 1054, 503, 45, 30, 16, 15, 9, 40, 80, 'A', 9, 'Completed');
INSERT INTO `enrollments` VALUES (163, 1055, 518, 42, 38, 16, 14, 8, 39, 77, 'B', 8, 'Completed');
INSERT INTO `enrollments` VALUES (164, 1055, 520, 42, 31, 15, 14, 6, 33, 68, 'C', 7, 'Completed');
INSERT INTO `enrollments` VALUES (165, 1055, 504, 45, 36, 17, 14, 7, 44, 82, 'A', 9, 'Completed');
INSERT INTO `enrollments` VALUES (166, 1056, 518, 45, 36, 19, 18, 8, 42, 87, 'A', 9, 'Completed');
INSERT INTO `enrollments` VALUES (167, 1056, 524, 45, 33, 18, 19, 9, 40, 86, 'A', 9, 'Completed');
INSERT INTO `enrollments` VALUES (168, 1056, 503, 36, 35, 17, 15, 7, 42, 81, 'A', 9, 'Completed');
INSERT INTO `enrollments` VALUES (169, 1057, 523, 36, 25, 12, 16, 8, 34, 70, 'B', 8, 'Completed');
INSERT INTO `enrollments` VALUES (170, 1057, 519, 40, 37, 13, 14, 7, 26, 60, 'C', 7, 'Completed');
INSERT INTO `enrollments` VALUES (171, 1057, 553, 45, 37, 15, 15, 8, 42, 80, 'A', 9, 'Completed');
INSERT INTO `enrollments` VALUES (172, 1058, 522, 36, 30, 17, 15, 8, 34, 74, 'B', 8, 'Completed');
INSERT INTO `enrollments` VALUES (173, 1058, 524, 36, 26, 15, 16, 7, 33, 71, 'B', 8, 'Completed');
INSERT INTO `enrollments` VALUES (174, 1058, 501, 42, 39, 16, 15, 7, 32, 70, 'B', 8, 'Completed');
INSERT INTO `enrollments` VALUES (175, 1059, 521, 40, 37, 19, 19, 8, 42, 88, 'A', 9, 'Completed');
INSERT INTO `enrollments` VALUES (176, 1059, 517, 45, 36, 20, 16, 9, 44, 89, 'A', 9, 'Completed');
INSERT INTO `enrollments` VALUES (177, 1059, 525, 45, 45, 18, 18, 8, 43, 87, 'A', 9, 'Completed');
INSERT INTO `enrollments` VALUES (178, 1060, 520, 45, 36, 13, 11, 7, 30, 61, 'C', 7, 'Completed');
INSERT INTO `enrollments` VALUES (179, 1060, 524, 40, 40, 13, 15, 6, 33, 67, 'C', 7, 'Completed');
INSERT INTO `enrollments` VALUES (180, 1060, 517, 36, 27, 10, 13, 7, 30, 60, 'C', 7, 'Completed');
INSERT INTO `enrollments` VALUES (181, 1061, 532, 40, 27, 12, 12, 5, 33, 62, 'C', 7, 'Completed');
INSERT INTO `enrollments` VALUES (182, 1061, 527, 40, 37, 13, 15, 6, 39, 73, 'B', 8, 'Completed');
INSERT INTO `enrollments` VALUES (183, 1061, 517, 42, 42, 15, 15, 6, 36, 72, 'B', 8, 'Completed');
INSERT INTO `enrollments` VALUES (184, 1062, 529, 36, 31, 13, 16, 9, 38, 76, 'B', 8, 'Completed');
INSERT INTO `enrollments` VALUES (185, 1062, 526, 40, 28, 15, 16, 6, 35, 72, 'B', 8, 'Completed');
INSERT INTO `enrollments` VALUES (186, 1062, 538, 45, 40, 14, 16, 9, 40, 79, 'B', 8, 'Completed');
INSERT INTO `enrollments` VALUES (187, 1063, 526, 40, 33, 18, 17, 8, 45, 88, 'A', 9, 'Completed');
INSERT INTO `enrollments` VALUES (188, 1063, 525, 36, 29, 19, 18, 9, 37, 83, 'A', 9, 'Completed');
INSERT INTO `enrollments` VALUES (189, 1063, 504, 45, 42, 15, 17, 9, 36, 77, 'B', 8, 'Completed');
INSERT INTO `enrollments` VALUES (190, 1064, 532, 36, 29, 13, 13, 6, 39, 71, 'B', 8, 'Completed');
INSERT INTO `enrollments` VALUES (191, 1064, 529, 40, 37, 15, 16, 7, 36, 74, 'B', 8, 'Completed');
INSERT INTO `enrollments` VALUES (192, 1064, 503, 36, 32, 16, 14, 8, 37, 75, 'B', 8, 'Completed');
INSERT INTO `enrollments` VALUES (193, 1065, 532, 40, 37, 16, 16, 8, 45, 85, 'A', 9, 'Completed');
INSERT INTO `enrollments` VALUES (194, 1065, 531, 45, 42, 18, 18, 8, 45, 89, 'A', 9, 'Completed');
INSERT INTO `enrollments` VALUES (195, 1065, 553, 40, 27, 16, 16, 8, 48, 88, 'A', 9, 'Completed');
INSERT INTO `enrollments` VALUES (196, 1066, 527, 45, 34, 15, 14, 9, 43, 81, 'A', 9, 'Completed');
INSERT INTO `enrollments` VALUES (197, 1066, 525, 42, 42, 14, 14, 8, 39, 75, 'B', 8, 'Completed');
INSERT INTO `enrollments` VALUES (198, 1066, 503, 40, 30, 18, 15, 8, 46, 87, 'A', 9, 'Completed');
INSERT INTO `enrollments` VALUES (199, 1067, 529, 36, 36, 14, 13, 7, 35, 69, 'C', 7, 'Completed');
INSERT INTO `enrollments` VALUES (200, 1067, 528, 36, 32, 12, 12, 7, 37, 68, 'C', 7, 'Completed');
INSERT INTO `enrollments` VALUES (201, 1067, 527, 45, 33, 9, 8, 4, 28, 49, 'E', 5, 'Completed');
INSERT INTO `enrollments` VALUES (202, 1068, 527, 40, 31, 15, 13, 6, 37, 71, 'B', 8, 'Completed');
INSERT INTO `enrollments` VALUES (203, 1068, 531, 40, 32, 13, 14, 9, 40, 76, 'B', 8, 'Completed');
INSERT INTO `enrollments` VALUES (204, 1068, 552, 42, 35, 14, 14, 6, 38, 72, 'B', 8, 'Completed');
INSERT INTO `enrollments` VALUES (205, 1069, 526, 42, 42, 10, 9, 5, 32, 56, 'D', 6, 'Completed');
INSERT INTO `enrollments` VALUES (206, 1069, 527, 40, 39, 12, 13, 6, 22, 53, 'D', 6, 'Completed');
INSERT INTO `enrollments` VALUES (207, 1069, 503, 45, 42, 13, 12, 6, 35, 66, 'C', 7, 'Completed');
INSERT INTO `enrollments` VALUES (208, 1070, 530, 36, 31, 14, 15, 7, 31, 67, 'C', 7, 'Completed');
INSERT INTO `enrollments` VALUES (209, 1070, 527, 40, 30, 13, 13, 9, 41, 76, 'B', 8, 'Completed');
INSERT INTO `enrollments` VALUES (210, 1070, 503, 42, 39, 13, 16, 6, 38, 73, 'B', 8, 'Completed');
INSERT INTO `enrollments` VALUES (211, 1071, 526, 36, 36, 15, 13, 6, 29, 63, 'C', 7, 'Completed');
INSERT INTO `enrollments` VALUES (212, 1071, 531, 42, 32, 16, 14, 9, 40, 79, 'B', 8, 'Completed');
INSERT INTO `enrollments` VALUES (213, 1071, 503, 42, 30, 13, 14, 6, 39, 72, 'B', 8, 'Completed');
INSERT INTO `enrollments` VALUES (214, 1072, 528, 42, 38, 18, 20, 8, 45, 91, 'S', 10, 'Completed');
INSERT INTO `enrollments` VALUES (215, 1072, 530, 36, 27, 11, 13, 7, 36, 67, 'C', 7, 'Completed');
INSERT INTO `enrollments` VALUES (216, 1072, 558, 42, 31, 12, 11, 7, 37, 67, 'C', 7, 'Completed');
INSERT INTO `enrollments` VALUES (217, 1073, 525, 36, 31, 12, 13, 8, 33, 66, 'C', 7, 'Completed');
INSERT INTO `enrollments` VALUES (218, 1073, 531, 36, 32, 15, 14, 7, 31, 67, 'C', 7, 'Completed');
INSERT INTO `enrollments` VALUES (219, 1073, 549, 40, 36, 14, 15, 8, 31, 68, 'C', 7, 'Completed');
INSERT INTO `enrollments` VALUES (220, 1074, 529, 42, 40, 13, 11, 6, 33, 63, 'C', 7, 'Completed');
INSERT INTO `enrollments` VALUES (221, 1074, 526, 40, 32, 15, 12, 7, 35, 69, 'C', 7, 'Completed');
INSERT INTO `enrollments` VALUES (222, 1074, 503, 40, 34, 13, 12, 6, 37, 68, 'C', 7, 'Completed');
INSERT INTO `enrollments` VALUES (223, 1075, 526, 42, 36, 12, 12, 8, 36, 68, 'C', 7, 'Completed');
INSERT INTO `enrollments` VALUES (224, 1075, 525, 36, 29, 17, 13, 6, 37, 73, 'B', 8, 'Completed');
INSERT INTO `enrollments` VALUES (225, 1075, 504, 36, 23, 13, 16, 6, 38, 73, 'B', 8, 'Completed');
INSERT INTO `enrollments` VALUES (226, 1076, 527, 42, 29, 17, 17, 7, 42, 83, 'A', 9, 'Completed');
INSERT INTO `enrollments` VALUES (227, 1076, 532, 40, 30, 14, 15, 9, 40, 78, 'B', 8, 'Completed');
INSERT INTO `enrollments` VALUES (228, 1076, 556, 36, 35, 17, 19, 9, 43, 88, 'A', 9, 'Completed');
INSERT INTO `enrollments` VALUES (229, 1077, 529, 45, 33, 14, 11, 6, 32, 63, 'C', 7, 'Completed');
INSERT INTO `enrollments` VALUES (230, 1077, 525, 45, 38, 12, 13, 8, 32, 65, 'C', 7, 'Completed');
INSERT INTO `enrollments` VALUES (231, 1077, 508, 45, 31, 13, 13, 7, 25, 58, 'D', 6, 'Completed');
INSERT INTO `enrollments` VALUES (232, 1078, 530, 45, 35, 18, 18, 10, 50, 96, 'S', 10, 'Completed');
INSERT INTO `enrollments` VALUES (233, 1078, 532, 45, 40, 17, 18, 9, 42, 86, 'A', 9, 'Completed');
INSERT INTO `enrollments` VALUES (234, 1078, 504, 42, 37, 15, 15, 10, 47, 87, 'A', 9, 'Completed');
INSERT INTO `enrollments` VALUES (235, 1079, 528, 42, 35, 16, 19, 8, 40, 83, 'A', 9, 'Completed');
INSERT INTO `enrollments` VALUES (236, 1079, 525, 42, 40, 15, 18, 8, 39, 80, 'A', 9, 'Completed');
INSERT INTO `enrollments` VALUES (237, 1079, 519, 42, 36, 14, 13, 8, 37, 72, 'B', 8, 'Completed');
INSERT INTO `enrollments` VALUES (238, 1080, 526, 36, 36, 13, 16, 8, 40, 77, 'B', 8, 'Completed');
INSERT INTO `enrollments` VALUES (239, 1080, 527, 36, 34, 19, 15, 10, 42, 86, 'A', 9, 'Completed');
INSERT INTO `enrollments` VALUES (240, 1080, 518, 42, 40, 17, 13, 6, 37, 73, 'B', 8, 'Completed');
INSERT INTO `enrollments` VALUES (241, 1081, 539, 42, 33, 17, 18, 8, 37, 80, 'A', 9, 'Completed');
INSERT INTO `enrollments` VALUES (242, 1081, 540, 45, 40, 16, 14, 8, 43, 81, 'A', 9, 'Completed');
INSERT INTO `enrollments` VALUES (243, 1081, 504, 36, 27, 16, 14, 8, 44, 82, 'A', 9, 'Completed');
INSERT INTO `enrollments` VALUES (244, 1082, 535, 45, 41, 18, 19, 10, 39, 86, 'A', 9, 'Completed');
INSERT INTO `enrollments` VALUES (245, 1082, 536, 45, 34, 18, 20, 8, 44, 90, 'S', 10, 'Completed');
INSERT INTO `enrollments` VALUES (246, 1082, 506, 40, 29, 17, 19, 10, 39, 85, 'A', 9, 'Completed');
INSERT INTO `enrollments` VALUES (247, 1083, 536, 45, 33, 20, 17, 10, 47, 94, 'S', 10, 'Completed');
INSERT INTO `enrollments` VALUES (248, 1083, 535, 40, 34, 17, 14, 7, 40, 78, 'B', 8, 'Completed');
INSERT INTO `enrollments` VALUES (249, 1083, 555, 40, 31, 19, 18, 9, 38, 84, 'A', 9, 'Completed');
INSERT INTO `enrollments` VALUES (250, 1084, 534, 45, 39, 15, 14, 7, 37, 73, 'B', 8, 'Completed');
INSERT INTO `enrollments` VALUES (251, 1084, 540, 36, 28, 16, 14, 7, 34, 71, 'B', 8, 'Completed');
INSERT INTO `enrollments` VALUES (252, 1084, 504, 40, 37, 11, 14, 6, 27, 58, 'D', 6, 'Completed');
INSERT INTO `enrollments` VALUES (253, 1085, 536, 40, 36, 16, 17, 7, 36, 76, 'B', 8, 'Completed');
INSERT INTO `enrollments` VALUES (254, 1085, 537, 36, 33, 14, 17, 9, 39, 79, 'B', 8, 'Completed');
INSERT INTO `enrollments` VALUES (255, 1085, 533, 36, 29, 14, 13, 6, 37, 70, 'B', 8, 'Completed');
INSERT INTO `enrollments` VALUES (256, 1086, 539, 45, 41, 15, 18, 9, 40, 82, 'A', 9, 'Completed');
INSERT INTO `enrollments` VALUES (257, 1086, 534, 42, 34, 15, 16, 6, 36, 73, 'B', 8, 'Completed');
INSERT INTO `enrollments` VALUES (258, 1086, 504, 36, 25, 20, 20, 9, 40, 89, 'A', 9, 'Completed');
INSERT INTO `enrollments` VALUES (259, 1087, 539, 40, 30, 16, 19, 10, 44, 89, 'A', 9, 'Completed');
INSERT INTO `enrollments` VALUES (260, 1087, 535, 40, 31, 20, 20, 10, 49, 99, 'S', 10, 'Completed');
INSERT INTO `enrollments` VALUES (261, 1087, 509, 42, 36, 14, 15, 8, 44, 81, 'A', 9, 'Completed');
INSERT INTO `enrollments` VALUES (262, 1088, 536, 40, 30, 14, 16, 9, 38, 77, 'B', 8, 'Completed');
INSERT INTO `enrollments` VALUES (263, 1088, 538, 45, 36, 11, 11, 6, 36, 64, 'C', 7, 'Completed');
INSERT INTO `enrollments` VALUES (264, 1088, 539, 42, 38, 15, 17, 8, 35, 75, 'B', 8, 'Completed');
INSERT INTO `enrollments` VALUES (265, 1089, 537, 36, 28, 11, 12, 5, 36, 64, 'C', 7, 'Completed');
INSERT INTO `enrollments` VALUES (266, 1089, 540, 45, 37, 15, 12, 6, 36, 69, 'C', 7, 'Completed');
INSERT INTO `enrollments` VALUES (267, 1089, 525, 36, 36, 14, 16, 6, 36, 72, 'B', 8, 'Completed');
INSERT INTO `enrollments` VALUES (268, 1090, 533, 42, 35, 14, 13, 9, 40, 76, 'B', 8, 'Completed');
INSERT INTO `enrollments` VALUES (269, 1090, 536, 40, 35, 18, 14, 8, 38, 78, 'B', 8, 'Completed');
INSERT INTO `enrollments` VALUES (270, 1090, 508, 36, 28, 18, 18, 10, 43, 89, 'A', 9, 'Completed');
INSERT INTO `enrollments` VALUES (271, 1091, 539, 36, 34, 14, 14, 8, 31, 67, 'C', 7, 'Completed');
INSERT INTO `enrollments` VALUES (272, 1091, 533, 40, 40, 15, 14, 9, 39, 77, 'B', 8, 'Completed');
INSERT INTO `enrollments` VALUES (273, 1091, 560, 36, 30, 13, 14, 7, 39, 73, 'B', 8, 'Completed');
INSERT INTO `enrollments` VALUES (274, 1092, 537, 36, 31, 15, 13, 8, 41, 77, 'B', 8, 'Completed');
INSERT INTO `enrollments` VALUES (275, 1092, 535, 42, 35, 17, 16, 9, 50, 92, 'S', 10, 'Completed');
INSERT INTO `enrollments` VALUES (276, 1092, 503, 40, 32, 18, 17, 9, 36, 80, 'A', 9, 'Completed');
INSERT INTO `enrollments` VALUES (277, 1093, 533, 42, 41, 20, 20, 10, 49, 99, 'S', 10, 'Completed');
INSERT INTO `enrollments` VALUES (278, 1093, 540, 45, 32, 16, 18, 8, 40, 82, 'A', 9, 'Completed');
INSERT INTO `enrollments` VALUES (279, 1093, 509, 42, 42, 20, 17, 10, 49, 96, 'S', 10, 'Completed');
INSERT INTO `enrollments` VALUES (280, 1094, 539, 45, 45, 15, 17, 7, 35, 74, 'B', 8, 'Completed');
INSERT INTO `enrollments` VALUES (281, 1094, 537, 36, 31, 20, 20, 10, 49, 99, 'S', 10, 'Completed');
INSERT INTO `enrollments` VALUES (282, 1094, 503, 36, 26, 14, 14, 7, 45, 80, 'A', 9, 'Completed');
INSERT INTO `enrollments` VALUES (283, 1095, 538, 45, 45, 14, 15, 6, 34, 69, 'C', 7, 'Completed');
INSERT INTO `enrollments` VALUES (284, 1095, 535, 42, 28, 18, 14, 7, 39, 78, 'B', 8, 'Completed');
INSERT INTO `enrollments` VALUES (285, 1095, 541, 40, 22, 16, 19, 7, 41, 83, 'A', 9, 'Completed');
INSERT INTO `enrollments` VALUES (286, 1096, 535, 42, 29, 16, 15, 6, 32, 69, 'C', 7, 'Completed');
INSERT INTO `enrollments` VALUES (287, 1096, 537, 42, 41, 12, 14, 8, 36, 70, 'B', 8, 'Completed');
INSERT INTO `enrollments` VALUES (288, 1096, 516, 45, 37, 9, 10, 4, 25, 48, 'E', 5, 'Completed');
INSERT INTO `enrollments` VALUES (289, 1097, 538, 40, 37, 15, 11, 5, 32, 63, 'C', 7, 'Completed');
INSERT INTO `enrollments` VALUES (290, 1097, 539, 40, 36, 15, 16, 8, 33, 72, 'B', 8, 'Completed');
INSERT INTO `enrollments` VALUES (291, 1097, 518, 40, 33, 14, 15, 9, 43, 81, 'A', 9, 'Completed');
INSERT INTO `enrollments` VALUES (292, 1098, 535, 40, 25, 15, 14, 8, 38, 75, 'B', 8, 'Completed');
INSERT INTO `enrollments` VALUES (293, 1098, 536, 40, 40, 15, 15, 6, 29, 65, 'C', 7, 'Completed');
INSERT INTO `enrollments` VALUES (294, 1098, 540, 45, 35, 16, 15, 6, 37, 74, 'B', 8, 'Completed');
INSERT INTO `enrollments` VALUES (295, 1099, 540, 42, 35, 13, 17, 8, 37, 75, 'B', 8, 'Completed');
INSERT INTO `enrollments` VALUES (296, 1099, 533, 42, 40, 16, 13, 8, 33, 70, 'B', 8, 'Completed');
INSERT INTO `enrollments` VALUES (297, 1099, 557, 40, 34, 14, 13, 8, 42, 77, 'B', 8, 'Completed');
INSERT INTO `enrollments` VALUES (298, 1100, 533, 42, 25, 17, 14, 9, 41, 81, 'A', 9, 'Completed');
INSERT INTO `enrollments` VALUES (299, 1100, 539, 45, 35, 13, 15, 8, 37, 73, 'B', 8, 'Completed');
INSERT INTO `enrollments` VALUES (300, 1100, 504, 42, 42, 15, 16, 9, 40, 80, 'A', 9, 'Completed');
INSERT INTO `enrollments` VALUES (301, 1101, 543, 42, 34, 17, 18, 10, 43, 88, 'A', 9, 'Completed');
INSERT INTO `enrollments` VALUES (302, 1101, 542, 40, 27, 16, 14, 7, 40, 77, 'B', 8, 'Completed');
INSERT INTO `enrollments` VALUES (303, 1101, 503, 40, 36, 17, 18, 7, 40, 82, 'A', 9, 'Completed');
INSERT INTO `enrollments` VALUES (304, 1102, 547, 36, 25, 15, 15, 8, 37, 75, 'B', 8, 'Completed');
INSERT INTO `enrollments` VALUES (305, 1102, 542, 42, 41, 18, 15, 8, 39, 80, 'A', 9, 'Completed');
INSERT INTO `enrollments` VALUES (306, 1102, 506, 45, 34, 15, 13, 7, 34, 69, 'C', 7, 'Completed');
INSERT INTO `enrollments` VALUES (307, 1103, 543, 36, 36, 16, 16, 8, 39, 79, 'B', 8, 'Completed');
INSERT INTO `enrollments` VALUES (308, 1103, 541, 45, 43, 17, 17, 10, 45, 89, 'A', 9, 'Completed');
INSERT INTO `enrollments` VALUES (309, 1103, 556, 40, 37, 20, 20, 10, 49, 99, 'S', 10, 'Completed');
INSERT INTO `enrollments` VALUES (310, 1104, 546, 42, 34, 14, 15, 7, 42, 78, 'B', 8, 'Completed');
INSERT INTO `enrollments` VALUES (311, 1104, 541, 36, 36, 12, 13, 8, 38, 71, 'B', 8, 'Completed');
INSERT INTO `enrollments` VALUES (312, 1104, 515, 42, 37, 16, 16, 8, 42, 82, 'A', 9, 'Completed');
INSERT INTO `enrollments` VALUES (313, 1105, 547, 40, 35, 19, 20, 9, 50, 98, 'S', 10, 'Completed');
INSERT INTO `enrollments` VALUES (314, 1105, 543, 45, 30, 20, 19, 8, 46, 93, 'S', 10, 'Completed');
INSERT INTO `enrollments` VALUES (315, 1105, 503, 36, 32, 19, 19, 10, 50, 98, 'S', 10, 'Completed');
INSERT INTO `enrollments` VALUES (316, 1106, 545, 40, 40, 16, 15, 7, 41, 79, 'B', 8, 'Completed');
INSERT INTO `enrollments` VALUES (317, 1106, 548, 36, 30, 12, 16, 7, 36, 71, 'B', 8, 'Completed');
INSERT INTO `enrollments` VALUES (318, 1106, 530, 42, 33, 12, 16, 7, 36, 71, 'B', 8, 'Completed');
INSERT INTO `enrollments` VALUES (319, 1107, 546, 36, 27, 19, 18, 9, 43, 89, 'A', 9, 'Completed');
INSERT INTO `enrollments` VALUES (320, 1107, 543, 36, 28, 13, 16, 8, 38, 75, 'B', 8, 'Completed');
INSERT INTO `enrollments` VALUES (321, 1107, 503, 42, 33, 18, 15, 8, 43, 84, 'A', 9, 'Completed');
INSERT INTO `enrollments` VALUES (322, 1108, 547, 36, 31, 13, 17, 7, 37, 74, 'B', 8, 'Completed');
INSERT INTO `enrollments` VALUES (323, 1108, 548, 45, 42, 16, 15, 8, 42, 81, 'A', 9, 'Completed');
INSERT INTO `enrollments` VALUES (324, 1108, 504, 36, 30, 14, 13, 8, 40, 75, 'B', 8, 'Completed');
INSERT INTO `enrollments` VALUES (325, 1109, 542, 36, 35, 15, 13, 9, 40, 77, 'B', 8, 'Completed');
INSERT INTO `enrollments` VALUES (326, 1109, 547, 45, 40, 13, 13, 6, 38, 70, 'B', 8, 'Completed');
INSERT INTO `enrollments` VALUES (327, 1109, 521, 36, 32, 15, 17, 7, 34, 73, 'B', 8, 'Completed');
INSERT INTO `enrollments` VALUES (328, 1110, 546, 45, 39, 16, 17, 7, 39, 79, 'B', 8, 'Completed');
INSERT INTO `enrollments` VALUES (329, 1110, 548, 40, 39, 18, 16, 7, 37, 78, 'B', 8, 'Completed');
INSERT INTO `enrollments` VALUES (330, 1110, 539, 40, 30, 15, 15, 7, 36, 73, 'B', 8, 'Completed');
INSERT INTO `enrollments` VALUES (331, 1111, 546, 36, 30, 17, 15, 7, 41, 80, 'A', 9, 'Completed');
INSERT INTO `enrollments` VALUES (332, 1111, 548, 36, 32, 16, 18, 8, 48, 90, 'S', 10, 'Completed');
INSERT INTO `enrollments` VALUES (333, 1111, 532, 40, 35, 15, 13, 7, 41, 76, 'B', 8, 'Completed');
INSERT INTO `enrollments` VALUES (334, 1112, 548, 45, 36, 11, 13, 7, 30, 61, 'C', 7, 'Completed');
INSERT INTO `enrollments` VALUES (335, 1112, 545, 45, 42, 12, 14, 5, 31, 62, 'C', 7, 'Completed');
INSERT INTO `enrollments` VALUES (336, 1112, 503, 45, 40, 9, 10, 6, 30, 55, 'D', 6, 'Completed');
INSERT INTO `enrollments` VALUES (337, 1113, 543, 42, 38, 20, 20, 9, 50, 99, 'S', 10, 'Completed');
INSERT INTO `enrollments` VALUES (338, 1113, 541, 42, 40, 20, 20, 10, 45, 95, 'S', 10, 'Completed');
INSERT INTO `enrollments` VALUES (339, 1113, 529, 45, 38, 18, 20, 10, 42, 90, 'S', 10, 'Completed');
INSERT INTO `enrollments` VALUES (340, 1114, 542, 40, 30, 14, 18, 9, 39, 80, 'A', 9, 'Completed');
INSERT INTO `enrollments` VALUES (341, 1114, 541, 45, 38, 16, 16, 8, 38, 78, 'B', 8, 'Completed');
INSERT INTO `enrollments` VALUES (342, 1114, 503, 42, 33, 17, 17, 10, 46, 90, 'S', 10, 'Completed');
INSERT INTO `enrollments` VALUES (343, 1115, 545, 40, 39, 17, 15, 9, 45, 86, 'A', 9, 'Completed');
INSERT INTO `enrollments` VALUES (344, 1115, 546, 40, 37, 18, 16, 7, 42, 83, 'A', 9, 'Completed');
INSERT INTO `enrollments` VALUES (345, 1115, 503, 45, 39, 16, 18, 8, 43, 85, 'A', 9, 'Completed');
INSERT INTO `enrollments` VALUES (346, 1116, 548, 36, 29, 15, 19, 8, 43, 85, 'A', 9, 'Completed');
INSERT INTO `enrollments` VALUES (347, 1116, 541, 45, 36, 18, 17, 10, 43, 88, 'A', 9, 'Completed');
INSERT INTO `enrollments` VALUES (348, 1116, 552, 45, 40, 15, 16, 8, 40, 79, 'B', 8, 'Completed');
INSERT INTO `enrollments` VALUES (349, 1117, 543, 45, 39, 16, 16, 8, 38, 78, 'B', 8, 'Completed');
INSERT INTO `enrollments` VALUES (350, 1117, 544, 45, 37, 11, 13, 7, 31, 62, 'C', 7, 'Completed');
INSERT INTO `enrollments` VALUES (351, 1117, 534, 42, 29, 15, 14, 7, 46, 82, 'A', 9, 'Completed');
INSERT INTO `enrollments` VALUES (352, 1118, 543, 42, 42, 16, 16, 8, 28, 68, 'C', 7, 'Completed');
INSERT INTO `enrollments` VALUES (353, 1118, 542, 42, 40, 14, 17, 6, 37, 74, 'B', 8, 'Completed');
INSERT INTO `enrollments` VALUES (354, 1118, 552, 40, 40, 13, 15, 8, 30, 66, 'C', 7, 'Completed');
INSERT INTO `enrollments` VALUES (355, 1119, 544, 42, 35, 16, 15, 6, 37, 74, 'B', 8, 'Completed');
INSERT INTO `enrollments` VALUES (356, 1119, 546, 42, 38, 14, 13, 7, 36, 70, 'B', 8, 'Completed');
INSERT INTO `enrollments` VALUES (357, 1119, 555, 40, 39, 15, 16, 8, 36, 75, 'B', 8, 'Completed');
INSERT INTO `enrollments` VALUES (358, 1120, 545, 42, 36, 15, 11, 8, 31, 65, 'C', 7, 'Completed');
INSERT INTO `enrollments` VALUES (359, 1120, 542, 36, 36, 16, 14, 8, 35, 73, 'B', 8, 'Completed');
INSERT INTO `enrollments` VALUES (360, 1120, 503, 45, 43, 13, 16, 6, 40, 75, 'B', 8, 'Completed');
INSERT INTO `enrollments` VALUES (361, 1121, 553, 42, 38, 15, 15, 7, 36, 73, 'B', 8, 'Completed');
INSERT INTO `enrollments` VALUES (362, 1121, 550, 42, 33, 12, 15, 6, 37, 70, 'B', 8, 'Completed');
INSERT INTO `enrollments` VALUES (363, 1121, 555, 40, 30, 17, 14, 8, 38, 77, 'B', 8, 'Completed');
INSERT INTO `enrollments` VALUES (364, 1122, 549, 40, 39, 13, 11, 4, 27, 55, 'D', 6, 'Completed');
INSERT INTO `enrollments` VALUES (365, 1122, 550, 42, 37, 13, 16, 7, 33, 69, 'C', 7, 'Completed');
INSERT INTO `enrollments` VALUES (366, 1122, 515, 42, 34, 9, 12, 6, 23, 50, 'D', 6, 'Completed');
INSERT INTO `enrollments` VALUES (367, 1123, 553, 45, 38, 14, 16, 8, 39, 77, 'B', 8, 'Completed');
INSERT INTO `enrollments` VALUES (368, 1123, 550, 40, 39, 10, 11, 5, 32, 58, 'D', 6, 'Completed');
INSERT INTO `enrollments` VALUES (369, 1123, 562, 40, 35, 13, 16, 8, 34, 71, 'B', 8, 'Completed');
INSERT INTO `enrollments` VALUES (370, 1124, 556, 42, 31, 17, 16, 8, 44, 85, 'A', 9, 'Completed');
INSERT INTO `enrollments` VALUES (371, 1124, 553, 36, 31, 17, 18, 8, 37, 80, 'A', 9, 'Completed');
INSERT INTO `enrollments` VALUES (372, 1124, 521, 45, 38, 20, 17, 8, 49, 94, 'S', 10, 'Completed');
INSERT INTO `enrollments` VALUES (373, 1125, 549, 36, 32, 10, 11, 6, 23, 50, 'D', 6, 'Completed');
INSERT INTO `enrollments` VALUES (374, 1125, 554, 40, 38, 10, 12, 5, 31, 58, 'D', 6, 'Completed');
INSERT INTO `enrollments` VALUES (375, 1125, 504, 45, 43, 12, 13, 6, 35, 66, 'C', 7, 'Completed');
INSERT INTO `enrollments` VALUES (376, 1126, 553, 45, 38, 20, 19, 10, 44, 93, 'S', 10, 'Completed');
INSERT INTO `enrollments` VALUES (377, 1126, 549, 42, 33, 18, 20, 10, 50, 98, 'S', 10, 'Completed');
INSERT INTO `enrollments` VALUES (378, 1126, 535, 36, 31, 17, 18, 8, 50, 93, 'S', 10, 'Completed');
INSERT INTO `enrollments` VALUES (379, 1127, 552, 42, 26, 15, 17, 9, 38, 79, 'B', 8, 'Completed');
INSERT INTO `enrollments` VALUES (380, 1127, 556, 45, 38, 19, 17, 9, 42, 87, 'A', 9, 'Completed');
INSERT INTO `enrollments` VALUES (381, 1127, 510, 45, 41, 15, 15, 8, 43, 81, 'A', 9, 'Completed');
INSERT INTO `enrollments` VALUES (382, 1128, 554, 45, 43, 17, 18, 10, 47, 92, 'S', 10, 'Completed');
INSERT INTO `enrollments` VALUES (383, 1128, 551, 36, 32, 20, 20, 9, 50, 99, 'S', 10, 'Completed');
INSERT INTO `enrollments` VALUES (384, 1128, 535, 42, 41, 20, 17, 9, 43, 89, 'A', 9, 'Completed');
INSERT INTO `enrollments` VALUES (385, 1129, 551, 45, 35, 19, 16, 9, 42, 86, 'A', 9, 'Completed');
INSERT INTO `enrollments` VALUES (386, 1129, 556, 42, 34, 20, 18, 9, 46, 93, 'S', 10, 'Completed');
INSERT INTO `enrollments` VALUES (387, 1129, 504, 42, 36, 17, 15, 10, 45, 87, 'A', 9, 'Completed');
INSERT INTO `enrollments` VALUES (388, 1130, 553, 45, 37, 17, 16, 8, 36, 77, 'B', 8, 'Completed');
INSERT INTO `enrollments` VALUES (389, 1130, 554, 36, 30, 15, 13, 7, 41, 76, 'B', 8, 'Completed');
INSERT INTO `enrollments` VALUES (390, 1130, 504, 45, 35, 15, 15, 7, 33, 70, 'B', 8, 'Completed');
INSERT INTO `enrollments` VALUES (391, 1131, 549, 42, 37, 16, 17, 8, 36, 77, 'B', 8, 'Completed');
INSERT INTO `enrollments` VALUES (392, 1131, 555, 36, 22, 17, 14, 9, 41, 81, 'A', 9, 'Completed');
INSERT INTO `enrollments` VALUES (393, 1131, 504, 40, 23, 13, 12, 7, 30, 62, 'C', 7, 'Completed');
INSERT INTO `enrollments` VALUES (394, 1132, 551, 45, 44, 18, 16, 9, 37, 80, 'A', 9, 'Completed');
INSERT INTO `enrollments` VALUES (395, 1132, 553, 42, 39, 12, 13, 7, 39, 71, 'B', 8, 'Completed');
INSERT INTO `enrollments` VALUES (396, 1132, 545, 42, 33, 18, 18, 10, 45, 91, 'S', 10, 'Completed');
INSERT INTO `enrollments` VALUES (397, 1133, 550, 45, 45, 20, 20, 10, 49, 99, 'S', 10, 'Completed');
INSERT INTO `enrollments` VALUES (398, 1133, 551, 40, 34, 17, 16, 7, 41, 81, 'A', 9, 'Completed');
INSERT INTO `enrollments` VALUES (399, 1133, 563, 42, 41, 20, 20, 10, 49, 99, 'S', 10, 'Completed');
INSERT INTO `enrollments` VALUES (400, 1134, 551, 40, 38, 18, 19, 8, 40, 85, 'A', 9, 'Completed');
INSERT INTO `enrollments` VALUES (401, 1134, 552, 36, 28, 13, 14, 6, 35, 68, 'C', 7, 'Completed');
INSERT INTO `enrollments` VALUES (402, 1134, 523, 42, 28, 14, 17, 8, 38, 77, 'B', 8, 'Completed');
INSERT INTO `enrollments` VALUES (403, 1135, 552, 42, 34, 12, 11, 6, 38, 67, 'C', 7, 'Completed');
INSERT INTO `enrollments` VALUES (404, 1135, 554, 42, 31, 13, 14, 6, 41, 74, 'B', 8, 'Completed');
INSERT INTO `enrollments` VALUES (405, 1135, 513, 40, 29, 13, 14, 6, 27, 60, 'C', 7, 'Completed');
INSERT INTO `enrollments` VALUES (406, 1136, 555, 42, 34, 12, 12, 8, 35, 67, 'C', 7, 'Completed');
INSERT INTO `enrollments` VALUES (407, 1136, 551, 42, 31, 13, 17, 8, 37, 75, 'B', 8, 'Completed');
INSERT INTO `enrollments` VALUES (408, 1136, 560, 45, 39, 13, 14, 6, 38, 71, 'B', 8, 'Completed');
INSERT INTO `enrollments` VALUES (409, 1137, 551, 40, 37, 19, 19, 9, 42, 89, 'A', 9, 'Completed');
INSERT INTO `enrollments` VALUES (410, 1137, 555, 45, 36, 20, 20, 10, 48, 98, 'S', 10, 'Completed');
INSERT INTO `enrollments` VALUES (411, 1137, 513, 36, 34, 17, 20, 9, 45, 91, 'S', 10, 'Completed');
INSERT INTO `enrollments` VALUES (412, 1138, 555, 36, 30, 12, 12, 8, 36, 68, 'C', 7, 'Completed');
INSERT INTO `enrollments` VALUES (413, 1138, 553, 40, 28, 13, 15, 6, 39, 73, 'B', 8, 'Completed');
INSERT INTO `enrollments` VALUES (414, 1138, 536, 36, 31, 13, 14, 6, 34, 67, 'C', 7, 'Completed');
INSERT INTO `enrollments` VALUES (415, 1139, 556, 45, 39, 16, 16, 7, 38, 77, 'B', 8, 'Completed');
INSERT INTO `enrollments` VALUES (416, 1139, 553, 40, 34, 16, 14, 7, 44, 81, 'A', 9, 'Completed');
INSERT INTO `enrollments` VALUES (417, 1139, 542, 45, 38, 13, 14, 6, 41, 74, 'B', 8, 'Completed');
INSERT INTO `enrollments` VALUES (418, 1140, 551, 45, 38, 17, 15, 8, 44, 84, 'A', 9, 'Completed');
INSERT INTO `enrollments` VALUES (419, 1140, 556, 45, 39, 20, 18, 9, 41, 88, 'A', 9, 'Completed');
INSERT INTO `enrollments` VALUES (420, 1140, 504, 40, 35, 17, 16, 8, 50, 91, 'S', 10, 'Completed');
INSERT INTO `enrollments` VALUES (421, 1141, 558, 36, 30, 17, 18, 8, 42, 85, 'A', 9, 'Completed');
INSERT INTO `enrollments` VALUES (422, 1141, 561, 42, 31, 18, 18, 10, 42, 88, 'A', 9, 'Completed');
INSERT INTO `enrollments` VALUES (423, 1141, 502, 45, 42, 18, 19, 8, 42, 87, 'A', 9, 'Completed');
INSERT INTO `enrollments` VALUES (424, 1142, 562, 42, 36, 14, 15, 8, 42, 79, 'B', 8, 'Completed');
INSERT INTO `enrollments` VALUES (425, 1142, 560, 45, 44, 13, 14, 7, 38, 72, 'B', 8, 'Completed');
INSERT INTO `enrollments` VALUES (426, 1142, 552, 36, 32, 15, 13, 9, 39, 76, 'B', 8, 'Completed');
INSERT INTO `enrollments` VALUES (427, 1143, 564, 45, 41, 13, 15, 8, 34, 70, 'B', 8, 'Completed');
INSERT INTO `enrollments` VALUES (428, 1143, 559, 45, 34, 18, 15, 9, 42, 84, 'A', 9, 'Completed');
INSERT INTO `enrollments` VALUES (429, 1143, 508, 45, 32, 15, 17, 8, 44, 84, 'A', 9, 'Completed');
INSERT INTO `enrollments` VALUES (430, 1144, 559, 45, 37, 16, 15, 6, 33, 70, 'B', 8, 'Completed');
INSERT INTO `enrollments` VALUES (431, 1144, 561, 42, 33, 15, 15, 7, 32, 69, 'C', 7, 'Completed');
INSERT INTO `enrollments` VALUES (432, 1144, 504, 40, 24, 16, 15, 7, 42, 80, 'A', 9, 'Completed');
INSERT INTO `enrollments` VALUES (433, 1145, 561, 36, 20, 10, 10, 5, 29, 54, 'D', 6, 'Completed');
INSERT INTO `enrollments` VALUES (434, 1145, 558, 42, 36, 13, 11, 7, 36, 67, 'C', 7, 'Completed');
INSERT INTO `enrollments` VALUES (435, 1145, 510, 36, 29, 15, 16, 6, 35, 72, 'B', 8, 'Completed');
INSERT INTO `enrollments` VALUES (436, 1146, 559, 36, 28, 16, 14, 7, 41, 78, 'B', 8, 'Completed');
INSERT INTO `enrollments` VALUES (437, 1146, 557, 45, 38, 14, 18, 7, 43, 82, 'A', 9, 'Completed');
INSERT INTO `enrollments` VALUES (438, 1146, 505, 36, 27, 16, 15, 8, 47, 86, 'A', 9, 'Completed');
INSERT INTO `enrollments` VALUES (439, 1147, 562, 40, 36, 16, 15, 9, 38, 78, 'B', 8, 'Completed');
INSERT INTO `enrollments` VALUES (440, 1147, 558, 40, 38, 20, 20, 10, 43, 93, 'S', 10, 'Completed');
INSERT INTO `enrollments` VALUES (441, 1147, 563, 42, 40, 18, 17, 8, 42, 85, 'A', 9, 'Completed');
INSERT INTO `enrollments` VALUES (442, 1148, 557, 45, 34, 19, 20, 9, 49, 97, 'S', 10, 'Completed');
INSERT INTO `enrollments` VALUES (443, 1148, 560, 45, 43, 20, 18, 9, 50, 97, 'S', 10, 'Completed');
INSERT INTO `enrollments` VALUES (444, 1148, 504, 42, 27, 18, 17, 9, 50, 94, 'S', 10, 'Completed');
INSERT INTO `enrollments` VALUES (445, 1149, 562, 45, 42, 20, 20, 10, 48, 98, 'S', 10, 'Completed');
INSERT INTO `enrollments` VALUES (446, 1149, 559, 40, 35, 20, 20, 9, 49, 98, 'S', 10, 'Completed');
INSERT INTO `enrollments` VALUES (447, 1149, 510, 40, 33, 19, 19, 9, 42, 89, 'A', 9, 'Completed');
INSERT INTO `enrollments` VALUES (448, 1150, 564, 40, 36, 13, 12, 6, 34, 65, 'C', 7, 'Completed');
INSERT INTO `enrollments` VALUES (449, 1150, 558, 42, 38, 10, 10, 7, 31, 58, 'D', 6, 'Completed');
INSERT INTO `enrollments` VALUES (450, 1150, 517, 36, 33, 13, 15, 6, 38, 72, 'B', 8, 'Completed');
INSERT INTO `enrollments` VALUES (451, 1151, 564, 42, 36, 11, 15, 6, 34, 66, 'C', 7, 'Completed');
INSERT INTO `enrollments` VALUES (452, 1151, 562, 40, 34, 14, 14, 6, 39, 73, 'B', 8, 'Completed');
INSERT INTO `enrollments` VALUES (453, 1151, 504, 45, 38, 13, 13, 6, 35, 67, 'C', 7, 'Completed');
INSERT INTO `enrollments` VALUES (454, 1152, 558, 42, 35, 15, 18, 9, 38, 80, 'A', 9, 'Completed');
INSERT INTO `enrollments` VALUES (455, 1152, 561, 42, 41, 17, 19, 7, 40, 83, 'A', 9, 'Completed');
INSERT INTO `enrollments` VALUES (456, 1152, 564, 40, 33, 16, 16, 8, 30, 70, 'B', 8, 'Completed');
INSERT INTO `enrollments` VALUES (457, 1153, 564, 40, 33, 17, 20, 10, 48, 95, 'S', 10, 'Completed');
INSERT INTO `enrollments` VALUES (458, 1153, 563, 45, 34, 18, 17, 9, 36, 80, 'A', 9, 'Completed');
INSERT INTO `enrollments` VALUES (459, 1153, 528, 36, 35, 18, 19, 9, 45, 91, 'S', 10, 'Completed');
INSERT INTO `enrollments` VALUES (460, 1154, 564, 42, 37, 15, 17, 7, 44, 83, 'A', 9, 'Completed');
INSERT INTO `enrollments` VALUES (461, 1154, 557, 45, 37, 19, 20, 9, 50, 98, 'S', 10, 'Completed');
INSERT INTO `enrollments` VALUES (462, 1154, 510, 36, 33, 18, 18, 9, 50, 95, 'S', 10, 'Completed');
INSERT INTO `enrollments` VALUES (463, 1155, 564, 45, 38, 16, 18, 8, 43, 85, 'A', 9, 'Completed');
INSERT INTO `enrollments` VALUES (464, 1155, 557, 36, 35, 13, 16, 7, 40, 76, 'B', 8, 'Completed');
INSERT INTO `enrollments` VALUES (465, 1155, 528, 36, 30, 20, 17, 8, 44, 89, 'A', 9, 'Completed');
INSERT INTO `enrollments` VALUES (466, 1156, 562, 45, 43, 11, 13, 6, 34, 64, 'C', 7, 'Completed');
INSERT INTO `enrollments` VALUES (467, 1156, 564, 40, 40, 16, 14, 6, 34, 70, 'B', 8, 'Completed');
INSERT INTO `enrollments` VALUES (468, 1156, 509, 42, 38, 14, 14, 8, 30, 66, 'C', 7, 'Completed');
INSERT INTO `enrollments` VALUES (469, 1157, 562, 36, 30, 13, 16, 8, 38, 75, 'B', 8, 'Completed');
INSERT INTO `enrollments` VALUES (470, 1157, 561, 36, 30, 16, 16, 7, 30, 69, 'C', 7, 'Completed');
INSERT INTO `enrollments` VALUES (471, 1157, 504, 45, 36, 16, 18, 8, 37, 79, 'B', 8, 'Completed');
INSERT INTO `enrollments` VALUES (472, 1158, 563, 40, 31, 15, 17, 7, 45, 84, 'A', 9, 'Completed');
INSERT INTO `enrollments` VALUES (473, 1158, 557, 40, 28, 17, 17, 9, 41, 84, 'A', 9, 'Completed');
INSERT INTO `enrollments` VALUES (474, 1158, 560, 42, 33, 18, 20, 9, 42, 89, 'A', 9, 'Completed');
INSERT INTO `enrollments` VALUES (475, 1159, 557, 36, 30, 15, 15, 9, 43, 82, 'A', 9, 'Completed');
INSERT INTO `enrollments` VALUES (476, 1159, 559, 40, 36, 19, 20, 9, 41, 89, 'A', 9, 'Completed');
INSERT INTO `enrollments` VALUES (477, 1159, 503, 42, 30, 15, 17, 9, 41, 82, 'A', 9, 'Completed');
INSERT INTO `enrollments` VALUES (478, 1160, 558, 40, 34, 18, 17, 9, 42, 86, 'A', 9, 'Completed');
INSERT INTO `enrollments` VALUES (479, 1160, 557, 42, 33, 20, 16, 9, 47, 92, 'S', 10, 'Completed');
INSERT INTO `enrollments` VALUES (480, 1160, 504, 45, 35, 18, 18, 7, 38, 81, 'A', 9, 'Completed');
INSERT INTO `fee_accounts` VALUES (1001, 1001, 100434, 0, 0, 'Active');
INSERT INTO `fee_accounts` VALUES (1002, 1002, 88191, 15000, 0, 'Active');
INSERT INTO `fee_accounts` VALUES (1003, 1003, 77684, 62000, 0, 'Active');
INSERT INTO `fee_accounts` VALUES (1004, 1004, 110936, 15000, 0, 'Active');
INSERT INTO `fee_accounts` VALUES (1005, 1005, 81915, 62000, 0, 'Active');
INSERT INTO `fee_accounts` VALUES (1006, 1006, 115352, 62000, 0, 'Active');
INSERT INTO `fee_accounts` VALUES (1007, 1007, 73513, 62000, 25000, 'Active');
INSERT INTO `fee_accounts` VALUES (1008, 1008, 25028, 0, 0, 'Active');
INSERT INTO `fee_accounts` VALUES (1009, 1009, 112618, 35000, 0, 'Active');
INSERT INTO `fee_accounts` VALUES (1010, 1010, 86994, 15000, 0, 'Active');
INSERT INTO `fee_accounts` VALUES (1011, 1011, 91545, 35000, 25000, 'Active');
INSERT INTO `fee_accounts` VALUES (1012, 1012, 76032, 0, 0, 'Active');
INSERT INTO `fee_accounts` VALUES (1013, 1013, 84000, 35000, 0, 'Active');
INSERT INTO `fee_accounts` VALUES (1014, 1014, 81833, 15000, 0, 'Active');
INSERT INTO `fee_accounts` VALUES (1015, 1015, 30929, 15000, 25000, 'Active');
INSERT INTO `fee_accounts` VALUES (1016, 1016, 109626, 15000, 0, 'Active');
INSERT INTO `fee_accounts` VALUES (1017, 1017, 75224, 0, 0, 'Active');
INSERT INTO `fee_accounts` VALUES (1018, 1018, 79491, 62000, 25000, 'Active');
INSERT INTO `fee_accounts` VALUES (1019, 1019, 37394, 35000, 25000, 'Active');
INSERT INTO `fee_accounts` VALUES (1020, 1020, 96442, 62000, 25000, 'Active');
INSERT INTO `fee_accounts` VALUES (1021, 1021, 99689, 15000, 25000, 'Active');
INSERT INTO `fee_accounts` VALUES (1022, 1022, 82154, 0, 12000, 'Active');
INSERT INTO `fee_accounts` VALUES (1023, 1023, 63146, 0, 0, 'Active');
INSERT INTO `fee_accounts` VALUES (1024, 1024, 58691, 62000, 0, 'Active');
INSERT INTO `fee_accounts` VALUES (1025, 1025, 66284, 35000, 0, 'Active');
INSERT INTO `fee_accounts` VALUES (1026, 1026, 80852, 62000, 12000, 'Active');
INSERT INTO `fee_accounts` VALUES (1027, 1027, 61887, 0, 25000, 'Active');
INSERT INTO `fee_accounts` VALUES (1028, 1028, 96061, 0, 12000, 'Active');
INSERT INTO `fee_accounts` VALUES (1029, 1029, 103243, 35000, 12000, 'Active');
INSERT INTO `fee_accounts` VALUES (1030, 1030, 74438, 62000, 0, 'Active');
INSERT INTO `fee_accounts` VALUES (1031, 1031, 58419, 62000, 0, 'Active');
INSERT INTO `fee_accounts` VALUES (1032, 1032, 59578, 62000, 0, 'Active');
INSERT INTO `fee_accounts` VALUES (1033, 1033, 32373, 35000, 0, 'Active');
INSERT INTO `fee_accounts` VALUES (1034, 1034, 117703, 62000, 12000, 'Active');
INSERT INTO `fee_accounts` VALUES (1035, 1035, 113264, 62000, 0, 'Active');
INSERT INTO `fee_accounts` VALUES (1036, 1036, 25696, 62000, 25000, 'Active');
INSERT INTO `fee_accounts` VALUES (1037, 1037, 43082, 35000, 0, 'Active');
INSERT INTO `fee_accounts` VALUES (1038, 1038, 95645, 62000, 25000, 'Active');
INSERT INTO `fee_accounts` VALUES (1039, 1039, 102689, 0, 0, 'Active');
INSERT INTO `fee_accounts` VALUES (1040, 1040, 75936, 15000, 12000, 'Active');
INSERT INTO `fee_accounts` VALUES (1041, 1041, 95660, 35000, 0, 'Active');
INSERT INTO `fee_accounts` VALUES (1042, 1042, 73234, 0, 0, 'Active');
INSERT INTO `fee_accounts` VALUES (1043, 1043, 74964, 0, 25000, 'Active');
INSERT INTO `fee_accounts` VALUES (1044, 1044, 40851, 62000, 0, 'Active');
INSERT INTO `fee_accounts` VALUES (1045, 1045, 89856, 0, 25000, 'Active');
INSERT INTO `fee_accounts` VALUES (1046, 1046, 67296, 35000, 12000, 'Active');
INSERT INTO `fee_accounts` VALUES (1047, 1047, 70888, 35000, 0, 'Active');
INSERT INTO `fee_accounts` VALUES (1048, 1048, 81530, 15000, 25000, 'Active');
INSERT INTO `fee_accounts` VALUES (1049, 1049, 55709, 35000, 0, 'Active');
INSERT INTO `fee_accounts` VALUES (1050, 1050, 77356, 62000, 25000, 'Active');
INSERT INTO `fee_accounts` VALUES (1051, 1051, 80631, 15000, 0, 'Active');
INSERT INTO `fee_accounts` VALUES (1052, 1052, 98258, 35000, 0, 'Active');
INSERT INTO `fee_accounts` VALUES (1053, 1053, 108397, 15000, 0, 'Active');
INSERT INTO `fee_accounts` VALUES (1054, 1054, 106635, 35000, 0, 'Active');
INSERT INTO `fee_accounts` VALUES (1055, 1055, 52049, 62000, 0, 'Active');
INSERT INTO `fee_accounts` VALUES (1056, 1056, 28709, 0, 12000, 'Active');
INSERT INTO `fee_accounts` VALUES (1057, 1057, 66657, 35000, 0, 'Active');
INSERT INTO `fee_accounts` VALUES (1058, 1058, 109357, 0, 0, 'Active');
INSERT INTO `fee_accounts` VALUES (1059, 1059, 60865, 35000, 12000, 'Active');
INSERT INTO `fee_accounts` VALUES (1060, 1060, 119642, 0, 0, 'Active');
INSERT INTO `fee_accounts` VALUES (1061, 1061, 48745, 35000, 0, 'Active');
INSERT INTO `fee_accounts` VALUES (1062, 1062, 28784, 15000, 0, 'Active');
INSERT INTO `fee_accounts` VALUES (1063, 1063, 42918, 62000, 0, 'Active');
INSERT INTO `fee_accounts` VALUES (1064, 1064, 43871, 15000, 0, 'Active');
INSERT INTO `fee_accounts` VALUES (1065, 1065, 95820, 35000, 12000, 'Active');
INSERT INTO `fee_accounts` VALUES (1066, 1066, 114119, 15000, 0, 'Active');
INSERT INTO `fee_accounts` VALUES (1067, 1067, 86032, 0, 0, 'Active');
INSERT INTO `fee_accounts` VALUES (1068, 1068, 32624, 0, 0, 'Active');
INSERT INTO `fee_accounts` VALUES (1069, 1069, 80422, 0, 0, 'Active');
INSERT INTO `fee_accounts` VALUES (1070, 1070, 95236, 15000, 0, 'Active');
INSERT INTO `fee_accounts` VALUES (1071, 1071, 37027, 62000, 0, 'Active');
INSERT INTO `fee_accounts` VALUES (1072, 1072, 47560, 0, 0, 'Active');
INSERT INTO `fee_accounts` VALUES (1073, 1073, 62632, 35000, 0, 'Active');
INSERT INTO `fee_accounts` VALUES (1074, 1074, 88985, 35000, 0, 'Active');
INSERT INTO `fee_accounts` VALUES (1075, 1075, 116512, 0, 0, 'Active');
INSERT INTO `fee_accounts` VALUES (1076, 1076, 63896, 35000, 12000, 'Active');
INSERT INTO `fee_accounts` VALUES (1077, 1077, 105392, 62000, 0, 'Active');
INSERT INTO `fee_accounts` VALUES (1078, 1078, 38782, 0, 12000, 'Active');
INSERT INTO `fee_accounts` VALUES (1079, 1079, 68897, 0, 0, 'Active');
INSERT INTO `fee_accounts` VALUES (1080, 1080, 77433, 15000, 0, 'Active');
INSERT INTO `fee_accounts` VALUES (1081, 1081, 39905, 15000, 0, 'Active');
INSERT INTO `fee_accounts` VALUES (1082, 1082, 75426, 15000, 12000, 'Active');
INSERT INTO `fee_accounts` VALUES (1083, 1083, 101066, 62000, 12000, 'Active');
INSERT INTO `fee_accounts` VALUES (1084, 1084, 97700, 0, 0, 'Active');
INSERT INTO `fee_accounts` VALUES (1085, 1085, 31699, 15000, 0, 'Active');
INSERT INTO `fee_accounts` VALUES (1086, 1086, 29763, 15000, 0, 'Active');
INSERT INTO `fee_accounts` VALUES (1087, 1087, 92566, 62000, 25000, 'Active');
INSERT INTO `fee_accounts` VALUES (1088, 1088, 110441, 15000, 0, 'Active');
INSERT INTO `fee_accounts` VALUES (1089, 1089, 96755, 15000, 0, 'Active');
INSERT INTO `fee_accounts` VALUES (1090, 1090, 95354, 15000, 0, 'Active');
INSERT INTO `fee_accounts` VALUES (1091, 1091, 113456, 62000, 0, 'Active');
INSERT INTO `fee_accounts` VALUES (1092, 1092, 77406, 35000, 12000, 'Active');
INSERT INTO `fee_accounts` VALUES (1093, 1093, 87175, 15000, 25000, 'Active');
INSERT INTO `fee_accounts` VALUES (1094, 1094, 74747, 0, 12000, 'Active');
INSERT INTO `fee_accounts` VALUES (1095, 1095, 56194, 35000, 0, 'Active');
INSERT INTO `fee_accounts` VALUES (1096, 1096, 28742, 0, 0, 'Active');
INSERT INTO `fee_accounts` VALUES (1097, 1097, 39828, 62000, 0, 'Active');
INSERT INTO `fee_accounts` VALUES (1098, 1098, 27659, 35000, 0, 'Active');
INSERT INTO `fee_accounts` VALUES (1099, 1099, 67567, 15000, 0, 'Active');
INSERT INTO `fee_accounts` VALUES (1100, 1100, 57887, 35000, 0, 'Active');
INSERT INTO `fee_accounts` VALUES (1101, 1101, 51814, 0, 0, 'Active');
INSERT INTO `fee_accounts` VALUES (1102, 1102, 55126, 0, 0, 'Active');
INSERT INTO `fee_accounts` VALUES (1103, 1103, 115912, 62000, 12000, 'Active');
INSERT INTO `fee_accounts` VALUES (1104, 1104, 106420, 0, 0, 'Active');
INSERT INTO `fee_accounts` VALUES (1105, 1105, 105194, 0, 25000, 'Active');
INSERT INTO `fee_accounts` VALUES (1106, 1106, 112140, 35000, 0, 'Active');
INSERT INTO `fee_accounts` VALUES (1107, 1107, 106633, 62000, 25000, 'Active');
INSERT INTO `fee_accounts` VALUES (1108, 1108, 53220, 15000, 0, 'Active');
INSERT INTO `fee_accounts` VALUES (1109, 1109, 38303, 0, 0, 'Active');
INSERT INTO `fee_accounts` VALUES (1110, 1110, 79573, 0, 0, 'Active');
INSERT INTO `fee_accounts` VALUES (1111, 1111, 107226, 62000, 0, 'Active');
INSERT INTO `fee_accounts` VALUES (1112, 1112, 41333, 15000, 0, 'Active');
INSERT INTO `fee_accounts` VALUES (1113, 1113, 42162, 62000, 25000, 'Active');
INSERT INTO `fee_accounts` VALUES (1114, 1114, 33040, 62000, 0, 'Active');
INSERT INTO `fee_accounts` VALUES (1115, 1115, 118437, 35000, 12000, 'Active');
INSERT INTO `fee_accounts` VALUES (1116, 1116, 26437, 15000, 25000, 'Active');
INSERT INTO `fee_accounts` VALUES (1117, 1117, 78803, 0, 0, 'Active');
INSERT INTO `fee_accounts` VALUES (1118, 1118, 104277, 15000, 0, 'Active');
INSERT INTO `fee_accounts` VALUES (1119, 1119, 52254, 35000, 0, 'Active');
INSERT INTO `fee_accounts` VALUES (1120, 1120, 39460, 35000, 0, 'Active');
INSERT INTO `fee_accounts` VALUES (1121, 1121, 111639, 0, 0, 'Active');
INSERT INTO `fee_accounts` VALUES (1122, 1122, 81437, 35000, 0, 'Active');
INSERT INTO `fee_accounts` VALUES (1123, 1123, 87888, 35000, 0, 'Active');
INSERT INTO `fee_accounts` VALUES (1124, 1124, 95828, 35000, 12000, 'Active');
INSERT INTO `fee_accounts` VALUES (1125, 1125, 25292, 35000, 0, 'Active');
INSERT INTO `fee_accounts` VALUES (1126, 1126, 117895, 0, 25000, 'Active');
INSERT INTO `fee_accounts` VALUES (1127, 1127, 40276, 15000, 25000, 'Active');
INSERT INTO `fee_accounts` VALUES (1128, 1128, 98642, 62000, 25000, 'Active');
INSERT INTO `fee_accounts` VALUES (1129, 1129, 60059, 15000, 12000, 'Active');
INSERT INTO `fee_accounts` VALUES (1130, 1130, 87651, 62000, 0, 'Active');
INSERT INTO `fee_accounts` VALUES (1131, 1131, 93663, 62000, 0, 'Active');
INSERT INTO `fee_accounts` VALUES (1132, 1132, 38507, 0, 0, 'Active');
INSERT INTO `fee_accounts` VALUES (1133, 1133, 73109, 0, 25000, 'Active');
INSERT INTO `fee_accounts` VALUES (1134, 1134, 37167, 35000, 0, 'Active');
INSERT INTO `fee_accounts` VALUES (1135, 1135, 47387, 15000, 0, 'Active');
INSERT INTO `fee_accounts` VALUES (1136, 1136, 72598, 62000, 0, 'Active');
INSERT INTO `fee_accounts` VALUES (1137, 1137, 95037, 35000, 25000, 'Active');
INSERT INTO `fee_accounts` VALUES (1138, 1138, 65029, 0, 0, 'Active');
INSERT INTO `fee_accounts` VALUES (1139, 1139, 34416, 62000, 0, 'Active');
INSERT INTO `fee_accounts` VALUES (1140, 1140, 63153, 0, 12000, 'Active');
INSERT INTO `fee_accounts` VALUES (1141, 1141, 37291, 35000, 12000, 'Active');
INSERT INTO `fee_accounts` VALUES (1142, 1142, 113618, 35000, 0, 'Active');
INSERT INTO `fee_accounts` VALUES (1143, 1143, 97723, 35000, 12000, 'Active');
INSERT INTO `fee_accounts` VALUES (1144, 1144, 114415, 62000, 0, 'Active');
INSERT INTO `fee_accounts` VALUES (1145, 1145, 40948, 35000, 0, 'Active');
INSERT INTO `fee_accounts` VALUES (1146, 1146, 52968, 35000, 12000, 'Active');
INSERT INTO `fee_accounts` VALUES (1147, 1147, 51073, 15000, 12000, 'Active');
INSERT INTO `fee_accounts` VALUES (1148, 1148, 82162, 62000, 25000, 'Active');
INSERT INTO `fee_accounts` VALUES (1149, 1149, 59313, 62000, 25000, 'Active');
INSERT INTO `fee_accounts` VALUES (1150, 1150, 35383, 15000, 0, 'Active');
INSERT INTO `fee_accounts` VALUES (1151, 1151, 119453, 35000, 0, 'Active');
INSERT INTO `fee_accounts` VALUES (1152, 1152, 75801, 0, 0, 'Active');
INSERT INTO `fee_accounts` VALUES (1153, 1153, 117497, 0, 25000, 'Active');
INSERT INTO `fee_accounts` VALUES (1154, 1154, 59768, 15000, 12000, 'Active');
INSERT INTO `fee_accounts` VALUES (1155, 1155, 97026, 0, 0, 'Active');
INSERT INTO `fee_accounts` VALUES (1156, 1156, 37168, 62000, 0, 'Active');
INSERT INTO `fee_accounts` VALUES (1157, 1157, 107089, 0, 0, 'Active');
INSERT INTO `fee_accounts` VALUES (1158, 1158, 102772, 0, 0, 'Active');
INSERT INTO `fee_accounts` VALUES (1159, 1159, 84372, 35000, 0, 'Active');
INSERT INTO `fee_accounts` VALUES (1160, 1160, 35173, 62000, 12000, 'Active');

-- Analytical Views
CREATE OR REPLACE VIEW v_attendance_eligibility AS
SELECT s.usn, s.full_name AS student_name, d.dept_code, c.course_code, c.title AS course_title,
       e.classes_held, e.classes_attended,
       ROUND((e.classes_attended * 100.0) / e.classes_held, 2) AS attendance_pct,
       CASE WHEN (e.classes_attended * 100.0 / e.classes_held) >= 75.0 THEN 'Eligible'
            WHEN (e.classes_attended * 100.0 / e.classes_held) >= 65.0 THEN 'Conditional'
            ELSE 'Not Eligible' END AS eligibility_status,
       CASE WHEN (e.classes_attended * 100.0 / e.classes_held) >= 75.0 THEN 0
            ELSE (3 * e.classes_held - 4 * e.classes_attended) END AS classes_needed_for_75
FROM enrollments e
JOIN students s ON e.student_id = s.student_id
JOIN sections sec ON e.section_id = sec.section_id
JOIN courses c ON sec.course_code = c.course_code
JOIN departments d ON s.dept_id = d.dept_id;

CREATE OR REPLACE VIEW v_department_analytics AS
SELECT d.dept_code, d.dept_name, d.annual_budget,
       COUNT(DISTINCT s.student_id) AS total_students,
       ROUND(AVG(s.cgpa), 2) AS avg_cgpa,
       (SELECT COUNT(*) FROM professors p WHERE p.dept_id = d.dept_id) AS faculty_count,
       (SELECT ROUND(AVG(p.salary), 0) FROM professors p WHERE p.dept_id = d.dept_id) AS avg_faculty_salary,
       (SELECT COUNT(*) FROM courses c WHERE c.dept_id = d.dept_id) AS course_count
FROM departments d
LEFT JOIN students s ON d.dept_id = s.dept_id
GROUP BY d.dept_id, d.dept_code, d.dept_name, d.annual_budget;
