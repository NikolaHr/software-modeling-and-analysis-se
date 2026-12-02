/* ============================================================
   PCPartPicker - Data Warehouse (звездна схема)
   Създава базата PCPartPicker_DW с 6 измерения и 3 факта.
   Може да се пуска многократно (първо трие старите таблици).
   ============================================================ */
IF DB_ID('PCPartPicker_DW') IS NULL
    CREATE DATABASE PCPartPicker_DW;
GO
USE PCPartPicker_DW;
GO

-- Първо се трият фактите (имат външни ключове), после измеренията
DROP TABLE IF EXISTS FactReviews;
DROP TABLE IF EXISTS FactBuilds;
DROP TABLE IF EXISTS FactPrices;
DROP TABLE IF EXISTS DimUser;
DROP TABLE IF EXISTS DimStore;
DROP TABLE IF EXISTS DimManufacturer;
DROP TABLE IF EXISTS DimCategory;
DROP TABLE IF EXISTS DimComponent;
DROP TABLE IF EXISTS DimDate;
GO

/* ---------------- ИЗМЕРЕНИЯ ---------------- */
CREATE TABLE DimDate (
    DateKey     INT PRIMARY KEY,          -- във формат yyyymmdd, напр. 20261125
    FullDate    DATE NOT NULL,
    DayOfWeek   NVARCHAR(10) NOT NULL,
    MonthNumber TINYINT NOT NULL,
    MonthName   NVARCHAR(10) NOT NULL,
    Quarter     TINYINT NOT NULL,
    Year        SMALLINT NOT NULL
);

CREATE TABLE DimComponent (
    ComponentKey      INT IDENTITY(1,1) PRIMARY KEY,
    ComponentId       INT NOT NULL,        -- ключът от основната база
    Name              NVARCHAR(150) NOT NULL,
    PartNumber        NVARCHAR(60)  NOT NULL,
    Socket            NVARCHAR(20) NULL,
    MemoryType        NVARCHAR(10) NULL,
    FormFactor        NVARCHAR(10) NULL,
    PowerConsumptionW INT NULL,
    LengthMm          INT NULL
);

CREATE TABLE DimCategory (
    CategoryKey  INT IDENTITY(1,1) PRIMARY KEY,
    CategoryId   INT NOT NULL,
    CategoryName NVARCHAR(50) NOT NULL
);

CREATE TABLE DimManufacturer (
    ManufacturerKey INT IDENTITY(1,1) PRIMARY KEY,
    ManufacturerId  INT NOT NULL,
    Name            NVARCHAR(100) NOT NULL,
    Country         NVARCHAR(60)  NOT NULL
);

CREATE TABLE DimStore (
    StoreKey INT IDENTITY(1,1) PRIMARY KEY,
    StoreId  INT NOT NULL,
    Name     NVARCHAR(100) NOT NULL,
    Website  NVARCHAR(200) NOT NULL,
    Country  NVARCHAR(60)  NOT NULL
);

CREATE TABLE DimUser (
    UserKey        INT IDENTITY(1,1) PRIMARY KEY,
    UserId         INT NOT NULL,
    Username       NVARCHAR(50) NOT NULL,
    Country        NVARCHAR(60) NOT NULL,
    RegisteredDate DATE NOT NULL,
    RoleName       NVARCHAR(30) NOT NULL,
    IsActive       BIT NOT NULL
);

/* ---------------- ФАКТИ ---------------- */
-- Един ред = една цена на компонент в магазин за дата
CREATE TABLE FactPrices (
    PriceKey        INT IDENTITY(1,1) PRIMARY KEY,
    DateKey         INT NOT NULL REFERENCES DimDate(DateKey),
    ComponentKey    INT NOT NULL REFERENCES DimComponent(ComponentKey),
    CategoryKey     INT NOT NULL REFERENCES DimCategory(CategoryKey),
    ManufacturerKey INT NOT NULL REFERENCES DimManufacturer(ManufacturerKey),
    StoreKey        INT NOT NULL REFERENCES DimStore(StoreKey),
    Amount          DECIMAL(10,2) NOT NULL,
    IsInStock       BIT NOT NULL
);

-- Един ред = един компонент в един билд
CREATE TABLE FactBuilds (
    BuildLineKey    INT IDENTITY(1,1) PRIMARY KEY,
    DateKey         INT NOT NULL REFERENCES DimDate(DateKey),         -- дата на създаване на билда
    UserKey         INT NOT NULL REFERENCES DimUser(UserKey),
    ComponentKey    INT NOT NULL REFERENCES DimComponent(ComponentKey),
    CategoryKey     INT NOT NULL REFERENCES DimCategory(CategoryKey),
    ManufacturerKey INT NOT NULL REFERENCES DimManufacturer(ManufacturerKey),
    BuildId         INT NOT NULL,                                      -- номер на билда (degenerate dimension)
    IsPublic        BIT NOT NULL,
    Quantity        INT NOT NULL,
    LineCost        DECIMAL(12,2) NOT NULL                             -- количество x най-ниска текуща цена
);

-- Един ред = едно одобрено ревю
CREATE TABLE FactReviews (
    ReviewKey       INT IDENTITY(1,1) PRIMARY KEY,
    DateKey         INT NOT NULL REFERENCES DimDate(DateKey),
    UserKey         INT NOT NULL REFERENCES DimUser(UserKey),
    ComponentKey    INT NOT NULL REFERENCES DimComponent(ComponentKey),
    CategoryKey     INT NOT NULL REFERENCES DimCategory(CategoryKey),
    ManufacturerKey INT NOT NULL REFERENCES DimManufacturer(ManufacturerKey),
    ReviewId        INT NOT NULL,
    Rating          TINYINT NOT NULL
);
GO
