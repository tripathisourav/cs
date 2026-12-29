-- data manipulation language

-- Refrential constraint

-- insert  -> can't insert if attribute is not present in parent table
-- delete  -> can't delete if the value is present as foreign key in other table

-- on delete cascade, on delete set null to overcome refrential elete constraint

CREATE DATABASE sq2;
use sq2;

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