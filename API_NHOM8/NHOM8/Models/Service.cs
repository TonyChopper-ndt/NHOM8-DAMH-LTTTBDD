using System.ComponentModel.DataAnnotations;
using System.ComponentModel.DataAnnotations.Schema;

namespace NHOM8.Models
{
    public class Service
    {
        public int Id { get; set; }

        [Required(ErrorMessage = "Tên dịch vụ không được để trống.")]
        [StringLength(100, ErrorMessage = "Tên dịch vụ tối đa 100 ký tự.")]
        public string Name { get; set; } = "";

        [Range(typeof(decimal), "1", "100000000", ParseLimitsInInvariantCulture = true,
            ErrorMessage = "Giá phải lớn hơn 0.")]
        [Column(TypeName = "decimal(18,0)")]
        public decimal Price { get; set; }

        [Range(10, 240, ErrorMessage = "Thời lượng phải từ 10 đến 240 phút.")]
        public int DurationMinutes { get; set; }

        [StringLength(300, ErrorMessage = "Mô tả tối đa 300 ký tự.")]
        public string? Description { get; set; }
    }
}
