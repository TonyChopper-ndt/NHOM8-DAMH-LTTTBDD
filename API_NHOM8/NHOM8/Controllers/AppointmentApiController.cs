using Microsoft.AspNetCore.Mvc;
using NHOM8.Models;
using NHOM8.Repositories;

namespace NHOM8.Controllers
{
    [Route("api/[controller]")]
    [ApiController]
    public class AppointmentApiController : ControllerBase
    {
        private readonly IAppointmentRepository _repo;

        public AppointmentApiController(IAppointmentRepository repository)
        {
            _repo = repository;
        }

        // GET: api/AppointmentApi/slots?barberId=2&serviceId=3&date=2026-12-28
        [HttpGet("slots")]
        public async Task<IActionResult> GetSlots([FromQuery] int barberId, [FromQuery] int serviceId, [FromQuery] DateTime date)
        {
            try
            {
                var slots = await _repo.GetSlotsAsync(barberId, serviceId, date);
                return Ok(slots);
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

        // POST: api/AppointmentApi
        [HttpPost]
        public async Task<IActionResult> AddAppointment([FromBody] BookingRequest request)
        {
            try
            {
                var appointment = await _repo.AddAsync(request);
                return StatusCode(201, appointment);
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

        // GET: api/AppointmentApi/customer/7
        [HttpGet("customer/{customerId:int}")]
        public async Task<IActionResult> GetByCustomer(int customerId)
        {
            try
            {
                var appointments = await _repo.GetByCustomerAsync(customerId);
                return Ok(appointments);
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

        // PUT: api/AppointmentApi/21/cancel?customerId=7
        [HttpPut("{appointmentId:int}/cancel")]
        public async Task<IActionResult> Cancel(int appointmentId, [FromQuery] int customerId)
        {
            try
            {
                await _repo.CancelAsync(appointmentId, customerId);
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
