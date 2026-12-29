using Microsoft.AspNetCore.Mvc;
using NHOM8.Models;
using NHOM8.Repositories;

namespace NHOM8.Controllers
{
    [Route("api/[controller]")]
    [ApiController]
    public class BarberScheduleApiController : ControllerBase
    {
        private readonly IBarberScheduleRepository _repo;

        public BarberScheduleApiController(IBarberScheduleRepository repository)
        {
            _repo = repository;
        }

        // GET: api/BarberScheduleApi/barber/2
        [HttpGet("barber/{barberId:int}")]
        public async Task<IActionResult> GetToday(int barberId)
        {
            try
            {
                var appointments = await _repo.GetTodayByBarberAsync(barberId);
                return Ok(appointments);
            }
            catch (AppException ex) { return StatusCode(ex.StatusCode, new { message = ex.Message }); }
            catch (Exception) { return StatusCode(500, new { message = "Máy chủ gặp lỗi, vui lòng thử lại." }); }
        }

        // PUT: api/BarberScheduleApi/7/cutting?barberId=2
        [HttpPut("{appointmentId:int}/cutting")]
        public async Task<IActionResult> StartCutting(int appointmentId, [FromQuery] int barberId)
        {
            try
            {
                await _repo.StartCuttingAsync(appointmentId, barberId);
                return NoContent();
            }
            catch (AppException ex) { return StatusCode(ex.StatusCode, new { message = ex.Message }); }
            catch (Exception) { return StatusCode(500, new { message = "Máy chủ gặp lỗi, vui lòng thử lại." }); }
        }

        // PUT: api/BarberScheduleApi/7/done?barberId=2
        [HttpPut("{appointmentId:int}/done")]
        public async Task<IActionResult> FinishCutting(int appointmentId, [FromQuery] int barberId)
        {
            try
            {
                await _repo.FinishCuttingAsync(appointmentId, barberId);
                return NoContent();
            }
            catch (AppException ex) { return StatusCode(ex.StatusCode, new { message = ex.Message }); }
            catch (Exception) { return StatusCode(500, new { message = "Máy chủ gặp lỗi, vui lòng thử lại." }); }
        }
    }
}
