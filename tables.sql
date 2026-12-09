/*DROP SCHEMA public CASCADE;
CREATE SCHEMA public;*/

CREATE TABLE Departments (
    name TEXT PRIMARY KEY,
    abbreviation TEXT NOT NULL UNIQUE
);

CREATE TABLE Programs (
    name TEXT PRIMARY KEY,
    code TEXT NOT NULL
);

CREATE TABLE Students (
    idnr CHAR(10) PRIMARY KEY CHECK (LENGTH(idnr) = 10),
    name TEXT NOT NULL, 
    login TEXT NOT NULL UNIQUE ,
    program TEXT NOT NULL REFERENCES Programs(name),
    UNIQUE (idnr, program) 
);

CREATE TABLE Branches (
    name TEXT,
    program TEXT REFERENCES Programs(name),
    PRIMARY KEY (name, program)
);

CREATE TABLE Courses (
    code TEXT PRIMARY KEY,
    name TEXT NOT NULL,
    credits FLOAT NOT NULL CHECK (credits >= 0),
    department TEXT NOT NULL REFERENCES Departments(name)
);

CREATE TABLE LimitedCourses (
    code TEXT REFERENCES Courses(code) PRIMARY KEY,
    capacity INT NOT NULL CHECK (capacity >= 0) -- Amount of students allowed in course
);

CREATE TABLE StudentBranches (
    student TEXT PRIMARY KEY,
    branch TEXT NOT NULL,
    program TEXT NOT NULL,
    FOREIGN KEY (branch, program) REFERENCES Branches(name, program),
    FOREIGN KEY (student, program) REFERENCES Students(idnr, program)
);

CREATE TABLE Classifications (
    name TEXT PRIMARY KEY
);

CREATE TABLE Classified (
    course TEXT REFERENCES Courses(code),
    classification TEXT REFERENCES Classifications(name),
    PRIMARY KEY (course, classification)
);

CREATE TABLE MandatoryProgram (
    course TEXT REFERENCES Courses(code),
    program TEXT REFERENCES Programs(name),
    PRIMARY KEY(course, program)
);


CREATE TABLE MandatoryBranch(
    course TEXT REFERENCES Courses(code),
    branch TEXT,
    program TEXT,
    PRIMARY KEY (course, branch, program),
    FOREIGN KEY (branch, program) REFERENCES Branches(name, program) 

);

CREATE TABLE RecommendedBranch(
    course TEXT REFERENCES Courses(code),
    branch TEXT,
    program TEXT,
    PRIMARY KEY(course, branch, program),
    FOREIGN KEY(branch, program) REFERENCES Branches(name, program)
);

CREATE TABLE Registered(
    student CHAR(10) REFERENCES Students(idnr),
    course TEXT REFERENCES Courses(code),
    PRIMARY KEY(student, course)
);

CREATE TABLE Taken(
    student CHAR(10) REFERENCES Students(idnr),
    course TEXT REFERENCES Courses(code),
    grade TEXT NOT NULL CHECK (grade IN ('3','4','5','U')),
    PRIMARY KEY (student, course)
);

CREATE TABLE WaitingList(
    student CHAR(10) REFERENCES Students(idnr),
    course TEXT REFERENCES Limitedcourses(code),
    position INT NOT NULL CHECK (position >= 1),
    PRIMARY KEY(student, course),
    UNIQUE (course, position)
);

--Lab3?
CREATE TABLE Prerequisites(
    course TEXT REFERENCES Courses(code),
    requires TEXT REFERENCES Courses(code),
    PRIMARY KEY(course, requires)

);


-- psql -f runsetup.sql postgres
