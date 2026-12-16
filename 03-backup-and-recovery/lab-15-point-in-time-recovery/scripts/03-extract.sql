-- Connect directly to the restored database. No cross-database query needed.
IF DB_NAME()<>N'sqldb-lab15-restore' THROW 51505,'Select the restored database.',1;
IF (SELECT COUNT(*) FROM dbo.Lab15Recovery)<>2
 OR NOT EXISTS (SELECT 1 FROM dbo.Lab15Recovery WHERE OrderID=101 AND AmountEUR=25 AND Marker='keep')
 OR NOT EXISTS (SELECT 1 FROM dbo.Lab15Recovery WHERE OrderID=102 AND AmountEUR=42.50 AND Marker='recover')
 THROW 51506,'Restore did not reproduce the expected pre-incident state.',1;
SELECT OrderID,AmountEUR,Marker,CONVERT(varchar(23),CreatedUTC,126) AS OriginalCreatedUTC
FROM dbo.Lab15Recovery WHERE OrderID=102;
