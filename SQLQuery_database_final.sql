CREATE DATABASE DowntownGaming;
USE DowntownGaming;

CREATE TABLE Person (
    PersonID INT PRIMARY KEY,
    Name VARCHAR(60) NOT NULL,
    CNIC CHAR(15) NOT NULL UNIQUE,
    Gender CHAR(1) NOT NULL CHECK (Gender IN ('M','F')),
    Dob DATE NOT NULL,
    Telephone VARCHAR(15) NOT NULL,
    Email VARCHAR(80) UNIQUE,
    Address VARCHAR(100),
    City VARCHAR(40) DEFAULT 'Lahore'
);

CREATE TABLE Membership (
    MembershipID INT PRIMARY KEY,
    Name VARCHAR(40) NOT NULL UNIQUE,
    Tier VARCHAR(15) NOT NULL,
    MonthlyCost DECIMAL(8,2) NOT NULL CHECK (MonthlyCost>0),
    DiscountPct DECIMAL(5,2) CHECK (DiscountPct BETWEEN 0 AND 100),
    FreeHours INT DEFAULT 0,
    PriorityBooking BIT DEFAULT 0,
    MaxSessionLength INT,
    DaysValid INT DEFAULT 30,
    IsActive BIT DEFAULT 1
);

CREATE TABLE Customer (
    PersonID INT PRIMARY KEY,
    GamerTag VARCHAR(30) NOT NULL UNIQUE,
    LoyaltyPoints INT DEFAULT 0 CHECK (LoyaltyPoints>=0),
    Wallet DECIMAL(10,2) DEFAULT 0 CHECK (Wallet>=0),
    MembershipID INT,
    FOREIGN KEY (PersonID) REFERENCES Person(PersonID) ON DELETE CASCADE,
    FOREIGN KEY (MembershipID) REFERENCES Membership(MembershipID)
);


CREATE TABLE Employee (
    PersonID INT PRIMARY KEY,
    EmployeeID INT NOT NULL UNIQUE,
    Role VARCHAR(25) NOT NULL,
    Salary DECIMAL(10,2) NOT NULL CHECK (Salary>0),
    Shift VARCHAR(10) NOT NULL,
    HireDate DATE NOT NULL,
    Supervisor INT,
    EmployeeType VARCHAR(15) DEFAULT 'Full-Time',
    IsActive BIT DEFAULT 1,
    FOREIGN KEY (PersonID) REFERENCES Person(PersonID) ON DELETE CASCADE,
    FOREIGN KEY (Supervisor) REFERENCES Employee(PersonID)
);


CREATE TABLE Manager (
    PersonID INT PRIMARY KEY,
    FOREIGN KEY (PersonID) REFERENCES Employee(PersonID) ON DELETE CASCADE
);

CREATE TABLE Cashier (
    PersonID INT PRIMARY KEY,
    Shift VARCHAR(10),
    HireDate DATE,
    FOREIGN KEY (PersonID) REFERENCES Employee(PersonID) ON DELETE CASCADE
);

CREATE TABLE FloorAttendant (
    PersonID INT PRIMARY KEY,
    FOREIGN KEY (PersonID) REFERENCES Employee(PersonID) ON DELETE CASCADE
);


CREATE TABLE CafeStaff (
    PersonID INT PRIMARY KEY,
    FOREIGN KEY (PersonID) REFERENCES Employee(PersonID) ON DELETE CASCADE
);


CREATE TABLE Technician (
    PersonID INT PRIMARY KEY,
    FOREIGN KEY (PersonID) REFERENCES Employee(PersonID) ON DELETE CASCADE
);


CREATE TABLE TournamentReferee (
    PersonID INT PRIMARY KEY,
    FOREIGN KEY (PersonID) REFERENCES Employee(PersonID) ON DELETE CASCADE
);


CREATE TABLE Zone (
    ZoneID INT PRIMARY KEY,
    Name VARCHAR(40) NOT NULL UNIQUE,
    ZoneType VARCHAR(20) NOT NULL,
    Floor INT NOT NULL,
    Capacity INT NOT NULL CHECK (Capacity>0)
);

CREATE TABLE GamingStation (
    StationID INT PRIMARY KEY,
    ZoneID INT NOT NULL,
    Code VARCHAR(10) NOT NULL UNIQUE,
    StationType VARCHAR(20) NOT NULL,
    Status VARCHAR(15) DEFAULT 'Available',
    HourlyCost DECIMAL(8,2) NOT NULL CHECK (HourlyCost>0),
    PurchaseDate DATE,
    PurchaseCost DECIMAL(10,2) CHECK (PurchaseCost>0),
    Specifications VARCHAR(100),
    FOREIGN KEY (ZoneID) REFERENCES Zone(ZoneID)
);


CREATE TABLE Game (
    GameID INT PRIMARY KEY,
    Title VARCHAR(60) NOT NULL UNIQUE,
    Platform VARCHAR(20) NOT NULL,
    Publisher VARCHAR(40),
    YearReleased INT,
    AgeRating INT,
    Multiplayer BIT DEFAULT 0,
    MaxPlayers INT DEFAULT 1,
    LicenseCost DECIMAL(10,2) CHECK (LicenseCost>0)
);


CREATE TABLE StationGames (
    StationID INT,
    GameID INT,
    LicenseKey VARCHAR(30) UNIQUE,
    MediaID VARCHAR(15),
    Version VARCHAR(10),
    DiskSpace FLOAT,
    LastUpdated DATETIME,
    PRIMARY KEY (StationID, GameID),
    FOREIGN KEY (StationID) REFERENCES GamingStation(StationID),
    FOREIGN KEY (GameID) REFERENCES Game(GameID)
);

CREATE TABLE Booking (
    BookingID INT PRIMARY KEY,
    CustomerID INT NOT NULL,
    BookingTime DATETIME NOT NULL,
    Duration INT NOT NULL CHECK (Duration>0),
    SlotID INT,
    Deposit DECIMAL(8,2) DEFAULT 0,
    PaidStatus VARCHAR(10) DEFAULT 'Pending',
    SpecialReq VARCHAR(100),
    FOREIGN KEY (CustomerID) REFERENCES Customer(PersonID)
);

CREATE TABLE Booking_Station (
    BookingID INT,
    StationID INT,
    PRIMARY KEY (BookingID, StationID),
    FOREIGN KEY (BookingID) REFERENCES Booking(BookingID),
    FOREIGN KEY (StationID) REFERENCES GamingStation(StationID)
);

CREATE TABLE Session (
    SessionID INT PRIMARY KEY,
    CustomerID INT NOT NULL,
    StationID INT NOT NULL,
    StartTime DATETIME NOT NULL,
    EndTime DATETIME,
    Duration INT,
    RateApplied DECIMAL(8,2) CHECK (RateApplied>0),
    Discount DECIMAL(8,2) DEFAULT 0,
    Total DECIMAL(10,2),
    Status VARCHAR(10) DEFAULT 'Active',
    Mode VARCHAR(10),
    CHECK (EndTime > StartTime),
    FOREIGN KEY (CustomerID) REFERENCES Customer(PersonID),
    FOREIGN KEY (StationID) REFERENCES GamingStation(StationID)
);

CREATE TABLE Payment (
    PaymentID INT PRIMARY KEY,
    SessionID INT NOT NULL,
    Amount DECIMAL(10,2) NOT NULL CHECK (Amount>0),
    PaymentMethod VARCHAR(15) NOT NULL,
    PaymentDate DATETIME,
    Status VARCHAR(10) DEFAULT 'Paid',
    RefNum VARCHAR(20) UNIQUE,
    CardID VARCHAR(10),
    FOREIGN KEY (SessionID) REFERENCES Session(SessionID)
);


CREATE TABLE Food (
    FoodID INT PRIMARY KEY,
    Name VARCHAR(40) NOT NULL UNIQUE,
    Category VARCHAR(20),
    Price DECIMAL(8,2) NOT NULL CHECK (Price>0),
    CostPrice DECIMAL(8,2) CHECK (CostPrice>0),
    Stock INT DEFAULT 0 CHECK (Stock>=0),
    Available BIT DEFAULT 1,
    Vegetarian BIT DEFAULT 0,
    CookingTime INT
);

CREATE TABLE FoodOrder (
    OrderID INT PRIMARY KEY,
    SessionID INT,
    OrderDate DATETIME NOT NULL,
    Status VARCHAR(10) DEFAULT 'Pending',
    SubTotal DECIMAL(10,2),
    Discount DECIMAL(8,2) DEFAULT 0,
    Tax DECIMAL(8,2),
    Total DECIMAL(10,2),
    FOREIGN KEY (SessionID) REFERENCES Session(SessionID)
);


CREATE TABLE FoodOrderItem (
    ItemID INT PRIMARY KEY,
    OrderID INT NOT NULL,
    FoodID INT NOT NULL,
    Quantity INT NOT NULL CHECK (Quantity>0),
    UnitPrice DECIMAL(8,2) NOT NULL,
    Discount DECIMAL(8,2) DEFAULT 0,
    Total DECIMAL(10,2),
    UNIQUE (OrderID, FoodID),
    FOREIGN KEY (OrderID) REFERENCES FoodOrder(OrderID),
    FOREIGN KEY (FoodID) REFERENCES Food(FoodID)
);


CREATE TABLE Tournament (
    TournamentID INT PRIMARY KEY,
    Title VARCHAR(60) NOT NULL,
    GameID INT NOT NULL,
    ZoneID INT NOT NULL,
    OrgID INT NOT NULL,
    StartDate DATE,
    SignupDeadline DATE,
    EntryFee DECIMAL(8,2) CHECK (EntryFee>0),
    PrizeMoney DECIMAL(10,2),
    MaxPlayers INT,
    Status VARCHAR(12) DEFAULT 'Upcoming',
    Description VARCHAR(100),
    FOREIGN KEY (GameID) REFERENCES Game(GameID),
    FOREIGN KEY (ZoneID) REFERENCES Zone(ZoneID),
    FOREIGN KEY (OrgID) REFERENCES TournamentReferee(PersonID) ON DELETE CASCADE
);


CREATE TABLE Tournament_StationGame (
    TournamentID INT,
    StationID INT,
    GameID INT NOT NULL,
    PRIMARY KEY (TournamentID, StationID),
    FOREIGN KEY (TournamentID) REFERENCES Tournament(TournamentID) ON DELETE CASCADE,
    FOREIGN KEY (StationID, GameID) REFERENCES StationGames(StationID, GameID)
);


INSERT INTO Person VALUES
(1, 'Zain Mirza', '35202-1003571-2', 'M', '1999-08-17', '0343-4098086', 'zain.mirza1@example.com', 'House 263, Model Town', 'Sheikhupura'),
(2, 'Haris Malik', '35202-1007142-3', 'M', '1988-08-10', '0311-1702635', 'haris.malik2@example.com', 'House 203, Model Town', 'Sheikhupura'),
(3, 'Talha Malik', '35202-1010713-4', 'M', '2004-01-27', '0341-1999101', 'talha.malik3@example.com', 'House 19, DHA Phase 5', 'Lahore'),
(4, 'Mahnoor Khan', '35202-1014284-5', 'F', '1999-06-15', '0343-9709457', 'mahnoor.khan4@example.com', 'House 120, Valencia', 'Lahore'),
(5, 'Zain Khan', '35202-1017855-6', 'M', '2006-02-15', '0326-2395922', 'zain.khan5@example.com', 'House 131, Johar Town', 'Lahore'),
(6, 'Danish Sheikh', '35202-1021426-7', 'M', '1985-02-19', '0306-2808635', 'danish.sheikh6@example.com', 'House 149, Model Town', 'Lahore'),
(7, 'Ali Khan', '35202-1024997-8', 'M', '1991-04-02', '0336-7667674', 'ali.khan7@example.com', 'House 215, Bahria Town', 'Sheikhupura'),
(8, 'Sana Sheikh', '35202-1028568-9', 'F', '1995-02-10', '0320-7879512', 'sana.sheikh8@example.com', 'House 61, DHA Phase 5', 'Lahore'),
(9, 'Fahad Ahmed', '35202-1032139-1', 'M', '1985-01-15', '0332-4160583', 'fahad.ahmed9@example.com', 'House 230, Gulberg', 'Lahore'),
(10, 'Fahad Malik', '35202-1035710-2', 'M', '1998-11-13', '0306-8059107', 'fahad.malik10@example.com', 'House 109, Bahria Town', 'Lahore'),
(11, 'Asad Hashmi', '35202-1039281-3', 'M', '1994-01-07', '0316-2683304', 'asad.hashmi11@example.com', 'House 22, DHA Phase 5', 'Lahore'),
(12, 'Noor Sheikh', '35202-1042852-4', 'F', '1985-10-11', '0326-2231423', 'noor.sheikh12@example.com', 'House 39, Bahria Town', 'Lahore'),
(13, 'Umar Butt', '35202-1046423-5', 'M', '1985-10-12', '0329-8603570', 'umar.butt13@example.com', 'House 66, Gulberg', 'Lahore'),
(14, 'Asad Hashmi', '35202-1049994-6', 'M', '1989-07-06', '0314-4831637', 'asad.hashmi14@example.com', 'House 128, Valencia', 'Lahore'),
(15, 'Usman Mirza', '35202-1053565-7', 'M', '1991-11-13', '0339-2316974', 'usman.mirza15@example.com', 'House 216, Bahria Town', 'Lahore'),
(16, 'Fatima Khan', '35202-1057136-8', 'F', '2001-05-08', '0334-8060109', 'fatima.khan16@example.com', 'House 252, Johar Town', 'Kasur'),
(17, 'Usman Ahmed', '35202-1060707-9', 'M', '1989-04-16', '0349-2243864', 'usman.ahmed17@example.com', 'House 144, DHA Phase 5', 'Lahore'),
(18, 'Fahad Khan', '35202-1064278-1', 'M', '1987-05-14', '0333-2014276', 'fahad.khan18@example.com', 'House 24, DHA Phase 5', 'Lahore'),
(19, 'Saad Mirza', '35202-1067849-2', 'M', '2003-03-03', '0322-8555547', 'saad.mirza19@example.com', 'House 170, Valencia', 'Kasur'),
(20, 'Mahnoor Malik', '35202-1071420-3', 'F', '2003-01-01', '0335-6231214', 'mahnoor.malik20@example.com', 'House 18, Bahria Town', 'Sheikhupura'),
(21, 'Talha Ahmed', '35202-1074991-4', 'M', '2000-02-24', '0325-3291865', 'talha.ahmed21@example.com', 'House 38, Bahria Town', 'Lahore'),
(22, 'Danish Qureshi', '35202-1078562-5', 'M', '1986-12-24', '0315-6902796', 'danish.qureshi22@example.com', 'House 44, Valencia', 'Lahore'),
(23, 'Shayan Ahmed', '35202-1082133-6', 'M', '1998-01-28', '0339-1243815', 'shayan.ahmed23@example.com', 'House 196, Model Town', 'Sheikhupura'),
(24, 'Ayesha Hashmi', '35202-1085704-7', 'F', '1987-02-03', '0304-7983453', 'ayesha.hashmi24@example.com', 'House 170, Model Town', 'Sheikhupura'),
(25, 'Zain Chaudhry', '35202-1089275-8', 'M', '1999-09-03', '0348-1499790', 'zain.chaudhry25@example.com', 'House 159, Gulberg', 'Lahore'),
(26, 'Zain Khan', '35202-1092846-9', 'M', '1992-12-04', '0339-9158714', 'zain.khan26@example.com', 'House 131, Bahria Town', 'Lahore'),
(27, 'Hamza Malik', '35202-1096417-1', 'M', '2006-10-07', '0342-6746603', 'hamza.malik27@example.com', 'House 227, Model Town', 'Lahore'),
(28, 'Zara Raja', '35202-1099988-2', 'F', '2006-05-07', '0333-4593499', 'zara.raja28@example.com', 'House 197, DHA Phase 5', 'Sheikhupura'),
(29, 'Shayan Qureshi', '35202-1103559-3', 'M', '1991-03-05', '0335-1680692', 'shayan.qureshi29@example.com', 'House 33, Johar Town', 'Lahore'),
(30, 'Ahmed Chaudhry', '35202-1107130-4', 'M', '2000-05-07', '0336-9723738', 'ahmed.chaudhry30@example.com', 'House 253, Valencia', 'Lahore'),
(31, 'Fahad Hashmi', '35202-1110701-5', 'M', '1999-06-03', '0304-1696059', 'fahad.hashmi31@example.com', 'House 144, Gulberg', 'Lahore'),
(32, 'Maryam Hashmi', '35202-1114272-6', 'F', '1985-11-05', '0337-4186303', 'maryam.hashmi32@example.com', 'House 13, Wapda Town', 'Lahore'),
(33, 'Bilal Malik', '35202-1117843-7', 'M', '1986-11-04', '0331-9982380', 'bilal.malik33@example.com', 'House 189, Bahria Town', 'Lahore'),
(34, 'Bilal Chaudhry', '35202-1121414-8', 'M', '1993-03-23', '0307-9973269', 'bilal.chaudhry34@example.com', 'House 19, DHA Phase 5', 'Lahore'),
(35, 'Hamza Qureshi', '35202-1124985-9', 'M', '2002-12-17', '0349-3670804', 'hamza.qureshi35@example.com', 'House 202, Wapda Town', 'Lahore'),
(36, 'Fatima Raja', '35202-1128556-1', 'F', '1997-03-15', '0333-1112853', 'fatima.raja36@example.com', 'House 193, Gulberg', 'Sheikhupura'),
(37, 'Talha Mirza', '35202-1132127-2', 'M', '1995-08-11', '0311-3071718', 'talha.mirza37@example.com', 'House 110, DHA Phase 5', 'Lahore'),
(38, 'Ahmed Sheikh', '35202-1135698-3', 'M', '2002-06-09', '0305-9467783', 'ahmed.sheikh38@example.com', 'House 43, Bahria Town', 'Lahore'),
(39, 'Saad Mirza', '35202-1139269-4', 'M', '1998-05-16', '0303-2074695', 'saad.mirza39@example.com', 'House 220, Wapda Town', 'Lahore'),
(40, 'Hira Mirza', '35202-1142840-5', 'F', '1995-11-26', '0317-3494361', 'hira.mirza40@example.com', 'House 265, Valencia', 'Kasur');

INSERT INTO Person
(PersonID, Name, CNIC, Gender, Dob, Telephone, Email, Address, City)
VALUES
(41, 'Ahmed Raza', '35202-1146411-6', 'M', '2000-05-12', '03001234541', 'ahmed41@example.com', 'House 41, Lahore', 'Lahore'),
(42, 'Sara Malik', '35202-1149982-7', 'F', '2001-08-15', '03001234542', 'sara42@example.com', 'House 42, Lahore', 'Lahore'),
(43, 'Usman Ali', '35202-1153553-8', 'M', '1999-03-20', '03001234543', 'usman43@example.com', 'House 43, Lahore', 'Lahore'),
(44, 'Ayesha Noor', '35202-1157124-9', 'F', '2002-11-10', '03001234544', 'ayesha44@example.com', 'House 44, Lahore', 'Lahore'),
(45, 'Bilal Ahmed', '35202-1160695-1', 'M', '1998-07-25', '03001234545', 'bilal45@example.com', 'House 45, Lahore', 'Lahore'),
(46, 'Hira Khan', '35202-1164266-2', 'F', '2000-09-18', '03001234546', 'hira46@example.com', 'House 46, Lahore', 'Lahore'),
(47, 'Hamza Sheikh', '35202-1167837-3', 'M', '2001-04-14', '03001234547', 'hamza47@example.com', 'House 47, Lahore', 'Lahore'),
(48, 'Fatima Ali', '35202-1171408-4', 'F', '1999-12-05', '03001234548', 'fatima48@example.com', 'House 48, Lahore', 'Lahore'),
(49, 'Danish Malik', '35202-1174979-5', 'M', '2002-02-22', '03001234549', 'danish49@example.com', 'House 49, Lahore', 'Lahore'),
(50, 'Zara Ahmed', '35202-1178540-6', 'F', '2000-06-30', '03001234550', 'zara50@example.com', 'House 50, Lahore', 'Lahore');

INSERT INTO Person
(PersonID, Name, CNIC, Gender, Dob, Telephone, Email, Address, City)
VALUES
(51, 'Ali Raza', '35202-1182111-7', 'M', '1998-04-12', '03001234551', 'ali51@example.com', 'House 51, Lahore', 'Lahore'),
(52, 'Hassan Malik', '35202-1185682-8', 'M', '1999-07-15', '03001234552', 'hassan52@example.com', 'House 52, Lahore', 'Lahore'),
(53, 'Usman Sheikh', '35202-1189253-9', 'M', '1997-02-20', '03001234553', 'usman53@example.com', 'House 53, Lahore', 'Lahore'),
(54, 'Ayesha Khan', '35202-1192824-1', 'F', '2000-11-10', '03001234554', 'ayesha54@example.com', 'House 54, Lahore', 'Lahore'),
(55, 'Bilal Ahmed', '35202-1196395-2', 'M', '1996-07-25', '03001234555', 'bilal55@example.com', 'House 55, Lahore', 'Lahore'),
(56, 'Hamza Ali', '35202-1199966-3', 'M', '1998-09-18', '03001234556', 'hamza56@example.com', 'House 56, Lahore', 'Lahore'),
(57, 'Sara Noor', '35202-1203537-4', 'F', '2001-04-14', '03001234557', 'sara57@example.com', 'House 57, Lahore', 'Lahore'),
(58, 'Danish Khan', '35202-1207108-5', 'M', '1997-12-05', '03001234558', 'danish58@example.com', 'House 58, Lahore', 'Lahore'),
(59, 'Fatima Malik', '35202-1210679-6', 'F', '2000-02-22', '03001234559', 'fatima59@example.com', 'House 59, Lahore', 'Lahore'),
(60, 'Zain Ahmed', '35202-1214240-7', 'M', '1999-06-30', '03001234560', 'zain60@example.com', 'House 60, Lahore', 'Lahore'),
(61, 'Usman Raza', '35202-1217811-8', 'M', '1996-03-12', '03001234561', 'usman61@example.com', 'House 61, Lahore', 'Lahore'),
(62, 'Hira Malik', '35202-1221382-9', 'F', '1998-08-15', '03001234562', 'hira62@example.com', 'House 62, Lahore', 'Lahore'),
(63, 'Ahmed Ali', '35202-1224953-1', 'M', '1997-05-20', '03001234563', 'ahmed63@example.com', 'House 63, Lahore', 'Lahore'),
(64, 'Maryam Khan', '35202-1228524-2', 'F', '2000-10-10', '03001234564', 'maryam64@example.com', 'House 64, Lahore', 'Lahore'),
(65, 'Talha Sheikh', '35202-1232095-3', 'M', '1995-07-25', '03001234565', 'talha65@example.com', 'House 65, Lahore', 'Lahore'),
(66, 'Hamza Raza', '35202-1235666-4', 'M', '1998-09-18', '03001234566', 'hamza66@example.com', 'House 66, Lahore', 'Lahore'),
(67, 'Zara Ahmed', '35202-1239237-5', 'F', '2001-04-14', '03001234567', 'zara67@example.com', 'House 67, Lahore', 'Lahore'),
(68, 'Danish Ali', '35202-1242808-6', 'M', '1997-12-05', '03001234568', 'danish68@example.com', 'House 68, Lahore', 'Lahore'),
(69, 'Noor Fatima', '35202-1246379-7', 'F', '1999-02-22', '03001234569', 'noor69@example.com', 'House 69, Lahore', 'Lahore'),
(70, 'Saad Malik', '35202-1249940-8', 'M', '1996-06-30', '03001234570', 'saad70@example.com', 'House 70, Lahore', 'Lahore');

INSERT INTO Membership VALUES
(1, 'Bronze Plan 1', 'Bronze', 650, 0, 0, 0, 3, 60, 1),
(2, 'Silver Plan 1', 'Silver', 800, 5, 2, 0, 4, 90, 1),
(3, 'Gold Plan 1', 'Gold', 950, 10, 4, 0, 5, 30, 1),
(4, 'Platinum Plan 1', 'Platinum', 1100, 15, 6, 1, 6, 60, 1),
(5, 'Diamond Plan 1', 'Diamond', 1250, 20, 8, 1, 2, 90, 1),
(6, 'Bronze Plan 2', 'Bronze', 1400, 0, 0, 0, 3, 30, 1),
(7, 'Silver Plan 2', 'Silver', 1550, 5, 2, 0, 4, 60, 1),
(8, 'Gold Plan 2', 'Gold', 1700, 10, 4, 1, 5, 90, 1),
(9, 'Platinum Plan 2', 'Platinum', 1850, 15, 6, 1, 6, 30, 1),
(10, 'Diamond Plan 2', 'Diamond', 2000, 20, 8, 1, 2, 60, 1),
(11, 'Bronze Plan 3', 'Bronze', 2150, 0, 0, 0, 3, 90, 0),
(12, 'Silver Plan 3', 'Silver', 2300, 5, 2, 0, 4, 30, 1),
(13, 'Gold Plan 3', 'Gold', 2450, 10, 4, 1, 5, 60, 1),
(14, 'Platinum Plan 3', 'Platinum', 2600, 15, 6, 1, 6, 90, 1),
(15, 'Diamond Plan 3', 'Diamond', 2750, 20, 8, 1, 2, 30, 1),
(16, 'Bronze Plan 4', 'Bronze', 2900, 0, 0, 0, 3, 60, 1),
(17, 'Silver Plan 4', 'Silver', 3050, 5, 2, 0, 4, 90, 1),
(18, 'Gold Plan 4', 'Gold', 3200, 10, 4, 1, 5, 30, 1),
(19, 'Platinum Plan 4', 'Platinum', 3350, 15, 6, 1, 6, 60, 1),
(20, 'Diamond Plan 4', 'Diamond', 3500, 20, 8, 1, 2, 90, 1),
(21, 'Bronze Plan 5', 'Bronze', 3650, 0, 0, 0, 3, 30, 1),
(22, 'Silver Plan 5', 'Silver', 3800, 5, 2, 0, 4, 60, 0),
(23, 'Gold Plan 5', 'Gold', 3950, 10, 4, 1, 5, 90, 1),
(24, 'Platinum Plan 5', 'Platinum', 4100, 15, 6, 1, 6, 30, 1),
(25, 'Diamond Plan 5', 'Diamond', 4250, 20, 8, 1, 2, 60, 1),
(26, 'Bronze Plan 6', 'Bronze', 4400, 0, 0, 0, 3, 90, 1),
(27, 'Silver Plan 6', 'Silver', 4550, 5, 2, 0, 4, 30, 1),
(28, 'Gold Plan 6', 'Gold', 4700, 10, 4, 1, 5, 60, 1),
(29, 'Platinum Plan 6', 'Platinum', 4850, 15, 6, 1, 6, 90, 1),
(30, 'Diamond Plan 6', 'Diamond', 5000, 20, 8, 1, 2, 30, 1);


INSERT INTO Customer VALUES
(1, 'Gamer_Ghost1', 113, 1400, 3),
(2, 'Gamer_Titan2', 808, 900, 2),
(3, 'Gamer_Ace3', 523, 1600, 5),
(4, 'Gamer_Ace4', 189, 200, 12),
(5, 'Gamer_Viper5', 256, 3300, 6),
(6, 'Gamer_Ghost6', 212, 3400, 1),
(7, 'Gamer_Ghost7', 200, 3100, NULL),
(8, 'Gamer_Viper8', 659, 1500, 2),
(9, 'Gamer_Ace9', 568, 2800, 8),
(10, 'Gamer_Ninja10', 73, 3100, 1),
(11, 'Gamer_Shadow11', 67, 5000, 3),
(12, 'Gamer_Viper12', 182, 600, 6),
(13, 'Gamer_Ace13', 354, 1400, 5),
(14, 'Gamer_Ace14', 426, 1100, NULL),
(15, 'Gamer_Shadow15', 397, 100, 11),
(16, 'Gamer_Shadow16', 476, 3100, 2),
(17, 'Gamer_Ace17', 664, 1300, 9),
(18, 'Gamer_Titan18', 323, 4600, 4),
(19, 'Gamer_Shadow19', 684, 2700, 7),
(20, 'Gamer_Ace20', 836, 2100, 12),
(21, 'Gamer_Viper21', 864, 4000, NULL),
(22, 'Gamer_Viper22', 674, 3800, 4),
(23, 'Gamer_Titan23', 214, 1100, 3),
(24, 'Gamer_Ninja24', 710, 3700, 8),
(25, 'Gamer_Ace25', 132, 1700, 2),
(26, 'Gamer_Viper26', 352, 3900, 10),
(27, 'Gamer_Viper27', 314, 1200, 1),
(28, 'Gamer_Ace28', 708, 1300, NULL),
(29, 'Gamer_Titan29', 734, 2300, 5),
(30, 'Gamer_Ghost30', 204, 900, 2);




INSERT INTO Employee
(PersonID, EmployeeID, Role, Salary, Shift, HireDate, Supervisor, EmployeeType, IsActive)
VALUES
(1, 1001, 'Manager', 108000, 'Evening', '2025-08-04', NULL, 'Full-Time', 1),
(2, 1002, 'Manager', 99000, 'Night', '2025-07-29', NULL, 'Full-Time', 1),
(3, 1003, 'Manager', 117000, 'Morning', '2025-02-12', NULL, 'Full-Time', 0),
(4, 1004, 'Manager', 120000, 'Evening', '2025-09-13', NULL, 'Full-Time', 1),
(5, 1005, 'Manager', 111000, 'Night', '2024-02-08', NULL, 'Part-Time', 1),
(6, 1006, 'Manager', 104000, 'Morning', '2025-04-15', NULL, 'Full-Time', 1),
(7, 1007, 'Manager', 119000, 'Evening', '2024-08-01', NULL, 'Full-Time', 1),
(8, 1008, 'Manager', 102000, 'Night', '2025-05-13', NULL, 'Full-Time', 1),
(9, 1009, 'Manager', 113000, 'Morning', '2024-10-05', NULL, 'Full-Time', 1),
(10, 1010, 'Manager', 109000, 'Evening', '2025-04-21', NULL, 'Part-Time', 1),
(11, 1011, 'Manager', 104000, 'Night', '2024-02-16', NULL, 'Full-Time', 1),
(12, 1012, 'Manager', 92000, 'Morning', '2024-11-22', NULL, 'Full-Time', 1),
(13, 1013, 'Manager', 103000, 'Evening', '2024-12-26', NULL, 'Full-Time', 1),
(14, 1014, 'Manager', 99000, 'Night', '2024-04-13', NULL, 'Full-Time', 1),
(15, 1015, 'Manager', 104000, 'Morning', '2024-01-28', NULL, 'Part-Time', 1),
(16, 1016, 'Manager', 120000, 'Evening', '2025-03-03', NULL, 'Full-Time', 0),
(17, 1017, 'Manager', 99000, 'Night', '2024-01-25', NULL, 'Full-Time', 1),
(18, 1018, 'Manager', 112000, 'Morning', '2025-11-20', NULL, 'Full-Time', 1),
(19, 1019, 'Manager', 111000, 'Evening', '2024-03-17', NULL, 'Full-Time', 1),
(20, 1020, 'Manager', 97000, 'Night', '2025-11-17', NULL, 'Part-Time', 1),
(21, 1021, 'Cashier', 48000, 'Morning', '2024-11-14', 1, 'Full-Time', 1),
(22, 1022, 'Cashier', 39000, 'Evening', '2024-04-04', 2, 'Full-Time', 1),
(23, 1023, 'Cashier', 63000, 'Night', '2025-03-20', 3, 'Full-Time', 1),
(24, 1024, 'Cashier', 47000, 'Morning', '2024-09-28', 4, 'Full-Time', 1),
(25, 1025, 'Cashier', 43000, 'Evening', '2024-12-18', 5, 'Part-Time', 1),
(26, 1026, 'Cashier', 38000, 'Night', '2023-08-15', 6, 'Full-Time', 1),
(27, 1027, 'Cashier', 63000, 'Morning', '2023-07-16', 7, 'Full-Time', 1),
(28, 1028, 'Cashier', 59000, 'Evening', '2024-04-07', 8, 'Full-Time', 1),
(29, 1029, 'Cashier', 38000, 'Night', '2024-05-22', 9, 'Full-Time', 1),
(30, 1030, 'Cashier', 56000, 'Morning', '2025-08-23', 10, 'Part-Time', 1);


INSERT INTO Employee
(PersonID, EmployeeID, Role, Salary, Shift, HireDate, Supervisor, EmployeeType, IsActive)
VALUES
(31, 1031, 'Floor Attendant', 35000, 'Morning', '2025-01-10', 1, 'Full-Time', 1),
(32, 1032, 'Floor Attendant', 36000, 'Evening', '2025-02-15', 2, 'Full-Time', 1),
(33, 1033, 'Floor Attendant', 34000, 'Night', '2025-03-12', 3, 'Part-Time', 1),
(34, 1034, 'Floor Attendant', 37000, 'Morning', '2025-04-20', 4, 'Full-Time', 1),
(35, 1035, 'Floor Attendant', 35000, 'Evening', '2025-05-18', 5, 'Full-Time', 1),
(36, 1036, 'Floor Attendant', 38000, 'Night', '2025-06-11', 6, 'Full-Time', 1),
(37, 1037, 'Floor Attendant', 36000, 'Morning', '2025-07-09', 7, 'Part-Time', 1),
(38, 1038, 'Floor Attendant', 34000, 'Evening', '2025-08-14', 8, 'Full-Time', 1),
(39, 1039, 'Floor Attendant', 37000, 'Night', '2025-09-22', 9, 'Full-Time', 1),
(40, 1040, 'Floor Attendant', 35000, 'Morning', '2025-10-05', 10, 'Full-Time', 1);

INSERT INTO Employee
(PersonID, EmployeeID, Role, Salary, Shift, HireDate, Supervisor, EmployeeType, IsActive)
VALUES
(41, 1041, 'Cafe Staff', 35000, 'Morning', '2025-01-10', 1, 'Full-Time', 1),
(42, 1042, 'Cafe Staff', 36000, 'Evening', '2025-02-15', 2, 'Full-Time', 1),
(43, 1043, 'Cafe Staff', 34000, 'Night', '2025-03-12', 3, 'Part-Time', 1),
(44, 1044, 'Cafe Staff', 37000, 'Morning', '2025-04-20', 4, 'Full-Time', 1),
(45, 1045, 'Cafe Staff', 35000, 'Evening', '2025-05-18', 5, 'Full-Time', 1),
(46, 1046, 'Cafe Staff', 38000, 'Night', '2025-06-11', 6, 'Full-Time', 1),
(47, 1047, 'Cafe Staff', 36000, 'Morning', '2025-07-09', 7, 'Part-Time', 1),
(48, 1048, 'Cafe Staff', 34000, 'Evening', '2025-08-14', 8, 'Full-Time', 1),
(49, 1049, 'Cafe Staff', 37000, 'Night', '2025-09-22', 9, 'Full-Time', 1),
(50, 1050, 'Cafe Staff', 35000, 'Morning', '2025-10-05', 10, 'Full-Time', 1);

INSERT INTO Employee
(PersonID, EmployeeID, Role, Salary, Shift, HireDate, Supervisor, EmployeeType, IsActive)
VALUES
(51, 1051, 'Technician', 45000, 'Morning', '2025-01-10', 1, 'Full-Time', 1),
(52, 1052, 'Technician', 47000, 'Evening', '2025-02-15', 2, 'Full-Time', 1),
(53, 1053, 'Technician', 44000, 'Night', '2025-03-12', 3, 'Part-Time', 1),
(54, 1054, 'Technician', 48000, 'Morning', '2025-04-20', 4, 'Full-Time', 1),
(55, 1055, 'Technician', 46000, 'Evening', '2025-05-18', 5, 'Full-Time', 1),
(56, 1056, 'Technician', 45000, 'Night', '2025-06-11', 6, 'Full-Time', 1),
(57, 1057, 'Technician', 43000, 'Morning', '2025-07-09', 7, 'Part-Time', 1),
(58, 1058, 'Technician', 47000, 'Evening', '2025-08-14', 8, 'Full-Time', 1),
(59, 1059, 'Technician', 46000, 'Night', '2025-09-22', 9, 'Full-Time', 1),
(60, 1060, 'Technician', 45000, 'Morning', '2025-10-05', 10, 'Full-Time', 1),
(61, 1061, 'Tournament Referee', 50000, 'Morning', '2025-01-10', 1, 'Full-Time', 1),
(62, 1062, 'Tournament Referee', 52000, 'Evening', '2025-02-15', 2, 'Full-Time', 1),
(63, 1063, 'Tournament Referee', 48000, 'Night', '2025-03-12', 3, 'Part-Time', 1),
(64, 1064, 'Tournament Referee', 53000, 'Morning', '2025-04-20', 4, 'Full-Time', 1),
(65, 1065, 'Tournament Referee', 51000, 'Evening', '2025-05-18', 5, 'Full-Time', 1),
(66, 1066, 'Tournament Referee', 49000, 'Night', '2025-06-11', 6, 'Full-Time', 1),
(67, 1067, 'Tournament Referee', 50000, 'Morning', '2025-07-09', 7, 'Part-Time', 1),
(68, 1068, 'Tournament Referee', 52000, 'Evening', '2025-08-14', 8, 'Full-Time', 1),
(69, 1069, 'Tournament Referee', 51000, 'Night', '2025-09-22', 9, 'Full-Time', 1),
(70, 1070, 'Tournament Referee', 50000, 'Morning', '2025-10-05', 10, 'Full-Time', 1);

INSERT INTO Manager (PersonID)
VALUES
(1),
(2),
(3),
(4),
(5),
(6),
(7),
(8),
(9),
(10),
(11),
(12),
(13),
(14),
(15),
(16),
(17),
(18),
(19),
(20);


INSERT INTO FloorAttendant (PersonID)
VALUES
(31),
(32),
(33),
(34),
(35),
(36),
(37),
(38),
(39),
(40);


INSERT INTO CafeStaff (PersonID)
VALUES
(41),
(42),
(43),
(44),
(45),
(46),
(47),
(48),
(49),
(50);

INSERT INTO Technician (PersonID)
VALUES
(51),
(52),
(53),
(54),
(55),
(56),
(57),
(58),
(59),
(60);

INSERT INTO TournamentReferee (PersonID)
VALUES
(61),
(62),
(63),
(64),
(65),
(66),
(67),
(68),
(69),
(70);


INSERT INTO Zone VALUES
(1, 'Alpha Zone 1', 'PC', 0, 19),
(2, 'Bravo Zone 1', 'Console', 1, 17),
(3, 'Cyber Zone 1', 'VR', 2, 18),
(4, 'Delta Zone 1', 'Racing', 0, 8),
(5, 'Echo Zone 1', 'VIP', 1, 15),
(6, 'Fusion Zone 1', 'PC', 2, 24),
(7, 'Alpha Zone 2', 'Console', 0, 9),
(8, 'Bravo Zone 2', 'VR', 1, 8),
(9, 'Cyber Zone 2', 'Racing', 2, 18),
(10, 'Delta Zone 2', 'VIP', 0, 13),
(11, 'Echo Zone 2', 'PC', 1, 14),
(12, 'Fusion Zone 2', 'Console', 2, 16),
(13, 'Alpha Zone 3', 'VR', 0, 7),
(14, 'Bravo Zone 3', 'Racing', 1, 16),
(15, 'Cyber Zone 3', 'VIP', 2, 10),
(16, 'Delta Zone 3', 'PC', 0, 10),
(17, 'Echo Zone 3', 'Console', 1, 15),
(18, 'Fusion Zone 3', 'VR', 2, 15),
(19, 'Alpha Zone 4', 'Racing', 0, 7),
(20, 'Bravo Zone 4', 'VIP', 1, 21),
(21, 'Cyber Zone 4', 'PC', 2, 7),
(22, 'Delta Zone 4', 'Console', 0, 18),
(23, 'Echo Zone 4', 'VR', 1, 8),
(24, 'Fusion Zone 4', 'Racing', 2, 23),
(25, 'Alpha Zone 5', 'VIP', 0, 10),
(26, 'Bravo Zone 5', 'PC', 1, 16),
(27, 'Cyber Zone 5', 'Console', 2, 6),
(28, 'Delta Zone 5', 'VR', 0, 12),
(29, 'Echo Zone 5', 'Racing', 1, 24),
(30, 'Fusion Zone 5', 'VIP', 2, 23);


INSERT INTO GamingStation VALUES
(1, 1, 'ST-001', 'PC', 'Available', 250, '2025-10-28', 325000, 'RTX 4070, 32GB'),
(2, 2, 'ST-002', 'PS5', 'In Use', 350, '2024-08-31', 251000, 'PS5 825GB'),
(3, 3, 'ST-003', 'Xbox', 'Maintenance', 300, '2023-12-08', 400000, 'Series X 1TB'),
(4, 4, 'ST-004', 'VR', 'Available', 600, '2025-08-18', 168000, 'Meta Quest 3'),
(5, 5, 'ST-005', 'Racing Rig', 'Available', 700, '2025-08-09', 305000, 'Logitech G923'),
(6, 6, 'ST-006', 'PC', 'In Use', 250, '2023-12-02', 151000, 'RTX 4070, 32GB'),
(7, 7, 'ST-007', 'PS5', 'Maintenance', 350, '2024-10-12', 309000, 'PS5 825GB'),
(8, 8, 'ST-008', 'Xbox', 'Available', 300, '2023-12-10', 303000, 'Series X 1TB'),
(9, 9, 'ST-009', 'VR', 'Available', 600, '2025-07-05', 307000, 'Meta Quest 3'),
(10, 10, 'ST-010', 'Racing Rig', 'In Use', 700, '2024-12-10', 116000, 'Logitech G923'),
(11, 1, 'ST-011', 'PC', 'Maintenance', 250, '2025-07-07', 262000, 'RTX 4070, 32GB'),
(12, 2, 'ST-012', 'PS5', 'Available', 350, '2023-12-21', 360000, 'PS5 825GB'),
(13, 3, 'ST-013', 'Xbox', 'Available', 300, '2023-11-04', 137000, 'Series X 1TB'),
(14, 4, 'ST-014', 'VR', 'In Use', 600, '2023-11-14', 140000, 'Meta Quest 3'),
(15, 5, 'ST-015', 'Racing Rig', 'Maintenance', 700, '2024-09-22', 238000, 'Logitech G923'),
(16, 6, 'ST-016', 'PC', 'Available', 250, '2023-11-26', 366000, 'RTX 4070, 32GB'),
(17, 7, 'ST-017', 'PS5', 'Available', 350, '2025-07-09', 188000, 'PS5 825GB'),
(18, 8, 'ST-018', 'Xbox', 'In Use', 300, '2025-07-26', 292000, 'Series X 1TB'),
(19, 9, 'ST-019', 'VR', 'Maintenance', 600, '2024-12-06', 354000, 'Meta Quest 3'),
(20, 10, 'ST-020', 'Racing Rig', 'Available', 700, '2025-06-12', 143000, 'Logitech G923'),
(21, 1, 'ST-021', 'PC', 'Available', 250, '2025-05-28', 220000, 'RTX 4070, 32GB'),
(22, 2, 'ST-022', 'PS5', 'In Use', 350, '2024-07-07', 288000, 'PS5 825GB'),
(23, 3, 'ST-023', 'Xbox', 'Maintenance', 300, '2025-10-01', 301000, 'Series X 1TB'),
(24, 4, 'ST-024', 'VR', 'Available', 600, '2024-10-12', 182000, 'Meta Quest 3'),
(25, 5, 'ST-025', 'Racing Rig', 'Available', 700, '2023-12-13', 333000, 'Logitech G923'),
(26, 6, 'ST-026', 'PC', 'In Use', 250, '2024-06-15', 303000, 'RTX 4070, 32GB'),
(27, 7, 'ST-027', 'PS5', 'Maintenance', 350, '2023-11-27', 278000, 'PS5 825GB'),
(28, 8, 'ST-028', 'Xbox', 'Available', 300, '2024-05-28', 326000, 'Series X 1TB'),
(29, 9, 'ST-029', 'VR', 'Available', 600, '2025-07-18', 361000, 'Meta Quest 3'),
(30, 10, 'ST-030', 'Racing Rig', 'In Use', 700, '2025-05-16', 379000, 'Logitech G923');



INSERT INTO Game
(GameID, Title, Platform, Publisher, YearReleased, AgeRating, Multiplayer, MaxPlayers, LicenseCost)
VALUES
(1, 'EA Sports FC 25', 'PS5', 'Bandai Namco', 2014, 12, 1, 4, 10200),
(2, 'Tekken 8', 'Xbox', 'Valve', 2015, 16, 1, 10, 7100),
(3, 'Valorant', 'VR', 'Rockstar', 2016, 18, 1, 2, 2300),
(4, 'Counter-Strike 2', 'PC', 'Activision', 2017, 3, 1, 4, 10800),
(5, 'GTA V', 'PS5', 'Ubisoft', 2018, 12, 0, 1, 6100),
(6, 'Call of Duty MW3', 'Xbox', 'Sony', 2019, 16, 1, 2, 10900),
(7, 'Fortnite', 'VR', 'EA', 2020, 18, 1, 4, 11600),
(8, 'PUBG', 'PC', 'Bandai Namco', 2021, 3, 1, 10, 11900),
(9, 'Forza Horizon 5', 'PS5', 'Valve', 2022, 12, 1, 2, 13500),
(10, 'Gran Turismo 7', 'Xbox', 'Rockstar', 2023, 16, 0, 1, 13800),
(11, 'Mortal Kombat 1', 'VR', 'Activision', 2024, 18, 1, 10, 11100),
(12, 'Street Fighter 6', 'PC', 'Ubisoft', 2013, 3, 1, 2, 5700),
(13, 'Rocket League', 'PS5', 'Sony', 2014, 12, 1, 4, 14300),
(14, 'Dota 2', 'Xbox', 'EA', 2015, 16, 1, 10, 12100),
(15, 'League of Legends', 'VR', 'Bandai Namco', 2016, 18, 0, 1, 10300),
(16, 'Apex Legends', 'PC', 'Valve', 2017, 3, 1, 4, 4300),
(17, 'Beat Saber', 'PS5', 'Rockstar', 2018, 12, 1, 10, 14500),
(18, 'Half-Life Alyx', 'Xbox', 'Activision', 2019, 16, 1, 2, 7900),
(19, 'Minecraft', 'VR', 'Ubisoft', 2020, 18, 1, 4, 8600),
(20, 'Elden Ring', 'PC', 'Sony', 2021, 3, 0, 1, 10900),
(21, 'God of War', 'PS5', 'EA', 2022, 12, 1, 2, 12500),
(22, 'Spider-Man 2', 'Xbox', 'Bandai Namco', 2023, 16, 1, 4, 3100),
(23, 'Halo Infinite', 'VR', 'Valve', 2024, 18, 1, 10, 8500),
(24, 'NBA 2K25', 'PC', 'Rockstar', 2013, 3, 1, 2, 3600),
(25, 'WWE 2K25', 'PS5', 'Activision', 2014, 12, 0, 1, 8500),
(26, 'F1 24', 'Xbox', 'Ubisoft', 2015, 16, 1, 10, 11600),
(27, 'Need for Speed Unbound', 'VR', 'Sony', 2016, 18, 1, 2, 8200),
(28, 'Resident Evil 4', 'PC', 'EA', 2017, 3, 1, 4, 7400),
(29, 'Overwatch 2', 'PS5', 'Bandai Namco', 2018, 12, 1, 10, 13000),
(30, 'It Takes Two', 'Xbox', 'Valve', 2019, 16, 0, 1, 3600);


INSERT INTO StationGames VALUES
(1, 1, 'LIC-0001-DG', 'MED001', '1.1', 87.5, '2026-07-21 10:00:00'),
(2, 2, 'LIC-0002-DG', 'MED002', '1.2', 146.6, '2026-07-22 10:00:00'),
(3, 3, 'LIC-0003-DG', 'MED003', '1.3', 137.2, '2026-07-23 10:00:00'),
(4, 4, 'LIC-0004-DG', 'MED004', '1.4', 72.7, '2026-07-24 10:00:00'),
(5, 5, 'LIC-0005-DG', 'MED005', '1.5', 77.1, '2026-07-25 10:00:00'),
(6, 6, 'LIC-0006-DG', 'MED006', '1.6', 40.8, '2026-07-26 10:00:00'),
(7, 7, 'LIC-0007-DG', 'MED007', '1.7', 114.9, '2026-07-27 10:00:00'),
(8, 8, 'LIC-0008-DG', 'MED008', '1.8', 22.5, '2026-07-28 10:00:00'),
(9, 9, 'LIC-0009-DG', 'MED009', '1.0', 51.5, '2026-07-29 10:00:00'),
(10, 10, 'LIC-0010-DG', 'MED010', '1.1', 128.3, '2026-07-30 10:00:00'),
(11, 11, 'LIC-0011-DG', 'MED011', '1.2', 13.0, '2026-07-31 10:00:00'),
(12, 12, 'LIC-0012-DG', 'MED012', '1.3', 107.2, '2026-08-01 10:00:00'),
(13, 13, 'LIC-0013-DG', 'MED013', '1.4', 88.7, '2026-08-02 10:00:00'),
(14, 14, 'LIC-0014-DG', 'MED014', '1.5', 86.3, '2026-08-03 10:00:00'),
(15, 15, 'LIC-0015-DG', 'MED015', '1.6', 55.3, '2026-08-04 10:00:00'),
(16, 16, 'LIC-0016-DG', 'MED016', '1.7', 29.5, '2026-08-05 10:00:00'),
(17, 17, 'LIC-0017-DG', 'MED017', '1.8', 143.0, '2026-08-06 10:00:00'),
(18, 18, 'LIC-0018-DG', 'MED018', '1.0', 116.6, '2026-08-07 10:00:00'),
(19, 19, 'LIC-0019-DG', 'MED019', '1.1', 122.4, '2026-08-08 10:00:00'),
(20, 20, 'LIC-0020-DG', 'MED020', '1.2', 21.9, '2026-08-09 10:00:00'),
(21, 21, 'LIC-0021-DG', 'MED021', '1.3', 119.3, '2026-08-10 10:00:00'),
(22, 22, 'LIC-0022-DG', 'MED022', '1.4', 39.0, '2026-08-11 10:00:00'),
(23, 23, 'LIC-0023-DG', 'MED023', '1.5', 36.3, '2026-08-12 10:00:00'),
(24, 24, 'LIC-0024-DG', 'MED024', '1.6', 84.0, '2026-08-13 10:00:00'),
(25, 25, 'LIC-0025-DG', 'MED025', '1.7', 94.6, '2026-08-14 10:00:00'),
(26, 26, 'LIC-0026-DG', 'MED026', '1.8', 25.2, '2026-08-15 10:00:00'),
(27, 27, 'LIC-0027-DG', 'MED027', '1.0', 116.6, '2026-08-16 10:00:00'),
(28, 28, 'LIC-0028-DG', 'MED028', '1.1', 90.7, '2026-08-17 10:00:00'),
(29, 29, 'LIC-0029-DG', 'MED029', '1.2', 135.7, '2026-08-18 10:00:00'),
(30, 30, 'LIC-0030-DG', 'MED030', '1.3', 139.2, '2026-08-19 10:00:00'),
(1, 2, 'LIC-0031-DG', 'MED031', '2.0', 105.9, '2026-08-30 11:00:00'),
(2, 3, 'LIC-0032-DG', 'MED032', '2.0', 59.7, '2026-08-31 11:00:00'),
(3, 4, 'LIC-0033-DG', 'MED033', '2.0', 143.0, '2026-09-01 11:00:00'),
(4, 5, 'LIC-0034-DG', 'MED034', '2.0', 110.0, '2026-09-02 11:00:00'),
(5, 6, 'LIC-0035-DG', 'MED035', '2.0', 49.3, '2026-09-03 11:00:00'),
(6, 7, 'LIC-0036-DG', 'MED036', '2.0', 129.8, '2026-09-04 11:00:00'),
(7, 8, 'LIC-0037-DG', 'MED037', '2.0', 111.2, '2026-09-05 11:00:00'),
(8, 9, 'LIC-0038-DG', 'MED038', '2.0', 45.6, '2026-09-06 11:00:00'),
(9, 10, 'LIC-0039-DG', 'MED039', '2.0', 43.4, '2026-09-07 11:00:00'),
(10, 11, 'LIC-0040-DG', 'MED040', '2.0', 10.9, '2026-09-08 11:00:00');



INSERT INTO Booking VALUES
(1, 8, '2026-09-29 13:00:00', 2, 2, 200, 'Paid', 'Window seat'),
(2, 15, '2026-09-30 14:00:00', 3, 3, 500, 'Paid', 'Two controllers'),
(3, 22, '2026-10-01 15:00:00', 4, 4, 0, 'Pending', 'Birthday setup'),
(4, 4, '2026-10-02 16:00:00', 1, 5, 200, 'Paid', NULL),
(5, 11, '2026-10-03 17:00:00', 2, 6, 500, 'Paid', 'Window seat'),
(6, 18, '2026-10-04 18:00:00', 3, 7, 0, 'Pending', 'Two controllers'),
(7, 25, '2026-10-05 19:00:00', 4, 8, 200, 'Paid', 'Birthday setup'),
(8, 7, '2026-10-06 20:00:00', 1, 1, 500, 'Paid', NULL),
(9, 14, '2026-10-07 12:00:00', 2, 2, 0, 'Pending', 'Window seat'),
(10, 21, '2026-10-08 13:00:00', 3, 3, 200, 'Paid', 'Two controllers'),
(11, 3, '2026-10-09 14:00:00', 4, 4, 500, 'Paid', 'Birthday setup'),
(12, 10, '2026-10-10 15:00:00', 1, 5, 0, 'Pending', NULL),
(13, 17, '2026-10-11 16:00:00', 2, 6, 200, 'Paid', 'Window seat'),
(14, 24, '2026-10-12 17:00:00', 3, 7, 500, 'Paid', 'Two controllers'),
(15, 6, '2026-10-13 18:00:00', 4, 8, 0, 'Pending', 'Birthday setup'),
(16, 13, '2026-10-14 19:00:00', 1, 1, 200, 'Paid', NULL),
(17, 20, '2026-10-15 20:00:00', 2, 2, 500, 'Paid', 'Window seat'),
(18, 2, '2026-10-16 12:00:00', 3, 3, 0, 'Pending', 'Two controllers'),
(19, 9, '2026-10-17 13:00:00', 4, 4, 200, 'Paid', 'Birthday setup'),
(20, 16, '2026-10-18 14:00:00', 1, 5, 500, 'Paid', NULL),
(21, 23, '2026-10-19 15:00:00', 2, 6, 0, 'Pending', 'Window seat'),
(22, 5, '2026-10-20 16:00:00', 3, 7, 200, 'Paid', 'Two controllers'),
(23, 12, '2026-10-21 17:00:00', 4, 8, 500, 'Paid', 'Birthday setup'),
(24, 19, '2026-10-22 18:00:00', 1, 1, 0, 'Pending', NULL),
(25, 1, '2026-10-23 19:00:00', 2, 2, 200, 'Paid', 'Window seat'),
(26, 8, '2026-10-24 20:00:00', 3, 3, 500, 'Paid', 'Two controllers'),
(27, 15, '2026-10-25 12:00:00', 4, 4, 0, 'Pending', 'Birthday setup'),
(28, 22, '2026-10-26 13:00:00', 1, 5, 200, 'Paid', NULL),
(29, 4, '2026-10-27 14:00:00', 2, 6, 500, 'Paid', 'Window seat'),
(30, 11, '2026-10-28 15:00:00', 3, 7, 0, 'Pending', 'Two controllers');


INSERT INTO Booking_Station VALUES
(1, 4),
(2, 7),
(3, 10),
(4, 13),
(5, 16),
(6, 19),
(7, 22),
(8, 25),
(9, 28),
(10, 1),
(11, 4),
(12, 7),
(13, 10),
(14, 13),
(15, 16),
(16, 19),
(17, 22),
(18, 25),
(19, 28),
(20, 1),
(21, 4),
(22, 7),
(23, 10),
(24, 13),
(25, 16),
(26, 19),
(27, 22),
(28, 25),
(29, 28),
(30, 1);


INSERT INTO Session VALUES
(1, 12, 8, '2026-10-02 12:00:00', '2026-10-02 13:30:00', 90, 300, 0, 450.0, 'Completed', 'Duo'),
(2, 23, 15, '2026-10-03 13:00:00', '2026-10-03 15:00:00', 120, 700, 50, 1350.0, 'Completed', 'Squad'),
(3, 8, 22, '2026-10-04 14:00:00', '2026-10-04 17:00:00', 180, 350, 100, 950.0, 'Completed', 'Solo'),
(4, 19, 29, '2026-10-05 15:00:00', '2026-10-05 16:00:00', 60, 600, 0, 600.0, 'Completed', 'Duo'),
(5, 4, 6, '2026-10-06 16:00:00', '2026-10-06 17:30:00', 90, 250, 0, 375.0, 'Completed', 'Squad'),
(6, 15, 13, '2026-10-07 17:00:00', '2026-10-07 19:00:00', 120, 300, 50, 550.0, 'Completed', 'Solo'),
(7, 26, 20, '2026-10-08 18:00:00', '2026-10-08 21:00:00', 180, 700, 100, 2000.0, 'Completed', 'Duo'),
(8, 11, 27, '2026-10-09 19:00:00', '2026-10-09 20:00:00', 60, 350, 0, 350.0, 'Completed', 'Squad'),
(9, 22, 4, '2026-10-10 11:00:00', '2026-10-10 12:30:00', 90, 600, 0, 900.0, 'Completed', 'Solo'),
(10, 7, 11, '2026-10-11 12:00:00', '2026-10-11 14:00:00', 120, 250, 50, 450.0, 'Cancelled', 'Duo'),
(11, 18, 18, '2026-10-12 13:00:00', '2026-10-12 16:00:00', 180, 300, 100, 800.0, 'Completed', 'Squad'),
(12, 3, 25, '2026-10-13 14:00:00', '2026-10-13 15:00:00', 60, 700, 0, 700.0, 'Completed', 'Solo'),
(13, 14, 2, '2026-10-14 15:00:00', '2026-10-14 16:30:00', 90, 350, 0, 525.0, 'Completed', 'Duo'),
(14, 25, 9, '2026-10-15 16:00:00', '2026-10-15 18:00:00', 120, 600, 50, 1150.0, 'Completed', 'Squad'),
(15, 10, 16, '2026-10-16 17:00:00', '2026-10-16 20:00:00', 180, 250, 100, 650.0, 'Completed', 'Solo'),
(16, 21, 23, '2026-10-17 18:00:00', '2026-10-17 19:00:00', 60, 300, 0, 300.0, 'Completed', 'Duo'),
(17, 6, 30, '2026-10-18 19:00:00', '2026-10-18 20:30:00', 90, 700, 0, 1050.0, 'Completed', 'Squad'),
(18, 17, 7, '2026-10-19 11:00:00', '2026-10-19 13:00:00', 120, 350, 50, 650.0, 'Completed', 'Solo'),
(19, 2, 14, '2026-10-20 12:00:00', '2026-10-20 15:00:00', 180, 600, 100, 1700.0, 'Completed', 'Duo'),
(20, 13, 21, '2026-10-21 13:00:00', '2026-10-21 14:00:00', 60, 250, 0, 250.0, 'Cancelled', 'Squad'),
(21, 24, 28, '2026-10-22 14:00:00', '2026-10-22 15:30:00', 90, 300, 0, 450.0, 'Completed', 'Solo'),
(22, 9, 5, '2026-10-23 15:00:00', '2026-10-23 17:00:00', 120, 700, 50, 1350.0, 'Completed', 'Duo'),
(23, 20, 12, '2026-10-24 16:00:00', '2026-10-24 19:00:00', 180, 350, 100, 950.0, 'Completed', 'Squad'),
(24, 5, 19, '2026-10-25 17:00:00', '2026-10-25 18:00:00', 60, 600, 0, 600.0, 'Completed', 'Solo'),
(25, 16, 26, '2026-10-26 18:00:00', '2026-10-26 19:30:00', 90, 250, 0, 375.0, 'Completed', 'Duo'),
(26, 1, 3, '2026-10-27 19:00:00', '2026-10-27 21:00:00', 120, 300, 50, 550.0, 'Completed', 'Squad'),
(27, 12, 10, '2026-10-28 11:00:00', '2026-10-28 14:00:00', 180, 700, 100, 2000.0, 'Completed', 'Solo'),
(28, 23, 17, '2026-10-29 12:00:00', '2026-10-29 13:00:00', 60, 350, 0, 350.0, 'Completed', 'Duo'),
(29, 8, 24, '2026-10-30 13:00:00', '2026-10-30 14:30:00', 90, 600, 0, 900.0, 'Completed', 'Squad'),
(30, 19, 1, '2026-10-31 14:00:00', '2026-10-31 16:00:00', 120, 250, 50, 450.0, 'Cancelled', 'Solo');


INSERT INTO Payment VALUES
(1, 1, 450.0, 'Card', '2026-10-02 13:30:00', 'Paid', 'REF10001', 'CD001'),
(2, 2, 1350.0, 'Wallet', '2026-10-03 15:00:00', 'Paid', 'REF10002', NULL),
(3, 3, 950.0, 'Easypaisa', '2026-10-04 17:00:00', 'Paid', 'REF10003', NULL),
(4, 4, 600.0, 'JazzCash', '2026-10-05 16:00:00', 'Paid', 'REF10004', NULL),
(5, 5, 375.0, 'Cash', '2026-10-06 17:30:00', 'Paid', 'REF10005', NULL),
(6, 6, 550.0, 'Card', '2026-10-07 19:00:00', 'Paid', 'REF10006', 'CD006'),
(7, 7, 2000.0, 'Wallet', '2026-10-08 21:00:00', 'Paid', 'REF10007', NULL),
(8, 8, 350.0, 'Easypaisa', '2026-10-09 20:00:00', 'Paid', 'REF10008', NULL),
(9, 9, 900.0, 'JazzCash', '2026-10-10 12:30:00', 'Paid', 'REF10009', NULL),
(10, 10, 450.0, 'Cash', '2026-10-11 14:00:00', 'Refunded', 'REF10010', NULL),
(11, 11, 800.0, 'Card', '2026-10-12 16:00:00', 'Paid', 'REF10011', 'CD011'),
(12, 12, 700.0, 'Wallet', '2026-10-13 15:00:00', 'Paid', 'REF10012', NULL),
(13, 13, 525.0, 'Easypaisa', '2026-10-14 16:30:00', 'Paid', 'REF10013', NULL),
(14, 14, 1150.0, 'JazzCash', '2026-10-15 18:00:00', 'Paid', 'REF10014', NULL),
(15, 15, 650.0, 'Cash', '2026-10-16 20:00:00', 'Paid', 'REF10015', NULL),
(16, 16, 300.0, 'Card', '2026-10-17 19:00:00', 'Paid', 'REF10016', 'CD016'),
(17, 17, 1050.0, 'Wallet', '2026-10-18 20:30:00', 'Paid', 'REF10017', NULL),
(18, 18, 650.0, 'Easypaisa', '2026-10-19 13:00:00', 'Paid', 'REF10018', NULL),
(19, 19, 1700.0, 'JazzCash', '2026-10-20 15:00:00', 'Paid', 'REF10019', NULL),
(20, 20, 250.0, 'Cash', '2026-10-21 14:00:00', 'Refunded', 'REF10020', NULL),
(21, 21, 450.0, 'Card', '2026-10-22 15:30:00', 'Paid', 'REF10021', 'CD021'),
(22, 22, 1350.0, 'Wallet', '2026-10-23 17:00:00', 'Paid', 'REF10022', NULL),
(23, 23, 950.0, 'Easypaisa', '2026-10-24 19:00:00', 'Paid', 'REF10023', NULL),
(24, 24, 600.0, 'JazzCash', '2026-10-25 18:00:00', 'Paid', 'REF10024', NULL),
(25, 25, 375.0, 'Cash', '2026-10-26 19:30:00', 'Paid', 'REF10025', NULL),
(26, 26, 550.0, 'Card', '2026-10-27 21:00:00', 'Paid', 'REF10026', 'CD026'),
(27, 27, 2000.0, 'Wallet', '2026-10-28 14:00:00', 'Paid', 'REF10027', NULL),
(28, 28, 350.0, 'Easypaisa', '2026-10-29 13:00:00', 'Paid', 'REF10028', NULL),
(29, 29, 900.0, 'JazzCash', '2026-10-30 14:30:00', 'Paid', 'REF10029', NULL),
(30, 30, 450.0, 'Cash', '2026-10-31 16:00:00', 'Refunded', 'REF10030', NULL);


INSERT INTO Food VALUES
(1, 'Zinger Burger', 'Fast Food', 500, 300, 37, 1, 0, 11),
(2, 'Beef Burger', 'Fast Food', 500, 300, 71, 1, 0, 6),
(3, 'Chicken Roll', 'Fast Food', 500, 300, 62, 1, 0, 4),
(4, 'Club Sandwich', 'Fast Food', 500, 300, 3, 1, 0, 11),
(5, 'French Fries', 'Fast Food', 500, 300, 65, 1, 1, 6),
(6, 'Loaded Fries', 'Fast Food', 700, 420, 20, 1, 1, 19),
(7, 'Nuggets', 'Fast Food', 300, 180, 78, 1, 0, 4),
(8, 'Pizza Slice', 'Fast Food', 350, 210, 68, 1, 1, 20),
(9, 'Chicken Pizza', 'Fast Food', 500, 300, 39, 1, 0, 3),
(10, 'Pasta', 'Fast Food', 750, 450, 46, 1, 1, 19),
(11, 'Shawarma', 'Fast Food', 450, 270, 61, 1, 0, 16),
(12, 'Wings', 'Fast Food', 650, 390, 44, 0, 0, 8),
(13, 'Cold Drink', 'Drink', 900, 540, 34, 1, 1, 20),
(14, 'Mineral Water', 'Drink', 650, 390, 29, 1, 1, 4),
(15, 'Energy Drink', 'Drink', 250, 150, 73, 1, 1, 4),
(16, 'Mint Margarita', 'Drink', 550, 330, 0, 1, 1, 5),
(17, 'Cold Coffee', 'Drink', 250, 150, 24, 1, 1, 13),
(18, 'Cappuccino', 'Drink', 550, 330, 45, 1, 1, 6),
(19, 'Karak Chai', 'Drink', 150, 90, 8, 1, 1, 6),
(20, 'Chocolate Shake', 'Drink', 100, 60, 52, 1, 1, 20),
(21, 'Mango Shake', 'Drink', 300, 180, 66, 1, 1, 19),
(22, 'Brownie', 'Dessert', 200, 120, 55, 1, 1, 18),
(23, 'Ice Cream', 'Dessert', 350, 210, 11, 1, 1, 18),
(24, 'Donut', 'Dessert', 650, 390, 78, 0, 1, 17),
(25, 'Nachos', 'Snack', 400, 240, 13, 1, 1, 15),
(26, 'Popcorn', 'Snack', 300, 180, 62, 1, 1, 8),
(27, 'Samosa', 'Snack', 200, 120, 62, 1, 1, 2),
(28, 'Veg Sandwich', 'Snack', 200, 120, 17, 1, 1, 11),
(29, 'Garlic Bread', 'Snack', 500, 300, 42, 1, 1, 9),
(30, 'Lemonade', 'Snack', 500, 300, 19, 1, 1, 19);



INSERT INTO FoodOrder VALUES
(1, 1, '2026-10-02 12:00:00', 'Served', 1300, 0, 65.0, 1365.0),
(2, 2, '2026-10-03 13:00:00', 'Pending', 600, 0, 30.0, 630.0),
(3, 3, '2026-10-04 14:00:00', 'Served', 750, 0, 37.5, 787.5),
(4, 4, '2026-10-05 15:00:00', 'Served', 700, 0, 35.0, 735.0),
(5, 5, '2026-10-06 16:00:00', 'Pending', 2100, 0, 105.0, 2205.0),
(6, 6, '2026-10-07 17:00:00', 'Served', 150, 50, 5.0, 105.0),
(7, 7, '2026-10-08 18:00:00', 'Served', 1000, 0, 50.0, 1050.0),
(8, 8, '2026-10-09 19:00:00', 'Pending', 750, 0, 37.5, 787.5),
(9, 9, '2026-10-10 11:00:00', 'Served', 200, 0, 10.0, 210.0),
(10, 10, '2026-10-11 12:00:00', 'Served', 900, 0, 45.0, 945.0),
(11, 11, '2026-10-12 13:00:00', 'Pending', 1950, 0, 97.5, 2047.5),
(12, 12, '2026-10-13 14:00:00', 'Served', 300, 50, 12.5, 262.5),
(13, 13, '2026-10-14 15:00:00', 'Served', 200, 0, 10.0, 210.0),
(14, 14, '2026-10-15 16:00:00', 'Pending', 1500, 0, 75.0, 1575.0),
(15, 15, '2026-10-16 17:00:00', 'Served', 550, 0, 27.5, 577.5),
(16, 16, '2026-10-17 18:00:00', 'Served', 1000, 0, 50.0, 1050.0),
(17, 17, '2026-10-18 19:00:00', 'Pending', 1950, 0, 97.5, 2047.5),
(18, 18, '2026-10-19 11:00:00', 'Served', 400, 50, 17.5, 367.5),
(19, 19, '2026-10-20 12:00:00', 'Served', 700, 0, 35.0, 735.0),
(20, 20, '2026-10-21 13:00:00', 'Pending', 900, 0, 45.0, 945.0),
(21, 21, '2026-10-22 14:00:00', 'Served', 500, 0, 25.0, 525.0),
(22, 22, '2026-10-23 15:00:00', 'Served', 500, 0, 25.0, 525.0),
(23, 23, '2026-10-24 16:00:00', 'Pending', 1500, 0, 75.0, 1575.0),
(24, 24, '2026-10-25 17:00:00', 'Served', 900, 50, 42.5, 892.5),
(25, 25, '2026-10-26 18:00:00', 'Served', 600, 0, 30.0, 630.0),
(26, 26, '2026-10-27 19:00:00', 'Pending', 1500, 0, 75.0, 1575.0),
(27, 27, '2026-10-28 11:00:00', 'Served', 200, 0, 10.0, 210.0),
(28, 28, '2026-10-29 12:00:00', 'Served', 1000, 0, 50.0, 1050.0),
(29, 29, '2026-10-30 13:00:00', 'Pending', 1650, 0, 82.5, 1732.5),
(30, 30, '2026-10-31 14:00:00', 'Served', 500, 50, 22.5, 472.5);



INSERT INTO FoodOrderItem VALUES
(1, 1, 14, 2, 650, 0, 1300),
(2, 2, 27, 3, 200, 0, 600),
(3, 3, 10, 1, 750, 0, 750),
(4, 4, 23, 2, 350, 0, 700),
(5, 5, 6, 3, 700, 0, 2100),
(6, 6, 19, 1, 150, 50, 100),
(7, 7, 2, 2, 500, 0, 1000),
(8, 8, 15, 3, 250, 0, 750),
(9, 9, 28, 1, 200, 0, 200),
(10, 10, 11, 2, 450, 0, 900),
(11, 11, 24, 3, 650, 0, 1950),
(12, 12, 7, 1, 300, 50, 250),
(13, 13, 20, 2, 100, 0, 200),
(14, 14, 3, 3, 500, 0, 1500),
(15, 15, 16, 1, 550, 0, 550),
(16, 16, 29, 2, 500, 0, 1000),
(17, 17, 12, 3, 650, 0, 1950),
(18, 18, 25, 1, 400, 50, 350),
(19, 19, 8, 2, 350, 0, 700),
(20, 20, 21, 3, 300, 0, 900),
(21, 21, 4, 1, 500, 0, 500),
(22, 22, 17, 2, 250, 0, 500),
(23, 23, 30, 3, 500, 0, 1500),
(24, 24, 13, 1, 900, 50, 850),
(25, 25, 26, 2, 300, 0, 600),
(26, 26, 9, 3, 500, 0, 1500),
(27, 27, 22, 1, 200, 0, 200),
(28, 28, 5, 2, 500, 0, 1000),
(29, 29, 18, 3, 550, 0, 1650),
(30, 30, 1, 1, 500, 50, 450);


INSERT INTO Tournament
(TournamentID, Title, GameID, ZoneID, OrgID, StartDate, SignupDeadline, EntryFee, PrizeMoney, MaxPlayers, Status, Description)
VALUES
(1,  'FC 25 Champions Cup',       1,  2,  61, '2026-10-10', '2026-10-05', 500,  25000, 16, 'Completed', '1v1 knockout bracket on PS5'),
(2,  'Tekken 8 Iron Fist Open',   2,  7,  62, '2026-10-17', '2026-10-12', 600,  30000, 16, 'Completed', 'Single elimination fighting tournament'),
(3,  'CS2 Downtown Showdown',     4,  1,  63, '2026-10-24', '2026-10-19', 1000, 60000, 20, 'Completed', '5v5 team tournament on PC'),
(4,  'Call of Duty MW3 Clash',    6,  12, 64, '2026-10-31', '2026-10-26', 800,  40000, 16, 'Completed', 'Team deathmatch league on Xbox'),
(5,  'PUBG Squad Survival',       8,  6,  65, '2026-11-07', '2026-11-02', 800,  50000, 24, 'Completed', 'Squad battle royale, points per kill'),
(6,  'Forza Horizon Grand Prix',  9,  4,  66, '2026-11-14', '2026-11-09', 700,  35000, 12, 'Completed', 'Racing circuit with 3 qualifying rounds'),
(7,  'Gran Turismo Time Trial',   10, 9,  67, '2026-11-21', '2026-11-16', 700,  30000, 12, 'Completed', 'Fastest lap wins, racing rigs'),
(8,  'Street Fighter 6 Arena',    12, 11, 68, '2026-11-28', '2026-11-23', 500,  25000, 16, 'Completed', 'Double elimination bracket'),
(9,  'Rocket League 3v3 League',  13, 17, 69, '2026-12-12', '2026-12-07', 600,  36000, 18, 'Ongoing',   'Round robin followed by playoffs'),
(10, 'Dota 2 Battle Cup',         14, 22, 70, '2026-12-14', '2026-12-09', 900,  50000, 20, 'Ongoing',   '5v5 team tournament, best of 3'),
(11, 'Apex Legends Trios Cup',    16, 16, 61, '2026-12-22', '2026-12-18', 700,  42000, 24, 'Upcoming',  'Trios battle royale, 6 matches'),
(12, 'Beat Saber VR Rhythm Night',17, 3,  62, '2026-12-27', '2026-12-22', 400,  15000, 10, 'Upcoming',  'Highest combined score wins'),
(13, 'Minecraft Build Battle',    19, 8,  63, '2027-01-03', '2026-12-28', 300,  10000, 10, 'Upcoming',  'Timed themed build competition'),
(14, 'NBA 2K25 Hoops Cup',        24, 21, 64, '2027-01-10', '2027-01-05', 500,  20000, 16, 'Upcoming',  '1v1 knockout basketball tournament'),
(15, 'F1 24 Championship',        26, 14, 65, '2027-01-17', '2027-01-12', 800,  40000, 12, 'Upcoming',  'Full race weekend with points table'),
(16, 'Resident Evil 4 Speedrun',  28, 26, 66, '2027-01-24', '2027-01-19', 400,  12000, 10, 'Upcoming',  'Fastest clear time wins'),
(17, 'Overwatch 2 Team Clash',    29, 27, 67, '2027-02-07', '2027-02-01', 900,  54000, 20, 'Upcoming',  '5v5 team bracket, best of 3'),
(18, 'Halo Infinite VR Arena',    23, 13, 68, '2027-02-14', '2027-02-08', 600,  24000, 16, 'Upcoming',  'Free-for-all and team slayer rounds'),
(19, 'Mortal Kombat 1 Fight Night',11, 18, 69, '2026-11-05', '2026-10-31', 500,  20000, 16, 'Cancelled', 'Cancelled due to low registrations'),
(20, 'Fortnite Duo Cup',          7,  23, 70, '2026-12-05', '2026-11-30', 400,  16000, 20, 'Cancelled', 'Cancelled due to venue maintenance');


INSERT INTO Tournament_StationGame (TournamentID, StationID, GameID)
VALUES
(1, 1, 1),
(2, 2, 2),   (2, 1, 2),
(3, 4, 4),   (3, 3, 4),
(4, 6, 6),   (4, 5, 6),
(5, 8, 8),   (5, 7, 8),
(6, 9, 9),   (6, 8, 9),
(7, 10, 10), (7, 9, 10),
(8, 12, 12),
(9, 13, 13),
(10, 14, 14),
(11, 16, 16),
(12, 17, 17),
(13, 19, 19),
(14, 24, 24),
(15, 26, 26),
(16, 28, 28),
(17, 29, 29),
(18, 23, 23),
(19, 11, 11), (19, 10, 11),
(20, 7, 7),   (20, 6, 7);
ALTER TABLE Customer
ADD LastVisit DATE;

SELECT * FROM Customer
ALTER TABLE Food
ADD Calories INT;
SELECT*FROM Food
EXEC sp_rename 'Zone.Floor', 'FloorNo', 'COLUMN';
SELECT * FROM Zone

ALTER TABLE Game
ALTER COLUMN Publisher VARCHAR(80);

SELECT * FROM Game

ALTER TABLE Booking
ADD PartySize INT DEFAULT 1;

SELECT *FROM Booking


ALTER TABLE Food
DROP COLUMN Calories;

SELECT * FROM Food



CREATE TABLE TempPromo (
    PromoID INT PRIMARY KEY,
    Title VARCHAR(40)
);

CREATE TABLE TempPromoo (
    PromoID INT PRIMARY KEY,
    Title VARCHAR(40)
);

DROP TABLE TempPromoo;


SELECT * FROM Membership;
SELECT * FROM Customer;
SELECT * FROM Zone;
SELECT * FROM GamingStation;
SELECT * FROM Game;
SELECT * FROM Food;
SELECT * FROM Tournament;
SELECT Name, Telephone, City
FROM Person;
SELECT Title, Platform
FROM Game;


UPDATE Employee
SET Salary = Salary * 1.10
WHERE Shift = 'Night';

UPDATE Customer
SET LoyaltyPoints = LoyaltyPoints + 50
WHERE LoyaltyPoints > 500;
UPDATE GamingStation
SET Status = 'Maintenance'
WHERE StationID = 5;
UPDATE Food
SET Stock = Stock + 50
WHERE Stock < 10;
SELECT * FROM Food
UPDATE Booking
SET PaidStatus = 'Paid'
WHERE BookingID = 3;

SELECT PersonID, Name, City
FROM Person
WHERE Gender = 'F';

SELECT Name, City 
FROM Person
 WHERE City <> 'Lahore';

 SELECT Code, Status
FROM GamingStation
WHERE Status != 'Available';

SELECT Name, Price
 FROM Food 
WHERE Price < 300;

SELECT Title, YearReleased 
FROM Game 
WHERE YearReleased > 2020;

SELECT Name, Capacity 
FROM Zone 
WHERE Capacity <= 10;

SELECT GamerTag, LoyaltyPoints 
FROM Customer 
WHERE LoyaltyPoints >= 500;
SELECT EmployeeID, Salary 
FROM Employee 
WHERE Role = 'Manager' AND EmployeeType = 'Full-Time';


SELECT PaymentID, Amount, PaymentMethod 
FROM Payment 
WHERE PaymentMethod = 'Easypaisa' OR PaymentMethod = 'JazzCash';

SELECT SessionID, Status 
FROM Session 
WHERE NOT Status = 'Completed';

SELECT EmployeeID, Salary,
       Salary + 5000 AS WithAllowance
FROM Employee
WHERE Role = 'Cashier';

SELECT Name, Price - CostPrice AS Profit
FROM Food
WHERE Category = 'Fast Food';

SELECT Name, Price * Stock AS StockValue
FROM Food
WHERE Category = 'Drink';

SELECT SessionID, Duration / 60.0 AS Hours
FROM Session
WHERE Duration >= 120;
SELECT DISTINCT City
FROM Person
WHERE Gender = 'M';

SELECT DISTINCT PaymentMethod
FROM Payment
WHERE Status = 'Paid';


SELECT Role, COUNT(*) AS Staff
FROM Employee
WHERE IsActive = 1
GROUP BY Role;
SELECT PaymentMethod, SUM(Amount) AS Revenue
FROM Payment
WHERE Status = 'Paid'
GROUP BY PaymentMethod;


SELECT ZoneID, COUNT(*) AS Stations
FROM GamingStation
WHERE Status <> 'Maintenance'
GROUP BY ZoneID
HAVING COUNT(*) > 2;

SELECT CustomerID, COUNT(*) AS Sessions
FROM Session
WHERE Status = 'Completed'
GROUP BY CustomerID
HAVING COUNT(*) > 1;

SELECT Name, MonthlyCost
FROM Membership
WHERE MonthlyCost BETWEEN 1000 AND 2500;

SELECT Title, PrizeMoney 
FROM Tournament 
WHERE PrizeMoney BETWEEN 20000 AND 60000;

SELECT Name 
FROM Person WHERE Name LIKE 'A%';

SELECT Name, Price 
FROM Food WHERE Name LIKE '%Burger%';

SELECT Title, Platform 
FROM Game WHERE Platform IN ('PS5', 'Xbox');

SELECT BookingID, SlotID 
FROM Booking WHERE SlotID IN (1, 3, 5);

SELECT Code, HourlyCost 
FROM GamingStation WHERE Status = 'Available' ORDER BY HourlyCost DESC;

SELECT Title, StartDate 
FROM Tournament WHERE Status = 'Upcoming' ORDER BY StartDate;

SELECT PersonID, GamerTag 
FROM Customer WHERE MembershipID IS NULL;

SELECT
    c.GamerTag,
    m.Name AS MembershipPlan
FROM Customer AS c
INNER JOIN Membership AS m
    ON c.MembershipID = m.MembershipID;



SELECT
    s.SessionID,
    p.Name,
    g.Code,
    s.Total
FROM Session AS s
INNER JOIN Person AS p
    ON s.CustomerID = p.PersonID
INNER JOIN GamingStation AS g
    ON s.StationID = g.StationID;
SELECT c.GamerTag, b.BookingID
FROM Customer c
LEFT JOIN Booking b
ON c.PersonID = b.CustomerID
ORDER BY c.PersonID;


SELECT g.Code, s.SessionID
FROM GamingStation AS g
LEFT JOIN Session AS s
    ON g.StationID = s.StationID
ORDER BY g.StationID;

SELECT
    c.GamerTag,
    m.Name AS MembershipPlan
FROM Customer AS c
RIGHT JOIN Membership AS m
    ON c.MembershipID = m.MembershipID
ORDER BY m.MembershipID;

SELECT
    g.Code,
    z.Name AS Zone
FROM GamingStation AS g
RIGHT JOIN Zone AS z
    ON g.ZoneID = z.ZoneID
ORDER BY z.ZoneID;











SELECT
    c.GamerTag,
    m.Name AS MembershipPlan
FROM Customer AS c
LEFT JOIN Membership AS m
    ON c.MembershipID = m.MembershipID

UNION

SELECT
    c.GamerTag,
    m.Name AS MembershipPlan
FROM Customer AS c
RIGHT JOIN Membership AS m
    ON c.MembershipID = m.MembershipID;




SELECT z.Name, t.Title
FROM Zone AS z
LEFT JOIN Tournament AS t
    ON z.ZoneID = t.ZoneID

UNION

SELECT z.Name, t.Title
FROM Zone AS z
RIGHT JOIN Tournament AS t
    ON z.ZoneID = t.ZoneID;





SELECT
    z.Name AS Zone,
    m.Name AS MembershipPlan
FROM Zone AS z
CROSS JOIN Membership AS m
WHERE z.ZoneID <= 3
  AND m.MembershipID <= 3;




  SELECT
    a.Name AS Snack,
    b.Name AS Drink
FROM Food AS a
CROSS JOIN Food AS b
WHERE a.FoodID IN (5, 7, 25)
  AND b.FoodID IN (13, 17, 30);


  SELECT
    e.EmployeeID,
    e.Role,
    s.EmployeeID AS SupervisorID
FROM Employee AS e
JOIN Employee AS s
    ON e.Supervisor = s.PersonID;

    SELECT
    a.Code,
    b.Code AS PairedWith,
    a.StationType
FROM GamingStation AS a
JOIN GamingStation AS b
    ON a.ZoneID = b.ZoneID
    AND a.StationType = b.StationType
    AND a.StationID < b.StationID;


 SELECT Name, Price
FROM Food
WHERE Price = (SELECT MAX(Price) FROM Food);


SELECT EmployeeID, Salary
FROM Employee
WHERE Salary > (SELECT AVG(Salary) FROM Employee);

SELECT Title, YearReleased
FROM Game
WHERE YearReleased = (SELECT MIN(YearReleased) FROM Game);

SELECT Name 
FROM Person 
WHERE PersonID IN (SELECT CustomerID FROM Booking);


SELECT GamerTag 
FROM Customer 
WHERE PersonID NOT IN (SELECT CustomerID FROM Session);


SELECT Code 
FROM GamingStation 
WHERE StationID IN (SELECT StationID FROM Session WHERE Status = 'Cancelled');


SELECT Name 
FROM Zone
 WHERE ZoneID IN (SELECT ZoneID FROM GamingStation WHERE StationID IN (SELECT StationID FROM Session WHERE Mode = 'Squad'));

SELECT e.EmployeeID, e.Role, e.Salary 
FROM Employee e WHERE e.Salary > (SELECT AVG(x.Salary) FROM Employee x WHERE x.Role = e.Role);

SELECT f.Name, f.Category, f.Price 
FROM Food f WHERE f.Price > (SELECT AVG(x.Price) FROM Food x WHERE x.Category = f.Category);

SELECT c.GamerTag, (SELECT COUNT(*) 
FROM Session s WHERE s.CustomerID = c.PersonID) AS Sessions FROM Customer c;

SELECT m.Name 
FROM Membership m WHERE EXISTS (SELECT 1 FROM Customer c WHERE c.MembershipID = m.MembershipID);


SELECT Code 
FROM GamingStation 
WHERE StationID IN (SELECT StationID FROM Session WHERE Status = 'Cancelled');



SELECT g.Code
 FROM GamingStation g WHERE NOT EXISTS (SELECT 1 FROM Booking_Station b WHERE b.StationID = g.StationID);




 SELECT s.SessionID 
FROM Session s WHERE EXISTS (SELECT 1 FROM FoodOrder o WHERE o.SessionID = s.SessionID AND o.Total > 1000);



SELECT Code, HourlyCost 
FROM GamingStation WHERE HourlyCost > ANY (SELECT HourlyCost FROM GamingStation WHERE StationType = 'PS5');


SELECT Name, Price 
FROM Food WHERE Price >= ALL (SELECT Price FROM Food WHERE Category = 'Dessert');


SELECT Name, Capacity 
FROM Zone WHERE Capacity >= ALL (SELECT Capacity FROM Zone);







SELECT PaymentMethod, Revenue 
FROM (SELECT PaymentMethod, SUM(Amount) AS Revenue FROM Payment GROUP BY PaymentMethod) r WHERE Revenue > (SELECT AVG(Amount) * 6 FROM Payment);



SELECT CustomerID, SUM(Total) AS Spent 
FROM Session GROUP BY CustomerID HAVING SUM(Total) > (SELECT AVG(Total) FROM Session);



SELECT Title, StartDate 
FROM Tournament WHERE GameID = (SELECT GameID FROM Game WHERE Title = 'Tekken 8');


USE DATABASE 

SELECT TOP(1)  Salary
FROM Employee
WHERE Salary ORDER BY ASC 
