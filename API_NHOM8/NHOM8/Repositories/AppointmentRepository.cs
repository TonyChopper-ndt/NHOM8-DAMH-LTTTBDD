using Microsoft.EntityFrameworkCore;
using NHOM8.Models;

namespace NHOM8.Repositories
{
    public class AppointmentRepository : IAppointmentRepository
    {
        private readonly ApplicationDbContext _context;

        // Mở cửa 08:30 - 20:30, mỗi khung cách nhau 30 phút, khung cuối 20:00
        private static readonly TimeSpan OpenTime = new TimeSpan(8, 30, 0);
        private static readonly TimeSpan LastSlot = new TimeSpan(20, 0, 0);
        private static readonly TimeSpan CloseTime = new TimeSpan(20, 30, 0);
        private static readonly TimeSpan SlotStep = TimeSpan.FromMinutes(30);
        private const int MaxDaysAhead = 14;

        private const string PastTime = "Giờ hẹn đã qua, vui lòng chọn giờ khác.";
        private const string TooFar = "Chỉ đặt được trong 14 ngày tới.";
        private const string OutsideHours = "Giờ hẹn phải nằm trong giờ mở cửa 08:30 đến 20:30.";

        public AppointmentRepository(ApplicationDbContext context)
        {
            _context = context;
        }

        public async Task<IEnumerable<SlotInfo>> GetSlotsAsync(int barberId, int serviceId, DateTime date)
        {
            var day = date.Date;
            if (day < DateTime.Today) throw new AppException(400, PastTime);
            if (day > DateTime.Today.AddDays(MaxDaysAhead)) throw new AppException(400, TooFar);

            await CheckBarberAsync(barberId);
            var service = await FindServiceAsync(serviceId);

            // Lịch chưa hủy của thợ trong ngày này
            var nextDay = day.AddDays(1);
            var busy = await _context.Appointments
                .Where(a => a.BarberId == barberId && a.Status != AppointmentStatus.Cancelled
                    && a.StartTime >= day && a.StartTime < nextDay)
                .ToListAsync();

            var slots = new List<SlotInfo>();
            for (var time = OpenTime; time <= LastSlot; time += SlotStep)
            {
                var start = day + time;
                var end = start.AddMinutes(service.DurationMinutes);

                // Còn trống: chưa qua giờ, xong trước giờ đóng cửa, không chồng lịch khác
                var available = start > DateTime.Now
                    && end <= day + CloseTime
                    && !busy.Any(a => a.StartTime < end && start < a.EndTime);

                slots.Add(new SlotInfo { StartTime = start, Available = available });
            }
            return slots;
        }

        public async Task<AppointmentInfo> AddAsync(BookingRequest request)
        {
            var isCustomer = await _context.Users
                .AnyAsync(u => u.Id == request.CustomerId && u.Role == UserRole.Customer);
            if (!isCustomer) throw new AppException(400, "Tài khoản không đúng, vui lòng đăng nhập lại.");

            await CheckBarberAsync(request.BarberId);
            var service = await FindServiceAsync(request.ServiceId);

            var start = request.StartTime;
            var duration = TimeSpan.FromMinutes(service.DurationMinutes);

            // Giờ bắt đầu phải đúng khung 30 phút và làm xong trước giờ đóng cửa
            if (start.TimeOfDay.Ticks % SlotStep.Ticks != 0
                || start.TimeOfDay < OpenTime
                || start.TimeOfDay + duration > CloseTime)
                throw new AppException(400, OutsideHours);
            if (start <= DateTime.Now) throw new AppException(400, PastTime);
            if (start.Date > DateTime.Today.AddDays(MaxDaysAhead)) throw new AppException(400, TooFar);

            var end = start + duration;

            // Kiểm trùng và lưu trong cùng một transaction
            using var transaction = await _context.Database.BeginTransactionAsync();

            // Khóa dòng của thợ: người đặt sau (cùng thợ) phải chờ người trước lưu xong
            await _context.Users
                .FromSqlInterpolated($"SELECT * FROM Users WITH (UPDLOCK) WHERE Id = {request.BarberId}")
                .ToListAsync();

            // Hai lịch trùng khi: bắt đầu A < kết thúc B và bắt đầu B < kết thúc A
            var taken = await _context.Appointments
                .AnyAsync(a => a.BarberId == request.BarberId && a.Status != AppointmentStatus.Cancelled
                    && a.StartTime < end && start < a.EndTime);
            if (taken) throw new AppException(409, "Giờ này đã có người đặt.");

            var appointment = new Appointment
            {
                CustomerId = request.CustomerId,
                BarberId = request.BarberId,
                ServiceId = service.Id,
                StartTime = start,
                EndTime = end,
                Price = service.Price, // giá lấy từ CSDL, không nhận từ app
                HairStyle = string.IsNullOrWhiteSpace(request.HairStyle) ? null : request.HairStyle.Trim(),
                Status = AppointmentStatus.Booked
            };
            _context.Appointments.Add(appointment);
            await _context.SaveChangesAsync();
            await transaction.CommitAsync();

            // Đọc lại để có tên khách, thợ, dịch vụ
            return await _context.Appointments
                .Where(a => a.Id == appointment.Id)
                .Select(AppointmentInfo.FromEntity)
                .FirstAsync();
        }

        public async Task<IEnumerable<AppointmentInfo>> GetByCustomerAsync(int customerId)
        {
            return await _context.Appointments
                .Where(a => a.CustomerId == customerId)
                .OrderByDescending(a => a.StartTime)
                .Select(AppointmentInfo.FromEntity)
                .ToListAsync();
        }

        public async Task CancelAsync(int appointmentId, int customerId)
        {
            // Điều kiện và cập nhật nằm trong một câu UPDATE nên không bị chen ngang
            var count = await _context.Appointments
                .Where(a => a.Id == appointmentId && a.CustomerId == customerId
                    && a.Status == AppointmentStatus.Booked)
                .ExecuteUpdateAsync(s => s.SetProperty(a => a.Status, AppointmentStatus.Cancelled));
            if (count > 0) return;

            // Lịch của người khác thì coi như không tìm thấy
            var exists = await _context.Appointments
                .AnyAsync(a => a.Id == appointmentId && a.CustomerId == customerId);
            if (!exists) throw new AppException(404, "Không tìm thấy lịch hẹn.");
            throw new AppException(409, "Chỉ hủy được lịch còn ở trạng thái Đã đặt.");
        }

        private async Task CheckBarberAsync(int barberId)
        {
            var isBarber = await _context.Users
                .AnyAsync(u => u.Id == barberId && u.Role == UserRole.Barber);
            if (!isBarber) throw new AppException(404, "Không tìm thấy thợ.");
        }

        private async Task<Service> FindServiceAsync(int serviceId)
        {
            var service = await _context.Services.FindAsync(serviceId);
            if (service == null) throw new AppException(404, "Không tìm thấy dịch vụ.");
            return service;
        }
    }
}
