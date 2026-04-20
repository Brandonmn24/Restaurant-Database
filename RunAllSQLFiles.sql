-- Drop existing tables, views, triggers, and functions if they exist
DROP TABLE IF EXISTS Inventory, Supplier, Orders, Reservation, TableInfo, Customer, Employee, Supervisor, Restaurant, Owner CASCADE;
DROP VIEW IF EXISTS supervisor_total_hours_view, low_stock_inventory_view, above_average_customers_view, customer_contact_view CASCADE;
DROP FUNCTION IF EXISTS reserve_table, open_table, update_table_reservation, prevent_supervisor_delete, update_employee_hours(INT, FLOAT, OUT VARCHAR), check_inventory_status(INT, INT), update_table_status(INT, VARCHAR, OUT BOOLEAN), calculate_employee_bonus(INT, DECIMAL, DECIMAL);
DROP TRIGGER IF EXISTS reservation_made ON Reservation;
DROP TRIGGER IF EXISTS reservation_deleted ON Reservation;
DROP TRIGGER IF EXISTS reservation_update ON Reservation;
DROP TRIGGER IF EXISTS active_supervisor_deletion ON Supervisor;

-- Step 1: Create all tables
CREATE TABLE Owner (
    OwnerID INT PRIMARY KEY,
    Name VARCHAR(100) NOT NULL,
    PhoneNumber VARCHAR(15) NOT NULL,
    DateOfBirth DATE CHECK (DateOfBirth <= CURRENT_DATE)
);


CREATE TABLE Restaurant (
    RestaurantID INT PRIMARY KEY,
    Name VARCHAR(100) NOT NULL,
    PhoneNumber VARCHAR(15) NOT NULL,
    OwnerID INT NOT NULL,
    RestaurantAddress VARCHAR(150) NOT NULL,
    FOREIGN KEY (OwnerID) REFERENCES Owner(OwnerID)
);

CREATE TABLE Supervisor (
    SupervisorID INT PRIMARY KEY,
    Name VARCHAR(100) NOT NULL,
    PhoneNumber VARCHAR(15) NOT NULL,
    DateOfBirth DATE CHECK (DateOfBirth <= CURRENT_DATE)
);

CREATE TABLE Employee (
    EmployeeID INT PRIMARY KEY,
    Name VARCHAR(100) NOT NULL,
    PhoneNumber VARCHAR(15) NOT NULL,
    DateOfBirth DATE CHECK (DateOfBirth <= CURRENT_DATE),
    Position VARCHAR(50) NOT NULL,
    SupervisorID INT,
    HoursWorked FLOAT CHECK (HoursWorked >= 0),
    FOREIGN KEY (SupervisorID) REFERENCES Supervisor(SupervisorID)
);

CREATE TABLE Customer (
    CustomerID INT PRIMARY KEY,
    Name VARCHAR(100) NOT NULL,
    PhoneNumber VARCHAR(15) NOT NULL
);

CREATE TABLE TableInfo (
    TableID INT PRIMARY KEY,
    SeatingCapacity INT CHECK (SeatingCapacity > 0),
    Location VARCHAR(15) NOT NULL,
    AvailabilityStatus VARCHAR(20) DEFAULT 'Available'
);

CREATE TABLE Reservation (
    ReservationID INT PRIMARY KEY,
    CustomerID INT NOT NULL,
    ReservationDate DATE NOT NULL CHECK (ReservationDate >= CURRENT_DATE),
    TimeSlot TIME NOT NULL,
    TableID INT NOT NULL,
    FOREIGN KEY (CustomerID) REFERENCES Customer(CustomerID),
    FOREIGN KEY (TableID) REFERENCES TableInfo(TableID)
);

CREATE TABLE Orders (
    OrderID INT PRIMARY KEY,
    CustomerID INT NOT NULL,
    OrderDate DATE DEFAULT CURRENT_DATE,
    Payment VARCHAR(20) DEFAULT 'Pending',
    FOREIGN KEY (CustomerID) REFERENCES Customer(CustomerID)
);

CREATE TABLE Supplier (
    SupplierID INT PRIMARY KEY,
    SupplierName VARCHAR(100) NOT NULL,
    ContactInfo VARCHAR(100) NOT NULL,
    Product VARCHAR(50) NOT NULL
);

CREATE TABLE Inventory (
    ItemID INT PRIMARY KEY,
    ItemName VARCHAR(50) NOT NULL,
    Quantity INT CHECK (Quantity >= 0),
    SupplierID INT NOT NULL,
    FOREIGN KEY (SupplierID) REFERENCES Supplier(SupplierID)
);

-- Step 2: Insert sample data
-- Populating the Owner table
INSERT INTO Owner (OwnerID, Name, PhoneNumber, DateOfBirth)
VALUES 
(1, 'Alice Johnson', '1111111111', '1980-03-12'),
(2, 'Bob Smith', '1111111112', '1975-05-25'),
(3, 'Carol Lee', '1111111113', '1990-01-15'),
(4, 'David Brown', '1111111114', '1982-06-20'),
(5, 'Eve Davis', '1111111115', '1995-09-12'),
(6, 'Frank Wilson', '1111111116', '1987-11-03'),
(7, 'Grace Taylor', '1111111117', '1978-12-15'),
(8, 'Hank Moore', '1111111118', '1983-07-01'),
(9, 'Ivy White', '1111111119', '1992-04-22'),
(10, 'Jack Green', '1111111110', '1985-08-18');

-- Populating the Restaurant table
INSERT INTO Restaurant (RestaurantID, Name, PhoneNumber, OwnerID, RestaurantAddress)
VALUES 
(1, 'The Gourmet Spot', '5671234567', 1, '123 Food St'),
(2, 'Burger Haven', '6782345678', 2, '456 Eat Ave'),
(3, 'Pizza Palace', '7893456789', 3, '789 Slice Rd'),
(4, 'Nobu Miami', '8904567890', 4, '101 Roll Blvd'),
(5, 'Taco Town', '9015678901', 5, '202 Fiesta Ln'),
(6, 'Steakhouse Supreme', '0126789012', 6, '303 Grill Ct'),
(7, 'Veggie Delight', '1237890123', 7, '404 Green Pl'),
(8, 'Seafood Paradise', '2348901234', 8, '505 Ocean Pkwy'),
(9, 'Breakfast Bistro', '3459012345', 9, '606 Morning Dr'),
(10, 'Dessert Dreams', '4560123456', 10, '707 Sweet Way');

-- Populating the Supervisor table
INSERT INTO Supervisor (SupervisorID, Name, PhoneNumber, DateOfBirth)
VALUES 
(1, 'John Walters', '9876543210', '1980-02-15'),
(2, 'Linda Carter', '8765432198', '1985-07-25'),
(3, 'Robert Hughes', '7654321987', '1979-11-05'),
(4, 'Patricia King', '6543219876', '1988-04-18'),
(5, 'Michael Barnes', '5432198765', '1983-09-12'),
(6, 'Sarah Adams', '4321987654', '1990-03-22'),
(7, 'Chris Johnson', '3219876543', '1975-12-01'),
(8, 'Nancy Bailey', '2109875432', '1981-06-09'),
(9, 'Edward Wilson', '1098764321', '1984-08-17'),
(10, 'Emily Foster', '9087654321', '1992-02-28');

-- Populating the Employee table
INSERT INTO Employee (EmployeeID, Name, PhoneNumber, DateOfBirth, Position, SupervisorID, HoursWorked)
VALUES 
(1, 'Ryan Parker', '1230984567', '1995-05-20', 'Server', 1, 30.5),
(2, 'Emma Reed', '2341095678', '1998-08-15', 'Cook', 2, 40.0),
(3, 'David Clarke', '3452106789', '1992-12-05', 'Manager', 3, 50.0),
(4, 'Sophia Evans', '4563217890', '1996-03-10', 'Barista', 4, 25.0),
(5, 'Liam Collins', '5674328901', '1993-09-23', 'Dishwasher', 5, 35.5),
(6, 'Mia Turner', '6785439012', '2000-11-30', 'Server', 6, 20.0),
(7, 'James Bell', '7896540123', '1991-01-14', 'Manager', 7, 45.0),
(8, 'Olivia Scott', '8907651234', '1994-07-18', 'Cashier', 8, 28.0),
(9, 'Ethan Cook', '9018762345', '1997-10-09', 'Busboy', 9, 22.0),
(10, 'Charlotte Brooks', '0129873456', '1999-04-01', 'Bartender', 10, 38.0);

-- Populating the Customer table
INSERT INTO Customer (CustomerID, Name, PhoneNumber)
VALUES 
(1, 'Tom Mitchell', '3216549870'),
(2, 'Hannah Howard', '4327650981'),
(3, 'Evan Sanders', '5438761092'),
(4, 'Lily Cooper', '6549872103'),
(5, 'Oliver Wright', '7650983214'),
(6, 'Sophia Ward', '8761094325'),
(7, 'Ben Murphy', '9872105436'),
(8, 'Ava Jenkins', '0983216547'),
(9, 'Isabella Butler', '1094327658'),
(10, 'Lucas Perry', '2105438769');

-- Populating the TableInfo table
INSERT INTO TableInfo (TableID, SeatingCapacity, Location, AvailabilityStatus)
VALUES 
(1, 4, 'Patio', 'Available'),
(2, 6, 'Main Floor', 'Reserved'),
(3, 2, 'Balcony', 'Available'),
(4, 8, 'VIP Lounge', 'Occupied'),
(5, 4, 'Outdoor', 'Available'),
(6, 10, 'Main Floor', 'Reserved'),
(7, 6, 'Bar Area', 'Occupied'),
(8, 2, 'Corner', 'Available'),
(9, 4, 'Patio', 'Available'),
(10, 6, 'Balcony', 'Reserved');

-- Populating the Reservation table
INSERT INTO Reservation (ReservationID, CustomerID, ReservationDate, TimeSlot, TableID)
VALUES 
(1, 1, '2025-06-01', '19:00:00', 2),
(2, 3, '2025-06-02', '20:00:00', 6),
(3, 5, '2025-06-03', '18:30:00', 10),
(4, 2, '2025-06-04', '19:30:00', 4),
(5, 7, '2025-06-05', '17:00:00', 1),
(6, 8, '2025-06-06', '21:00:00', 9),
(7, 4, '2025-06-07', '19:00:00', 3),
(8, 10, '2025-06-08', '18:00:00', 8),
(9, 6, '2025-06-09', '20:30:00', 5),
(10, 9, '2025-06-10', '19:15:00', 7);

-- Populating the Orders table
INSERT INTO Orders (OrderID, CustomerID, OrderDate, Payment)
VALUES 
(1, 1, '2025-03-10', 'Completed'),
(2, 2, '2025-03-11', 'Pending'),
(3, 3, '2025-03-12', 'Completed'),
(4, 4, '2025-03-13', 'Pending'),
(5, 5, '2025-03-14', 'Completed'),
(6, 6, '2025-03-15', 'Pending'),
(7, 7, '2025-03-16', 'Completed'),
(8, 8, '2025-03-17', 'Pending'),
(9, 9, '2025-03-18', 'Completed'),
(10, 10, '2025-03-19', 'Pending');

-- Populating the Supplier table
INSERT INTO Supplier (SupplierID, SupplierName, ContactInfo, Product)
VALUES 
(1, 'Fresh Farms', 'freshfarms@example.com', 'Vegetables'),
(2, 'Ocean Harvest', 'oceanharvest@example.com', 'Seafood'),
(3, 'Daily Dairy', 'dailydairy@example.com', 'Dairy Products'),
(4, 'Grain House', 'grainhouse@example.com', 'Grains'),
(5, 'Prime Cuts', 'primecuts@example.com', 'Meat'),
(6, 'Bake Time', 'baketime@example.com', 'Bakery Items'),
(7, 'Spice World', 'spiceworld@example.com', 'Spices'),
(8, 'Beverage Co.', 'beverageco@example.com', 'Beverages'),
(9, 'Sweet Treats', 'sweettreats@example.com', 'Desserts'),
(10, 'Green Supply', 'greensupply@example.com', 'Organic Produce');

-- Populating the Inventory table
INSERT INTO Inventory (ItemID, ItemName, Quantity, SupplierID)
VALUES 
(1, 'Lettuce', 50, 1),
(2, 'Salmon', 20, 2),
(3, 'Milk', 30, 3),
(4, 'Rice', 100, 4),
(5, 'Chicken Breast', 40, 5),
(6, 'Bread', 25, 6),
(7, 'Cinnamon', 15, 7),
(8, 'Orange Juice', 50, 8),
(9, 'Chocolate Cake', 10, 9),
(10, 'Spinach', 60, 10);


-- Step 3: Update data
--UPDATES DATA IN OWNER TABLE
UPDATE Owner SET Name = 'Alice Johnson-Smith' WHERE OwnerID = 1;
UPDATE Owner SET PhoneNumber = '2222222222' WHERE OwnerID = 2;
UPDATE Owner SET DateOfBirth = '1989-12-15' WHERE OwnerID = 3;
UPDATE Owner SET Name = 'Eve Davis Brown', PhoneNumber = '3333333333' WHERE OwnerID = 5;


--UPDATES DATA IN RESTURANT TABLE
UPDATE Restaurant SET Name = 'The Elite Gourmet' WHERE RestaurantID = 1;
UPDATE Restaurant SET RestaurantAddress = '999 New Address St' WHERE RestaurantID = 4;
UPDATE Restaurant SET PhoneNumber = '9876543210', OwnerID = 7 WHERE RestaurantID = 6;
UPDATE Restaurant SET Name = 'Morning Bliss', OwnerID = 8 WHERE RestaurantID = 9;


--UPDATES SUPERVISOR
UPDATE Supervisor SET Name = 'John W. Walters' WHERE SupervisorID = 1;
UPDATE Supervisor SET PhoneNumber = '5678904321' WHERE SupervisorID = 3;
UPDATE Supervisor SET DateOfBirth = '1986-05-15' WHERE SupervisorID = 5;
UPDATE Supervisor SET Name = 'Emily R. Foster', PhoneNumber = '8765432109' WHERE SupervisorID = 10;


--UPDATES EMPLOYEE
UPDATE Employee SET Position = 'Senior Server' WHERE EmployeeID = 1;
UPDATE Employee SET HoursWorked = 42.5 WHERE EmployeeID = 3;
UPDATE Employee SET SupervisorID = 6 WHERE EmployeeID = 7;
UPDATE Employee SET Name = 'Charlotte B. Brooks', Position = 'Lead Bartender' WHERE EmployeeID = 10;


--UPDATES CUSTOMER
UPDATE Customer SET Name = 'Thomas Mitchell' WHERE CustomerID = 1;
UPDATE Customer SET PhoneNumber = '5556667777' WHERE CustomerID = 4;
UPDATE Customer SET Name = 'Lucas Perry Jr.', PhoneNumber = '9998887776' WHERE CustomerID = 10;
UPDATE Customer SET Name = 'Ben M. Murphy', PhoneNumber = '3332221111' WHERE CustomerID = 7;


--UPDATES TABLEINFO
UPDATE TableInfo SET SeatingCapacity = 5 WHERE TableID = 1;
UPDATE TableInfo SET AvailabilityStatus = 'Occupied' WHERE TableID = 3;
UPDATE TableInfo SET Location = 'Main Lounge', AvailabilityStatus = 'Reserved' WHERE TableID = 8;
UPDATE TableInfo SET SeatingCapacity = 10, Location = 'Private Room' WHERE TableID = 6;


--UPDATE RESERVATION
UPDATE Reservation SET TimeSlot = '20:00:00' WHERE ReservationID = 1;
UPDATE Reservation SET ReservationDate = '2025-06-15' WHERE ReservationID = 5;
UPDATE Reservation SET CustomerID = 8, TableID = 2 WHERE ReservationID = 7;
UPDATE Reservation SET TimeSlot = '19:30:00', ReservationDate = '2025-06-20' WHERE ReservationID = 10;


--UPDATE ORDERS
UPDATE Orders SET Payment = 'Completed' WHERE OrderID = 2;
UPDATE Orders SET OrderDate = '2025-03-15' WHERE OrderID = 5;
UPDATE Orders SET CustomerID = 3, Payment = 'Processing' WHERE OrderID = 7;
UPDATE Orders SET OrderDate = '2025-03-18', Payment = 'Completed' WHERE OrderID = 9;


--UPDATE SUPPLIER
UPDATE Supplier SET SupplierName = 'Organic Fresh' WHERE SupplierID = 1;
UPDATE Supplier SET ContactInfo = 'seafoodsupreme@example.com' WHERE SupplierID = 2;
UPDATE Supplier SET Product = 'Artisanal Breads' WHERE SupplierID = 6;
UPDATE Supplier SET SupplierName = 'World of Beverages', ContactInfo = 'worldbev@example.com' WHERE SupplierID = 8;


--UPDATE INVENTORY
UPDATE Inventory SET Quantity = 75 WHERE ItemID = 1;
UPDATE Inventory SET ItemName = 'Organic Milk' WHERE ItemID = 3;
UPDATE Inventory SET SupplierID = 4, Quantity = 120 WHERE ItemID = 5;
UPDATE Inventory SET ItemName = 'Dark Chocolate Cake', Quantity = 15 WHERE ItemID = 9;

-- Step 4: Create views
CREATE VIEW supervisor_total_hours_view AS
SELECT 
    S.SupervisorID,
    S.Name AS SupervisorName,
    SUM(E.HoursWorked) AS TotalHoursWorked
FROM 
    Employee E
JOIN 
    Supervisor S ON E.SupervisorID = S.SupervisorID
GROUP BY 
    S.SupervisorID, S.Name;


CREATE VIEW low_stock_inventory_view AS
SELECT 
    I.ItemID,
    I.ItemName,
    I.Quantity,
    S.SupplierName
FROM 
    Inventory I
JOIN 
    Supplier S ON I.SupplierID = S.SupplierID
WHERE 
    I.Quantity < (
        SELECT AVG(Quantity) FROM Inventory
    );


CREATE VIEW above_average_customers_view AS
SELECT 
    c.CustomerID,
    c.Name,
    COUNT(o.OrderID) AS TotalOrders
FROM 
    Customer c
JOIN 
    Orders o ON c.CustomerID = o.CustomerID
GROUP BY 
    c.CustomerID, c.Name
HAVING 
    COUNT(o.OrderID) > (
        SELECT AVG(order_count)
        FROM (
            SELECT COUNT(*) AS order_count
            FROM Orders
            GROUP BY CustomerID
        ) AS sub
    );

-- UPDATE TABLE --
CREATE VIEW customer_contact_view AS
SELECT 
    CustomerID,
    Name,
    PhoneNumber
FROM 
    Customer;


-- TEST UPDATE --
UPDATE customer_contact_view
SET PhoneNumber = '0000000000'
WHERE CustomerID = 1;

-- Step 5: Create stored procedures and functions
-- 1: Procedure to update employee hours and check for overtime (conditional, parameters)
CREATE OR REPLACE PROCEDURE update_employee_hours(
    p_employee_id INT,
    p_hours_to_add FLOAT,
    OUT p_message VARCHAR(100)
)
AS $$
DECLARE
    current_hours FLOAT;
    new_hours FLOAT;
BEGIN
    -- Get current hours worked if the employee exists
    SELECT HoursWorked INTO current_hours 
    FROM Employee 
    WHERE EmployeeID = p_employee_id;
    
    IF NOT FOUND THEN
        p_message := 'Employee not found';
        RETURN;
    END IF;
    
    -- Calculate new hours
    new_hours := current_hours + p_hours_to_add;
    
    -- Update hours
    UPDATE Employee 
    SET HoursWorked = new_hours 
    WHERE EmployeeID = p_employee_id;
    
    -- Check for overtime (conditional statement)
    IF new_hours > 40 THEN
        p_message := 'Hours updated to ' || new_hours || ' - OVERTIME';
    ELSE
        p_message := 'Hours updated to ' || new_hours;
    END IF;
END;
$$ LANGUAGE plpgsql;

-- 2: Function to check inventory stock level and determine if restocking is needed (data retrieval, conditional, data processing, accepts/return parameters)
CREATE OR REPLACE FUNCTION check_inventory_status(
    p_item_id INT,
    p_reorder_threshold INT DEFAULT 10 -- allows us to adjust threshold for every item
)
RETURNS TEXT
AS $$
DECLARE
    current_quantity INT;
    item_name VARCHAR(50);
    reorder_status TEXT;
BEGIN
    -- Validate threshold is not negative
    IF p_reorder_threshold < 0 THEN
        RETURN 'Error: Threshold cannot be negative';
    END IF;
    
    -- Get current quantity and item name
    SELECT i.Quantity, i.ItemName INTO current_quantity, item_name
    FROM Inventory i
    WHERE i.ItemID = p_item_id;
    
    IF NOT FOUND THEN
        RETURN 'Error: Item ID ' || p_item_id || ' not found in inventory';
    END IF;
    
    -- Determine reorder status
    IF current_quantity = 0 THEN
        reorder_status := 'OUT OF STOCK';
    ELSIF current_quantity <= p_reorder_threshold THEN
        reorder_status := 'LOW STOCK (Reorder needed)';
    ELSE
        reorder_status := 'In Stock (Adequate)';
    END IF;
    
    RETURN 'Item: ' || item_name || ' | Current Qty: ' || current_quantity || 
           ' | Threshold: ' || p_reorder_threshold || 
           ' | Status: ' || reorder_status;
END;
$$ LANGUAGE plpgsql;

-- 3: Procedure to update table availability status (data update, parameters)
CREATE OR REPLACE PROCEDURE update_table_status(
    p_table_id INT,
    p_new_status VARCHAR(20),
    OUT p_success BOOLEAN
)
AS $$
BEGIN
    -- Check for valid status
    IF p_new_status NOT IN ('Available', 'Reserved', 'Occupied', 'Maintenance') THEN
        p_success := FALSE;
        RETURN;
    END IF;
    
    -- Update status
    UPDATE TableInfo
    SET AvailabilityStatus = p_new_status
    WHERE TableID = p_table_id;
    
    -- Checks if update worked
    IF FOUND THEN
        p_success := TRUE;
    ELSE
        p_success := FALSE;
    END IF;
END;
$$ LANGUAGE plpgsql;

-- 4: Function to calculate employee bonus with overtime consideration
CREATE OR REPLACE FUNCTION calculate_employee_bonus(
    p_employee_id INT,
    p_bonus_rate DECIMAL(5,2),
    p_overtime_multiplier DECIMAL(3,2) DEFAULT 1.5
) 
RETURNS DECIMAL(10,2)
AS $$
DECLARE
    v_position VARCHAR(50);
    v_hours_worked FLOAT;
    v_base_hours FLOAT;
    v_overtime_hours FLOAT;
    v_base_bonus DECIMAL(10,2);
    v_overtime_bonus DECIMAL(10,2);
    v_final_bonus DECIMAL(10,2);
BEGIN
    -- Get employee position and hours worked (data retrieval)
    SELECT Position, HoursWorked INTO v_position, v_hours_worked
    FROM Employee
    WHERE EmployeeID = p_employee_id;
    
    IF NOT FOUND THEN
        RETURN 0.00; -- Return 0 if employee not found
    END IF;
    
    -- Calculate regular and overtime hours (conditional)
    IF v_hours_worked > 40 THEN
        v_base_hours := 40;
        v_overtime_hours := v_hours_worked - 40;
    ELSE
        v_base_hours := v_hours_worked;
        v_overtime_hours := 0;
    END IF;
    
    -- Calculate base and overtime bonuses (data processing)
    v_base_bonus := p_bonus_rate * v_base_hours;
    v_overtime_bonus := p_bonus_rate * p_overtime_multiplier * v_overtime_hours;
    
    -- Apply position-based multiplier (conditional)
    IF v_position = 'Manager' THEN
        v_final_bonus := (v_base_bonus + v_overtime_bonus) * 1.5;
    ELSIF v_position = 'Supervisor' THEN
        v_final_bonus := (v_base_bonus + v_overtime_bonus) * 1.25;
    ELSE
        v_final_bonus := v_base_bonus + v_overtime_bonus;
    END IF;
    
    -- Ensure bonus isn't negative
    IF v_final_bonus < 0 THEN
        v_final_bonus := 0.00;
    END IF;
    
    RETURN ROUND(v_final_bonus, 2); -- Returns calculated bonus
END;
$$ LANGUAGE plpgsql;

-- Step 6: Create triggers
CREATE or REPLACE FUNCTION reserve_table() RETURNS TRIGGER AS $$
BEGIN
	IF EXISTS (
		SELECT 1
		FROM TableInfo
		WHERE TableID = NEW.TableID
		AND AvailabilityStatus = 'Available'
	) THEN
		UPDATE TableInfo
		SET AvailabilityStatus = 'Reserved'
		WHERE TableID = NEW.TableID;
		RETURN NEW;
	ELSE
		RAISE EXCEPTION 'Table % is already reserved!', NEW.TableID;
	END IF;
END;
$$ LANGUAGE PLPGSQL;

CREATE TRIGGER reservation_made
BEFORE INSERT ON Reservation
FOR EACH ROW
EXECUTE FUNCTION reserve_table();

CREATE OR REPLACE FUNCTION open_table() RETURNS TRIGGER AS $$
BEGIN
	UPDATE TableInfo
	Set AvailabilityStatus = 'Available'
	WHERE TableID = OLD.TableID;
	RETURN OLD;
END;
$$ LANGUAGE PLPGSQL;

CREATE TRIGGER reservation_deleted
AFTER DELETE ON Reservation
FOR EACH ROW
EXECUTE FUNCTION open_table();

CREATE OR REPLACE FUNCTION update_table_reservation() RETURNS TRIGGER AS $$
BEGIN
	RAISE NOTICE 'Old Table: %, New Table: %', OLD.TableID, NEW.TableID;
	IF NEW.TableID <> OLD.TableID THEN
		IF EXISTS (
			SELECT 1 FROM TableInfo
			WHERE TableID = NEW.TableID AND AvailabilityStatus = 'Available'
		) THEN
			UPDATE TableInfo
			SET AvailabilityStatus = 'Available'
			WHERE TableID = OLD.TableID;

			UPDATE TableInfo
			SET AvailabilityStatus = 'Reserved'
			WHERE TableID = NEW.TableID;
		ELSE
			RAISE EXCEPTION 'Table % is already reserved!', NEW.TableID;
		END IF;
	END IF;
	RETURN NEW;
END;
$$ LANGUAGE PLPGSQL;

CREATE TRIGGER reservation_update
BEFORE UPDATE ON Reservation
FOR EACH ROW
EXECUTE FUNCTION update_table_reservation();

CREATE OR REPLACE FUNCTION prevent_supervisor_delete() RETURNS TRIGGER AS $$
BEGIN
	IF Exists (
		SELECT 1 FROM Employee
		WHERE SupervisorID = OLD.SupervisorID
	) THEN
		RAISE EXCEPTION 'Cannot delete Supervisor %: they are supervising one or more employees.', OLD.SupervisorID;
	END IF;
	RETURN OLD;
END;
$$ LANGUAGE PLPGSQL;

CREATE TRIGGER active_supervisor_deletion
BEFORE DELETE ON Supervisor
FOR EACH ROW
EXECUTE FUNCTION prevent_supervisor_delete();

-- Step 7: Perform constraint checks (expected to trigger constraint violations)
INSERT INTO Owner (OwnerID, Name, PhoneNumber, DateOfBirth)
VALUES
(11, 'James Town', NULL, '1607-05-14');

-- ERROR:  null value in column "phonenumber" of relation "owner" violates not-null constraint
-- Failing row contains (11, James Town, null, 1607-05-14).

-- The PhoneNumber attribute has a NOT NULL constraint. This means for each row in the table, the PhoneNumber column must be filled. Since the value for PhoneNumber was left as NULL, an error was thrown.


INSERT INTO Owner (OwnerID, Name, PhoneNumber, DateOfBirth)
VALUES
(10, 'Michelle Bay', '1234567890', '2000-01-01');

-- ERROR:  duplicate key value violates unique constraint "owner_pkey"
-- Key (ownerid)=(10) already exists. 

-- Primary keys can only have unique entries. Since an Owner with ID = 10 already existed, an error was thrown when another Owner with the same ID tried to be added.


INSERT INTO Owner (OwnerID, Name, PhoneNumber, DateOfBirth)
VALUES
(12, 'Bob Jenkins', '0987654321', '2050-01-01');

-- ERROR:  new row for relation "owner" violates check constraint "owner_dateofbirth_check"
-- Failing row contains (12, Bob Jenkins, 0987654321, 2050-01-01). 

-- The "owner_dateofbirth_check" constraint is meant to ensure that an owner's DOB cannot be in the future. Since someone born in 2050 can't exist yet, an error was thrown.


INSERT INTO Restaurant (RestaurantID, Name, PhoneNumber, OwnerID, RestaurantAddress)
VALUES
(11, 'The Best Restaurant', '1231231234', 100, '900 Cool Dr');

-- ERROR:  insert or update on table "restaurant" violates foreign key constraint "restaurant_ownerid_fkey"
-- Key (ownerid)=(100) is not present in table "owner". 

-- There is no owner with ID = 100. If a value inserted into the foreign key does not match with any values in Owner.OwnerID, then an error will occur.


INSERT INTO Employee (EmployeeID, Name, PhoneNumber, DateOfBirth, Position, SupervisorID, HoursWorked)
VALUES 
(11, 'Tom Bumpkins', '1029384756', '2001-04-19', 'Sous Chef', 1, -1);

-- ERROR:  new row for relation "employee" violates check constraint "employee_hoursworked_check"
-- Failing row contains (11, Tom Bumpkins, 1029384756, 2001-04-19, Sous Chef, 1, -1). 

-- The "employee_hoursworked_check" constraint makes sure HoursWorked >= 0. Since an employee with negative hours worked was attempted to be inserted, it created an error.


INSERT INTO Customer (CustomerID, Name, PhoneNumber)
VALUES (11, 'Johnny Appleseed', NULL);

-- ERROR:  null value in column "phonenumber" of relation "customer" violates not-null constraint
-- Failing row contains (11, Johnny Appleseed, null).

-- The PhoneNumber column in Customer is NOT NULL. Since this value was NULL, the constraint was violated.


INSERT INTO TableInfo (TableID, SeatingCapacity, Location, AvailabilityStatus)
VALUES (11, 0, 'Corner', 'Available');

-- ERROR:  new row for relation "tableinfo" violates check constraint "tableinfo_seatingcapacity_check"
-- Failing row contains (11, 0, Corner, Available).

-- The SeatingCapacity must be greater than 0. A value of 0 violated the CHECK constraint.


INSERT INTO Reservation (ReservationID, CustomerID, ReservationDate, TimeSlot, TableID)
VALUES (11, 1, '2022-01-01', '19:00:00', 2);

-- ERROR:  new row for relation "reservation" violates check constraint "reservation_reservationdate_check"
-- Failing row contains (11, 1, 2022-01-01, 19:00:00, 2).

-- The ReservationDate must be in the present or future. This date is in the past and violates the CHECK constraint.


INSERT INTO Restaurant (RestaurantID, Name, PhoneNumber, OwnerID, RestaurantAddress)
VALUES (1, 'John Doe Diner', '9876543210', 1, '100 Duplicate Ave');

-- ERROR:  duplicate key value violates unique constraint "restaurant_pkey"
-- Key (restaurantid)=(1) already exists.

-- Primary keys must be unique. Since a restaurant with RestaurantID = 1 already exists, this insertion failed due to a duplicate primary key value.


INSERT INTO Supervisor (SupervisorID, Name, PhoneNumber, DateOfBirth)
VALUES (11, 'Lebron James', '2223334444', '2070-01-01');

-- ERROR:  new row for relation "supervisor" violates check constraint "supervisor_dateofbirth_check"
-- Failing row contains (11, Lebron James, 2223334444, 2070-01-01).

-- Supervisors cannot have a future date of birth. This violates the CHECK constraint on DateOfBirth.


-- Step 8: (Optional) Execute sample queries
-- Query 1:
-- Purpose: Get the total hours worked by employees under each supervisor.

SELECT S.Name AS SupervisorName, SUM(E.HoursWorked) AS TotalHoursWorked
FROM Employee E
JOIN Supervisor S ON E.SupervisorID = S.SupervisorID
GROUP BY S.Name;

-- Query 2:
-- Purpose: Count how many reservations each customer has made.

SELECT C.CustomerID, C.Name, COUNT(*) AS ReservationCount
FROM Customer C
JOIN Reservation R ON C.CustomerID = R.CustomerID
GROUP BY C.CustomerID, C.Name;

-- Query 3:
-- Purpose: Identify busiest hours to optimize staff scheduling
-- Find hours with highest customers in reservations and seatings

SELECT 
    EXTRACT(HOUR FROM R.TimeSlot) AS HourOfDay,
    COUNT(*) AS TotalReservations,
    AVG(T.SeatingCapacity) AS AvgPartySize,
    -- Adjust how many employees to schedule based on expected customers during busy hours
    'Staff Recommendation: ' || 
    CASE 
        WHEN COUNT(*) > 30 THEN 'Add 2 servers'
        WHEN COUNT(*) > 15 THEN 'Add 1 server' 
        ELSE 'Base staff' 
    END AS StaffingAction
FROM Reservation R -- Join w/ table to get seating capacity 
JOIN TableInfo T ON R.TableID = T.TableID
GROUP BY EXTRACT(HOUR FROM R.TimeSlot) -- Analyze results by hour/time slots
ORDER BY TotalReservations DESC; -- Show busiest to slowest hours

-- Query 4:
-- Purpose: List inventory items that are below the restaurant's average stock level to learn which items to restock soon

SELECT I.ItemID, I.ItemName, I.Quantity, S.SupplierName
FROM Inventory I
JOIN Supplier S ON I.SupplierID = S.SupplierID
WHERE I.Quantity < (
    SELECT AVG(Quantity) FROM Inventory
)
ORDER BY I.Quantity;

-- Query 5:
-- Purpose: Find underutilized tables that have never been reserved to look for optimizing the space/resources these tables take up

SELECT 
    T.TableID,
    T.SeatingCapacity,
    T.Location
FROM TableInfo T
WHERE T.TableID NOT IN (
    SELECT DISTINCT TableID FROM Reservation
)
ORDER BY T.SeatingCapacity DESC;

-- Query 6:
-- Purpose: Identify top 10 ordering customers in the last 30 days for loyalty rewards & see their contribution to revenue
-- Get customer info + orders

SELECT 
    c.CustomerID,
    c.Name,
    c.PhoneNumber,
    COUNT(o.OrderID) AS OrderCount,
    -- Subquery to calculate their percentage of total recent orders to see how much contribution they have to our revenue
    ROUND(COUNT(o.OrderID) * 100.0 / (
        SELECT COUNT(*) 
        FROM Orders 
        WHERE OrderDate >= CURRENT_DATE - INTERVAL '30 days'
    ), 2) AS PercentageOfTotalOrders
FROM 
    Customer c
JOIN -- Link customers to their orders
    Orders o ON c.CustomerID = o.CustomerID
WHERE 
    o.OrderDate >= CURRENT_DATE - INTERVAL '30 days'
    AND o.Payment = 'Completed'  -- Only count completed orders within last 30 days
GROUP BY 
    c.CustomerID, c.Name, c.PhoneNumber -- Show each customer once
HAVING 
    COUNT(o.OrderID) > 1  -- Only show customers with multiple orders
ORDER BY 
    OrderCount DESC
LIMIT 10;  -- Show top 10 customers

-- Query 7:
-- Purpose: List Reservation Details with Customer and Table Information
-- This query joins the Reservation, Customer, and TableInfo tables using the foreign keys in Reservation (CustomerID and TableID).

SELECT 
    r.ReservationID,
    c.Name AS CustomerName,
    t.Location AS TableLocation,
    r.ReservationDate,
    r.TimeSlot
FROM Reservation r
JOIN Customer c 
    ON r.CustomerID = c.CustomerID
JOIN TableInfo t 
    ON r.TableID = t.TableID;

-- Query 8:
-- Purpose: Retrieve Order and Reservation Information for Customers
-- We combine four tables—Orders, Customer, Reservation, and TableInfo—by joining Orders and Reservation on the CustomerID (common to both) and linking Reservation to TableInfo via TableID.

SELECT 
    o.OrderID,
    c.Name AS CustomerName,
    o.OrderDate,
    r.ReservationID,
    r.ReservationDate,
    t.Location AS TableLocation
FROM Orders o
JOIN Customer c 
    ON o.CustomerID = c.CustomerID
JOIN Reservation r 
    ON c.CustomerID = r.CustomerID
JOIN TableInfo t 
    ON r.TableID = t.TableID;

-- Query 9:
-- Purpose:  Find Employees Under the Same Supervisor
-- This query uses the Employee and Supervisor tables along with a self-join on Employee to list each employee’s supervisor along with other employees reporting to the same supervisor.

SELECT 
    e1.Name AS EmployeeName,
    s.Name AS SupervisorName,
    e2.Name AS ColleagueName
FROM Employee e1
JOIN Supervisor s 
    ON e1.SupervisorID = s.SupervisorID
JOIN Employee e2 
    ON e1.SupervisorID = e2.SupervisorID 
    AND e1.EmployeeID <> e2.EmployeeID;

-- Query 10:
-- Purpose: List Restaurant Details with Owner and Table Information
-- Assuming that each restaurant has a corresponding table entry (by matching RestaurantID with TableInfo.TableID), this query joins Restaurant, Owner, and TableInfo.

SELECT 
    c.CustomerID,
    c.Name AS CustomerName,
    o.OrderID,
    o.OrderDate,
    r.ReservationID,
    r.ReservationDate,
    t.Location AS TableLocation
FROM Customer c
LEFT JOIN Orders o 
    ON c.CustomerID = o.CustomerID
LEFT JOIN Reservation r 
    ON c.CustomerID = r.CustomerID
LEFT JOIN TableInfo t 
    ON r.TableID = t.TableID;

-- Query 11:
-- Purpose: Find customers with more orders than the average customer.

SELECT 
    c.CustomerID,
    c.Name,
    COUNT(o.OrderID) AS TotalOrders
FROM 
    Customer c
JOIN 
    Orders o ON c.CustomerID = o.CustomerID
GROUP BY 
    c.CustomerID, c.Name
HAVING 
    COUNT(o.OrderID) > (
        SELECT AVG(OrderCount)
        FROM (
            SELECT COUNT(*) AS OrderCount
            FROM Orders
            GROUP BY CustomerID
        ) AS AvgOrders
    );

-- Query 12:
-- Purpose: Show all customers who made a reservation and the list of low-stock items available on their reservation day.

SELECT 
    c.Name AS CustomerName,
    r.ReservationDate,
    i.ItemName,
    i.Quantity
FROM 
    Customer c
JOIN 
    Reservation r ON c.CustomerID = r.CustomerID
JOIN 
    Inventory i ON i.Quantity < (
        SELECT AVG(Quantity) FROM Inventory
    )
ORDER BY 
    r.ReservationDate, c.Name;

