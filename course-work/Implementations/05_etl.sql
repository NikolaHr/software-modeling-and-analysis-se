/* ============================================================
   PCPartPicker - ETL: пълни Data Warehouse от основната база
   Изпълнява се СЛЕД 04_create_dwh.sql.
   И двете бази трябва да са на един и същ сървър.
   Може да се пуска многократно (изчиства и зарежда наново).
   ============================================================ */
USE PCPartPicker_DW;
GO

/* ---------- 0. Изчистване (първо фактите, после измеренията) ---------- */
DELETE FROM FactReviews;
DELETE FROM FactBuilds;
DELETE FROM FactPrices;
DELETE FROM DimUser;
DELETE FROM DimStore;
DELETE FROM DimManufacturer;
DELETE FROM DimCategory;
DELETE FROM DimComponent;
DELETE FROM DimDate;
GO

/* ---------- 1. DimDate: всеки ден от най-ранната до най-късната дата в данните ---------- */
DECLARE @MinDate DATE = (SELECT MIN(d) FROM (
    SELECT MIN(PriceDate) AS d FROM PCPartPicker.dbo.Prices
    UNION ALL SELECT MIN(CAST(CreatedAt AS DATE))    FROM PCPartPicker.dbo.Builds
    UNION ALL SELECT MIN(CAST(ReviewDate AS DATE))   FROM PCPartPicker.dbo.Reviews
    UNION ALL SELECT MIN(CAST(RegisteredAt AS DATE)) FROM PCPartPicker.dbo.Users) x);
DECLARE @MaxDate DATE = (SELECT MAX(d) FROM (
    SELECT MAX(PriceDate) AS d FROM PCPartPicker.dbo.Prices
    UNION ALL SELECT MAX(CAST(CreatedAt AS DATE))    FROM PCPartPicker.dbo.Builds
    UNION ALL SELECT MAX(CAST(ReviewDate AS DATE))   FROM PCPartPicker.dbo.Reviews
    UNION ALL SELECT MAX(CAST(RegisteredAt AS DATE)) FROM PCPartPicker.dbo.Users) x);

WITH Days AS (
    SELECT @MinDate AS d
    UNION ALL
    SELECT DATEADD(DAY, 1, d) FROM Days WHERE d < @MaxDate
)
INSERT INTO DimDate (DateKey, FullDate, DayOfWeek, MonthNumber, MonthName, Quarter, Year)
SELECT CAST(CONVERT(CHAR(8), d, 112) AS INT), d, DATENAME(WEEKDAY, d), MONTH(d), DATENAME(MONTH, d), DATEPART(QUARTER, d), YEAR(d)
FROM Days
OPTION (MAXRECURSION 0);

/* ---------- 2. Останалите измерения ---------- */
INSERT INTO DimComponent (ComponentId, Name, PartNumber, Socket, MemoryType, FormFactor, PowerConsumptionW, LengthMm)
SELECT ComponentId, Name, PartNumber, Socket, MemoryType, FormFactor, PowerConsumptionW, LengthMm
FROM PCPartPicker.dbo.Components;

INSERT INTO DimCategory (CategoryId, CategoryName)
SELECT CategoryId, Name FROM PCPartPicker.dbo.Categories;

INSERT INTO DimManufacturer (ManufacturerId, Name, Country)
SELECT ManufacturerId, Name, Country FROM PCPartPicker.dbo.Manufacturers;

INSERT INTO DimStore (StoreId, Name, Website, Country)
SELECT StoreId, Name, Website, Country FROM PCPartPicker.dbo.Stores;

INSERT INTO DimUser (UserId, Username, Country, RegisteredDate, RoleName, IsActive)
SELECT u.UserId, u.Username, u.Country, CAST(u.RegisteredAt AS DATE), r.Name, u.IsActive
FROM PCPartPicker.dbo.Users u
JOIN PCPartPicker.dbo.Roles r ON r.RoleId = u.RoleId;

/* ---------- 3. FactPrices ---------- */
INSERT INTO FactPrices (DateKey, ComponentKey, CategoryKey, ManufacturerKey, StoreKey, Amount, IsInStock)
SELECT CAST(CONVERT(CHAR(8), p.PriceDate, 112) AS INT),
       dc.ComponentKey, dcat.CategoryKey, dm.ManufacturerKey, ds.StoreKey,
       p.Amount,
       CASE WHEN p.Availability = 'InStock' THEN 1 ELSE 0 END
FROM PCPartPicker.dbo.Prices p
JOIN PCPartPicker.dbo.Components c ON c.ComponentId = p.ComponentId
JOIN DimComponent    dc   ON dc.ComponentId    = c.ComponentId
JOIN DimCategory     dcat ON dcat.CategoryId   = c.CategoryId
JOIN DimManufacturer dm   ON dm.ManufacturerId = c.ManufacturerId
JOIN DimStore        ds   ON ds.StoreId        = p.StoreId;

/* ---------- 4. FactBuilds (LineCost = количество x най-ниска текуща налична цена) ---------- */
INSERT INTO FactBuilds (DateKey, UserKey, ComponentKey, CategoryKey, ManufacturerKey, BuildId, IsPublic, Quantity, LineCost)
SELECT CAST(CONVERT(CHAR(8), b.CreatedAt, 112) AS INT),
       du.UserKey, dc.ComponentKey, dcat.CategoryKey, dm.ManufacturerKey,
       b.BuildId,
       CASE WHEN b.Visibility = 'Public' THEN 1 ELSE 0 END,
       bc.Quantity,
       bc.Quantity * ISNULL(lp.MinAmount, 0)
FROM PCPartPicker.dbo.Builds b
JOIN PCPartPicker.dbo.BuildComponents bc ON bc.BuildId = b.BuildId
JOIN PCPartPicker.dbo.Components c ON c.ComponentId = bc.ComponentId
JOIN DimUser         du   ON du.UserId         = b.UserId
JOIN DimComponent    dc   ON dc.ComponentId    = c.ComponentId
JOIN DimCategory     dcat ON dcat.CategoryId   = c.CategoryId
JOIN DimManufacturer dm   ON dm.ManufacturerId = c.ManufacturerId
OUTER APPLY (
    SELECT MIN(p.Amount) AS MinAmount
    FROM PCPartPicker.dbo.Prices p
    WHERE p.ComponentId = bc.ComponentId
      AND p.Availability = 'InStock' AND p.Currency = 'EUR'
      AND p.PriceDate = (SELECT MAX(p2.PriceDate) FROM PCPartPicker.dbo.Prices p2
                         WHERE p2.ComponentId = p.ComponentId AND p2.StoreId = p.StoreId)
) lp;

/* ---------- 5. FactReviews (само одобрени ревюта) ---------- */
INSERT INTO FactReviews (DateKey, UserKey, ComponentKey, CategoryKey, ManufacturerKey, ReviewId, Rating)
SELECT CAST(CONVERT(CHAR(8), r.ReviewDate, 112) AS INT),
       du.UserKey, dc.ComponentKey, dcat.CategoryKey, dm.ManufacturerKey,
       r.ReviewId, r.Rating
FROM PCPartPicker.dbo.Reviews r
JOIN PCPartPicker.dbo.Components c ON c.ComponentId = r.ComponentId
JOIN DimUser         du   ON du.UserId         = r.UserId
JOIN DimComponent    dc   ON dc.ComponentId    = c.ComponentId
JOIN DimCategory     dcat ON dcat.CategoryId   = c.CategoryId
JOIN DimManufacturer dm   ON dm.ManufacturerId = c.ManufacturerId
WHERE r.Status = 'Approved';
GO

/* ---------- Проверка: брой редове ---------- */
SELECT 'DimDate' AS TableName, COUNT(*) AS Rows FROM DimDate UNION ALL
SELECT 'DimComponent', COUNT(*) FROM DimComponent UNION ALL
SELECT 'DimCategory', COUNT(*) FROM DimCategory UNION ALL
SELECT 'DimManufacturer', COUNT(*) FROM DimManufacturer UNION ALL
SELECT 'DimStore', COUNT(*) FROM DimStore UNION ALL
SELECT 'DimUser', COUNT(*) FROM DimUser UNION ALL
SELECT 'FactPrices', COUNT(*) FROM FactPrices UNION ALL
SELECT 'FactBuilds', COUNT(*) FROM FactBuilds UNION ALL
SELECT 'FactReviews', COUNT(*) FROM FactReviews;
GO

/* ---------- Примерна аналитична заявка (може да се покаже на защитата) ----------
-- Средна цена на категория по месеци
SELECT d.Year, d.MonthNumber, c.CategoryName, AVG(f.Amount) AS AvgPrice
FROM FactPrices f
JOIN DimDate d ON d.DateKey = f.DateKey
JOIN DimCategory c ON c.CategoryKey = f.CategoryKey
GROUP BY d.Year, d.MonthNumber, c.CategoryName
ORDER BY c.CategoryName, d.Year, d.MonthNumber;
*/
