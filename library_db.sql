if not exists(select * from sys.databases where name = 'library_db')
    create database library_db
GO

use library_db
GO

-- DOWN
if exists(select * from INFORMATION_SCHEMA.TABLE_CONSTRAINTS
    where CONSTRAINT_NAME='fk_registrations_member_id')    
    alter table registrations drop constraint fk_registrations_member_id
if exists(select * from INFORMATION_SCHEMA.TABLE_CONSTRAINTS
    where CONSTRAINT_NAME='fk_registrations_event_id')    
    alter table registrations drop constraint fk_registrations_event_id
drop table if exists registrations
if exists(select * from INFORMATION_SCHEMA.TABLE_CONSTRAINTS
    where CONSTRAINT_NAME='fk_borrows_member_id')    
    alter table borrows drop constraint fk_borrows_member_id
if exists(select * from INFORMATION_SCHEMA.TABLE_CONSTRAINTS
    where CONSTRAINT_NAME='fk_borrows_itemcopy_id')    
    alter table borrows drop constraint fk_borrows_itemcopy_id
if exists(select * from INFORMATION_SCHEMA.TABLE_CONSTRAINTS
    where CONSTRAINT_NAME='fk_borrows_fine_id')    
    alter table borrows drop constraint fk_borrows_fine_id
drop table if exists borrows
if exists(select * from INFORMATION_SCHEMA.TABLE_CONSTRAINTS
    where CONSTRAINT_NAME='fk_events_event_instructor_id')    
    alter table events drop constraint fk_events_event_instructor_id
drop table if exists events
if exists(select * from INFORMATION_SCHEMA.TABLE_CONSTRAINTS
    where CONSTRAINT_NAME='fk_resources_categories_resource_id')    
    alter table resources_categories drop constraint fk_resources_categories_resource_id
if exists(select * from INFORMATION_SCHEMA.TABLE_CONSTRAINTS
    where CONSTRAINT_NAME='fk_resources_categories_category_id')    
    alter table resources_categories drop constraint fk_resources_categories_category_id
drop table if exists resources_categories
if exists(select * from INFORMATION_SCHEMA.TABLE_CONSTRAINTS
    where CONSTRAINT_NAME='fk_item_copies_itemcopy_resource_id')    
    alter table item_copies drop constraint fk_item_copies_itemcopy_resource_id
drop table if exists item_copies
drop table if exists fines
drop table if exists instructors
drop table if exists categories
drop table if exists resources
drop table if exists members
GO

-- UP Metadata
create table members(
    member_id int identity not null,
    member_firstname varchar(50) not null,
    member_lastname varchar(50) not null,
    member_email varchar(100) not null,
    member_phone varchar(12) not null,
    member_dob date not null,
    member_street varchar(100) not null,
    member_city varchar(50) not null,
    member_state char(2) not null,
    member_postalcode varchar(10) not null,
    member_joindate date not null default getdate(),
    member_status varchar(10) not null default 'Active',
    constraint pk_members_member_id primary key(member_id),
    constraint u_members_member_email unique(member_email),
    constraint u_members_member_phone unique(member_phone)
)
create table resources(
    resource_id int identity not null,
    resource_title varchar(200) not null,
    resource_author varchar(100) not null,
    resource_publicationyear int not null,
    resource_type varchar(50) not null,
    resource_totalcopies int not null,
    constraint pk_resources_resource_id primary key(resource_id)
)
create table categories(
    category_id int identity not null,
    category_name varchar(50) not null,
    constraint pk_categories_category_id primary key(category_id),
    constraint u_categories_category_name unique(category_name)
)
create table instructors(
    instructor_id int identity not null,
    instructor_firstname varchar(50) not null,
    instructor_lastname varchar(50) not null,
    instructor_email varchar(100) not null,
    constraint pk_instructors_instructor_id primary key(instructor_id),
    constraint u_instructors_instructor_email unique(instructor_email)
)
create table fines(
    fine_id int identity not null,
    fine_amount money not null,
    fine_reason varchar(100) not null,
    fine_paymentstatus varchar(50) not null,
    fine_dateassessed date not null default getdate(),
    constraint pk_fines_fine_id primary key(fine_id)
)
create table item_copies(
    itemcopy_id int identity not null,
    itemcopy_currentcondition varchar(50) not null,
    itemcopy_status varchar(50) not null,
    itemcopy_resource_id int not null,
    constraint pk_item_copies_itemcopy_id primary key(itemcopy_id),
    constraint u_item_copies_itemcopy_status_resource unique(itemcopy_status, itemcopy_resource_id)
)
alter table item_copies
    add constraint fk_item_copies_itemcopy_resource_id foreign key(itemcopy_resource_id)
        references resources(resource_id)
create table resources_categories(
    resource_id int not null,
    category_id int not null,
    constraint pk_resources_categories primary key(resource_id, category_id)
)
alter table resources_categories
    add constraint fk_resources_categories_resource_id foreign key(resource_id)
        references resources(resource_id),
    constraint fk_resources_categories_category_id foreign key(category_id)
        references categories(category_id)
create table events(
    event_id int identity not null,
    event_title varchar(100) not null,
    event_description varchar(max) null,
    event_datetime datetime not null,
    event_duration int not null,
    event_capacity int not null,
    event_instructor_id int not null,
    constraint pk_events_event_id primary key(event_id),
    constraint u_events_datetime_instructor unique(event_datetime, event_instructor_id)
)
alter table events
    add constraint fk_events_event_instructor_id foreign key(event_instructor_id)
        references instructors(instructor_id)
create table borrows(
    borrow_id int identity not null,
    member_id int not null,
    itemcopy_id int not null,
    fine_id int not null,
    borrow_checkoutdate date not null default getdate(),
    borrow_duedate date not null,
    borrow_returndate date null,
    constraint pk_borrows_borrow_id primary key(borrow_id)
)
alter table borrows
    add constraint fk_borrows_member_id foreign key(member_id)
        references members(member_id),
    constraint fk_borrows_itemcopy_id foreign key(itemcopy_id)
        references item_copies(itemcopy_id),
    constraint fk_borrows_fine_id foreign key(fine_id)
        references fines(fine_id)
create table registrations(
    member_id int not null,
    event_id int not null,
    registration_dateregistered date not null,
    registration_attendancestatus varchar(50) null,
    constraint pk_registrations primary key(member_id, event_id)
)
alter table registrations
    add constraint fk_registrations_member_id foreign key(member_id)
        references members(member_id),
    constraint fk_registrations_event_id foreign key(event_id)
        references events(event_id)
GO

-- UP Data
insert into members
    (member_firstname, member_lastname, member_email, member_phone, member_dob, member_street, member_city, member_state, member_postalcode, member_joindate, member_status)
    values
    ('John', 'Smith', 'john.s@gmail.com', '315-535-0111', '1990-05-15', '304 Oak St', 'Syracuse', 'NY', '13203', '2023-01-15', 'Active'), 
    ('Halle', 'Berry', 'halle.b@gmail.com', '315-525-0170', '1970-01-15', '410 Cherry St', 'Syracuse', 'NY', '13210', '2023-02-15', 'Active'), 
    ('Dylan', 'Newton', 'dylan.n@gmail.com', '315-205-0132', '1950-04-10', '310 Pine St', 'Syracuse', 'NY', '13210', '2023-07-10', 'Active'), 
    ('Avery', 'Merril', 'avery.m@gmail.com', '315-500-8981', '1975-02-12', '145 Weymouth Rd', 'Syracuse', 'NY', '13205', '2023-12-15', 'Active'), 
    ('Cheryl', 'Smith', 'cheryl.s@gmail.com', '315-415-0391', '1995-01-20', '1008 Spring St', 'Syracuse', 'NY', '13208', '2023-01-15', 'Inactive')
insert into resources
    (resource_title, resource_author, resource_publicationyear, resource_type, resource_totalcopies)
    values
    ('The Great Gatsby', 'F. Scott Fitzgerald', 1925, 'Book', 5),
    ('Digital Camera Pro', 'Tech Equipment Co', 2021, 'Device', 10), 
    ('Python Programming', 'John Code', 2022, 'Book', 3), 
    ('World History', 'Sarah Historian', 2020, 'Book', 4), 
    ('Scientific Journal Vol.5', 'Various Authors', 2023, 'Journal', 2)
insert into categories
    (category_name)
    values
    ('Fiction'), ('Technology'), ('Academia'), ('History')
insert into instructors
    (instructor_firstname, instructor_lastname, instructor_email)
    values
    ('Dennis', 'Smith', 'prof.smith@library.com'), 
    ('Billy', 'Johnson', 'dr.johnson@library.com'), 
    ('Melissa', 'Williams', 'ms.williams@library.com'), 
    ('Antonio', 'Brown', 'mr.brown@library.com'), 
    ('Viola', 'Davis', 'dr.davis@library.com')
insert into fines
    (fine_amount, fine_reason, fine_paymentstatus, fine_dateassessed)
    values
    (5.00, 'Overdue Return', 'Unpaid', '2025-05-05'), 
    (10.00, 'Overdue Return', 'Unpaid', '2025-05-05'), 
    (2.50, 'Damaged', 'Unpaid', '2025-05-05'), 
    (25.00, 'Lost', 'Unpaid', '2025-05-05'), 
    (7.50, 'Damaged', 'Unpaid', '2025-05-05')
insert into item_copies
    (itemcopy_currentcondition, itemcopy_status, itemcopy_resource_id)
    values
    ('Excellent', 'Available', 1), 
    ('Good', 'On Loan', 1), 
    ('Damaged', 'Available', 3), 
    ('Excellent', 'Reserved', 5), 
    ('Good', 'On Loan', 2),
    ('Excellent', 'Available', 4),
    ('Damaged', 'Available', 5)
insert into resources_categories
    (resource_id, category_id)
    values
    (1, 1), (2, 2), (3, 3), (4, 4), (5, 3)
insert into events
    (event_title, event_description, event_datetime, event_duration, event_capacity, event_instructor_id)
    values
    ('Theology Discussion', NULL, '2025-07-01 14:00', 120, 20, 1), 
    ('LinkedIn Workshop', 'Optimizing your LinkedIn profile', '2025-07-02 10:00', 60, 15, 4), 
    ('Tech Workshop', 'Typing Techniques', '2025-07-03 15:00', 180, 12, 4), 
    ('Author Talk', 'By F. Scott Fitzgerald', '2025-07-04 18:00', 90, 50, 5),
    ('Knitting 101', NULL, '2025-07-05 16:00', 120, 8, 3) 
insert into borrows
    (member_id, itemcopy_id, fine_id, borrow_checkoutdate, borrow_duedate, borrow_returndate)
    values
    (1, 2, 1, '2025-06-01', '2025-06-22', '2023-06-25'),
    (2, 3, 3, '2025-11-07', '2025-11-28', NULL),
    (3, 4, 2, '2025-06-03', '2025-06-24', '2025-06-30'),
    (4, 5, 4, '2024-06-04', '2024-06-25', NULL),
    (5, 7, 5, '2023-06-05', '2023-06-26', NULL)
insert into registrations
    (member_id, event_id, registration_dateregistered, registration_attendancestatus)
    values
    (1, 3, '2025-06-15', 'Attended'),
    (2, 1, '2025-06-16', NULL),
    (3, 4, '2025-06-17', 'Canceled'),
    (4, 5, '2025-06-18', 'Attended'),
    (5, 2, '2025-06-19', NULL)
GO

-- Verify
select * from members
select * from resources
select * from categories
select * from instructors
select * from fines
select * from item_copies
select * from resources_categories
select * from events
select * from borrows
select * from registrations

-- Triggers
-- Aims to calculate fines in real-time when borrowed books have been returned to the library
-- Commented out due to inadequate library knowledge and not enough time to fix the structure
/*
drop trigger if exists t_to_calculate_fines
GO
create trigger t_to_calculate_fines
    on borrows
    after update
as
begin
    if update(borrow_returndate) AND exists (select * from inserted where borrow_returndate is not null)
    begin
        -- fine_id generated here cannot be updated back into the 'inserted' table
        insert into fines (itemcopy_id, fine_amount, fine_reason, fine_paymentstatus, fine_dateassessed)
        select
            i.itemcopy_id,
            case
                when DATEDIFF(day, i.borrow_duedate, i.borrow_returndate) > 0
                then DATEDIFF(day, i.borrow_duedate, i.borrow_returndate) * 0.50
                else 0.00
            end,
            'Overdue Return (Triggered)',
            'Unpaid',
            getdate()
        from inserted i
        where i.borrow_returndate > i.borrow_duedate;
    end
end;
GO
*/

-- Update the status of copy when item copy has been borrowed or returned
drop trigger if exists t_update_copy_status
GO
create trigger t_update_copy_status
    on borrows
    after insert, update
as
begin
    update ii
    set itemcopy_status =
        case
            -- If borrow_returndate is NULL, it's currently checked out.
            when i.borrow_returndate is null then 'On Loan'
            -- If borrow_returndate is NOT NULL, it has been returned.
            else 'Available'
        end
    from item_copies ii
    join inserted i on i.itemcopy_id = ii.itemcopy_id;
end;
GO
-- Check initial status of Item Copy ID 6
select itemcopy_id, itemcopy_status, itemcopy_resource_id
    from item_copies
    where itemcopy_id = 6
-- Insert a new borrow record
insert into borrows 
    (member_id, itemcopy_id, fine_id, borrow_checkoutdate, borrow_duedate, borrow_returndate)
    values (5, 6, 5, getdate(), dateadd(day, 21, getdate()), NULL)
-- Check status again
select itemcopy_id, itemcopy_status, itemcopy_resource_id
    from item_copies
    where itemcopy_id = 6
GO

-- Update capacity of event upon registration
drop trigger if exists t_change_capacity_of_event
GO
create trigger t_change_capacity_of_event
    on registrations
    after insert
as
begin
    -- Decrement event_capacity for newly registered events
    update e
    set event_capacity = e.event_capacity - 1
    from events e
    join inserted i on i.event_id = e.event_id
    -- Only update if the event still had capacity > 0
    where e.event_capacity > 0;
end;
GO
-- Checks initial capacity for Event ID 5
select event_id, event_title, event_capacity
    from events
    where event_id = 5
-- Inserts a new registration
insert into registrations 
    (member_id, event_id, registration_dateregistered, registration_attendancestatus)
    values (1, 5, getdate(), NULL)
-- Check capacity again
select event_id, event_title, event_capacity
    from events
    where event_id = 5