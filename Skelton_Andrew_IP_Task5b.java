package PersonalProject;

import java.sql.SQLException;
import java.util.Scanner;
import java.sql.CallableStatement;
import java.sql.Connection;
import java.sql.DriverManager;
import java.sql.PreparedStatement;
import java.sql.ResultSet;
import java.io.BufferedReader;
import java.io.BufferedWriter;
import java.io.FileReader;
import java.io.FileWriter;
import java.io.IOException;

public class Skelton_Andrew_IP_Task5b {
    public static void main(String[] args) {
        String server = "server-name.database.windows.net";
        String database = "database-name";
        String user = "user";
        String password = "password";

        String connectionUrl = String.format("jdbc:sqlserver://%s:1433;databaseName=%s;user=%s;password=%s;encrypt=true;",
                server, database, user, password);

        int state = 0;
        Scanner scnr = new java.util.Scanner(System.in);
        while (state != 18) {
            System.out.println("Choose your next command:");
            System.out.println("1) Insert new Visitor (and optionally enroll in programs)");
            System.out.println("2) Insert new Ranger (and optionally assign certifications/mentorship/team)");
            System.out.println("3) Create new Ranger Team and set leader");
            System.out.println("4) Insert new Donation");
            System.out.println("5) Insert new Researcher (and optionally assign to team)");
            System.out.println("6) Submit a report from a team to a researcher");
            System.out.println("7) Add a new Park Program");
            System.out.println("8) Retrieve emergency contacts for a person");
            System.out.println("9) Retrieve visitors enrolled in a program");
            System.out.println("10) Retrieve park programs for a park after a date");
            System.out.println("11) Retrieve total and avg donation amount for anonymous donors in a month");
            System.out.println("12) Retrieve rangers in a team (with certifications, years of service, role)");
            System.out.println("13) Retrieve all people (names, contact info, newsletter status)");
            System.out.println("14) Give 3% raise to researchers overseeing >1 team");
            System.out.println("15) Delete visitors not enrolled and with expired passes");
            System.out.println("16) Import new teams from a data file");
            System.out.println("17) Export addresses of people on the newsletter list");
            System.out.println("18) Quit");

            try {
                state = Integer.parseInt(scnr.nextLine().trim());
            } catch (NumberFormatException nfe) {
                System.out.println("Please enter a number.");
                continue;
            }

            switch (state) {
                case 1:
                    newVisitor(connectionUrl, scnr);
                    break;
                case 2:
                    newRanger(connectionUrl, scnr);
                    break;
                case 3:
                    createTeam(connectionUrl, scnr);
                    break;
                case 4:
                    insertDonation(connectionUrl, scnr);
                    break;
                case 5:
                    insertResearcher(connectionUrl, scnr);
                    break;
                case 6:
                    submitReport(connectionUrl, scnr);
                    break;
                case 7:
                    addProgram(connectionUrl, scnr);
                    break;
                case 8:
                    retrieveEmergencyContacts(connectionUrl, scnr);
                    break;
                case 9: 
                    retrieveVisitorsInProgram(connectionUrl, scnr);
                    break;
                case 10:
                    retrieveParkProgramsAfterDate(connectionUrl, scnr);
                    break;
                case 11:
                    retrieveTotalAndAvgPerDonor(connectionUrl, scnr);
                    break;
                case 12:
                    retrieveRangersInTeam(connectionUrl, scnr);
                    break;
                case 13:
                    retrieveAllPeople(connectionUrl);
                    break;
                case 14:
                    giveMultiteamResearchersRaise(connectionUrl);
                    break;
                case 15:
                    deleteNonEnrolledAndExpiredUsers(connectionUrl);
                    break;
                case 16:
                    importRangerTeamsFromFile(connectionUrl, scnr);
                    break;
                case 17:
                    exportMailingListToFile(connectionUrl, scnr);
                    break;
                case 18:
                    System.out.println("Exiting");
                    break;
                default:
                    System.out.println("Please choose a valid input");
            }
        }
        scnr.close();
    }

    // Helper to print any ResultSet generically
    private static void printResultSet(ResultSet rs) throws SQLException {
        java.sql.ResultSetMetaData md = rs.getMetaData();
        int cols = md.getColumnCount();
        // print header
        for (int i = 1; i <= cols; i++) {
            System.out.print(md.getColumnLabel(i));
            if (i < cols) System.out.print(" | ");
        }
        System.out.println();
        while (rs.next()) {
            for (int i = 1; i <= cols; i++) {
                Object o = rs.getObject(i);
                System.out.print(o == null ? "NULL" : o.toString());
                if (i < cols) System.out.print(" | ");
            }
            System.out.println();
        }
    }

    // 1: Insert new visitor and optionally enroll in programs
    public static void newVisitor(String connectionUrl, Scanner scanner) {
        System.out.print("IDNumber: ");
        String id = scanner.nextLine().trim();
        System.out.print("FirstName: ");
        String first = scanner.nextLine().trim();
        System.out.print("LastName: ");
        String last = scanner.nextLine().trim();
        System.out.print("MiddleInitial (or blank): ");
        String mid = scanner.nextLine().trim();
        System.out.print("DOB (YYYY-MM-DD): ");
        String dobStr = scanner.nextLine().trim();
        System.out.print("Gender: ");
        String gender = scanner.nextLine().trim();
        System.out.print("Street: ");
        String street = scanner.nextLine().trim();
        System.out.print("City: ");
        String city = scanner.nextLine().trim();
        System.out.print("State: ");
        String state = scanner.nextLine().trim();
        System.out.print("PostalCode: ");
        String postal = scanner.nextLine().trim();
        System.out.print("NewsletterSubscribed (0 or 1): ");
        boolean news = scanner.nextLine().trim().equals("1");

        try (Connection connection = DriverManager.getConnection(connectionUrl)) {
            String query = "EXEC newVisitorQuery1 @IDNumber = ?, @FirstName = ?, @LastName = ?, @MiddleInitial = ?, @DOB = ?, @Gender = ?, @Street = ?, @City = ?, @State = ?, @PostalCode = ?, @NewsletterSubscribed = ?";
            PreparedStatement stmt = connection.prepareStatement(query);
            stmt.setString(1, id);
            stmt.setString(2, first);
            stmt.setString(3, last);
            stmt.setString(4, mid == null || mid.isEmpty() ? null : mid);
            stmt.setDate(5, java.sql.Date.valueOf(dobStr));
            stmt.setString(6, gender);
            stmt.setString(7, street);
            stmt.setString(8, city);
            stmt.setString(9, state);
            stmt.setString(10, postal);
            stmt.setBoolean(11, news);
            boolean hasResult = stmt.execute();
            // print any resultset returned (debug prints in SPs)
            if (hasResult) {
                try (ResultSet rs = stmt.getResultSet()) {
                    printResultSet(rs);
                }
            }

            // Optionally enroll in programs
            while (true) {
                System.out.print("Do you want to enroll this visitor in a program? (y/n): ");
                String yn = scanner.nextLine().trim().toLowerCase();
                if (!yn.equals("y")) break;
                System.out.print("ParkName: ");
                String park = scanner.nextLine().trim();
                System.out.print("ProgramName: ");
                String program = scanner.nextLine().trim();
                System.out.print("VisitDate (YYYY-MM-DD): ");
                String visit = scanner.nextLine().trim();
                System.out.print("AccessibilityNeeds: ");
                String acc = scanner.nextLine().trim();

                String q2 = "EXEC associateProgramQuery1 @VisitorID = ?, @ParkName = ?, @ProgramName = ?, @VisitDate = ?, @AccessibilityNeeds = ?";
                PreparedStatement s2 = connection.prepareStatement(q2);
                s2.setString(1, id);
                s2.setString(2, park);
                s2.setString(3, program);
                s2.setDate(4, java.sql.Date.valueOf(visit));
                s2.setString(5, acc);
                boolean r = s2.execute();
                if (r) {
                    try (ResultSet rs = s2.getResultSet()) {
                        printResultSet(rs);
                    }
                }
            }

        } catch (SQLException e) {
            e.printStackTrace();
        }
    }

    // 2: Insert new ranger and optional operations
    public static void newRanger(String connectionUrl, Scanner scanner) {
        System.out.print("IDNumber: ");
        String id = scanner.nextLine().trim();
        System.out.print("FirstName: ");
        String first = scanner.nextLine().trim();
        System.out.print("LastName: ");
        String last = scanner.nextLine().trim();
        System.out.print("MiddleInitial (or blank): ");
        String mid = scanner.nextLine().trim();
        System.out.print("DOB (YYYY-MM-DD): ");
        String dobStr = scanner.nextLine().trim();
        System.out.print("Gender: ");
        String gender = scanner.nextLine().trim();
        System.out.print("Street: ");
        String street = scanner.nextLine().trim();
        System.out.print("City: ");
        String city = scanner.nextLine().trim();
        System.out.print("State: ");
        String st = scanner.nextLine().trim();
        System.out.print("PostalCode: ");
        String postal = scanner.nextLine().trim();
        System.out.print("NewsletterSubscribed (0 or 1): ");
        boolean news = scanner.nextLine().trim().equals("1");
        System.out.print("MentorID (or blank): ");
        String mentor = scanner.nextLine().trim();

        try (Connection connection = DriverManager.getConnection(connectionUrl)) {
            String q = "EXEC newRangerQuery2 @IDNumber = ?, @FirstName = ?, @LastName = ?, @MiddleInitial = ?, @DOB = ?, @Gender = ?, @Street = ?, @City = ?, @State = ?, @PostalCode = ?, @NewsletterSubscribed = ?, @MentorID = ?";
            PreparedStatement stmnt = connection.prepareStatement(q);
            stmnt.setString(1, id);
            stmnt.setString(2, first);
            stmnt.setString(3, last);
            stmnt.setString(4, mid == null || mid.isEmpty() ? null : mid);
            stmnt.setDate(5, java.sql.Date.valueOf(dobStr));
            stmnt.setString(6, gender);
            stmnt.setString(7, street);
            stmnt.setString(8, city);
            stmnt.setString(9, st);
            stmnt.setString(10, postal);
            stmnt.setBoolean(11, news);
            stmnt.setString(12, mentor == null || mentor.isEmpty() ? null : mentor);
            boolean has = stmnt.execute();
            if (has) try (ResultSet rs = stmnt.getResultSet()) { printResultSet(rs); }

            // Optionally add certification, mentorship, assign team
            System.out.print("Add certification now? (y/n): ");
            if (scanner.nextLine().trim().equalsIgnoreCase("y")) {
                System.out.print("Certification: ");
                String cert = scanner.nextLine().trim();
                String q2 = "EXEC addCertificationQuery2 @IDNumber = ?, @Certification = ?";
                PreparedStatement s2 = connection.prepareStatement(q2);
                s2.setString(1, id);
                s2.setString(2, cert);
                boolean r = s2.execute();
                if (r) try (ResultSet rs = s2.getResultSet()) { printResultSet(rs); }
            }


            System.out.print("Add mentees now? (y/n): ");
            String selection = scanner.nextLine().trim();
            while(selection.equalsIgnoreCase("y")){
                System.out.print("MenteeID: ");
                String mentee = scanner.nextLine().trim();
                System.out.print("StartDate (YYYY-MM-DD): ");
                String sdate = scanner.nextLine().trim();
                String q3 = "EXEC addMentorshipQuery2 @MentorID = ?, @MenteeID = ?, @StartDate = ?";
                PreparedStatement s3 = connection.prepareStatement(q3);
                s3.setString(1, id);
                s3.setString(2, mentee);
                s3.setDate(3, java.sql.Date.valueOf(sdate));
                boolean r = s3.execute();
                if (r) try (ResultSet rs = s3.getResultSet()) { printResultSet(rs); }
                System.out.print("Add additional mentees now? (y/n): ");
                selection = scanner.nextLine().trim();
            }

            System.out.print("Assign to team now? (y/n): ");
            if (scanner.nextLine().trim().equalsIgnoreCase("y")) {
                System.out.print("TeamID: ");
                String team = scanner.nextLine().trim();
                System.out.print("StartDate (YYYY-MM-DD): ");
                String sdate = scanner.nextLine().trim();
                System.out.print("Active (0 or 1): ");
                boolean active = scanner.nextLine().trim().equals("1");
                System.out.print("TeamLeader (0 or 1): ");
                boolean leader = scanner.nextLine().trim().equals("1");
                String q4 = "EXEC assignTeamQuery2 @RangerID = ?, @TeamID = ?, @StartDate = ?, @Active = ?, @TeamLeader = ?";
                PreparedStatement s4 = connection.prepareStatement(q4);
                s4.setString(1, id);
                s4.setString(2, team);
                s4.setDate(3, java.sql.Date.valueOf(sdate));
                s4.setBoolean(4, active);
                s4.setBoolean(5, leader);
                boolean r = s4.execute();
                if (r) try (ResultSet rs = s4.getResultSet()) { printResultSet(rs); }
            }

        } catch (SQLException e) {
            e.printStackTrace();
        }
    }

    // 3: Create Ranger Team
    public static void createTeam(String connectionUrl, Scanner scanner) {
        System.out.print("TeamID: ");
        String tid = scanner.nextLine().trim();
        System.out.print("FocusArea: ");
        String focus = scanner.nextLine().trim();
        System.out.print("FormationDate (YYYY-MM-DD): ");
        String fdate = scanner.nextLine().trim();
        System.out.print("TeamLeader (RangerID) or blank: ");
        String leader = scanner.nextLine().trim();

        try (Connection connection = DriverManager.getConnection(connectionUrl)) {
            String q = "EXEC createTeamQuery3 @TeamID = ?, @FocusArea = ?, @FormationDate = ?, @TeamLeader = ?";
            PreparedStatement st = connection.prepareStatement(q);
            st.setString(1, tid);
            st.setString(2, focus);
            st.setDate(3, java.sql.Date.valueOf(fdate));
            st.setString(4, leader == null || leader.isEmpty() ? null : leader);
            boolean has = st.execute();
            if (has) try (ResultSet rs = st.getResultSet()) { printResultSet(rs); }
        } catch (SQLException e) { e.printStackTrace(); }
    }

    // 4: Insert Donation
    public static void insertDonation(String connectionUrl, Scanner scanner) {
        System.out.print("DonationID (int): ");
        int did = Integer.parseInt(scanner.nextLine().trim());
        System.out.print("DonorID: ");
        String donor = scanner.nextLine().trim();
        System.out.print("Date (YYYY-MM-DD): ");
        String date = scanner.nextLine().trim();
        System.out.print("Amount (decimal): ");
        String amount = scanner.nextLine().trim();
        System.out.print("CampaignName (or blank): ");
        String campaign = scanner.nextLine().trim();
        System.out.print("DonationType (Check/Card or blank): ");
        String donationType = scanner.nextLine().trim();
        
        String checkNumber = null;
        String cardType = null;
        String lastFour = null;
        String expirationDate = null;
        
        if ("Check".equalsIgnoreCase(donationType)) {
            System.out.print("CheckNumber: ");
            checkNumber = scanner.nextLine().trim();
        } else if ("Card".equalsIgnoreCase(donationType)) {
            System.out.print("CardType: ");
            cardType = scanner.nextLine().trim();
            System.out.print("LastFour: ");
            lastFour = scanner.nextLine().trim();
            System.out.print("ExpirationDate (YYYY-MM-DD): ");
            expirationDate = scanner.nextLine().trim();
        }

        try (Connection connection = DriverManager.getConnection(connectionUrl)) {
            String q = "EXEC insertDonationQuery4 @DonationID = ?, @DonorID = ?, @Date = ?, @Amount = ?, @CampaignName = ?, @DonationType = ?, @CheckNumber = ?, @CardType = ?, @LastFour = ?, @ExpirationDate = ?";
            PreparedStatement st = connection.prepareStatement(q);
            st.setInt(1, did);
            st.setString(2, donor);
            st.setDate(3, java.sql.Date.valueOf(date));
            st.setBigDecimal(4, new java.math.BigDecimal(amount));
            st.setString(5, campaign == null || campaign.isEmpty() ? null : campaign);
            st.setString(6, donationType == null || donationType.isEmpty() ? null : donationType);
            st.setString(7, checkNumber == null || checkNumber.isEmpty() ? null : checkNumber);
            st.setString(8, cardType == null || cardType.isEmpty() ? null : cardType);
            st.setString(9, lastFour == null || lastFour.isEmpty() ? null : lastFour);
            st.setDate(10, expirationDate == null || expirationDate.isEmpty() ? null : java.sql.Date.valueOf(expirationDate));
            boolean has = st.execute();
            if (has) try (ResultSet rs = st.getResultSet()) { printResultSet(rs); }
        } catch (SQLException e) { e.printStackTrace(); }
    }

    // 5: Insert Researcher and optionally assign to team
    public static void insertResearcher(String connectionUrl, Scanner scanner) {
        System.out.print("IDNumber: ");
        String id = scanner.nextLine().trim();
        System.out.print("FirstName: ");
        String first = scanner.nextLine().trim();
        System.out.print("LastName: ");
        String last = scanner.nextLine().trim();
        System.out.print("MiddleInitial (or blank): ");
        String mid = scanner.nextLine().trim();
        System.out.print("DOB (YYYY-MM-DD): ");
        String dobStr = scanner.nextLine().trim();
        System.out.print("Gender: ");
        String gender = scanner.nextLine().trim();
        System.out.print("Street: ");
        String street = scanner.nextLine().trim();
        System.out.print("City: ");
        String city = scanner.nextLine().trim();
        System.out.print("State: ");
        String state = scanner.nextLine().trim();
        System.out.print("PostalCode: ");
        String postal = scanner.nextLine().trim();
        System.out.print("NewsletterSubscribed (0 or 1): ");
        boolean news = scanner.nextLine().trim().equals("1");
        System.out.print("ResearchField: ");
        String field = scanner.nextLine().trim();
        System.out.print("HireDate (YYYY-MM-DD): ");
        String hdate = scanner.nextLine().trim();
        System.out.print("Salary (decimal): ");
        String sal = scanner.nextLine().trim();

        try (Connection connection = DriverManager.getConnection(connectionUrl)) {
            String q = "EXEC insertResearcherQuery5 @IDNumber = ?, @FirstName = ?, @LastName = ?, @MiddleInitial = ?, @DOB = ?, @Gender = ?, @Street = ?, @City = ?, @State = ?, @PostalCode = ?, @NewsletterSubscribed = ?, @ResearchField = ?, @HireDate = ?, @Salary = ?";
            PreparedStatement st = connection.prepareStatement(q);
            st.setString(1, id);
            st.setString(2, first);
            st.setString(3, last);
            st.setString(4, mid == null || mid.isEmpty() ? null : mid);
            st.setDate(5, java.sql.Date.valueOf(dobStr));
            st.setString(6, gender);
            st.setString(7, street);
            st.setString(8, city);
            st.setString(9, state);
            st.setString(10, postal);
            st.setBoolean(11, news);
            st.setString(12, field);
            st.setDate(13, java.sql.Date.valueOf(hdate));
            st.setBigDecimal(14, new java.math.BigDecimal(sal));
            boolean has = st.execute();
            if (has) try (ResultSet rs = st.getResultSet()) { printResultSet(rs); }


            System.out.print("Assign this researcher to oversee a team now? (y/n): ");
            if (scanner.nextLine().trim().equalsIgnoreCase("y")) {
                System.out.print("TeamID: ");
                String team = scanner.nextLine().trim();
                
                // Use direct EXEC instead of CallableStatement
                String q2 = "EXEC dbo.assignResearcherForTeamQuery5 @TeamID = ?, @OverseeingResearcher = ?";
                PreparedStatement s2 = connection.prepareStatement(q2);
                s2.setString(1, team);
                s2.setString(2, id);
                boolean r = s2.execute();
                if (r) try (ResultSet rs = s2.getResultSet()) { printResultSet(rs); }
                s2.close();
            }
            st.close();

        } catch (SQLException e) { 
            System.err.println("Error: " + e.getMessage());
            e.printStackTrace(); 
        }
    }

    // 6: Submit Report
    public static void submitReport(String connectionUrl, Scanner scanner) {
        System.out.print("TeamID: ");
        String team = scanner.nextLine().trim();
        System.out.print("ResearcherID: ");
        String researcher = scanner.nextLine().trim();
        System.out.print("ReportDate (YYYY-MM-DD): ");
        String date = scanner.nextLine().trim();
        System.out.print("ActivitiesSummary: ");
        String summary = scanner.nextLine().trim();

        try (Connection connection = DriverManager.getConnection(connectionUrl)) {
            String q = "EXEC submitReportQuery6 @TeamID = ?, @ResearcherID = ?, @ReportDate = ?, @ActivitiesSummary = ?";
            PreparedStatement st = connection.prepareStatement(q);
            st.setString(1, team);
            st.setString(2, researcher);
            st.setDate(3, java.sql.Date.valueOf(date));
            st.setString(4, summary);
            boolean has = st.execute();
            if (has) try (ResultSet rs = st.getResultSet()) { printResultSet(rs); }
        } catch (SQLException e) { e.printStackTrace(); }
    }

    // 7: Add Program
    public static void addProgram(String connectionUrl, Scanner scanner) {
        System.out.print("ParkName: ");
        String park = scanner.nextLine().trim();
        System.out.print("Name: ");
        String name = scanner.nextLine().trim();
        System.out.print("Type: ");
        String type = scanner.nextLine().trim();
        System.out.print("StartDate (YYYY-MM-DD): ");
        String sdate = scanner.nextLine().trim();
        System.out.print("DurationHrs (int): ");
        int dur = Integer.parseInt(scanner.nextLine().trim());

        try (Connection connection = DriverManager.getConnection(connectionUrl)) {
            String q = "EXEC addProgramQuery7 @ParkName = ?, @Name = ?, @Type = ?, @StartDate = ?, @DurationHrs = ?";
            PreparedStatement st = connection.prepareStatement(q);
            st.setString(1, park);
            st.setString(2, name);
            st.setString(3, type);
            st.setDate(4, java.sql.Date.valueOf(sdate));
            st.setInt(5, dur);
            boolean has = st.execute();
            if (has) try (ResultSet rs = st.getResultSet()) { printResultSet(rs); }
        } catch (SQLException e) { e.printStackTrace(); }
    }

    // 8: Retrieve emergency contacts
    public static void retrieveEmergencyContacts(String connectionUrl, Scanner scanner) {
        System.out.print("IDNumber (or leave blank to search by name): ");
        String id = scanner.nextLine().trim();
        String q;
        try (Connection connection = DriverManager.getConnection(connectionUrl)) {
            if (!id.isEmpty()) {
                q = "SELECT E.Name, E.PhoneNumber FROM EmergencyContact E WHERE E.IDNumber = ?";
                PreparedStatement st = connection.prepareStatement(q);
                st.setString(1, id);
                ResultSet rs = st.executeQuery();
                printResultSet(rs);
            } else {
                System.out.print("LastName: ");
                String last = scanner.nextLine().trim();
                System.out.print("FirstName: ");
                String first = scanner.nextLine().trim();
                String call = "EXEC retrieveEmergencyContactsQuery8 @IDNumber = NULL, @LastName = ?, @FirstName = ?";
                PreparedStatement st = connection.prepareStatement(call);
                st.setString(1, last);
                st.setString(2, first);
                boolean has = st.execute();
                if (has) try (ResultSet rs = st.getResultSet()) { printResultSet(rs); }
            }
        } catch (SQLException e) { e.printStackTrace(); }
    }

    // 9: Retrieve visitors in program
    public static void retrieveVisitorsInProgram(String connectionUrl, Scanner scanner) {
        System.out.print("ProgramName: ");
        String program = scanner.nextLine().trim();
        try (Connection connection = DriverManager.getConnection(connectionUrl)) {
            String q = "EXEC retrieveVisitorsInProgramQuery9 @ProgramName = ?";
            PreparedStatement st = connection.prepareStatement(q);
            st.setString(1, program);
            boolean has = st.execute();
            if (has) try (ResultSet rs = st.getResultSet()) { printResultSet(rs); }
        } catch (SQLException e) { e.printStackTrace(); }
    }

    // 10: Retrieve park programs after date
    public static void retrieveParkProgramsAfterDate(String connectionUrl, Scanner scanner) {
        System.out.print("ParkName: ");
        String park = scanner.nextLine().trim();
        System.out.print("CutoffDate (YYYY-MM-DD): ");
        String date = scanner.nextLine().trim();
        try (Connection connection = DriverManager.getConnection(connectionUrl)) {
            String q = "EXEC retrieveParkProgramsAfterStartDateQuery10 @ParkName = ?, @CutoffDate = ?";
            PreparedStatement st = connection.prepareStatement(q);
            st.setString(1, park);
            st.setDate(2, java.sql.Date.valueOf(date));
            boolean has = st.execute();
            if (has) try (ResultSet rs = st.getResultSet()) { printResultSet(rs); }
        } catch (SQLException e) { e.printStackTrace(); }
    }

    // 11: Retrieve total and avg per donor for anonymous donors in a month
    public static void retrieveTotalAndAvgPerDonor(String connectionUrl, Scanner scanner) {
        System.out.print("SelectedMonth (use any date in the month) YYYY-MM-DD: ");
        String m = scanner.nextLine().trim();
        try (Connection connection = DriverManager.getConnection(connectionUrl)) {
            String q = "EXEC retrieveTotalAndAvgPerDonorQuery11 @SelectedMonth = ?";
            PreparedStatement st = connection.prepareStatement(q);
            st.setDate(1, java.sql.Date.valueOf(m));
            boolean has = st.execute();
            if (has) try (ResultSet rs = st.getResultSet()) { printResultSet(rs); }
        } catch (SQLException e) { e.printStackTrace(); }
    }

    // 12: Retrieve rangers in team
    public static void retrieveRangersInTeam(String connectionUrl, Scanner scanner) {
        System.out.print("TeamID: ");
        String team = scanner.nextLine().trim();
        try (Connection connection = DriverManager.getConnection(connectionUrl)) {
            String q = "EXEC retrieveRangersInTeamQuery12 @TeamID = ?";
            PreparedStatement st = connection.prepareStatement(q);
            st.setString(1, team);
            boolean has = st.execute();
            if (has) try (ResultSet rs = st.getResultSet()) { printResultSet(rs); }
        } catch (SQLException e) { e.printStackTrace(); }
    }

    // 13: Retrieve all people
    public static void retrieveAllPeople(String connectionUrl) {
        try (Connection connection = DriverManager.getConnection(connectionUrl)) {
            String q = "EXEC retrieveAllPeopleQuery13";
            PreparedStatement st = connection.prepareStatement(q);
            boolean has = st.execute();
            if (has) try (ResultSet rs = st.getResultSet()) { printResultSet(rs); }
        } catch (SQLException e) { e.printStackTrace(); }
    }

    // 14: Give raises to multi-team researchers
    public static void giveMultiteamResearchersRaise(String connectionUrl) {
        try (Connection connection = DriverManager.getConnection(connectionUrl)) {
            String q = "EXEC giveMultiteamResearchersRaiseQuery14";
            PreparedStatement st = connection.prepareStatement(q);
            boolean has = st.execute();
            if (has) try (ResultSet rs = st.getResultSet()) { printResultSet(rs); }
        } catch (SQLException e) { e.printStackTrace(); }
    }

    // 15: Delete non-enrolled and expired visitors
    public static void deleteNonEnrolledAndExpiredUsers(String connectionUrl) {
        try (Connection connection = DriverManager.getConnection(connectionUrl)) {
            String q = "EXEC deleteNonEnrolledAndExpiredUsersQuery15";
            PreparedStatement st = connection.prepareStatement(q);
            boolean has = st.execute();
            if (has) try (ResultSet rs = st.getResultSet()) { printResultSet(rs); }
        } catch (SQLException e) { e.printStackTrace(); }
    }

    // 16: Import Ranger Teams from a CSV file (TeamID,FocusArea,FormationDate,TeamLeader[,OverseeingResearcher])
    public static void importRangerTeamsFromFile(String connectionUrl, Scanner scanner) {
        System.out.print("Enter input file path: ");
        String path = scanner.nextLine().trim();
        int total = 0, success = 0, failed = 0;
        try (BufferedReader br = new BufferedReader(new FileReader(path));
             Connection connection = DriverManager.getConnection(connectionUrl)) {
            String line;
            while ((line = br.readLine()) != null) {
                if (line.trim().isEmpty()) continue;
                total++;
                String[] parts = line.split(",", -1);
                if (parts.length < 3) {
                    System.out.println("Skipping malformed line " + total + ": " + line);
                    failed++;
                    continue;
                }
                String teamId = parts[0].trim();
                String focus = parts[1].trim();
                String formation = parts[2].trim();
                String leader = parts[3].trim();
                String researcher = parts[4].trim();
                // createTeamQuery3 expects: TeamID, FocusArea, FormationDate, TeamLeader
                String q = "EXEC createTeamQuery3 @TeamID = ?, @FocusArea = ?, @FormationDate = ?, @TeamLeader = ?";
                String q2 = "EXEC assignResearcherForTeamQuery5 @TeamID = ?, @OverseeingResearcher = ?";
                
                try (PreparedStatement st = connection.prepareStatement(q)) {
                    st.setString(1, teamId);
                    st.setString(2, focus);
                    st.setDate(3, java.sql.Date.valueOf(formation));
                    st.setString(4, leader);
                    boolean has = st.execute();
                    if (has) try (ResultSet rs = st.getResultSet()) { printResultSet(rs); }
                    success++;
                } catch (SQLException sqe) {
                    failed++;
                    System.out.println("Failed to import line " + total + ": " + sqe.getMessage());
                }
                try (PreparedStatement st = connection.prepareStatement(q2)) {
                    st.setString(1, teamId);
                    st.setString(2, researcher);
                    boolean has = st.execute();
                    if (has) try (ResultSet rs = st.getResultSet()) { printResultSet(rs); }
                } catch (SQLException sqe) {
                    sqe.printStackTrace();
                }
            }
            System.out.println(String.format("Import finished: total=%d, success=%d, failed=%d", total, success, failed));
        } catch (IOException | SQLException e) {
            e.printStackTrace();
        }
    }

    // 17: Export mailing list to a CSV file (FirstName,MiddleInitial,LastName,Street,City,State,PostalCode)
    public static void exportMailingListToFile(String connectionUrl, Scanner scanner) {
        System.out.print("Enter output file path: ");
        String path = scanner.nextLine().trim();
        String q = "SELECT FirstName, MiddleInitial, LastName, Street, City, State, PostalCode FROM Person WHERE NewsletterSubscribed = 1";
        try (Connection connection = DriverManager.getConnection(connectionUrl);
             PreparedStatement st = connection.prepareStatement(q);
             ResultSet rs = st.executeQuery();
             BufferedWriter bw = new BufferedWriter(new FileWriter(path))) {
            // header
            bw.write("FirstName,MiddleInitial,LastName,Street,City,State,PostalCode");
            bw.newLine();
            while (rs.next()) {
                String first = rs.getString("FirstName");
                String mid = rs.getString("MiddleInitial");
                String last = rs.getString("LastName");
                String street = rs.getString("Street");
                String city = rs.getString("City");
                String state = rs.getString("State");
                String postal = rs.getString("PostalCode");
                bw.write(String.join(",",
                        csvEscape(first), csvEscape(mid), csvEscape(last), csvEscape(street), csvEscape(city), csvEscape(state), csvEscape(postal)));
                bw.newLine();
            }
            System.out.println("Export complete: wrote mailing list to " + path);
        } catch (IOException | SQLException e) {
            e.printStackTrace();
        }
    }

    private static String csvEscape(String s) {
        if (s == null) return "";
        if (s.contains(",") || s.contains("\"") || s.contains("\n")) {
            return "\"" + s.replace("\"", "\"\"") + "\"";
        }
        return s;
    }

}


