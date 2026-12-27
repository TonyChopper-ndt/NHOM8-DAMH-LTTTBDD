using NHOM8.Models;

namespace NHOM8.Repositories
{
    public interface IAppointmentRepository
    {
        Task<IEnumerable<SlotInfo>> GetSlotsAsync(int barberId, int serviceId, DateTime date);
        Task<AppointmentInfo> AddAsync(BookingRequest request);
        Task<IEnumerable<AppointmentInfo>> GetByCustomerAsync(int customerId);
        Task CancelAsync(int appointmentId, int customerId);
    }
}
