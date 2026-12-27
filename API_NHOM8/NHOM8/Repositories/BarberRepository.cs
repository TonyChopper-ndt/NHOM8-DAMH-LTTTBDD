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
            // Chưa làm: tìm theo search, sắp xếp theo sort
            return await _context.Users
                .Where(u => u.Role == UserRole.Barber)
                .OrderBy(u => u.Id)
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
            await Task.CompletedTask; // Xóa 2 dòng này khi viết thật
            throw new AppException(501, "Chức năng chưa làm.");
        }

        public async Task UpdateBarberAsync(int id, BarberRequest request)
        {
            await Task.CompletedTask; // Xóa 2 dòng này khi viết thật
            throw new AppException(501, "Chức năng chưa làm.");
        }

        public async Task DeleteBarberAsync(int id)
        {
            await Task.CompletedTask; // Xóa 2 dòng này khi viết thật
            throw new AppException(501, "Chức năng chưa làm.");
        }
    }
}
