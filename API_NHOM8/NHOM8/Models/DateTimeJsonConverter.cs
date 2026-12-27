using System.Globalization;
using System.Text.Json;
using System.Text.Json.Serialization;

namespace NHOM8.Models
{
    // Ngày giờ luôn ghi dạng 2026-12-28T15:00:00 (giờ máy chạy API, không Z, không +07:00)
    public class DateTimeJsonConverter : JsonConverter<DateTime>
    {
        public override DateTime Read(ref Utf8JsonReader reader, Type typeToConvert, JsonSerializerOptions options)
        {
            var value = reader.GetDateTime();
            return value.Kind == DateTimeKind.Utc ? value.ToLocalTime() : value;
        }

        public override void Write(Utf8JsonWriter writer, DateTime value, JsonSerializerOptions options)
        {
            writer.WriteStringValue(value.ToString("yyyy-MM-ddTHH:mm:ss", CultureInfo.InvariantCulture));
        }
    }
}
