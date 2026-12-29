CREATE DATABASE ORG;
SHOW DATABASES;
USE ORG;

CREATE TABLE Worker (
	WORKER_ID INT NOT NULL PRIMARY KEY AUTO_INCREMENT,  -- automatic increment
    FIRST_NAME CHAR(25),
    LAST_NAME CHAR(25),
    SALARY INT(15),
    JOINING_DATE DATETIME,
    DEPARTMENT CHAR(25)
);

INSERT INTO Worker 
	(WORKER_ID, FIRST_NAME, LAST_NAME, SALARY, JOINING_DATE, DEPARTMENT) VALUES
    (001, 'Monika', 'Arora', 100000, '14-02-20 09.00.00', 'HR'),
    (002, 'Niharika', 'Verma', 80000, '14-06-11 09.00.00', 'Admin'),
    (003, 'Vishal', 'Singhal', 300000, '14-02-20 09.00.00', 'HR'),
    (004, 'Amitabh', 'Singh', 500000, '14-02-20 09.00.00', 'Admin'),
    (005, 'Vivek', 'Bhati', 500000, '14-06-11 09.00.00', 'Admin'),
    (006, 'Vipul', 'Diwan', 200000, '14-06-11 09.00.00', 'Account'),
    (007, 'Satish', 'Kumar', 75000, '14-01-20 09.00.00', 'Account'),
    (008, 'Geetika', 'Chauhan', 90000, '14-04-11 09.00.00', 'Admin');
    
select * from worker;



CREATE TABLE BONUS (
	WORKER_REF_ID INT,
    BONUS_AMOUNT INT(10),
    BONUS_DATE DATETIME,
    FOREIGN KEY (WORKER_REF_ID)
		REFERENCES Worker(WORKER_ID)
        ON DELETE CASCADE
);

CREATE TABLE Title (
	WORKER_REF_ID INT,
	WORKER_TITLE CHAR(25),
    AFFECTED_FROM DATETIME,
    FOREIGN KEY (WORKER_REF_ID)
		REFERENCES Worker(WORKER_ID)
        ON DELETE CASCADE
);


INSERT INTO TITLE 
	(WORKER_REF_ID, WORKER_TITLE, AFFECTED_FROM) VALUES
    (001, 'Manager', '2016-02-20 00.00.00'),
    (002, 'Executive', '2016-06-11 00.00.00'),
    (008, 'Executive', '2016-06-11 00.00.00'),
    (005, 'Manager', '2016-06-11 00.00.00'),
    (004, 'Asst. Manager', '2016-06-11 00.00.00'),
    (007, 'Executive', '2016-06-11 00.00.00'),
    (006, 'Lead', '2016-06-11 00.00.00'),
    (003, 'Lead', '2016-06-11 00.00.00');
    
    
    
Select * from Title;

Select FIRST_NAME, SALARY from Worker;

-- SELECT now();

SELECT FIRST_NAME, SALARY FROM Worker WHERE SALARY>=100000;
SELECT FIRST_NAME, SALARY FROM Worker WHERE SALARY BETWEEN 80000 AND 200000;


-- reduce OR statements

SELECT * FROM Worker WHERE DEPARTMENT = 'HR' OR DEPARTMENT = 'ADMIN' OR DEPARTMENT = 'ACCOUNT';

-- NOT
SELECT * FROM Worker WHERE DEPARTMENT NOT IN ('HR', 'Admin');


-- IS NULL

INSERT INTO Worker 
	(WORKER_ID, FIRST_NAME, LAST_NAME, SALARY, JOINING_DATE, DEPARTMENT) VALUES
    (009, 'raghu', 'rajeev', 100000, '14-02-20 09.00.00', NULL);
    
SELECT FIRST_NAME, LAST_NAME, DEPARTMENT FROM Worker WHERE DEPARTMENT IS NULL;


-- WILDCARD

select * FROM Worker where FIRST_NAME LIKE '%S%';

select * FROM Worker where FIRST_NAME LIKE 'S%';
-- starts with s

select * FROM Worker where FIRST_NAME LIKE '%A';
-- ends with a

-- i should be on second place  
SELECT * FROM Worker where FIRST_NAME LIKE '_i%';

-- can use ASC but it is default
SELECT * FROM WORKER ORDER BY SALARY;

SELECT * FROM Worker ORDER BY SALARY DESC;



-- distinct values 

 SELECT DISTINCT DEPARTMENT FROM Worker;
 -- hr admin account



-- DATA GROUPING

-- FIND NUMBER OF EMPLOYEES WORKING IN EACH DEPARTMENT 

-- GROUP BY


SELECT DEPARTMENT, COUNT(DEPARTMENT) FROM Worker group by DEPARTMENT;



-- find average salary per department


SELECT DEPARTMENT, avg(Salary) FROM Worker group by DEPARTMENT;



SELECT DEPARTMENT, MIN(Salary) FROM Worker group by DEPARTMENT;



SELECT DEPARTMENT, SUM(Salary) FROM Worker group by DEPARTMENT;




-- department count having more then two workers

-- GROUP BY HAVING

SELECT DEPARTMENT, COUNT(DEPARTMENT) FROM Worker group by DEPARTMENT having COUNT(DEPARTMENT) >= 2;


-- CONSTRAINTS

-- GOOD PRACTICE MAKE PK INT
-- FK REFERS TO PK OF ANOTHER TABLE



-- foreign key

CREATE DATABASE temp;

USE temp;



CREATE TABLE Customer (
	id integer PRIMARY KEY,
    cname VARCHAR(225),
    Address VARCHAR(225),
    Gender CHAR(2),
    City VARCHAR(225),
    PINCODE INTEGER
);

INSERT INTO Customer
VALUES (1251, 'Ram Kumar', 'Dilbagh Nagar', 'M', 'Jalandhar', 144002),
	   (1300, 'Shyam Singh', 'Ludhiana H.O', 'M', 'Ludhiana', 144002),
       (245, 'Neelesh Rox', 'ASHOK Nagar', 'M', 'Jalandhar', 144002),
       (210, 'Barkha Singh', 'Dilbagh Nagar', 'M', 'Jalandhar', 144002),
       (500, 'Rohan Arora', 'Ludhiana H.O', 'M', 'Ludhiana', 144002);
       
DROP TABLE Customer;

       

INSERT INTO Customer
VALUES (1252, 'Ram Kumar3', 'Dilbagh Nagar', 'M', 'Jalandhar', NULL);

       
       

CREATE TABLE Order_details (
	Order_id integer PRIMARY KEY,
    Delivery_date DATE,
    cust_id INT,
    FOREIGN KEY(cust_id) REFeRENCES Customer(id)
);



INSERT INTO Order_details 
VALUES (1, '2019-03-11', 245);


DELETE FROM Customer WHERE id = 245;

-- to battle this error either first delete from order_details first then from customer 
-- use on delete cascade 



-- UNIQUE

-- You can have multiple unique but only a single PK

-- CHECK

-- create table account (
-- id int primary key,
-- name varchar(225) UNIQUE,
-- balance int,
-- CONSTRAINT acc_balance_chk CHECK(balance > 1000)
-- );

-- insert into account (id, name, balance)
-- values (1, 'A', 10000);

-- -- gives error
-- insert into account (id, name, balance)
-- values (2, 'B', 1000);


-- SELECT * FROM account;

drop table account;

-- Default


create table account (
id int primary key,
name varchar(225) UNIQUE,
balance int default 0
);

-- if we do this balance int not null default 0 balance can never be null

insert into account (id, name, balance)
values (1, 'A', NULL);

insert into account (id, name)
values (2, 'B'); -- will give by default 0 in balance

select * from account;

-- Add new column 

select * from account;

ALTER TABLE account ADD intrest FLOAT NOT NULL DEFAULT 0;


-- MODIFY

ALTER table ACCOUNT MODIFY INTREST DOUBLE NOT NULL DEFAULT 0; 

-- describe
DESC account;

-- change coulumn - Rename the colummn
alter table account change COLUMN intrest saving_intrest FLOAT NOT NULL DEFAULT 0;


-- DROP COLUMN
alter table account DROP COLUMN saving_intrest;

-- rename
alter table account rename to account_details;


desc account_details;



-- Data Modification Language




