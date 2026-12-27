using Microsoft.EntityFrameworkCore;
using NHOM8.Models;

namespace NHOM8.Repositories
{
    public class BarberRepository : IBarberRepository
    {
        private readonly ApplicationDbContext _context;

        public BarberRepository(ApplicationDbContext context)
        {
            _context = context;
        }

        public async Task<IEnumerable<BarberInfo>> GetBarbersAsync(string? search = null, string? sort = null)
        {
            // Bảng Users chứa cả khách và thu ngân nên phải lọc đúng thợ
            var query = _context.Users.Where(u => u.Role == UserRole.Barber);

            if (!string.IsNullOrWhiteSpace(search))
            {
                var keyword = search.Trim();
                query = query.Where(u => u.FullName.Contains(keyword));
            }

            query = sort switch
            {
                "name_asc" => query.OrderBy(u => u.FullName),
                "name_desc" => query.OrderByDescending(u => u.FullName),
                _ => query.OrderBy(u => u.Id)
            };
            return await query
                .Select(u => new BarberInfo { Id = u.Id, FullName = u.FullName, Phone = u.Phone })
                .ToListAsync();
        }

        public async Task<BarberInfo?> GetBarberByIdAsync(int id)
        {
            return await _context.Users
                .Where(u => u.Id == id && u.Role == UserRole.Barber)
                .Select(u => new BarberInfo { Id = u.Id, FullName = u.FullName, Phone = u.Phone })
                .FirstOrDefaultAsync();
        }

        public async Task<BarberInfo> AddBarberAsync(BarberRequest request)
        {
            if (string.IsNullOrWhiteSpace(request.Password))
                throw new AppException(400, "Vui lòng nhập mật khẩu.");
            // Số điện thoại không được trùng với bất kỳ ai, kể cả khách
            if (await _context.Users.AnyAsync(u => u.Phone == request.Phone))
                throw new AppException(409, "Số điện thoại này đã được dùng.");

            var user = new User
            {
                FullName = request.FullName,
                Phone = request.Phone,
                Role = UserRole.Barber,
                PasswordHash = BCrypt.Net.BCrypt.HashPassword(request.Password)
            };
            _context.Users.Add(user);
            await _context.SaveChangesAsync();
            return new BarberInfo { Id = user.Id, FullName = user.FullName, Phone = user.Phone };
        }

        public async Task UpdateBarberAsync(int id, BarberRequest request)
        {
            var item = await _context.Users
                .FirstOrDefaultAsync(u => u.Id == id && u.Role == UserRole.Barber);
            if (item == null)
                throw new AppException(404, "Không tìm thấy thợ.");
            if (await _context.Users.AnyAsync(u => u.Phone == request.Phone && u.Id != id))
                throw new AppException(409, "Số điện thoại này đã được dùng.");

            item.FullName = request.FullName;
            item.Phone = request.Phone;
            // Không nhập mật khẩu mới thì giữ mật khẩu cũ
            if (!string.IsNullOrWhiteSpace(request.Password))
                item.PasswordHash = BCrypt.Net.BCrypt.HashPassword(request.Password);
            await _context.SaveChangesAsync();
        }

        public async Task DeleteBarberAsync(int id)
        {
            var item = await _context.Users
                .FirstOrDefaultAsync(u => u.Id == id && u.Role == UserRole.Barber);
            if (item == null)
                throw new AppException(404, "Không tìm thấy thợ.");
            if (await _context.Appointments.AnyAsync(a => a.BarberId == id))
                throw new AppException(409, "Thợ đã có lịch hẹn nên không xóa được.");

            _context.Users.Remove(item);
            await _context.SaveChangesAsync();
        }
    }
}
