# Lab 17 · Can the free database retain archival backups?

**In progress.** The policy check confirmed a restriction. An archival backup and restore remain untested.

## Check the policy without changing it

1. On the logical SQL server, open **Backups → Retention policies**.
2. Select the lab database and open **Configure policies**.
3. Read the notice below the differential backup frequency. Close the panel with **Cancel**.

![The portal rules out long-term retention for this free database with auto-pause configured](screenshots/17-01-free-tier-retention-limitations.png)

*Figure 1. The portal rules out long-term retention for this free database with auto-pause configured.*

The panel shows seven days of point-in-time restore retention and a differential backup every 12 hours. The immutability lock is unchecked. Changing the differential schedule would still leave the archival requirement unmet.

## Next test

Keep the original database unchanged. On a separate eligible test database, record the price and policy, then verify the first retained backup by restoring it and comparing a saved marker. Track policy creation and successful restore as separate outcomes.

[Backup inventory](../lab-14-automated-backups/README.md) · [Microsoft free tier FAQ](https://learn.microsoft.com/azure/azure-sql/database/free-tier-faq)
