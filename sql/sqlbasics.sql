-- CREATE DATABASE temp;

-- USE temp;

-- CREATE TABLE student (
-- id INT PRIMARY KEY,
-- name VARCHAR(255)
-- );

-- INSERT INTO student VALUES(1, 'Ankit');

-- SELECT * FROM student; 
-- -- select all from student 

-- INSERT into student values(2, 'Sorv'); -- this also works but we choose to write capital ones for good view 

-- SELECT * FROM student; 

-- DROP DATABASE IF EXISTS sys;


CREATE DATABASE a;

USE a;

CREATE TABLE student (
id INT PRIMARY KEY,
name VARCHAR(255)
);	

INSERT INTO student VALUES(1, 'sorv');

SELECT * FROM student;

DROP DATABASE IF EXISTS a;