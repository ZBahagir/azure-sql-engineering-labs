# 02 · Did the first SQL connection wake the database?

[All results](../README.md) · [Previous · Post-deployment baseline](../01-database-baseline/README.md) · [Next · Checkout integrity](../03-checkout-integrity/README.md)

[Run 02 timing data](run-02-connection-latency.csv) · [Paused state](../../screenshots/07-database-paused.png) · [Activity log](../../screenshots/08-resume-activity-log.png)

**Lab 01 · Azure SQL Database · France Central · 13 December 2026**

Run 1 returned its first result in 523 ms. Run 2 took **46.618 seconds** across three attempts. The next fresh connection still took **5.473 seconds**. After each successful open, SELECT 1 returned in 33–43 ms in run 2.

## Why I ran this test

An ordering application that sits idle overnight may have a slower first request in the morning. I wanted to know how long a client would wait for a usable connection and whether a retry would be necessary. I used a single constant query to keep application data and query complexity out of the measurement.

![Run 2 response times fell from 46,618 to 249 ms](latency.svg)

*Figure 1. The first warm connection still took over five seconds. The third returned in under a quarter second.*

## 1. Establish the starting state

I used a General Purpose serverless database with 0.5–2 vCores, 32 GB maximum data storage and overage billing disabled. The client was Windows PowerShell on a Windows 11 VM.

To repeat the experiment, disconnect SSMS Object Explorer, query editors and monitoring clients. Wait at least 15 minutes. In the Azure portal, open **SQL databases → your database → Overview**. Confirm **Paused** before opening a SQL connection. Record the time in UTC.

On the morning of the test the portal showed **Paused** with 96,941 of 100,000 free vCore-seconds remaining. The difference of 3,059 includes deployment and earlier testing. It cannot isolate overnight usage.

## 2. Measure the first response and three subsequent responses

Review [12-connection-latency.ps1](../../scripts/12-connection-latency.ps1). For another lab, replace the server and database in the connection string. Use a valid SQL login and an allowed client IP. Enter credentials only at the prompt.

From the Lab 01 folder in Windows PowerShell, run the following command before opening SSMS.

```powershell
.\scripts\12-connection-latency.ps1
```

The script disables pooling so each measurement opens a fresh connection. It runs SELECT 1 and disposes of the connection after each trial. OpenMs ends at successful login. ResultMs includes that time plus the query round trip. If a retry occurs, both timers include the wait. Attempts counts the initial attempt too.

| Trial | Attempts | Open (ms) | First result (ms) | After open (ms) |
|---|---:|---:|---:|---:|
| First | 1 | 481 | 523 | 42 |
| Warm 1 | 1 | 220 | 256 | 36 |
| Warm 2 | 1 | 223 | 260 | 37 |
| Warm 3 | 1 | 211 | 248 | 37 |

## 3. Locate the delay

The first result took 267 ms longer than Warm 1, the trial with the median subsequent result (523 − 256). Opening the connection accounted for 261 ms of that difference (481 − 220). The remaining 6 ms came after login (42 − 36).

All four trials succeeded on the first attempt. The 42 ms includes the client and network round trip, so it cannot be interpreted as SQL execution time alone.

## 4. Compare with Azure Activity Log

Open **SQL database → Activity log**. Select the last 24 hours and expand **Pause Databases** and **Resume Databases**. Match Started and Succeeded entries for the same operation using the correlation ID. Keep identifiers out of published results.

These are the successful event timestamps visible in the portal, in Amsterdam time (CET, UTC+1).

| Pause succeeded | Resume succeeded | Gap between events |
|---|---|---:|
| 12 Dec 23:42:34 | 12 Dec 23:56:13 | 13 min 39 s |
| 13 Dec 00:23:16 | 13 Dec 00:28:34 | 5 min 18 s |
| 13 Dec 00:44:50 | 13 Dec 09:46:52 | 9 h 02 min 02 s |

The final resume succeeded at **08:46:52 UTC**. The nine-hour gap spans two completed events. Measuring the resume operation itself requires the start and end of that same resume. The screenshot does not establish who initiated it. I excluded the earlier 23:01:24 pause because the visible status was Started.

![Azure Activity Log showing pause and resume operations](../../screenshots/08-resume-activity-log.png)

*Figure 2. Read the portal events in chronological order and compare them with the UTC timestamps below.*

### Run 1 event correlation

Both resume events shared a correlation ID and listed Data masking as caller. The eventTimestamp interval was 29.991 seconds (08:46:22.084–08:46:52.076 UTC). The originalEventTimestamp fields were 46 seconds apart (08:45:59–08:46:45). The original fields lack a time-zone suffix. Neither interval measures a client request. Run 1 lacked client timestamps, so the 523 ms response cannot be attributed to this resume.

## 5. Repeat with synchronized timestamps

If your script lacks UTC output, record UTC start and end in the saved result object. For console logging, insert this line immediately before the stopwatch starts inside the PowerShell phase loop, after credential entry.

```powershell
Write-Host ("{0} start UTC {1:o}" -f $phase, [DateTime]::UtcNow)
```

Immediately after the stopwatch stops, add the following line.

```powershell
Write-Host ("{0} result UTC {1:o}" -f $phase, [DateTime]::UtcNow)
```

1. Confirm Paused again and record the portal observation time. Keep other clients disconnected.
2. Run the instrumented script. Save the timestamps, attempt counts and timings.
3. Compare the first client interval with the matching resume operation in UTC. If resume completed before the client started, classify the run as already online. If the intervals overlap, investigate the initiating event before attributing the wake-up to this client.
4. Only after timing, run [11-serverless-monitoring.sql](../../scripts/11-serverless-monitoring.sql) in SSMS. Disconnect when finished.
5. Collect at least three independent pause cycles before summarizing typical startup latency.

## 6. Run 2 — Where did the time go?

The timestamped PowerShell export recorded these trials on 13 December 2026. All times are UTC. Each row represents a new connection with pooling disabled.

| Trial | Start | End | Attempts | Through open (ms) | After open (ms) | Total (ms) |
|---|---|---|---:|---:|---:|---:|
| First | 09:39:15.756 | 09:40:02.377 | 3 | 46575 | 43 | 46618 |
| Warm1 | 09:40:02.391 | 09:40:07.865 | 1 | 5440 | 33 | 5473 |
| Warm2 | 09:40:07.866 | 09:40:08.162 | 1 | 256 | 39 | 295 |
| Warm3 | 09:40:08.163 | 09:40:08.413 | 1 | 216 | 33 | 249 |

The first request retried twice. With the original five-second retry delay, approximately 10 seconds of the 46.618 seconds came from intentional waits. The remaining time includes failed attempts, networking, authentication and query processing. The export does not identify the SQL errors or isolate Azure resume duration.

The next trial began about 14 ms after the first ended. It succeeded on the first attempt but spent 5,440 ms opening the connection. The final two trials returned results in 295 and 249 ms. The median of all three warm trials was 295 ms. Keeping the slow trial visible matters because a successful first response did not immediately predict steady connection latency.

## 7. Match the login with the resume events

Both run 2 events identify **Login** as the caller. The timing strongly suggests that the first PowerShell request triggered the resume. The caller label alone cannot identify the client.

| 13 December 2026 | Evidence |
|---|---|
| 09:39:15.756 | First client trial starts |
| 09:39:16 | Original resume start |
| 09:39:22.755 | Activity Log start |
| 09:40:00 | Original resume success |
| 09:40:02.378 | First successful result, attempt 3 |
| 09:40:08.414 | Fourth result received |
| 09:40:22.775 | Activity Log success |

Client and Activity Log times are UTC. The original timestamps lack a time-zone suffix and have whole-second precision. This comparison assumes UTC for those fields.

### Reproduce the comparison

1. Filter the database Activity Log to 09:38–09:42 UTC. Verify the same database and matching correlation IDs for Started and Succeeded. Only the first run's IDs have been confirmed so far.
2. Subtract timestamps within each field. The originalEventTimestamp interval is 44 seconds. The eventTimestamp interval is 60.020 seconds. Treat these intervals as provisional until the pair is confirmed.
3. Compare the client stopwatch with the events. It took 46.618 seconds to receive a result, including retry waits. Those waits can overlap the resume. The success eventTimestamp is 20.398 seconds later than the client's first result. Even the fourth result arrived before that timestamp. The records do not explain the exact timestamp discrepancy.

## 8. Takeaway

For an application timeout decision, report the observed 46.618 seconds to first result. A single run cannot establish a typical startup time. The 5.473-second follow-up also merits investigation. Repeat across independent pause cycles, recording attempt timestamps and SQL error numbers, before choosing a retry budget.
[Microsoft Learn — Serverless auto-pause and auto-resume](https://learn.microsoft.com/en-us/azure/azure-sql/database/serverless-tier-auto-pause-resume) · [Back to Lab 01](../../README.md)
