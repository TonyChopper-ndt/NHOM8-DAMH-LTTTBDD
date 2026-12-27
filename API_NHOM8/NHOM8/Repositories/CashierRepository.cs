using Microsoft.EntityFrameworkCore;
using NHOM8.Models;

namespace NHOM8.Repositories
{
    public class CashierRepository : ICashierRepository
    {
        private readonly ApplicationDbContext _context;

        public CashierRepository(ApplicationDbContext context)
        {
            _context = context;
        }

        public async Task<IEnumerable<AppointmentInfo>> GetAppointmentsByDateAsync(DateTime date)
        {
            await Task.CompletedTask; // Xóa 2 dòng này khi viết thật
            throw new AppException(501, "Chức năng chưa làm.");
        }

        public async Task ConfirmArrivedAsync(int appointmentId)
        {
            await Task.CompletedTask; // Xóa 2 dòng này khi viết thật
            throw new AppException(501, "Chức năng chưa làm.");
        }

        public async Task<InvoiceInfo> PayAsync(int appointmentId, int cashierId)
        {
            await Task.CompletedTask; // Xóa 2 dòng này khi viết thật
            throw new AppException(501, "Chức năng chưa làm.");
        }

        public async Task<InvoiceInfo?> GetInvoiceByIdAsync(int paymentId)
        {
            await Task.CompletedTask; // Xóa 2 dòng này khi viết thật
            throw new AppException(501, "Chức năng chưa làm.");
        }

        public async Task<RevenueInfo> GetRevenueAsync(DateTime date)
        {
            await Task.CompletedTask; // Xóa 2 dòng này khi viết thật
            throw new AppException(501, "Chức năng chưa làm.");
        }
    }
}
