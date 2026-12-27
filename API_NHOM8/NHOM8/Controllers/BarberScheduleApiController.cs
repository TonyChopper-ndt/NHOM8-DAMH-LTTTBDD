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
            // TODO: viết phần này (xem đoạn mẫu trong file chia việc), xóa 2 dòng dưới
            await Task.CompletedTask;
            return StatusCode(501, new { message = "Chức năng chưa làm." });
        }

        // PUT: api/BarberScheduleApi/7/cutting?barberId=2
        [HttpPut("{appointmentId:int}/cutting")]
        public async Task<IActionResult> StartCutting(int appointmentId, [FromQuery] int barberId)
        {
            // TODO: viết phần này (xem đoạn mẫu trong file chia việc), xóa 2 dòng dưới
            await Task.CompletedTask;
            return StatusCode(501, new { message = "Chức năng chưa làm." });
        }

        // PUT: api/BarberScheduleApi/7/done?barberId=2
        [HttpPut("{appointmentId:int}/done")]
        public async Task<IActionResult> FinishCutting(int appointmentId, [FromQuery] int barberId)
        {
            // TODO: viết phần này (xem đoạn mẫu trong file chia việc), xóa 2 dòng dưới
            await Task.CompletedTask;
            return StatusCode(501, new { message = "Chức năng chưa làm." });
        }
    }
}
