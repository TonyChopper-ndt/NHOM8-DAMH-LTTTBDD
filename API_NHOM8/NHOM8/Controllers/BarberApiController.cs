using Microsoft.AspNetCore.Mvc;
using NHOM8.Models;
using NHOM8.Repositories;

namespace NHOM8.Controllers
{
    [Route("api/[controller]")]
    [ApiController]
    public class BarberApiController : ControllerBase
    {
        private readonly IBarberRepository _repo;

        public BarberApiController(IBarberRepository repository)
        {
            _repo = repository;
        }

        // GET: api/BarberApi?search=...&sort=name_asc|name_desc
        [HttpGet]
        public async Task<IActionResult> GetBarbers([FromQuery] string? search = null, [FromQuery] string? sort = null)
        {
            try
            {
                var barbers = await _repo.GetBarbersAsync(search, sort);
                return Ok(barbers);
            }
            catch (AppException ex)
            {
                return StatusCode(ex.StatusCode, new { message = ex.Message });
            }
            catch (Exception)
            {
                return StatusCode(500, new { message = "Máy chủ gặp lỗi, vui lòng thử lại." });
            }
        }

        // GET: api/BarberApi/3
        [HttpGet("{id:int}")]
        public async Task<IActionResult> GetBarberById(int id)
        {
            try
            {
                var barber = await _repo.GetBarberByIdAsync(id);
                if (barber == null)
                    return NotFound(new { message = "Không tìm thấy thợ." });
                return Ok(barber);
            }
            catch (AppException ex)
            {
                return StatusCode(ex.StatusCode, new { message = ex.Message });
            }
            catch (Exception)
            {
                return StatusCode(500, new { message = "Máy chủ gặp lỗi, vui lòng thử lại." });
            }
        }

        // POST: api/BarberApi
        [HttpPost]
        public async Task<IActionResult> AddBarber([FromBody] BarberRequest request)
        {
            // TODO: viết phần này (xem đoạn mẫu trong file chia việc), xóa 2 dòng dưới
            await Task.CompletedTask;
            return StatusCode(501, new { message = "Chức năng chưa làm." });
        }

        // PUT: api/BarberApi/3
        [HttpPut("{id:int}")]
        public async Task<IActionResult> UpdateBarber(int id, [FromBody] BarberRequest request)
        {
            // TODO: viết phần này (xem đoạn mẫu trong file chia việc), xóa 2 dòng dưới
            await Task.CompletedTask;
            return StatusCode(501, new { message = "Chức năng chưa làm." });
        }

        // DELETE: api/BarberApi/3
        [HttpDelete("{id:int}")]
        public async Task<IActionResult> DeleteBarber(int id)
        {
            // TODO: viết phần này (xem đoạn mẫu trong file chia việc), xóa 2 dòng dưới
            await Task.CompletedTask;
            return StatusCode(501, new { message = "Chức năng chưa làm." });
        }
    }
}
