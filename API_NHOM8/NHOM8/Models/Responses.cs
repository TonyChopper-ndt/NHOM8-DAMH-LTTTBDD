using System.Linq.Expressions;

namespace NHOM8.Models
{
    public class UserInfo
    {
        public int Id { get; set; }
        public string FullName { get; set; } = "";
        public string Role { get; set; } = "";
    }

    public class BarberInfo
    {
        public int Id { get; set; }
        public string FullName { get; set; } = "";
        public string Phone { get; set; } = "";
    }

    public class SlotInfo
    {
        public DateTime StartTime { get; set; }
        public bool Available { get; set; }
    }

    // Khách, thu ngân, thợ dùng chung
    public class AppointmentInfo
    {
        public int Id { get; set; }
        public int CustomerId { get; set; }
        public string CustomerName { get; set; } = "";
        public string CustomerPhone { get; set; } = "";
        public int BarberId { get; set; }
        public string BarberName { get; set; } = "";
        public int ServiceId { get; set; }
        public string ServiceName { get; set; } = "";
        public DateTime StartTime { get; set; }
        public DateTime EndTime { get; set; }
        public decimal Price { get; set; }
        public string? HairStyle { get; set; }
        public string Status { get; set; } = "";
        public int? PaymentId { get; set; }

        // Cách dùng: _context.Appointments.Where(...).Select(AppointmentInfo.FromEntity)
        public static readonly Expression<Func<Appointment, AppointmentInfo>> FromEntity = a => new AppointmentInfo
        {
            Id = a.Id,
            CustomerId = a.CustomerId,
            CustomerName = a.Customer!.FullName,
            CustomerPhone = a.Customer!.Phone,
            BarberId = a.BarberId,
            BarberName = a.Barber!.FullName,
            ServiceId = a.ServiceId,
            ServiceName = a.Service!.Name,
            StartTime = a.StartTime,
            EndTime = a.EndTime,
            Price = a.Price,
            HairStyle = a.HairStyle,
            Status = a.Status,
            PaymentId = a.Payment != null ? a.Payment.Id : (int?)null
        };
    }

    public class InvoiceInfo
    {
        public int Id { get; set; }

        // Số hóa đơn: HD + Id đủ 4 số, vd HD0004
        public string InvoiceNo => "HD" + Id.ToString("D4");

        public DateTime PaidAt { get; set; }
        public decimal Amount { get; set; }
        public string CustomerName { get; set; } = "";
        public string BarberName { get; set; } = "";
        public string ServiceName { get; set; } = "";
        public string CashierName { get; set; } = "";

        // Cách dùng: _context.Payments.Where(...).Select(InvoiceInfo.FromEntity)
        public static readonly Expression<Func<Payment, InvoiceInfo>> FromEntity = p => new InvoiceInfo
        {
            Id = p.Id,
            PaidAt = p.PaidAt,
            Amount = p.Amount,
            CustomerName = p.Appointment!.Customer!.FullName,
            BarberName = p.Appointment!.Barber!.FullName,
            ServiceName = p.Appointment!.Service!.Name,
            CashierName = p.Cashier!.FullName
        };
    }

    public class RevenueInfo
    {
        public DateTime Date { get; set; }
        public decimal Total { get; set; }
        public int Count { get; set; }
        public List<InvoiceInfo> Invoices { get; set; } = new();
    }
}
