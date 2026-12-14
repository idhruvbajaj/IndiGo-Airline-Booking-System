-- Use a fresh database name for each run. Stop if it already exists.
CREATE DATABASE indigo_viva_ready;
USE indigo_viva_ready;
 CREATE TABLE Passenger (
 Passenger_ID BIGINT PRIMARY KEY,
 First_Name VARCHAR(60) NOT NULL,
 Last_Name VARCHAR(60) NOT NULL,
 Date_of_Birth DATE,
 Gender VARCHAR(20),
 Passport_Number VARCHAR(20) UNIQUE,
 Email_ID VARCHAR(254) NOT NULL UNIQUE
) ENGINE=InnoDB;

CREATE TABLE Passenger_Phone (
 Passenger_ID BIGINT NOT NULL,
 Phone_Number VARCHAR(20) NOT NULL,
 PRIMARY KEY (Passenger_ID, Phone_Number),
 FOREIGN KEY (Passenger_ID) REFERENCES Passenger(Passenger_ID)
) ENGINE=InnoDB;

CREATE TABLE Booking (
 Booking_ID VARCHAR(12) PRIMARY KEY,
 Passenger_ID BIGINT NOT NULL,
 Booking_Date TIMESTAMP NOT NULL,
 Booking_Status VARCHAR(12) NOT NULL
 CHECK (Booking_Status IN ('Confirmed','Waitlisted','Cancelled')),
 Trip_Type VARCHAR(12) NOT NULL
 CHECK (Trip_Type IN ('One-Way','Round-Trip')),
 FOREIGN KEY (Passenger_ID) REFERENCES Passenger(Passenger_ID)
) ENGINE=InnoDB;

CREATE TABLE Payment (
 Payment_ID BIGINT PRIMARY KEY,
 Booking_ID VARCHAR(12) NOT NULL UNIQUE,
 Amount_Paid DECIMAL(10,2) NOT NULL CHECK (Amount_Paid >= 0),
 Payment_Mode VARCHAR(20) NOT NULL
 CHECK (Payment_Mode IN ('Card','UPI','Net-Banking')),
 Payment_Status VARCHAR(10) NOT NULL
 CHECK (Payment_Status IN ('Pending','Success','Failed','Refunded')),
 Payment_Date TIMESTAMP,
 FOREIGN KEY (Booking_ID) REFERENCES Booking(Booking_ID)
) ENGINE=InnoDB;

CREATE TABLE Fare_Class (
 Fare_Class_ID INT PRIMARY KEY,
 Class_Name VARCHAR(30) NOT NULL UNIQUE,
 Base_Price DECIMAL(10,2) NOT NULL CHECK (Base_Price > 0),
 Baggage_Allowance_Kg DECIMAL(5,2) NOT NULL CHECK (Baggage_Allowance_Kg >= 0),
 Cancellation_Rule VARCHAR(255) NOT NULL
) ENGINE=InnoDB;

CREATE TABLE Aircraft (
 Aircraft_Reg_No VARCHAR(15) PRIMARY KEY,
 Aircraft_Model VARCHAR(80) NOT NULL,
 Total_Seating_Capacity SMALLINT NOT NULL CHECK (Total_Seating_Capacity > 0),
 Manufacture_Year SMALLINT NOT NULL CHECK (Manufacture_Year BETWEEN 1950 AND 2100)
) ENGINE=InnoDB;

CREATE TABLE Airport (
 Airport_Code CHAR(3) PRIMARY KEY CHECK (REGEXP_LIKE(Airport_Code, '^[A-Z]{3}$', 'c')),
 Airport_Name VARCHAR(120) NOT NULL,
 City VARCHAR(80) NOT NULL,
 Country VARCHAR(80) NOT NULL
) ENGINE=InnoDB;

CREATE TABLE Route (
 Route_ID BIGINT PRIMARY KEY,
 Origin_Airport_Code CHAR(3) NOT NULL,
 Destination_Airport_Code CHAR(3) NOT NULL,
 Distance_Km DECIMAL(8,2) NOT NULL CHECK (Distance_Km > 0),
 Estimated_Duration_Min SMALLINT NOT NULL CHECK (Estimated_Duration_Min > 0),
 UNIQUE (Origin_Airport_Code, Destination_Airport_Code),
 CHECK (Origin_Airport_Code <> Destination_Airport_Code),
 FOREIGN KEY (Origin_Airport_Code) REFERENCES Airport(Airport_Code),
 FOREIGN KEY (Destination_Airport_Code) REFERENCES Airport(Airport_Code)
) ENGINE=InnoDB;

CREATE TABLE Flight (
 Flight_ID BIGINT PRIMARY KEY,
 Flight_Number VARCHAR(10) NOT NULL,
 Departure_Date DATE NOT NULL,
 Departure_Time TIME NOT NULL,
 Arrival_Time TIME,
 Flight_Status VARCHAR(12) NOT NULL
 CHECK (Flight_Status IN ('Scheduled','Delayed','Departed','Landed','Cancelled')),
 Route_ID BIGINT NOT NULL,
 Aircraft_Reg_No VARCHAR(15) NOT NULL,
 UNIQUE (Flight_Number, Departure_Date, Departure_Time),
 FOREIGN KEY (Route_ID) REFERENCES Route(Route_ID),
 FOREIGN KEY (Aircraft_Reg_No) REFERENCES Aircraft(Aircraft_Reg_No)
) ENGINE=InnoDB;

CREATE TABLE Ticket (
 Ticket_No VARCHAR(20) PRIMARY KEY,
 Booking_ID VARCHAR(12) NOT NULL,
 Passenger_ID BIGINT NOT NULL,


 Flight_ID BIGINT NOT NULL,
 Fare_Class_ID INT NOT NULL,
 Seat_Number VARCHAR(8),
 Ticket_Status VARCHAR(12) NOT NULL
 CHECK (Ticket_Status IN ('Confirmed','Waitlisted','Cancelled')),
 FOREIGN KEY (Booking_ID) REFERENCES Booking(Booking_ID),
 FOREIGN KEY (Passenger_ID) REFERENCES Passenger(Passenger_ID),
 FOREIGN KEY (Flight_ID) REFERENCES Flight(Flight_ID),
 FOREIGN KEY (Fare_Class_ID) REFERENCES Fare_Class(Fare_Class_ID)
) ENGINE=InnoDB;

CREATE TABLE Baggage (
 Ticket_No VARCHAR(20) NOT NULL,
 Baggage_Seq_No SMALLINT NOT NULL,
 Weight_Kg DECIMAL(5,2) NOT NULL CHECK (Weight_Kg > 0),
 Baggage_Type VARCHAR(12) NOT NULL CHECK (Baggage_Type IN ('Checked-In','Cabin')),
 Tag_Number VARCHAR(30) NOT NULL UNIQUE,
 PRIMARY KEY (Ticket_No, Baggage_Seq_No),
 FOREIGN KEY (Ticket_No) REFERENCES Ticket(Ticket_No)
) ENGINE=InnoDB;

CREATE TABLE Crew (
 Crew_ID BIGINT PRIMARY KEY,
 Full_Name VARCHAR(120) NOT NULL,
 `Role` VARCHAR(20) NOT NULL CHECK (`Role` IN ('Pilot','Co-Pilot','Cabin Crew')),
 License_Number VARCHAR(40),
 Contact_Number VARCHAR(20) NOT NULL,
 CHECK (`Role` = 'Cabin Crew' OR License_Number IS NOT NULL)
) ENGINE=InnoDB;

CREATE TABLE Crew_Assignment (
 Flight_ID BIGINT NOT NULL,
 Crew_ID BIGINT NOT NULL,
 Role_On_Flight VARCHAR(25) NOT NULL
 CHECK (Role_On_Flight IN ('Pilot-in-Command','Co-Pilot','Cabin Crew')),
 Assignment_Date DATE NOT NULL,
 PRIMARY KEY (Flight_ID, Crew_ID),
 FOREIGN KEY (Flight_ID) REFERENCES Flight(Flight_ID),
 FOREIGN KEY (Crew_ID) REFERENCES Crew(Crew_ID)
) ENGINE=InnoDB;
CREATE UNIQUE INDEX uq_flight_seat ON Ticket(Flight_ID, Seat_Number);
INSERT INTO Passenger VALUES
 (1001,'Aarav','Sharma','2004-05-12','Male','P1234567','aarav@example.com'),
 (1002,'Meera','Kapoor','2003-09-21','Female',NULL,'meera@example.com');
INSERT INTO Passenger_Phone VALUES
 (1001,'9876500001'), (1001,'9876500002'), (1002,'9876500003');
INSERT INTO Booking VALUES
 ('PNR100000001',1001,'2026-11-01 10:30:00','Confirmed','One-Way'),
 ('PNR100000002',1002,'2026-11-02 12:00:00','Waitlisted','Round-Trip');
INSERT INTO Payment VALUES
 (5001,'PNR100000001',6500.00,'UPI','Success','2026-11-01 10:31:00'),
 (5002,'PNR100000002',12000.00,'Card','Pending',NULL);
INSERT INTO Fare_Class VALUES
 (1,'Saver',5500.00,15.00,'Cancellation fee applies'),
 (2,'Flexi',9000.00,25.00,'Reduced cancellation fee');
INSERT INTO Aircraft VALUES
 ('VT-IGX','Airbus A320neo',186,2022);
INSERT INTO Airport VALUES
 ('DEL','Indira Gandhi International Airport','Delhi','India'),
 ('BOM','Chhatrapati Shivaji Maharaj International Airport','Mumbai','India');
INSERT INTO Route VALUES
 (7001,'DEL','BOM',1148.00,135);
INSERT INTO Flight VALUES
 (8001,'6E201', '2026-11-20','09:00','11:15','Scheduled',7001,'VT-IGX');
INSERT INTO Ticket VALUES
 ('TKT900001','PNR100000001',1001,8001,1,'12A','Confirmed'),
 ('TKT900002','PNR100000002',1002,8001,2,NULL,'Waitlisted');
INSERT INTO Baggage VALUES
 ('TKT900001',1,12.50,'Checked-In','BG10001'),
 ('TKT900001',2,4.00,'Cabin','BG10002');
INSERT INTO Crew VALUES
 (3001,'Rohan Mehta','Pilot','LIC-P-3001','9811100001'),
 (3002,'Ananya Rao','Cabin Crew',NULL,'9811100002');
INSERT INTO Crew_Assignment VALUES
 (8001,3001,'Pilot-in-Command','2026-11-19'),
 (8001,3002,'Cabin Crew','2026-11-19');


USE indigo_viva_ready;
DELIMITER $$
CREATE PROCEDURE flight_list(IN p_flight BIGINT)
BEGIN
  DECLARE done BOOLEAN DEFAULT FALSE;
  DECLARE t VARCHAR(20);
  DECLARE seat VARCHAR(8);
  DECLARE st VARCHAR(12);
  DECLARE roster LONGTEXT DEFAULT '';
  DECLARE cur CURSOR FOR
    SELECT Ticket_No, Seat_Number, Ticket_Status FROM Ticket
    WHERE Flight_ID = p_flight AND Ticket_Status <> 'Cancelled'
    ORDER BY Ticket_No;
  DECLARE CONTINUE HANDLER FOR NOT FOUND SET done = TRUE;
  DECLARE EXIT HANDLER FOR SQLEXCEPTION RESIGNAL;
  OPEN cur;
  scan_rows: LOOP
    FETCH cur INTO t, seat, st;
    IF done THEN LEAVE scan_rows; END IF;
    SET roster = CONCAT_WS(', ', NULLIF(roster,''),
      CONCAT(t, ' ', IF(st = 'Waitlisted', 'WAIT',
                           COALESCE(seat,'UNASSIGNED'))));
  END LOOP;
  CLOSE cur;
  SELECT COALESCE(NULLIF(roster,''),'No active tickets') AS roster;
END$$


-- 2. Payment reconciliation

CREATE PROCEDURE payment_review()
BEGIN
  DECLARE done BOOLEAN DEFAULT FALSE;
  DECLARE st VARCHAR(10);
  DECLARE amt DECIMAL(10,2);
  DECLARE paid INT DEFAULT 0;
  DECLARE other_rows INT DEFAULT 0;
  DECLARE total DECIMAL(18,2) DEFAULT 0;
  DECLARE cur CURSOR FOR
    SELECT Payment_Status, Amount_Paid FROM Payment
    ORDER BY Payment_ID;
  DECLARE CONTINUE HANDLER FOR NOT FOUND SET done = TRUE;
  DECLARE EXIT HANDLER FOR SQLEXCEPTION RESIGNAL;
  OPEN cur;
  scan_rows: LOOP
    FETCH cur INTO st, amt;
    IF done THEN LEAVE scan_rows; END IF;
    IF st = 'Success' THEN
      SET paid = paid + 1, total = total + amt;
    ELSE
      SET other_rows = other_rows + 1;
    END IF;
  END LOOP;
  CLOSE cur;
  SELECT paid, other_rows, total AS collected_inr;
END$$


-- 3. Baggage allowance review

CREATE PROCEDURE bag_review(IN p_ticket VARCHAR(20),
  OUT p_weight DECIMAL(12,2), OUT p_limit DECIMAL(5,2))
BEGIN
  DECLARE EXIT HANDLER FOR NOT FOUND
    SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Unknown ticket';
  DECLARE EXIT HANDLER FOR SQLEXCEPTION RESIGNAL;
  SELECT COALESCE(SUM(b.Weight_Kg),0), f.Baggage_Allowance_Kg
    INTO p_weight, p_limit
  FROM Ticket t JOIN Fare_Class f
    ON f.Fare_Class_ID = t.Fare_Class_ID
  LEFT JOIN Baggage b ON b.Ticket_No = t.Ticket_No
  WHERE t.Ticket_No = p_ticket
  GROUP BY t.Ticket_No, f.Baggage_Allowance_Kg;
END$$


-- 4. Mark a flight delayed

CREATE PROCEDURE mark_delayed(IN p_id BIGINT, OUT p_rows INT)
BEGIN
  DECLARE EXIT HANDLER FOR SQLEXCEPTION
  BEGIN
    SET p_rows = 0;
    RESIGNAL;
  END;
  UPDATE Flight SET Flight_Status = 'Delayed'
    WHERE Flight_ID = p_id AND Flight_Status = 'Scheduled';
  SET p_rows = ROW_COUNT();
  IF p_rows = 0 THEN
    SIGNAL SQLSTATE '45000'
      SET MESSAGE_TEXT = 'Flight missing or not scheduled';
  END IF;
END$$


-- 5. Excess baggage in kilograms

CREATE FUNCTION excess_kg(p_kg DECIMAL(12,2), p_cap DECIMAL(5,2))
RETURNS DECIMAL(12,2) DETERMINISTIC NO SQL
BEGIN
  IF p_kg IS NULL OR p_cap IS NULL OR p_kg < 0 OR p_cap < 0 THEN
    SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Invalid weight';
  END IF;
  RETURN GREATEST(p_kg - p_cap, 0);
END$$


-- 6. Base fare by booking

CREATE FUNCTION booking_fare(p_pnr VARCHAR(12))
RETURNS DECIMAL(18,2) NOT DETERMINISTIC READS SQL DATA
BEGIN
  DECLARE v_total DECIMAL(18,2);
  DECLARE EXIT HANDLER FOR NOT FOUND
    SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Unknown booking';
  SELECT COALESCE(SUM(f.Base_Price),0) INTO v_total
  FROM Booking b LEFT JOIN Ticket t
    ON t.Booking_ID = b.Booking_ID AND t.Ticket_Status <> 'Cancelled'
  LEFT JOIN Fare_Class f ON f.Fare_Class_ID = t.Fare_Class_ID
  WHERE b.Booking_ID = p_pnr
  GROUP BY b.Booking_ID;
  RETURN v_total;
END$$


-- 7. Baggage acceptance check

CREATE TRIGGER check_bag BEFORE INSERT ON Baggage
FOR EACH ROW
BEGIN
  DECLARE st VARCHAR(12);
  DECLARE used_kg DECIMAL(12,2);
  DECLARE cap DECIMAL(5,2);
  DECLARE EXIT HANDLER FOR NOT FOUND
    SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Unknown ticket';
  SELECT Ticket_Status INTO st FROM Ticket
    WHERE Ticket_No = NEW.Ticket_No FOR UPDATE;
  IF st <> 'Confirmed' THEN
    SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Ticket not confirmed';
  END IF;
  CALL bag_review(NEW.Ticket_No, used_kg, cap);
  IF NEW.Weight_Kg IS NULL OR NEW.Weight_Kg <= 0
     OR excess_kg(used_kg + NEW.Weight_Kg, cap) > 0 THEN
    SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Invalid bag weight';
  END IF;
END$$


-- 8. Booking confirmation check

CREATE TRIGGER check_confirmation BEFORE UPDATE ON Booking
FOR EACH ROW
BEGIN
  IF NEW.Booking_Status = 'Confirmed'
     AND OLD.Booking_Status <> 'Confirmed' THEN
    IF NOT EXISTS (SELECT 1 FROM Payment
      WHERE Booking_ID = NEW.Booking_ID AND Payment_Status='Success')
    THEN
      SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Payment required';
    END IF;
    IF NOT EXISTS (SELECT 1 FROM Ticket
      WHERE Booking_ID = NEW.Booking_ID AND Ticket_Status<>'Cancelled')
    THEN
      SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Active ticket required';
    END IF;
  END IF;
END$$
DELIMITER ;
