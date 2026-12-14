IF DB_ID('ReliefLinkDB') IS NULL
    CREATE DATABASE ReliefLinkDB;
GO

USE ReliefLinkDB;
GO

-- 1. CHARITY
CREATE TABLE CHARITY (
    charity_id INT IDENTITY(1,1) PRIMARY KEY,
    charity_name NVARCHAR(150) NOT NULL,
    contact_email VARCHAR(150),
    phone VARCHAR(20)
);
GO

-- 2. STAFF
CREATE TABLE STAFF (
    staff_id INT IDENTITY(1,1) PRIMARY KEY,
    staff_name NVARCHAR(100) NOT NULL,
    staff_role VARCHAR(50) NOT NULL,
    charity_id INT,

    FOREIGN KEY (charity_id)
        REFERENCES CHARITY(charity_id)
);
GO

-- 3. LOCATION
CREATE TABLE LOCATION (
    location_id INT IDENTITY(1,1) PRIMARY KEY,
    location_name NVARCHAR(150) NOT NULL,
    location_type VARCHAR(30) NOT NULL
);
GO

-- 4. NEEDS_ASSESSMENT
CREATE TABLE NEEDS_ASSESSMENT (
    assessment_id INT IDENTITY(1,1) PRIMARY KEY,
    assessment_date DATE NOT NULL,
    families_count INT NOT NULL,
    individuals_count INT NOT NULL,
    children_under_5 INT DEFAULT 0 NOT NULL,
    elderly INT DEFAULT 0 NOT NULL,
    disabled INT DEFAULT 0 NOT NULL,
    vulnerable_people INT DEFAULT 0 NOT NULL,
    assessment_status VARCHAR(30) NOT NULL,
    created_by INT NOT NULL,
    approved_by INT,
    location_id INT NOT NULL,

    CHECK (
        families_count >= 0 AND
        individuals_count >= 0 AND
        children_under_5 >= 0 AND
        elderly >= 0 AND
        disabled >= 0 AND
        vulnerable_people >= 0
    ),

    FOREIGN KEY (created_by)
        REFERENCES STAFF(staff_id),

    FOREIGN KEY (approved_by)
        REFERENCES STAFF(staff_id),

    FOREIGN KEY (location_id)
        REFERENCES LOCATION(location_id)
);
GO

-- 5. REQUEST_ITEM
CREATE TABLE REQUEST_ITEM (
    assessment_id INT NOT NULL,
    item_no INT NOT NULL,
    category NVARCHAR(50) NOT NULL,
    quantity INT NOT NULL,
    urgency TINYINT NOT NULL,

    PRIMARY KEY (assessment_id, item_no),

    CHECK (quantity > 0),
    CHECK (urgency BETWEEN 1 AND 3),

    FOREIGN KEY (assessment_id)
        REFERENCES NEEDS_ASSESSMENT(assessment_id)
);
GO

-- 6. DONOR
CREATE TABLE DONOR (
    donor_id INT IDENTITY(1,1) PRIMARY KEY,
    donor_name NVARCHAR(150) NOT NULL,
    donor_type VARCHAR(30) NOT NULL,
    contact_name NVARCHAR(150),
    phone VARCHAR(20),
    email VARCHAR(150),

    CHECK (donor_type IN ('Individual', 'Company', 'Organization'))
);
GO

-- 7. PLEDGE
CREATE TABLE PLEDGE (
    pledge_id INT IDENTITY(1,1) PRIMARY KEY,
    donor_id INT NOT NULL,
    pledge_type VARCHAR(20) NOT NULL,
    pledge_date DATE NOT NULL,
    slot_date DATETIME2,
    pledged_amount DECIMAL(12,2),

    CHECK (pledge_type IN ('Goods', 'Money')),
    CHECK (pledged_amount IS NULL OR pledged_amount >= 0),

    CHECK (
        (pledge_type = 'Money' AND pledged_amount IS NOT NULL)
        OR
        (pledge_type = 'Goods' AND pledged_amount IS NULL)
    ),

    FOREIGN KEY (donor_id)
        REFERENCES DONOR(donor_id)
);
GO

-- 8. WAREHOUSE
CREATE TABLE WAREHOUSE (
    warehouse_id INT IDENTITY(1,1) PRIMARY KEY,
    warehouse_name NVARCHAR(100) NOT NULL,
    city NVARCHAR(100) NOT NULL
);
GO

-- 9. PURCHASE_ORDER
CREATE TABLE PURCHASE_ORDER (
    po_id INT IDENTITY(1,1) PRIMARY KEY,
    pledge_id INT NOT NULL,
    supplier_name NVARCHAR(150) NOT NULL,
    total_amount DECIMAL(12,2) NOT NULL,
    po_status VARCHAR(30) NOT NULL,
    approved_by INT,
    approval_date DATE,

    CHECK (total_amount >= 0),

    CHECK (
        (approved_by IS NULL AND approval_date IS NULL)
        OR
        (approved_by IS NOT NULL AND approval_date IS NOT NULL)
    ),

    FOREIGN KEY (pledge_id)
        REFERENCES PLEDGE(pledge_id),

    FOREIGN KEY (approved_by)
        REFERENCES STAFF(staff_id)
);
GO

-- 10. BATCH
CREATE TABLE BATCH (
    batch_id INT IDENTITY(1,1) PRIMARY KEY,
    category NVARCHAR(50) NOT NULL,
    batch_status VARCHAR(30) NOT NULL,
    expiry_date DATE,
    received_date DATE NOT NULL,
    quantity_accepted INT NOT NULL,
    quantity_in_stock INT NOT NULL,
    warehouse_id INT NOT NULL,
    pledge_id INT,
    po_id INT,

    CHECK (
        quantity_accepted >= 0
        AND quantity_in_stock >= 0
        AND quantity_in_stock <= quantity_accepted
    ),

    CHECK (
        (pledge_id IS NOT NULL AND po_id IS NULL)
        OR
        (pledge_id IS NULL AND po_id IS NOT NULL)
    ),

    FOREIGN KEY (warehouse_id)
        REFERENCES WAREHOUSE(warehouse_id),

    FOREIGN KEY (pledge_id)
        REFERENCES PLEDGE(pledge_id),

    FOREIGN KEY (po_id)
        REFERENCES PURCHASE_ORDER(po_id)
);
GO

-- 11. CONVOY
CREATE TABLE CONVOY (
    convoy_id INT IDENTITY(1,1) PRIMARY KEY,
    planned_date DATE NOT NULL,
    convoy_status VARCHAR(30) NOT NULL,
    warehouse_id INT NOT NULL,
    staff_id INT NOT NULL,

    FOREIGN KEY (warehouse_id)
        REFERENCES WAREHOUSE(warehouse_id),

    FOREIGN KEY (staff_id)
        REFERENCES STAFF(staff_id)
);
GO

-- 12. TRUCK
CREATE TABLE TRUCK (
    truck_id INT IDENTITY(1,1) PRIMARY KEY,
    plate_number VARCHAR(20) NOT NULL UNIQUE,
    max_weight_kg DECIMAL(10,2) NOT NULL,
    max_volume DECIMAL(10,2) NOT NULL,
    has_cooling BIT NOT NULL,

    CHECK (max_weight_kg > 0 AND max_volume > 0)
);
GO

-- 13. CONVOY_TRUCK
CREATE TABLE CONVOY_TRUCK (
    convoy_id INT NOT NULL,
    truck_id INT NOT NULL,
    permit_no VARCHAR(50),
    permit_status VARCHAR(30),
    driver_name NVARCHAR(100),

    PRIMARY KEY (convoy_id, truck_id),

    FOREIGN KEY (convoy_id)
        REFERENCES CONVOY(convoy_id),

    FOREIGN KEY (truck_id)
        REFERENCES TRUCK(truck_id)
);
GO

-- 14. DISTRIBUTION_POINT
CREATE TABLE DISTRIBUTION_POINT (
    point_id INT IDENTITY(1,1) PRIMARY KEY,
    point_name NVARCHAR(150) NOT NULL,
    location_id INT NOT NULL,

    FOREIGN KEY (location_id)
        REFERENCES LOCATION(location_id)
);
GO

-- 15. FAMILY
CREATE TABLE FAMILY (
    family_id INT IDENTITY(1,1) PRIMARY KEY,
    family_size INT NOT NULL,
    vulnerability NVARCHAR(100),
    qr_card_no VARCHAR(50) NOT NULL UNIQUE,
    location_id INT NOT NULL,

    CHECK (family_size > 0),

    FOREIGN KEY (location_id)
        REFERENCES LOCATION(location_id)
);
GO

-- 16. HANDOVER
CREATE TABLE HANDOVER (
    handover_id INT IDENTITY(1,1) PRIMARY KEY,
    category NVARCHAR(50) NOT NULL,
    quantity INT NOT NULL,
    handover_date DATETIME2 NOT NULL,
    recorded_offline BIT NOT NULL DEFAULT 0,
    family_id INT NOT NULL,
    staff_id INT NOT NULL,
    point_id INT NOT NULL,
    batch_id INT NOT NULL,

    CHECK (quantity > 0),

    FOREIGN KEY (family_id)
        REFERENCES FAMILY(family_id),

    FOREIGN KEY (staff_id)
        REFERENCES STAFF(staff_id),

    FOREIGN KEY (point_id)
        REFERENCES DISTRIBUTION_POINT(point_id),

    FOREIGN KEY (batch_id)
        REFERENCES BATCH(batch_id)
);
GO

-- 17. COVERS
CREATE TABLE COVERS (
    pledge_id INT NOT NULL,
    assessment_id INT NOT NULL,
    item_no INT NOT NULL,
    quantity_covered INT NOT NULL,

    PRIMARY KEY (pledge_id, assessment_id, item_no),

    CHECK (quantity_covered > 0),

    FOREIGN KEY (pledge_id)
        REFERENCES PLEDGE(pledge_id),

    FOREIGN KEY (assessment_id, item_no)
        REFERENCES REQUEST_ITEM(assessment_id, item_no)
);
GO

-- 18. DELIVERS
CREATE TABLE DELIVERS (
    convoy_id INT NOT NULL,
    batch_id INT NOT NULL,
    point_id INT NOT NULL,
    quantity_delivered INT NOT NULL,

    PRIMARY KEY (convoy_id, batch_id, point_id),

    CHECK (quantity_delivered > 0),

    FOREIGN KEY (convoy_id)
        REFERENCES CONVOY(convoy_id),

    FOREIGN KEY (batch_id)
        REFERENCES BATCH(batch_id),

    FOREIGN KEY (point_id)
        REFERENCES DISTRIBUTION_POINT(point_id)
);
GO

-- Indexes
CREATE INDEX IX_ASSESSMENT_LOCATION
ON NEEDS_ASSESSMENT(location_id);

CREATE INDEX IX_PLEDGE_DONOR
ON PLEDGE(donor_id);

CREATE INDEX IX_BATCH_WAREHOUSE_EXPIRY
ON BATCH(warehouse_id, expiry_date);

CREATE INDEX IX_HANDOVER_FAMILY_CATEGORY_DATE
ON HANDOVER(family_id, category, handover_date);

CREATE INDEX IX_HANDOVER_BATCH
ON HANDOVER(batch_id);
GO

-- Verify Tables
SELECT TABLE_NAME
FROM INFORMATION_SCHEMA.TABLES
WHERE TABLE_TYPE = 'BASE TABLE'
ORDER BY TABLE_NAME;
GO

INSERT INTO CHARITY (charity_name) VALUES
('ERCC Member Charity 1'),
('ERCC Member Charity 2');

INSERT INTO STAFF (staff_name, staff_role, charity_id) VALUES
('Mariam Sami','Field Coordinator',1),
('Heba Elmasry','Coalition Planner',2),
('Hesham Kandil','Finance Committee',1),
('Ahmed Badawi','Warehouse Manager',2),
('Coord. Nour','Field Coordinator',1),
('Coord. Samy','Field Coordinator',2);

INSERT INTO LOCATION (location_name, location_type) VALUES
('Camp 1 - Cairo','Camp'),
('Camp 5 - Ismailia','Camp'),
('Camp 9 - Arish','Camp');

INSERT INTO NEEDS_ASSESSMENT (assessment_date, families_count, individuals_count, children_under_5, elderly, disabled, assessment_status, created_by, approved_by, location_id) VALUES
(DATEADD(DAY,-20,GETDATE()),120,540,80,40,12,'Approved',5,2,1),
(DATEADD(DAY,-16,GETDATE()),60,280,35,18,6,'Approved',6,2,2),
(DATEADD(DAY,-13,GETDATE()),150,700,110,55,20,'Approved',5,2,3);

INSERT INTO REQUEST_ITEM (assessment_id, item_no, category, quantity, urgency) VALUES
(1,1,'Food',500,3),
(1,2,'Blankets',200,2),
(2,1,'Water',150,2),
(3,1,'Blankets',200,3),
(3,2,'Tents',1500,3),
(3,3,'Medical Kits',100,3);

INSERT INTO DONOR (donor_name, donor_type) VALUES
('Donor Company A','Company'),
('Individual Donor B','Individual'),
('International Organization C','Organization');

INSERT INTO PLEDGE (donor_id, pledge_type, pledge_date, slot_date, pledged_amount) VALUES
(1,'Goods',DATEADD(DAY,-18,GETDATE()),DATEADD(DAY,-14,GETDATE()),NULL),
(2,'Money',DATEADD(DAY,-12,GETDATE()),NULL,100000),
(3,'Money',DATEADD(DAY,-11,GETDATE()),NULL,900000),
(1,'Goods',DATEADD(DAY,-9,GETDATE()),DATEADD(DAY,3,GETDATE()),NULL);

INSERT INTO COVERS (pledge_id, assessment_id, item_no, quantity_covered) VALUES
(1,1,1,200),
(1,1,2,200),
(1,2,1,90),
(2,3,1,50),
(3,3,3,100),
(4,3,2,1200);

INSERT INTO WAREHOUSE (warehouse_name, city) VALUES
('Cairo Warehouse','Cairo'),
('Ismailia Warehouse','Ismailia'),
('Arish Warehouse','Arish');

INSERT INTO PURCHASE_ORDER (pledge_id, supplier_name, total_amount, po_status, approved_by, approval_date) VALUES
(3,'Local Supplier 1',650000,'Approved',3,DATEADD(DAY,-10,GETDATE())),
(2,'Local Supplier 2',90000,'Pending',NULL,NULL);

INSERT INTO BATCH (category, batch_status, expiry_date, received_date, quantity_accepted, quantity_in_stock, warehouse_id, pledge_id, po_id) VALUES
('Food','Accepted',DATEADD(DAY,21,GETDATE()),DATEADD(DAY,-14,GETDATE()),130,113,1,1,NULL),
('Blankets','Accepted',NULL,DATEADD(DAY,-14,GETDATE()),198,148,1,1,NULL),
('Water','Accepted',DATEADD(DAY,180,GETDATE()),DATEADD(DAY,-14,GETDATE()),90,60,2,1,NULL),
('Medical Kits','Accepted',DATEADD(DAY,365,GETDATE()),DATEADD(DAY,-8,GETDATE()),100,80,3,NULL,1);

INSERT INTO CONVOY (planned_date, convoy_status, warehouse_id, staff_id) VALUES
(DATEADD(DAY,-9,GETDATE()),'Delivered',1,4),
(DATEADD(DAY,-6,GETDATE()),'Delivered',3,4),
(DATEADD(DAY,5,GETDATE()),'Planned',2,4);

INSERT INTO TRUCK (plate_number, max_weight_kg, max_volume, has_cooling) VALUES
('TRK-001',8000,40,0),
('TRK-002',5000,25,1);

INSERT INTO CONVOY_TRUCK (convoy_id, truck_id, permit_no, permit_status, driver_name) VALUES
(1,1,'P-001','Approved','Driver 1'),
(2,2,'P-002','Approved','Driver 2'),
(3,1,'P-003','Pending','Driver 1');

INSERT INTO DISTRIBUTION_POINT (point_name, location_id) VALUES
('Camp 1 Distribution Point',1),
('Camp 5 Distribution Point',2),
('Camp 9 Distribution Point',3);

INSERT INTO FAMILY (family_size, vulnerability, qr_card_no, location_id) VALUES
(5,'Elderly','QR-0001',1),
(4,NULL,'QR-0002',1),
(6,'Disabled','QR-0003',3),
(3,NULL,'QR-0004',3);

INSERT INTO HANDOVER (category, quantity, handover_date, recorded_offline, family_id, staff_id, point_id, batch_id) VALUES
('Food',1,DATEADD(DAY,-8,GETDATE()),0,1,1,1,1),
('Food',1,DATEADD(DAY,-2,GETDATE()),1,1,6,1,1),
('Food',1,DATEADD(DAY,-7,GETDATE()),0,2,1,1,1),
('Blankets',3,DATEADD(DAY,-7,GETDATE()),0,2,1,1,2),
('Medical Kits',1,DATEADD(DAY,-5,GETDATE()),1,3,5,3,4),
('Food',1,DATEADD(DAY,-25,GETDATE()),0,4,5,1,1);

INSERT INTO DELIVERS (convoy_id, batch_id, point_id, quantity_delivered) VALUES
(1,1,1,17),
(1,2,1,50),
(2,4,3,20);

