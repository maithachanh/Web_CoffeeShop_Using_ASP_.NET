using Microsoft.EntityFrameworkCore;
using FinalProjectWebDeveloper.Models;
using System;
using System.Linq;

namespace FinalProjectWebDeveloper.Models;

public static class DbInitializer
{
    public static void Seed(CoffeeShopDbContext context)
    {
        // Ensure database is created
        context.Database.EnsureCreated();

        // Check if database has already been seeded
        if (context.Roles.Any())
        {
            return; 
        }

        using var transaction = context.Database.BeginTransaction();
        try
        {
            // Seed Roles
            context.Database.ExecuteSqlRaw("SET IDENTITY_INSERT [Role] ON");
            context.Roles.AddRange(
                new Role { RoleID = 1, RoleName = "Admin" },
                new Role { RoleID = 2, RoleName = "User" }
            );
            context.SaveChanges();
            context.Database.ExecuteSqlRaw("SET IDENTITY_INSERT [Role] OFF");

            // Seed Accounts
            context.Database.ExecuteSqlRaw("SET IDENTITY_INSERT [Account] ON");
            context.Accounts.AddRange(
                new Account { AccountID = 1, Username = "admin", PasswordHash = "123456", RoleID = 1, IsActive = true },
                new Account { AccountID = 2, Username = "user01", PasswordHash = "123456", RoleID = 2, IsActive = true },
                new Account { AccountID = 3, Username = "user02", PasswordHash = "123456", RoleID = 2, IsActive = true }
            );
            context.SaveChanges();
            context.Database.ExecuteSqlRaw("SET IDENTITY_INSERT [Account] OFF");

            // Seed Customers
            context.Database.ExecuteSqlRaw("SET IDENTITY_INSERT [Customer] ON");
            context.Customers.AddRange(
                new Customer { CustomerID = 1, FullName = "Nguyễn Văn A", Email = "nguyenvana@gmail.com", Phone = "0901111111", Address = "TP Hồ Chí Minh", AccountID = 2 },
                new Customer { CustomerID = 2, FullName = "Trần Thị B", Email = "tranthib@gmail.com", Phone = "0902222222", Address = "Bình Dương", AccountID = 3 }
            );
            context.SaveChanges();
            context.Database.ExecuteSqlRaw("SET IDENTITY_INSERT [Customer] OFF");

            // Seed Categories
            context.Database.ExecuteSqlRaw("SET IDENTITY_INSERT [Category] ON");
            context.Categories.AddRange(
                new Category { CategoryID = 1, CategoryName = "Cà Phê" },
                new Category { CategoryID = 2, CategoryName = "Matcha Uji" },
                new Category { CategoryID = 3, CategoryName = "Cacao - Khoai Môn" },
                new Category { CategoryID = 4, CategoryName = "Trà Sữa - Trà Trái Cây" },
                new Category { CategoryID = 5, CategoryName = "Topping" }
            );
            context.SaveChanges();
            context.Database.ExecuteSqlRaw("SET IDENTITY_INSERT [Category] OFF");

            // Seed Products
            context.Database.ExecuteSqlRaw("SET IDENTITY_INSERT [Product] ON");
            context.Products.AddRange(
                new Product { ProductID = 1, ProductName = "Cà Phê Đen Đá", ImageURL = "Id 1.png", CategoryID = 1, IsAvailable = true },
                new Product { ProductID = 2, ProductName = "Cà Phê Sữa Đá", ImageURL = "Id 2.png", CategoryID = 1, IsAvailable = true },
                new Product { ProductID = 3, ProductName = "Cà Phê Kem Muối", ImageURL = "Id 3.png", CategoryID = 1, IsAvailable = true },
                new Product { ProductID = 4, ProductName = "Cà Phê Bạc Xỉu", ImageURL = "Id 4.png", CategoryID = 1, IsAvailable = true },
                new Product { ProductID = 5, ProductName = "Cà Phê Sữa Tươi Thạch Sương Sáo", ImageURL = "Id 5.png", CategoryID = 1, IsAvailable = true },
                new Product { ProductID = 6, ProductName = "Matcha Latte", ImageURL = "Id 6.png", CategoryID = 2, IsAvailable = true },
                new Product { ProductID = 7, ProductName = "Matcha Latte Kem Muối", ImageURL = "Id 7.png", CategoryID = 2, IsAvailable = true },
                new Product { ProductID = 8, ProductName = "Matcha Dâu Tây", ImageURL = "Id 8.png", CategoryID = 2, IsAvailable = true },
                new Product { ProductID = 9, ProductName = "Matcha Dâu Tằm", ImageURL = "Id 9.png", CategoryID = 2, IsAvailable = true },
                new Product { ProductID = 10, ProductName = "Matcha Xoài", ImageURL = "Id 10.png", CategoryID = 2, IsAvailable = true },
                new Product { ProductID = 11, ProductName = "Matcha Đào", ImageURL = "Id 11.png", CategoryID = 2, IsAvailable = true },
                new Product { ProductID = 12, ProductName = "Cacao Latte", ImageURL = "Id 12.png", CategoryID = 3, IsAvailable = true },
                new Product { ProductID = 13, ProductName = "Cacao Latte Kem Muối", ImageURL = "Id 13.png", CategoryID = 3, IsAvailable = true },
                new Product { ProductID = 14, ProductName = "Cacao Latte Bạc Hà", ImageURL = "Id 14.png", CategoryID = 3, IsAvailable = true },
                new Product { ProductID = 15, ProductName = "Khoai Môn Latte", ImageURL = "Id 15.png", CategoryID = 3, IsAvailable = true },
                new Product { ProductID = 16, ProductName = "Khoai Môn Latte Kem Muối", ImageURL = "Id 16.png", CategoryID = 3, IsAvailable = true },
                new Product { ProductID = 17, ProductName = "Khoai Môn Matcha", ImageURL = "Id 17.png", CategoryID = 3, IsAvailable = true },
                new Product { ProductID = 18, ProductName = "Trà Sữa Truyền Thống Thạch Sương Sáo", ImageURL = "Id 18.png", CategoryID = 4, IsAvailable = true },
                new Product { ProductID = 19, ProductName = "Trà Sữa Kem Muối", ImageURL = "Id 19.png", CategoryID = 4, IsAvailable = true },
                new Product { ProductID = 20, ProductName = "Trà Sữa Vải", ImageURL = "Id 20.png", CategoryID = 4, IsAvailable = true },
                new Product { ProductID = 21, ProductName = "Trà Sữa Cà Phê", ImageURL = "Id 21.png", CategoryID = 4, IsAvailable = true },
                new Product { ProductID = 22, ProductName = "Trà Sữa Thái Đỏ Thạch Sương Sáo", ImageURL = "Id 22.png", CategoryID = 4, IsAvailable = true },
                new Product { ProductID = 23, ProductName = "Hồng Trà Trân Châu Kem Muối", ImageURL = "Id 23.png", CategoryID = 4, IsAvailable = true },
                new Product { ProductID = 24, ProductName = "Hồng Trà Tắc Mật Ong", ImageURL = "Id 24.png", CategoryID = 4, IsAvailable = true },
                new Product { ProductID = 25, ProductName = "Hồng Trà Trân Châu", ImageURL = "Id 25.png", CategoryID = 4, IsAvailable = true },
                new Product { ProductID = 26, ProductName = "Lục Trà Vải Tía Tô", ImageURL = "Id 26.png", CategoryID = 4, IsAvailable = true },
                new Product { ProductID = 27, ProductName = "Lục Trà Dâu Tằm", ImageURL = "Id 27.png", CategoryID = 4, IsAvailable = true },
                new Product { ProductID = 28, ProductName = "Trà Tắc Thái Đỏ", ImageURL = "Id 28.png", CategoryID = 4, IsAvailable = true },
                new Product { ProductID = 29, ProductName = "Trà Đào Cam Sả", ImageURL = "Id 29.png", CategoryID = 4, IsAvailable = true },
                new Product { ProductID = 30, ProductName = "Trà Xoài Macchiato", ImageURL = "Id 30.png", CategoryID = 4, IsAvailable = true },
                new Product { ProductID = 31, ProductName = "Thạch Sương Sáo", ImageURL = "Id 31.png", CategoryID = 5, IsAvailable = true },
                new Product { ProductID = 32, ProductName = "Thạch Caramel", ImageURL = "Id 32.png", CategoryID = 5, IsAvailable = true },
                new Product { ProductID = 33, ProductName = "Thạch Matcha", ImageURL = "Id 33.png", CategoryID = 5, IsAvailable = true },
                new Product { ProductID = 34, ProductName = "Bánh Flan", ImageURL = "Id 34.png", CategoryID = 5, IsAvailable = true },
                new Product { ProductID = 35, ProductName = "Trân Châu Đen", ImageURL = "Id 35.png", CategoryID = 5, IsAvailable = true },
                new Product { ProductID = 36, ProductName = "Trân Châu Trắng", ImageURL = "Id 36.png", CategoryID = 5, IsAvailable = true },
                new Product { ProductID = 37, ProductName = "Kem Muối", ImageURL = "Id 37.png", CategoryID = 5, IsAvailable = true }
            );
            context.SaveChanges();
            context.Database.ExecuteSqlRaw("SET IDENTITY_INSERT [Product] OFF");

            // Seed ProductSizes
            context.Database.ExecuteSqlRaw("SET IDENTITY_INSERT [ProductSize] ON");
            context.ProductSizes.AddRange(
                new ProductSize { ProductSizeID = 1, ProductID = 1, SizeName = "360ml", Price = 15000 },
                new ProductSize { ProductSizeID = 2, ProductID = 1, SizeName = "500ml", Price = 18000 },
                new ProductSize { ProductSizeID = 3, ProductID = 1, SizeName = "700ml", Price = 22000 },
                new ProductSize { ProductSizeID = 4, ProductID = 2, SizeName = "360ml", Price = 18000 },
                new ProductSize { ProductSizeID = 5, ProductID = 2, SizeName = "500ml", Price = 22000 },
                new ProductSize { ProductSizeID = 6, ProductID = 2, SizeName = "700ml", Price = 27000 },
                new ProductSize { ProductSizeID = 7, ProductID = 3, SizeName = "360ml", Price = 25000 },
                new ProductSize { ProductSizeID = 8, ProductID = 3, SizeName = "500ml", Price = 29000 },
                new ProductSize { ProductSizeID = 9, ProductID = 3, SizeName = "700ml", Price = 34000 },
                new ProductSize { ProductSizeID = 10, ProductID = 4, SizeName = "360ml", Price = 20000 },
                new ProductSize { ProductSizeID = 11, ProductID = 4, SizeName = "500ml", Price = 24000 },
                new ProductSize { ProductSizeID = 12, ProductID = 4, SizeName = "700ml", Price = 29000 },
                new ProductSize { ProductSizeID = 13, ProductID = 5, SizeName = "360ml", Price = 22000 },
                new ProductSize { ProductSizeID = 14, ProductID = 5, SizeName = "500ml", Price = 26000 },
                new ProductSize { ProductSizeID = 15, ProductID = 5, SizeName = "700ml", Price = 31000 },
                new ProductSize { ProductSizeID = 16, ProductID = 6, SizeName = "500ml", Price = 29000 },
                new ProductSize { ProductSizeID = 17, ProductID = 6, SizeName = "700ml", Price = 34000 },
                new ProductSize { ProductSizeID = 18, ProductID = 7, SizeName = "500ml", Price = 32000 },
                new ProductSize { ProductSizeID = 19, ProductID = 7, SizeName = "700ml", Price = 37000 },
                new ProductSize { ProductSizeID = 20, ProductID = 8, SizeName = "500ml", Price = 35000 },
                new ProductSize { ProductSizeID = 21, ProductID = 8, SizeName = "700ml", Price = 40000 },
                new ProductSize { ProductSizeID = 22, ProductID = 9, SizeName = "500ml", Price = 35000 },
                new ProductSize { ProductSizeID = 23, ProductID = 9, SizeName = "700ml", Price = 40000 },
                new ProductSize { ProductSizeID = 24, ProductID = 10, SizeName = "500ml", Price = 35000 },
                new ProductSize { ProductSizeID = 25, ProductID = 10, SizeName = "700ml", Price = 40000 },
                new ProductSize { ProductSizeID = 26, ProductID = 11, SizeName = "500ml", Price = 35000 },
                new ProductSize { ProductSizeID = 27, ProductID = 11, SizeName = "700ml", Price = 40000 },
                new ProductSize { ProductSizeID = 28, ProductID = 12, SizeName = "500ml", Price = 28000 },
                new ProductSize { ProductSizeID = 29, ProductID = 12, SizeName = "700ml", Price = 33000 },
                new ProductSize { ProductSizeID = 30, ProductID = 13, SizeName = "500ml", Price = 32000 },
                new ProductSize { ProductSizeID = 31, ProductID = 13, SizeName = "700ml", Price = 37000 },
                new ProductSize { ProductSizeID = 32, ProductID = 14, SizeName = "500ml", Price = 30000 },
                new ProductSize { ProductSizeID = 33, ProductID = 14, SizeName = "700ml", Price = 35000 },
                new ProductSize { ProductSizeID = 34, ProductID = 15, SizeName = "500ml", Price = 28000 },
                new ProductSize { ProductSizeID = 35, ProductID = 15, SizeName = "700ml", Price = 33000 },
                new ProductSize { ProductSizeID = 36, ProductID = 16, SizeName = "500ml", Price = 32000 },
                new ProductSize { ProductSizeID = 37, ProductID = 16, SizeName = "700ml", Price = 37000 },
                new ProductSize { ProductSizeID = 38, ProductID = 17, SizeName = "500ml", Price = 32000 },
                new ProductSize { ProductSizeID = 39, ProductID = 17, SizeName = "700ml", Price = 37000 },
                new ProductSize { ProductSizeID = 40, ProductID = 18, SizeName = "500ml", Price = 25000 },
                new ProductSize { ProductSizeID = 41, ProductID = 18, SizeName = "700ml", Price = 30000 },
                new ProductSize { ProductSizeID = 42, ProductID = 19, SizeName = "500ml", Price = 29000 },
                new ProductSize { ProductSizeID = 43, ProductID = 19, SizeName = "700ml", Price = 34000 },
                new ProductSize { ProductSizeID = 44, ProductID = 20, SizeName = "500ml", Price = 29000 },
                new ProductSize { ProductSizeID = 45, ProductID = 20, SizeName = "700ml", Price = 34000 },
                new ProductSize { ProductSizeID = 46, ProductID = 21, SizeName = "500ml", Price = 27000 },
                new ProductSize { ProductSizeID = 47, ProductID = 21, SizeName = "700ml", Price = 32000 },
                new ProductSize { ProductSizeID = 48, ProductID = 22, SizeName = "500ml", Price = 25000 },
                new ProductSize { ProductSizeID = 49, ProductID = 22, SizeName = "700ml", Price = 30000 },
                new ProductSize { ProductSizeID = 50, ProductID = 23, SizeName = "500ml", Price = 29000 },
                new ProductSize { ProductSizeID = 51, ProductID = 23, SizeName = "700ml", Price = 34000 },
                new ProductSize { ProductSizeID = 52, ProductID = 24, SizeName = "500ml", Price = 22000 },
                new ProductSize { ProductSizeID = 53, ProductID = 24, SizeName = "700ml", Price = 27000 },
                new ProductSize { ProductSizeID = 54, ProductID = 25, SizeName = "500ml", Price = 25000 },
                new ProductSize { ProductSizeID = 55, ProductID = 25, SizeName = "700ml", Price = 30000 },
                new ProductSize { ProductSizeID = 56, ProductID = 26, SizeName = "500ml", Price = 29000 },
                new ProductSize { ProductSizeID = 57, ProductID = 26, SizeName = "700ml", Price = 34000 },
                new ProductSize { ProductSizeID = 58, ProductID = 27, SizeName = "500ml", Price = 29000 },
                new ProductSize { ProductSizeID = 59, ProductID = 27, SizeName = "700ml", Price = 34000 },
                new ProductSize { ProductSizeID = 60, ProductID = 28, SizeName = "500ml", Price = 22000 },
                new ProductSize { ProductSizeID = 61, ProductID = 28, SizeName = "700ml", Price = 27000 },
                new ProductSize { ProductSizeID = 62, ProductID = 29, SizeName = "500ml", Price = 29000 },
                new ProductSize { ProductSizeID = 63, ProductID = 29, SizeName = "700ml", Price = 34000 },
                new ProductSize { ProductSizeID = 64, ProductID = 30, SizeName = "500ml", Price = 32000 },
                new ProductSize { ProductSizeID = 65, ProductID = 30, SizeName = "700ml", Price = 37000 },
                new ProductSize { ProductSizeID = 66, ProductID = 31, SizeName = "Phần", Price = 5000 },
                new ProductSize { ProductSizeID = 67, ProductID = 32, SizeName = "Phần", Price = 5000 },
                new ProductSize { ProductSizeID = 68, ProductID = 33, SizeName = "Phần", Price = 5000 },
                new ProductSize { ProductSizeID = 69, ProductID = 34, SizeName = "Phần", Price = 5000 },
                new ProductSize { ProductSizeID = 70, ProductID = 35, SizeName = "Phần", Price = 5000 },
                new ProductSize { ProductSizeID = 71, ProductID = 36, SizeName = "Phần", Price = 5000 },
                new ProductSize { ProductSizeID = 72, ProductID = 37, SizeName = "Phần", Price = 5000 }
            );
            context.SaveChanges();
            context.Database.ExecuteSqlRaw("SET IDENTITY_INSERT [ProductSize] OFF");

            // Seed Vouchers
            context.Database.ExecuteSqlRaw("SET IDENTITY_INSERT [Voucher] ON");
            context.Vouchers.AddRange(
                new Voucher { VoucherID = 1, VoucherCode = "WELCOME10", DiscountPercent = 10, StartDate = new DateTime(2026, 1, 1), EndDate = new DateTime(2026, 12, 31), IsActive = true },
                new Voucher { VoucherID = 2, VoucherCode = "SALE20", DiscountPercent = 20, StartDate = new DateTime(2026, 1, 1), EndDate = new DateTime(2026, 12, 31), IsActive = true },
                new Voucher { VoucherID = 3, VoucherCode = "VIP30", DiscountPercent = 30, StartDate = new DateTime(2026, 1, 1), EndDate = new DateTime(2026, 12, 31), IsActive = true }
            );
            context.SaveChanges();
            context.Database.ExecuteSqlRaw("SET IDENTITY_INSERT [Voucher] OFF");

            // Seed Reviews
            context.Database.ExecuteSqlRaw("SET IDENTITY_INSERT [Review] ON");
            context.Reviews.AddRange(
                new Review { ReviewID = 1, CustomerID = 1, ProductID = 1, Rating = 5, Comment = "Rất ngon", ReviewDate = new DateTime(2026, 6, 25) },
                new Review { ReviewID = 2, CustomerID = 1, ProductID = 6, Rating = 5, Comment = "Matcha đậm vị", ReviewDate = new DateTime(2026, 6, 25) },
                new Review { ReviewID = 3, CustomerID = 2, ProductID = 18, Rating = 4, Comment = "Giá hợp lý", ReviewDate = new DateTime(2026, 6, 24) }
            );
            context.SaveChanges();
            context.Database.ExecuteSqlRaw("SET IDENTITY_INSERT [Review] OFF");

            // Seed OrderHeaders
            context.Database.ExecuteSqlRaw("SET IDENTITY_INSERT [OrderHeader] ON");
            context.OrderHeaders.AddRange(
                new OrderHeader { OrderID = 1, CustomerID = 1, VoucherID = 1, OrderDate = new DateTime(2026, 6, 25, 10, 30, 0), TotalAmount = 50000, Status = "Đã thanh toán" },
                new OrderHeader { OrderID = 2, CustomerID = 2, VoucherID = null, OrderDate = new DateTime(2026, 6, 25, 15, 45, 0), TotalAmount = 84000, Status = "Đã thanh toán" },
                new OrderHeader { OrderID = 3, CustomerID = 1, VoucherID = null, OrderDate = new DateTime(2026, 6, 24, 9, 15, 0), TotalAmount = 68000, Status = "Đã thanh toán" },
                new OrderHeader { OrderID = 4, CustomerID = 2, VoucherID = 2, OrderDate = new DateTime(2026, 6, 23, 14, 20, 0), TotalAmount = 120000, Status = "Đã thanh toán" },
                new OrderHeader { OrderID = 5, CustomerID = 1, VoucherID = null, OrderDate = new DateTime(2026, 6, 22, 17, 0, 0), TotalAmount = 45000, Status = "Đã thanh toán" },
                new OrderHeader { OrderID = 6, CustomerID = 2, VoucherID = null, OrderDate = new DateTime(2026, 6, 21, 11, 10, 0), TotalAmount = 58000, Status = "Đã thanh toán" },
                new OrderHeader { OrderID = 7, CustomerID = 1, VoucherID = 3, OrderDate = new DateTime(2026, 6, 20, 16, 30, 0), TotalAmount = 150000, Status = "Đã thanh toán" },
                new OrderHeader { OrderID = 8, CustomerID = 2, VoucherID = null, OrderDate = new DateTime(2026, 6, 19, 13, 0, 0), TotalAmount = 70000, Status = "Đã thanh toán" },
                new OrderHeader { OrderID = 9, CustomerID = 1, VoucherID = null, OrderDate = new DateTime(2026, 6, 25, 18, 0, 0), TotalAmount = 64000, Status = "Mới" }
            );
            context.SaveChanges();
            context.Database.ExecuteSqlRaw("SET IDENTITY_INSERT [OrderHeader] OFF");

            // Seed Payments
            context.Database.ExecuteSqlRaw("SET IDENTITY_INSERT [Payment] ON");
            context.Payments.AddRange(
                new Payment { PaymentID = 1, OrderID = 1, PaymentMethod = "MoMo", PaymentDate = new DateTime(2026, 6, 25, 10, 31, 0), Amount = 50000 },
                new Payment { PaymentID = 2, OrderID = 2, PaymentMethod = "Tiền mặt", PaymentDate = new DateTime(2026, 6, 25, 15, 45, 0), Amount = 84000 },
                new Payment { PaymentID = 3, OrderID = 3, PaymentMethod = "Chuyển khoản", PaymentDate = new DateTime(2026, 6, 24, 9, 16, 0), Amount = 68000 },
                new Payment { PaymentID = 4, OrderID = 4, PaymentMethod = "MoMo", PaymentDate = new DateTime(2026, 6, 23, 14, 21, 0), Amount = 120000 },
                new Payment { PaymentID = 5, OrderID = 5, PaymentMethod = "Tiền mặt", PaymentDate = new DateTime(2026, 6, 22, 17, 0, 0), Amount = 45000 },
                new Payment { PaymentID = 6, OrderID = 6, PaymentMethod = "MoMo", PaymentDate = new DateTime(2026, 6, 21, 11, 12, 0), Amount = 58000 },
                new Payment { PaymentID = 7, OrderID = 7, PaymentMethod = "Tiền mặt", PaymentDate = new DateTime(2026, 6, 20, 16, 30, 0), Amount = 150000 },
                new Payment { PaymentID = 8, OrderID = 8, PaymentMethod = "Chuyển khoản", PaymentDate = new DateTime(2026, 6, 19, 13, 1, 0), Amount = 70000 }
            );
            context.SaveChanges();
            context.Database.ExecuteSqlRaw("SET IDENTITY_INSERT [Payment] OFF");

            transaction.Commit();
        }
        catch (Exception ex)
        {
            transaction.Rollback();
            Console.WriteLine($"An error occurred while seeding the database: {ex.Message}");
            throw;
        }
    }
}
