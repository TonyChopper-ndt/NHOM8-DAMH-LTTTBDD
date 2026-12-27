using Microsoft.AspNetCore.Mvc;
using NHOM8.Models;
using NHOM8.Repositories;

namespace NHOM8.Controllers
{
    [Route("api/[controller]")]
    [ApiController]
    public class CashierApiController : ControllerBase
    {
        private readonly ICashierRepository _repo;

        public CashierApiController(ICashierRepository repository)
        {
            _repo = repository;
        }

        // GET: api/CashierApi/appointments?date=2026-12-27 (bỏ date = hôm nay)
        [HttpGet("appointments")]
        public async Task<IActionResult> GetAppointments([FromQuery] DateTime? date = null)
        {
            try
            {
                var appointments = await _repo.GetAppointmentsByDateAsync(date ?? DateTime.Today);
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

        // PUT: api/CashierApi/appointments/6/arrive
        [HttpPut("appointments/{appointmentId:int}/arrive")]
        public async Task<IActionResult> ConfirmArrived(int appointmentId)
        {
            try
            {
                await _repo.ConfirmArrivedAsync(appointmentId);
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

        // POST: api/CashierApi/payments
        [HttpPost("payments")]
        public async Task<IActionResult> Pay([FromBody] PaymentRequest request)
        {
            try
            {
                var invoice = await _repo.PayAsync(request.AppointmentId, request.CashierId);
                return StatusCode(201, invoice);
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

        // GET: api/CashierApi/payments/4
        [HttpGet("payments/{paymentId:int}")]
        public async Task<IActionResult> GetInvoice(int paymentId)
        {
            try
            {
                var invoice = await _repo.GetInvoiceByIdAsync(paymentId);
                if (invoice == null)
                    return NotFound(new { message = "Không tìm thấy hóa đơn." });
                return Ok(invoice);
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

        // GET: api/CashierApi/revenue?date=2026-12-27 (bỏ date = hôm nay)
        [HttpGet("revenue")]
        public async Task<IActionResult> GetRevenue([FromQuery] DateTime? date = null)
        {
            try
            {
                var revenue = await _repo.GetRevenueAsync(date ?? DateTime.Today);
                return Ok(revenue);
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
