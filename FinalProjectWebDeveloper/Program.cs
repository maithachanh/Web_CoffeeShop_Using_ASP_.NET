using Microsoft.EntityFrameworkCore;
using FinalProjectWebDeveloper.Models;

var builder = WebApplication.CreateBuilder(args);
builder.WebHost.UseStaticWebAssets();


// Add services to the container.
builder.Services.AddControllersWithViews();

// Register DbContext
builder.Services.AddDbContext<CoffeeShopDbContext>(options =>
    options.UseSqlServer(
        builder.Configuration.GetConnectionString("DefaultConnection"),
        sqlOptions => sqlOptions.UseQuerySplittingBehavior(QuerySplittingBehavior.SplitQuery)
    ));

// Register Session Services
builder.Services.AddDistributedMemoryCache();
builder.Services.AddSession(options =>
{
    options.IdleTimeout = TimeSpan.FromMinutes(30);
    options.Cookie.HttpOnly = true;
    options.Cookie.IsEssential = true;
});

var app = builder.Build();

// Apply any pending database migrations automatically and seed database
using (var scope = app.Services.CreateScope())
{
    var services = scope.ServiceProvider;
    try
    {
        var context = services.GetRequiredService<CoffeeShopDbContext>();

        // Check if the Category table already exists (created by SQL script)
        bool tablesExist = false;
        try
        {
            context.Database.ExecuteSqlRaw("SELECT TOP 1 CategoryID FROM Category");
            tablesExist = true;
        }
        catch
        {
            tablesExist = false;
        }

        if (tablesExist)
        {
            // Tables already exist (created by CoffeeShopDB.sql).
            // Just ensure EF migration history table exists and mark migrations as applied
            // so EF does not try to re-create the tables.
            context.Database.ExecuteSqlRaw(@"
                IF OBJECT_ID(N'[__EFMigrationsHistory]') IS NULL
                BEGIN
                    CREATE TABLE [__EFMigrationsHistory] (
                        [MigrationId] nvarchar(150) NOT NULL,
                        [ProductVersion] nvarchar(32) NOT NULL,
                        CONSTRAINT [PK___EFMigrationsHistory] PRIMARY KEY ([MigrationId])
                    );
                END
            ");

            // Register the InitialCreate migration as already applied
            context.Database.ExecuteSqlRaw(@"
                IF NOT EXISTS (SELECT 1 FROM [__EFMigrationsHistory] WHERE [MigrationId] = '20260629014800_InitialCreate')
                BEGIN
                    INSERT INTO [__EFMigrationsHistory] ([MigrationId], [ProductVersion])
                    VALUES ('20260629014800_InitialCreate', '10.0.0');
                END
            ");

            Console.WriteLine("Tables already exist. Migration marked as applied. Skipping schema creation.");
        }
        else
        {
            // Tables don't exist yet — run migrations normally to create them
            context.Database.Migrate();
            Console.WriteLine("Migrations applied successfully.");
        }

        // Seed data (always safe — uses NOT EXISTS checks internally)
        DbInitializer.Seed(context);
    }
    catch (Exception ex)
    {
        Console.WriteLine($"An error occurred while migrating or seeding the database: {ex.Message}");
    }
}

// Configure the HTTP request pipeline.
if (!app.Environment.IsDevelopment())
{
    app.UseExceptionHandler("/Home/Error");
    // The default HSTS value is 30 days. You may want to change this for production scenarios, see https://aka.ms/aspnetcore-hsts.
    app.UseHsts();
}

// Chỉ bật HTTPS redirect khi chạy Development (có certificate)
// Để tránh lỗi "Failed to determine the https port" khi chạy Production / Debug thủ công
if (app.Environment.IsDevelopment())
{
    app.UseHttpsRedirection();
}
app.UseRouting();

app.UseSession(); // Enable session

app.UseAuthorization();

app.MapStaticAssets();

app.MapControllerRoute(
    name: "default",
    pattern: "{controller=Home}/{action=Index}/{id?}")
    .WithStaticAssets();


app.Run();
