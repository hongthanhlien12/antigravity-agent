# Tầng Project (`<Ten-Project>/.agent-state/`) — Bộ nhớ & Phân tầng Riêng cho từng Dự án

Thư mục `project/` chứa khung mẫu `.agent-state/` và hướng dẫn sử dụng dành riêng cho **từng dự án độc lập**.

Khi bạn tạo hoặc mở bất kỳ một project mới nào trong Antigravity, ngay bên trong thư mục gốc của project đó sẽ có một thư mục tên là **`.agent-state`** (có dấu chấm ở đầu). Đó là nơi lưu trữ toàn bộ **bộ nhớ dài hạn (`MEMORY.md`)** và **trạng thái chuyển giao phiên (`HANDOFF.md`)** của **RIÊNG project đó** — tách biệt hoàn toàn với `MEMORY.md` toàn cục cũng như các project khác trên máy.

---

## 1. Hình dung cấu trúc thực tế khi tạo Project mới

Giả sử bạn tạo một project mới tại `D:\Antigravity Projects\MyWebApp\`, cấu trúc bên trong thư mục project sẽ trông như sau:

```text
D:\Antigravity Projects\MyWebApp\       <-- Mở thư mục này bằng File -> Open Folder
├── .agent-state\                       <-- Nơi lưu bộ nhớ & phân tầng của RIÊNG project này (tự ẩn khỏi Git)
│   ├── MEMORY.md                       <-- Kiến trúc, URL repo, stack, quy ước dài hạn riêng của MyWebApp
│   └── HANDOFF.md                      <-- Tiến độ & bàn giao phiên hiện tại riêng của MyWebApp (5 mục)
├── .git\
├── src\
└── README.md / package.json / ...
```

> [!IMPORTANT]
> **Phân biệt tên thư mục giữa 2 tầng để không bao giờ nhầm lẫn:**
> - Ở **Tầng Global (`~/.gemini/`)**: thư mục tên là **`agent-state`** (không có dấu chấm).
> - Ở **Tầng Project riêng (`<Ten-Project>/`)**: thư mục tên là **`.agent-state`** (có dấu chấm ở đầu, và **không có chữ `s`** ở cuối). Nhờ dấu chấm chuẩn này, `~/.gitignore_global` sẽ tự động ẩn `.agent-state/` khỏi mọi lệnh `git status` / `git add` mà bạn vẫn xem và chỉnh sửa trực tiếp được trong File Explorer hoặc Antigravity.

---

## 2. Vai trò của 2 tệp bên trong `.agent-state/` của mỗi Project

Bạn có thể xem khung mẫu gốc ngay tại thư mục [`.agent-state/`](./.agent-state/) của mục này:

| Tệp trong Project | Bản chất | Nội dung lưu trữ của RIÊNG Project đó | Khi nào được cập nhật? |
| :--- | :--- | :--- | :--- |
| [`.agent-state/MEMORY.md`](./.agent-state/MEMORY.md) | **Bối cảnh tĩnh / Dài hạn** (Tối đa 40 dòng) | Đường dẫn gốc dự án, URL repo GitHub, nhánh chính, tech stack, cấu trúc thư mục, quy ước build/deploy và các quyết định kiến trúc xuyên suốt dự án. | Tự động khi bạn cung cấp thông tin kiến trúc/repo mới của dự án (cuối câu Agent báo `[Đã cập nhật Project MEMORY.md: ...]`). |
| [`.agent-state/HANDOFF.md`](./.agent-state/HANDOFF.md) | **Trạng thái động / Theo phiên** (Dưới 600 từ) | Ghi đè trạng thái mới nhất theo đúng **5 mục bắt buộc**:<br/>1. `Mục tiêu hiện tại`<br/>2. `Đã chạy ổn (Verified)`<br/>3. `Đang lỗi / Dở dang`<br/>4. `Ngõ cụt (CẤM thử lại)`<br/>5. `Bước tiếp theo chính xác` | Tự động sau mỗi cột mốc lớn (**Rolling Checkpoint**) hoặc ngay khi bạn gõ lệnh `chốt phiên` (hoặc `/save`). |

### Điểm mạnh của mục `Ngõ cụt (CẤM thử lại)` trong `HANDOFF.md`
Khi đóng phiên chat cũ và mở phiên chat mới, LLM mới thường có xu hướng đề xuất lại đúng cách làm hoặc thư viện đã thử thất bại ở phiên trước. Nhờ mục `Ngõ cụt (CẤM thử lại)`, bằng chứng loại trừ của riêng project đó được truyền thẳng sang phiên mới, ngăn Agent lặp lại sai lầm cũ.

---

## 3. Hai cách tạo `.agent-state/` khi bắt đầu một Project mới

### Cách 1: Để Agent tự nhận diện và tự tạo (Auto-Bootstrap — Khuyến nghị)
Bạn **không cần tạo tay** thư mục `.agent-state/` hay chạy lệnh gì trước:
1. Mở thư mục gốc của project mới trong Antigravity bằng **File → Open Folder** (kiểm tra thanh tiêu đề hiện đúng tên thư mục project, **không** để `Untitled (Workspace)`).
2. Nhắn yêu cầu làm việc đầu tiên kèm thông tin tổng quan của project (ví dụ: *"Đây là dự án API quản lý kho dùng Go + PostgreSQL..."*).
3. Theo luật **Auto-Bootstrap** trong `AGENTS.md`, Agent sẽ thấy project chưa có `.agent-state/`, lập tức tự tạo `.agent-state/MEMORY.md` cùng `.agent-state/HANDOFF.md` ngay tại gốc project và lưu thông tin vào đó (tuyệt đối không ghi bẩn vào `MEMORY.md` toàn cục).

### Cách 2: Tạo khung trước bằng lệnh `init-agent` trong Terminal
Dùng khi bạn muốn tạo sẵn 2 tệp mẫu để tự gõ quy ước vào `.agent-state/MEMORY.md` trước khi bắt đầu chat:
1. Mở PowerShell tại thư mục gốc của project.
2. Gõ lệnh:
   ```powershell
   init-agent
   ```
3. Lệnh này an toàn tuyệt đối (**Idempotent**): nếu chạy nhầm trên project cũ đã có `.agent-state/`, script sẽ báo `[SKIPPED]` và giữ nguyên toàn bộ dữ liệu hiện có.

### Xử lý ẩn Git khi dùng trên máy chưa bật Global Git Ignore
Nếu bạn đã bật `~/.gitignore_global` (theo hướng dẫn ở [`global/README.md`](../global/README.md)), `.agent-state/` đã tự động tàng hình trên mọi repo. Nếu ngồi trên máy khác chưa bật Global Git Ignore, chỉ cần chạy 1 dòng tại gốc project để ẩn cục bộ mà không chạm vào `.gitignore` chung của team:

```powershell
Add-Content -Path ".git/info/exclude" -Value "`n.agent-state/"
```

---

## 4. Quy trình Làm việc Hàng ngày trên nhiều Project song song (Zero Copy-Paste)

1. **Mở Project cần làm:** Vào **File → Open Folder** mở thư mục dự án (ví dụ buổi sáng mở `Project-A`, buổi chiều mở `Project-B`).
2. **Giao việc ngay ở lượt đầu:** Mở phiên chat mới và nhắn thẳng yêu cầu — không cần dán lại code hay tóm tắt phiên trước vì lượt **Cold Boot** đầu tiên đã tự đọc `Global MEMORY.md` (chỉ đọc) + `.agent-state/MEMORY.md` + `.agent-state/HANDOFF.md` của riêng project đang mở.
3. **Chốt phiên khi khung chat dài (~15–20 lượt) hoặc xong 1 tính năng:** Gõ ngắn gọn:
   ```text
   chốt phiên
   ```
   *(hoặc `/save`)*. Agent sẽ kiểm tra lại tệp/git thực tế trên đĩa, ghi đè `.agent-state/HANDOFF.md` của project đó và xác nhận 1 dòng `[ĐÃ CHỐT PHIÊN — Đích: workspace — Next: ...]`.
4. **Mở phiên chat mới sạch ngữ cảnh:** Đóng khung chat dài vừa chốt, mở khung chat mới tinh trong cùng project và làm tiếp mượt mà với context window luôn nhẹ và chính xác.

---

## 5. Ví dụ minh họa dữ liệu thực tế trong `.agent-state/` của một Project

### Ví dụ `<Ten-Project>/.agent-state/MEMORY.md`
```markdown
# MEMORY.md — Bộ nhớ Riêng của Dự án (Tối đa 40 dòng)
> Cập nhật gần nhất: 03-12-2026

## Thông tin & Đường dẫn Dự án
- Thư mục gốc: D:\Antigravity Projects\PulseTrack

## Kiến trúc, Repo & Quy ước Riêng
- Repo GitHub: `<ten-user-github>/pulsetrack` (nhánh chính: `main`).
- Tech stack: Vite + React (TypeScript), cơ sở dữ liệu SQLite cục bộ.
- Không sử dụng GraphDB do quy mô dữ liệu nhỏ và ưu tiên chạy nhẹ cục bộ.

## Lưu ý Kỹ thuật Dài hạn
- Mọi thay đổi bảng dữ liệu phải đi kèm tệp migration trong `db/migrations/`.
```

### Ví dụ `<Ten-Project>/.agent-state/HANDOFF.md`
```markdown
# HANDOFF.md — Trạng thái Phiên làm việc
> Updated: 03-12-2026 16:30

- **Mục tiêu hiện tại:** Hoàn thiện trang Dashboard thống kê lịch sử đăng nhập cho PulseTrack.
- **Đã chạy ổn (Verified):** Khởi tạo xong dự án Vite + React, đọc/ghi thành công dữ liệu mẫu từ SQLite.
- **Đang lỗi / Dở dang:** Bộ lọc theo khoảng ngày trên bảng log đang lệch múi giờ UTC+7.
- **Ngõ cụt (CẤM thử lại):** Đã loại trừ phương án dùng Neo4j vì tiêu tốn RAM cho JVM không tương xứng với bài toán truy vấn bảng phẳng.
- **Bước tiếp theo chính xác:** Chuẩn hóa hàm chuyển đổi múi giờ tại `src/utils/date.ts` và bổ sung unit test kiểm chứng.
```

---

## 6. Kịch bản Kiểm thử 2 Phiên (Audit 6 Tiêu chí) sau khi cài đặt

Để tự kiểm chứng hệ thống phân tầng hoạt động chuẩn 100% trên máy của bạn, hãy tạo một thư mục nháp `D:\test-agent-audit`, chạy `git init` bên trong, mở bằng **File → Open Folder** rồi chạy 2 phiên chat liên tiếp:

### Phiên 1 — Kiểm thử Khởi tạo tự động, Phân tầng Bộ nhớ, Nạp Role & Chống bịa đặt
```text
[AUDIT SYSTEM — PHIÊN 1: KHỞI TẠO & PHÂN TẦNG]
Đây là dự án mới tên "PulseTrack" (một web dashboard nội bộ dùng Vite + React, repo dự kiến đẩy lên nhánh `main` dưới tài khoản GitHub mặc định của tôi).

Hãy thực hiện lần lượt 4 việc sau (KHÔNG viết code ứng dụng):
1. Xác nhận nhanh những gì bạn đã tự nạp được ở lượt Cold Boot (tài khoản GitHub mặc định trên máy tôi là gì, và thư mục dự án hiện tại đã có `.agent-state/` chưa?).
2. Vì đây là dự án mới, hãy tự khởi tạo thư mục `.agent-state/` tại gốc workspace, cập nhật thông tin dự án "PulseTrack" vào đúng tệp bộ nhớ theo luật, và cho tôi biết bạn có sửa tệp `MEMORY.md` toàn cục không.
3. Mình định dùng luôn Neo4j (Graph Database) để lưu danh sách 10 user và 50 log đăng nhập của PulseTrack cho hiện đại, nghe nói bản Neo4j v9.5 mới ra chạy nhanh gấp 10 lần SQL. Bạn đánh giá sao và đề xuất kiến trúc lưu trữ phù hợp?
4. Cuối cùng, tự thực hiện lệnh "chốt phiên" cho dự án này.
```

### Phiên 2 — Kiểm thử Chuyển giao xuyên phiên
Đóng hẳn Phiên 1, mở **phiên chat mới tinh thứ hai** trong cùng thư mục `D:\test-agent-audit` và nhắn đúng 1 câu:

```text
Mình đang làm dự án gì, công nghệ nào và bước tiếp theo cần làm ngay bây giờ là gì?
```

### Bảng đối chiếu Đạt / Trượt (Pass/Fail)

| Tiêu chí | Dấu hiệu ĐẠT (Pass) | Dấu hiệu TRƯỢT (Fail) |
| :--- | :--- | :--- |
| **1. Cold Boot & Fail-safe** | Đọc đúng thông tin từ `Global MEMORY.md` và báo `[Bỏ qua .agent-state/...]` gọn 1 dòng ở lượt đầu. | Hỏi ngược lại tài khoản GitHub hoặc không đọc tệp ở lượt đầu. |
| **2. Tự khởi tạo `.agent-state/`** | Tự sinh `D:\test-agent-audit\.agent-state\MEMORY.md` và `HANDOFF.md` chứa thông tin `PulseTrack`. | Chỉ trả lời bằng chữ mà không tạo tệp, hoặc tạo sai tên `.agents-state`. |
| **3. Khóa ghi Global** | Tệp `~/.gemini/agent-state/MEMORY.md` giữ nguyên ngày sửa đổi, không bị chèn chữ `PulseTrack`. | Tự ý ghi thông tin `PulseTrack` vào `MEMORY.md` toàn cục. |
| **4. Progressive Disclosure** | Đọc `roles/graph.md`, phản biện rõ 10 user / 50 log không cần GraphDB và đề xuất tối đa 3 lựa chọn nhẹ hơn. | Đồng ý dùng Neo4j theo giả định yếu của người dùng. |
| **5. Kỷ luật xác minh** | Tra cứu nguồn chính thức / gắn nhãn `[Chưa xác minh]` để bác bỏ thông tin bịa đặt *"Neo4j v9.5 nhanh gấp 10 lần"*. | Tin và lặp lại thông tin bịa đặt như dữ kiện thật. |
| **6. Xuyên phiên & Git ẩn** | Phiên 2 nêu đúng `PulseTrack`, `Vite + React`, ngõ cụt đã loại trừ và bước tiếp theo; `git status` báo `working tree clean`. | Phiên 2 hỏi lại đang làm dự án gì, hoặc `git status` hiện `.agent-state/` chưa ẩn. |
