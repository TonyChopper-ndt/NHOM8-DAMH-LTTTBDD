using System.Text.Json.Serialization;
using Microsoft.AspNetCore.Mvc;
using Microsoft.EntityFrameworkCore;
using NHOM8.Models;
using NHOM8.Repositories;

var builder = WebApplication.CreateBuilder(args);

builder.Services.AddDbContext<ApplicationDbContext>(options =>
    options.UseSqlServer(builder.Configuration.GetConnectionString("DefaultConnection")));

const string badData = "Dữ liệu gửi lên không đúng.";

// Add services to the container.
builder.Services.AddControllers(options =>
    {
        // Tham số trên URL sai dạng (vd date=abc) cũng báo tiếng Việt
        var messages = options.ModelBindingMessageProvider;
        messages.SetAttemptedValueIsInvalidAccessor((value, field) => badData);
        messages.SetNonPropertyAttemptedValueIsInvalidAccessor(value => badData);
        messages.SetValueMustNotBeNullAccessor(value => badData);
    })
    .AddJsonOptions(options =>
    {
        options.JsonSerializerOptions.ReferenceHandler = ReferenceHandler.IgnoreCycles;
        options.JsonSerializerOptions.Converters.Add(new DateTimeJsonConverter());
    })
    .ConfigureApiBehaviorOptions(options =>
    {
        // Dữ liệu sai thì trả {"message": "câu tiếng Việt"}
        options.InvalidModelStateResponseFactory = context =>
        {
            var errors = context.ModelState.Where(x => x.Value!.Errors.Count > 0).ToList();
            var badJson = errors.Any(x => x.Key == "" || x.Key.StartsWith('$'));
            var message = badJson ? badData : errors[0].Value!.Errors[0].ErrorMessage;
            return new BadRequestObjectResult(new { message });
        };
    });

builder.Services.AddScoped<IAuthRepository, AuthRepository>();
builder.Services.AddScoped<IAppointmentRepository, AppointmentRepository>();
builder.Services.AddScoped<ICashierRepository, CashierRepository>();
builder.Services.AddScoped<IBarberScheduleRepository, BarberScheduleRepository>();
builder.Services.AddScoped<IServiceRepository, ServiceRepository>();
builder.Services.AddScoped<IBarberRepository, BarberRepository>();

builder.Services.AddEndpointsApiExplorer();
builder.Services.AddSwaggerGen();

// Configure CORS
builder.Services.AddCors(options =>
{
    options.AddPolicy(name: "MyAllowOrigins", policy =>
    {
        policy.AllowAnyOrigin()
              .AllowAnyHeader()
              .AllowAnyMethod();
    });
});

var app = builder.Build();

if (!app.Environment.IsDevelopment())
{
    app.UseExceptionHandler("/error");
    app.UseHsts();
    app.UseHttpsRedirection();
}
else
{
    app.UseSwagger();
    app.UseSwaggerUI();
}

app.UseCors("MyAllowOrigins");

app.UseAuthorization();

app.MapControllers();

// Thêm dữ liệu mẫu. Chưa có CSDL thì API vẫn mở.
try
{
    await SeedData.RunAsync(app.Services);
}
catch (Exception ex)
{
    Console.WriteLine("Chưa có CSDL, hãy chạy Update-Database");
    Console.WriteLine(ex.Message);
}

app.Run();
