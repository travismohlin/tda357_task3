-- This file is used to run your whole database setup. It will:
-- * Delete the whole database (!)
-- * Run files that create tables, insert data, create views, and later create triggers.
-- * Do any additional stuff you need, like testing views or triggers
-- You can and should modify this file as you progress in the assignment.

-- Command to run this file (modify this if needed):
-- psql -f runsetup.sql


-- This script deletes everything in your database
-- this is the only part of the script you do not need to understand
\set QUIET true
SET client_min_messages TO WARNING; -- Less talk please.
-- This script deletes everything in your database
DROP SCHEMA public CASCADE;
CREATE SCHEMA public;
GRANT ALL ON SCHEMA public TO CURRENT_USER;
-- This line makes psql stop on the first error it encounters
-- You may want to remove this when running tests that are intended to fail
\set ON_ERROR_STOP ON
SET client_min_messages TO NOTICE; -- More talk
\set QUIET false


-- \ir is for include relative, it will run files in the same directory as this file
-- Note that these are not SQL statements but rather Postgres commands (no terminating semicolon). 
\ir tables.sql
\ir inserts.sql
\ir views.sql


-- Task 3 stuff
-- \ir triggers.sql
-- This line makes psql continue even if there are errors (useful for testing triggers)
-- \set ON_ERROR_STOP OFF
-- \ir tests.sql


-- Tests various queries from the assignment, uncomment these as you make progress
SELECT idnr, name, login, program, branch FROM BasicInformation ORDER BY idnr;

SELECT student, course, courseName, grade, credits FROM FinishedCourses ORDER BY (student, course);

SELECT student, course, status FROM Registrations ORDER BY (status, course, student);

SELECT student, totalCredits, mandatoryLeft, mathCredits, seminarCourses, qualified FROM PathToGraduation ORDER BY student;

-- Helper views for PathToGraduation (optional)
SELECT student, course, credits FROM PassedCourses ORDER BY (student, course);
SELECT student, course FROM UnreadMandatory ORDER BY (student, course);
SELECT student, course, credits FROM RecommendedCourses ORDER BY (student, course);


-- Life-hack: When working on a new view you can write it as a query here (without creating a view) and when it works just add CREATE VIEW and put it in views.sql
INSERT INTO Taken (student, course, grade) VALUES
    ('4444444444', 'CCC111', '5'),
    ('5555555555', 'CCC111', '5'),
    ('5555555555', 'CCC222', '4'),
    ('2222222222', 'CCC111', 'U'),
    ('2222222222', 'CCC222', 'U'),
    ('2222222222', 'CCC444', 'U'),
    ('3333333333', 'CCC111', 'U'),
    ('6666666666', 'CCC111', '3')
ON CONFLICT (student, course) DO UPDATE SET grade = EXCLUDED.grade;

INSERT INTO Prerequisites (course, requires) VALUES
    ('CCC444', 'CCC111'),
    ('CCC444', 'CCC222')
ON CONFLICT DO NOTHING;

-- This student passed CCC111 but is missing CCC222.
INSERT INTO Registrations (student, course)
VALUES ('6666666666', 'CCC444')
