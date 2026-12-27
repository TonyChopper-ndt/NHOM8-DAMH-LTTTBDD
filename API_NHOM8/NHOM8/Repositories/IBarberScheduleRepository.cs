using NHOM8.Models;

namespace NHOM8.Repositories
{
    public interface IBarberScheduleRepository
    {
        Task<IEnumerable<AppointmentInfo>> GetTodayByBarberAsync(int barberId);
        Task StartCuttingAsync(int appointmentId, int barberId);
        Task FinishCuttingAsync(int appointmentId, int barberId);
    }
}
