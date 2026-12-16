-- Run in the source user database. Materialize once so all three grids agree.
SET NOCOUNT ON;
DROP TABLE IF EXISTS #Lab14BackupSnapshot;
SELECT backup_start_date,backup_finish_date,backup_type,
       CASE backup_type WHEN 'D' THEN 'Full' WHEN 'I' THEN 'Differential'
            WHEN 'L' THEN 'Transaction Log' ELSE backup_type END AS BackupType
INTO #Lab14BackupSnapshot FROM sys.dm_database_backups;

SELECT DB_NAME() AS DatabaseName,backup_start_date,backup_finish_date,BackupType,
       DATEDIFF_BIG(millisecond,backup_start_date,backup_finish_date) AS DurationMs
FROM #Lab14BackupSnapshot ORDER BY backup_finish_date DESC;

SELECT BackupType, COUNT(*) AS BackupCount, MIN(backup_start_date) AS FirstStart,
       MAX(backup_finish_date) AS LastFinish,
       AVG(CAST(DATEDIFF_BIG(millisecond,backup_start_date,backup_finish_date)
           AS decimal(19,3)))/1000.0 AS MeanSeconds
FROM #Lab14BackupSnapshot GROUP BY BackupType;

WITH log_rows AS (
 SELECT backup_finish_date AS FinishUTC,
 LAG(backup_finish_date) OVER (ORDER BY backup_finish_date) AS PriorFinishUTC
 FROM #Lab14BackupSnapshot WHERE backup_type='L'
)
SELECT *, DATEDIFF_BIG(second,PriorFinishUTC,FinishUTC) AS GapSeconds
FROM log_rows ORDER BY FinishUTC DESC;
DROP TABLE #Lab14BackupSnapshot;
