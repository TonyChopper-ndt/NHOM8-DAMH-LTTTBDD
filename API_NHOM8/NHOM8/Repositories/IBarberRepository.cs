using NHOM8.Models;

namespace NHOM8.Repositories
{
    public interface IBarberRepository
    {
        Task<IEnumerable<BarberInfo>> GetBarbersAsync(string? search = null, string? sort = null);
        Task<BarberInfo?> GetBarberByIdAsync(int id);
        Task<BarberInfo> AddBarberAsync(BarberRequest request);
        Task UpdateBarberAsync(int id, BarberRequest request);
        Task DeleteBarberAsync(int id);
    }
}
