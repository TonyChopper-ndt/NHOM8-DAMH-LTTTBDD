namespace NHOM8.Models
{
    // Lỗi nghiệp vụ: mã HTTP và câu tiếng Việt để app hiện
    public class AppException : Exception
    {
        public int StatusCode { get; }

        public AppException(int statusCode, string message) : base(message)
        {
            StatusCode = statusCode;
        }
    }
}
