/*
DROP PROCEDURE IF EXISTS newVisitorQuery1;
DROP PROCEDURE IF EXISTS associateProgramQuery1;
DROP PROCEDURE IF EXISTS newRangerQuery2;
DROP PROCEDURE IF EXISTS addCertificationQuery2;
DROP PROCEDURE IF EXISTS addMentorshipQuery2;
DROP PROCEDURE IF EXISTS assignTeamQuery2;
DROP PROCEDURE IF EXISTS createTeamQuery3;
DROP PROCEDURE IF EXISTS insertDonationQuery4;
DROP PROCEDURE IF EXISTS insertResearcherQuery5;
DROP PROCEDURE IF EXISTS assignResearcherForTeamQuery5
DROP PROCEDURE IF EXISTS submitReportQuery6;
DROP PROCEDURE IF EXISTS addProgramQuery7;
DROP PROCEDURE IF EXISTS retrieveEmergencyContactsQuery8;
DROP PROCEDURE IF EXISTS retrieveVisitorsInProgramQuery9;
DROP PROCEDURE IF EXISTS retrieveParkProgramsAfterStartDateQuery10;
DROP PROCEDURE IF EXISTS retrieveTotalAndAvgPerDonorQuery11;
DROP PROCEDURE IF EXISTS retrieveRangersInTeamQuery12;
DROP PROCEDURE IF EXISTS retrieveAllPeopleQuery13;
DROP PROCEDURE IF EXISTS giveMultiteamResearchersRaiseQuery14;
DROP PROCEDURE IF EXISTS deleteNonEnrolledAndExpiredUsersQuery15;
*/

----------------------------------------------------------------------
-- 1.  Insert a new visitor into the database and associate them with one or more park programs — Frequency: 10 per day

CREATE PROCEDURE newVisitorQuery1
@IDNumber VARCHAR(50) ,
@FirstName VARCHAR(100) ,
@LastName VARCHAR(100) ,
@MiddleInitial CHAR(1),
@DOB DATE ,
    -- Derived Age in View
@Gender VARCHAR(20) ,
@Street VARCHAR(200) ,
@City VARCHAR(100) ,
@State VARCHAR(50) ,
@PostalCode VARCHAR(20) ,
@NewsletterSubscribed BIT


AS
BEGIN
INSERT INTO Person (IDNumber, FirstName, LastName, MiddleInitial, DOB, Gender, Street, City, State, PostalCode, NewsletterSubscribed) 
VALUES (@IDNumber, @FirstName, @LastName, @MiddleInitial, @DOB, @Gender, @Street, @City, @State, @PostalCode, @NewsletterSubscribed);

INSERT INTO Visitor(IDNumber) VALUES (@IDNumber);
-- Debug print
SELECT * FROM Visitor
WHERE IDNumber = @IDNumber;
END
----------------------------------------------------------------------


GO
CREATE PROCEDURE associateProgramQuery1
@VisitorID VARCHAR(50),
@ParkName VARCHAR(200),
@ProgramName VARCHAR(200),
@VisitDate DATE,
@AccessibilityNeeds TEXT 

AS
BEGIN

INSERT INTO Enrolls(VisitorID, ParkName, ProgramName, VisitDate, AccessibilityNeeds) VALUES
(@VisitorID, @ParkName, @ProgramName, @VisitDate, @AccessibilityNeeds);

-- Debug print
SELECT * FROM Enrolls
WHERE VisitorID = @VisitorID;

END

----------------------------------------------------------------------

-- 2.  Insert a new ranger into the database and assign them to a ranger team — Frequency: 2 per month


GO

CREATE PROCEDURE newRangerQuery2
@IDNumber VARCHAR(50) ,
@FirstName VARCHAR(100) ,
@LastName VARCHAR(100) ,
@MiddleInitial CHAR(1),
@DOB DATE ,
    -- Derived Age in View
@Gender VARCHAR(20) ,
@Street VARCHAR(200) ,
@City VARCHAR(100) ,
@State VARCHAR(50) ,
@PostalCode VARCHAR(20) ,
@NewsletterSubscribed BIT,

-- Ranger Specific
@MentorID VARCHAR(50)


AS
BEGIN
INSERT INTO Person (IDNumber, FirstName, LastName, MiddleInitial, DOB, Gender, Street, City, State, PostalCode, NewsletterSubscribed) VALUES
(@IDNumber, @FirstName, @LastName, @MiddleInitial, @DOB, @Gender, @Street, @City, @State, @PostalCode, @NewsletterSubscribed);

INSERT INTO Ranger(IDNumber) VALUES (@IDNumber);
-- Debug print
SELECT * FROM Ranger
WHERE IDNumber = @IDNumber;
END


----------------------------------------------------------------------
GO

CREATE PROCEDURE addCertificationQuery2
@IDNumber VARCHAR(50) ,
@Certification VARCHAR(200)


AS
BEGIN
INSERT INTO RangerCertification (IDNumber, Certification) VALUES
(@IDNumber, @Certification);


-- Debug print
SELECT * FROM RangerCertification
WHERE IDNumber = @IDNumber;
END
----------------------------------------------------------------------
GO

CREATE PROCEDURE addMentorshipQuery2
@MentorID VARCHAR(50) ,
@MenteeID VARCHAR(50) ,
@StartDate DATE 
AS
BEGIN
INSERT INTO Mentors (MentorID, MenteeID, StartDate) VALUES
(@MentorID, @MenteeID, @StartDate);


-- Debug print
SELECT * FROM Mentors
WHERE MentorID = @MentorID AND MenteeID = @MenteeID;
END
----------------------------------------------------------------------
GO

CREATE PROCEDURE assignTeamQuery2
@RangerID VARCHAR(50) ,
@TeamID VARCHAR(50) ,
@StartDate Date ,
@Active BIT,
@TeamLeader BIT
AS
BEGIN
INSERT INTO Assigned(RangerID, TeamID, StartDate, Active, TeamLeader) VALUES
(@RangerID, @TeamID, @StartDate, @Active, @TeamLeader);


-- Debug print
SELECT * FROM Assigned
WHERE RangerID = @RangerID;
END
----------------------------------------------------------------------

--3.  Insert a new ranger team into the database and set its leader — Frequency: 1 per month


GO

CREATE PROCEDURE createTeamQuery3
@TeamID VARCHAR(50) ,
@FocusArea VARCHAR(200) ,
@FormationDate Date ,
@TeamLeader VARCHAR(50)
AS
BEGIN
INSERT INTO RangerTeam(TeamID, FocusArea, FormationDate, TeamLeader) VALUES
(@TeamID, @FocusArea, @FormationDate, @TeamLeader);

-- Assign the @TeamLeader to this Team and make them Leader.

DELETE FROM Assigned WHERE RangerID = @TeamLeader;

INSERT INTO Assigned(RangerID, TeamID, StartDate, Active, TeamLeader) VALUES
(@TeamLeader, @TeamID, CAST(GETDATE() AS DATE), 1, 1);


UPDATE Assigned
SET TeamID = @TeamID, TeamLeader = 1
WHERE RangerID = @TeamLeader;

-- Debug print
SELECT * FROM RangerTeam
WHERE TeamID = @TeamID;
END
----------------------------------------------------------------------

-- 4.  Insert a new donation from a donor — Frequency: 5 per day


GO

CREATE PROCEDURE insertDonationQuery4
@DonationID INT,
@DonorID VARCHAR(50),
@Date DATE,
@Amount DECIMAL(12, 2),
@CampaignName VARCHAR(200),
@DonationType VARCHAR(50) = NULL,
@CheckNumber VARCHAR(50) = NULL,
@CardType VARCHAR(50) = NULL,
@LastFour VARCHAR(4) = NULL,
@ExpirationDate DATE = NULL
AS
BEGIN

SET IDENTITY_INSERT [Donation] ON;
INSERT INTO [Donation](DonationID, DonorID, Date, Amount, CampaignName) VALUES
(@DonationID, @DonorID, @Date, @Amount, @CampaignName);
SET IDENTITY_INSERT [Donation] OFF;

-- Insert check donation if applicable
IF @DonationType = 'Check' AND @CheckNumber IS NOT NULL
BEGIN
    INSERT INTO CheckDonation(DonationID, CheckNumber) VALUES (@DonationID, @CheckNumber);
END

-- Insert card donation if applicable
IF @DonationType = 'Card' AND @CardType IS NOT NULL
BEGIN
    INSERT INTO CardDonation(DonationID, CardType, LastFour, ExpirationDate) VALUES 
    (@DonationID, @CardType, @LastFour, @ExpirationDate);
END

-- Debug print
SELECT * FROM Donation WHERE DonationID = @DonationID;
END
----------------------------------------------------------------------

-- 5.  Insert a new researcher into the database and associate them with one or more ranger teams — Frequency: 1 per year


GO

CREATE PROCEDURE insertResearcherQuery5
@IDNumber VARCHAR(50),
@FirstName VARCHAR(100),
@LastName VARCHAR(100),
@MiddleInitial CHAR(1),
@DOB DATE,
@Gender VARCHAR(20),
@Street VARCHAR(200),
@City VARCHAR(100),
@State VARCHAR(50),
@PostalCode VARCHAR(20),
@NewsletterSubscribed BIT,
@ResearchField VARCHAR(200),
@HireDate DATE ,
@Salary DECIMAL(12, 2) 
AS
BEGIN
INSERT INTO Person (IDNumber, FirstName, LastName, MiddleInitial, DOB, Gender, Street, City, State, PostalCode, NewsletterSubscribed) 
VALUES (@IDNumber, @FirstName, @LastName, @MiddleInitial, @DOB, @Gender, @Street, @City, @State, @PostalCode, @NewsletterSubscribed);

INSERT INTO Researcher(IDNumber, ResearchField, HireDate, Salary) VALUES
(@IDNumber, @ResearchField, @HireDate, @Salary);

-- Debug print
SELECT * FROM Researcher
WHERE IDNumber = @IDNumber;
END

----------------------------------------------------------------------

GO

CREATE PROCEDURE assignResearcherForTeamQuery5
@TeamID VARCHAR(50),
@OverseeingResearcher VARCHAR(50)
AS
BEGIN
    SET NOCOUNT ON;
    
    UPDATE RangerTeam
    SET OverseeingResearcher = @OverseeingResearcher
    WHERE TeamID = @TeamID;

    -- Debug print
    SELECT * FROM RangerTeam
    WHERE TeamID = @TeamID;
END
GO
----------------------------------------------------------------------
--6.  Insert a report submitted by a ranger team to a researcher — Frequency: 10 per month



CREATE PROCEDURE submitReportQuery6
@TeamID VARCHAR(50),
@ResearcherID VARCHAR(50),
@ReportDate Date,
@ActivitiesSummary TEXT
AS
BEGIN
INSERT INTO ReportsTo(TeamID, ResearcherID, ReportDate, ActivitiesSummary) VALUES
(@TeamID, @ResearcherID, @ReportDate, @ActivitiesSummary)


-- Debug print
SELECT * FROM ReportsTo
WHERE TeamID = @TeamID AND ResearcherID = @ResearcherID;
END
----------------------------------------------------------------------

--7.  Insert a new park program into the database for a specific park — Frequency: 2 per month

GO

CREATE PROCEDURE addProgramQuery7
@ParkName VARCHAR(200),
@Name VARCHAR(200),
@Type VARCHAR(100),
@StartDate DATE,
@DurationHrs INT
AS
BEGIN
INSERT INTO Program(ParkName, Name, Type, StartDate, DurationHrs) VALUES
(@ParkName, @Name, @Type, @StartDate, @DurationHrs)


-- Debug print
SELECT * FROM Program
WHERE ParkName = @ParkName;
END

----------------------------------------------------------------------

--8.  Retrieve the names and contact information of all emergency contacts for a specific person — Frequency: 2 per week


GO

CREATE PROCEDURE retrieveEmergencyContactsQuery8
@IDNumber VARCHAR(50),
@LastName VARCHAR(100),
@FirstName VARCHAR(100)
AS
BEGIN
SELECT E.Name, E.PhoneNumber 
FROM EmergencyContact E JOIN Person P ON E.IDNumber = P.IDNumber
WHERE P.LastName = @LastName AND P.FirstName = @FirstName;
END

----------------------------------------------------------------------

-- 9.  Retrieve the list of visitors enrolled in a specific park program, including their accessibility needs — Frequency: 2 per week


GO

CREATE PROCEDURE retrieveVisitorsInProgramQuery9
@ProgramName VARCHAR(200)
AS
BEGIN
SELECT P.FirstName, P.MiddleInitial, P.LastName, E.AccessibilityNeeds 
FROM Program Pr JOIN Enrolls E ON Pr.Name = E.ProgramName JOIN Visitor V on E.VisitorID = V.IDNumber JOIN Person P on V.IDNumber = P.IDNumber
WHERE Pr.Name = @ProgramName;

END

----------------------------------------------------------------------

-- 10. Retrieve all park programs for a specific park that started after a given date — Frequency: 1 per month


GO

CREATE PROCEDURE retrieveParkProgramsAfterStartDateQuery10
@ParkName VARCHAR(200),
@CutoffDate DATE
AS
BEGIN

SELECT Name 
FROM Program 
WHERE ParkName = @ParkName AND StartDate > @CutoffDate;

END


----------------------------------------------------------------------

-- 11. Retrieve the total and average donation amount received in a month from all anonymous donors. The result must be sorted by total amount of the donation in descending order - Frequency: 1/month.


GO

CREATE PROCEDURE retrieveTotalAndAvgPerDonorQuery11
@SelectedMonth DATE
AS
BEGIN

SELECT D.IDNumber, SUM(Do.Amount) AS TotalDonations, AVG(Do.Amount) AS AverageDonations
FROM Donor D JOIN Donation Do ON D.IDNumber = Do.DonorID 
WHERE D.AnonymousPreference = 1 AND MONTH(Do.Date) = MONTH(@SelectedMonth) AND YEAR(Do.Date) = YEAR(@SelectedMonth)
GROUP BY D.IDNumber
ORDER BY SUM(Do.Amount) DESC;

END

----------------------------------------------------------------------

-- 12. Retrieve the list of rangers in a team, including their certifications, years of service and their role in the team (leader or member) — Frequency: 4 per year

GO

CREATE PROCEDURE retrieveRangersInTeamQuery12
@TeamID VARCHAR(50)
AS
BEGIN

SELECT P.FirstName, P.MiddleInitial, P.LastName, R.IDNumber, C.Certification, A.TeamLeader, RWS.YearsOfService
FROM RangerTeam T JOIN Assigned A ON T.TeamID = A.TeamID JOIN RangerWithService RWS ON A.RangerID = RWS.RangerID JOIN Ranger R ON A.RangerID = R.IDNumber JOIN RangerCertification C ON R.IDNumber = C.IDNumber JOIN Person P ON C.IDNumber = P.IDNumber
WHERE T.TeamID = @TeamID
GROUP BY P.FirstName, P.MiddleInitial, P.LastName, R.IDNumber, C.Certification, A.TeamLeader, RWS.YearsOfService;

END


----------------------------------------------------------------------

-- 13. Retrieve the names, IDs, contact information, and newsletter subscription status of all individuals in the database — Frequency: 1 per week

GO

CREATE PROCEDURE retrieveAllPeopleQuery13
AS
BEGIN

SELECT P.FirstName, P.MiddleInitial, P.LastName, Pn.PhoneNumber, Pe.EmailAddress, P.NewsletterSubscribed
FROM Person P LEFT JOIN PersonPhoneNumber Pn ON P.IDNumber = Pn.IDNumber LEFT JOIN PersonEmailAddress Pe ON Pn.IDNumber = Pe.IDNumber
GROUP BY P.FirstName, P.MiddleInitial, P.LastName, Pn.PhoneNumber, Pe.EmailAddress, P.NewsletterSubscribed;

END

----------------------------------------------------------------------

-- 14. Update the salary of researchers overseeing more than one ranger team by a 3% increase — Frequency: 1 per year

GO

CREATE PROCEDURE giveMultiteamResearchersRaiseQuery14
AS
BEGIN

UPDATE Researcher
SET Salary = (Salary * 1.03)
WHERE IDNumber IN (
    SELECT R.IDNumber
    FROM Researcher R JOIN RangerTeam RT ON R.IDNumber = RT.OverseeingResearcher
    GROUP BY R.IDNumber
    HAVING COUNT(DISTINCT RT.TeamID) > 1
);

-- Debug Print

SELECT R.IDNumber
FROM Researcher R JOIN RangerTeam RT ON R.IDNumber = RT.OverseeingResearcher
GROUP BY R.IDNumber
HAVING COUNT(DISTINCT RT.TeamID) > 1;


END
DELETE FROM RangerTeam WHERE TeamID >= 'T003'
DELETE FROM Assigned WHERE TeamID >= 'T003'
SELECT * FROM Researcher
----------------------------------------------------------------------

-- 15. Delete visitors who have not enrolled in any park programs and whose park passes have expired — Frequency: 2 per year

GO

CREATE PROCEDURE deleteNonEnrolledAndExpiredUsersQuery15
AS
BEGIN

DELETE FROM Visitor
WHERE IDNumber IN (
    SELECT V.IDNumber
    FROM Visitor V JOIN Holds H ON V.IDNumber = H.VisitorID JOIN ParkPass PP ON H.PassID = PP.PassID
    WHERE PP.ExpirationDate < GETDATE()
      AND V.IDNumber NOT IN (
        SELECT VisitorID 
        FROM Enrolls
      )
);

END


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
11. Retrieve the total and average donation amount received in a month from all anonymous donors. The result must be sorted by total amount of the donation in descending order - Frequency: 1/month.
12. Retrieve the list of rangers in a team, including their certifications, years of service and their role in the team (leader or member) — Frequency: 4 per year
13. Retrieve the names, IDs, contact information, and newsletter subscription status of all individuals in the database — Frequency: 1 per week
14. Update the salary of researchers overseeing more than one ranger team by a 3% increase — Frequency: 1 per year
15. Delete visitors who have not enrolled in any park programs and whose park passes have expired — Frequency: 2 per year
*/
