
-- National Park Database Table Definitions
-- Drop views first (if they exist)
DROP VIEW IF EXISTS PersonWithAge
DROP VIEW IF EXISTS RangerWithService

-- Drop child tables first to avoid FK dependency errors
DROP TABLE IF EXISTS CheckDonation
DROP TABLE IF EXISTS CardDonation
DROP TABLE IF EXISTS Donation
DROP TABLE IF EXISTS Holds
DROP TABLE IF EXISTS Enrolls
DROP TABLE IF EXISTS ProgramSite
DROP TABLE IF EXISTS Program
DROP TABLE IF EXISTS ReportsTo
DROP TABLE IF EXISTS Assigned
DROP TABLE IF EXISTS TeamParks
DROP TABLE IF EXISTS RangerCertification
DROP TABLE IF EXISTS Mentors
DROP TABLE IF EXISTS ProjectSite
DROP TABLE IF EXISTS ConservationProject
DROP TABLE IF EXISTS RangerTeam
DROP TABLE IF EXISTS ParkPass
DROP TABLE IF EXISTS NationalPark
DROP TABLE IF EXISTS Researcher
DROP TABLE IF EXISTS Ranger
DROP TABLE IF EXISTS Donor
DROP TABLE IF EXISTS Visitor
DROP TABLE IF EXISTS EmergencyContact
DROP TABLE IF EXISTS PersonEmailAddress
DROP TABLE IF EXISTS PersonPhoneNumber
DROP TABLE IF EXISTS Person
-- Person Table (Supertype)


CREATE TABLE Person (
    IDNumber VARCHAR(50) PRIMARY KEY,
    FirstName VARCHAR(100) NOT NULL,
    LastName VARCHAR(100) NOT NULL,
    MiddleInitial CHAR(1),
    DOB DATE NOT NULL,
    -- Derived Age in View
    Gender VARCHAR(20) NOT NULL,
    Street VARCHAR(200) NOT NULL,
    City VARCHAR(100) NOT NULL,
    State VARCHAR(50) NOT NULL,
    PostalCode VARCHAR(20) NOT NULL,
    NewsletterSubscribed BIT DEFAULT 0
);

-- Person Phone Numbers (Multi-valued attribute)
CREATE TABLE PersonPhoneNumber (
    IDNumber VARCHAR(50),
    PhoneNumber VARCHAR(20),
    PRIMARY KEY (IDNumber, PhoneNumber),
    FOREIGN KEY (IDNumber) REFERENCES Person(IDNumber) ON DELETE CASCADE
);

-- Person Email Addresses (Multi-valued attribute)
CREATE TABLE PersonEmailAddress (
    IDNumber VARCHAR(50),
    EmailAddress VARCHAR(255),
    PRIMARY KEY (IDNumber, EmailAddress),
    FOREIGN KEY (IDNumber) REFERENCES Person(IDNumber) ON DELETE CASCADE
);

-- Emergency Contact Table
CREATE TABLE EmergencyContact (
    IDNumber VARCHAR(50),
    Name VARCHAR(200),
    Relationship VARCHAR(100) NOT NULL,
    PhoneNumber VARCHAR(20),
    PRIMARY KEY (IDNumber, Name, PhoneNumber),
    FOREIGN KEY (IDNumber) REFERENCES Person(IDNumber) ON DELETE CASCADE
);

-- Visitor Table (Subtype)
CREATE TABLE Visitor (
    IDNumber VARCHAR(50) PRIMARY KEY,
    FOREIGN KEY (IDNumber) REFERENCES Person(IDNumber) ON DELETE CASCADE
);

-- Donor Table (Subtype)
CREATE TABLE Donor (
    IDNumber VARCHAR(50) PRIMARY KEY,
    AnonymousPreference BIT DEFAULT 0,
    FOREIGN KEY (IDNumber) REFERENCES Person(IDNumber) ON DELETE CASCADE
);

-- Ranger Table (Subtype)
CREATE TABLE Ranger (
    IDNumber VARCHAR(50) PRIMARY KEY,
    MentorID VARCHAR(50),
    FOREIGN KEY (IDNumber) REFERENCES Person(IDNumber) ON DELETE CASCADE,
    FOREIGN KEY (MentorID) REFERENCES Ranger(IDNumber)
);

-- Ranger Certifications (Multi-valued attribute)
CREATE TABLE RangerCertification (
    IDNumber VARCHAR(50),
    Certification VARCHAR(200),
    PRIMARY KEY (IDNumber, Certification),
    FOREIGN KEY (IDNumber) REFERENCES Ranger(IDNumber) ON DELETE CASCADE
);

-- Mentorship relationship with start date
CREATE TABLE Mentors (
    MentorID VARCHAR(50),
    MenteeID VARCHAR(50),
    StartDate DATE NOT NULL,
    PRIMARY KEY (MentorID, MenteeID),
    FOREIGN KEY (MentorID) REFERENCES Ranger(IDNumber),
    FOREIGN KEY (MenteeID) REFERENCES Ranger(IDNumber),
    CHECK (MentorID != MenteeID)
);

-- Researcher Table (Subtype)
CREATE TABLE Researcher (
    IDNumber VARCHAR(50) PRIMARY KEY,
    ResearchField VARCHAR(200) NOT NULL,
    HireDate DATE NOT NULL,
    Salary DECIMAL(12, 2),
    FOREIGN KEY (IDNumber) REFERENCES Person(IDNumber) ON DELETE CASCADE
);

-- National Park Table
CREATE TABLE NationalPark (
    Name VARCHAR(200) PRIMARY KEY,
    Street VARCHAR(200) NOT NULL,
    City VARCHAR(100) NOT NULL,
    State VARCHAR(50) NOT NULL,
    PostalCode VARCHAR(20) NOT NULL,
    EstablishedDate DATE NOT NULL,
    VisitorCapacity INT NOT NULL
);

-- Conservation Project Table
CREATE TABLE ConservationProject (
    ProjectID VARCHAR(50) PRIMARY KEY,
    Name VARCHAR(200) NOT NULL,
    StartDate DATE NOT NULL,
    Budget DECIMAL(15, 2) NOT NULL
);

-- Project Site relationship (Many-to-Many: Projects and Parks)
CREATE TABLE ProjectSite (
    ProjectID VARCHAR(50),
    ParkName VARCHAR(200),
    PRIMARY KEY (ProjectID, ParkName),
    FOREIGN KEY (ProjectID) REFERENCES ConservationProject(ProjectID) ON DELETE CASCADE,
    FOREIGN KEY (ParkName) REFERENCES NationalPark(Name) ON DELETE CASCADE
);

-- Ranger Team Table
CREATE TABLE RangerTeam (
    TeamID VARCHAR(50) PRIMARY KEY,
    FocusArea VARCHAR(200) NOT NULL,
    FormationDate DATE NOT NULL,
    TeamLeader VARCHAR(50),
    OverseeingResearcher VARCHAR(50)
    FOREIGN KEY (TeamLeader) REFERENCES Ranger(IDNumber),
);

-- Rangers in Parks (Many-to-Many: Teams and Parks)
CREATE TABLE TeamParks (
    TeamID VARCHAR(50),
    ParkName VARCHAR(200),
    PRIMARY KEY (TeamID, ParkName),
    FOREIGN KEY (TeamID) REFERENCES RangerTeam(TeamID) ON DELETE CASCADE,
    FOREIGN KEY (ParkName) REFERENCES NationalPark(Name) ON DELETE CASCADE
);

-- Assigned relationship (Rangers assigned to at most one team)
CREATE TABLE Assigned (
    RangerID VARCHAR(50) PRIMARY KEY,
    TeamID VARCHAR(50) NOT NULL,
    StartDate DATE NOT NULL,
    Active BIT DEFAULT 1,
    TeamLeader BIT DEFAULT 0,
    FOREIGN KEY (RangerID) REFERENCES Ranger(IDNumber) ON DELETE CASCADE,
    FOREIGN KEY (TeamID) REFERENCES RangerTeam(TeamID)
);

-- Reports To relationship (Researcher oversees Teams)
CREATE TABLE ReportsTo (
    TeamID VARCHAR(50),
    ResearcherID VARCHAR(50),
    ReportDate DATE,
    ActivitiesSummary TEXT NOT NULL,
    PRIMARY KEY (TeamID, ResearcherID, ReportDate),
    FOREIGN KEY (TeamID) REFERENCES RangerTeam(TeamID) ON DELETE CASCADE,
    FOREIGN KEY (ResearcherID) REFERENCES Researcher(IDNumber)
);

-- Program Table
CREATE TABLE Program (
    ParkName VARCHAR(200),
    Name VARCHAR(200),
    Type VARCHAR(100) NOT NULL,
    StartDate DATE NOT NULL,
    DurationHrs INT NOT NULL,
    PRIMARY KEY (ParkName, Name),
    FOREIGN KEY (ParkName) REFERENCES NationalPark(Name) ON DELETE CASCADE
);

-- Program Site relationship 
CREATE TABLE ProgramSite (
    ParkName VARCHAR(200),
    ProgramName VARCHAR(200),
    PRIMARY KEY (ParkName, ProgramName),
    FOREIGN KEY (ParkName, ProgramName) REFERENCES Program(ParkName, Name) ON DELETE CASCADE
);

-- Enrolls relationship (Visitors enroll in Programs)
CREATE TABLE Enrolls (
    VisitorID VARCHAR(50),
    ParkName VARCHAR(200),
    ProgramName VARCHAR(200),
    VisitDate DATE,
    AccessibilityNeeds TEXT  NOT NULL,
    PRIMARY KEY (VisitorID, ParkName, ProgramName, VisitDate),
    FOREIGN KEY (VisitorID) REFERENCES Visitor(IDNumber) ON DELETE CASCADE,
    FOREIGN KEY (ParkName, ProgramName) REFERENCES Program(ParkName, Name)
);

-- Park Pass Table
CREATE TABLE ParkPass (
    PassID VARCHAR(50) PRIMARY KEY,
    Type VARCHAR(50),
    ExpirationDate DATE
);

-- Holds relationship (Visitors hold Park Passes)
CREATE TABLE Holds (
    VisitorID VARCHAR(50),
    PassID VARCHAR(50),
    PRIMARY KEY (VisitorID, PassID),
    FOREIGN KEY (VisitorID) REFERENCES Visitor(IDNumber) ON DELETE CASCADE,
    FOREIGN KEY (PassID) REFERENCES ParkPass(PassID) ON DELETE CASCADE
);

-- Donation Table
CREATE TABLE Donation (
    DonationID INT IDENTITY(1,1) PRIMARY KEY,
    DonorID VARCHAR(50) NOT NULL,
    Date DATE NOT NULL,
    Amount DECIMAL(12, 2) NOT NULL,
    CampaignName VARCHAR(200),
    FOREIGN KEY (DonorID) REFERENCES Donor(IDNumber) ON DELETE CASCADE
);


-- Check Donation (Subtype)
CREATE TABLE CheckDonation (
    DonationID INT PRIMARY KEY,
    CheckNumber VARCHAR(50) NOT NULL,
    FOREIGN KEY (DonationID) REFERENCES Donation(DonationID) ON DELETE CASCADE
);

-- Card Donation (Subtype)
CREATE TABLE CardDonation (
    DonationID INT PRIMARY KEY,
    CardType VARCHAR(50) NOT NULL,
    LastFour CHAR(4) NOT NULL,
    ExpirationDate DATE NOT NULL,
    FOREIGN KEY (DonationID) REFERENCES Donation(DonationID) ON DELETE CASCADE
);


-- Views for Derived Attributes

-- View to calculate Age from DOB
GO
CREATE VIEW PersonWithAge AS
SELECT 
    p.*,
    DATEDIFF(YEAR, p.DOB, GETDATE()) - 
        CASE  -- Handle incorrect DOB entries
            WHEN DATEADD(YEAR, DATEDIFF(YEAR, p.DOB, GETDATE()), p.DOB) > GETDATE() 
            THEN 1 
            ELSE 0 
        END AS Age
FROM Person p;
GO

-- View to calculate Years of Service for Rangers
CREATE VIEW RangerWithService AS
SELECT 
    a.RangerID,
    a.TeamID,
    a.StartDate,
    a.Active,
    a.TeamLeader,
    DATEDIFF(YEAR, a.StartDate, GETDATE()) - 
        CASE  -- Handle future Start Dates
            WHEN DATEADD(YEAR, DATEDIFF(YEAR, a.StartDate, GETDATE()), a.StartDate) > GETDATE() 
            THEN 1 
            ELSE 0 
        END AS YearsOfService
FROM Assigned a;
GO

-- Indexes for Performance

/*
1.  Insert a new visitor into the database and associate them with one or more park programs — Frequency: 10 per day
AVOID Indexing Visitor
2.  Insert a new ranger into the database and assign them to a ranger team — Frequency: 2 per month
3.  Insert a new ranger team into the database and set its leader — Frequency: 1 per month
4.  Insert a new donation from a donor — Frequency: 5 per day
AVOID Indexing Donation

5.  Insert a new researcher into the database and associate them with one or more ranger teams — Frequency: 1 per year
6.  Insert a report submitted by a ranger team to a researcher — Frequency: 10 per month
7.  Insert a new park program into the database for a specific park — Frequency: 2 per month
8.  Retrieve the names and contact information of all emergency contacts for a specific person — Frequency: 2 per week
NEEDS Index on Person (LastName)
9.  Retrieve the list of visitors enrolled in a specific park program, including their accessibility needs — Frequency: 2 per week
NEEDS Index on Program (ParkName, Name, StartDate)
10. Retrieve all park programs for a specific park that started after a given date — Frequency: 1 per month
NEEDS Index on Program (ParkName, Name)
11. Retrieve the total and average donation amount received in a month from all anonymous donors (sorted by total desc) — Frequency: 1 per month
12. Retrieve the list of rangers in a team, including their certifications, years of service and their role in the team (leader or member) — Frequency: 4 per year
13. Retrieve the names, IDs, contact information, and newsletter subscription status of all individuals in the database — Frequency: 1 per week
14. Update the salary of researchers overseeing more than one ranger team by a 3% increase — Frequency: 1 per year
15. Delete visitors who have not enrolled in any park programs and whose park passes have expired — Frequency: 2 per year
*/


CREATE INDEX IX_Person_LastName ON Person(LastName) -- Query 8 Speed (HIGH USE);
CREATE INDEX IX_Program ON Program(ParkName, Name); -- Query 9 Speed (HIGH USE)
CREATE INDEX IX_Donation ON Donation(Date); -- Query 11 Speed (HIGH USE)

/*
Debug Print
SELECT * FROM INFORMATION_SCHEMA.TABLES
*/

-- Minimal dummy data for testing
-- Insert order respects foreign keys: start with Person and independent tables.


-- 1) Persons (supertype) - create distinct people for each role
INSERT INTO Person (IDNumber, FirstName, LastName, MiddleInitial, DOB, Gender, Street, City, State, PostalCode, NewsletterSubscribed)
VALUES
('P001','Paulina','Person','A','1990-01-01','Female','1 Person St','Norman','OK','12345',0),
('D001','Donner','Donor','','1975-02-02','Male','2 Donor Ave','Norman','OK','12345',0),
('D002','Anonymous','Donor','D','1975-02-02','Male','2 Donor Ave','Norman','OK','12345',0),
('D003','Anonymous','Donor','D','1970-02-02','Female','3 Donor Ave','Norman','OK','12345',0),
('D004','Anonymous','Donor','D','1973-02-02','Male','4 Donor Ave','Norman','OK','12345',1),
('V001','Veronica','Visitor','V','1990-03-03','Female','3 Visitor Rd','Norman','OK','12345',0),
('V002','Vex','Visitor','V','1990-03-03','Male','3 Visitor Rd','Norman','OK','12345',0),

('R001','Randy','Ranger','R','1985-04-04','Male','4 Ranger Ln','Norman','OK','12345',0),
('R002','Reagan','Ranger','R','1992-05-05','Female','5 Ranger Ln','Norman','OK','12345',0),
('R003','Rocco','Ranger','R','1992-05-05','Male','5 Ranger Ln','Norman','OK','12345',0),
('R004','Raisin','Ranger','R','1962-05-05','Male','5 Ranger Ln','Norman','OK','12345',0),
('R005','Rolly','Ranger','R','1992-02-05','Female','5 Ranger Ln','Norman','OK','12345',1),
('R006','Rascal','Ranger','R','1992-01-05','Male','3 Ranger Ln','Norman','OK','12345',0),
('R007','Rupert','Ranger','R','1992-02-05','Male','6 Ranger Ln','Norman','OK','12345',1),
('R008','Rudy','Ranger','R','1992-06-05','Male','8 Ranger Ln','Norman','OK','12345',0),
('R009','Rabies','Ranger','R','1992-05-05','Male','10 Ranger Ln','Norman','OK','12345',1),
('R010','Ron','Ranger','R','1992-05-05','Male','9 Ranger Ln','Norman','OK','12345',0),

('S001','John','Researcher','S','1982-06-06','Male','3 Research Rd','Norman','OK','12345',0),
('S002','Jane','Researcher','S','1982-06-06','Male','16 Research Rd','Norman','OK','12345',1),
('S003','Joshua','Researcher','S','1982-06-06','Male','26 Research Rd','Norman','OK','12345',0),
('S004','Jill','Researcher','S','1982-06-06','Male','446 Research Rd','Norman','OK','12345',1),
('S005','Johnpaul','Researcher','S','1982-06-06','Male','61 Research Rd','Norman','OK','12345',0);

SELECT * FROM Person;

-- 2) Person multi-valued attributes and emergency contact
INSERT INTO PersonPhoneNumber (IDNumber, PhoneNumber) VALUES ('P001','555-5555');
INSERT INTO PersonEmailAddress (IDNumber, EmailAddress) VALUES ('P001','paulina@example.org');
INSERT INTO EmergencyContact (IDNumber, Name, Relationship, PhoneNumber) VALUES ('P001','Cameron Contact','Friend','555-0000');

SELECT * FROM PersonPhoneNumber;
SELECT * FROM PersonEmailAddress;
SELECT * FROM EmergencyContact;

-- 3) Subtypes that reference Person
INSERT INTO Visitor (IDNumber) VALUES ('V001');
INSERT INTO Visitor (IDNumber) VALUES ('V002');

INSERT INTO Donor (IDNumber, AnonymousPreference) VALUES ('D001', 0);
INSERT INTO Donor (IDNumber, AnonymousPreference) VALUES ('D002', 1);
INSERT INTO Donor (IDNumber, AnonymousPreference) VALUES ('D003', 1);
INSERT INTO Donor (IDNumber, AnonymousPreference) VALUES ('D004', 1);

SELECT * FROM Visitor;
SELECT * FROM Donor;

INSERT INTO Ranger (IDNumber, MentorID) VALUES ('R001', NULL);
INSERT INTO Ranger (IDNumber, MentorID) VALUES ('R002', 'R001');
INSERT INTO Ranger (IDNumber, MentorID) VALUES ('R003', NULL);
INSERT INTO Ranger (IDNumber, MentorID) VALUES ('R004', NULL);
INSERT INTO Ranger (IDNumber, MentorID) VALUES ('R005', NULL);
INSERT INTO Ranger (IDNumber, MentorID) VALUES ('R006', NULL);
INSERT INTO Ranger (IDNumber, MentorID) VALUES ('R007', NULL);
INSERT INTO Ranger (IDNumber, MentorID) VALUES ('R008', NULL);
INSERT INTO Ranger (IDNumber, MentorID) VALUES ('R009', NULL);
INSERT INTO Ranger (IDNumber, MentorID) VALUES ('R010', NULL);

INSERT INTO Researcher (IDNumber, ResearchField, HireDate, Salary) VALUES ('S001','BioGeoChemistry','2020-01-15',60000.00);
INSERT INTO Researcher (IDNumber, ResearchField, HireDate, Salary) VALUES ('S002','Carbon Tracking','2020-01-15',100000.00);
INSERT INTO Researcher (IDNumber, ResearchField, HireDate, Salary) VALUES ('S003','Equestrian','2020-03-15',95000.00);
INSERT INTO Researcher (IDNumber, ResearchField, HireDate, Salary) VALUES ('S004','Marine Biology','2020-01-15',23000.00);
INSERT INTO Researcher (IDNumber, ResearchField, HireDate, Salary) VALUES ('S005','Deep Sea','2023-01-15',60000.00);

SELECT * FROM Ranger;
SELECT * FROM Researcher;

-- 4) Ranger-specific data
INSERT INTO RangerCertification (IDNumber, Certification) VALUES ('R001','Wilderness First Aid');
INSERT INTO Mentors (MentorID, MenteeID, StartDate) VALUES ('R001','R002','2023-01-01');

SELECT * FROM RangerCertification;
SELECT * FROM Mentors;

-- 5) Parks and projects
INSERT INTO NationalPark (Name, Street, City, State, PostalCode, EstablishedDate, VisitorCapacity)
VALUES ('Sutton National Park','100 Park Rd','Norman','OK','12345','1970-01-01',1000);

INSERT INTO ConservationProject (ProjectID, Name, StartDate, Budget) VALUES ('CP001','Save The Turtles','2024-01-01',50000.00);
INSERT INTO ProjectSite (ProjectID, ParkName) VALUES ('CP001','Sutton National Park');

SELECT * FROM NationalPark;
SELECT * FROM ConservationProject;
SELECT * FROM ProjectSite;

-- 6) Ranger team and team <-> park mapping
INSERT INTO RangerTeam (TeamID, FocusArea, FormationDate, TeamLeader, OverseeingResearcher)
VALUES ('T001','Habitat Restoration','2022-05-01','R001','S001');
INSERT INTO TeamParks (TeamID, ParkName) VALUES ('T001','Sutton National Park');

SELECT * FROM RangerTeam;
SELECT * FROM TeamParks;

-- 7) Assign a ranger to the team
INSERT INTO Assigned (RangerID, TeamID, StartDate, Active, TeamLeader) VALUES ('R002','T001','2024-02-01',1,0);

SELECT * FROM Assigned;

-- 8) ReportsTo (researcher oversees team)
INSERT INTO ReportsTo (TeamID, ResearcherID, ReportDate, ActivitiesSummary) VALUES ('T001','S001','2025-01-01','Initial report');

SELECT * FROM ReportsTo;

-- 9) Programs and enrollment
INSERT INTO Program (ParkName, Name, Type, StartDate, DurationHrs) VALUES ('Sutton National Park','Intro Hike','Education','2025-06-01',3);
INSERT INTO ProgramSite (ParkName, ProgramName) VALUES ('Sutton National Park','Intro Hike');
INSERT INTO Enrolls (VisitorID, ParkName, ProgramName, VisitDate, AccessibilityNeeds) VALUES ('V001','Sutton National Park','Intro Hike','2025-07-01','None');

SELECT * FROM Program;
SELECT * FROM ProgramSite;
SELECT * FROM Enrolls;

-- 10) Park pass and holds
INSERT INTO ParkPass (PassID, Type, ExpirationDate) VALUES ('PASS001','Annual','2026-12-31');
INSERT INTO ParkPass (PassID, Type, ExpirationDate) VALUES ('PASS002','Annual','2023-12-31');

INSERT INTO Holds (VisitorID, PassID) VALUES ('V001','PASS001');
INSERT INTO Holds (VisitorID, PassID) VALUES ('V002','PASS002');

SELECT * FROM ParkPass;
SELECT * FROM Holds;

-- 11) Donations (use IDENTITY_INSERT to set a known DonationID for subtype rows)
SET IDENTITY_INSERT Donation ON;
INSERT INTO Donation (DonationID, DonorID, Date, Amount, CampaignName) VALUES (1,'D001','2025-11-10',100.00,'Test Campaign');
SET IDENTITY_INSERT Donation OFF;

INSERT INTO CheckDonation (DonationID, CheckNumber) VALUES (1,'CHK12345');
INSERT INTO CardDonation (DonationID, CardType, LastFour, ExpirationDate) VALUES (1,'Visa','4242','2026-01-01');

SELECT * FROM CheckDonation;
SELECT * FROM CardDonation;

-- 12) Simple selects to show inserted rows 

-- End of dummy seed data

/*
Select Everything (For debug and state checks) 

SELECT * From Donation




SELECT * FROM Person;
SELECT * FROM PersonPhoneNumber;
SELECT * FROM PersonEmailAddress;
SELECT * FROM EmergencyContact;
SELECT * FROM Visitor;
SELECT * FROM Donor;
SELECT * FROM Ranger;
SELECT * FROM Researcher;
SELECT * FROM RangerCertification;
SELECT * FROM Mentors;

SELECT * FROM NationalPark;
SELECT * FROM ConservationProject;
SELECT * FROM ProjectSite;

SELECT * FROM RangerTeam;
SELECT * FROM TeamParks;
SELECT * FROM Assigned;
SELECT * FROM ReportsTo;

SELECT * FROM Program;
SELECT * FROM ProgramSite;
SELECT * FROM Enrolls;

SELECT * FROM ParkPass;
SELECT * FROM Holds;

SELECT * FROM CheckDonation;
SELECT * FROM CardDonation;

SELECT * From Donation
*/