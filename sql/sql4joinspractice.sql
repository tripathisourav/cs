-- Employee Table

CREATE TABLE Employee (
    id INT PRIMARY KEY,
    fname VARCHAR(50),
    lname VARCHAR(50),
    Age INT,
    emailID VARCHAR(100),
    PhoneNo VARCHAR(15),
    City VARCHAR(50)
);

-- Client Table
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

-- Project Table
CREATE TABLE Project (
    id INT PRIMARY KEY,
    empID INT,
    name VARCHAR(100),
    startdate DATE,
    clientID INT,

    FOREIGN KEY (empID) REFERENCES Employee(id),
    FOREIGN KEY (clientID) REFERENCES Client(id)
);


INSERT INTO Employee
(id, fname, lname, Age, emailID, PhoneNo, City)
VALUES
(1, 'Aman', 'Proto', 32, 'aman@gmail.com', '898', 'Delhi'),
(2, 'Yagya', 'Narayan', 44, 'yagya@gmail.com', '222', 'Palam'),
(3, 'Rahul', 'BD', 22, 'rahul@gmail.com', '444', 'Kolkata'),
(4, 'Jatin', 'Hermit', 31, 'jatin@gmail.com', '666', 'Raipur'),
(5, 'PK', 'Pandey', 21, 'pk@gmail.com', '555', 'Jaipur');


INSERT INTO Client
(id, first_name, last_name, age, emailID, PhoneNo, City, empID)
VALUES
(1, 'Mac', 'Rogers', 47, 'mac@hotmail.com', '333', 'Kolkata', 3),
(2, 'Max', 'Polfer', 27, 'max@gmail.com', '222', 'Kolkata', 3),
(3, 'Peter', 'Jain', 24, 'peter@abc.com', '111', 'Delhi', 1),
(4, 'Sushant', 'Aggarwal', 23, 'sushant@yahoo.com', '45454', 'Hyderabad', 5),
(5, 'Pratap', 'Singh', 36, 'p@xyz.com', '77767', 'Mumbai', 2);



INSERT INTO Project
(id, empID, name, startdate, clientID)
VALUES
(1, 1, 'A', '2021-04-21', 3),
(2, 2, 'B', '2021-03-12', 1),
(3, 3, 'C', '2021-01-16', 5),
(4, 3, 'D', '2021-04-27', 2),
(5, 5, 'E', '2021-05-01', 4);


-- inner join 
-- enlist all the employees ID's names along with the project allocated to them 

select e.id, e.fname, e.lname, p.id, p.name from employee as e
INNER JOIN project as p on e.id = p.empid;


-- fetch out all the employee ID's and their contact details who have been working from jaipur with the clients name working in hyderabad 

select e.id, e.PhoneNo, c.first_name, c.last_name from employee as e 
INNER JOIN client as c on e.id = c.empid WHERE e.City = 'jaipur' AND c.City = 'hyderabad';

-- LEFT JOIN 
-- fetch out each project allocated to each employee

select * from employee as e
LEFT JOIN project as p on e.id = p.empId; 


-- RIGHT JOIN 
-- LIST out all the projects along with their employee's name and their respective allocated email ID.


select p.id , p.name, e.fname, e.lname, e.emailID from employee as e
RIGHT JOIN project as p on e.id = p.empId ;


-- cross join
-- list out all the combinations possible for the employee's name and projects can exist

select e.fname, e.lname, p.id, p.name from employee as e 
CROSS JOIN project as p;



-- can we use join without using join keyword

select * from employee,
project where employee.id = project.empId;

select p.id , p.name, e.fname, e.lname, e.emailID from employee as e,
project as p where e.id = p.empId


-- set operations 



