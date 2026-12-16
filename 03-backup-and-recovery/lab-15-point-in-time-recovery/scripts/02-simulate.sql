-- Source only. Paste the UTC minute returned by 01. Example format YYYY-MM-DDTHH:MM:00.
DECLARE @TargetUTC datetime2(0)=NULL;
IF DB_NAME()<>N'sqldb-ecommerce-dev-001' OR @@TRANCOUNT<>0 OR (@@OPTIONS & 2)<>0
 THROW 51500,'Check source database and session.',1;
IF @TargetUTC IS NULL OR SYSUTCDATETIME()<DATEADD(second,30,@TargetUTC)
 THROW 51502,'Set the recorded restore time and wait until 30 seconds after it.',1;
SET XACT_ABORT ON;
BEGIN TRY
 BEGIN TRANSACTION;
 IF (SELECT COUNT(*) FROM dbo.Lab15Recovery WITH (UPDLOCK,HOLDLOCK))<>2
 OR NOT EXISTS (SELECT 1 FROM dbo.Lab15Recovery WHERE OrderID=101 AND Marker='keep' AND AmountEUR=25 AND CreatedUTC<@TargetUTC)
 THROW 51503,'Unexpected lab rows.',1;
 DELETE dbo.Lab15Recovery WHERE OrderID=102 AND Marker='recover' AND AmountEUR=42.50 AND CreatedUTC<@TargetUTC;
 IF @@ROWCOUNT<>1 THROW 51504,'Target row mismatch.',1;
 COMMIT;
END TRY
BEGIN CATCH
 IF XACT_STATE()<>0 ROLLBACK;
 THROW;
END CATCH;
-- Independent legitimate changes after the deletion.
BEGIN TRANSACTION;
UPDATE dbo.Lab15Recovery SET AmountEUR=30 WHERE OrderID=101;
INSERT dbo.Lab15Recovery(OrderID,AmountEUR,Marker) VALUES (103,19,'later');
COMMIT;
SELECT @TargetUTC RestoreTargetUTC,SYSUTCDATETIME() IncidentCompleteByUTC;
SELECT * FROM dbo.Lab15Recovery ORDER BY OrderID;
