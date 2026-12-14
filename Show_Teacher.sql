USE indigo_viva_ready;

-- One row per ticket on flight 6E201. Each sample booking has one ticket.
SELECT p.First_Name AS Passenger, f.Flight_Number AS Flight,
       COALESCE(t.Seat_Number, 'Waiting') AS Seat,
       pay.Payment_Status AS Payment,
       CASE WHEN pay.Payment_Status = 'Success' THEN pay.Amount_Paid ELSE 0 END AS Collected_INR,
       COALESCE(b.kg, 0) AS Bags_kg, fc.Baggage_Allowance_Kg AS Limit_kg,
       excess_kg(COALESCE(b.kg, 0), fc.Baggage_Allowance_Kg) AS Extra_kg
FROM Ticket t
JOIN Passenger p USING (Passenger_ID)
JOIN Flight f USING (Flight_ID)
JOIN Payment pay USING (Booking_ID)
JOIN Fare_Class fc USING (Fare_Class_ID)
LEFT JOIN (SELECT Ticket_No, SUM(Weight_Kg) AS kg FROM Baggage GROUP BY Ticket_No) b USING (Ticket_No)
WHERE t.Flight_ID = 8001 AND t.Ticket_Status <> 'Cancelled'
ORDER BY t.Ticket_No;
