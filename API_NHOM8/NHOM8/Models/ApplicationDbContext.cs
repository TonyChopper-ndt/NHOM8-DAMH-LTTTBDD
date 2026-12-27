using Microsoft.EntityFrameworkCore;

namespace NHOM8.Models
{
    public class ApplicationDbContext : DbContext
    {
        public ApplicationDbContext(DbContextOptions<ApplicationDbContext> options) : base(options) { }

        public DbSet<User> Users { get; set; }
        public DbSet<Service> Services { get; set; }
        public DbSet<Appointment> Appointments { get; set; }
        public DbSet<Payment> Payments { get; set; }

        protected override void OnModelCreating(ModelBuilder modelBuilder)
        {
            base.OnModelCreating(modelBuilder);

            // Số điện thoại và tên dịch vụ không được trùng
            modelBuilder.Entity<User>().HasIndex(u => u.Phone).IsUnique();
            modelBuilder.Entity<Service>().HasIndex(s => s.Name).IsUnique();

            modelBuilder.Entity<User>().ToTable(t => t.HasCheckConstraint("CK_Users_Role",
                "[Role] IN ('Customer', 'Barber', 'Cashier')"));

            modelBuilder.Entity<Appointment>().ToTable(t => t.HasCheckConstraint("CK_Appointments_Status",
                "[Status] IN ('Booked', 'Arrived', 'Cutting', 'Done', 'Paid', 'Cancelled')"));

            modelBuilder.Entity<Appointment>()
                .Property(a => a.Status)
                .HasDefaultValue(AppointmentStatus.Booked);

            modelBuilder.Entity<Appointment>().HasIndex(a => new { a.BarberId, a.StartTime });
            modelBuilder.Entity<Payment>().HasIndex(p => p.PaidAt);

            // Restrict: đã có lịch thì không xóa được khách, thợ, dịch vụ
            modelBuilder.Entity<Appointment>()
                .HasOne(a => a.Customer)
                .WithMany()
                .HasForeignKey(a => a.CustomerId)
                .OnDelete(DeleteBehavior.Restrict);

            modelBuilder.Entity<Appointment>()
                .HasOne(a => a.Barber)
                .WithMany()
                .HasForeignKey(a => a.BarberId)
                .OnDelete(DeleteBehavior.Restrict);

            modelBuilder.Entity<Appointment>()
                .HasOne(a => a.Service)
                .WithMany()
                .HasForeignKey(a => a.ServiceId)
                .OnDelete(DeleteBehavior.Restrict);

            // Mỗi lịch chỉ có tối đa một hóa đơn
            modelBuilder.Entity<Payment>()
                .HasOne(p => p.Appointment)
                .WithOne(a => a.Payment)
                .HasForeignKey<Payment>(p => p.AppointmentId)
                .OnDelete(DeleteBehavior.Restrict);

            modelBuilder.Entity<Payment>()
                .HasOne(p => p.Cashier)
                .WithMany()
                .HasForeignKey(p => p.CashierId)
                .OnDelete(DeleteBehavior.Restrict);
        }
    }
}
