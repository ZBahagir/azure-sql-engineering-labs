-- Lab 01. Run as one batch before loading data.
IF DB_NAME() <> N'sqldb-ecommerce-dev-001' OR @@TRANCOUNT <> 0
    THROW 51000, 'Select the lab database and use a fresh session.', 1;
DECLARE @s int = SCHEMA_ID(N'shop');
DECLARE @tables int = (SELECT COUNT(*) FROM sys.tables WHERE schema_id=@s);
DECLARE @keys int = (SELECT COUNT(*) FROM sys.foreign_keys WHERE schema_id=@s
                      AND is_disabled=0 AND is_not_trusted=0);
SELECT @tables AS ShopTables, @keys AS TrustedForeignKeys;
IF @tables <> 10 OR @keys <> 11
    THROW 51002, 'Unexpected schema. Review script 13 before continuing.', 1;
SET XACT_ABORT ON;
BEGIN TRY
    BEGIN TRANSACTION;
    -- Negative IDs reserved for this lab fixture. All values are synthetic.
    INSERT INTO shop.Customers VALUES (-1,N'test@example.invalid',N'Lab customer');
    INSERT INTO shop.Addresses VALUES (-1,-1,N'Example 1',N'Amsterdam',N'0000XX');
    INSERT INTO shop.Categories VALUES (-1,N'Lab stationery');
    INSERT INTO shop.Products VALUES (-1,-1,'LAB-BOOK',N'Notebook',12.50);
    INSERT INTO shop.Warehouses VALUES (-1,'LAB-WH');
    INSERT INTO shop.Inventory VALUES (-1,-1,10);
    INSERT INTO shop.Orders VALUES (-1,-1,-1,'2026-12-13T10:00:00');
    INSERT INTO shop.OrderItems VALUES (-1,1,-1,2,12.50);
    UPDATE shop.Inventory SET OnHand=OnHand-2
    WHERE WarehouseID=-1 AND ProductID=-1 AND OnHand>=2;
    IF @@ROWCOUNT <> 1 THROW 51003, 'Stock reservation failed.', 1;
    INSERT INTO shop.Payments VALUES (-1,-1,25.00,'2026-12-13T10:01:00');
    INSERT INTO shop.Shipments VALUES (-1,-1,-1,'2026-12-13T11:00:00');
    -- Changing the catalog must preserve the amount already charged.
    UPDATE shop.Products SET ListPrice=15 WHERE ProductID=-1;
    DECLARE @due decimal(18,2)=(SELECT SUM(Quantity*UnitPrice) FROM shop.OrderItems WHERE OrderID=-1);
    DECLARE @paid decimal(18,2)=(SELECT SUM(Amount) FROM shop.Payments WHERE OrderID=-1);
    DECLARE @stock int=(SELECT OnHand FROM shop.Inventory WHERE WarehouseID=-1 AND ProductID=-1);
    IF ISNULL(@due,0)<>25 OR ISNULL(@paid,0)<>25 OR ISNULL(@stock,-1)<>8
        THROW 51004, 'Checkout totals or stock failed validation.', 1;
    ROLLBACK;
    IF EXISTS (SELECT 1 FROM shop.Orders WHERE OrderID=-1)
        THROW 51005, 'Unexpected test order after rollback.', 1;
    SELECT @due AS OrderEUR, @paid AS PaidEUR, @stock AS StockDuringTest,
           @@TRANCOUNT AS OpenTransactions, 'PASS' AS Result;
END TRY
BEGIN CATCH
    IF XACT_STATE() <> 0 ROLLBACK;
    THROW;
END CATCH;
