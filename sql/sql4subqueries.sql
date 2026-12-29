-- 
-- set operations 

CREATE DATABASE setP;
use setP;


create TABLE dep1 (
	empid INT PRIMARY KEY NOT NULL,
	name varchar(25), 
	role varchar(25)
);

create TABLE dep2 (
	empid INT PRIMARY KEY NOT NULL,
	name varchar(25), 
	role varchar(25)
);

INSERT INTO dep1
VALUES 
(1, 'A', 'engineer'),
(2, 'B', 'salesman'),
(3, 'C', 'manager'),
(4, 'D', 'salesman'),
(5, 'E', 'engineer');

INSERT INTO dep2
VALUES 
(3, 'C', 'manager'),
(6, 'F', 'marketing'),
(7, 'G', 'salesman');

drop table dep1, dep2;

-- List out all the employees in the company 

select * from dep1
UNION 
select * from dep2;

-- list out all the employees from all the department is salesman

select * from dep1 where role = 'salesman'
UNION 
select * from dep2 where role = 'salesman';


-- list out all the employees that work for both departmwnt

select dep1.* from dep1
INNER JOIN  
dep2
using(empid);

-- intersect
-- list out all the employees that work in dep1 but not in dep2
select dep1.* from dep1 Left join dep2 using(empid)
where dep2.empid is null;










-- sub queries (alternate method of join)

CREATE TABLE Employee (
    id INT PRIMARY KEY,
    fname VARCHAR(50),
    lname VARCHAR(50),
    Age INT,
    emailID VARCHAR(100),
    PhoneNo VARCHAR(15),
    City VARCHAR(50)
);

INSERT INTO Employee
VALUES
(1, 'Aman', 'Proto', 32, 'aman@gmail.com', '898', 'Delhi'),
(2, 'Yagya', 'Narayan', 44, 'yagya@gmail.com', '222', 'Palam'),
(3, 'Rahul', 'BD', 22, 'rahul@gmail.com', '444', 'Kolkata'),
(4, 'Jatin', 'Hermit', 31, 'jatin@gmail.com', '666', 'Raipur'),
(5, 'PK', 'Pandey', 21, 'pk@gmail.com', '555', 'Jaipur');





CREATE TABLE Client (
    id INT PRIMARY KEY,
    first_name VARCHAR(50),
    last_name VARCHAR(50),
    age INT,
    emailID VARCHAR(100),
    PhoneNo VARCHAR(15),
    City VARCHAR(50),
    empID INT,
    FOREIGN KEY (empID) REFERENCES Employee(id)
);


INSERT INTO Client
VALUES
(1, 'Mac', 'Rogers', 47, 'mac@hotmail.com', '333', 'Kolkata', 3),
(2, 'Max', 'Polfer', 27, 'max@gmail.com', '222', 'Kolkata', 3),
(3, 'Peter', 'Jain', 24, 'peter@abc.com', '111', 'Delhi', 1),
(4, 'Sushant', 'Aggarwal', 23, 'sushant@yahoo.com', '45454', 'Hyderabad', 5),
(5, 'Pratap', 'Singh', 36, 'p@xyz.com', '77767', 'Mumbai', 2);


CREATE TABLE Project (
    id INT PRIMARY KEY,
    empID INT,
    name VARCHAR(50),
    startdate DATE,
    clientID INT,
    FOREIGN KEY (empID) REFERENCES Employee(id),
    FOREIGN KEY (clientID) REFERENCES Client(id)
);


INSERT INTO Project
VALUES
(1, 1, 'A', '2021-04-21', 3),
(2, 2, 'B', '2021-03-12', 1),
(3, 3, 'C', '2021-01-16', 5),
(4, 3, 'D', '2021-04-27', 2),
(5, 5, 'E', '2021-05-01', 4);



-- where clause same table
-- employees with age > 30

select * from employee where age in (select age from employee where age > 30);

select * from employee where age > 30;


-- where clause diffrent table 
-- emp details working in more than 1 project

select * from employee where id in (
select empID from project group by empID having count(empid) > 1
);

-- single value subquery
select * from employee where age > (select avg(age) from employee);

-- from clause - derived table 
-- select max age person whose first name contains 'a'
select max(age) from (select * from employee where fname like '%a%') as exp;




-- correlated subquery inner query refers outer query

select * from employee e1
where 3 = (
select count(e2.age)
from employee e2
where e2.age >= e1.age
);










