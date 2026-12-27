using Microsoft.AspNetCore.Mvc;
using NHOM8.Models;
using NHOM8.Repositories;

namespace NHOM8.Controllers
{
    [Route("api/[controller]")]
    [ApiController]
    public class ServiceApiController : ControllerBase
    {
        private readonly IServiceRepository _repo;

        public ServiceApiController(IServiceRepository repository)
        {
            _repo = repository;
        }

        // GET: api/ServiceApi?search=...&sort=name|price_asc|price_desc
        [HttpGet]
        public async Task<IActionResult> GetServices([FromQuery] string? search = null, [FromQuery] string? sort = null)
        {
            try
            {
                var services = await _repo.GetServicesAsync(search, sort);
                return Ok(services);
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

        // GET: api/ServiceApi/3
        [HttpGet("{id:int}")]
        public async Task<IActionResult> GetServiceById(int id)
        {
            try
            {
                var service = await _repo.GetServiceByIdAsync(id);
                if (service == null)
                    return NotFound(new { message = "Không tìm thấy dịch vụ." });
                return Ok(service);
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

        // POST: api/ServiceApi
        [HttpPost]
        public async Task<IActionResult> AddService([FromBody] Service service)
        {
            try
            {
                var created = await _repo.AddServiceAsync(service);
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

        // PUT: api/ServiceApi/3
        [HttpPut("{id:int}")]
        public async Task<IActionResult> UpdateService(int id, [FromBody] Service service)
        {
            try
            {
                if (id != service.Id)
                    return BadRequest(new { message = "Dữ liệu gửi lên không đúng." });
                await _repo.UpdateServiceAsync(service);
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

        // DELETE: api/ServiceApi/3
        [HttpDelete("{id:int}")]
        public async Task<IActionResult> DeleteService(int id)
        {
            try
            {
                await _repo.DeleteServiceAsync(id);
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
