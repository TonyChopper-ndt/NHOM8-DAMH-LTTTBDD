using System.ComponentModel.DataAnnotations.Schema;

namespace NHOM8.Models
{
    public class Payment
    {
        public int Id { get; set; }

        public int AppointmentId { get; set; }

        // Người thu
        public int CashierId { get; set; }

        [Column(TypeName = "decimal(18,0)")]
        public decimal Amount { get; set; }

        [Column(TypeName = "datetime2(0)")]
        public DateTime PaidAt { get; set; }

        public Appointment? Appointment { get; set; }
        public User? Cashier { get; set; }
    }
}
