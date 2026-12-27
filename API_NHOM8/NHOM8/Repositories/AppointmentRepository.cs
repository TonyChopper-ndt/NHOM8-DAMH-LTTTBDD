using Microsoft.EntityFrameworkCore;
using NHOM8.Models;

namespace NHOM8.Repositories
{
    public class AppointmentRepository : IAppointmentRepository
    {
        private readonly ApplicationDbContext _context;

        public AppointmentRepository(ApplicationDbContext context)
        {
            _context = context;
        }

        public async Task<IEnumerable<SlotInfo>> GetSlotsAsync(int barberId, int serviceId, DateTime date)
        {
            await Task.CompletedTask; // Xóa 2 dòng này khi viết thật
            throw new AppException(501, "Chức năng chưa làm.");
        }

        public async Task<AppointmentInfo> AddAsync(BookingRequest request)
        {
            await Task.CompletedTask; // Xóa 2 dòng này khi viết thật
            throw new AppException(501, "Chức năng chưa làm.");
        }

        public async Task<IEnumerable<AppointmentInfo>> GetByCustomerAsync(int customerId)
        {
            await Task.CompletedTask; // Xóa 2 dòng này khi viết thật
            throw new AppException(501, "Chức năng chưa làm.");
        }

        public async Task CancelAsync(int appointmentId, int customerId)
        {
            await Task.CompletedTask; // Xóa 2 dòng này khi viết thật
            throw new AppException(501, "Chức năng chưa làm.");
        }
    }
}
