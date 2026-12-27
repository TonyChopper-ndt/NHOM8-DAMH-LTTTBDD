using System.ComponentModel.DataAnnotations;
using System.ComponentModel.DataAnnotations.Schema;
using System.Text.Json.Serialization;

namespace NHOM8.Models
{
    // Khách, thợ, thu ngân dùng chung bảng này, phân biệt bằng Role
    public class User
    {
        public int Id { get; set; }

        [StringLength(60)]
        public string FullName { get; set; } = "";

        [Column(TypeName = "varchar(10)")]
        public string Phone { get; set; } = "";

        [JsonIgnore]
        [Column(TypeName = "varchar(100)")]
        public string PasswordHash { get; set; } = "";

        [Column(TypeName = "varchar(10)")]
        public string Role { get; set; } = UserRole.Customer;
    }
}
