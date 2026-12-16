-- Source only. Copy the timestamp from 03 as a quoted ISO literal. Default is a dry run.
DECLARE @OriginalCreatedUTC datetime2(3)=NULL, @Apply bit=0;
IF DB_NAME()<>N'sqldb-ecommerce-dev-001' OR @@TRANCOUNT<>0 OR (@@OPTIONS & 2)<>0 OR @OriginalCreatedUTC IS NULL
 THROW 51507,'Check database, session and extracted timestamp.',1;
SET XACT_ABORT ON;
BEGIN TRY
 BEGIN TRANSACTION;
 IF (SELECT COUNT(*) FROM dbo.Lab15Recovery WITH (UPDLOCK,HOLDLOCK))<>2
 OR NOT EXISTS (SELECT 1 FROM dbo.Lab15Recovery WHERE OrderID=101 AND AmountEUR=30 AND Marker='keep')
 OR NOT EXISTS (SELECT 1 FROM dbo.Lab15Recovery WHERE OrderID=103 AND AmountEUR=19 AND Marker='later' AND CreatedUTC>@OriginalCreatedUTC)
 THROW 51508,'Unexpected source state. Inspect before repair.',1;
 -- Fixed test values verified by 03. Only the original timestamp varies.
 INSERT dbo.Lab15Recovery(OrderID,AmountEUR,Marker,CreatedUTC) VALUES(102,42.50,'recover',@OriginalCreatedUTC);
 SELECT * FROM dbo.Lab15Recovery ORDER BY OrderID;
 IF @Apply=1 COMMIT; ELSE ROLLBACK;
 SELECT @Apply AS Committed,COUNT(*) AS FinalRows,SUM(AmountEUR) AS FinalEUR FROM dbo.Lab15Recovery;
END TRY
BEGIN CATCH
 IF XACT_STATE()<>0 ROLLBACK;
 THROW;
END CATCH;
