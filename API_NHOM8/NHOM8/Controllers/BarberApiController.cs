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
            try
            {
                var created = await _repo.AddBarberAsync(request);
                return StatusCode(201, created);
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

        // PUT: api/BarberApi/3
        [HttpPut("{id:int}")]
        public async Task<IActionResult> UpdateBarber(int id, [FromBody] BarberRequest request)
        {
            try
            {
                await _repo.UpdateBarberAsync(id, request);
                return NoContent();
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

        // DELETE: api/BarberApi/3
        [HttpDelete("{id:int}")]
        public async Task<IActionResult> DeleteBarber(int id)
        {
            try
            {
                await _repo.DeleteBarberAsync(id);
                return NoContent();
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
    }
}
