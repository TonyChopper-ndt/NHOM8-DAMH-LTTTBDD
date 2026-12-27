using Microsoft.EntityFrameworkCore;
using NHOM8.Models;

namespace NHOM8.Repositories
{
    public class AuthRepository : IAuthRepository
    {
        private readonly ApplicationDbContext _context;

        public AuthRepository(ApplicationDbContext context)
        {
            _context = context;
        }

        public async Task<UserInfo> RegisterAsync(RegisterRequest request)
        {
            const string usedPhone = "Số điện thoại này đã được dùng.";
            if (await _context.Users.AnyAsync(u => u.Phone == request.Phone))
                throw new AppException(409, usedPhone);

            var user = new User
            {
                FullName = request.FullName.Trim(),
                Phone = request.Phone,
                PasswordHash = BCrypt.Net.BCrypt.HashPassword(request.Password),
                Role = UserRole.Customer // đăng ký luôn là khách
            };
            _context.Users.Add(user);
            try
            {
                await _context.SaveChangesAsync();
            }
            catch (DbUpdateException)
            {
                // Hai người đăng ký cùng một số cùng lúc
                throw new AppException(409, usedPhone);
            }

            return new UserInfo { Id = user.Id, FullName = user.FullName, Role = user.Role };
        }

        public async Task<UserInfo?> LoginAsync(LoginRequest request)
        {
            var user = await _context.Users.FirstOrDefaultAsync(u => u.Phone == request.Phone);
            if (user == null || !BCrypt.Net.BCrypt.Verify(request.Password, user.PasswordHash))
                return null;

            return new UserInfo { Id = user.Id, FullName = user.FullName, Role = user.Role };
        }
    }
}
