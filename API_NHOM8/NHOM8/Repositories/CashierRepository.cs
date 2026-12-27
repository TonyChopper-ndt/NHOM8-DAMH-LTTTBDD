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
            // Lấy từ 0 giờ hôm đó đến trước 0 giờ hôm sau
            var from = date.Date;
            var to = from.AddDays(1);
            return await _context.Appointments
                .Where(a => a.StartTime >= from && a.StartTime < to)
                .OrderBy(a => a.StartTime)
                .Select(AppointmentInfo.FromEntity)
                .ToListAsync();
        }

        public async Task ConfirmArrivedAsync(int appointmentId)
        {
            // Chỉ đổi khi lịch đang "Đã đặt". n là số dòng đã đổi
            var n = await _context.Appointments
                .Where(a => a.Id == appointmentId && a.Status == AppointmentStatus.Booked)
                .ExecuteUpdateAsync(s => s.SetProperty(a => a.Status, AppointmentStatus.Arrived));

            if (n == 0)
            {
                if (!await _context.Appointments.AnyAsync(a => a.Id == appointmentId))
                    throw new AppException(404, "Không tìm thấy lịch hẹn.");
                throw new AppException(409, "Lịch này không còn ở trạng thái Đã đặt.");
            }
        }

        public async Task<InvoiceInfo> PayAsync(int appointmentId, int cashierId)
        {
            if (!await _context.Users.AnyAsync(u => u.Id == cashierId && u.Role == UserRole.Cashier))
                throw new AppException(400, "Tài khoản thu ngân không đúng.");

            // Đổi trạng thái và lưu hóa đơn phải cùng thành công, lỗi giữa chừng thì hủy cả hai
            using var tx = await _context.Database.BeginTransactionAsync();

            // Chỉ thu khi lịch đang "Cắt xong"
            var n = await _context.Appointments
                .Where(a => a.Id == appointmentId && a.Status == AppointmentStatus.Done)
                .ExecuteUpdateAsync(s => s.SetProperty(a => a.Status, AppointmentStatus.Paid));

            if (n == 0)
            {
                var status = await _context.Appointments
                    .Where(a => a.Id == appointmentId)
                    .Select(a => a.Status)
                    .FirstOrDefaultAsync();
                if (status == null)
                    throw new AppException(404, "Không tìm thấy lịch hẹn.");
                if (status == AppointmentStatus.Paid)
                    throw new AppException(409, "Lịch này đã được thanh toán.");
                throw new AppException(409, "Lịch chưa cắt xong, chưa thu tiền được.");
            }

            // Số tiền lấy từ lịch hẹn, không nhận từ app
            var appointment = await _context.Appointments.AsNoTracking().FirstAsync(a => a.Id == appointmentId);
            var payment = new Payment
            {
                AppointmentId = appointmentId,
                CashierId = cashierId,
                Amount = appointment.Price,
                PaidAt = DateTime.Now
            };
            _context.Payments.Add(payment);
            await _context.SaveChangesAsync();
            await tx.CommitAsync();

            return (await GetInvoiceByIdAsync(payment.Id))!;
        }

        public async Task<InvoiceInfo?> GetInvoiceByIdAsync(int paymentId)
        {
            return await _context.Payments
                .Where(p => p.Id == paymentId)
                .Select(InvoiceInfo.FromEntity)
                .FirstOrDefaultAsync();
        }

        public async Task<RevenueInfo> GetRevenueAsync(DateTime date)
        {
            // Lọc theo ngày thu tiền (PaidAt), không phải ngày hẹn
            var from = date.Date;
            var to = from.AddDays(1);
            var list = await _context.Payments
                .Where(p => p.PaidAt >= from && p.PaidAt < to)
                .OrderByDescending(p => p.PaidAt)
                .Select(InvoiceInfo.FromEntity)
                .ToListAsync();

            return new RevenueInfo
            {
                Date = from,
                Total = list.Sum(x => x.Amount),
                Count = list.Count,
                Invoices = list
            };
        }
    }
}
