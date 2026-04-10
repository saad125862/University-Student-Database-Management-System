CREATE TYPE address_t AS OBJECT (
    house_number VARCHAR2(10),
    street       VARCHAR2(50),
    thana        VARCHAR2(30),
    district     VARCHAR2(30)
);
/

CREATE TYPE name_t AS OBJECT (
    first_name  VARCHAR2(30),
    middle_name VARCHAR2(30),
    last_name   VARCHAR2(30)
);
/

CREATE TYPE phone_numbers_t AS VARRAY(5) OF VARCHAR2(15);
/

CREATE TYPE email_addresses_t AS VARRAY(5) OF VARCHAR2(50);
/

CREATE TYPE edu_qualification_t AS OBJECT (
    degree           VARCHAR2(50),
    institution      VARCHAR2(100),
    year_of_graduation NUMBER(4)
);
/

CREATE TYPE edu_qualifications_t AS TABLE OF edu_qualification_t;
/

CREATE TYPE research_interests_t AS TABLE OF VARCHAR2(50);
/

CREATE TYPE prog_knowledge_t AS TABLE OF VARCHAR2(30);
/

CREATE TYPE family_member_t AS OBJECT (
    name     VARCHAR2(100),
    relation VARCHAR2(20)
);
/

CREATE TYPE family_tree_t AS TABLE OF family_member_t;
/

CREATE TYPE student_t AS OBJECT (
    id                  NUMBER,
    student_name        name_t,
    dob                 DATE,
    cgpa                NUMBER(3,2),
    total_credits       NUMBER,
    department          VARCHAR2(50),
    present_address     address_t,
    permanent_address   address_t,
    phone_numbers       phone_numbers_t,
    email_addresses     email_addresses_t,
    research_interests  research_interests_t,
    prog_knowledge      prog_knowledge_t,
    edu_qualifications  edu_qualifications_t,
    family_tree         family_tree_t
) NOT FINAL;
/

CREATE TYPE player_t UNDER student_t (
    game  VARCHAR2(30),
    score NUMBER
);
/

CREATE TYPE organizer_t UNDER student_t (
    club_name  VARCHAR2(50),
    start_date DATE,
    end_date   DATE
);
/

CREATE TABLE students OF student_t (
    id PRIMARY KEY
)
NESTED TABLE research_interests STORE AS research_interests_tab
NESTED TABLE prog_knowledge STORE AS prog_knowledge_tab
NESTED TABLE edu_qualifications STORE AS edu_qualifications_tab
NESTED TABLE family_tree STORE AS family_tree_tab;
/

CREATE TABLE players OF player_t (
    id PRIMARY KEY
)
NESTED TABLE research_interests STORE AS player_research_interests_tab
NESTED TABLE prog_knowledge STORE AS player_prog_knowledge_tab
NESTED TABLE edu_qualifications STORE AS player_edu_qualifications_tab
NESTED TABLE family_tree STORE AS player_family_tree_tab;
/

CREATE TABLE organizers OF organizer_t (
    id PRIMARY KEY
)
NESTED TABLE research_interests STORE AS org_research_interests_tab
NESTED TABLE prog_knowledge STORE AS org_prog_knowledge_tab
NESTED TABLE edu_qualifications STORE AS org_edu_qualifications_tab
NESTED TABLE family_tree STORE AS org_family_tree_tab;
/

INSERT INTO students VALUES (
    student_t(
        1,
        name_t('John', 'A', 'Doe'),
        TO_DATE('2000-05-15', 'YYYY-MM-DD'),
        3.75,
        120,
        'Computer Science',
        address_t('12', 'Main St', 'Mirpur', 'Dhaka'),
        address_t('45', 'Village Rd', 'Sadar', 'Comilla'),
        phone_numbers_t('1234567890', '0987654321'),
        email_addresses_t('john.doe@univ.com'),
        research_interests_t('AI', 'Machine Learning'),
        prog_knowledge_t('Java', 'Python'),
        edu_qualifications_t(
            edu_qualification_t('BSc', 'Univ of Dhaka', 2023)
        ),
        family_tree_t(
            family_member_t('James Doe', 'Father'),
            family_member_t('Mary Doe', 'Mother'),
            family_member_t('Robert Doe', 'Grandfather'),
            family_member_t('Alice Doe', 'Grandmother')
        )
    )
);
/

INSERT INTO players VALUES (
    player_t(
        2,
        name_t('Alice', 'B', 'Smith'),
        TO_DATE('2001-03-22', 'YYYY-MM-DD'),
        3.9,
        130,
        'Electrical Engineering',
        address_t('25', 'Park Ave', 'Banani', 'Dhaka'),
        address_t('78', 'Hill St', 'Sadar', 'Chittagong'),
        phone_numbers_t('5551234567'),
        email_addresses_t('alice.smith@univ.com'),
        research_interests_t('Robotics'),
        prog_knowledge_t('C++', 'MATLAB'),
        edu_qualifications_t(
            edu_qualification_t('BSc', 'BUET', 2024)
        ),
        family_tree_t(
            family_member_t('Tom Smith', 'Father'),
            family_member_t('Jane Smith', 'Mother')
        ),
        'Chess',
        85
    )
);
/

INSERT INTO organizers VALUES (
    organizer_t(
        3,
        name_t('Bob', 'C', 'Johnson'),
        TO_DATE('1999-11-10', 'YYYY-MM-DD'),
        3.5,
        115,
        'Mechanical Engineering',
        address_t('33', 'Lake Rd', 'Gulshan', 'Dhaka'),
        address_t('19', 'River St', 'Sadar', 'Sylhet'),
        phone_numbers_t('7779876543'),
        email_addresses_t('bob.johnson@univ.com'),
        research_interests_t('Thermodynamics'),
        prog_knowledge_t('Python'),
        edu_qualifications_t(
            edu_qualification_t('BSc', 'SUST', 2022)
        ),
        family_tree_t(
            family_member_t('Mark Johnson', 'Father'),
            family_member_t('Lisa Johnson', 'Mother')
        ),
        'Robotics Club',
        TO_DATE('2023-01-01', 'YYYY-MM-DD'),
        TO_DATE('2024-12-31', 'YYYY-MM-DD')
    )
);


-- Queries

SELECT p.id, p.student_name.first_name, p.game, p.score
FROM players p;


SELECT s.id, s.student_name.first_name, r.column_value AS research_interest
FROM students s, TABLE(s.research_interests) r;


SELECT s.id, s.student_name.first_name, f.name, f.relation
FROM students s, TABLE(s.family_tree) f
WHERE s.id = 1;


SELECT s.id, s.student_name.first_name
FROM students s
WHERE EXISTS (
    SELECT 1
    FROM TABLE(s.prog_knowledge) p
    WHERE p.column_value = 'Python'
);