namespace FinalProjectWebDeveloper.Models;

/// <summary>
/// Centralized constants for OrderHeader.Status values.
/// Using ASCII-only strings to avoid any encoding issues across
/// different systems, SQL Server collations, or file encodings.
/// Display labels (with diacritics) are handled separately in Views.
/// </summary>
public static class OrderStatus
{
    public const string New           = "Moi";          // Mới (chờ xử lý)
    public const string Paid          = "Da thanh toan"; // Đã thanh toán
    public const string Shipped       = "Da van chuyen"; // Đã vận chuyển
    public const string Cancelled     = "Da huy";        // Đã hủy

    /// <summary>
    /// Returns the Vietnamese display label for a given status code.
    /// </summary>
    public static string GetLabel(string? status) => status switch
    {
        New       => "Mới",
        Paid      => "Đã thanh toán",
        Shipped   => "Đã vận chuyển",
        Cancelled => "Đã hủy",
        _         => status ?? "Không xác định"
    };

    /// <summary>
    /// Statuses that count as completed revenue.
    /// </summary>
    public static readonly string[] RevenueStatuses = [Paid, Shipped];
}
