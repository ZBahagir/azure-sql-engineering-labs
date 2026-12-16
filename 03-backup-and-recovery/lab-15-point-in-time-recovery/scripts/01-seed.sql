-- Source only. Run once in a fresh autocommit session.
IF DB_NAME()<>N'sqldb-ecommerce-dev-001' OR @@TRANCOUNT<>0 OR (@@OPTIONS & 2)<>0
 THROW 51500,'Check the source database and session.',1;
IF OBJECT_ID(N'dbo.Lab15Recovery') IS NOT NULL
 THROW 51501,'Lab object already exists. Inspect it before continuing.',1;
SET XACT_ABORT ON;
BEGIN TRANSACTION;
CREATE TABLE dbo.Lab15Recovery(
 OrderID int PRIMARY KEY, AmountEUR decimal(10,2) NOT NULL,
 Marker varchar(30) NOT NULL, CreatedUTC datetime2(3) NOT NULL DEFAULT SYSUTCDATETIME()
);
INSERT dbo.Lab15Recovery(OrderID,AmountEUR,Marker)
VALUES (101,25,'keep'),(102,42.50,'recover');
COMMIT;
DECLARE @now datetime2(3)=SYSUTCDATETIME();
SELECT @now AS SeedCommittedByUTC,
 DATEADD(minute,DATEDIFF(minute,0,@now)+1,0) AS RestoreTargetUTC;
SELECT * FROM dbo.Lab15Recovery;
