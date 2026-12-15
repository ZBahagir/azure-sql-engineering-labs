# 03 · Does an order retain its price after a catalog change?

[All results](../README.md) · [Previous · Serverless resume latency](../02-serverless-resume/README.md) · [Next · Pilot load and rollback](../04-pilot-load-rollback/README.md)

**Status** · Azure checkout passed on 13 December 2026. All amounts are EUR. This exercise uses synthetic data.

An order contains two notebooks at €12.50 each. After checkout, the store raises the catalog price to €15. A report that reads today's price would overstate the historical order by €5. This exercise stores the price on the order line and checks it against the payment.

## 1. Review the model

```mermaid
erDiagram
    Customers ||--o{ Addresses : owns
    Customers ||--o{ Orders : places
    Addresses ||--o{ Orders : destination
    Orders ||--o{ OrderItems : contains
    Products ||--o{ OrderItems : appears_in
    Categories ||--o{ Products : groups
    Orders ||--o{ Payments : receives
    Orders ||--o{ Shipments : generates
    Warehouses ||--o{ Shipments : dispatches
    Warehouses ||--o{ Inventory : holds
    Products ||--o{ Inventory : stocked_as
```

- The composite address reference prevents checkout with another customer's address. Address history is outside this exercise.
- Inventory has one row per warehouse and product. The stock update checks availability in the same statement that deducts units.
- The script totals payments and order lines independently. Joining both detail sets directly can multiply amounts.
- Explicit keys make later data generation repeatable. Negative keys are reserved for test rows. Only key and uniqueness indexes are created initially so we can measure the effect of secondary indexes later.
- The schema allows an order before its first item. The application must enforce a nonempty basket at checkout. This exercise excludes taxes, refunds and shipping fees.

## 2. Create the tables once

In SSMS open a new query connected to sqldb-ecommerce-dev-001. Verify the target with `SELECT DB_NAME(), @@TRANCOUNT;`. The second value should be zero. Run [13-create-shop.sql](../../scripts/13-create-shop.sql) as one batch. It commits ten empty tables and refuses to replace an existing shop schema. If the schema already exists, inspect it before proceeding.

## 3. Run a checkout and verify rollback

Run [14-validate-shop.sql](../../scripts/14-validate-shop.sql) in the same database. It checks metadata, creates a test order, deducts two units from ten, records payment and shipment, then raises the list price. It rolls back the transaction before returning PASS. The returned values reflect variables saved during checkout.

| Expected measurement | Value |
|---|---:|
| Tables / trusted foreign keys | 10 / 11 |
| Order total / payment | €25 / €25 |
| Stock during test | 8 |
| Open transactions after rollback | 0 |

Run script 14 again. Both runs should pass without key conflicts. If a batch is interrupted, close the dedicated test connection and discard any uncommitted changes before retrying. Do not remove the schema.

## 4. Record evidence

The SSMS run returned PASS with 10 tables, 11 trusted foreign keys, EUR 25.00 due and paid, 8 units during checkout and 0 open transactions.

![Checkout validation in SSMS](../../screenshots/09-checkout-pass.png)

*Figure 1. The €25 order matches the payment. The session ended with zero open transactions.*

[Lab 01](../../README.md)
