using NHOM8.Models;

namespace NHOM8.Repositories
{
    public interface ICashierRepository
    {
        Task<IEnumerable<AppointmentInfo>> GetAppointmentsByDateAsync(DateTime date);
        Task ConfirmArrivedAsync(int appointmentId);
        Task<InvoiceInfo> PayAsync(int appointmentId, int cashierId);
        Task<InvoiceInfo?> GetInvoiceByIdAsync(int paymentId);
        Task<RevenueInfo> GetRevenueAsync(DateTime date);
    }
}
