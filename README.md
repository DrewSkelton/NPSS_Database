# The National Park Service System (NPSS) Database Project
The National Park Service System (NPSS) is a U.S. federal agency responsible for managing
national parks, their resources, visitors, and personnel. NPSS requires a database system to track
park operations, conservation efforts, visitors, staff, programs, and funding. Your task is to design
and implement a database system that meets the following requirements.

### Requirements
NPSS tracks individuals involved in its operations, categorized as visitors, rangers, researchers, or
donors. A person may belong to multiple categories (e.g., a ranger may also be a donor). For each
person, the database records their full name (first name, last name, optional middle initial), a unique
ID number (e.g., driver’s license or passport number), date of birth, gender, and address (street,
city, state, postal code). Additionally, multiple phone numbers and email addresses are stored. The
system calculates a person’s age based on their date of birth. NPSS sends a monthly park
newsletter, and the database tracks whether each person is subscribed. Each person may have
multiple emergency contacts, with the database storing each contact’s name, relationship to the
person, and phone number.

National parks are tracked by their unique name (e.g., Yellowstone, Yosemite), address (street,
city, state, postal code), establishment date, and visitor capacity. Each park hosts conservation
projects, identified by a project ID, name (e.g., “Wolf Reintroduction”), start date, and budget.
NPSS organizes conservation efforts through ranger teams, each identified by a unique team ID,
focus area (e.g., trail maintenance, wildlife protection), and formation date. A team may operate in
multiple parks, and a park may be served by multiple teams. Each ranger team includes at least
one ranger, and each ranger must be assigned to at most one team. The database records the
ranger’s start date, status (active or inactive) within the team, and calculates their years of service
based on the start date. One ranger per team is designated as the team leader, and this role is
tracked. Each ranger holds certifications (e.g., first aid, fire safety). A ranger may mentor at most
one other ranger, and each ranger may have at most one mentor, forming a mentorship hierarchy
with the mentorship start date recorded.

Each ranger team reports to one researcher for scientific oversight, though a researcher may
oversee multiple teams. Reports include the report date and a summary of activities. For each
researcher, the database stores their research field (e.g., ecology, geology), hire date, and salary.
Each national park offers programs such as guided hikes, birdwatching tours, or educational
workshops. Programs are identified by the park they belong to and their program name, with
additional attributes including type (e.g., recreational, educational), start date, and duration (in
hours). Visitors may enroll in multiple programs, and each program may have multiple visitors. The
database tracks each visitor’s visit date and accessibility needs (e.g., wheelchair access, guided
tours) for each program. Visitors may hold park passes, each identified by a pass ID, type (e.g.,
annual, day), and expiration date.

NPSS relies on donors for funding. Donors are tracked with a preference for anonymity. Each
donation is associated with a donor and includes the date, amount, and optional campaign name.
Donations may be made via check or credit card. For check donations, the database records the
check number. For credit card donations, it stores the card type, last four digits, and expiration
date.

### Queries and Their Frequencies for the NPSS Database System
1. Insert a new visitor into the database and associate them with one or more park
programs (10/day).
2. Insert a new ranger into the database and assign them to a ranger team (2/month).
3. Insert a new ranger team into the database and set its leader(1/month).
4. Insert a new donation from a donor (5/day).
5. Insert a new researcher into the database and associate them with one or more ranger
teams (1/year).
6. Insert a report submitted by a ranger team to a researcher (10/month).
7. Insert a new park program into the database for a specific park (2/month).
8. Retrieve the names and contact information of all emergency contacts for a specific
person (2/week).
9. Retrieve the list of visitors enrolled in a specific park program, including their accessibility
needs (2/week).
10. Retrieve all park programs for a specific park that started after a given date (1/month).
11. Retrieve the total and average donation amount received in a month from all anonymous
donors. The result must be sorted by total amount of the donation in descending order
(1/month).
12. Retrieve the list of rangers in a team, including their certifications, years of service and
their role in the team (leader or member) (4/year).
13. Retrieve the names, IDs, contact information, and newsletter subscription status of all
individuals in the database (1/week).
14. Update the salary of researchers overseeing more than one ranger team by a 3%
increase (1/year).
15. Delete visitors who have not enrolled in any park programs and whose park passes have
expired (2/year).

### TASKS TO BE PERFORMED

Task 1. (75 points): Design an ER diagram to represent the NPSS database defined in Section I.

Task 2. (30 Points): Convert the ER diagram in Task 1 to a Relational Database (i.e. a set of
relational schemas).

Task 3. (40 points):
3.1. Discuss choices of appropriate storage structures for each relational table assuming
that all types of storage structures discussed in class (Lecture Topic 4) are available.
For each table, identify the queries (from the list of the given queries) that access the
table, the type of each of those queries (insertion, deletion, random search, or range
search), the search keys (if any) involved in each of those queries, the frequency of
each of those queries, your choice of the file organization for the table, and your
detailed justifications. Use the following format to fill out your answers:
Table
Name
Query#
and Type
Search
Key
Query
Frequency
Selected File
Organization
Justifications

3.2. Discuss choices of storage structures for each relational table when implementing it in
Azure SQL Database (if different from the previous choices specified in 3.1). Part of
this task is for you to find and study the relevant documentation on your own.
Task 4. (25 points): Construct SQL statements to create tables and implement them on Azure
SQL Database. All CREATE statements must include appropriate constraints as defined in Task 2.
For each table, you must include SQL statements that create the same storage structure as the
one you selected for Azure SQL Database implementation in Task 3.2 (e.g., if you have decided
that a table X must have an index on attribute Y, then you must include an SQL statement to create
an index on attribute Y for table X).
Task 5. (Task 5 and Task 6 together = 130 points): Write SQL statements for all queries (1-15)
defined in part I. Write a Java application program that uses JDBC and Azure SQL Database to
implement all SQL queries (Options 1-15), two additional queries for import and export (Options
16-17), and the “Quit” option (Option 18) as specified in the menu given below. You are free to pick
any file format you wish to use for file import and export options. The program will stop execution
only when the user chooses the “Quit” option; otherwise, all options must be available for the user
to choose at all times. Your program must be commented properly.
WELCOME TO THE NATIONAL PARK SERVICE SYSTEM DATABASE
(1) Description of query 1
(2) Description of query 2
.
.
.
(15) Description of query 15
(16) Import: enter new teams from a data file until the file is empty (the user must be asked
to enter the input file name).
(17) Export: Retrieve names and mailing addresses of all people on the mailing list and
output them to a data file instead of screen (the user must be asked to enter the output file
name).
(18) Quit
Page 4 of 5
Task 6. Run the program created for Task 5 to test its correctness. To populate the database,
perform 5 queries for each type (1-7) and show the contents of the affected tables after those
queries are completed. To show database access is possible, perform 2 queries of each type (8-
10) and 1 query for each type (11-15). To show the import and export facilities are available, run
each option (16-17) once. To show the Quit option is available, run option (18) at least once. To
demonstrate that Azure SQL can detect errors, you also need to perform 3 queries of different
types that contain some errors.
Important Notes for the Java + JDBC + Azure SQL Database Part (Tasks 4 and 5):
Data manipulation and error checking must be done by Azure SQL Database. Your Java program
is only to create the menu, accept choices, form queries, submit them to Azure SQL Database for
execution, and display results or error messages.