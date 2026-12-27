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
            var query = _context.Services.AsQueryable();

            // Không gửi search thì lấy hết
            if (!string.IsNullOrWhiteSpace(search))
            {
                var keyword = search.Trim();
                query = query.Where(s => s.Name.Contains(keyword));
            }

            query = sort switch
            {
                "name" => query.OrderBy(s => s.Name),
                "price_asc" => query.OrderBy(s => s.Price),
                "price_desc" => query.OrderByDescending(s => s.Price),
                _ => query.OrderBy(s => s.Id)
            };
            return await query.ToListAsync();
        }

        public async Task<Service?> GetServiceByIdAsync(int id)
        {
            return await _context.Services.FirstOrDefaultAsync(s => s.Id == id);
        }

        public async Task<Service> AddServiceAsync(Service service)
        {
            if (await _context.Services.AnyAsync(s => s.Name == service.Name))
                throw new AppException(409, "Tên dịch vụ này đã có.");

            service.Id = 0; // SQL Server tự tạo mã
            _context.Services.Add(service);
            await _context.SaveChangesAsync();
            return service;
        }

        public async Task UpdateServiceAsync(Service service)
        {
            var item = await _context.Services.FirstOrDefaultAsync(s => s.Id == service.Id);
            if (item == null)
                throw new AppException(404, "Không tìm thấy dịch vụ.");

            // Trùng tên với dịch vụ khác (bỏ qua chính nó)
            if (await _context.Services.AnyAsync(s => s.Name == service.Name && s.Id != service.Id))
                throw new AppException(409, "Tên dịch vụ này đã có.");

            item.Name = service.Name;
            item.Price = service.Price;
            item.DurationMinutes = service.DurationMinutes;
            item.Description = service.Description;
            await _context.SaveChangesAsync();
        }

        public async Task DeleteServiceAsync(int id)
        {
            var item = await _context.Services.FindAsync(id);
            if (item == null)
                throw new AppException(404, "Không tìm thấy dịch vụ.");
            if (await _context.Appointments.AnyAsync(a => a.ServiceId == id))
                throw new AppException(409, "Dịch vụ đã có lịch hẹn nên không xóa được.");

            _context.Services.Remove(item);
            await _context.SaveChangesAsync();
        }
    }
}
