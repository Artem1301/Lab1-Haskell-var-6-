-- =========================
--  CREATE TABLES
-- =========================
CREATE TABLE students (
    id SERIAL PRIMARY KEY,
    name VARCHAR(255) NOT NULL,
    student_group VARCHAR(50) NOT NULL,
    email VARCHAR(255) UNIQUE NOT NULL
);

CREATE TABLE teachers (
    id SERIAL PRIMARY KEY,
    name VARCHAR(255) NOT NULL,
    position VARCHAR(100),
    email VARCHAR(255) UNIQUE NOT NULL
);

CREATE TABLE topics (
    id SERIAL PRIMARY KEY,
    title VARCHAR(255) NOT NULL,
    description TEXT
);

CREATE TABLE topic_students (
    topic_id INTEGER NOT NULL REFERENCES topics(id) ON DELETE CASCADE,
    student_id INTEGER NOT NULL REFERENCES students(id) ON DELETE CASCADE,
    PRIMARY KEY (topic_id, student_id)
);

CREATE TABLE topic_teachers (
    topic_id INTEGER NOT NULL REFERENCES topics(id) ON DELETE CASCADE,
    teacher_id INTEGER NOT NULL REFERENCES teachers(id) ON DELETE CASCADE,
    PRIMARY KEY (topic_id, teacher_id)
);

CREATE TABLE schedule (
    id SERIAL PRIMARY KEY,
    topic_id INTEGER NOT NULL REFERENCES topics(id) ON DELETE CASCADE,
    meeting_date_time TIMESTAMP NOT NULL
);

CREATE TABLE tasks (
    id SERIAL PRIMARY KEY,
    topic_id INTEGER NOT NULL REFERENCES topics(id) ON DELETE CASCADE,
    description TEXT NOT NULL,
    deadline DATE,
    completed BOOLEAN DEFAULT FALSE
);

CREATE TABLE materials (
    id SERIAL PRIMARY KEY,
    topic_id INTEGER NOT NULL REFERENCES topics(id) ON DELETE CASCADE,
    title VARCHAR(255) NOT NULL,
    url VARCHAR(500),
    description TEXT
);

CREATE TABLE questions (
    id SERIAL PRIMARY KEY,
    topic_id INTEGER NOT NULL REFERENCES topics(id) ON DELETE CASCADE,
    student_id INTEGER NOT NULL REFERENCES students(id) ON DELETE CASCADE,
    question_text TEXT NOT NULL,
    question_date TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

CREATE TABLE answers (
    id SERIAL PRIMARY KEY,
    question_id INTEGER NOT NULL REFERENCES questions(id) ON DELETE CASCADE,
    teacher_id INTEGER NOT NULL REFERENCES teachers(id) ON DELETE CASCADE,
    answer_text TEXT NOT NULL,
    answer_date TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

-- =========================
--  INDEXES
-- =========================
CREATE INDEX idx_topic_students_topic ON topic_students(topic_id);
CREATE INDEX idx_topic_students_student ON topic_students(student_id);
CREATE INDEX idx_topic_teachers_topic ON topic_teachers(topic_id);
CREATE INDEX idx_topic_teachers_teacher ON topic_teachers(teacher_id);
CREATE INDEX idx_schedule_topic ON schedule(topic_id);
CREATE INDEX idx_tasks_topic ON tasks(topic_id);
CREATE INDEX idx_materials_topic ON materials(topic_id);
CREATE INDEX idx_questions_topic ON questions(topic_id);
CREATE INDEX idx_questions_student ON questions(student_id);
CREATE INDEX idx_answers_question ON answers(question_id);
CREATE INDEX idx_answers_teacher ON answers(teacher_id);

-- =========================
--  INSERT DATA
-- =========================

-- 🔹 STUDENTS
INSERT INTO students (name, student_group, email) VALUES
    ('Artem Demidenko', 'CS-41', 'artem.demidenko@student.edu'),
    ('Kateryna Melnyk', 'CS-41', 'kateryna.melnyk@student.edu'),
    ('Dmytro Koval', 'CS-42', 'dmytro.koval@student.edu'),
    ('Oksana Hrytsenko', 'CS-43', 'oksana.hrytsenko@student.edu'),
    ('Taras Bondar', 'CS-42', 'taras.bondar@student.edu'),
    ('Yulia Kravchenko', 'CS-43', 'yulia.kravchenko@student.edu');

-- 🔹 TEACHERS
INSERT INTO teachers (name, position, email) VALUES
    ('Serhii Mykhailov', 'Professor', 's.mykhailov@university.edu'),
    ('Olga Nechyporuk', 'Associate Professor', 'o.nechyporuk@university.edu'),
    ('Ivan Holub', 'Senior Lecturer', 'i.holub@university.edu'),
    ('Natalia Sokolova', 'Assistant', 'n.sokolova@university.edu');

-- 🔹 TOPICS
INSERT INTO topics (title, description) VALUES
    ('Functional Programming in Haskell', 'Study of Haskell language, Monads, and functional paradigms'),
    ('Advanced Databases', 'Normalization, indexing, and query optimization'),
    ('Machine Learning Basics', 'Introduction to supervised and unsupervised learning'),
    ('Cloud Computing', 'Working with AWS, Docker, and Kubernetes'),
    ('Cybersecurity Fundamentals', 'Security principles, encryption, and ethical hacking');

-- 🔹 TOPIC-STUDENTS
INSERT INTO topic_students (topic_id, student_id) VALUES
    (1, 1), (1, 2), (1, 3),
    (2, 2), (2, 3), (2, 4),
    (3, 1), (3, 5),
    (4, 6), (5, 1), (5, 2);

-- 🔹 TOPIC-TEACHERS
INSERT INTO topic_teachers (topic_id, teacher_id) VALUES
    (1, 1), (2, 2), (3, 3), (4, 4), (5, 1);

-- 🔹 SCHEDULE
INSERT INTO schedule (topic_id, meeting_date_time) VALUES
    (1, '2025-10-20 09:00:00'),
    (2, '2025-10-21 11:00:00'),
    (3, '2025-10-22 13:00:00'),
    (4, '2025-10-23 15:00:00'),
    (5, '2025-10-24 10:00:00');

-- 🔹 TASKS
INSERT INTO tasks (topic_id, description, deadline, completed) VALUES
    (1, 'Implement list comprehension examples', '2025-10-25', false),
    (1, 'Write a Haskell function using Maybe Monad', '2025-10-28', false),
    (2, 'Create an ER diagram for database normalization', '2025-10-29', false),
    (3, 'Train a linear regression model', '2025-11-01', false),
    (4, 'Deploy a simple web app to AWS EC2', '2025-11-03', false),
    (5, 'Simulate a brute-force attack in a sandbox', '2025-11-05', false);

-- 🔹 MATERIALS
INSERT INTO materials (topic_id, title, url, description) VALUES
    (1, 'Real World Haskell', 'https://book.realworldhaskell.org', 'Comprehensive Haskell guide for developers'),
    (2, 'PostgreSQL Indexing', 'https://postgresql.org/docs/current/indexes.html', 'How indexing works in PostgreSQL'),
    (3, 'Scikit-learn Documentation', 'https://scikit-learn.org', 'ML algorithms and implementation examples'),
    (4, 'Docker Docs', 'https://docs.docker.com', 'Official Docker documentation'),
    (5, 'OWASP Top 10', 'https://owasp.org', 'Common web security vulnerabilities and mitigations');

-- 🔹 QUESTIONS
INSERT INTO questions (topic_id, student_id, question_text) VALUES
    (1, 2, 'How do monads help manage side effects in Haskell?'),
    (2, 3, 'What is the difference between clustered and non-clustered indexes?'),
    (3, 1, 'What dataset is best for training a simple ML model?'),
    (4, 6, 'How can I link Docker containers in a local environment?'),
    (5, 5, 'What are the most common SQL injection types?');

-- 🔹 ANSWERS
INSERT INTO answers (question_id, teacher_id, answer_text) VALUES
    (1, 1, 'Monads allow sequencing actions while maintaining pure functions.'),
    (2, 2, 'Clustered indexes store data physically; non-clustered keep logical pointers.'),
    (3, 3, 'Start with small CSV datasets like Iris or Titanic for ML practice.'),
    (4, 4, 'Use Docker Compose to define multi-container applications.'),
    (5, 1, 'Union-based and error-based injections are among the most common.');
