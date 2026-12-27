using System.ComponentModel.DataAnnotations;
using System.ComponentModel.DataAnnotations.Schema;

namespace NHOM8.Models
{
    public class Appointment
    {
        public int Id { get; set; }

        public int CustomerId { get; set; }
        public int BarberId { get; set; }
        public int ServiceId { get; set; }

        [Column(TypeName = "datetime2(0)")]
        public DateTime StartTime { get; set; }

        [Column(TypeName = "datetime2(0)")]
        public DateTime EndTime { get; set; }

        // Giá lúc đặt
        [Column(TypeName = "decimal(18,0)")]
        public decimal Price { get; set; }

        [StringLength(100)]
        public string? HairStyle { get; set; }

        [Column(TypeName = "varchar(10)")]
        public string Status { get; set; } = AppointmentStatus.Booked;

        public User? Customer { get; set; }
        public User? Barber { get; set; }
        public Service? Service { get; set; }

        // Có giá trị khi lịch đã thu tiền
        public Payment? Payment { get; set; }
    }
}
