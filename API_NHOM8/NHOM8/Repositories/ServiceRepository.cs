using Microsoft.EntityFrameworkCore;
using NHOM8.Models;

namespace NHOM8.Repositories
{
    public class ServiceRepository : IServiceRepository
    {
        private readonly ApplicationDbContext _context;

        public ServiceRepository(ApplicationDbContext context)
        {
            _context = context;
        }

        public async Task<IEnumerable<Service>> GetServicesAsync(string? search = null, string? sort = null)
        {
            // Chưa làm: tìm theo search, sắp xếp theo sort
            return await _context.Services.OrderBy(s => s.Id).ToListAsync();
        }

        public async Task<Service?> GetServiceByIdAsync(int id)
        {
            return await _context.Services.FirstOrDefaultAsync(s => s.Id == id);
        }

        public async Task<Service> AddServiceAsync(Service service)
        {
            await Task.CompletedTask; // Xóa 2 dòng này khi viết thật
            throw new AppException(501, "Chức năng chưa làm.");
        }

        public async Task UpdateServiceAsync(Service service)
        {
            await Task.CompletedTask; // Xóa 2 dòng này khi viết thật
            throw new AppException(501, "Chức năng chưa làm.");
        }

        public async Task DeleteServiceAsync(int id)
        {
            await Task.CompletedTask; // Xóa 2 dòng này khi viết thật
            throw new AppException(501, "Chức năng chưa làm.");
        }
    }
}
