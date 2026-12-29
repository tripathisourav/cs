CREATE DATABASE temp1;
use temp1;

CREATE TABLE Customer (
	id integer PRIMARY KEY,
    cname VARCHAR(225),
    Address VARCHAR(225),
    Gender CHAR(2),
    City VARCHAR(225),
    PINCODE INTEGER
);

drop table customer;

INSERT INTO Customer
VALUES (1251, 'Ram Kumar', 'Dilbagh Nagar', 'M', 'Jalandhar', 144002),
	   (1300, 'Shyam Singh', 'Ludhiana H.O', 'M', 'Ludhiana', 144002),
       (245, 'Neelesh Rox', 'ASHOK Nagar', 'M', 'Jalandhar', 144002),
       (210, 'Barkha Singh', 'Dilbagh Nagar', 'W', 'Jalandhar', 144002),
       (500, 'Rohan Arora', 'Ludhiana H.O', 'M', 'Ludhiana', 144002);

       

INSERT INTO Customer
VALUES (1252, 'Ram Kumar3', 'Dilbagh Nagar', 'M', 'Jalandhar', NULL);

INSERT INTO Customer(id, cname)
VALUES (1253, 'sourav Kumar');  -- default value not given other values will be null


select * from customer;


-- update 
update customer set address='Mumbai', Gender='M' where id = 1253;
  
-- update multiple rows

SET SQL_SAFE_UPDATES = 0;
update customer set PINCODE = 110000;  -- sql ka security lga hai isliye woh ek saath update nhi krne de rha 
  
  

-- SET SQL_SAFE_UPDATES = 1; if you don't want any update
  
  
update customer set PINCODE = PINCODE + 1; 
  
SELECT * FROM customer
WHERE id = 1252;
  

-- DELETE  

DELETE FROM customer
WHERE id = 1252;
  
  

-- data manipulation language

-- Refrential constraint

-- insert  -> can't insert if attribute is not present 
-- delete  -> can't delete if the value is present as foreign key in other table
  
  
  
  
  
  
  
  
  
  
  
  
  
  
  
  
  
  
  
  
  
  
  
