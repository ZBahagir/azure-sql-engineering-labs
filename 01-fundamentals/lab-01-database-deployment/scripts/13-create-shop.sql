-- Lab 01. Run the entire batch in a fresh SSMS window. Creates permanent objects once.
IF DB_NAME() <> N'sqldb-ecommerce-dev-001' OR @@TRANCOUNT <> 0
    THROW 51000, 'Select the lab database and use a session without an open transaction.', 1;
IF SCHEMA_ID(N'shop') IS NOT NULL
    THROW 51001, 'shop already exists. Inspect it and run script 14 instead.', 1;
SET XACT_ABORT ON;
BEGIN TRY
    BEGIN TRANSACTION;
    EXEC(N'CREATE SCHEMA shop AUTHORIZATION dbo;');

    CREATE TABLE shop.Customers (
        CustomerID int PRIMARY KEY,
        Email nvarchar(254) NOT NULL UNIQUE,
        CustomerName nvarchar(120) NOT NULL
    );
    CREATE TABLE shop.Addresses (
        AddressID int PRIMARY KEY,
        CustomerID int NOT NULL REFERENCES shop.Customers(CustomerID),
        Street nvarchar(150) NOT NULL,
        City nvarchar(80) NOT NULL,
        Postcode nvarchar(16) NOT NULL,
        UNIQUE (CustomerID, AddressID)
    );
    CREATE TABLE shop.Categories (
        CategoryID int PRIMARY KEY,
        CategoryName nvarchar(80) NOT NULL UNIQUE
    );
    CREATE TABLE shop.Products (
        ProductID int PRIMARY KEY,
        CategoryID int NOT NULL REFERENCES shop.Categories(CategoryID),
        SKU varchar(40) NOT NULL UNIQUE,
        ProductName nvarchar(120) NOT NULL,
        ListPrice decimal(12,2) NOT NULL CHECK (ListPrice >= 0)
    );
    CREATE TABLE shop.Warehouses (
        WarehouseID int PRIMARY KEY,
        WarehouseCode varchar(16) NOT NULL UNIQUE
    );
    CREATE TABLE shop.Inventory (
        WarehouseID int NOT NULL REFERENCES shop.Warehouses(WarehouseID),
        ProductID int NOT NULL REFERENCES shop.Products(ProductID),
        OnHand int NOT NULL CHECK (OnHand >= 0),
        PRIMARY KEY (WarehouseID, ProductID)
    );
    CREATE TABLE shop.Orders (
        OrderID bigint PRIMARY KEY,
        CustomerID int NOT NULL REFERENCES shop.Customers(CustomerID),
        AddressID int NOT NULL,
        OrderedUtc datetime2(3) NOT NULL,
        FOREIGN KEY (CustomerID, AddressID) REFERENCES shop.Addresses(CustomerID, AddressID)
    );
    CREATE TABLE shop.OrderItems (
        OrderID bigint NOT NULL REFERENCES shop.Orders(OrderID),
        [LineNo] int NOT NULL CHECK ([LineNo] > 0),
        ProductID int NOT NULL REFERENCES shop.Products(ProductID),
        Quantity int NOT NULL CHECK (Quantity > 0),
        UnitPrice decimal(12,2) NOT NULL CHECK (UnitPrice >= 0),
        PRIMARY KEY (OrderID, [LineNo])
    );
    CREATE TABLE shop.Payments (
        PaymentID bigint PRIMARY KEY,
        OrderID bigint NOT NULL REFERENCES shop.Orders(OrderID),
        Amount decimal(12,2) NOT NULL CHECK (Amount > 0),
        PaidUtc datetime2(3) NOT NULL
    );
    CREATE TABLE shop.Shipments (
        ShipmentID bigint PRIMARY KEY,
        OrderID bigint NOT NULL REFERENCES shop.Orders(OrderID),
        WarehouseID int NOT NULL REFERENCES shop.Warehouses(WarehouseID),
        ShippedUtc datetime2(3) NOT NULL
    );
    COMMIT;
    PRINT 'Created shop schema and ten tables.';
END TRY
BEGIN CATCH
    IF XACT_STATE() <> 0 ROLLBACK;
    THROW;
END CATCH;
