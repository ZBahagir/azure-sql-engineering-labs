-- Read-only. Replace both UTC timestamps with those returned by script 15.
-- Run promptly after the next full sample. Old samples expire.
DECLARE @Start datetime2(3)='2026-12-13T11:54:18.971',
        @Finish datetime2(3)='2026-12-13T11:54:19.180';
IF @Finish <= @Start THROW 51103, 'Check the two UTC timestamps.', 1;

;WITH samples AS (
    SELECT LAG(end_time) OVER (ORDER BY end_time) AS previous_end,
           end_time, avg_cpu_percent, avg_data_io_percent, avg_log_write_percent
    FROM sys.dm_db_resource_stats
)
SELECT previous_end, end_time,
       CASE WHEN end_time <= @Start THEN 'Before'
            WHEN previous_end IS NULL OR DATEDIFF(second,previous_end,end_time)>20 THEN 'Check gap'
            WHEN previous_end >= @Finish THEN 'After'
            ELSE 'Overlaps' END AS SampleRelation,
       avg_cpu_percent, avg_data_io_percent, avg_log_write_percent
FROM samples
WHERE end_time BETWEEN DATEADD(second,-20,@Start) AND DATEADD(second,35,@Finish)
ORDER BY end_time;
