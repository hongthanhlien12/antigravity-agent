# Kiến trúc Điều phối Agent Phân tầng cho Google Antigravity (`AGENTS.md`, `MEMORY` & `HANDOFF`)

Kho lưu trữ này cung cấp bộ khung đặc tả quy tắc điều phối (**Bootloader**), cơ chế phân tầng bộ nhớ dài hạn (`MEMORY`) và giao thức bàn giao trạng thái phiên làm việc (`HANDOFF`) dành cho môi trường **Google Antigravity**.

Kiến trúc được thiết kế theo mô hình phân tách hai tầng (**Tầng Toàn cục — Global** và **Tầng Dự án — Project**) nhằm giải quyết ba bài toán kỹ thuật cốt lõi trong quá trình phát triển phần mềm và nghiên cứu cùng AI Agent:

1. **Tính liên tục ngữ cảnh xuyên phiên (Cross-Session Continuity):** Tự động nạp hồ sơ nền tảng ở lượt tương tác đầu tiên (`Cold Boot`) và bàn giao trạng thái thực thi có kiểm chứng giữa các phiên hội thoại độc lập mà không cần sao chép lại lịch sử trao đổi.
2. **Cô lập trạng thái giữa các dự án (State Isolation):** Áp dụng cơ chế khóa chỉ đọc mặc định (**Read-Only by Default**) đối với bộ nhớ toàn cục, đồng thời đóng gói riêng bộ nhớ và tiến độ của từng dự án vào thư mục cục bộ `.agent-state/` (được loại trừ tự động khỏi hệ thống quản lý phiên bản Git).
3. **Kiểm soát ảo giác và tối ưu hóa cửa sổ ngữ cảnh (Hallucination Control & Progressive Disclosure):** Bắt buộc gắn nhãn phân loại độ tin cậy cho mọi nhận định chưa kiểm chứng, duy trì chuẩn mực trình bày học thuật và chỉ nạp chỉ dẫn vai trò chuyên sâu khi bài toán thực sự yêu cầu.

---

## Mục lục

1. [Cấu trúc Phân mục Kho lưu trữ](#1-cấu-trúc-phân-mục-kho-lưu-trữ)
2. [Triển khai `AGENTS.md` Toàn cục và Thiết lập Thư mục `MEMORY` / `HANDOFF`](#2-triển-khai-agentsmd-toàn-cục-và-thiết-lập-thư-mục-memory--handoff)
3. [Đặc tả Tập lệnh Lưu trữ và Cơ chế Vận hành trong `AGENTS.md`](#3-đặc-tả-tập-lệnh-lưu-trữ-và-cơ-chế-vận-hành-trong-agentsmd)
4. [Quản lý `.agent-state` (`MEMORY` & `HANDOFF`) cho Từng Dự án Riêng biệt](#4-quản-lý-agent-state-memory--handoff-cho-từng-dự-án-riêng-biệt)

---

## 1. Cấu trúc Phân mục Kho lưu trữ

Các thành phần thuộc phạm vi hệ thống (**Global**) và phạm vi từng dự án (**Project**) được tổ chức thành hai thư mục độc lập, đi kèm tài liệu đặc tả riêng cho từng tầng. Mọi thông tin định danh cá nhân trong các tệp mẫu đã được thay thế bằng trường giữ chỗ `<...>` để người triển khai tự cấu hình:

```text
antigravity-agent/
├── global/                             # [TẦNG TOÀN CỤC] Triển khai một lần tại C:\Users\<TEN_USER_WINDOWS>\.gemini\
│   ├── README.md                       # Đặc tả triển khai chi tiết cho tầng Global
│   ├── AGENTS.md                       # Quy tắc toàn cục & Bootloader (kích hoạt ở phạm vi Global)
│   ├── .gitignore_global               # Cấu hình loại trừ .agent-state/ trên mọi kho Git toàn máy
│   └── agent-state/                    # Thư mục trạng thái cấp hệ thống (không có dấu chấm ở đầu)
│       ├── MEMORY.md                   # Mẫu bộ nhớ dài hạn toàn máy (chế độ chỉ đọc mặc định, <= 40 dòng)
│       ├── HANDOFF_GLOBAL.md           # Tệp bàn giao dự phòng khi không mở thư mục dự án cụ thể
│       ├── init-project.ps1            # Kịch bản khởi tạo .agent-state/ (lệnh init-agent, mã hóa UTF-8 BOM)
│       └── roles/                      # Tập chỉ dẫn chuyên môn nạp theo nhu cầu (Progressive Disclosure)
│           ├── graph.md                # Đặc tả vai trò Graph Engineer
│           ├── harness.md              # Đặc tả vai trò Harness Engineer
│           └── prompt.md               # Đặc tả vai trò Prompt Engineer
│
├── project/                            # [TẦNG DỰ ÁN] Cấu trúc mẫu sinh ra tại thư mục gốc của từng dự án
│   ├── README.md                       # Đặc tả vận hành cấp dự án & Quy trình kiểm thử nghiệm thu 2 phiên
│   └── .agent-state/                   # Thư mục lưu trữ bộ nhớ & phân tầng riêng của từng dự án (có dấu chấm)
│       ├── MEMORY.md                   # Mẫu bộ nhớ dài hạn riêng của dự án (<= 40 dòng)
│       └── HANDOFF.md                  # Mẫu trạng thái phiên làm việc riêng của dự án (5 mục chuẩn)
│
└── README.md                           # Tài liệu tổng quan kiến trúc (tệp hiện tại)
```

- Tài liệu chi tiết cho tầng Toàn cục: [`global/README.md`](./global/README.md)
- Tài liệu chi tiết cho tầng Dự án riêng biệt: [`project/README.md`](./project/README.md)

---

## 2. Triển khai `AGENTS.md` Toàn cục và Thiết lập Thư mục `MEMORY` / `HANDOFF`

### 2.1. Sơ đồ Luồng Truy xuất Ngữ cảnh Hai Tầng

```mermaid
flowchart TD
    subgraph GLOBAL["TẦNG TOÀN CỤC (C:/Users/TEN_USER_WINDOWS/.gemini/)"]
        A["AGENTS.md - Bootloader & Quy tắc Toàn cục"]
        GM["agent-state/MEMORY.md - Hồ sơ hệ thống (Read-Only)"]
        GH["agent-state/HANDOFF_GLOBAL.md - Bàn giao dự phòng"]
        R["agent-state/roles/*.md - prompt / harness / graph"]
    end

    subgraph WORKSPACE["TẦNG DỰ ÁN RIÊNG (Thu-muc-Project/.agent-state/)"]
        PM[".agent-state/MEMORY.md - Bộ nhớ dài hạn của Dự án"]
        PH[".agent-state/HANDOFF.md - Trạng thái phiên của Dự án"]
    end

    A -->|"1. Đọc đầu phiên (Chỉ đọc)"| GM
    A -->|"2a. Khi mở thư mục dự án"| PM
    A -->|"2a. Đọc & Ghi tiến độ dự án"| PH
    A -.->|"2b. Khi không mở dự án"| GH
    A -.->|"3. Nạp có điều kiện theo chuyên môn"| R
```

### 2.2. Quy trình Cài đặt Chuẩn trên Windows PowerShell

Thực thi lần lượt ba bước sau tại thư mục gốc của kho lưu trữ:

#### Bước 1: Triển khai tệp cấu hình Global vào `~/.gemini/`
```powershell
$geminiDir = Join-Path $HOME ".gemini"
$stateDir  = Join-Path $geminiDir "agent-state"
$rolesDir  = Join-Path $stateDir "roles"
New-Item -ItemType Directory -Path $rolesDir -Force | Out-Null

# Sao chép AGENTS.md và nội suy tự động tên tài khoản Windows hiện hành
$utf8NoBom = New-Object System.Text.UTF8Encoding($false)
$agents = [System.IO.File]::ReadAllText((Resolve-Path ".\global\AGENTS.md"), $utf8NoBom)
$agents = $agents.Replace("<TEN_USER_WINDOWS>", $env:USERNAME)
[System.IO.File]::WriteAllText((Join-Path $geminiDir "AGENTS.md"), $agents, $utf8NoBom)

# Khởi tạo MEMORY.md toàn cục, HANDOFF_GLOBAL.md, roles/ và kịch bản init-project.ps1
if (-not (Test-Path (Join-Path $stateDir "MEMORY.md"))) {
    Copy-Item ".\global\agent-state\MEMORY.md" (Join-Path $stateDir "MEMORY.md")
}
if (-not (Test-Path (Join-Path $stateDir "HANDOFF_GLOBAL.md"))) {
    Copy-Item ".\global\agent-state\HANDOFF_GLOBAL.md" (Join-Path $stateDir "HANDOFF_GLOBAL.md")
}
Copy-Item ".\global\agent-state\roles\*.md" $rolesDir -Force
Copy-Item ".\global\agent-state\init-project.ps1" (Join-Path $stateDir "init-project.ps1") -Force
```

Sau khi chạy khối lệnh trên, thực hiện khai báo thông tin cá nhân tại hai tệp:
1. Mở `~/.gemini/AGENTS.md`: cập nhật dòng **Hồ sơ** tại Phần 2.
2. Mở `~/.gemini/agent-state/MEMORY.md`: cập nhật cấu hình máy, tài khoản GitHub mặc định và quy ước làm việc chung (tối đa 40 dòng).
3. Trong Antigravity, mở **Settings -> Customizations** để xác nhận `~/.gemini/AGENTS.md` đang được kích hoạt ở phạm vi **Global**.

#### Bước 2: Kích hoạt loại trừ `.agent-state/` cho Git trên toàn hệ thống
```powershell
$globalIgnore = "$HOME\.gitignore_global"
$utf8NoBom = New-Object System.Text.UTF8Encoding($false)
if (-not (Test-Path $globalIgnore) -or ((Get-Content $globalIgnore -Raw) -notmatch "(?m)^\.agent-state/\s*$")) {
    [System.IO.File]::AppendAllText($globalIgnore, ".agent-state/`r`n", $utf8NoBom)
}
git config --global core.excludesFile $globalIgnore
```

#### Bước 3: Đăng ký hàm `init-agent` vào hồ sơ PowerShell (Tùy chọn)
```powershell
Set-ExecutionPolicy -Scope CurrentUser RemoteSigned
if (-not (Test-Path $PROFILE)) { New-Item -ItemType File -Path $PROFILE -Force | Out-Null }
Add-Content -Path $PROFILE -Value "`nfunction init-agent { & `"$HOME\.gemini\agent-state\init-project.ps1`" @args }"
```

**Lưu ý kỹ thuật về bảng mã:** Kịch bản `init-project.ps1` được lưu định dạng **UTF-8 with BOM** để tránh lỗi giải mã Windows-1252 đối với ký tự tiếng Việt trên Windows PowerShell 5.1; toàn bộ tệp `.md` và `.gitignore_global` giữ định dạng **UTF-8 không BOM**. Xem phân tích chi tiết tại [`global/README.md`](./global/README.md).

---

## 3. Đặc tả Tập lệnh Lưu trữ và Cơ chế Vận hành trong `AGENTS.md`

### 3.1. Bảng Tập lệnh Điều khiển và Từ khóa Kích hoạt

| Cú pháp / Lệnh kích hoạt | Phạm vi tác động | Đặc tả hành vi thực thi của Agent |
| :--- | :--- | :--- |
| **`chốt phiên`** hoặc **`/save`** | `.agent-state/HANDOFF.md` (hoặc `HANDOFF_GLOBAL.md` khi không mở dự án) | Dừng tác vụ hiện tại, đối chiếu trạng thái Git và tệp thực tế trên ổ đĩa, ghi đè tệp `HANDOFF` đích theo 5 mục chuẩn (đồng thời cập nhật `Project MEMORY.md` nếu phát sinh thông tin kiến trúc mới), sau đó xuất đúng một dòng xác nhận:<br/>`[ĐÃ CHỐT PHIÊN — Đích: <workspace/global> — Next: <1 dòng>]` |
| **`"lưu vào bộ nhớ toàn cục"`** hoặc **`/ugm`** | `~/.gemini/agent-state/MEMORY.md` | Cấp quyền ghi tạm thời vào tệp Bộ nhớ Toàn cục vốn đang khóa chỉ đọc mặc định để bổ sung quy ước cấp hệ thống (tuân thủ giới hạn tối đa 40 dòng). |
| *(Cung cấp thông tin kiến trúc / kho mã nguồn của dự án trong hội thoại)* | `<project>/.agent-state/MEMORY.md` | Tự động trích xuất các quyết định dài hạn của riêng dự án (URL kho lưu trữ, cấu trúc thư mục, ngăn xếp công nghệ, quy ước triển khai), cập nhật vào `.agent-state/MEMORY.md` và thông báo ở cuối câu trả lời:<br/>`[Đã cập nhật Project MEMORY.md: <tối đa 6 chữ>]` |
| **`init-agent`** *(trong PowerShell)* | `<project>/.agent-state/` | Tạo sẵn khung tệp `.agent-state/MEMORY.md` và `.agent-state/HANDOFF.md` theo cơ chế lũy đẳng (không ghi đè nếu tệp đã tồn tại). |

### 3.2. Các Giao thức Tự động trong `AGENTS.md`

1. **Giao thức Khởi động Lạnh và Xử lý Lỗi (`Cold Boot & Fail-safe`):**
   - Ở tin nhắn đầu tiên của mọi phiên mới, Agent thực hiện tối đa một lượt đọc đối với `Global MEMORY.md` (chỉ đọc) cùng bộ tệp `.agent-state/MEMORY.md` và `.agent-state/HANDOFF.md` tại gốc dự án đang mở (hoặc `HANDOFF_GLOBAL.md` nếu cửa sổ không mở thư mục dự án).
   - Trường hợp tệp chưa tồn tại hoặc bị giới hạn quyền truy cập, Agent không lặp lại truy vấn quá một lần, chỉ xuất một dòng trạng thái `[Bỏ qua <tên file>: không tồn tại / thiếu quyền]` và tiếp tục giải quyết yêu cầu chính.
2. **Tự động Khởi tạo Dự án Mới (`Auto-Bootstrap`):**
   - Khi làm việc trên một thư mục dự án chưa có `.agent-state/`, Agent tự động nhận diện đây là dự án mới và khởi tạo `.agent-state/MEMORY.md` cùng `.agent-state/HANDOFF.md` ngay trong lượt xử lý đầu tiên mà không phụ thuộc vào việc người dùng đã chạy `init-agent` hay chưa.
3. **Điểm Lưu Trạng thái Tự động (`Rolling Checkpoint`):**
   - Ngay sau khi hoàn tất và kiểm chứng xong một cột mốc kỹ thuật lớn hoặc chỉnh sửa xong một cụm tệp liên quan, Agent tự động cập nhật lại `HANDOFF.md` (giới hạn dưới 600 từ) theo đúng 5 trường chuẩn.
4. **Kỷ luật Xác minh Thông tin và Chuẩn mực Học thuật:**
   - Mọi mệnh đề chưa được kiểm chứng thực nghiệm phải gắn nhãn tường minh ở đầu câu hoặc đầu đoạn: **`[Suy luận]`**, **`[Phỏng đoán]`**, **`[Chưa xác minh]`**, **`[Thiếu]`** (khi bị giới hạn bởi tệp đầu vào), hoặc **`[Tiếp tục?]`** (khi tạm dừng do độ dài).
   - Ưu tiên đối chiếu nguồn gốc có thẩm quyền (bài báo khoa học, tài liệu đặc tả chính thức, tiêu chuẩn kỹ thuật, kho mã nguồn gốc); phản biện các giả định thiếu cơ sở bằng lập luận và bằng chứng thực tế.
   - Toàn bộ tài liệu kỹ thuật (`README.md`, đặc tả) và thiết kế giao diện UI/UX tuân thủ phong cách chuyên gia/học thuật tối giản, tuyệt đối không sử dụng emoji hoặc lối diễn đạt sáo rỗng mang dấu vết công cụ sinh tự động.
5. **Nạp Chuyên môn Phân cấp (`Progressive Disclosure`):**
   - Chỉ khi bài toán đi sâu vào thiết kế prompt (**Prompt Engineer**), kiến trúc vòng chạy/đánh giá độ tin cậy của hệ thống agent (**Harness Engineer**), hoặc mô hình hóa/thuật toán đồ thị (**Graph Engineer**), Agent mới truy xuất tệp hướng dẫn tương ứng trong `~/.gemini/agent-state/roles/`, giúp bảo toàn dung lượng cửa sổ ngữ cảnh cho các tác vụ thông thường.

---

## 4. Quản lý `.agent-state` (`MEMORY` & `HANDOFF`) cho Từng Dự án Riêng biệt

### 4.1. Mô hình Cô lập Trạng thái Cấp Dự án

Khi tạo mới hoặc mở một thư mục dự án bất kỳ (ví dụ `D:\Antigravity Projects\Ten-Project\`), toàn bộ dữ liệu bộ nhớ và trạng thái phân tầng của riêng dự án đó được đóng gói trong thư mục **`.agent-state`** đặt ngay tại gốc dự án:

```text
D:\Antigravity Projects\Ten-Project\
├── .agent-state\                       # Không gian lưu trữ bộ nhớ & phân tầng của RIÊNG dự án này
│   ├── MEMORY.md                       # Kiến trúc, URL repo, công nghệ và quy ước dài hạn của dự án
│   └── HANDOFF.md                      # Trạng thái phiên làm việc hiện tại của dự án (5 mục chuẩn)
├── .git\
├── src\
└── ...
```

- **Độc lập hoàn toàn khi làm việc đa dự án:** Mỗi cửa sổ dự án chỉ đọc và ghi vào thư mục `.agent-state\` nội bộ của chính dự án đó. Việc chốt phiên hoặc cập nhật kiến trúc ở Dự án A hoàn toàn không ảnh hưởng tới Dự án B cũng như không làm biến đổi tệp `MEMORY.md` toàn cục.
- **Cấu trúc 5 trường cố định của `.agent-state/HANDOFF.md`:** `Mục tiêu hiện tại` | `Đã chạy ổn (Verified)` | `Đang lỗi / Dở dang` | `Ngõ cụt (CẤM thử lại)` | `Bước tiếp theo chính xác`.
- **Ẩn tự động khỏi Git:** Nhờ quy tắc `.agent-state/` trong `~/.gitignore_global`, thư mục này tồn tại trực quan trên đĩa để lưu trữ trạng thái của dự án nhưng không bao giờ xuất hiện trong `git status` hay bị đẩy nhầm lên kho lưu trữ từ xa.

### 4.2. Chu trình Vận hành Tiêu chuẩn

1. Mở thư mục gốc của dự án thông qua **File -> Open Folder** (đảm bảo thanh tiêu đề hiển thị đúng tên dự án thay vì `Untitled (Workspace)`).
2. Khởi tạo phiên hội thoại mới và đưa trực tiếp yêu cầu kỹ thuật; Agent tự động khôi phục ngữ cảnh dự án thông qua lượt `Cold Boot`.
3. Sau khoảng 15–20 lượt tương tác chuyên sâu hoặc khi hoàn tất một đơn vị công việc, thực thi lệnh `chốt phiên` (hoặc `/save`).
4. Đóng phiên hội thoại cũ và mở phiên mới trong cùng dự án để tiếp tục công việc trên một cửa sổ ngữ cảnh sạch.

Xem thêm ví dụ dữ liệu thực tế và **Quy trình Kiểm thử Nghiệm thu 2 Phiên (6 Tiêu chí)** tại [`project/README.md`](./project/README.md).
