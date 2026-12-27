using Microsoft.EntityFrameworkCore;

namespace NHOM8.Models
{
    // Dữ liệu mẫu, chạy mỗi lần API khởi động. Tên và số điện thoại đều là giả.
    public static class SeedData
    {
        public static async Task RunAsync(IServiceProvider services)
        {
            using var scope = services.CreateScope();
            var context = scope.ServiceProvider.GetRequiredService<ApplicationDbContext>();

            await AddUsersAsync(context);
            await AddServicesAsync(context);
            await AddTodayAppointmentsAsync(context);
        }

        private static async Task AddUsersAsync(ApplicationDbContext context)
        {
            if (await context.Users.AnyAsync()) return;

            var users = new (string Phone, string Name, string Role)[]
            {
                ("0903000001", "Lê Thị Thu", UserRole.Cashier),
                ("0902000001", "Nguyễn Minh Tuấn", UserRole.Barber),
                ("0902000002", "Lê Hoàng Nam", UserRole.Barber),
                ("0902000003", "Phạm Thị Hương", UserRole.Barber),
                ("0902000004", "Trần Quốc Bảo", UserRole.Barber),
                ("0902000005", "Võ Minh Khôi", UserRole.Barber),
                ("0912345678", "Nguyễn Hoàng Nam", UserRole.Customer),
                ("0912000001", "Phạm Văn Long", UserRole.Customer),
                ("0912000002", "Trần Thị Bình", UserRole.Customer),
                ("0912000003", "Đỗ Gia Huy", UserRole.Customer),
                ("0912000004", "Lê Thu Hà", UserRole.Customer),
                ("0912000005", "Võ Anh Khoa", UserRole.Customer)
            };

            // Mật khẩu chung của tài khoản mẫu: 123456
            foreach (var u in users)
            {
                context.Users.Add(new User
                {
                    Phone = u.Phone,
                    FullName = u.Name,
                    Role = u.Role,
                    PasswordHash = BCrypt.Net.BCrypt.HashPassword("123456")
                });
                await context.SaveChangesAsync(); // lưu từng dòng để Id đúng thứ tự
            }
        }

        private static async Task AddServicesAsync(ApplicationDbContext context)
        {
            if (await context.Services.AnyAsync()) return;

            var items = new (string Name, decimal Price, int Minutes, string Description)[]
            {
                ("Cắt gội tạo kiểu", 120000, 45, "Cắt tạo kiểu theo dáng mặt, gội massage thư giãn và sấy tạo phom."),
                ("Cắt tóc nam nhanh", 70000, 25, "Cắt gọn nhanh, cạo viền sạch sẽ phù hợp lịch bận rộn."),
                ("Cắt Fade / Undercut chuẩn", 100000, 30, "Kỹ thuật Fade chuyển tầng mịn, cạo viền và vuốt sáp hoàn thiện."),
                ("Cắt tóc nữ Layer / Bob", 180000, 60, "Tỉa tầng Layer mềm mại hoặc cắt Bob hiện đại kèm sấy tạo kiểu."),
                ("Gội đầu dưỡng sinh thảo dược", 90000, 30, "Gội thảo dược kết hợp bấm huyệt cổ vai gáy giúp giảm căng thẳng."),
                ("Nhuộm thời trang phủ bóng", 350000, 90, "Nhuộm màu thời trang đều màu, dưỡng ẩm hạn chế khô xơ tóc."),
                ("Nhuộm phủ bạc tự nhiên", 250000, 60, "Phủ bạc tông nâu đen/nâu trầm tự nhiên, dịu nhẹ da đầu."),
                ("Uốn phồng / Uốn xoăn nhẹ", 320000, 90, "Tạo độ phồng chân tóc và nếp xoăn tự nhiên dễ chăm sóc tại nhà."),
                ("Phục hồi tóc hư tổn Keratin", 280000, 60, "Bổ sung Keratin và hấp dầu nóng giúp tóc mềm mượt chắc khỏe."),
                ("Cắt mái & Tỉa đuôi nhẹ", 50000, 15, "Cắt mái bay/mái thưa và tỉa bỏ phần đuôi tóc chẻ ngọn.")
            };

            foreach (var s in items)
            {
                context.Services.Add(new Service
                {
                    Name = s.Name,
                    Price = s.Price,
                    DurationMinutes = s.Minutes,
                    Description = s.Description
                });
                await context.SaveChangesAsync();
            }
        }

        // Lịch của hôm nay, đủ các trạng thái
        private static async Task AddTodayAppointmentsAsync(ApplicationDbContext context)
        {
            const string long_ = "0912000001", binh = "0912000002", huy = "0912000003",
                ha = "0912000004", khoa = "0912000005", hoangNam = "0912345678";
            const string tuan = "0902000001", nam = "0902000002", huong = "0902000003";
            const string catNhanh = "Cắt tóc nam nhanh", layer = "Cắt tóc nữ Layer / Bob",
                fade = "Cắt Fade / Undercut chuẩn", catGoi = "Cắt gội tạo kiểu",
                goiDau = "Gội đầu dưỡng sinh thảo dược", nhuom = "Nhuộm thời trang phủ bóng";

            // paidAt: giờ thu tiền, chỉ có khi lịch đã trả tiền
            var rows = new (string Time, string Customer, string Barber, string Service,
                string? HairStyle, string Status, string? PaidAt)[]
            {
                ("09:00", long_, nam, catNhanh, null, AppointmentStatus.Paid, "09:30"),
                ("10:00", binh, huong, layer, "Layer", AppointmentStatus.Paid, "11:05"),
                ("11:00", long_, tuan, fade, "Buzz Cut", AppointmentStatus.Paid, "11:35"),
                ("13:30", hoangNam, tuan, fade, "Undercut", AppointmentStatus.Done, null),
                ("14:00", huy, tuan, catGoi, "Side Part", AppointmentStatus.Cutting, null),
                ("14:30", ha, huong, nhuom, null, AppointmentStatus.Booked, null),
                ("15:00", khoa, tuan, goiDau, null, AppointmentStatus.Arrived, null),
                ("16:00", long_, tuan, fade, "Undercut", AppointmentStatus.Booked, null),
                ("16:30", binh, huong, layer, "Bob", AppointmentStatus.Done, null),
                ("17:00", khoa, tuan, goiDau, null, AppointmentStatus.Cancelled, null),
                ("17:30", hoangNam, tuan, catGoi, "Side Part", AppointmentStatus.Arrived, null)
            };

            var cashier = await context.Users.FirstOrDefaultAsync(u => u.Role == UserRole.Cashier);

            foreach (var row in rows)
            {
                var customer = await context.Users.FirstOrDefaultAsync(u => u.Phone == row.Customer && u.Role == UserRole.Customer);
                var barber = await context.Users.FirstOrDefaultAsync(u => u.Phone == row.Barber && u.Role == UserRole.Barber);
                var service = await context.Services.FirstOrDefaultAsync(s => s.Name == row.Service);
                if (customer == null || barber == null || service == null || cashier == null) continue;

                var start = DateTime.Today.Add(TimeSpan.Parse(row.Time));
                var end = start.AddMinutes(service.DurationMinutes);

                // Đã thêm rồi thì bỏ qua
                var added = await context.Appointments.AnyAsync(a =>
                    a.CustomerId == customer.Id && a.BarberId == barber.Id && a.StartTime == start);
                // Không đè lên lịch khách tự đặt
                var busy = await context.Appointments.AnyAsync(a =>
                    a.BarberId == barber.Id && a.Status != AppointmentStatus.Cancelled
                    && a.StartTime < end && start < a.EndTime);
                if (added || busy) continue;

                var appointment = new Appointment
                {
                    CustomerId = customer.Id,
                    BarberId = barber.Id,
                    ServiceId = service.Id,
                    StartTime = start,
                    EndTime = end,
                    Price = service.Price,
                    HairStyle = row.HairStyle,
                    Status = row.Status
                };
                if (row.PaidAt != null)
                {
                    appointment.Payment = new Payment
                    {
                        CashierId = cashier.Id,
                        Amount = service.Price,
                        PaidAt = DateTime.Today.Add(TimeSpan.Parse(row.PaidAt))
                    };
                }

                context.Appointments.Add(appointment);
                await context.SaveChangesAsync();
            }
        }
    }
}
