create database HotelRezervation

CREATE TABLE HOTELS(
    Id INT IDENTITY PRIMARY KEY,
    HotelName NVARCHAR(100),
    HotelStar NVARCHAR(100),
    HotelCity NVARCHAR(100),
    HotelLocation NVARCHAR(100)
);

drop table HOTELS
INSERT INTO HOTELS (HotelName, HotelStar, HotelLocation)
VALUES
('Hilton Baku', '5', 'Bakı, Neftçilər Prospekti'),
('Fairmont Flame Towers', '5', 'Bakı, Flame Towers'),
('Qafqaz Riverside Hotel', '4', 'Qəbələ, Riverside');


CREATE TABLE ROOMS(
    Id INT IDENTITY PRIMARY KEY,
    RoomNumber NVARCHAR(100) NOT NULL,
    RoomType NVARCHAR(100) NOT NULL,
    Capacity INT NOT NULL,
    BedNumber INT NOT NULL,
    HotelId INT NOT NULL,
    FOREIGN KEY (HotelId) REFERENCES HOTELS(Id)
);

INSERT INTO ROOMS (RoomNumber, RoomType, Capacity, BedNumber, HotelId)
VALUES
('101', 'Standard', 2, 1, 1), 
('102', 'Deluxe', 3, 2, 1),
('401', 'Suite', 4, 2, 2),   
('402', 'King Suite', 2, 1, 2),
('210', 'Standard', 2, 1, 3); 



CREATE TABLE GUESTS(
    Id INT IDENTITY PRIMARY KEY,
    UserName NVARCHAR(100),
    Surname NVARCHAR(100),
    PHONE NVARCHAR(100),
    PassportNumber NVARCHAR(100)
);
INSERT INTO GUESTS (UserName, Surname, PHONE, PassportNumber)
VALUES
('Elvin', 'Mammadov', '+994501234567', 'AZE123456'),
('Aysel', 'Huseynova', '+994557778899', 'AZE998877'),
('Kamran', 'Aliyev', '+994703456789', 'AZE112233');

CREATE TABLE REZERVATIONS(
    Id INT IDENTITY PRIMARY KEY,
    GuestId INT NOT NULL,
    RoomId INT NOT NULL,
    CheckInDate DATE NOT NULL,
    CheckOutDate DATE NOT NULL,
    TotalPrice DECIMAL(10,2) NULL,
    Note NVARCHAR(300) NULL,  

    FOREIGN KEY (GuestId) REFERENCES GUESTS(Id),
    FOREIGN KEY (RoomId) REFERENCES ROOMS(Id)
);
INSERT INTO REZERVATIONS (GuestId, RoomId, CheckInDate, CheckOutDate, TotalPrice, Note)
VALUES
(1, 1, '2025-01-10', '2025-01-15', 750.00, 'Dəniz mənzərəli otaq istəyir'),
(2, 3, '2025-02-05', '2025-02-10', 1200.00, 'Gec check-in olacaq'),
(3, 4, '2025-03-20', '2025-03-25', 1500.00, 'Uşağa əlavə yataq istəyir');


CREATE TABLE HotelServices(
    Id INT IDENTITY PRIMARY KEY,
    ServiceName NVARCHAR(100),
    ServicePrice DECIMAL(10,2),
    HotelId INT NOT NULL,
    FOREIGN KEY (HotelId) REFERENCES HOTELS(Id)
);

INSERT INTO HotelServices (ServiceName, ServicePrice, HotelId)
VALUES
('Breakfast', 25.00, 1),   
('Spa Access', 80.00, 1),
('Airport Transfer', 40.00, 1),

('Breakfast', 30.00, 2),   
('VIP Spa', 120.00, 2),

('Breakfast', 15.00, 3),  
('Laundry', 10.00, 3);


CREATE TABLE ReservationServices(
    Id INT IDENTITY PRIMARY KEY,
    HotelServiceId INT NOT NULL,
    ReservationId INT NOT NULL,
    Quantity INT NOT NULL,

    FOREIGN KEY (HotelServiceId) REFERENCES HotelServices(Id),
    FOREIGN KEY (ReservationId) REFERENCES REZERVATIONS(Id)
);

INSERT INTO ReservationServices (HotelServiceId, ReservationId, Quantity)
VALUES
(1, 1, 3),   
(2, 1, 1),  

(4, 2, 5),   

(7, 3, 2),  
(6, 3, 4);   





select * from HOTELS

select * from ROOMS

select * from GUESTS





CREATE PROCEDURE GetHotelsByStar
    @MinStar INT
AS
BEGIN
    SELECT *
    FROM HOTELS
  WHERE CAST(HotelStar AS INT) >= @MinStar;
END;

Exec GetHotelsByStar 4



CREATE FUNCTION Count_List (@BeddCount int=3)
RETURNS int
AS
BEGIN
    DECLARE @count int;
   Select @count=Count(*) from ROOMS r Where r.BedNumber>@BeddCount
    RETURN @count;
END;


SELECT dbo.Count_List(3);




SELECT 
    r.Id,
    r.Capacity,
    r.RoomType,
    r.RoomNumber,
    h.HotelName
FROM ROOMS r
JOIN HOTELS h 
    ON h.Id = r.HotelId
ORDER BY r.Id;




SELECT 
h.Id,
 h.HotelName,hs.ServiceName,hs.ServicePrice
FROM HotelServices hs
JOIN HOTELS h 
    ON h.Id = hs.HotelId
ORDER BY h.Id;







SELECT 
    g.UserName,
    g.Surname,
    h.HotelName,
    r.RoomNumber,
    r.RoomType,
    rs.CheckInDate,
    rs.CheckOutDate,
    rs.TotalPrice
FROM REZERVATIONS rs
JOIN GUESTS g
    ON g.Id = rs.GuestId
JOIN ROOMS r
    ON r.Id = rs.RoomId
JOIN HOTELS h
    ON h.Id = r.HotelId
    Where r.Capacity>5
ORDER BY g.UserName, rs.CheckInDate;











SELECT 
    g.UserName,
    g.Surname,
    h.HotelName,
    r.RoomNumber,
    r.RoomType,
    hs.ServiceName,
    rs.Quantity,
    rez.CheckInDate,
    rez.CheckOutDate
FROM GUESTS g
JOIN REZERVATIONS rez
    ON rez.GuestId = g.Id
JOIN ROOMS r
    ON r.Id = rez.RoomId
JOIN HOTELS h
    ON h.Id = r.HotelId
LEFT JOIN ReservationServices rs
    ON rs.ReservationId = rez.Id
LEFT JOIN HotelServices hs
    ON hs.Id = rs.HotelServiceId
WHERE g.UserName = 'Kamran'
ORDER BY rez.CheckInDate;
