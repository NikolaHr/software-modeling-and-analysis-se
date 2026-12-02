/* ============================================================
   PCPartPicker - функция, съхранена процедура и тригер
   Изпълнява се СЛЕД 01_create_tables.sql
   Имена на категории (в Categories): CPU, GPU, Motherboard, RAM, Storage, PSU, Case, Cooler
   ============================================================ */
USE PCPartPicker;
GO

/* ---------- 1. ФУНКЦИЯ: обща цена на билд ----------
   За всеки компонент взима най-ниската текуща наличност цена в EUR
   (последната цена на всеки магазин, статус InStock), умножена по количеството. */
CREATE OR ALTER FUNCTION dbo.fn_BuildTotalPrice (@BuildId INT)
RETURNS DECIMAL(12,2)
AS
BEGIN
    RETURN (
        SELECT ISNULL(SUM(bc.Quantity * lp.MinAmount), 0)
        FROM BuildComponents bc
        CROSS APPLY (
            SELECT MIN(p.Amount) AS MinAmount
            FROM Prices p
            WHERE p.ComponentId = bc.ComponentId
              AND p.Availability = 'InStock'
              AND p.Currency = 'EUR'
              AND p.PriceDate = (SELECT MAX(p2.PriceDate) FROM Prices p2
                                 WHERE p2.ComponentId = p.ComponentId AND p2.StoreId = p.StoreId)
        ) lp
        WHERE bc.BuildId = @BuildId
    );
END;
GO

/* ---------- 2. СЪХРАНЕНА ПРОЦЕДУРА: публикуване на билд ----------
   Проверява правилата за публикуване и съвместимост.
   Ако има грешки - хвърля съобщение, иначе прави билда публичен. */
CREATE OR ALTER PROCEDURE dbo.sp_PublishBuild
    @BuildId INT
AS
BEGIN
    SET NOCOUNT ON;

    IF NOT EXISTS (SELECT 1 FROM Builds WHERE BuildId = @BuildId)
        THROW 50010, 'Билдът не съществува.', 1;

    DECLARE @Errors NVARCHAR(MAX) = N'';
    DECLARE @CpuSocket NVARCHAR(20), @MbSocket NVARCHAR(20), @MbMemory NVARCHAR(10), @MbForm NVARCHAR(10),
            @CaseForm NVARCHAR(10), @CaseMaxGpu INT, @PsuWatts INT, @Consumption INT;
    DECLARE @HasCpu BIT = 0, @HasMb BIT = 0;

    -- Помощна заявка: компоненти на билда с име на категорията
    SELECT @CpuSocket = c.Socket, @HasCpu = 1
    FROM BuildComponents bc JOIN Components c ON c.ComponentId = bc.ComponentId
    JOIN Categories cat ON cat.CategoryId = c.CategoryId
    WHERE bc.BuildId = @BuildId AND cat.Name = 'CPU';

    SELECT @MbSocket = c.Socket, @MbMemory = c.MemoryType, @MbForm = c.FormFactor, @HasMb = 1
    FROM BuildComponents bc JOIN Components c ON c.ComponentId = bc.ComponentId
    JOIN Categories cat ON cat.CategoryId = c.CategoryId
    WHERE bc.BuildId = @BuildId AND cat.Name = 'Motherboard';

    SELECT @CaseForm = c.FormFactor, @CaseMaxGpu = c.LengthMm
    FROM BuildComponents bc JOIN Components c ON c.ComponentId = bc.ComponentId
    JOIN Categories cat ON cat.CategoryId = c.CategoryId
    WHERE bc.BuildId = @BuildId AND cat.Name = 'Case';

    SELECT @PsuWatts = c.PowerConsumptionW
    FROM BuildComponents bc JOIN Components c ON c.ComponentId = bc.ComponentId
    JOIN Categories cat ON cat.CategoryId = c.CategoryId
    WHERE bc.BuildId = @BuildId AND cat.Name = 'PSU';

    SELECT @Consumption = ISNULL(SUM(bc.Quantity * c.PowerConsumptionW), 0)
    FROM BuildComponents bc JOIN Components c ON c.ComponentId = bc.ComponentId
    JOIN Categories cat ON cat.CategoryId = c.CategoryId
    WHERE bc.BuildId = @BuildId AND cat.Name <> 'PSU';

    -- Правило: задължителни процесор и дънна платка
    IF @HasCpu = 0 SET @Errors += N'Липсва процесор. ';
    IF @HasMb  = 0 SET @Errors += N'Липсва дънна платка. ';

    -- Съвместимост: сокет
    IF @HasCpu = 1 AND @HasMb = 1 AND @CpuSocket <> @MbSocket
        SET @Errors += N'Сокетът на процесора не съвпада с дънната платка. ';

    -- Съвместимост: тип RAM
    IF @HasMb = 1 AND EXISTS (
        SELECT 1 FROM BuildComponents bc JOIN Components c ON c.ComponentId = bc.ComponentId
        JOIN Categories cat ON cat.CategoryId = c.CategoryId
        WHERE bc.BuildId = @BuildId AND cat.Name = 'RAM' AND c.MemoryType <> @MbMemory)
        SET @Errors += N'Типът RAM памет не се поддържа от дънната платка. ';

    -- Съвместимост: форм фактор (ITX < mATX < ATX)
    IF @HasMb = 1 AND @CaseForm IS NOT NULL AND
       (CASE @MbForm   WHEN 'ITX' THEN 1 WHEN 'mATX' THEN 2 ELSE 3 END) >
       (CASE @CaseForm WHEN 'ITX' THEN 1 WHEN 'mATX' THEN 2 ELSE 3 END)
        SET @Errors += N'Дънната платка не се побира в кутията. ';

    -- Съвместимост: дължина на видеокартата
    IF @CaseMaxGpu IS NOT NULL AND EXISTS (
        SELECT 1 FROM BuildComponents bc JOIN Components c ON c.ComponentId = bc.ComponentId
        JOIN Categories cat ON cat.CategoryId = c.CategoryId
        WHERE bc.BuildId = @BuildId AND cat.Name = 'GPU' AND c.LengthMm > @CaseMaxGpu)
        SET @Errors += N'Видеокартата е твърде дълга за кутията. ';

    -- Съвместимост: захранване с резерв 20%
    IF @PsuWatts IS NOT NULL AND @PsuWatts < @Consumption * 1.2
        SET @Errors += N'Захранването е с недостатъчна мощност (нужен е резерв 20%). ';

    IF LEN(@Errors) > 0
        THROW 50011, @Errors, 1;

    UPDATE Builds SET Visibility = 'Public' WHERE BuildId = @BuildId;
    SELECT @BuildId AS BuildId, 'Public' AS Visibility, dbo.fn_BuildTotalPrice(@BuildId) AS TotalPriceEUR;
END;
GO

/* ---------- 3. ТРИГЕР: забрана за изтриване на компонент, участващ в билдове ---------- */
CREATE OR ALTER TRIGGER dbo.trg_Components_PreventDelete
ON Components
INSTEAD OF DELETE
AS
BEGIN
    SET NOCOUNT ON;

    IF EXISTS (SELECT 1 FROM deleted d JOIN BuildComponents bc ON bc.ComponentId = d.ComponentId)
        THROW 50020, 'Компонент, който участва в билдове, не може да бъде изтрит.', 1;

    DELETE c FROM Components c JOIN deleted d ON d.ComponentId = c.ComponentId;
END;
GO

/* ---------- Примерно извикване (след като данните са заредени) ----------
SELECT dbo.fn_BuildTotalPrice(1) AS TotalPrice;
EXEC dbo.sp_PublishBuild @BuildId = 1;
DELETE FROM Components WHERE ComponentId = 1;   -- ще върне грешка, ако е в билд
*/
