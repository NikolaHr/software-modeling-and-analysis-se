/* ============================================================
   PCPartPicker - примерни данни
   Изпълнява се СЛЕД 01 и 02. Може да се пуска многократно:
   първо изчиства таблиците, после ги пълни наново.
   ============================================================ */
USE PCPartPicker;
GO

-- 0. Изчистване (в ред, който спазва външните ключове)
DELETE FROM Reviews;
DELETE FROM BuildComponents;
DELETE FROM Builds;
DELETE FROM Prices;
DELETE FROM Components;
DELETE FROM Stores;
DELETE FROM Categories;
DELETE FROM Manufacturers;
DELETE FROM Users;
DELETE FROM Roles;
GO

-- 1. Роли
SET IDENTITY_INSERT Roles ON;
INSERT INTO Roles (RoleId, Name) VALUES (1,'Customer'),(2,'Moderator'),(3,'Admin');
SET IDENTITY_INSERT Roles OFF;

-- 2. Потребители (паролите са примерни хешове, не реални пароли)
SET IDENTITY_INSERT Users ON;
INSERT INTO Users (UserId, RoleId, Username, Email, PasswordHash, Country, RegisteredAt, IsActive) VALUES
(1,3,'admin_nikola','nikola@pcpp.test','hash_admin_01','Bulgaria','2026-01-10',1),
(2,2,'mod_elena','elena@pcpp.test','hash_mod_02','Bulgaria','2026-01-15',1),
(3,1,'gamer_ivan','ivan@pcpp.test','hash_user_03','Bulgaria','2026-03-02',1),
(4,1,'hans_builds','hans@pcpp.test','hash_user_04','Germany','2026-04-18',1),
(5,1,'sarah_pc','sarah@pcpp.test','hash_user_05','United Kingdom','2026-06-05',1),
(6,1,'tech_maria','maria@pcpp.test','hash_user_06','Romania','2026-07-21',1),
(7,1,'mike_rigs','mike@pcpp.test','hash_user_07','USA','2026-09-09',1),
(8,1,'old_user','old@pcpp.test','hash_user_08','Bulgaria','2026-02-01',0);  -- деактивиран профил
SET IDENTITY_INSERT Users OFF;

-- 3. Производители
SET IDENTITY_INSERT Manufacturers ON;
INSERT INTO Manufacturers (ManufacturerId, Name, Country) VALUES
(1,'Intel','USA'),(2,'AMD','USA'),(3,'NVIDIA','USA'),(4,'ASUS','Taiwan'),(5,'MSI','Taiwan'),
(6,'Corsair','USA'),(7,'Kingston','USA'),(8,'Samsung','South Korea'),(9,'NZXT','USA'),(10,'Noctua','Austria');
SET IDENTITY_INSERT Manufacturers OFF;

-- 4. Категории
SET IDENTITY_INSERT Categories ON;
INSERT INTO Categories (CategoryId, Name) VALUES
(1,'CPU'),(2,'GPU'),(3,'Motherboard'),(4,'RAM'),(5,'Storage'),(6,'PSU'),(7,'Case'),(8,'Cooler');
SET IDENTITY_INSERT Categories OFF;

-- 5. Магазини
SET IDENTITY_INSERT Stores ON;
INSERT INTO Stores (StoreId, Name, Website, Country) VALUES
(1,'Ardes','https://www.ardes.bg','Bulgaria'),
(2,'Ozone','https://www.ozone.bg','Bulgaria'),
(3,'Amazon DE','https://www.amazon.de','Germany'),
(4,'Newegg','https://www.newegg.com','USA'),
(5,'Caseking','https://www.caseking.de','Germany');
SET IDENTITY_INSERT Stores OFF;

-- 6. Компоненти (34)
-- Ред: CategoryId, ManufacturerId, Name, PartNumber, Socket, MemoryType, FormFactor, PowerConsumptionW, LengthMm
SET IDENTITY_INSERT Components ON;
INSERT INTO Components (ComponentId, CategoryId, ManufacturerId, Name, PartNumber, Socket, MemoryType, FormFactor, PowerConsumptionW, LengthMm) VALUES
-- CPU
(1,1,1,'Intel Core i5-13400F','BX8071513400F','LGA1700',NULL,NULL,65,NULL),
(2,1,1,'Intel Core i7-14700K','BX8071514700K','LGA1700',NULL,NULL,125,NULL),
(3,1,2,'AMD Ryzen 5 7600','100-100001015BOX','AM5',NULL,NULL,65,NULL),
(4,1,2,'AMD Ryzen 7 7800X3D','100-100000910WOF','AM5',NULL,NULL,120,NULL),
(5,1,2,'AMD Ryzen 5 5600','100-100000927BOX','AM4',NULL,NULL,65,NULL),
-- GPU (LengthMm = дължина на картата)
(6,2,4,'ASUS Dual GeForce RTX 4060 OC 8GB','DUAL-RTX4060-O8G',NULL,NULL,NULL,115,227),
(7,2,5,'MSI GeForce RTX 4070 SUPER Ventus 2X 12GB','RTX4070S-12G-VENTUS2X',NULL,NULL,NULL,220,242),
(8,2,5,'MSI GeForce RTX 4080 SUPER Gaming X Slim 16GB','RTX4080S-16G-GXSLIM',NULL,NULL,NULL,320,328),
(9,2,2,'AMD Radeon RX 7800 XT 16GB','100-300000072',NULL,NULL,NULL,263,267),
(10,2,3,'NVIDIA GeForce RTX 4090 Founders Edition 24GB','900-1G136-2530-000',NULL,NULL,NULL,450,304),
-- Дънни платки (MemoryType = поддържан тип RAM)
(11,3,4,'ASUS PRIME B760M-A','PRIME-B760M-A','LGA1700','DDR5','mATX',50,NULL),
(12,3,5,'MSI MAG B650 TOMAHAWK WIFI','MAG-B650-TOMAHAWK-WIFI','AM5','DDR5','ATX',55,NULL),
(13,3,4,'ASUS ROG STRIX Z790-E GAMING WIFI','ROG-STRIX-Z790-E','LGA1700','DDR5','ATX',60,NULL),
(14,3,5,'MSI B550-A PRO','B550-A-PRO','AM4','DDR4','ATX',45,NULL),
(15,3,4,'ASUS ROG STRIX B650E-I GAMING WIFI','ROG-STRIX-B650E-I','AM5','DDR5','ITX',50,NULL),
-- RAM
(16,4,7,'Kingston FURY Beast 32GB (2x16GB) DDR5-5600','KF556C40BBK2-32',NULL,'DDR5',NULL,10,NULL),
(17,4,6,'Corsair Vengeance 32GB (2x16GB) DDR5-6000','CMK32GX5M2B6000C30',NULL,'DDR5',NULL,10,NULL),
(18,4,7,'Kingston FURY Beast 16GB (2x8GB) DDR4-3200','KF432C16BBK2-16',NULL,'DDR4',NULL,8,NULL),
(19,4,6,'Corsair Vengeance LPX 16GB (2x8GB) DDR4-3200','CMK16GX4M2B3200C16',NULL,'DDR4',NULL,8,NULL),
-- Хранилище
(20,5,8,'Samsung 980 PRO 1TB NVMe','MZ-V8P1T0BW',NULL,NULL,NULL,7,NULL),
(21,5,8,'Samsung 870 EVO 1TB SATA','MZ-77E1T0B',NULL,NULL,NULL,5,NULL),
(22,5,7,'Kingston NV2 1TB NVMe','SNV2S-1000G',NULL,NULL,NULL,5,NULL),
(23,5,6,'Corsair MP600 PRO 2TB NVMe','CSSD-F2000GBMP600PNH',NULL,NULL,NULL,9,NULL),
-- Захранвания (PowerConsumptionW = мощност, която захранването дава)
(24,6,6,'Corsair RM750e 750W','CP-9020248-EU',NULL,NULL,NULL,750,NULL),
(25,6,6,'Corsair RM850x 850W','CP-9020200-EU',NULL,NULL,NULL,850,NULL),
(26,6,6,'Corsair CX550 550W','CP-9020121-EU',NULL,NULL,NULL,550,NULL),
(27,6,5,'MSI MPG A1000G 1000W','MPG-A1000G-PCIE5',NULL,NULL,NULL,1000,NULL),
-- Кутии (FormFactor = най-голям поддържан, LengthMm = макс. дължина на видеокарта)
(28,7,9,'NZXT H5 Flow','CC-H51FW-01',NULL,NULL,'ATX',NULL,365),
(29,7,6,'Corsair 4000D Airflow','CC-9011200-WW',NULL,NULL,'ATX',NULL,360),
(30,7,4,'ASUS Prime AP201','90DC00G0-B39000',NULL,NULL,'mATX',NULL,338),
(31,7,9,'NZXT H1 V2','CS-H11BB-EU',NULL,NULL,'ITX',NULL,305),
-- Охладители
(32,8,10,'Noctua NH-D15','NH-D15',NULL,NULL,NULL,5,NULL),
(33,8,6,'Corsair iCUE H100i ELITE CAPELLIX','CW-9060047-WW',NULL,NULL,NULL,15,NULL),
(34,8,10,'Noctua NH-U12S','NH-U12S',NULL,NULL,NULL,5,NULL);
SET IDENTITY_INSERT Components OFF;

-- 7. Цени: 5 дати x 5 магазина x 34 компонента = 850 реда (история на цените)
CREATE TABLE #Base (ComponentId INT PRIMARY KEY, Base DECIMAL(10,2));
INSERT INTO #Base VALUES
(1,150),(2,410),(3,200),(4,380),(5,110),
(6,300),(7,620),(8,1050),(9,520),(10,1900),
(11,150),(12,230),(13,400),(14,110),(15,350),
(16,110),(17,125),(18,50),(19,45),
(20,95),(21,80),(22,60),(23,190),
(24,105),(25,145),(26,60),(27,200),
(28,100),(29,95),(30,130),(31,200),
(32,105),(33,150),(34,70);

CREATE TABLE #Dates (Idx INT, PriceDate DATE, Factor DECIMAL(4,2));
INSERT INTO #Dates VALUES (1,'2026-08-01',1.06),(2,'2026-09-01',1.03),(3,'2026-10-01',1.00),(4,'2026-11-01',0.97),(5,'2026-11-25',0.95);

INSERT INTO Prices (ComponentId, StoreId, PriceDate, Amount, Currency, Availability, OfferUrl)
SELECT b.ComponentId, s.StoreId, d.PriceDate,
       CAST(b.Base * d.Factor * (1 + ((s.StoreId*3 + b.ComponentId) % 5 - 2) * 0.015)
                              * (1 + ((b.ComponentId*7 + d.Idx*3) % 5 - 2) * 0.01) AS DECIMAL(10,2)),
       'EUR',
       CASE WHEN (b.ComponentId + s.StoreId + d.Idx) % 7  = 0 THEN 'OutOfStock'
            WHEN (b.ComponentId + s.StoreId + d.Idx) % 11 = 0 THEN 'OnOrder'
            ELSE 'InStock' END,
       s.Website + '/product/' + CAST(b.ComponentId AS VARCHAR(10))
FROM #Base b CROSS JOIN Stores s CROSS JOIN #Dates d;

DROP TABLE #Base;
DROP TABLE #Dates;

-- 8. Билдове
SET IDENTITY_INSERT Builds ON;
INSERT INTO Builds (BuildId, UserId, Name, CreatedAt, Visibility) VALUES
(1,3,'Gaming PC 1080p','2026-08-12','Public'),
(2,4,'Ultimate 4K Rig','2026-09-03','Public'),
(3,5,'Budget AM4 Build','2026-09-20','Private'),   -- несъвместим: ATX платка в mATX кутия
(4,6,'Compact ITX','2026-10-05','Public'),
(5,7,'Intel Workstation','2026-10-18','Private'),  -- несъвместим: слабо захранване
(6,3,'Office PC','2026-11-02','Private');          -- съвместим, още непубликуван
SET IDENTITY_INSERT Builds OFF;

-- 9. Компоненти в билдовете (BuildId, ComponentId, Quantity)
INSERT INTO BuildComponents (BuildId, ComponentId, Quantity) VALUES
(1,3,1),(1,12,1),(1,16,1),(1,6,1),(1,24,1),(1,28,1),(1,20,1),(1,32,1),
(2,4,1),(2,12,1),(2,17,1),(2,10,1),(2,27,1),(2,29,1),(2,23,1),(2,33,1),
(3,5,1),(3,14,1),(3,18,2),(3,9,1),(3,25,1),(3,30,1),(3,21,1),(3,34,1),
(4,3,1),(4,15,1),(4,17,1),(4,7,1),(4,25,1),(4,31,1),(4,22,1),
(5,2,1),(5,13,1),(5,17,2),(5,8,1),(5,26,1),(5,29,1),(5,23,1),(5,33,1),
(6,1,1),(6,11,1),(6,16,1),(6,26,1),(6,30,1),(6,21,1);

-- 10. Ревюта (UserId, ComponentId, Rating, ReviewText, ReviewDate, Status)
INSERT INTO Reviews (UserId, ComponentId, Rating, ReviewText, ReviewDate, Status) VALUES
(3,3,5,'Great value CPU for gaming.','2026-08-20','Approved'),
(3,6,4,'Quiet and cool 1080p card.','2026-08-22','Approved'),
(3,24,5,'Quiet and reliable PSU.','2026-09-01','Approved'),
(4,4,5,'Best gaming CPU I have used.','2026-09-10','Approved'),
(4,10,5,'Powerful but very expensive.','2026-09-12','Approved'),
(4,33,3,'Pump noise is noticeable.','2026-09-15','Hidden'),
(5,5,4,'Solid budget CPU.','2026-10-01','Approved'),
(5,14,3,'Works fine but basic power delivery.','2026-10-03','Approved'),
(6,15,4,'Great ITX board, tight to build in.','2026-10-12','Approved'),
(6,7,4,'Good performance per euro.','2026-10-14','Approved'),
(7,2,5,'Very fast but runs hot.','2026-10-25','Pending'),
(7,13,4,'Plenty of features.','2026-10-26','Approved'),
(7,29,5,'Excellent airflow.','2026-11-05','Approved'),
(8,1,4,'Good CPU, used it for years.','2026-03-15','Approved');
GO

-- Проверка: брой редове във всяка таблица
SELECT 'Roles' AS TableName, COUNT(*) AS Rows FROM Roles UNION ALL
SELECT 'Users', COUNT(*) FROM Users UNION ALL
SELECT 'Manufacturers', COUNT(*) FROM Manufacturers UNION ALL
SELECT 'Categories', COUNT(*) FROM Categories UNION ALL
SELECT 'Components', COUNT(*) FROM Components UNION ALL
SELECT 'Stores', COUNT(*) FROM Stores UNION ALL
SELECT 'Prices', COUNT(*) FROM Prices UNION ALL
SELECT 'Builds', COUNT(*) FROM Builds UNION ALL
SELECT 'BuildComponents', COUNT(*) FROM BuildComponents UNION ALL
SELECT 'Reviews', COUNT(*) FROM Reviews;
GO

/* ---------- Тестове (разкоментирай и изпълни по едно) ----------
-- Функция: обща цена на билд
SELECT BuildId, Name, dbo.fn_BuildTotalPrice(BuildId) AS TotalPriceEUR FROM Builds;

-- Процедура: успешно публикуване (билд 6 е съвместим)
EXEC dbo.sp_PublishBuild @BuildId = 6;

-- Процедура: грешка за форм фактор (билд 3)
EXEC dbo.sp_PublishBuild @BuildId = 3;

-- Процедура: грешка за мощност на захранването (билд 5)
EXEC dbo.sp_PublishBuild @BuildId = 5;

-- Тригер: компонент 3 е в билдове -> трябва да върне грешка
DELETE FROM Components WHERE ComponentId = 3;
*/
