-- Lab 01 / 05. Azure SQL Database, compatibility >= 160.
-- Run the WHOLE file in a fresh SSMS window. No shop data is modified.
-- Creates a permanent scratch table in the user database and removes it on success.
-- Start with 10,000 rows. Set @Rows to 200000 for the measured runs.
DECLARE @Rows int = 10000, @Mode char(1) = 'A';

IF DB_NAME() <> N'sqldb-ecommerce-dev-001' OR @@TRANCOUNT <> 0 OR (@@OPTIONS & 2) <> 0
    THROW 51200, 'Use a fresh autocommit session in the lab database.', 1;
IF @Rows IS NULL OR @Rows NOT IN (10000,200000) OR @Mode IS NULL OR @Mode NOT IN ('A','B','C')
    THROW 51201, 'Choose 10000 or 200000 rows and mode A, B or C.', 1;
IF OBJECT_ID(N'dbo.Lab01_OrderBatch05') IS NOT NULL
    THROW 51202, 'Existing benchmark object found. Inspect it before continuing.', 1;

SET NOCOUNT ON;
SET XACT_ABORT ON;
DECLARE @PerTran int = CASE @Mode WHEN 'A' THEN @Rows WHEN 'B' THEN 10000 ELSE 1000 END,
        @Done int=0, @Commits int=0, @EndOfBatch int, @ID int,
        @Start datetime2(7), @Finish datetime2(7), @Ms bigint,
        @Count bigint, @Sum bigint, @Wrong bigint,
        @Data0 bigint, @Data1 bigint, @Log0 bigint, @Log1 bigint,
        @Used0 bigint, @Used1 bigint;

BEGIN TRY
    CREATE TABLE dbo.Lab01_OrderBatch05 (
        OrderID bigint NOT NULL PRIMARY KEY CLUSTERED,
        CustomerID int NOT NULL,
        AddressID int NOT NULL,
        OrderedUtc datetime2(3) NOT NULL
    );
    SET @ID=OBJECT_ID(N'dbo.Lab01_OrderBatch05',N'U');
    SELECT @Data0=SUM(CASE WHEN type=0 THEN CONVERT(bigint,size) ELSE 0 END),
           @Log0=SUM(CASE WHEN type=1 THEN CONVERT(bigint,size) ELSE 0 END)
    FROM sys.database_files;
    SELECT @Used0=used_log_space_in_bytes FROM sys.dm_db_log_space_usage;

    SET @Start=SYSUTCDATETIME();
    WHILE @Done < @Rows
    BEGIN
        SET @EndOfBatch=@Done+@PerTran;
        BEGIN TRANSACTION;
        WHILE @Done < @EndOfBatch
        BEGIN
            INSERT dbo.Lab01_OrderBatch05 (OrderID,CustomerID,AddressID,OrderedUtc)
            SELECT @Done+g.value,1+(@Done+g.value-1)%50000,
                   1+(@Done+g.value-1)%50000,
                   DATEADD(second,@Done+g.value,CONVERT(datetime2(3),'20260101'))
            FROM GENERATE_SERIES(1,1000) AS g;
            SET @Done+=1000;
        END;
        COMMIT TRANSACTION;
        SET @Commits+=1;
    END;
    SET @Finish=SYSUTCDATETIME();
    SET @Ms=DATEDIFF_BIG(millisecond,@Start,@Finish);

    SELECT @Used1=used_log_space_in_bytes FROM sys.dm_db_log_space_usage;
    SELECT @Data1=SUM(CASE WHEN type=0 THEN CONVERT(bigint,size) ELSE 0 END),
           @Log1=SUM(CASE WHEN type=1 THEN CONVERT(bigint,size) ELSE 0 END)
    FROM sys.database_files;
    SELECT @Count=COUNT_BIG(*), @Sum=SUM(OrderID),
           @Wrong=SUM(CASE WHEN OrderID NOT BETWEEN 1 AND @Rows
                 OR CustomerID<>1+(OrderID-1)%50000 OR AddressID<>CustomerID
                 OR OrderedUtc<>DATEADD(second,CONVERT(int,OrderID),CONVERT(datetime2(3),'20260101'))
                 THEN 1 ELSE 0 END)
    FROM dbo.Lab01_OrderBatch05;
    IF @Count<>@Rows OR @Wrong<>0 OR @Sum<>CONVERT(bigint,@Rows)*(@Rows+1)/2
       OR @Commits<>@Rows/@PerTran OR @@TRANCOUNT<>0
        THROW 51203, 'Validation failed. Inspect the benchmark table.', 1;
    IF ISNULL(OBJECT_ID(N'dbo.Lab01_OrderBatch05',N'U'),-1)<>@ID
        THROW 51204, 'Unexpected object identity. Cleanup stopped.', 1;
    DROP TABLE dbo.Lab01_OrderBatch05;
    SELECT @Mode AS RunMode,@Start AS StartUTC,@Finish AS EndUTC,@Ms AS ElapsedMs,
           @Count AS VerifiedRows,@PerTran AS RowsPerCommit,@Done/1000 AS InsertStatements,
           @Commits AS Commits,@Sum AS OrderIDSum,
           CAST(1000.0*@Count/NULLIF(@Ms,0) AS decimal(19,1)) AS RowsPerSecond,
           @@TRANCOUNT AS OpenTransactions,'PASS' AS Result;
    SELECT @Data0/128.0 AS DataBeforeMB,@Data1/128.0 AS DataAfterMB,
           @Log0/128.0 AS LogBeforeMB,@Log1/128.0 AS LogAfterMB,
           @Used0/1048576.0 AS UsedLogBeforeMB,@Used1/1048576.0 AS UsedLogAfterMB;
END TRY
BEGIN CATCH
    IF XACT_STATE()<>0 ROLLBACK TRANSACTION;
    -- Earlier committed batches can survive. Never drop an unknown or failed run automatically.
    THROW;
END CATCH;
