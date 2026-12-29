-- joins



CREATE DATABASE join_practice;
USE join_practice;

CREATE TABLE Departments (
    dept_id INT PRIMARY KEY,
    dept_name VARCHAR(50)
);

CREATE TABLE Employees (
    emp_id INT PRIMARY KEY,
    emp_name VARCHAR(50),
    salary INT,
    dept_id INT,
    FOREIGN KEY (dept_id) REFERENCES Departments(dept_id)
);


INSERT INTO Departments VALUES
(101, 'IT'),
(102, 'HR'),
(103, 'Finance'),
(104, 'Marketing');

INSERT INTO Employees VALUES
(1, 'Aman', 50000, 101),
(2, 'Rahul', 40000, 102),
(3, 'Priya', 60000, 101),
(4, 'Neha', 45000, 103),
(5, 'Rohit', 35000, NULL);


-- inner join
SELECT c.*, o.* from customer as c INNER JOIN orders as o on c.id = o.id;

-- left join 
SELECT c.*, o.* from customer as c LEFT JOIN orders as o on c.id = o.id;

-- right join 
SELECT c.*, o.* from customer as c RIGHT JOIN orders as o on c.id = o.id;


-- FULL join mysql doesn't support this
-- SELECT c.*, o.* from customer as c FULL OUTER JOIN orders as o on c.id = o.id;


-- MySQL does NOT directly support FULL OUTER JOIN.

-- We can achieve the same result using LEFT JOIN, RIGHT JOIN and UNION.


SELECT *
FROM Employees
LEFT JOIN Departments
ON Employees.dept_id = Departments.dept_id

UNION

SELECT *
FROM Employees
RIGHT JOIN Departments
ON Employees.dept_id = Departments.dept_id;


-- cross join 
-- CROSS JOIN returns every possible combination of rows from both tables.

SELECT *
FROM Employees
CROSS JOIN Departments;



-- self join 
-- SELF JOIN means joining a table with itself.


CREATE TABLE Employee_Manager (
    emp_id INT PRIMARY KEY,
    emp_name VARCHAR(50),
    manager_id INT
);

INSERT INTO Employee_Manager VALUES
(1, 'Aman', NULL),
(2, 'Rahul', 1),
(3, 'Priya', 1),
(4, 'Neha', 2),
(5, 'Rohit', 2);


SELECT
    E.emp_name AS Employee,
    M.emp_name AS Manager
FROM Employee_Manager E
LEFT JOIN Employee_Manager M
ON E.manager_id = M.emp_id;


-- equi join 
-- An EQUI JOIN is a join where the matching condition uses the equality operator (=).

SELECT *
FROM Employees E
JOIN Departments D
ON E.dept_id = D.dept_id;

-- 10. NON-EQUI JOIN
-- A NON-EQUI JOIN uses operators other than equality, such as:
-- - >
-- - <
-- - >=
-- - <=
-- - BETWEEN
-- Let's create a salary grading table.

CREATE TABLE Salary_Grades (
    grade VARCHAR(10),
    min_salary INT,
    max_salary INT
);

INSERT INTO Salary_Grades VALUES
('A', 30000, 40000),
('B', 40001, 50000),
('C', 50001, 70000);



SELECT
    E.emp_name,
    E.salary,
    S.grade
FROM Employees E
JOIN Salary_Grades S
ON E.salary BETWEEN S.min_salary AND S.max_salary;


-- 11. NATURAL JOIN
-- A NATURAL JOIN automatically matches columns having the same name in both tables.
SELECT *
FROM Employees
NATURAL JOIN Departments;



-- 3. You can join more than two tables.
SELECT *
FROM Employees E
JOIN Departments D
ON E.dept_id = D.dept_id
JOIN Projects P
ON E.emp_id = P.emp_id;












