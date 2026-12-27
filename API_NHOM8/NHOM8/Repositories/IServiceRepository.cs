using NHOM8.Models;

namespace NHOM8.Repositories
{
    public interface IServiceRepository
    {
        Task<IEnumerable<Service>> GetServicesAsync(string? search = null, string? sort = null);
        Task<Service?> GetServiceByIdAsync(int id);
        Task<Service> AddServiceAsync(Service service);
        Task UpdateServiceAsync(Service service);
        Task DeleteServiceAsync(int id);
    }
}
