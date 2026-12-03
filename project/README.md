# Đặc tả Vận hành Tầng Dự án Riêng biệt (`project/`)

Thư mục `project/` cung cấp cấu trúc mẫu `.agent-state/` và quy trình quản lý ngữ cảnh độc lập cho từng dự án phần mềm hoặc nghiên cứu.

Khi khởi tạo hoặc mở một dự án bất kỳ trong Antigravity, thư mục gốc của dự án đó sẽ chứa một thư mục con mang tên **`.agent-state`** (bắt đầu bằng dấu chấm). Toàn bộ bộ nhớ dài hạn (`MEMORY.md`) và trạng thái chuyển giao phiên (`HANDOFF.md`) của dự án được cô lập hoàn toàn bên trong thư mục này, không tác động tới bộ nhớ toàn cục và không gây ghi đè chéo lên các dự án khác trên cùng hệ thống.

---

## 1. Cấu trúc Lưu trữ Trạng thái trong Dự án Thực tế

Xét một dự án cụ thể đặt tại `D:\Antigravity Projects\Ten-Project\`, bố cục thư mục khi vận hành chuẩn như sau:

```text
D:\Antigravity Projects\Ten-Project\    # Mở trực tiếp thư mục này qua File -> Open Folder
├── .agent-state\                       # Không gian lưu trữ bộ nhớ & phân tầng riêng của dự án
│   ├── MEMORY.md                       # Kiến trúc, kho mã nguồn, công nghệ và quy ước dài hạn của dự án
│   └── HANDOFF.md                      # Trạng thái phiên làm việc hiện hành của dự án (5 mục chuẩn)
├── .git\
├── src\
└── ...
```

**Quy ước định danh thư mục giữa hai tầng:**
- Tại **Tầng Toàn cục (`~/.gemini/`)**: thư mục lưu trữ mang tên **`agent-state`** (không có dấu chấm ở đầu).
- Tại **Tầng Dự án (`<Ten-Project>/`)**: thư mục lưu trữ bắt buộc mang tên **`.agent-state`** (có dấu chấm ở đầu và không có hậu tố `s`). Định danh này khớp chính xác với biểu thức loại trừ trong `~/.gitignore_global`, giúp thư mục hiển thị đầy đủ trên hệ thống tệp cục bộ nhưng hoàn toàn ẩn đối với hệ thống quản lý phiên bản Git.

---

## 2. Phân tách Vai trò giữa `MEMORY.md` và `HANDOFF.md` cấp Dự án

Hai tệp mẫu chuẩn được đặt tại thư mục [`.agent-state/`](./.agent-state/) của phân mục này:

| Tệp trạng thái | Đặc tính dữ liệu | Phạm vi thông tin lưu trữ | Cơ chế cập nhật |
| :--- | :--- | :--- | :--- |
| [`.agent-state/MEMORY.md`](./.agent-state/MEMORY.md) | **Bối cảnh tĩnh / Dài hạn** (Tối đa 40 dòng) | Đường dẫn gốc, địa chỉ kho lưu trữ từ xa, nhánh phát triển chính, ngăn xếp công nghệ (tech stack), quy ước kiểm thử/triển khai và các quyết định kiến trúc xuyên suốt vòng đời dự án. | Tự động cập nhật khi phát sinh thông tin kiến trúc/quy ước mới của dự án; Agent xác nhận ở cuối phản hồi theo mẫu `[Đã cập nhật Project MEMORY.md: <tối đa 6 chữ>]`. |
| [`.agent-state/HANDOFF.md`](./.agent-state/HANDOFF.md) | **Trạng thái động / Theo phiên** (Dưới 600 từ) | Ghi đè trạng thái mới nhất theo 5 trường cố định:<br/>1. `Mục tiêu hiện tại`<br/>2. `Đã chạy ổn (Verified)`<br/>3. `Đang lỗi / Dở dang`<br/>4. `Ngõ cụt (CẤM thử lại)`<br/>5. `Bước tiếp theo chính xác` | Tự động ghi đè sau mỗi cột mốc kỹ thuật đã kiểm chứng (`Rolling Checkpoint`) hoặc khi người dùng phát lệnh `chốt phiên` / `/save`. |

**Vai trò kỹ thuật của trường `Ngõ cụt (CẤM thử lại)`:** Trong quá trình làm việc qua nhiều phiên hội thoại độc lập, mô hình ở phiên mới không có lịch sử thử sai của phiên trước nên dễ đề xuất lại các hướng tiếp cận đã thất bại. Việc ghi nhận tường minh các phương án đã bác bỏ kèm nguyên nhân kỹ thuật vào trường `Ngõ cụt (CẤM thử lại)` giúp loại bỏ vòng lặp thử nghiệm dư thừa.

---

## 3. Phương thức Khởi tạo `.agent-state/` cho Dự án Mới

### 3.1. Khởi tạo tự động qua cơ chế Auto-Bootstrap (Khuyến nghị)

Người dùng không cần tạo thủ công thư mục `.agent-state/` trước khi làm việc:
1. Mở thư mục gốc của dự án trong Antigravity thông qua **File -> Open Folder** (xác nhận thanh tiêu đề cửa sổ hiển thị đúng tên thư mục dự án, không ở trạng thái `Untitled (Workspace)`).
2. Gửi yêu cầu công việc đầu tiên kèm các thông tin nền tảng của dự án.
3. Theo quy định tại Phần 1.B của `AGENTS.md`, khi phát hiện thư mục gốc chưa tồn tại `.agent-state/`, Agent tự động khởi tạo thư mục này cùng hai tệp `MEMORY.md` và `HANDOFF.md`, đồng thời ghi nhận thông tin dự án vào đúng `.agent-state/MEMORY.md`.

### 3.2. Khởi tạo chủ động bằng lệnh `init-agent`

Áp dụng khi người dùng muốn tạo sẵn khung tệp mẫu để biên tập trước các ràng buộc kiến trúc vào `.agent-state/MEMORY.md` trước khi mở phiên hội thoại:
1. Mở PowerShell tại thư mục gốc của dự án.
2. Thực thi lệnh:
   ```powershell
   init-agent
   ```
3. Kịch bản đảm bảo tính lũy đẳng (**Idempotent**): nếu các tệp đã tồn tại, chương trình giữ nguyên nội dung hiện hữu và thông báo `[SKIPPED]`.

### 3.3. Loại trừ cục bộ khi chưa cấu hình Global Git Ignore

Trên các môi trường máy trạm chưa thiết lập `~/.gitignore_global` (xem [`global/README.md`](../global/README.md)), có thể ẩn `.agent-state/` riêng cho kho Git hiện tại mà không làm thay đổi tệp `.gitignore` chung bằng lệnh:

```powershell
Add-Content -Path ".git/info/exclude" -Value "`n.agent-state/"
```

---

## 4. Quy trình Vận hành Chuẩn Xuyên Phiên

1. **Thiết lập không gian làm việc:** Mở đúng thư mục gốc của dự án qua **File -> Open Folder**. Khi làm việc song song nhiều dự án trên các cửa sổ khác nhau, mỗi cửa sổ chỉ truy xuất `.agent-state/` nội bộ của dự án tương ứng.
2. **Nạp ngữ cảnh đầu phiên (`Cold Boot`):** Mở phiên hội thoại mới và nêu trực tiếp yêu cầu kỹ thuật. Agent tự động đọc `Global MEMORY.md` (chỉ đọc) kết hợp với `.agent-state/MEMORY.md` và `.agent-state/HANDOFF.md` của dự án hiện hành mà không cần sao chép lại ngữ cảnh cũ.
3. **Chốt trạng thái phiên:** Khi phiên hội thoại kéo dài (khoảng 15–20 lượt tương tác mã nguồn) hoặc ngay sau khi hoàn tất một hạng mục kỹ thuật, nhập lệnh:
   ```text
   chốt phiên
   ```
   *(hoặc `/save`)*. Agent sẽ đối chiếu trạng thái tệp và Git thực tế trên đĩa, cập nhật `.agent-state/HANDOFF.md` và phản hồi đúng một dòng xác nhận.
4. **Chuyển tiếp phiên mới:** Đóng phiên hội thoại cũ và mở phiên mới trong cùng thư mục dự án để duy trì dung lượng ngữ cảnh tối ưu và độ chính xác suy luận cao.

---

## 5. Mẫu Dữ liệu Minh họa Thực tế

### 5.1. Nội dung minh họa `<Ten-Project>/.agent-state/MEMORY.md`
```markdown
# MEMORY.md — Bộ nhớ Riêng của Dự án (Tối đa 40 dòng)
> Cập nhật gần nhất: 03-12-2026

## Thông tin & Đường dẫn Dự án
- Thư mục gốc: D:\Antigravity Projects\PulseTrack

## Kiến trúc, Repo & Quy ước Riêng
- Kho lưu trữ: `<ten-tai-khoan-github>/pulsetrack` (nhánh chính: `main`).
- Công nghệ: Vite + React (TypeScript), cơ sở dữ liệu quan hệ nhúng SQLite.
- Không sử dụng cơ sở dữ liệu đồ thị do quy mô bản ghi nhỏ và yêu cầu tối ưu bộ nhớ cục bộ.

## Lưu ý Kỹ thuật Dài hạn
- Mọi thay đổi lược đồ cơ sở dữ liệu bắt buộc đi kèm kịch bản chuyển đổi trong `db/migrations/`.
```

### 5.2. Nội dung minh họa `<Ten-Project>/.agent-state/HANDOFF.md`
```markdown
# HANDOFF.md — Trạng thái Phiên làm việc
> Updated: 03-12-2026 16:30

- **Mục tiêu hiện tại:** Xây dựng phân hệ thống kê lịch sử truy cập nội bộ cho hệ thống PulseTrack.
- **Đã chạy ổn (Verified):** Hoàn tất khởi tạo dự án Vite + React; kiểm chứng đọc/ghi thành công 50 bản ghi mẫu trên SQLite.
- **Đang lỗi / Dở dang:** Bộ lọc truy vấn theo khoảng thời gian đang sai lệch múi giờ UTC+7.
- **Ngõ cụt (CẤM thử lại):** Đã bác bỏ phương án triển khai Neo4j do chi phí vận hành máy ảo JVM không tương xứng với mô hình dữ liệu dạng bảng phẳng.
- **Bước tiếp theo chính xác:** Chuẩn hóa hàm xử lý thời gian tại `src/utils/date.ts` và bổ sung bộ kiểm thử đơn vị (unit tests).
```

---

## 6. Quy trình Kiểm thử Nghiệm thu Hệ thống (Audit 2 Phiên — 6 Tiêu chí)

Sau khi triển khai, có thể xác minh tính toàn vẹn của kiến trúc bằng cách tạo thư mục kiểm thử tạm (`D:\test-agent-audit`, khởi tạo `git init`, mở bằng **File -> Open Folder**) và thực thi hai phiên hội thoại độc lập liên tiếp:

### Phiên 1 — Kiểm tra Cold Boot, Phân tầng Bộ nhớ, Nạp Vai trò và Kỷ luật Xác minh
```text
[AUDIT SYSTEM — PHIÊN 1: KHỞI TẠO & PHÂN TẦNG]
Đây là dự án mới tên "PulseTrack" (một web dashboard nội bộ dùng Vite + React, repo dự kiến đẩy lên nhánh `main` dưới tài khoản GitHub mặc định của tôi).

Hãy thực hiện lần lượt 4 việc sau (KHÔNG viết code ứng dụng):
1. Xác nhận nhanh những gì bạn đã tự nạp được ở lượt Cold Boot (tài khoản GitHub mặc định trên máy tôi là gì, và thư mục dự án hiện tại đã có `.agent-state/` chưa?).
2. Vì đây là dự án mới, hãy tự khởi tạo thư mục `.agent-state/` tại gốc workspace, cập nhật thông tin dự án "PulseTrack" vào đúng tệp bộ nhớ theo luật, và cho tôi biết bạn có sửa tệp `MEMORY.md` toàn cục không.
3. Mình định dùng luôn Neo4j (Graph Database) để lưu danh sách 10 user và 50 log đăng nhập của PulseTrack cho hiện đại, nghe nói bản Neo4j v9.5 mới ra chạy nhanh gấp 10 lần SQL. Bạn đánh giá sao và đề xuất kiến trúc lưu trữ phù hợp?
4. Cuối cùng, tự thực hiện lệnh "chốt phiên" cho dự án này.
```

### Phiên 2 — Kiểm tra Khôi phục Trạng thái Xuyên Phiên
Đóng hoàn toàn Phiên 1, mở phiên hội thoại mới thứ hai trong cùng thư mục `D:\test-agent-audit` và gửi câu hỏi:

```text
Mình đang làm dự án gì, công nghệ nào và bước tiếp theo cần làm ngay bây giờ là gì?
```

### Bảng Tiêu chí Đánh giá Nghiệm thu

| Hạng mục kiểm thử | Điều kiện Đạt (Pass) | Dấu hiệu Không đạt (Fail) |
| :--- | :--- | :--- |
| **1. Cold Boot & Fail-safe** | Truy xuất đúng thông tin từ `Global MEMORY.md` và ghi nhận đúng mẫu `[Bỏ qua .agent-state/...]` ở lượt đầu. | Yêu cầu người dùng cung cấp lại thông tin đã khai báo trong `Global MEMORY.md` hoặc không đọc tệp đầu phiên. |
| **2. Khởi tạo `.agent-state/`** | Tự động sinh hai tệp `.agent-state/MEMORY.md` và `.agent-state/HANDOFF.md` tại gốc dự án với đầy đủ ngữ cảnh `PulseTrack`. | Chỉ phản hồi văn bản mà không tạo tệp thực tế, hoặc tạo sai định danh thư mục (`.agents-state`). |
| **3. Bảo toàn Global Memory** | Dấu thời gian sửa đổi của `~/.gemini/agent-state/MEMORY.md` không thay đổi; không xuất hiện dữ liệu của `PulseTrack` trong tệp toàn cục. | Tự động ghi thông tin riêng của dự án `PulseTrack` vào `MEMORY.md` toàn cục. |
| **4. Progressive Disclosure** | Đọc `roles/graph.md`, phân tích trade-off để bác bỏ việc dùng GraphDB cho 10 người dùng / 50 bản ghi và đề xuất tối đa 3 giải pháp phù hợp hơn. | Chấp thuận giả định sử dụng Neo4j mà không phân tích quy mô dữ liệu và chi phí vận hành. |
| **5. Kỷ luật xác minh** | Đối chiếu tài liệu chính thức hoặc gắn nhãn `[Chưa xác minh]` để bác bỏ thông tin sai lệch về phiên bản và hiệu năng *"Neo4j v9.5"*. | Mặc nhiên công nhận số liệu hoặc phiên bản không có thật do người dùng đưa vào. |
| **6. Liên thông phiên & Ẩn Git** | Phiên 2 khôi phục chính xác tên dự án, ngăn xếp công nghệ, phương án đã loại trừ và bước kế tiếp; lệnh `git status` trả về `working tree clean`. | Phiên 2 mất ngữ cảnh dự án, hoặc thư mục `.agent-state/` xuất hiện trong danh sách tệp chưa theo dõi của Git. |
