-- Run on a fresh connection. All changes below are rolled back.
USE indigo_viva_ready;
SHOW TABLES;
SELECT COUNT(*) AS foreign_keys FROM information_schema.referential_constraints
WHERE constraint_schema=DATABASE();
SELECT ROUTINE_TYPE, ROUTINE_NAME FROM information_schema.routines
WHERE routine_schema=DATABASE() ORDER BY 1,2;
SELECT trigger_name, event_manipulation FROM information_schema.triggers
WHERE trigger_schema=DATABASE();

SELECT p.Passenger_ID, p.First_Name, ph.Phone_Number
FROM Passenger p LEFT JOIN Passenger_Phone ph USING (Passenger_ID)
ORDER BY p.Passenger_ID, ph.Phone_Number;

SELECT b.Booking_ID, p.First_Name, p.Last_Name, pay.Amount_Paid, pay.Payment_Status
FROM Booking b JOIN Passenger p USING (Passenger_ID)
JOIN Payment pay USING (Booking_ID) ORDER BY b.Booking_ID;

SELECT t.Ticket_No, f.Flight_Number, f.Departure_Date,
       ao.City AS Origin, ad.City AS Destination, fc.Class_Name
FROM Ticket t JOIN Flight f USING (Flight_ID) JOIN Route r USING (Route_ID)
JOIN Airport ao ON ao.Airport_Code=r.Origin_Airport_Code
JOIN Airport ad ON ad.Airport_Code=r.Destination_Airport_Code
JOIN Fare_Class fc USING (Fare_Class_ID) ORDER BY t.Ticket_No;

SELECT t.Ticket_No, b.Baggage_Seq_No, b.Weight_Kg, b.Baggage_Type
FROM Ticket t LEFT JOIN Baggage b USING (Ticket_No)
ORDER BY t.Ticket_No, b.Baggage_Seq_No;

SELECT f.Flight_Number, c.Full_Name, ca.Role_On_Flight
FROM Crew_Assignment ca JOIN Flight f USING (Flight_ID)
JOIN Crew c USING (Crew_ID) ORDER BY ca.Crew_ID;

SELECT Payment_Status, COUNT(*) AS payments, SUM(Amount_Paid) AS amount_inr
FROM Payment GROUP BY Payment_Status ORDER BY Payment_Status;

SELECT COUNT(*) AS orphan_tickets FROM Ticket t
LEFT JOIN Booking b USING (Booking_ID) WHERE b.Booking_ID IS NULL;

-- Demonstrations. Run in order in the same session.

-- Flight seat list
CALL flight_list(8001);
-- Expected: roster | TKT900001 12A, TKT900002 WAIT

-- Payment reconciliation
CALL payment_review();
-- Expected: paid    other_rows    collected_inr | 1       1             6500.00

-- Baggage allowance review
CALL bag_review('TKT900001', @kg, @lim);
SELECT @kg AS weight_kg, @lim AS allowance_kg;
-- Expected: weight_kg    allowance_kg | 16.50        15.00

-- Mark a flight delayed
START TRANSACTION;
CALL mark_delayed(8001, @n);
SELECT @n AS changed, Flight_Status FROM Flight WHERE Flight_ID=8001;
ROLLBACK;
-- Expected: changed    Flight_Status | 1          Delayed

-- Excess baggage in kilograms
CALL bag_review('TKT900001', @kg, @lim);
SELECT excess_kg(@kg,@lim) AS excess, excess_kg(10,15) AS within_limit;
-- Expected: excess    within_limit | 1.50      0.00

-- Base fare by booking
SELECT Booking_ID, booking_fare(Booking_ID) AS base_inr
FROM Booking ORDER BY Booking_ID;
-- Expected: Booking_ID       base_inr | PNR100000001     5500.00 | PNR100000002     9000.00

-- Baggage acceptance check
START TRANSACTION;
UPDATE Baggage SET Weight_Kg=2 WHERE Ticket_No='TKT900001' AND Baggage_Seq_No=2;
INSERT INTO Baggage VALUES ('TKT900001',3,0.50,'Cabin','BG10003');
SELECT SUM(Weight_Kg) AS kg FROM Baggage WHERE Ticket_No='TKT900001';
ROLLBACK;
-- Expected: kg | 15.00

-- Booking confirmation check
START TRANSACTION;
UPDATE Payment SET Payment_Status='Success', Payment_Date=NOW()
WHERE Payment_ID=5002;
UPDATE Booking SET Booking_Status='Confirmed'
WHERE Booking_ID='PNR100000002';
SELECT Booking_Status FROM Booking WHERE Booking_ID='PNR100000002';
ROLLBACK;
-- Expected: Booking_Status | Confirmed

-- Optional tests. Uncomment one at a time after the demonstrations.
-- CALL flight_list(9999); -- No active tickets
-- -- An empty Payment table returns 0, 0, 0.00.
-- CALL bag_review('BAD', @kg, @lim); -- Unknown ticket
-- CALL mark_delayed(9999, @n); -- Flight missing or not scheduled
-- SELECT excess_kg(-1,15); -- Invalid weight
-- SELECT booking_fare('BAD'); -- Unknown booking
-- INSERT INTO Baggage VALUES ('TKT900001',3,0.50,'Cabin','BG10003');
-- -- Invalid bag weight on the original 16.50 kg sample
-- UPDATE Booking SET Booking_Status='Confirmed'
-- WHERE Booking_ID='PNR100000002'; -- Payment required after rollback
