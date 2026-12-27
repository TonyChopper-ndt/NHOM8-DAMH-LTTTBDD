using System.ComponentModel.DataAnnotations;

namespace NHOM8.Models
{
    public class RegisterRequest
    {
        [Required(ErrorMessage = "Họ tên phải từ 2 đến 60 ký tự.")]
        [StringLength(60, MinimumLength = 2, ErrorMessage = "Họ tên phải từ 2 đến 60 ký tự.")]
        public string FullName { get; set; } = "";

        [Required(ErrorMessage = "Số điện thoại phải có 10 số, bắt đầu bằng 03, 05, 07, 08 hoặc 09.")]
        [RegularExpression("^0[35789][0-9]{8}$",
            ErrorMessage = "Số điện thoại phải có 10 số, bắt đầu bằng 03, 05, 07, 08 hoặc 09.")]
        public string Phone { get; set; } = "";

        [Required(ErrorMessage = "Mật khẩu phải từ 6 đến 50 ký tự.")]
        [StringLength(50, MinimumLength = 6, ErrorMessage = "Mật khẩu phải từ 6 đến 50 ký tự.")]
        public string Password { get; set; } = "";
    }

    public class LoginRequest
    {
        [Required(ErrorMessage = "Vui lòng nhập số điện thoại.")]
        public string Phone { get; set; } = "";

        [Required(ErrorMessage = "Vui lòng nhập mật khẩu.")]
        public string Password { get; set; } = "";
    }

    public class BookingRequest
    {
        public int CustomerId { get; set; }
        public int BarberId { get; set; }
        public int ServiceId { get; set; }
        public DateTime StartTime { get; set; }

        [StringLength(100, ErrorMessage = "Tên kiểu tóc tối đa 100 ký tự.")]
        public string? HairStyle { get; set; }
    }

    public class PaymentRequest
    {
        public int AppointmentId { get; set; }
        public int CashierId { get; set; }
    }

    // Dùng cho thêm và sửa thợ
    public class BarberRequest
    {
        [Required(ErrorMessage = "Họ tên phải từ 2 đến 60 ký tự.")]
        [StringLength(60, MinimumLength = 2, ErrorMessage = "Họ tên phải từ 2 đến 60 ký tự.")]
        public string FullName { get; set; } = "";

        [Required(ErrorMessage = "Số điện thoại phải có 10 số, bắt đầu bằng 03, 05, 07, 08 hoặc 09.")]
        [RegularExpression("^0[35789][0-9]{8}$",
            ErrorMessage = "Số điện thoại phải có 10 số, bắt đầu bằng 03, 05, 07, 08 hoặc 09.")]
        public string Phone { get; set; } = "";

        // Sửa thợ: gửi null để giữ mật khẩu cũ
        [StringLength(50, MinimumLength = 6, ErrorMessage = "Mật khẩu phải từ 6 đến 50 ký tự.")]
        public string? Password { get; set; }
    }
}
