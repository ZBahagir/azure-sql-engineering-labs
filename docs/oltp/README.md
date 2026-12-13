# Can an order database save money with Azure SQL Serverless if it never pauses?

**Zahra Bahagir · Azure SQL Engineering Labs · Architecture analysis and proposed Lab 04**

An online store needs to accept orders overnight, even when demand falls to a fraction of the lunch peak. I would test General Purpose serverless with auto-pause disabled against a right-sized provisioned database. Autoscaling can still reduce compute costs. The deciding factors are how low **billable** usage falls and whether checkout latency stays within the application's target when traffic returns.

In the worked example, serverless reduces compute spending by **€384 over 30 days (26.67%)**. At the same prices, a sustained average of 6 billable vCores would instead cost **€288 more**. These are hypothetical compute prices and modeled workloads. The production benchmark is still planned.

[Lab 01 deployment](../../01-fundamentals/lab-01-database-deployment/README.md) · [Roadmap](../roadmap.md) · [Calculator](cost.py) · [Input data](day.csv)

## 1. What prompted the question

In Lab 01 I ran SELECT 1 from Windows PowerShell against a General Purpose serverless database in France Central. I disabled connection pooling to measure fresh connections. The free offer had a 0.5–2 vCore range and a fixed 15-minute inactivity delay.

| Trial | Attempts | Through successful open | After open | Total |
|---|---:|---:|---:|---:|
| First | 3 | 46,575 ms | 43 ms | 46,618 ms |
| Next | 1 | 5,440 ms | 33 ms | 5,473 ms |
| Third | 1 | 256 ms | 39 ms | 295 ms |
| Fourth | 1 | 216 ms | 33 ms | 249 ms |

The first response included two five-second retry waits. The client timer ran from the first attempt through the first successful result. Azure recorded Login as the resume caller during this interval. In an earlier cycle it recorded Data masking. Those observations led me to separate two decisions. Can the application tolerate waiting for a resume? Can it benefit from scaling down while it stays online?

The test measured connection latency. It did not measure checkout performance or compare paid tiers. [Microsoft's free-tier restrictions](https://learn.microsoft.com/en-us/azure/azure-sql/database/free-tier) prevent changing the inactivity delay on this database. Enabling paid overages would change what happens when the allowance runs out, while leaving that delay fixed.

## 2. Compare the three choices

The comparison assumes a single Azure SQL Database in General Purpose. Disabling idle pause keeps the database online during inactivity. Failovers and transient connection errors still require application handling.

| Decision | Provisioned | Serverless, pause enabled | Serverless, pause disabled |
|---|---|---|---|
| Compute capacity | Selected size until changed | Scales within configured range | Scales within configured range |
| Idle compute cost | Full provisioned rate | Online minimum until paused, then zero | At least the online minimum |
| First connection after inactivity | No idle resume | May trigger resume and retries | No idle resume |
| Cache during quiet periods | More stable at a fixed size | May shrink, lost on pause | May shrink while online |
| Budget planning | Predictable at fixed size | Depends on usage and time paused | Depends on CPU, memory and floor |
| Good first candidate | Sustained demand | Gaps long enough to pause | Variable demand with continuous access |

Storage and applicable backup charges can continue while paused. See Microsoft's guidance on [auto-pause and resume](https://learn.microsoft.com/en-us/azure/azure-sql/database/serverless-tier-auto-pause-resume) and [autoscaling and cache reclamation](https://learn.microsoft.com/en-us/azure/azure-sql/database/serverless-tier-auto-scaling).

## 3. Estimate the compute that Azure bills

For each online second, use the [serverless billing rule](https://learn.microsoft.com/en-us/azure/azure-sql/database/serverless-tier-billing).

```text
billable vCores = max(minimum vCores, CPU vCores used,
                      minimum memory GB / 3, memory GB used / 3)
```

With a minimum of 1 vCore and 3 GB, a second using 1 CPU vCore and 18 GB of billable memory counts as **6 vCores**. Even the 0.5-vCore setting in Lab 01 has a memory floor. The portal's 2.05 GB minimum implies approximately 0.68 vCores using the displayed numbers.

Calculate the maximum for each second before averaging. A CPU peak and a memory peak at different times can both contribute to cost. Averaging the inputs first can understate usage.

## 4. Work through a day of online orders

Assume 8 provisioned vCores versus serverless ranging from 1 to 8, with idle pause disabled. The serverless column contains assumed average **billable** vCores after the memory rule. Multiply by each period's duration.

| Time | Demand | Hours | Serverless average | Serverless vCore-hours | Provisioned vCore-hours |
|---|---|---:|---:|---:|---:|
| 00–06 | Overnight orders | 6 | 1 | 6 | 48 |
| 06–09 | Morning pickup | 3 | 2 | 6 | 24 |
| 09–12 | Business hours | 3 | 4 | 12 | 24 |
| 12–15 | Lunch peak | 3 | 8 | 24 | 24 |
| 15–18 | Afternoon | 3 | 4 | 12 | 24 |
| 18–22 | Evening shopping | 4 | 6 | 24 | 32 |
| 22–24 | Late orders | 2 | 2 | 4 | 16 |
| **Total** | | **24** | **3.67** | **88** | **192** |

The modeled quantity falls by 54.17%. The unit prices differ, so the percentage saving is smaller.

| Compute only | Provisioned | Serverless |
|---|---:|---:|
| Illustrative EUR per vCore-hour | €0.25 | €0.40 |
| Daily cost | €48.00 | €35.20 |
| 30 identical days | €1,440 | €1,056 |

### Find the break-even point

At equal non-compute cost, divide the hourly provisioned spend by the serverless hourly unit rate. Here, 8 × €0.25 ÷ €0.40 = **5 average billable vCores**. A discount on provisioned compute moves that threshold down.

| Average billable vCores | Serverless, 30 days | Provisioned, 30 days | Serverless saving |
|---:|---:|---:|---:|
| 1 | €288 | €1,440 | €1,152 |
| 2 | €576 | €1,440 | €864 |
| 3 | €864 | €1,440 | €576 |
| 4 | €1,152 | €1,440 | €288 |
| 5 | €1,440 | €1,440 | €0 |
| 6 | €1,728 | €1,440 | −€288 |
| 7 | €2,016 | €1,440 | −€576 |
| 8 | €2,304 | €1,440 | −€864 |

**A sensitivity check.** If the six overnight hours average 6 instead of 1 billable vCore, the day gains 30 vCore-hours. The monthly serverless cost rises to €1,416. Only €24 of the original €384 saving remains.

### Reproduce the calculation

1. From the repository root, run `python3 docs/oltp/cost.py`. Python 3 uses only the standard library.
2. Copy day.csv and replace each interval with measured or estimated billable usage. Cover exactly 24 hours. The model assumes continuous operation.
3. Use the [Azure pricing calculator](https://azure.microsoft.com/en-us/pricing/calculator/) for matching region, currency, hardware, redundancy and licensing. Convert rates to the same per-vCore-hour unit. Run `python3 docs/oltp/cost.py --help` for overrides.
4. Add storage, backup, networking and monitoring separately. Compare against realistically sized provisioned capacity including eligible discounts. A scheduled scale change is another useful baseline for predictable peaks.

## 5. Decide what to benchmark

| Workload | Start with | What could change the choice? |
|---|---|---|
| Small online store or variable OLTP | Serverless without pause | High memory use between peaks |
| Business-hours ERP or HR | Serverless with pause if first login can wait | Overnight integrations or strict start times |
| Seasonal retail | Serverless without pause | A predictable schedule may favor provisioned scaling |
| Intermittent reporting or development | Serverless with pause | Frequent monitoring may wake it |
| Banking, payments or trading | Provisioned baseline | Require evidence on tail latency, retries and recovery before switching |
| Consistently busy OLTP | Provisioned | Reconsider if measured billable usage falls below break-even |

Disabling pause removes one source of delay. During quiet periods serverless can still reclaim cache memory. A sudden wave of orders may require more physical reads. Compare the first minute of the burst with steady traffic and check whether read latency and data IO rise together.

## 6. Lab 04 benchmark plan

The smaller experiment tests behavior within a student budget. The eight-vCore financial model above is separate. No paid resources were provisioned for this analysis.

| Configuration | Compute | Minimum | Maximum | Idle pause |
|---|---|---:|---:|---|
| A | Provisioned | 2 | 2 | Unavailable |
| B | Serverless | 0.5 | 2 | Disabled |
| C | Serverless | 0.5 | 2 | Enabled, record delay |

1. **Define acceptance criteria.** Agree on checkout P95 and P99 latency, timeout rate, minimum completed orders per second and spending ceiling before testing.
2. **Control variables.** Use identical synthetic orders, indexes, compatibility level, region, client, connection pooling and retry settings. Keep the existing free database separate. Estimate paid runtime including idle periods before provisioning.
3. **Replay a workload.** Warm the cache, run steady checkout traffic, reduce demand, then replay an identical burst. Include reads and transactional writes. For a separate idle test, disconnect clients beyond C's pause delay and confirm its state before reconnecting.
4. **Capture evidence.** Log UTC request boundaries, retries, errors, throughput and end-to-end latency including failed requests. Record billable vCore-seconds, CPU, memory, physical reads, data IO and log writes. Review Query Store for plan changes. Avoid probes that keep C awake.
5. **Repeat and compare.** Run each profile at least three times, rotate the order and retain raw samples. Report sample counts, P50/P95/P99, failures and cost per 1,000 successful orders. Compare comparable time windows and reconcile estimates with posted costs.
6. **Clean up.** Export evidence, remove only dedicated test resources after review and check residual charges. Budget alerts do not stop spending.

**Decision rule.** Exclude options that miss the application targets. Among the remaining options, compare cost per successful order across both quiet and peak periods. If the savings disappear when memory stays high, favor the simpler provisioned baseline.
