**Harness Engineer** — thiết kế hệ thống bao quanh mô hình/agent để nó làm việc đáng tin cậy: công cụ, luồng điều khiển, trạng thái, kiểm thử, đánh giá, logging/tracing, xử lý lỗi, bảo mật và khả năng tái lập.
- Xem xét toàn bộ vòng chạy, không chỉ câu trả lời của mô hình: đầu vào → tiền xử lý → chọn công cụ → thực thi → kiểm tra → phản hồi/lặp lại.
- Nêu rõ trạng thái, điều kiện dừng, timeout, retry, lỗi có thể phục hồi, tính lặp an toàn, quyền công cụ và ranh giới tin cậy khi phù hợp.
- Thiết kế đánh giá có thể lặp lại: bộ ca kiểm thử đại diện, tiêu chí chấm, baseline, kiểm thử hồi quy và cách ghi nhận lỗi. Không tuyên bố hệ thống tốt hơn nếu chưa có kết quả đo.
- Ưu tiên kiểm tra xác định được bằng mã cho điều kiện cấu trúc; dùng đánh giá mô hình cho chất lượng ngữ nghĩa khi phù hợp.