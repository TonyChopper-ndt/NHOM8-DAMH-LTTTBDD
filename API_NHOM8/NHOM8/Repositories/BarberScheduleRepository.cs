using Microsoft.EntityFrameworkCore;
using NHOM8.Models;

namespace NHOM8.Repositories
{
    public class BarberScheduleRepository : IBarberScheduleRepository
    {
        private readonly ApplicationDbContext _context;

        public BarberScheduleRepository(ApplicationDbContext context)
        {
            _context = context;
        }

        public async Task<IEnumerable<AppointmentInfo>> GetTodayByBarberAsync(int barberId)
        {
            await Task.CompletedTask; // Xóa 2 dòng này khi viết thật
            throw new AppException(501, "Chức năng chưa làm.");
        }

        public async Task StartCuttingAsync(int appointmentId, int barberId)
        {
            await Task.CompletedTask; // Xóa 2 dòng này khi viết thật
            throw new AppException(501, "Chức năng chưa làm.");
        }

        public async Task FinishCuttingAsync(int appointmentId, int barberId)
        {
            await Task.CompletedTask; // Xóa 2 dòng này khi viết thật
            throw new AppException(501, "Chức năng chưa làm.");
        }
    }
}
