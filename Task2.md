# Relational Database Schemas for NPSS

## Notation Convention
- **Bold** = Primary Key
- *Italic* = Foreign Key
- Underline in composite keys shown as (**attr1**, **attr2**)

---

## 1. Person and Subtype Schemas

### Person
**Person**(**IDNumber**, FirstName, LastName, MiddleInitial, DOB, Gender, Street, City, State, PostalCode, NewsletterSubscribed)

### Person Multi-valued Attributes
**PersonPhoneNumber**(**IDNumber**, **PhoneNumber**)
- *IDNumber* references Person

**PersonEmailAddress**(**IDNumber**, **EmailAddress**)
- *IDNumber* references Person

### Emergency Contact
**EmergencyContact**(**IDNumber**, **Name**, **PhoneNumber**, Relationship)
- *IDNumber* references Person

### Person Subtypes (Disjoint, Partial)
**Visitor**(**IDNumber**)
- *IDNumber* references Person

**Donor**(**IDNumber**, AnonymousPreference)
- *IDNumber* references Person

**Ranger**(**IDNumber**, *MentorID*)
- *IDNumber* references Person
- *MentorID* references Ranger(IDNumber)

**Researcher**(**IDNumber**, ResearchField, HireDate, Salary)
- *IDNumber* references Person

---

## 2. Ranger-Related Schemas

### Ranger Certifications (Multi-valued)
**RangerCertification**(**IDNumber**, **Certification**)
- *IDNumber* references Ranger

### Mentors Relationship
**Mentors**(**MentorID**, **MenteeID**, StartDate)
- *MentorID* references Ranger(IDNumber)
- *MenteeID* references Ranger(IDNumber)
- Constraint: MentorID ≠ MenteeID

### Ranger Team
**RangerTeam**(**TeamID**, FocusArea, FormationDate, OverseeingResearcher, *OverseeingResearcher*)
- *OverseeingResearcher* references Researcher(IDNumber)

### Assigned (Rangers to Teams)
**Assigned**(**RangerID**, *TeamID*, StartDate, Active, TeamLeader)
- *RangerID* references Ranger(IDNumber)
- *TeamID* references RangerTeam(TeamID)
- Constraint: Each RangerID appears at most once (partial participation, max cardinality 1)
- Constraint: Only one TeamLeader per TeamID

---

## 3. National Park and Conservation Schemas

### National Park
**NationalPark**(**Name**, Street, City, State, PostalCode, EstablishedDate, VisitorCapacity)

### Conservation Project
**ConservationProject**(**ProjectID**, Name, StartDate, Budget)

### ProjectSite (Projects in Parks - Many-to-Many)
**ProjectSite**(**ProjectID**, **ParkName**)
- *ProjectID* references ConservationProject
- *ParkName* references NationalPark(Name)

### Team Parks (Teams operate in Parks - Many-to-Many)
**TeamParks**(**TeamID**, **ParkName**)
- *TeamID* references RangerTeam
- *ParkName* references NationalPark(Name)

---

## 4. Program Schemas

### Program
**Program**(**ParkName**, **Name**, Type, StartDate, DurationHrs)
- *ParkName* references NationalPark(Name)
- Note: ParkName is part of primary key (weak entity)

### ProgramSite (Redundant - shown in diagram)
**ProgramSite**(**ParkName**, **ProgramName**)
- (*ParkName*, *ProgramName*) references Program(ParkName, Name)

### Enrolls (Visitors enroll in Programs)
**Enrolls**(**VisitorID**, **ParkName**, **ProgramName**, **VisitDate**, AccessibilityNeeds)
- *VisitorID* references Visitor(IDNumber)
- (*ParkName*, *ProgramName*) references Program(ParkName, Name)

---

## 5. Park Pass Schema

### Park Pass
**ParkPass**(**PassID**, Type, ExpirationDate)

### Holds (Visitors hold Passes)
**Holds**(**VisitorID**, **PassID**)
- *VisitorID* references Visitor(IDNumber)
- *PassID* references ParkPass

---

## 6. Donation Schemas

### Donation (Supertype)
**Donation**(**DonationID**, *DonorID*, Date, Amount, CampaignName)
- *DonorID* references Donor(IDNumber)

### Donation Subtypes (Disjoint, Total)
**CheckDonation**(**DonationID**, CheckNumber)
- *DonationID* references Donation

**CardDonation**(**DonationID**, CardType, LastFour, ExpirationDate)
- *DonationID* references Donation

---

## 7. Reports To Relationship

**ReportsTo**(**TeamID**, **ResearcherID**, **ReportDate**, ActivitiesSummary)
- *TeamID* references RangerTeam
- *ResearcherID* references Researcher(IDNumber)

---

## 8. Derived Attributes (Not stored, computed)

**Age**: Computed from Person.DOB
- Formula: Age = CurrentDate - DOB (in years)

**YearsOfService**: Computed from Assigned.StartDate
- Formula: YearsOfService = CurrentDate - StartDate (in years)

---

## Summary Statistics

**Total Relations**: 21 schemas
- **Entity Relations**: 11 (Person, Visitor, Donor, Ranger, Researcher, RangerTeam, NationalPark, ConservationProject, Program, ParkPass, Donation)
- **Relationship Relations**: 7 (EmergencyContact, Mentors, Assigned, ProjectSite, TeamParks, Enrolls, Holds, ReportsTo)
- **Multi-valued Attribute Relations**: 3 (PersonPhoneNumber, PersonEmailAddress, RangerCertification)
- **Subtype Relations**: CheckDonation, CardDonation, ProgramSite

---

## Key Constraints Summary

1. **Participation Constraints**:
   - Each Ranger must be assigned to at most 1 RangerTeam (partial, 0..1)
   - Each RangerTeam must have at least 1 Ranger (total, 1..*)
   - Each RangerTeam reports to exactly 1 Researcher (total)
   - Each Ranger may have at most 1 Mentor (partial, 0..1)

2. **Cardinality Constraints**:
   - Person to EmergencyContact: 1 to many
   - Visitor to Program: many to many
   - Park to Program: 1 to many (weak entity)
   - Donor to Donation: 1 to many
   - Researcher to RangerTeam: 1 to many

3. **Specialization Constraints**:
   - Person subtypes: Disjoint (can be Visitor OR Donor OR Ranger OR Researcher), Partial (not all persons must be one of these)
   - Donation subtypes: Disjoint (either Check OR Card), Total (all donations must be one type)

4. **Additional Constraints**:
   - One TeamLeader per RangerTeam
   - Mentor cannot mentor themselves
   - Program names are unique within a park but may repeat across parks