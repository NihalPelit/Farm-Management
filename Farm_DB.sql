USE FarmManagement;
GO

-- Table: Land
CREATE TABLE Land (
    Location           VARCHAR(100)   UNIQUE  NOT NULL, --REFEREANS YAPABİLELİM DİYE UNIQUE YAPILDI
    Land_name          VARCHAR(100),
    Land_no            INT              PRIMARY KEY,
    Acreage            FLOAT            CHECK (Acreage >= 0) NOT NULL,
    Date_purchase      DATE             NOT NULL
);

-- Table: Field
CREATE TABLE Field (
    Location_field     VARCHAR(100)     NOT NULL,
    Field_no           INT              PRIMARY KEY,
    Harvest_date       DATE,
    Planting_date      DATE,
    Field_acreage      FLOAT            NOT NULL CHECK (Field_acreage >= 0),
    Land_no            INT              NOT NULL,
    FOREIGN KEY (Land_no) REFERENCES Land(Land_no)
);

-- Table: Equipment
CREATE TABLE Equipment (
    Equi_name          VARCHAR(50)      UNIQUE NOT NULL,
    Equi_id            INT              PRIMARY KEY
);

-- Table: Barn
CREATE TABLE Barn (
    Barn_no            INT              PRIMARY KEY,
    Barn_name          VARCHAR(150)     UNIQUE NOT NULL,
    Barn_location      VARCHAR(100),
    Land_no            INT              NOT NULL,
    Barn_acreage       FLOAT            NOT NULL CHECK (Barn_acreage >= 0),

    FOREIGN KEY (Land_no) REFERENCES Land(Land_no)
);

CREATE TABLE Barn_product (
    Barn_no           INT           NOT NULL,
    Product_name      VARCHAR(100)  NOT NULL,  
    Product_quantity  INT           NOT NULL CHECK (Product_quantity >= 0 AND Product_quantity <= 10000), --bi capacite ekleyelim mi gerek yok mu?

    PRIMARY KEY (Barn_no, Product_name),

    FOREIGN KEY (Barn_no) REFERENCES Barn(Barn_no)
        ON DELETE CASCADE  -- Ahır silinirse, o ahıra ait tüm ürün kayıtları da silinir
        ON UPDATE CASCADE
);


-- Table: Farm
CREATE TABLE Farm (
    Farm_no            INT              PRIMARY KEY,
    Farm_name          VARCHAR(100),
    Location_farm      VARCHAR(100),
    Farm_acreage       FLOAT            NOT NULL CHECK (Farm_acreage >= 0),
    Land_no            INT              NOT NULL,
    FOREIGN KEY (Land_no) REFERENCES Land(Land_no)
);

-- Table: Employee
CREATE TABLE Employee (
    Emp_id             INT      PRIMARY KEY,
    Birth_date         DATE,
    First_name         VARCHAR(50)      NOT NULL,
    Second_name        VARCHAR(50),
    Third_name         VARCHAR(50),
    Surname            VARCHAR(50)      NOT NULL,
    Emp_name           AS (COALESCE(First_name, '') + ' ' + COALESCE(Second_name, '') + ' ' + COALESCE(Third_name, '') + ' ' + COALESCE(Surname, '')) PERSISTED
);

-- Table: Seed
CREATE TABLE Seed (
    Seed_genus         VARCHAR(50)      PRIMARY KEY,
    Seed_date          DATE,
    Cultivation_time   FLOAT            CHECK (Cultivation_time > 0)
);

-- Table: Seed_Treatment
CREATE TABLE Seed_Treatment (
    Seed_genus         VARCHAR(50)     PRIMARY KEY,
    Pesticide          VARCHAR(100),
    Control_range      VARCHAR(200)     NOT NULL,
    FOREIGN KEY (Seed_genus) REFERENCES Seed(Seed_genus)
);

-- Table: Animal
CREATE TABLE Animal (
    Animal_id          INT              PRIMARY KEY,
    Species            VARCHAR(50),
    Birth_date         DATE
    
);

-- Table: Vet
CREATE TABLE Vet (
    Animal_id          INT    NOT NULL,
    Vet_id             INT   PRIMARY KEY,
    Vet_name           VARCHAR(50),
    Clinic_name        VARCHAR(100)     NOT NULL,
    Clinic_location    VARCHAR(100)     NOT NULL,

    FOREIGN KEY (Animal_id) REFERENCES Animal(Animal_id)
        ON DELETE CASCADE --weak olduğundan böyle düşündüm 
        ON UPDATE CASCADE
    
);

-- Table: Field_works
CREATE TABLE Field_works (
    Work_id            INT              PRIMARY KEY,
    Field_no           INT              NOT NULL,
    Field_WorkDone     VARCHAR(100),
    FOREIGN KEY (Field_no) REFERENCES Field(Field_no)
        ON DELETE CASCADE
        ON UPDATE CASCADE
);

-- Table: Field_work_seeds
CREATE TABLE Field_work_seeds (
    Work_id            INT              NOT NULL,
    Seed_genus         VARCHAR(50)     NOT NULL,
    PRIMARY KEY (Work_id, Seed_genus),
    FOREIGN KEY (Work_id) REFERENCES Field_works(Work_id)
        ON DELETE CASCADE
        ON UPDATE CASCADE,
    FOREIGN KEY (Seed_genus) REFERENCES Seed(Seed_genus)
        ON DELETE CASCADE
        ON UPDATE CASCADE
);

-- Table: Field_work_employees
CREATE TABLE Field_work_employees (
    Work_id            INT              NOT NULL,
    Emp_id             INT              NOT NULL,
    PRIMARY KEY (Work_id, Emp_id),
    FOREIGN KEY (Work_id) REFERENCES Field_works(Work_id)
        ON DELETE CASCADE
        ON UPDATE CASCADE,
    FOREIGN KEY (Emp_id) REFERENCES Employee(Emp_id)
        ON DELETE SET NULL
        ON UPDATE CASCADE
);

CREATE TABLE Employee_Workspace (
    Emp_id INT,
    Workspace_1 VARCHAR(100) NOT NULL DEFAULT 'Unassigned' UNIQUE,
    Workspace_2 VARCHAR(100) NULL UNIQUE, -- Optional secondary workspace for the employee, made unique(FK olsn diye unique yapıldı)
    Workspace_location VARCHAR(100) NULL, --location yerine belki no diyebiliriz
    Workspace_location_2 VARCHAR(100) NULL, -- Optional secondary workspace location, related to Workspace_location

    PRIMARY KEY (Emp_id, Workspace_1),
    FOREIGN KEY (Emp_id) REFERENCES Employee(Emp_id) 
        ON DELETE CASCADE 
        ON UPDATE CASCADE,
    FOREIGN KEY (Workspace_location) REFERENCES Land(Land_no) --Yani land de pk land_no aslında locationı bağlamak çok mantıklı değil gibi ama belki birleştirirken bi şeyler yaparız
        ON DELETE SET NULL
        ON UPDATE CASCADE,
    FOREIGN KEY (Workspace_location_2) REFERENCES Land(Land_no)
        ON DELETE SET NULL
        ON UPDATE CASCADE
);

CREATE TABLE Management (
    Emp_ID INT PRIMARY KEY,
    Supervisor_ID INT NOT NULL DEFAULT 1, -- Default value '1' represents the initial supervisor in the system.
                                          -- This ensures that every employee has a supervisor assigned by default.
                                          -- The value '1' should correspond to a valid employee record in the Employee table.

    FOREIGN KEY (Emp_ID) REFERENCES Employee(Emp_ID)
        ON DELETE CASCADE 
        ON UPDATE CASCADE,

    FOREIGN KEY (Supervisor_ID) REFERENCES Employee(Emp_ID)
        ON DELETE SET DEFAULT --burası biraz karışıkk
);




-- Table: Equipment_Use
CREATE TABLE Equipment_Use (
    Emp_id             INT              NOT NULL,
    Equi_id            INT              NOT NULL,
    Date_receive       DATE             NOT NULL,
    Date_return        DATE,
    CHECK (Date_return IS NULL OR Date_return >= Date_receive),
    PRIMARY KEY (Equi_id, Emp_id),
    FOREIGN KEY (Emp_id) REFERENCES Employee(Emp_id)
        ON DELETE CASCADE
        ON UPDATE CASCADE,
    FOREIGN KEY (Equi_id) REFERENCES Equipment(Equi_id)
        ON DELETE CASCADE
        ON UPDATE CASCADE
);

-- Table: Storing_products
CREATE TABLE Storing_products (                                   
    Barn_no            INT              NOT NULL PRIMARY KEY ,
    Emp_id             INT              NOT NULL,
    Stored_product     VARCHAR(100)     NOT NULL DEFAULT 'UNKNOWN', -- Default value 'UNKNOWN' for unspecified product type
    Stored_quantity    INT              NOT NULL CHECK (Stored_quantity >= 0),
    Stored_date        DATE             NOT NULL,
    Field_no           INT              NULL,
    Farm_no            INT              NULL, -- Nullable because not all stored products are associated with a specific farm


    FOREIGN KEY (Field_no) REFERENCES Field(Field_no)
        ON DELETE SET NULL
        ON UPDATE CASCADE,
    FOREIGN KEY (Farm_no) REFERENCES Farm(Farm_no)
        ON DELETE SET NULL
        ON UPDATE CASCADE,
    FOREIGN KEY (Barn_no) REFERENCES Barn(Barn_no)
        ON DELETE CASCADE
        ON UPDATE CASCADE,
    FOREIGN KEY (Emp_id) REFERENCES Employee(Emp_id)
        ON DELETE CASCADE
        ON UPDATE CASCADE
);

-- Table: Storage_locations

CREATE TABLE Storage_location (

    Storage_no         INT              PRIMARY KEY,
    Storage_location   VARCHAR(150)     NOT NULL,
    Storage_acreage    FLOAT            NOT NULL CHECK (Storage_acreage >= 0),
    Location_name      VARCHAR(100)     UNIQUE NOT NULL,
    Land_no           INT               NOT NULL,

    FOREIGN KEY (Land_no) REFERENCES Land(Land_no)
        ON DELETE CASCADE
        ON UPDATE CASCADE,
    
   /*???  FOREIGN KEY (Storage_no) REFERENCES Storing_products(Storage_no)
        ON DELETE CASCADE
        ON UPDATE CASCADE*/

    
);

-- Table: Farm_Work
CREATE TABLE Farm_Work (
    Work_id            INT              PRIMARY KEY,
    Farm_no            INT              NOT NULL,
    Farm_WorkDone      VARCHAR(255)     NOT NULL DEFAULT 'No work recorded',
    FOREIGN KEY (Farm_no) REFERENCES Farm(Farm_no)
        ON DELETE CASCADE
        ON UPDATE CASCADE
);

-- Table: Farm_work_location
CREATE TABLE Farm_work_location (
    Work_id            INT              NOT NULL,
    Barn_no            INT              NOT NULL,
    PRIMARY KEY (Work_id, Barn_no),

    FOREIGN KEY (Work_id) REFERENCES Farm_Work(Work_id)
        ON DELETE CASCADE
        ON UPDATE CASCADE,
    FOREIGN KEY (Barn_no) REFERENCES Barn(Barn_no)
        ON DELETE CASCADE
        ON UPDATE CASCADE
);

-- Table: Farm_work_employee
CREATE TABLE Farm_work_employee (
    Work_id            INT              NOT NULL,
    Emp_id             INT              NOT NULL,
    PRIMARY KEY (Work_id, Emp_id),
    FOREIGN KEY (Work_id) REFERENCES Farm_Work(Work_id)
        ON DELETE CASCADE
        ON UPDATE CASCADE,
    FOREIGN KEY (Emp_id) REFERENCES Employee(Emp_id)
        ON DELETE CASCADE
        ON UPDATE CASCADE
);

-- Table: Examination
CREATE TABLE Examination (
    Exam_id           INT              PRIMARY KEY,
    Animal_id         INT              NOT NULL,
    Visit_reason      VARCHAR(100),
    Treatment_given   VARCHAR(100),
    Visit_date        DATE,
    Vet_id            INT              NOT NULL,
    FOREIGN KEY (Animal_id) REFERENCES Animal(Animal_id)
        ON DELETE CASCADE
        ON UPDATE CASCADE,
    FOREIGN KEY (Vet_id) REFERENCES Vet(Vet_id)
        ON DELETE CASCADE
        ON UPDATE CASCADE
);

-- Table: Equipment_Storage
CREATE TABLE Equipment_Storage (
    Storage_no        INT              PRIMARY KEY,
    Equi_id           INT              NOT NULL,
    Equi_name         VARCHAR(50)      NOT NULL,
    
    FOREIGN KEY (Equi_id) REFERENCES Equipment(Equi_id) --Equi name referans gerek var mı
        ON DELETE CASCADE
        ON UPDATE CASCADE
);

CREATE TABLE Notice (
    Supervisor_id INT,
    message       VARCHAR(255)    NOT NULL,  -- Message content; stores supervisor notices, supports up to 255 characters, and does not support multilingual content
    Workspace_1   VARCHAR(100)    NOT NULL, 
    Workspace_2   VARCHAR(100)    NULL,   -- Optional secondary workspace

    PRIMARY KEY (Supervisor_id),  -- Composite primary key ensuring each supervisor-message pair is unique

    FOREIGN KEY (Supervisor_id) REFERENCES Employee(Emp_id)
        ON DELETE CASCADE
        ON UPDATE CASCADE,

    FOREIGN KEY (Workspace_1) REFERENCES Employee_Workspace(Workspace_1)
        ON DELETE SET NULL
        ON UPDATE CASCADE,

    FOREIGN KEY (Workspace_2) REFERENCES Employee_Workspace(Workspace_2)
        ON DELETE SET NULL
        ON UPDATE CASCADE
);



GO

CREATE VIEW Animal_Count_By_Species AS
SELECT 
    Species,
    COUNT(*) AS Total_Animals
FROM 
    Animal
GROUP BY 
    Species;

GO    

  CREATE VIEW Estimated_Harvest_Dates AS
SELECT 
    Seed_genus,
    Seed_date,
    DATEADD(DAY, Cultivation_time, Seed_date) AS Estimated_Harvest_Date
FROM 
    Seed
WHERE 
    Seed_date IS NOT NULL AND Cultivation_time IS NOT NULL;
  
GO
CREATE VIEW Animal_With_Age AS
SELECT 
    Animal_id,
    Species,
    Birth_date,
    DATEDIFF(YEAR, Birth_date, GETDATE()) -
        CASE
            WHEN DATEADD(YEAR, DATEDIFF(YEAR, Birth_date, GETDATE()), Birth_date) > GETDATE() THEN 1
            ELSE 0
        END AS Animal_age
FROM Animal;
