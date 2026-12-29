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
            var from = DateTime.Today;
            var to = from.AddDays(1);

            return await _context.Appointments
                .Where(a => a.BarberId == barberId && a.StartTime >= from && a.StartTime < to)
                .OrderBy(a => a.StartTime)
                .Select(AppointmentInfo.FromEntity)
                .ToListAsync();
        }

        public Task StartCuttingAsync(int appointmentId, int barberId) =>
            TransitionStatusAsync(
                appointmentId,
                barberId,
                AppointmentStatus.Arrived,
                AppointmentStatus.Cutting,
                "Khách chưa đến hoặc lịch đã chuyển bước khác.");

        public Task FinishCuttingAsync(int appointmentId, int barberId) =>
            TransitionStatusAsync(
                appointmentId,
                barberId,
                AppointmentStatus.Cutting,
                AppointmentStatus.Done,
                "Lịch này chưa ở trạng thái Đang cắt.");

        private async Task TransitionStatusAsync(
            int appointmentId,
            int barberId,
            string fromStatus,
            string toStatus,
            string conflictMessage)
        {
            var n = await _context.Appointments
                .Where(a => a.Id == appointmentId && a.BarberId == barberId && a.Status == fromStatus)
                .ExecuteUpdateAsync(s => s.SetProperty(a => a.Status, toStatus));

            if (n == 0)
            {
                if (!await _context.Appointments.AnyAsync(a => a.Id == appointmentId && a.BarberId == barberId))
                    throw new AppException(404, "Không tìm thấy lịch hẹn.");
                throw new AppException(409, conflictMessage);
            }
        }
    }
}
