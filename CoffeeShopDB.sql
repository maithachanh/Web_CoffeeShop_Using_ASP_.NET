USE master
GO

IF DB_ID('CoffeeShopDB') IS NULL
BEGIN
    CREATE DATABASE CoffeeShopDB
END
GO

USE CoffeeShopDB
GO

/*=====================================================
1. ROLE
=====================================================*/
IF NOT EXISTS (SELECT 1 FROM sys.tables WHERE name = N'Role')
BEGIN
    CREATE TABLE Role
    (
        RoleID   INT IDENTITY(1,1) PRIMARY KEY,
        RoleName NVARCHAR(50) NOT NULL
    );
END
GO

INSERT INTO Role(RoleName)
SELECT Src.RoleName
FROM (
    SELECT N'Admin' AS RoleName UNION ALL 
    SELECT N'User'
) Src
WHERE NOT EXISTS (SELECT 1 FROM Role WHERE Role.RoleName = Src.RoleName);
GO

/*=====================================================
2. ACCOUNT
=====================================================*/
IF NOT EXISTS (SELECT 1 FROM sys.tables WHERE name = N'Account')
BEGIN
    CREATE TABLE Account
    (
        AccountID   INT IDENTITY(1,1) PRIMARY KEY,
        Username    VARCHAR(50) UNIQUE NOT NULL,
        PasswordHash VARCHAR(255) NOT NULL,
        RoleID      INT NOT NULL,
        IsActive    BIT DEFAULT 1,

        FOREIGN KEY (RoleID) REFERENCES Role(RoleID)
    );
END
GO

/* =======================
   Stored procedures for Account
   ======================= */

/* Drop existing procedures if they exist */
IF OBJECT_ID(N'sp_UpdateUsername', N'P') IS NOT NULL DROP PROCEDURE sp_UpdateUsername;
GO
CREATE PROCEDURE sp_UpdateUsername
(
    @AccountID   INT,
    @NewUsername VARCHAR(50)
)
AS
BEGIN
    IF EXISTS (SELECT 1 FROM Account WHERE Username = @NewUsername AND AccountID <> @AccountID)
    BEGIN
        RAISERROR('Username already exists.',16,1);
        RETURN;
    END

    UPDATE Account
    SET Username = @NewUsername
    WHERE AccountID = @AccountID;
END
GO

IF OBJECT_ID(N'sp_UpdatePassword', N'P') IS NOT NULL DROP PROCEDURE sp_UpdatePassword;
GO
CREATE PROCEDURE sp_UpdatePassword
(
    @AccountID   INT,
    @NewPassword VARCHAR(255)
)
AS
BEGIN
    UPDATE Account
    SET PasswordHash = @NewPassword
    WHERE AccountID = @AccountID;
END
GO

/*=====================================================
3. CUSTOMER
=====================================================*/
IF NOT EXISTS (SELECT 1 FROM sys.tables WHERE name = N'Customer')
BEGIN
    CREATE TABLE Customer
    (
        CustomerID INT IDENTITY(1,1) PRIMARY KEY,
        FullName   NVARCHAR(100),
        Email      VARCHAR(100),
        Phone      VARCHAR(20),
        Address    NVARCHAR(255),
        AccountID  INT UNIQUE,

        FOREIGN KEY (AccountID) REFERENCES Account(AccountID)
    );
END
GO

/* Stored procedures for Customer */
IF OBJECT_ID(N'sp_AddCustomer', N'P') IS NOT NULL DROP PROCEDURE sp_AddCustomer;
GO
CREATE PROCEDURE sp_AddCustomer
(
    @FullName NVARCHAR(100),
    @Email    VARCHAR(100),
    @Phone    VARCHAR(20),
    @Address  NVARCHAR(255),
    @AccountID INT
)
AS
BEGIN
    INSERT INTO Customer (FullName, Email, Phone, Address, AccountID)
    VALUES (@FullName, @Email, @Phone, @Address, @AccountID);
END
GO

IF OBJECT_ID(N'sp_UpdateCustomer', N'P') IS NOT NULL DROP PROCEDURE sp_UpdateCustomer;
GO
CREATE PROCEDURE sp_UpdateCustomer
(
    @CustomerID INT,
    @FullName   NVARCHAR(100),
    @Email      VARCHAR(100),
    @Phone      VARCHAR(20),
    @Address    NVARCHAR(255)
)
AS
BEGIN
    UPDATE Customer
    SET FullName = @FullName,
        Email    = @Email,
        Phone    = @Phone,
        Address  = @Address
    WHERE CustomerID = @CustomerID;
END
GO

/*=====================================================
4. CATEGORY
=====================================================*/
IF NOT EXISTS (SELECT 1 FROM sys.tables WHERE name = N'Category')
BEGIN
    CREATE TABLE Category
    (
        CategoryID   INT IDENTITY(1,1) PRIMARY KEY,
        CategoryName NVARCHAR(100)
    );
END
GO

INSERT INTO Category(CategoryName)
SELECT Src.CategoryName
FROM (
    SELECT N'Cà Phê' AS CategoryName UNION ALL 
    SELECT N'Matcha Uji' UNION ALL 
    SELECT N'Cacao - Khoai Môn' UNION ALL 
    SELECT N'Trà Sữa - Trà Trái Cây' UNION ALL 
    SELECT N'Topping'
) Src
WHERE NOT EXISTS (SELECT 1 FROM Category WHERE Category.CategoryName = Src.CategoryName);
GO

/*=====================================================
5. PRODUCT
=====================================================*/
IF NOT EXISTS (SELECT 1 FROM sys.tables WHERE name = N'Product')
BEGIN
    CREATE TABLE Product
    (
        ProductID   INT IDENTITY(1,1) PRIMARY KEY,
        ProductName NVARCHAR(200),
        ImageURL    NVARCHAR(255),
        CategoryID  INT,
        IsAvailable BIT DEFAULT 1,

        FOREIGN KEY (CategoryID) REFERENCES Category(CategoryID)
    );
END
GO

/* Stored procedures for Product */
IF OBJECT_ID(N'sp_AddProduct', N'P') IS NOT NULL DROP PROCEDURE sp_AddProduct;
GO
CREATE PROCEDURE sp_AddProduct
(
    @ProductName NVARCHAR(200),
    @ImageURL    NVARCHAR(255),
    @CategoryID  INT
)
AS
BEGIN
    INSERT INTO Product (ProductName, ImageURL, CategoryID, IsAvailable)
    VALUES (@ProductName, @ImageURL, @CategoryID, 1);
END
GO

IF OBJECT_ID(N'sp_DeleteProduct', N'P') IS NOT NULL DROP PROCEDURE sp_DeleteProduct;
GO
CREATE PROCEDURE sp_DeleteProduct
(
    @ProductID INT
)
AS
BEGIN
    UPDATE Product
    SET IsAvailable = 0
    WHERE ProductID = @ProductID;
END
GO

/*=====================================================
6. PRODUCT SIZE
=====================================================*/
IF NOT EXISTS (SELECT 1 FROM sys.tables WHERE name = N'ProductSize')
BEGIN
    CREATE TABLE ProductSize
    (
        ProductSizeID INT IDENTITY(1,1) PRIMARY KEY,
        ProductID     INT,
        SizeName      VARCHAR(20),
        Price         DECIMAL(18,2),

        FOREIGN KEY (ProductID) REFERENCES Product(ProductID)
    );
END
GO

/*=====================================================
7. TOPPING
=====================================================*/
IF NOT EXISTS (SELECT 1 FROM sys.tables WHERE name = N'Topping')
BEGIN
    CREATE TABLE Topping
    (
        ToppingID   INT IDENTITY(1,1) PRIMARY KEY,
        ToppingName NVARCHAR(100),
        Price       DECIMAL(18,2)
    );
END
GO

/*=====================================================
8. PRODUCT TOPPING
=====================================================*/
IF NOT EXISTS (SELECT 1 FROM sys.tables WHERE name = N'ProductTopping')
BEGIN
    CREATE TABLE ProductTopping
    (
        ProductID INT,
        ToppingID INT,

        PRIMARY KEY (ProductID, ToppingID),

        FOREIGN KEY (ProductID) REFERENCES Product(ProductID),
        FOREIGN KEY (ToppingID) REFERENCES Topping(ToppingID)
    );
END
GO

/*=====================================================
9. CART
=====================================================*/
IF NOT EXISTS (SELECT 1 FROM sys.tables WHERE name = N'Cart')
BEGIN
    CREATE TABLE Cart
    (
        CartID     INT IDENTITY(1,1) PRIMARY KEY,
        CustomerID INT UNIQUE,

        FOREIGN KEY (CustomerID) REFERENCES Customer(CustomerID)
    );
END
GO

/*=====================================================
10. CART ITEM
=====================================================*/
IF NOT EXISTS (SELECT 1 FROM sys.tables WHERE name = N'CartItem')
BEGIN
    CREATE TABLE CartItem
    (
        CartItemID   INT IDENTITY(1,1) PRIMARY KEY,
        CartID       INT,
        ProductSizeID INT,
        Quantity     INT,

        FOREIGN KEY (CartID)         REFERENCES Cart(CartID),
        FOREIGN KEY (ProductSizeID) REFERENCES ProductSize(ProductSizeID)
    );
END
GO

/*=====================================================
11. VOUCHER
=====================================================*/
IF NOT EXISTS (SELECT 1 FROM sys.tables WHERE name = N'Voucher')
BEGIN
    CREATE TABLE Voucher
    (
        VoucherID       INT IDENTITY(1,1) PRIMARY KEY,
        VoucherCode     VARCHAR(50) UNIQUE,
        DiscountPercent INT,
        StartDate       DATE,
        EndDate         DATE,
        IsActive        BIT DEFAULT 1
    );
END
GO

/*=====================================================
12. ORDER HEADER
=====================================================*/
IF NOT EXISTS (SELECT 1 FROM sys.tables WHERE name = N'OrderHeader')
BEGIN
    CREATE TABLE OrderHeader
    (
        OrderID    INT IDENTITY(1,1) PRIMARY KEY,
        CustomerID INT,
        VoucherID  INT NULL,

        OrderDate   DATETIME DEFAULT GETDATE(),
        TotalAmount DECIMAL(18,2),
        Status      NVARCHAR(50),

        FOREIGN KEY (CustomerID) REFERENCES Customer(CustomerID),
        FOREIGN KEY (VoucherID)  REFERENCES Voucher(VoucherID)
    );
END
GO

/*=====================================================
13. ORDER DETAIL
=====================================================*/
IF NOT EXISTS (SELECT 1 FROM sys.tables WHERE name = N'OrderDetail')
BEGIN
    CREATE TABLE OrderDetail
    (
        OrderDetailID INT IDENTITY(1,1) PRIMARY KEY,
        OrderID       INT,
        ProductSizeID INT,
        Quantity      INT,
        UnitPrice     DECIMAL(18,2),

        FOREIGN KEY (OrderID)       REFERENCES OrderHeader(OrderID),
        FOREIGN KEY (ProductSizeID) REFERENCES ProductSize(ProductSizeID)
    );
END
GO

/*=====================================================
14. PAYMENT
=====================================================*/
IF NOT EXISTS (SELECT 1 FROM sys.tables WHERE name = N'Payment')
BEGIN
    CREATE TABLE Payment
    (
        PaymentID      INT IDENTITY(1,1) PRIMARY KEY,
        OrderID        INT,
        PaymentMethod  NVARCHAR(50),
        PaymentDate    DATETIME,
        Amount         DECIMAL(18,2),

        FOREIGN KEY (OrderID) REFERENCES OrderHeader(OrderID)
    );
END
GO

/*=====================================================
15. REVIEW
=====================================================*/
IF NOT EXISTS (SELECT 1 FROM sys.tables WHERE name = N'Review')
BEGIN
    CREATE TABLE Review
    (
        ReviewID   INT IDENTITY(1,1) PRIMARY KEY,
        CustomerID INT,
        ProductID  INT,
        Rating     INT CHECK (Rating BETWEEN 1 AND 5),
        Comment    NVARCHAR(500),
        ReviewDate DATETIME DEFAULT GETDATE(),

        FOREIGN KEY (CustomerID) REFERENCES Customer(CustomerID),
        FOREIGN KEY (ProductID)  REFERENCES Product(ProductID)
    );
END
GO

/*=====================================================
TÀI KHOẢN (seed data)
=====================================================*/
INSERT INTO Account(Username, PasswordHash, RoleID, IsActive)
SELECT Src.Username, Src.PasswordHash, Src.RoleID, Src.IsActive
FROM (
    SELECT 'admin' AS Username, '123456' AS PasswordHash, 1 AS RoleID, 1 AS IsActive UNION ALL
    SELECT 'user01', '123456', 2, 1 UNION ALL
    SELECT 'user02', '123456', 2, 1
) Src
WHERE NOT EXISTS (SELECT 1 FROM Account WHERE Account.Username = Src.Username);
GO

/*=====================================================
KHÁCH HÀNG (seed data)
=====================================================*/
INSERT INTO Customer(FullName, Email, Phone, Address, AccountID)
SELECT Src.FullName, Src.Email, Src.Phone, Src.Address, Src.AccountID
FROM (
    SELECT N'Nguyễn Văn A' AS FullName, 'nguyenvana@gmail.com' AS Email, '0901111111' AS Phone, N'TP Hồ Chí Minh' AS Address, 2 AS AccountID UNION ALL
    SELECT N'Trần Thị B', 'tranthib@gmail.com', '0902222222', N'Bình Dương', 3
) Src
WHERE NOT EXISTS (SELECT 1 FROM Customer WHERE Customer.AccountID = Src.AccountID);
GO

/*=====================================================
VOUCHER (seed data)
=====================================================*/
INSERT INTO Voucher(VoucherCode, DiscountPercent, StartDate, EndDate, IsActive)
SELECT Src.VoucherCode, Src.DiscountPercent, Src.StartDate, Src.EndDate, Src.IsActive
FROM (
    SELECT 'WELCOME10' AS VoucherCode, 10 AS DiscountPercent, '2026-01-01' AS StartDate, '2026-12-31' AS EndDate, 1 AS IsActive UNION ALL
    SELECT 'SALE20', 20, '2026-01-01', '2026-12-31', 1 UNION ALL
    SELECT 'VIP30', 30, '2026-01-01', '2026-12-31', 1
) Src
WHERE NOT EXISTS (SELECT 1 FROM Voucher WHERE Voucher.VoucherCode = Src.VoucherCode);
GO

/*=====================================================
30 SẢN PHẨM (seed data)
=====================================================*/
INSERT INTO Product(ProductName,ImageURL,CategoryID)
SELECT Src.ProductName, Src.ImageURL, Src.CategoryID
FROM (
    SELECT N'Cà Phê Đen Đá' AS ProductName, 'Id 1.png' AS ImageURL, 1 AS CategoryID UNION ALL
    SELECT N'Cà Phê Sữa Đá','Id 2.png',1 UNION ALL
    SELECT N'Cà Phê Kem Muối','Id 3.png',1 UNION ALL
    SELECT N'Cà Phê Bạc Xỉu','Id 4.png',1 UNION ALL
    SELECT N'Cà Phê Sữa Tươi Thạch Sương Sáo','Id 5.png',1 UNION ALL
    SELECT N'Matcha Latte','Id 6.png',2 UNION ALL
    SELECT N'Matcha Latte Kem Muối','Id 7.png',2 UNION ALL
    SELECT N'Matcha Dâu Tây','Id 8.png',2 UNION ALL
    SELECT N'Matcha Dâu Tằm','Id 9.png',2 UNION ALL
    SELECT N'Matcha Xoài','Id 10.png',2 UNION ALL
    SELECT N'Matcha Đào','Id 11.png',2 UNION ALL
    SELECT N'Cacao Latte','Id 12.png',3 UNION ALL
    SELECT N'Cacao Latte Kem Muối','Id 13.png',3 UNION ALL
    SELECT N'Cacao Latte Bạc Hà','Id 14.png',3 UNION ALL
    SELECT N'Khoai Môn Latte','Id 15.png',3 UNION ALL
    SELECT N'Khoai Môn Latte Kem Muối','Id 16.png',3 UNION ALL
    SELECT N'Khoai Môn Matcha','Id 17.png',3 UNION ALL
    SELECT N'Trà Sữa Truyền Thống Thạch Sương Sáo','Id 18.png',4 UNION ALL
    SELECT N'Trà Sữa Kem Muối','Id 19.png',4 UNION ALL
    SELECT N'Trà Sữa Vải','Id 20.png',4 UNION ALL
    SELECT N'Trà Sữa Cà Phê','Id 21.png',4 UNION ALL
    SELECT N'Trà Sữa Thái Đỏ Thạch Sương Sáo','Id 22.png',4 UNION ALL
    SELECT N'Hồng Trà Trân Châu Kem Muối','Id 23.png',4 UNION ALL
    SELECT N'Hồng Trà Tắc Mật Ong','Id 24.png',4 UNION ALL
    SELECT N'Hồng Trà Trân Châu','Id 25.png',4 UNION ALL
    SELECT N'Lục Trà Vải Tía Tô','Id 26.png',4 UNION ALL
    SELECT N'Lục Trà Dâu Tằm','Id 27.png',4 UNION ALL
    SELECT N'Trà Tắc Thái Đỏ','Id 28.png',4 UNION ALL
    SELECT N'Trà Đào Cam Sả','Id 29.png',4 UNION ALL
    SELECT N'Trà Xoài Macchiato','Id 30.png',4 UNION ALL
    SELECT N'Thạch Sương Sáo','Id 31.png',5 UNION ALL
    SELECT N'Thạch Caramel','Id 32.png',5 UNION ALL
    SELECT N'Thạch Matcha','Id 33.png',5 UNION ALL
    SELECT N'Bánh Flan','Id 34.png',5 UNION ALL
    SELECT N'Trân Châu Đen','Id 35.png',5 UNION ALL
    SELECT N'Trân Châu Trắng','Id 36.png',5 UNION ALL
    SELECT N'Kem Muối','Id 37.png',5
) Src
WHERE NOT EXISTS (SELECT 1 FROM Product WHERE Product.ProductName = Src.ProductName);
GO

/*=====================================================
PRODUCTSIZE (seed data) - Tự tra cứu ProductID theo tên để tránh lỗi FK khi IDENTITY bị thay đổi
=====================================================*/
INSERT INTO ProductSize(ProductID,SizeName,Price)
SELECT p.ProductID, Src.SizeName, Src.Price
FROM (
    SELECT N'Cà Phê Đen Đá'                        AS ProductName, '360ml' AS SizeName, 15000 AS Price UNION ALL
    SELECT N'Cà Phê Đen Đá',                                        '500ml',             18000           UNION ALL
    SELECT N'Cà Phê Đen Đá',                                        '700ml',             22000           UNION ALL
    SELECT N'Cà Phê Sữa Đá',                                        '360ml',             18000           UNION ALL
    SELECT N'Cà Phê Sữa Đá',                                        '500ml',             22000           UNION ALL
    SELECT N'Cà Phê Sữa Đá',                                        '700ml',             27000           UNION ALL
    SELECT N'Cà Phê Kem Muối',                                       '360ml',             25000           UNION ALL
    SELECT N'Cà Phê Kem Muối',                                       '500ml',             29000           UNION ALL
    SELECT N'Cà Phê Kem Muối',                                       '700ml',             34000           UNION ALL
    SELECT N'Cà Phê Bạc Xỉu',                                       '360ml',             20000           UNION ALL
    SELECT N'Cà Phê Bạc Xỉu',                                       '500ml',             24000           UNION ALL
    SELECT N'Cà Phê Bạc Xỉu',                                       '700ml',             29000           UNION ALL
    SELECT N'Cà Phê Sữa Tươi Thạch Sương Sáo',                     '360ml',             22000           UNION ALL
    SELECT N'Cà Phê Sữa Tươi Thạch Sương Sáo',                     '500ml',             26000           UNION ALL
    SELECT N'Cà Phê Sữa Tươi Thạch Sương Sáo',                     '700ml',             31000           UNION ALL
    SELECT N'Matcha Latte',                                          '500ml',             29000           UNION ALL
    SELECT N'Matcha Latte',                                          '700ml',             34000           UNION ALL
    SELECT N'Matcha Latte Kem Muối',                                 '500ml',             32000           UNION ALL
    SELECT N'Matcha Latte Kem Muối',                                 '700ml',             37000           UNION ALL
    SELECT N'Matcha Dâu Tây',                                        '500ml',             35000           UNION ALL
    SELECT N'Matcha Dâu Tây',                                        '700ml',             40000           UNION ALL
    SELECT N'Matcha Dâu Tằm',                                        '500ml',             35000           UNION ALL
    SELECT N'Matcha Dâu Tằm',                                        '700ml',             40000           UNION ALL
    SELECT N'Matcha Xoài',                                           '500ml',             35000           UNION ALL
    SELECT N'Matcha Xoài',                                           '700ml',             40000           UNION ALL
    SELECT N'Matcha Đào',                                            '500ml',             35000           UNION ALL
    SELECT N'Matcha Đào',                                            '700ml',             40000           UNION ALL
    SELECT N'Cacao Latte',                                           '500ml',             28000           UNION ALL
    SELECT N'Cacao Latte',                                           '700ml',             33000           UNION ALL
    SELECT N'Cacao Latte Kem Muối',                                  '500ml',             32000           UNION ALL
    SELECT N'Cacao Latte Kem Muối',                                  '700ml',             37000           UNION ALL
    SELECT N'Cacao Latte Bạc Hà',                                    '500ml',             30000           UNION ALL
    SELECT N'Cacao Latte Bạc Hà',                                    '700ml',             35000           UNION ALL
    SELECT N'Khoai Môn Latte',                                       '500ml',             28000           UNION ALL
    SELECT N'Khoai Môn Latte',                                       '700ml',             33000           UNION ALL
    SELECT N'Khoai Môn Latte Kem Muối',                              '500ml',             32000           UNION ALL
    SELECT N'Khoai Môn Latte Kem Muối',                              '700ml',             37000           UNION ALL
    SELECT N'Khoai Môn Matcha',                                      '500ml',             32000           UNION ALL
    SELECT N'Khoai Môn Matcha',                                      '700ml',             37000           UNION ALL
    SELECT N'Trà Sữa Truyền Thống Thạch Sương Sáo',                 '500ml',             25000           UNION ALL
    SELECT N'Trà Sữa Truyền Thống Thạch Sương Sáo',                 '700ml',             30000           UNION ALL
    SELECT N'Trà Sữa Kem Muối',                                      '500ml',             29000           UNION ALL
    SELECT N'Trà Sữa Kem Muối',                                      '700ml',             34000           UNION ALL
    SELECT N'Trà Sữa Vải',                                           '500ml',             29000           UNION ALL
    SELECT N'Trà Sữa Vải',                                           '700ml',             34000           UNION ALL
    SELECT N'Trà Sữa Cà Phê',                                        '500ml',             27000           UNION ALL
    SELECT N'Trà Sữa Cà Phê',                                        '700ml',             32000           UNION ALL
    SELECT N'Trà Sữa Thái Đỏ Thạch Sương Sáo',                      '500ml',             25000           UNION ALL
    SELECT N'Trà Sữa Thái Đỏ Thạch Sương Sáo',                      '700ml',             30000           UNION ALL
    SELECT N'Hồng Trà Trân Châu Kem Muối',                           '500ml',             29000           UNION ALL
    SELECT N'Hồng Trà Trân Châu Kem Muối',                           '700ml',             34000           UNION ALL
    SELECT N'Hồng Trà Tắc Mật Ong',                                  '500ml',             22000           UNION ALL
    SELECT N'Hồng Trà Tắc Mật Ong',                                  '700ml',             27000           UNION ALL
    SELECT N'Hồng Trà Trân Châu',                                    '500ml',             25000           UNION ALL
    SELECT N'Hồng Trà Trân Châu',                                    '700ml',             30000           UNION ALL
    SELECT N'Lục Trà Vải Tía Tô',                                    '500ml',             29000           UNION ALL
    SELECT N'Lục Trà Vải Tía Tô',                                    '700ml',             34000           UNION ALL
    SELECT N'Lục Trà Dâu Tằm',                                       '500ml',             29000           UNION ALL
    SELECT N'Lục Trà Dâu Tằm',                                       '700ml',             34000           UNION ALL
    SELECT N'Trà Tắc Thái Đỏ',                                       '500ml',             22000           UNION ALL
    SELECT N'Trà Tắc Thái Đỏ',                                       '700ml',             27000           UNION ALL
    SELECT N'Trà Đào Cam Sả',                                        '500ml',             29000           UNION ALL
    SELECT N'Trà Đào Cam Sả',                                        '700ml',             34000           UNION ALL
    SELECT N'Trà Xoài Macchiato',                                    '500ml',             32000           UNION ALL
    SELECT N'Trà Xoài Macchiato',                                    '700ml',             37000           UNION ALL
    SELECT N'Thạch Sương Sáo',                                       N'Phần',              5000           UNION ALL
    SELECT N'Thạch Caramel',                                         N'Phần',              5000           UNION ALL
    SELECT N'Thạch Matcha',                                          N'Phần',              5000           UNION ALL
    SELECT N'Bánh Flan',                                             N'Phần',              5000           UNION ALL
    SELECT N'Trân Châu Đen',                                         N'Phần',              5000           UNION ALL
    SELECT N'Trân Châu Trắng',                                       N'Phần',              5000           UNION ALL
    SELECT N'Kem Muối',                                              N'Phần',              5000
) Src
INNER JOIN Product p ON p.ProductName = Src.ProductName
WHERE NOT EXISTS (
    SELECT 1 FROM ProductSize
    WHERE ProductSize.ProductID = p.ProductID AND ProductSize.SizeName = Src.SizeName
);
GO

/*=====================================================
REVIEW (seed data)
=====================================================*/
INSERT INTO Review(CustomerID,ProductID,Rating,Comment)
SELECT Src.CustomerID, Src.ProductID, Src.Rating, Src.Comment
FROM (
    SELECT 1 AS CustomerID, 1 AS ProductID, 5 AS Rating, N'Rất ngon' AS Comment UNION ALL
    SELECT 1,6,5,N'Matcha đậm vị' UNION ALL
    SELECT 2,18,4,N'Giá hợp lý'
) Src
WHERE NOT EXISTS (
    SELECT 1 FROM Review 
    WHERE Review.CustomerID = Src.CustomerID 
      AND Review.ProductID = Src.ProductID 
      AND Review.Comment = Src.Comment
);
GO

/*=====================================================
ĐƠN HÀNG & THANH TOÁN (seed data)
=====================================================*/
INSERT INTO OrderHeader(CustomerID,VoucherID,OrderDate,TotalAmount,Status)
SELECT Src.CustomerID, Src.VoucherID, Src.OrderDate, Src.TotalAmount, Src.Status
FROM (
    SELECT 1 AS CustomerID, 1 AS VoucherID, '2026-06-25 10:30:00' AS OrderDate, 50000 AS TotalAmount, 'Da thanh toan' AS Status UNION ALL
    SELECT 2,NULL,'2026-06-25 15:45:00',84000,'Da thanh toan' UNION ALL
    SELECT 1,NULL,'2026-06-24 09:15:00',68000,'Da thanh toan' UNION ALL
    SELECT 2,2,'2026-06-23 14:20:00',120000,'Da thanh toan' UNION ALL
    SELECT 1,NULL,'2026-06-22 17:00:00',45000,'Da thanh toan' UNION ALL
    SELECT 2,NULL,'2026-06-21 11:10:00',58000,'Da thanh toan' UNION ALL
    SELECT 1,3,'2026-06-20 16:30:00',150000,'Da thanh toan' UNION ALL
    SELECT 2,NULL,'2026-06-19 13:00:00',70000,'Da thanh toan' UNION ALL
    SELECT 1,NULL,'2026-06-25 18:00:00',64000,'Moi'
) Src
WHERE NOT EXISTS (
    SELECT 1 FROM OrderHeader 
    WHERE OrderHeader.CustomerID = Src.CustomerID 
      AND OrderHeader.OrderDate = Src.OrderDate
);
GO

-- Fix existing rows that were inserted with corrupted encoding
-- (e.g. 'Đã thanh toán' saved as garbage bytes due to file encoding mismatch)
UPDATE OrderHeader SET Status = 'Da thanh toan'
WHERE Status NOT IN ('Da thanh toan', 'Da van chuyen', 'Da huy', 'Moi')
  AND (Status LIKE '%thanh to%' OR Status LIKE '%a thanh%');
GO

UPDATE OrderHeader SET Status = 'Da van chuyen'
WHERE Status NOT IN ('Da thanh toan', 'Da van chuyen', 'Da huy', 'Moi')
  AND (Status LIKE '%v_n chuy%' OR Status LIKE '%van chuy%');
GO

UPDATE OrderHeader SET Status = 'Moi'
WHERE Status NOT IN ('Da thanh toan', 'Da van chuyen', 'Da huy', 'Moi')
  AND (Status LIKE 'M%i' OR Status = N'Mới' OR Status = 'M?i');
GO

INSERT INTO Payment(OrderID,PaymentMethod,PaymentDate,Amount)
SELECT Src.OrderID, Src.PaymentMethod, Src.PaymentDate, Src.Amount
FROM (
    SELECT 1 AS OrderID, N'MoMo' AS PaymentMethod, '2026-06-25 10:31:00' AS PaymentDate, 50000 AS Amount UNION ALL
    SELECT 2,N'Tiền mặt','2026-06-25 15:45:00',84000 UNION ALL
    SELECT 3,N'Chuyển khoản','2026-06-24 09:16:00',68000 UNION ALL
    SELECT 4,N'MoMo','2026-06-23 14:21:00',120000 UNION ALL
    SELECT 5,N'Tiền mặt','2026-06-22 17:00:00',45000 UNION ALL
    SELECT 6,N'MoMo','2026-06-21 11:12:00',58000 UNION ALL
    SELECT 7,N'Tiền mặt','2026-06-20 16:30:00',150000 UNION ALL
    SELECT 8,N'Chuyển khoản','2026-06-19 13:01:00',70000
) Src
WHERE NOT EXISTS (
    SELECT 1 FROM Payment 
    WHERE Payment.OrderID = Src.OrderID
);
GO