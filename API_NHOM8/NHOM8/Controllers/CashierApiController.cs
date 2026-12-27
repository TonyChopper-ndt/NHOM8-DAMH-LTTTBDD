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
            // TODO: viết phần này (xem đoạn mẫu trong file chia việc), xóa 2 dòng dưới
            await Task.CompletedTask;
            return StatusCode(501, new { message = "Chức năng chưa làm." });
        }

        // PUT: api/CashierApi/appointments/6/arrive
        [HttpPut("appointments/{appointmentId:int}/arrive")]
        public async Task<IActionResult> ConfirmArrived(int appointmentId)
        {
            // TODO: viết phần này (xem đoạn mẫu trong file chia việc), xóa 2 dòng dưới
            await Task.CompletedTask;
            return StatusCode(501, new { message = "Chức năng chưa làm." });
        }

        // POST: api/CashierApi/payments
        [HttpPost("payments")]
        public async Task<IActionResult> Pay([FromBody] PaymentRequest request)
        {
            // TODO: viết phần này (xem đoạn mẫu trong file chia việc), xóa 2 dòng dưới
            await Task.CompletedTask;
            return StatusCode(501, new { message = "Chức năng chưa làm." });
        }

        // GET: api/CashierApi/payments/4
        [HttpGet("payments/{paymentId:int}")]
        public async Task<IActionResult> GetInvoice(int paymentId)
        {
            // TODO: viết phần này (xem đoạn mẫu trong file chia việc), xóa 2 dòng dưới
            await Task.CompletedTask;
            return StatusCode(501, new { message = "Chức năng chưa làm." });
        }

        // GET: api/CashierApi/revenue?date=2026-12-27 (bỏ date = hôm nay)
        [HttpGet("revenue")]
        public async Task<IActionResult> GetRevenue([FromQuery] DateTime? date = null)
        {
            // TODO: viết phần này (xem đoạn mẫu trong file chia việc), xóa 2 dòng dưới
            await Task.CompletedTask;
            return StatusCode(501, new { message = "Chức năng chưa làm." });
        }
    }
}
