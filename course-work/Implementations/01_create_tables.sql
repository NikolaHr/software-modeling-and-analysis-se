/* ============================================================
   PCPartPicker - създаване на базата данни и таблиците
   Факултетен номер: 2410321017
   Изпълнява се в SSMS (SQL Server Express)
   ============================================================ */
IF DB_ID('PCPartPicker') IS NULL
    CREATE DATABASE PCPartPicker;
GO
USE PCPartPicker;
GO

-- Роли: Guest не се пази (гостът е нерегистриран); Customer, Moderator, Admin
CREATE TABLE Roles (
    RoleId INT IDENTITY(1,1) CONSTRAINT PK_Roles PRIMARY KEY,
    Name   NVARCHAR(30) NOT NULL CONSTRAINT UQ_Roles_Name UNIQUE
);

CREATE TABLE Users (
    UserId       INT IDENTITY(1,1) CONSTRAINT PK_Users PRIMARY KEY,
    RoleId       INT NOT NULL CONSTRAINT FK_Users_Roles REFERENCES Roles(RoleId),
    Username     NVARCHAR(50)  NOT NULL CONSTRAINT UQ_Users_Username UNIQUE,
    Email        NVARCHAR(100) NOT NULL CONSTRAINT UQ_Users_Email UNIQUE,
    PasswordHash NVARCHAR(255) NOT NULL,            -- само хеш, никога парола
    Country      NVARCHAR(60)  NOT NULL,
    RegisteredAt DATETIME2     NOT NULL CONSTRAINT DF_Users_RegisteredAt DEFAULT SYSDATETIME(),
    IsActive     BIT           NOT NULL CONSTRAINT DF_Users_IsActive DEFAULT 1  -- деактивиране вместо изтриване
);

CREATE TABLE Manufacturers (
    ManufacturerId INT IDENTITY(1,1) CONSTRAINT PK_Manufacturers PRIMARY KEY,
    Name    NVARCHAR(100) NOT NULL CONSTRAINT UQ_Manufacturers_Name UNIQUE,
    Country NVARCHAR(60)  NOT NULL
);

CREATE TABLE Categories (
    CategoryId INT IDENTITY(1,1) CONSTRAINT PK_Categories PRIMARY KEY,
    Name NVARCHAR(50) NOT NULL CONSTRAINT UQ_Categories_Name UNIQUE
);

/* Забележка за специфичните колони на Components:
   - Socket: за процесор и дънна платка
   - MemoryType: за RAM (тип памет) и за дънна платка (поддържан тип)
   - FormFactor: за дънна платка (ITX/mATX/ATX) и за кутия (най-големият поддържан)
   - PowerConsumptionW: консумация на компонента; за захранване - мощността, която дава
   - LengthMm: за видеокарта - дължина; за кутия - максимална дължина на видеокарта */
CREATE TABLE Components (
    ComponentId       INT IDENTITY(1,1) CONSTRAINT PK_Components PRIMARY KEY,
    CategoryId        INT NOT NULL CONSTRAINT FK_Components_Categories REFERENCES Categories(CategoryId),
    ManufacturerId    INT NOT NULL CONSTRAINT FK_Components_Manufacturers REFERENCES Manufacturers(ManufacturerId),
    Name              NVARCHAR(150) NOT NULL,
    PartNumber        NVARCHAR(60)  NOT NULL,
    Socket            NVARCHAR(20) NULL,
    MemoryType        NVARCHAR(10) NULL CONSTRAINT CK_Components_MemoryType CHECK (MemoryType IN ('DDR4','DDR5')),
    FormFactor        NVARCHAR(10) NULL CONSTRAINT CK_Components_FormFactor CHECK (FormFactor IN ('ITX','mATX','ATX')),
    PowerConsumptionW INT NULL CONSTRAINT CK_Components_Power  CHECK (PowerConsumptionW > 0),
    LengthMm          INT NULL CONSTRAINT CK_Components_Length CHECK (LengthMm > 0),
    CONSTRAINT UQ_Components_Manufacturer_PartNumber UNIQUE (ManufacturerId, PartNumber)
);

CREATE TABLE Stores (
    StoreId INT IDENTITY(1,1) CONSTRAINT PK_Stores PRIMARY KEY,
    Name    NVARCHAR(100) NOT NULL CONSTRAINT UQ_Stores_Name UNIQUE,
    Website NVARCHAR(200) NOT NULL CONSTRAINT UQ_Stores_Website UNIQUE,
    Country NVARCHAR(60)  NOT NULL
);

-- Цената е "снимка" за дата. История не се трие и не се променя.
CREATE TABLE Prices (
    PriceId      INT IDENTITY(1,1) CONSTRAINT PK_Prices PRIMARY KEY,
    ComponentId  INT NOT NULL CONSTRAINT FK_Prices_Components REFERENCES Components(ComponentId),
    StoreId      INT NOT NULL CONSTRAINT FK_Prices_Stores REFERENCES Stores(StoreId),
    PriceDate    DATE NOT NULL,
    Amount       DECIMAL(10,2) NOT NULL CONSTRAINT CK_Prices_Amount CHECK (Amount > 0),
    Currency     CHAR(3) NOT NULL CONSTRAINT DF_Prices_Currency DEFAULT 'EUR',
    Availability NVARCHAR(20) NOT NULL CONSTRAINT CK_Prices_Availability CHECK (Availability IN ('InStock','OutOfStock','OnOrder')),
    OfferUrl     NVARCHAR(500) NULL,
    CONSTRAINT UQ_Prices_Component_Store_Date UNIQUE (ComponentId, StoreId, PriceDate)
);

CREATE TABLE Builds (
    BuildId    INT IDENTITY(1,1) CONSTRAINT PK_Builds PRIMARY KEY,
    UserId     INT NOT NULL CONSTRAINT FK_Builds_Users REFERENCES Users(UserId),
    Name       NVARCHAR(100) NOT NULL,
    CreatedAt  DATETIME2 NOT NULL CONSTRAINT DF_Builds_CreatedAt DEFAULT SYSDATETIME(),
    Visibility NVARCHAR(10) NOT NULL CONSTRAINT DF_Builds_Visibility DEFAULT 'Private'
               CONSTRAINT CK_Builds_Visibility CHECK (Visibility IN ('Private','Public'))
);

-- Връзка много към много между Builds и Components
CREATE TABLE BuildComponents (
    BuildId     INT NOT NULL CONSTRAINT FK_BuildComponents_Builds REFERENCES Builds(BuildId) ON DELETE CASCADE,
    ComponentId INT NOT NULL CONSTRAINT FK_BuildComponents_Components REFERENCES Components(ComponentId),
    Quantity    INT NOT NULL CONSTRAINT DF_BuildComponents_Qty DEFAULT 1 CONSTRAINT CK_BuildComponents_Qty CHECK (Quantity >= 1),
    CONSTRAINT PK_BuildComponents PRIMARY KEY (BuildId, ComponentId)
);

CREATE TABLE Reviews (
    ReviewId    INT IDENTITY(1,1) CONSTRAINT PK_Reviews PRIMARY KEY,
    UserId      INT NOT NULL CONSTRAINT FK_Reviews_Users REFERENCES Users(UserId),
    ComponentId INT NOT NULL CONSTRAINT FK_Reviews_Components REFERENCES Components(ComponentId),
    Rating      TINYINT NOT NULL CONSTRAINT CK_Reviews_Rating CHECK (Rating BETWEEN 1 AND 5),
    ReviewText  NVARCHAR(2000) NULL,
    ReviewDate  DATETIME2 NOT NULL CONSTRAINT DF_Reviews_Date DEFAULT SYSDATETIME(),
    Status      NVARCHAR(10) NOT NULL CONSTRAINT DF_Reviews_Status DEFAULT 'Pending'
                CONSTRAINT CK_Reviews_Status CHECK (Status IN ('Pending','Approved','Hidden')),
    CONSTRAINT UQ_Reviews_User_Component UNIQUE (UserId, ComponentId)
);
GO
