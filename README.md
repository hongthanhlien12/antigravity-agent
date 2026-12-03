# Antigravity Agent System — Kiến trúc Bootloader (`AGENTS.md`), Phân tầng Bộ nhớ (`MEMORY`) & Chuyển giao Phiên (`HANDOFF`)

Bộ khung cấu hình và quy trình vận hành chuẩn hóa dành cho **Google Antigravity**, thiết lập kiến trúc phân tầng 2 lớp (**Global** toàn máy & **Project** riêng từng dự án) giúp AI Agent duy trì trí nhớ dài hạn, tự động bàn giao tiến độ xuyên phiên chat và tuân thủ kỷ luật kiểm chứng kỹ thuật nghiêm ngặt.

Hệ thống giải quyết 3 vấn đề cốt lõi khi làm việc thực tế trên nhiều dự án:
1. **Mất ngữ cảnh khi sang phiên chat mới:** Tự động nạp bối cảnh ở lượt đầu tiên (**Cold Boot**) và khôi phục liền mạch công việc đang dở (**Zero Copy-Paste Handoff**).
2. **Ghi đè chéo & Rò rỉ dữ liệu giữa các dự án (Clobbering):** Khóa **Read-Only** đối với bộ nhớ toàn cục và đóng gói toàn bộ bộ nhớ / trạng thái phiên của từng dự án vào thư mục riêng `.agent-state/` ngay trong dự án đó (tự động ẩn khỏi Git).
3. **Ảo giác (Hallucination) & Quá tải Context Window:** Áp dụng quy tắc gắn nhãn xác minh bắt buộc và kỹ thuật nạp vai trò chuyên sâu theo nhu cầu (**Progressive Disclosure**), giữ tệp `AGENTS.md` gốc gọn nhẹ (~8.3 KB).

---

## Mục lục

1. [Cấu trúc Kho lưu trữ (Tách biệt Global & Project)](#1-cấu-trúc-kho-lưu-trữ-tách-biệt-global--project)
2. [Cách cài đặt `AGENTS.md` cho toàn bộ Antigravity & Thiết lập thư mục `HANDOFF` / `MEMORY`](#2-cách-cài-đặt-agentsmd-cho-toàn-bộ-antigravity--thiết-lập-thư-mục-handoff--memory)
3. [Cách sử dụng các chức năng & lệnh lưu trữ bên trong `AGENTS.md`](#3-cách-sử-dụng-các-chức-năng--lệnh-lưu-trữ-bên-trong-agentsmd)
4. [Cách sử dụng `.agent-state` (`HANDOFF` & `MEMORY`) cho các Projects riêng biệt](#4-cách-sử-dụng-agent-state-handoff--memory-cho-các-projects-riêng-biệt)

---

## 1. Cấu trúc Kho lưu trữ (Tách biệt Global & Project)

Mọi thành phần của **Global** và của **Project riêng biệt** được tách thành 2 thư mục độc lập kèm hướng dẫn chi tiết riêng ở từng mục. Toàn bộ thông tin cá nhân đã được để trống dưới dạng placeholder `<...>` để người dùng tự nhập:

```text
antigravity-agent/
├── global/                             # [MỤC GLOBAL] Cài đặt 1 lần tại C:\Users\<TEN_USER_WINDOWS>\.gemini\
│   ├── README.md                       # -> Hướng dẫn cài đặt & giải thích chi tiết riêng cho tầng Global
│   ├── AGENTS.md                       # -> Quy tắc toàn cục & Bootloader (bật chế độ Global)
│   ├── .gitignore_global               # -> Tệp cấu hình ẩn .agent-state/ tự động cho mọi repo Git toàn máy
│   └── agent-state/                    # -> Thư mục trạng thái toàn cục (không dấu chấm)
│       ├── MEMORY.md                   #    + Mẫu Bộ nhớ dài hạn toàn cục (Read-Only mặc định, <= 40 dòng)
│       ├── HANDOFF_GLOBAL.md           #    + Dự phòng trạng thái khi mở cửa sổ trống (không mở dự án)
│       ├── init-project.ps1            #    + Script tạo khung .agent-state/ (lệnh init-agent, chuẩn UTF-8 BOM)
│       └── roles/                      #    + 3 vai trò chuyên môn chỉ nạp khi cần (Progressive Disclosure)
│           ├── graph.md                #      * Graph Engineer
│           ├── harness.md              #      * Harness Engineer
│           └── prompt.md               #      * Prompt Engineer
│
├── project/                            # [MỤC PROJECT RIÊNG] Khung mẫu sinh ra trong từng thư mục dự án
│   ├── README.md                       # -> HDSD chi tiết cho từng Project riêng + Bộ Prompt Audit 2 phiên
│   └── .agent-state/                   # -> Thư mục lưu bộ nhớ & phân tầng RIÊNG của từng project (có dấu chấm)
│       ├── MEMORY.md                   #    + Mẫu Bộ nhớ dài hạn riêng của từng project (<= 40 dòng)
│       └── HANDOFF.md                  #    + Mẫu Trạng thái phiên làm việc riêng của từng project (5 mục chuẩn)
│
└── README.md                           # Tài liệu tổng quan (tệp hiện tại)
```

- Tài liệu chi tiết tầng Toàn cục: **[`global/README.md`](./global/README.md)**
- Tài liệu chi tiết tầng Dự án riêng: **[`project/README.md`](./project/README.md)**

---

## 2. Cách cài đặt `AGENTS.md` cho toàn bộ Antigravity & Thiết lập thư mục `HANDOFF` / `MEMORY`

### Sơ đồ hoạt động của Kiến trúc Phân tầng 2 lớp

```mermaid
flowchart TD
    subgraph GLOBAL["TẦNG TOÀN CỤC (C:/Users/TEN_USER_WINDOWS/.gemini/)"]
        A["AGENTS.md - Bootloader & Luật Toàn cục"]
        GM["agent-state/MEMORY.md - Hồ sơ chung (Read-Only)"]
        GH["agent-state/HANDOFF_GLOBAL.md - Dự phòng cửa sổ trống"]
        R["agent-state/roles/*.md - prompt / harness / graph"]
    end

    subgraph WORKSPACE["TẦNG DỰ ÁN RIÊNG (Thu-muc-Project/.agent-state/)"]
        PM[".agent-state/MEMORY.md - Bộ nhớ riêng của Project"]
        PH[".agent-state/HANDOFF.md - Trạng thái phiên riêng (5 mục)"]
    end

    A -->|"1. Luôn đọc ở đầu phiên (Chỉ đọc)"| GM
    A -->|"2a. Khi đang mở Folder dự án"| PM
    A -->|"2a. Đọc & Ghi tiến độ dự án"| PH
    A -.->|"2b. Khi mở cửa sổ trống"| GH
    A -.->|"3. Chỉ nạp khi tác vụ đi sâu"| R
```

### Cài đặt nhanh trong 3 bước (Windows PowerShell)

Mở **PowerShell** tại thư mục gốc của repository này và chạy lần lượt:

#### Bước 1: Chép cấu hình Global vào `~/.gemini/` và tự động khớp tên User Windows
```powershell
$geminiDir = Join-Path $HOME ".gemini"
$stateDir  = Join-Path $geminiDir "agent-state"
$rolesDir  = Join-Path $stateDir "roles"
New-Item -ItemType Directory -Path $rolesDir -Force | Out-Null

# Nạp AGENTS.md và tự thay <TEN_USER_WINDOWS> bằng tên tài khoản Windows hiện tại của bạn
$utf8NoBom = New-Object System.Text.UTF8Encoding($false)
$agents = [System.IO.File]::ReadAllText((Resolve-Path ".\global\AGENTS.md"), $utf8NoBom)
$agents = $agents.Replace("<TEN_USER_WINDOWS>", $env:USERNAME)
[System.IO.File]::WriteAllText((Join-Path $geminiDir "AGENTS.md"), $agents, $utf8NoBom)

# Chép MEMORY.md toàn cục, HANDOFF_GLOBAL.md, roles/ và init-project.ps1
if (-not (Test-Path (Join-Path $stateDir "MEMORY.md"))) {
    Copy-Item ".\global\agent-state\MEMORY.md" (Join-Path $stateDir "MEMORY.md")
}
if (-not (Test-Path (Join-Path $stateDir "HANDOFF_GLOBAL.md"))) {
    Copy-Item ".\global\agent-state\HANDOFF_GLOBAL.md" (Join-Path $stateDir "HANDOFF_GLOBAL.md")
}
Copy-Item ".\global\agent-state\roles\*.md" $rolesDir -Force
Copy-Item ".\global\agent-state\init-project.ps1" (Join-Path $stateDir "init-project.ps1") -Force
```

Sau khi chạy lệnh trên, bạn tự điền thông tin cá nhân vào **2 vị trí**:
1. Mở `~/.gemini/AGENTS.md` → điền dòng **Hồ sơ** ở đầu Mục 2 (vai trò, chuyên ngành, định hướng kỹ thuật của bạn).
2. Mở `~/.gemini/agent-state/MEMORY.md` → điền cấu hình máy, tài khoản GitHub mặc định và thói quen làm việc của bạn (giữ tối đa 40 dòng).
3. Trong Antigravity, mở **Settings → Customizations** và kiểm tra `~/.gemini/AGENTS.md` đang bật ở chế độ **Global**.

#### Bước 2: Bật Global Git Ignore để tự động ẩn `.agent-state/` trên toàn máy
```powershell
$globalIgnore = "$HOME\.gitignore_global"
$utf8NoBom = New-Object System.Text.UTF8Encoding($false)
if (-not (Test-Path $globalIgnore) -or ((Get-Content $globalIgnore -Raw) -notmatch "(?m)^\.agent-state/\s*$")) {
    [System.IO.File]::AppendAllText($globalIgnore, ".agent-state/`r`n", $utf8NoBom)
}
git config --global core.excludesFile $globalIgnore
```

#### Bước 3 (Tùy chọn): Gắn lệnh tắt `init-agent` vào PowerShell `$PROFILE`
```powershell
Set-ExecutionPolicy -Scope CurrentUser RemoteSigned
if (-not (Test-Path $PROFILE)) { New-Item -ItemType File -Path $PROFILE -Force | Out-Null }
Add-Content -Path $PROFILE -Value "`nfunction init-agent { & `"$HOME\.gemini\agent-state\init-project.ps1`" @args }"
```

> [!TIP]
> Tệp `init-project.ps1` đã được lưu chuẩn **UTF-8 with BOM** để tương thích hoàn toàn với tiếng Việt trên Windows PowerShell 5.1, còn các tệp `.md` và `.gitignore_global` giữ chuẩn **UTF-8 không BOM**. Xem chi tiết tại [`global/README.md`](./global/README.md).

---

## 3. Cách sử dụng các chức năng & lệnh lưu trữ bên trong `AGENTS.md`

### A. Bảng Lệnh lưu trữ & Từ khóa điều khiển (Commands / Triggers)

| Lệnh / Cú pháp bạn gõ | Đích tác động | Hành vi thực thi của Agent |
| :--- | :--- | :--- |
| **`chốt phiên`** hoặc **`/save`** | `.agent-state/HANDOFF.md` (hoặc `HANDOFF_GLOBAL.md` nếu cửa sổ trống) | Dừng việc ngay lập tức, đối chiếu trạng thái git/tệp thực tế trên đĩa, ghi đè tệp `HANDOFF` đích theo 5 mục chuẩn (+ cập nhật `Project MEMORY.md` nếu có thông tin mới), rồi phản hồi đúng 1 dòng:<br/>`[ĐÃ CHỐT PHIÊN — Đích: <workspace/global> — Next: <1 dòng>]` |
| **`"lưu vào bộ nhớ toàn cục"`** hoặc **`/ugm`** | `~/.gemini/agent-state/MEMORY.md` | Mở khóa tạm thời chế độ **Read-Only** của Bộ nhớ Toàn cục để lưu thông tin hoặc quy ước có giá trị toàn máy (tối đa 40 dòng). |
| *(Nhắn thông tin kiến trúc/repo của dự án trong chat)* | `<project>/.agent-state/MEMORY.md` | Tự động ghi nhận thông tin dài hạn của riêng dự án (URL repo, cấu trúc thư mục, tech stack, quy ước deploy) vào `.agent-state/MEMORY.md` và báo cuối câu:<br/>`[Đã cập nhật Project MEMORY.md: <tối đa 6 chữ>]` |
| **`init-agent`** *(trong PowerShell)* | `<project>/.agent-state/` | Tạo trước khung `.agent-state/MEMORY.md` và `.agent-state/HANDOFF.md` một cách an toàn (không ghi đè tệp đã tồn tại). |

### B. Các cơ chế tự động được thiết lập sẵn trong `AGENTS.md`

1. **Cold Boot & Fail-safe (Đầu mỗi phiên mới):**
   - Trước khi trả lời tin nhắn đầu tiên, Agent đọc tối đa 1 lượt `Global MEMORY.md` (chỉ đọc) cùng `.agent-state/MEMORY.md` và `.agent-state/HANDOFF.md` của workspace đang mở (hoặc `HANDOFF_GLOBAL.md` nếu không mở thư mục dự án).
   - Nếu tệp chưa tồn tại hoặc thiếu quyền, Agent **không thử lại quá 1 lần**, chỉ ghi chú 1 dòng `[Bỏ qua <tên file>: không tồn tại / thiếu quyền]` rồi xử lý tiếp yêu cầu.
2. **Auto-Bootstrap (Tự nhận diện dự án mới):**
   - Khi mở một thư mục dự án chưa có `.agent-state/`, Agent tự hiểu đây là dự án mới và tự tạo `.agent-state/` cùng 2 tệp `MEMORY.md`, `HANDOFF.md` ngay ở yêu cầu đầu tiên mà không bắt bạn phải chạy `init-agent` trước.
3. **Rolling Checkpoint (Lưu trạng thái tự động sau cột mốc lớn):**
   - Mỗi khi hoàn thành và kiểm chứng xong 1 cột mốc lớn (hoặc sửa xong 1 nhóm tệp), Agent tự động ghi đè `HANDOFF.md` (dưới 600 từ) theo đúng 5 mục chuẩn.
4. **Kỷ luật Xác minh & Chống bịa đặt:**
   - Mọi nhận định chưa kiểm chứng phải gắn nhãn ngay đầu câu/đoạn: **`[Suy luận]`**, **`[Phỏng đoán]`**, **`[Chưa xác minh]`**, **`[Thiếu]`** (giới hạn tệp/PDF), hoặc **`[Tiếp tục?]`** (khi dừng do quá dài).
   - Chủ động tra cứu nguồn gốc có thẩm quyền (tài liệu chính thức, bài báo, API docs, repo gốc); phản biện lại giả định yếu bằng lý do và bằng chứng; không tự chế bánh xe khi đã có giải pháp mã nguồn mở chuẩn trên GitHub.
5. **Progressive Disclosure (Nạp vai trò chuyên môn theo nhu cầu):**
   - Chỉ khi bài toán đi sâu vào **Prompt Engineer**, **Harness Engineer** hoặc **Graph Engineer**, Agent mới đọc tệp tương ứng trong `~/.gemini/agent-state/roles/` để tiết kiệm ngữ cảnh.
6. **Quy trình phân tích & Định dạng đầu ra:**
   - Với bài toán có nhiều hướng chọn, so sánh **tối đa 3 phương án** theo tiêu chí quan trọng kèm trade-off rõ ràng trước khi khuyến nghị 1 phương án.

---

## 4. Cách sử dụng `.agent-state` (`HANDOFF` & `MEMORY`) cho các Projects riêng biệt

### Cơ chế cô lập hoàn toàn theo từng Project

Giả sử khi bạn tạo hoặc mở một project mới (ví dụ `D:\Antigravity Projects\Ten-Project\`), ngay tại gốc thư mục project sẽ xuất hiện thư mục **`.agent-state`** như sau:

```text
D:\Antigravity Projects\Ten-Project\
├── .agent-state\                       <-- Lưu trữ bộ nhớ & phân tầng của RIÊNG project này
│   ├── MEMORY.md                       <-- Kiến trúc, URL repo, stack, quy ước dài hạn của riêng project
│   └── HANDOFF.md                      <-- Trạng thái phiên hiện tại của riêng project (5 mục chuẩn)
├── .git\
├── src\
└── ...
```

- **Cô lập 100% giữa các dự án:** Buổi sáng bạn code `Project-Web`, buổi chiều nhảy sang `Project-Mobile` gõ `chốt phiên` — mỗi dự án chỉ đọc và ghi vào đúng `.agent-state\` nằm trong thư mục của chính nó, không bao giờ ghi đè chéo hay làm bẩn `MEMORY.md` toàn cục.
- **5 mục bàn giao chuẩn trong `.agent-state/HANDOFF.md`:** `Mục tiêu hiện tại` | `Đã chạy ổn (Verified)` | `Đang lỗi / Dở dang` | `Ngõ cụt (CẤM thử lại)` | `Bước tiếp theo chính xác`.
- **Tự động ẩn khỏi Git:** Nhờ `~/.gitignore_global` đã khai báo `.agent-state/`, thư mục này hiển thị bình thường trong máy bạn để lưu trữ phân tầng của project nhưng hoàn toàn tàng hình trước Git (`git status` luôn sạch mà không cần sửa `.gitignore` của dự án).

### Quy trình sử dụng hàng ngày (Zero Copy-Paste)

1. Mở đúng thư mục gốc của project bằng **File → Open Folder** (đảm bảo thanh tiêu đề Antigravity hiện tên thư mục project, không để `Untitled (Workspace)`).
2. Mở khung chat mới → nhắn thẳng công việc cần làm (không cần tóm tắt hay dán lại lịch sử cũ).
3. Sau khoảng **15–20 lượt trao đổi code** hoặc khi hoàn tất 1 tính năng → gõ `chốt phiên` (hoặc `/save`).
4. Đóng phiên chat cũ, mở phiên chat mới tinh trong cùng project để giữ tốc độ phản hồi nhanh và độ chính xác cao nhất.

Xem hướng dẫn chi tiết, ví dụ điền mẫu thực tế và **Bộ Prompt Audit 2 phiên (6 tiêu chí kiểm thử hệ thống)** tại **[`project/README.md`](./project/README.md)**.
