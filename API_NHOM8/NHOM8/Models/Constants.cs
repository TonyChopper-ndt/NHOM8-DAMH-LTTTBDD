namespace NHOM8.Models
{
    // Vai của tài khoản
    public static class UserRole
    {
        public const string Customer = "Customer";
        public const string Barber = "Barber";
        public const string Cashier = "Cashier";
    }

    // Trạng thái lịch hẹn: Booked -> Arrived -> Cutting -> Done -> Paid, hoặc Cancelled
    public static class AppointmentStatus
    {
        public const string Booked = "Booked";
        public const string Arrived = "Arrived";
        public const string Cutting = "Cutting";
        public const string Done = "Done";
        public const string Paid = "Paid";
        public const string Cancelled = "Cancelled";
    }
}
