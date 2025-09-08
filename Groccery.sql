CREATE DATABASE IF NOT EXISTS GROCCERY;
USE GROCCERY;

-- ---------------------------Category table------------------------------------
CREATE TABLE IF NOT EXISTS Category(
Cat_ID TINYINT,
Cat_NAME VARCHAR(200),
PRIMARY KEY (Cat_ID)
);

-- ------------------------Employees TABLE----------------------------------------
CREATE TABLE IF NOT EXISTS Employees(
Emp_ID TINYINT,
Emp_NAME VARCHAR(200),
Hire_Date DATE,
PRIMARY KEY (Emp_ID)
);
-- -------------------------Modifyinng the Date column-----------------------------
SET SQL_SAFE_UPDATES = 0;
UPDATE Employees
SET Hire_Date = str_to_date(Hire_Date,'%m-%d-%Y');
ALTER TABLE Employees
MODIFY Hire_Date VARCHAR(100);
ALTER TABLE Employees
MODIFY COLUMN Hire_Date DATE;
-- -------------------------Customers Table------------------------------------
CREATE TABLE IF NOT EXISTS Customers(
Cust_ID SMALLINT,
Cust_Name VARCHAR(200),
Address TEXT,
PRIMARY KEY (Cust_ID)
);

-- --------------------------SUPPLIER TABLE----------------------------------------
CREATE TABLE IF NOT EXISTS Supplier(
Sup_ID TINYINT,
Sup_NAME VARCHAR(200),
Address TEXT,
PRIMARY KEY (Sup_ID)
);

-- -----------------------------Orders Table-----------------------------------------
CREATE TABLE IF NOT EXISTS Orders(
Ord_ID TINYINT,
Cust_ID SMALLINT,
Emp_ID TINYINT,
Order_Date DATE,
PRIMARY KEY (Ord_ID),
FOREIGN KEY (Cust_ID) REFERENCES Customers(Cust_ID)
ON UPDATE CASCADE ON DELETE CASCADE,
FOREIGN KEY (Emp_ID) REFERENCES Employees(Emp_ID)
ON UPDATE CASCADE ON DELETE CASCADE
);
-- -----------------------Modifying the date column ---------------------------------
ALTER TABLE Orders
MODIFY Order_Date VARCHAR(100);
SET SQL_SAFE_UPDATES=0;
-- ---------------------------Products table------------------------------------------
CREATE TABLE IF NOT EXISTS Products(
Prod_ID TINYINT,
Prod_NAME VARCHAR(200),
Sup_ID TINYINT,
Cat_ID TINYINT,
Price DECIMAL(10,2),
PRIMARY KEY (Prod_ID),
FOREIGN KEY (Sup_ID) REFERENCES Supplier(Sup_ID)
ON UPDATE CASCADE ON DELETE CASCADE,
FOREIGN KEY (Cat_ID) REFERENCES Category(Cat_ID)
ON UPDATE CASCADE ON DELETE CASCADE
);

-- ---------------------------Orders Detail TABLE----------------------------------------
CREATE TABLE IF NOT EXISTS Order_Details(
Ord_DID SMALLINT,
Ord_ID TINYINT,
Prod_ID TINYINT,
Quantity TINYINT,
Each_Price DECIMAL(10,2),
Total_Price DECIMAL(10,2),
PRIMARY KEY (Ord_DID),
FOREIGN KEY (Ord_ID) REFERENCES Orders(Ord_ID)
ON UPDATE CASCADE ON DELETE CASCADE,
FOREIGN KEY (Prod_ID) REFERENCES Products(Prod_ID)
ON UPDATE CASCADE ON DELETE CASCADE
);
-- -----------------Checking the values of each taable to confirm that data has been inserted correctly---------------------
SELECT * FROM Supplier;
SELECT * FROM Category;
SELECT * FROM Customers;
SELECT * FROM Employees;
SELECT * FROM Products;
SELECT * FROM Order_details;
SELECT * FROM `Order`;
-- -------------------
DELETE FROM Orders;
DROP TABLE Orders;
-- -----------------------Setting the global Variable true so that we can insert value into a table---------------------
SHOW GLOBAL VARIABLES LIKE 'local_infile';
SET GLOBAL local_infile = 1;
-- ----------------------------------Innserting Data in Orders Table -------------------------------------------------
LOAD DATA LOCAL INFILE "C:/Users/Tausif Ansari/Downloads/grocery/Order.csv"
INTO TABLE Orders
FIELDS TERMINATED BY ','
ENCLOSED BY '"'
LINES TERMINATED BY '\n'
IGNORE 1 ROWS;
-- ------------------------MODIFYING THE ORDERS TABLE-------------------------------------------------
SHOW CREATE TABLE Orders;
ALTER TABLE Orders
DROP CONSTRAINT `orders_ibfk_1`,
DROP CONSTRAINT `orders_ibfk_2`;
ALTER TABLE Orders
DROP KEY `Cust_ID`,
DROP KEY `Emp_ID`;
-- -----------------------------Modifying the Order Table --------------------------------------------
SHOW CREATE TABLE `Order`;
ALTER TABLE `Order`
ADD PRIMARY KEY (OrderID),
MODIFY OrderID SMALLINT,
MODIFY COLUMN CustomerID SMALLINT NOT NULL,
ADD FOREIGN KEY (CustomerID) REFERENCES Customers(Cust_ID),
MODIFY COLUMN EmployeeID TINYINT NOT NULL,
ADD FOREIGN KEY (EmployeeID) REFERENCES Employees(Emp_ID);
UPDATE `Order`
SET OrderDate = str_to_date(OrderDate,"%d-%m-%Y");
ALTER TABLE `Order`
MODIFY COLUMN OrderDate DATE;
ALTER TABLE `Order`
ADD Months varchar(100);
UPDATE `Order`
-- SET Months = MONTH(OrderDate); -- Gives the month number from the given date
SET Months = MONTHNAME(OrderDate); -- Gives the month name from the given date
ALTER TABLE `Order`
DROP COLUMN Months;
-- ----------------------------Modifying the Customers table------------------------------------------
SHOW CREATE TABLE Customers;

-- --------------------------MODIFYING THE ORDER_DETAIL TABLE-------------------------------------
SHOW CREATE TABLE Order_details;
ALTER TABLE Order_details
DROP constraint `Order_details_ibfk_1`,
MODIFY COLUMN Ord_ID SMALLINT NOT NULL,
ADD FOREIGN KEY (Ord_ID) REFERENCES `Order`(OrderID);
-- --------------------------MODIFY THE Employees-------------------------------------------------
SHOW CREATE TABLE Employees;
-- -------------------------Modify the products table---------------------------------------------
SHOW CREATE TABLE Products;

-- Q1)How many unique customers have placed orders?
SELECT COUNT(DISTINCT(CustomerID)) AS Total_Customer FROM `Order`;

-- Q2)Which customers have placed the highest number of orders?
SELECT C.Cust_Name,COUNT(O.OrderID) AS NO_Orders FROM `Order` AS O
	INNER JOIN Customers AS C ON O.CustomerID = C.Cust_ID
GROUP BY O.CustomerID,C.Cust_Name
ORDER BY NO_Orders DESC
LIMIT 10;

-- Q3)What is the total and average purchase value per customer?
SELECT C.Cust_Name,COUNT(O.OrderID) AS NO_ORDER,SUM(OD.Total_Price) AS Total_purchase,AVG(OD.Total_Price) AS Avg_Purchase FROM `Order` AS O
	INNER JOIN Customers AS C ON O.CustomerID = C.Cust_ID
    INNER JOIN Order_details AS OD ON O.OrderID = OD.Ord_ID
GROUP BY O.CustomerID,C.Cust_Name
ORDER BY Total_purchase DESC;

-- Q4)Who are the top 5 customers by total purchase amount?
SELECT C.Cust_Name,SUM(OD.Total_Price) AS Total_Purchase FROM `Order` AS O
	INNER JOIN Customers AS C ON O.CustomerID = C.Cust_ID
    INNER JOIN Order_details AS OD ON O.OrderID = OD.Ord_ID 
GROUP BY O.CustomerID,C.Cust_Name
ORDER BY Total_Purchase DESC
LIMIT 5;

-- Q5)How many products exist in each category?
SELECT CA.Cat_ID,CA.Cat_NAME,COUNT(DISTINCT(PR.Prod_ID)) AS NO_Prod FROM Category AS CA
	INNER JOIN Products AS PR ON CA.Cat_ID = PR.Cat_ID
GROUP BY CA.Cat_ID,CA.Cat_NAME
ORDER BY NO_Prod DESC;

-- Q6)What is the average price of products by category?
SELECT CA.Cat_NAME AS Category,COUNT(PD.Price) AS NO_Prod,
	SUM(PD.Price) AS SUM_Prod,AVG(PD.Price) AS AVG_Price FROM Products AS PD
	INNER JOIN Category AS CA ON PD.Cat_ID = CA.Cat_ID
GROUP BY PD.Cat_ID;

-- Q7)Which products have the highest total sales volume (by quantity)?
SELECT OD.Prod_ID,PD.Prod_NAME,SUM(OD.Quantity) NO_Prod FROM Products as PD
	INNER JOIN Order_details AS OD ON PD.Prod_ID = OD.Prod_ID
GROUP BY OD.Prod_ID,PD.Prod_NAME
ORDER BY NO_Prod DESC
LIMIT 10;

-- Q8)What is the total revenue generated by each product?
SELECT PR.Prod_NAME,SUM(Total_Price) AS REVENUE FROM Order_details AS OD
		INNER JOIN Products AS PR ON OD.Prod_ID = PR.Prod_ID
GROUP BY OD.Prod_ID,PR.Prod_NAME
ORDER BY REVENUE DESC;

-- Q9)How do product sales vary by category and supplier?
SELECT S.Sup_NAME,CA.Cat_NAME,SUM(OD.Quantity) AS Quantity,
	SUM(OD.Total_Price) AS REVENUE FROM Order_details AS OD
	INNER JOIN Products AS PR ON OD.Prod_ID = PR.Prod_ID
    INNER JOIN Supplier AS S ON PR.Sup_ID = S.Sup_ID
    INNER JOIN Category AS CA ON PR.Cat_ID = CA.Cat_ID
GROUP BY CA.Cat_ID,S.Sup_ID
ORDER BY REVENUE DESC;

-- Q10)How many orders have been placed in total?
SELECT COUNT(DISTINCT(OrderID)) AS Total_Order FROM `Order`;
SELECT COUNT(DISTINCT(Ord_ID)) AS Total_Order FROM Order_details;

-- Q11)What is the average value per order?
SELECT SUM(Total_Value) AS Total_Revenue,AVG(Total_Value) AS AVG_Order_Value FROM 
	(SELECT Ord_ID,SUM(Total_Price) AS Total_Value FROM Order_details
		  GROUP BY Ord_ID) AS SUB;
          
-- Q12)On which dates were the most orders placed?
SELECT OrderDate,COUNT(OrderID) AS NO_Order FROM `Order`
	GROUP BY OrderDate
    ORDER BY NO_Order DESC
    LIMIT 10;

-- Q13)What are the monthly trends in order volume and revenue?
SELECT MONTHNAME(OrderDate) AS Months,COUNT(DISTINCT(O.OrderID)) AS NO_Order,
	SUM(OD.Quantity) AS Total_Products,SUM(OD.Total_Price) AS Total_Revenue FROM `Order` AS O
	INNER JOIN Order_details AS OD ON O.OrderID = OD.Ord_ID
	GROUP BY MONTH(O.OrderDate),MONTHNAME(O.OrderDate)
    ORDER BY Total_Revenue DESC;
    
-- Q14)How do order patterns vary across weekdays and weekends?
ALTER TABLE `Order`
ADD COLUMN Week_Days VARCHAR(50);
UPDATE `Order`
SET WeeK_Days = IF(DAYNAME(OrderDate) IN ("Saturday","Sunday"),"WEEKEND","WEEKDAY");
SELECT O.Week_Days,COUNT(DISTINCT(O.OrderID)) AS NO_Order,SUM(OD.Quantity) AS Total_Products,
	SUM(OD.Total_Price) AS Total_Revenue FROM `Order` AS O
	INNER JOIN Order_details AS OD ON O.OrderID = OD.Ord_ID
    GROUP BY O.Week_Days;

-- Q15)How many suppliers are there in the database?
SELECT COUNT(Sup_ID) AS NO_Supplier FROM Supplier AS SP;

-- Q16)Which supplier provides the most products?
SELECT SP.Sup_NAME AS Supplier,COUNT(DISTINCT(PD.Prod_ID)) AS Product_Count FROM Products AS PD
	INNER JOIN Supplier AS SP ON PD.Sup_ID = SP.Sup_ID
    GROUP BY PD.Sup_ID,SP.Sup_NAME
    ORDER BY Product_Count DESC;
    
-- Q17)What is the average price of products from each supplier?
SELECT PD.Sup_ID,SP.Sup_NAME AS Supplier,ROUND(AVG(PD.Price),3) AS AVG_Product_Price FROM Products AS PD
	INNER JOIN Supplier AS SP ON PD.Sup_ID = SP.Sup_ID
    GROUP BY PD.Sup_ID,SP.Sup_NAME
    ORDER BY AVG_Product_Price DESC;
    
-- Q18)Which suppliers contribute the most to total product sales (by revenue)?
SELECT SP.Sup_NAME, COUNT(DISTINCT(PD.Prod_ID)) AS Product_Varity, SUM(OD.Quantity) AS Quantity, 
	ROUND(AVG(OD.Each_Price),3) AS AVG_Price, SUM(OD.Total_Price) AS REVENUE FROM Products AS PD
		INNER JOIN Supplier AS SP ON PD.Sup_ID = SP.Sup_ID
		INNER JOIN Order_details AS OD ON PD.Prod_ID = OD.Prod_ID
    GROUP BY PD.Sup_ID,SP.Sup_NAME
    ORDER BY REVENUE DESC;
    
-- Q19)How many employees have processed orders?
SELECT COUNT(DISTINCT(EmployeeID)) AS Employees FROM `Order`;

-- Q20)Which employees have handled the most orders?
SELECT E.Emp_ID AS `No`,E.Emp_NAME AS Employees,COUNT(DISTINCT(OrderID)) AS NO_Orders_Handled FROM Employees AS E
	INNER JOIN `Order` AS O ON E.Emp_ID = O.EmployeeID
    GROUP BY O.EmployeeID,E.Emp_NAME
    ORDER BY NO_Orders_Handled DESC;
    
SELECT Emp_NAME,LEFT(Emp_NAME,LENGTH(Emp_NAME)-2) AS MODIFIED FROM Employees;
SELECT Emp_NAME,SUBSTRING(Emp_NAME,1,LENGTH(Emp_NAME)-2) AS MODIFIED FROM Employees;
UPDATE Employees
SET Emp_NAME = LEFT(Emp_NAME,LENGTH(Emp_NAME)-2);

-- Q21)What is the total sales value processed by each employee?
SELECT E.Emp_ID AS `No`,E.Emp_NAME AS Employees,SUM(OD.Total_Price) AS REVENUE FROM Employees AS E
	INNER JOIN `Order` AS O ON E.Emp_ID = O.EmployeeID
    INNER JOIN Order_details AS OD ON O.OrderID = OD.Ord_ID
    GROUP BY O.EmployeeID,E.Emp_NAME;
    
-- Q22)What is the average order value handled per employee?
SELECT E.Emp_ID AS `No`,E.Emp_NAME AS Employees,
	COUNT(O.OrderID) AS No_Orders,
    SUM(Total_Price)/COUNT(DISTINCT(Ord_ID)) AS AVG_Price,
    SUM(OD.Total_Price) AS REVENUE FROM Employees AS E
		INNER JOIN `Order` AS O ON E.Emp_ID = O.EmployeeID
		INNER JOIN Order_details AS OD ON O.OrderID = OD.Ord_ID
    GROUP BY O.EmployeeID,E.Emp_NAME;

-- Q23)What is the relationship between quantity ordered and total price?
SELECT SUM(Quantity) AS Quantity,SUM(OD.Total_Price) AS Total_Price,
		ROUND(SUM(OD.Total_Price)/SUM(Quantity),3) AS RATIO FROM Order_details AS OD
    ORDER BY RATIO DESC;

-- Q24)What is the average quantity ordered per product?
SELECT PD.Prod_ID AS ID, PD.Prod_NAME AS Product_Name,
		ROUND(SUM(OD.Quantity)/COUNT(DISTINCT(OD.Ord_ID)),2) AS AVG_Quantity FROM Products AS PD
		INNER JOIN Order_details AS OD ON PD.Prod_ID = OD.Prod_ID
    GROUP BY PD.Prod_ID,PD.Prod_NAME;
    
-- Q24)What is the average quantity ordered per product?
SELECT PD.Prod_ID AS ID, PD.Prod_NAME AS Product_Name,
		ROUND(AVG(OD.Quantity),2) AS AVG_Quantity FROM Products AS PD
		INNER JOIN Order_details AS OD ON PD.Prod_ID = OD.Prod_ID
    GROUP BY PD.Prod_ID,PD.Prod_NAME;
    
-- Q25)How does the unit price vary across products and orders?
SELECT 
    PD.Prod_ID AS ID, 
    PD.Prod_NAME AS Product_Name,
    ROUND(AVG(OD.Each_Price), 2) AS Avg_Unit_Price,
    MIN(OD.Each_Price) AS Min_Unit_Price,
    MAX(OD.Each_Price) AS Max_Unit_Price
FROM Products AS PD
INNER JOIN Order_details AS OD 
    ON PD.Prod_ID = OD.Prod_ID
GROUP BY PD.Prod_ID, PD.Prod_NAME
ORDER BY Avg_Unit_Price DESC;











