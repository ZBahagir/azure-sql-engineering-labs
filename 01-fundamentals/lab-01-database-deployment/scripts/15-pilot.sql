-- Azure SQL Database, compatibility level 160+. Run the whole batch in a new session.
-- Keep @Persist = 0 for rehearsal. Use 1 only when ready to retain the sample.
DECLARE @Persist bit = 0;
IF DB_NAME() <> N'sqldb-ecommerce-dev-001' OR @@TRANCOUNT <> 0 OR (@@OPTIONS & 2) <> 0
    THROW 51100, 'Use the lab database, autocommit and a fresh session.', 1;
SET NOCOUNT ON;
SET XACT_ABORT ON;
DECLARE @Start datetime2(3)=SYSUTCDATETIME(), @Rows bigint, @Orders int, @Lines int,
        @Revenue decimal(18,2), @Bad int, @End datetime2(3);
BEGIN TRY
    BEGIN TRANSACTION;
    -- The lab must be empty. No deletes or truncation.
    IF EXISTS (SELECT 1 FROM shop.Customers) OR EXISTS (SELECT 1 FROM shop.Addresses)
       OR EXISTS (SELECT 1 FROM shop.Categories) OR EXISTS (SELECT 1 FROM shop.Products)
       OR EXISTS (SELECT 1 FROM shop.Warehouses) OR EXISTS (SELECT 1 FROM shop.Inventory)
       OR EXISTS (SELECT 1 FROM shop.Orders) OR EXISTS (SELECT 1 FROM shop.OrderItems)
       OR EXISTS (SELECT 1 FROM shop.Payments) OR EXISTS (SELECT 1 FROM shop.Shipments)
        THROW 51101, 'Pilot requires ten empty shop tables. Existing data retained.', 1;

    INSERT shop.Customers (CustomerID,Email,CustomerName)
    SELECT value, CONCAT('lab',value,'@example.invalid'), CONCAT('Customer ',value)
    FROM GENERATE_SERIES(1,500);
    INSERT shop.Addresses (AddressID,CustomerID,Street,City,Postcode)
    SELECT value, 1+(value-1)%500, CONCAT('Lab Street ',value), 'Amsterdam','0000XX'
    FROM GENERATE_SERIES(1,750);
    INSERT shop.Categories (CategoryID,CategoryName)
    SELECT value, CONCAT('Category ',value) FROM GENERATE_SERIES(1,50);
    INSERT shop.Products (ProductID,CategoryID,SKU,ProductName,ListPrice)
    SELECT value,1+(value-1)%50,CONCAT('SKU-',value),CONCAT('Product ',value),5.00+value*0.25
    FROM GENERATE_SERIES(1,100);
    INSERT shop.Warehouses (WarehouseID,WarehouseCode)
    SELECT value,CONCAT('WH-',value) FROM GENERATE_SERIES(1,10);
    -- Three warehouses per product. Inventory represents current stock.
    INSERT shop.Inventory (WarehouseID,ProductID,OnHand)
    SELECT 1+(ProductID-1+w.offset_id)%10, ProductID, 500
    FROM shop.Products CROSS JOIN (VALUES(0),(1),(2)) w(offset_id);
    INSERT shop.Orders (OrderID,CustomerID,AddressID,OrderedUtc)
    SELECT value,1+(value-1)%500,1+(value-1)%500,DATEADD(minute,value,CONVERT(datetime2,'20260101'))
    FROM GENERATE_SERIES(1,2000);
    INSERT shop.OrderItems (OrderID,LineNo,ProductID,Quantity,UnitPrice)
    SELECT o.OrderID,l.n,p.ProductID,l.n,p.ListPrice
    FROM shop.Orders o CROSS JOIN (VALUES(1),(2),(3)) l(n)
    JOIN shop.Products p ON p.ProductID=1+(o.OrderID-1+10*(l.n-1))%100;
    INSERT shop.Payments (PaymentID,OrderID,Amount,PaidUtc)
    SELECT o.OrderID,o.OrderID,SUM(i.Quantity*i.UnitPrice),DATEADD(minute,1,o.OrderedUtc)
    FROM shop.Orders o JOIN shop.OrderItems i ON i.OrderID=o.OrderID
    GROUP BY o.OrderID,o.OrderedUtc;
    INSERT shop.Shipments (ShipmentID,OrderID,WarehouseID,ShippedUtc)
    SELECT OrderID,OrderID,1+(OrderID-1)%10,DATEADD(hour,4,OrderedUtc)
    FROM shop.Orders WHERE OrderID<=1500;

    SELECT @Orders=COUNT(*) FROM shop.Orders;
    SELECT @Lines=COUNT(*) FROM shop.OrderItems;
    SELECT @Revenue=SUM(Amount) FROM shop.Payments;
    SELECT @Bad=COUNT(*) FROM shop.Orders o
    OUTER APPLY (SELECT SUM(Quantity*UnitPrice) due, COUNT(*) lines
                 FROM shop.OrderItems WHERE OrderID=o.OrderID) i
    OUTER APPLY (SELECT SUM(Amount) paid, COUNT(*) payments
                 FROM shop.Payments WHERE OrderID=o.OrderID) p
    WHERE i.lines<>3 OR p.payments<>1 OR i.due<>p.paid;
    SELECT @Rows=SUM(n) FROM (
        SELECT COUNT_BIG(*) n FROM shop.Customers UNION ALL SELECT COUNT_BIG(*) FROM shop.Addresses
        UNION ALL SELECT COUNT_BIG(*) FROM shop.Categories UNION ALL SELECT COUNT_BIG(*) FROM shop.Products
        UNION ALL SELECT COUNT_BIG(*) FROM shop.Warehouses UNION ALL SELECT COUNT_BIG(*) FROM shop.Inventory
        UNION ALL SELECT COUNT_BIG(*) FROM shop.Orders UNION ALL SELECT COUNT_BIG(*) FROM shop.OrderItems
        UNION ALL SELECT COUNT_BIG(*) FROM shop.Payments UNION ALL SELECT COUNT_BIG(*) FROM shop.Shipments
    ) counts;
    IF @Rows<>13210 OR @Orders<>2000 OR @Lines<>6000 OR @Bad<>0 OR @Revenue<>211500
        THROW 51102, 'Unexpected row counts or payment totals.', 1;
    IF @Persist=1 COMMIT TRANSACTION;
    ELSE ROLLBACK TRANSACTION;
    SET @End=SYSUTCDATETIME();
    SELECT @Start StartUTC,@End EndUTC,DATEDIFF_BIG(millisecond,@Start,@End) ElapsedMs,
           @Rows GeneratedRows,@Orders OrdersTested,@Lines LinesTested,@Bad BadOrders,
           @Revenue RevenueEUR,@@TRANCOUNT OpenTransactions,
           (SELECT COUNT(*) FROM shop.Orders) RetainedOrders,'PASS' Result;
END TRY
BEGIN CATCH
    IF XACT_STATE()<>0 ROLLBACK;
    THROW;
END CATCH;
