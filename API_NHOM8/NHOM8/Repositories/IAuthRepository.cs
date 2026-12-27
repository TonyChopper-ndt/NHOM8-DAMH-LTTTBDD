using NHOM8.Models;

namespace NHOM8.Repositories
{
    public interface IAuthRepository
    {
        Task<UserInfo> RegisterAsync(RegisterRequest request);
        Task<UserInfo?> LoginAsync(LoginRequest request); // null = sai số hoặc mật khẩu
    }
}
