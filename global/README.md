# Đặc tả Triển khai Tầng Toàn cục (`global/`)

Thư mục `global/` chứa bộ quy tắc điều phối trung tâm (**Bootloader**), cấu hình bộ nhớ dài hạn cấp hệ thống, tập chỉ dẫn chuyên môn phân tách và công cụ khởi tạo dòng lệnh áp dụng chung cho toàn bộ môi trường **Google Antigravity**. Tầng này chỉ cần triển khai một lần duy nhất trên mỗi máy trạm.

---

## 1. Cấu trúc Thư mục Đích trên Hệ thống

Khi triển khai vào thư mục người dùng Windows (`C:\Users\<TEN_USER_WINDOWS>\`), cấu trúc tệp chuẩn gồm ba mức phân cấp như sau:

```text
C:\Users\<TEN_USER_WINDOWS>\
├── .gitignore_global                   # Loại trừ tự động .agent-state/ trên mọi kho Git toàn máy
└── .gemini\
    ├── AGENTS.md                       # Quy tắc toàn cục & Bootloader (phạm vi Global)
    └── agent-state\                    # Thư mục trạng thái cấp hệ thống (không có dấu chấm ở đầu)
        ├── MEMORY.md                   # Bộ nhớ dài hạn toàn máy (chế độ chỉ đọc mặc định, tối đa 40 dòng)
        ├── HANDOFF_GLOBAL.md           # Tệp bàn giao dự phòng khi không mở thư mục dự án
        ├── init-project.ps1            # Kịch bản khởi tạo .agent-state/ cho dự án (mã hóa UTF-8 with BOM)
        └── roles\                      # Tập chỉ dẫn chuyên môn nạp theo nhu cầu (Progressive Disclosure)
            ├── graph.md                # Đặc tả vai trò Graph Engineer
            ├── harness.md              # Đặc tả vai trò Harness Engineer
            └── prompt.md               # Đặc tả vai trò Prompt Engineer
```

---

## 2. Chức năng Từng Thành phần và Tham số Cấu hình Người dùng

Toàn bộ dữ liệu định danh cá nhân trong bộ tệp mẫu đã được trừu tượng hóa thành các trường giữ chỗ `<...>`. Người triển khai cần điền thông tin tương ứng trước khi đưa vào vận hành:

| Tệp nguồn trong `global/` | Đường dẫn đích khi triển khai | Chức năng kỹ thuật & Trường cần cấu hình |
| :--- | :--- | :--- |
| [`AGENTS.md`](./AGENTS.md) | `~/.gemini/AGENTS.md` | **Quy tắc toàn cục & Bootloader:** Điều phối quy trình nạp ngữ cảnh đầu phiên (`Cold Boot`), khóa ghi bộ nhớ toàn cục, tự động khởi tạo trạng thái dự án mới (`Auto-Bootstrap`), kiểm soát bàn giao phiên, áp đặt kỷ luật xác minh thông tin và chuẩn mực trình bày học thuật.<br/>*Cấu hình bắt buộc:* Thay `<TEN_USER_WINDOWS>` bằng tên thư mục người dùng trên hệ điều hành và điền mục **Hồ sơ** tại Phần 2. |
| [`agent-state/MEMORY.md`](./agent-state/MEMORY.md) | `~/.gemini/agent-state/MEMORY.md` | **Bộ nhớ dài hạn toàn cục (Read-Only mặc định):** Lưu trữ các tham số cố định cấp hệ thống. Agent bị nghiêm cấm tự động chỉnh sửa tệp này nhằm ngăn chặn hiện tượng nhiễm chéo dữ liệu từ các dự án riêng lẻ.<br/>*Cấu hình bắt buộc:* Nhập thông tin môi trường phần cứng/hệ điều hành, định hướng chuyên môn, tài khoản GitHub mặc định (`<ten-tai-khoan-github>`) và quy ước phản hồi (giới hạn tối đa 40 dòng). |
| [`agent-state/HANDOFF_GLOBAL.md`](./agent-state/HANDOFF_GLOBAL.md) | `~/.gemini/agent-state/HANDOFF_GLOBAL.md` | **Tệp bàn giao dự phòng toàn cục:** Chỉ được truy xuất khi Antigravity khởi chạy ở trạng thái không gắn với thư mục dự án cụ thể. Việc định danh riêng thành `HANDOFF_GLOBAL.md` giúp loại bỏ rủi ro mô hình ngôn ngữ ghi nhầm sang tệp `HANDOFF.md` của dự án. |
| [`agent-state/roles/*.md`](./agent-state/roles/) | `~/.gemini/agent-state/roles/*.md` | **Cơ chế nạp phân cấp theo nhu cầu (Progressive Disclosure):** Tách biệt đặc tả chuyên sâu của ba vai trò (`Prompt Engineer`, `Harness Engineer`, `Graph Engineer`) khỏi tệp luật gốc, giữ dung lượng `AGENTS.md` ở mức ~8.8 KB (dưới ngưỡng giới hạn 24.000 bytes của Antigravity). Agent chỉ đọc tệp tương ứng khi bài toán yêu cầu chuyên môn sâu ở mảng đó. |
| [`agent-state/init-project.ps1`](./agent-state/init-project.ps1) | `~/.gemini/agent-state/init-project.ps1` | **Kịch bản khởi tạo lũy đẳng (Idempotent Script):** Khởi tạo cấu trúc `.agent-state/MEMORY.md` và `.agent-state/HANDOFF.md` tại thư mục dự án mà không ghi đè dữ liệu hiện hữu. Tệp được lưu chuẩn **UTF-8 with BOM** để đảm bảo tương thích cú pháp trên Windows PowerShell 5.1. |
| [`.gitignore_global`](./.gitignore_global) | `~/.gitignore_global` | **Quy tắc loại trừ Git toàn cục:** Cấu hình Git cấp hệ thống tự động bỏ qua thư mục `.agent-state/` trên mọi kho lưu trữ mà không cần can thiệp vào tệp `.gitignore` dùng chung của dự án. |

---

## 3. Quy trình Triển khai Chuẩn (Windows PowerShell)

### Bước 3.1. Sao chép tệp cấu hình và nội suy đường dẫn hệ thống

Thực thi khối lệnh sau trong **PowerShell** tại thư mục gốc của kho lưu trữ. Kịch bản sẽ tự động thay thế biến `<TEN_USER_WINDOWS>` trong `AGENTS.md` bằng định danh tài khoản Windows hiện hành:

```powershell
$geminiDir = Join-Path $HOME ".gemini"
$stateDir  = Join-Path $geminiDir "agent-state"
$rolesDir  = Join-Path $stateDir "roles"
New-Item -ItemType Directory -Path $rolesDir -Force | Out-Null

# Nạp AGENTS.md và thay thế tham số <TEN_USER_WINDOWS> bằng tên tài khoản hiện hành
$utf8NoBom = New-Object System.Text.UTF8Encoding($false)
$agentsContent = [System.IO.File]::ReadAllText((Resolve-Path ".\global\AGENTS.md"), $utf8NoBom)
$agentsContent = $agentsContent.Replace("<TEN_USER_WINDOWS>", $env:USERNAME)
[System.IO.File]::WriteAllText((Join-Path $geminiDir "AGENTS.md"), $agentsContent, $utf8NoBom)

# Sao chép MEMORY.md và HANDOFF_GLOBAL.md (bảo toàn tệp cũ nếu đã tồn tại trên hệ thống)
if (-not (Test-Path (Join-Path $stateDir "MEMORY.md"))) {
    Copy-Item ".\global\agent-state\MEMORY.md" -Destination (Join-Path $stateDir "MEMORY.md")
}
if (-not (Test-Path (Join-Path $stateDir "HANDOFF_GLOBAL.md"))) {
    Copy-Item ".\global\agent-state\HANDOFF_GLOBAL.md" -Destination (Join-Path $stateDir "HANDOFF_GLOBAL.md")
}

# Sao chép tập chỉ dẫn vai trò và kịch bản khởi tạo (bảo toàn mã hóa UTF-8 with BOM của .ps1)
Copy-Item ".\global\agent-state\roles\*.md" -Destination $rolesDir -Force
Copy-Item ".\global\agent-state\init-project.ps1" -Destination (Join-Path $stateDir "init-project.ps1") -Force
```

**Lưu ý khi sao chép thủ công:** Trong trường hợp sao chép tệp trực tiếp qua trình quản lý tệp thay vì sử dụng khối lệnh trên, cần mở `~/.gemini/AGENTS.md` và thay thế toàn bộ chuỗi `<TEN_USER_WINDOWS>` bằng tên thư mục người dùng thực tế trong `C:\Users\`.

### Bước 3.2. Khai báo hồ sơ cá nhân và kích hoạt phạm vi Global

1. Mở `~/.gemini/AGENTS.md`, cập nhật trường **Hồ sơ** tại Phần 2 phù hợp với chuyên môn và định hướng kỹ thuật.
2. Mở `~/.gemini/agent-state/MEMORY.md`, điền các ràng buộc môi trường, tài khoản Git/GitHub mặc định và quy ước làm việc dài hạn (duy trì tổng độ dài không vượt quá 40 dòng).
3. Trong giao diện Antigravity, truy cập **Settings -> Customizations** và xác nhận tệp `~/.gemini/AGENTS.md` đang ở trạng thái kích hoạt với phạm vi **Global**.

### Bước 3.3. Thiết lập loại trừ Git cấp hệ thống (`core.excludesFile`)

Thực thi đoạn lệnh sau trong phiên PowerShell của người dùng hiện hành để ẩn thư mục `.agent-state/` trên toàn bộ các kho lưu trữ Git:

```powershell
$globalIgnore = "$HOME\.gitignore_global"
$utf8NoBom = New-Object System.Text.UTF8Encoding($false)

if (-not (Test-Path $globalIgnore) -or ((Get-Content $globalIgnore -Raw) -notmatch "(?m)^\.agent-state/\s*$")) {
    [System.IO.File]::AppendAllText($globalIgnore, ".agent-state/`r`n", $utf8NoBom)
}
git config --global core.excludesFile $globalIgnore
```

Kiểm tra lại cấu hình bằng hai lệnh đối chiếu:

```powershell
git config --global --get core.excludesFile
Get-Content "$HOME\.gitignore_global"
```

### Bước 3.4. Đăng ký hàm dòng lệnh `init-agent` (Tùy chọn)

Mặc dù cơ chế **Auto-Bootstrap** trong `AGENTS.md` đã cho phép Agent tự động khởi tạo `.agent-state/` khi mở dự án mới, người dùng có thể đăng ký thêm hàm `init-agent` vào hồ sơ PowerShell (`$PROFILE`) nếu muốn chủ động tạo tệp mẫu từ dòng lệnh trước khi bắt đầu phiên hội thoại:

```powershell
Set-ExecutionPolicy -Scope CurrentUser RemoteSigned
if (-not (Test-Path $PROFILE)) { New-Item -ItemType File -Path $PROFILE -Force | Out-Null }
Add-Content -Path $PROFILE -Value "`nfunction init-agent { & `"$HOME\.gemini\agent-state\init-project.ps1`" @args }"
```

---

## 4. Ràng buộc Kỹ thuật về Bảng mã Ký tự (Character Encoding) trên Windows

- **Đối với kịch bản `init-project.ps1`:** Bắt buộc lưu trữ dưới bảng mã **UTF-8 with BOM** (`EF BB BF`). Trình thông dịch Windows PowerShell 5.1 mặc định giải mã các tệp thiếu chữ ký BOM theo bảng mã Windows-1252, dẫn đến lỗi phân tích cú pháp khi chuỗi ký tự chứa dấu tiếng Việt.
- **Đối với các tệp Markdown (`.md`) và `.gitignore_global`:** Lưu trữ dưới định dạng **UTF-8 không BOM**. Việc chèn BOM vào đầu tệp `.gitignore_global` có thể khiến Git không nhận diện chính xác biểu thức lọc tại dòng đầu tiên.
