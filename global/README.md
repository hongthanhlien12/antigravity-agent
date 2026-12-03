# Tầng Global (`~/.gemini/`) — Cấu hình Toàn cục cho Antigravity

Thư mục `global/` chứa trọn bộ quy tắc gốc (**Bootloader**), bộ nhớ cá nhân toàn máy, các vai trò kỹ thuật chuyên sâu và công cụ dòng lệnh dùng chung cho **mọi cửa sổ Antigravity**. Bạn chỉ cần thiết lập tầng này **1 lần duy nhất** trên máy.

---

## 1. Sơ đồ bố trí thư mục thực tế trên máy (`~/.gemini/`)

Khi cài đặt vào thư mục người dùng Windows (`C:\Users\<TEN_USER_WINDOWS>\`), cây thư mục chuẩn gồm 3 cấp đúng như sau:

```text
C:\Users\<TEN_USER_WINDOWS>\
├── .gitignore_global                   <-- Ẩn tự động .agent-state/ trên mọi repo Git toàn máy
└── .gemini\
    ├── AGENTS.md                       <-- Luật toàn cục & Bootloader (bật chế độ Global)
    └── agent-state\                    <-- Thư mục trạng thái toàn cục (KHÔNG có dấu chấm ở đầu)
        ├── MEMORY.md                   <-- Bộ nhớ dài hạn chung toàn máy (Read-Only mặc định, <= 40 dòng)
        ├── HANDOFF_GLOBAL.md           <-- Trạng thái dự phòng khi mở cửa sổ trống (không mở dự án)
        ├── init-project.ps1            <-- Script khởi tạo .agent-state/ cho dự án (UTF-8 with BOM)
        └── roles\                      <-- Tách chi tiết 3 vai trò chuyên môn (chỉ nạp khi tác vụ cần)
            ├── graph.md                <-- Graph Engineer
            ├── harness.md              <-- Harness Engineer
            └── prompt.md               <-- Prompt Engineer
```

---

## 2. Chức năng từng tệp & Những chỗ bạn cần tự nhập thông tin cá nhân

Toàn bộ dữ liệu cá nhân trong bộ tệp mẫu đã được để trống dưới dạng placeholder `<...>` để bạn điền thông tin của riêng mình:

| Tệp trong `global/` | Đích cài đặt | Vai trò & Chỗ cần điền thông tin của bạn |
| :--- | :--- | :--- |
| [`AGENTS.md`](./AGENTS.md) | `~/.gemini/AGENTS.md` | **Luật toàn cục & Bootloader:** Điều phối Cold Boot, khóa ghi Global Memory, tự nhận diện dự án mới (Auto-Bootstrap), lưu Handoff, chống bịa đặt và chuẩn hóa đầu ra.<br/>👉 **Cần điền:** Thay `<TEN_USER_WINDOWS>` bằng tên thư mục User trên máy bạn và điền dòng **`Hồ sơ`** ở Mục 2. |
| [`agent-state/MEMORY.md`](./agent-state/MEMORY.md) | `~/.gemini/agent-state/MEMORY.md` | **Hồ sơ dài hạn toàn máy (Read-Only mặc định):** Lưu thông tin cố định dùng chung mọi dự án. Agent bị **nghiêm cấm tự ý sửa** để tránh rò rỉ dữ liệu dự án lẻ vào đây.<br/>👉 **Cần điền:** Điền cấu hình máy, vai trò/mục tiêu, tài khoản GitHub mặc định (`<ten-tai-khoan-github>`) và phong cách phản hồi mong muốn (giữ tối đa 40 dòng). |
| [`agent-state/HANDOFF_GLOBAL.md`](./agent-state/HANDOFF_GLOBAL.md) | `~/.gemini/agent-state/HANDOFF_GLOBAL.md` | **Handoff dự phòng toàn cục:** Chỉ được đọc/ghi khi bạn mở Antigravity ở cửa sổ trống (không mở thư mục project nào). Đặt tên riêng `HANDOFF_GLOBAL.md` để Agent không bao giờ ghi nhầm đè lên `HANDOFF.md` của dự án. |
| [`agent-state/roles/*.md`](./agent-state/roles/) | `~/.gemini/agent-state/roles/*.md` | **Nạp vai trò theo nhu cầu (Progressive Disclosure):** Tách hướng dẫn chuyên sâu của `Prompt Engineer`, `Harness Engineer`, `Graph Engineer` ra ngoài để giữ `AGENTS.md` nhẹ (~8.3 KB, dưới xa ngưỡng 24.000 bytes của Antigravity); Agent chỉ đọc khi câu hỏi đi sâu vào mảng đó. |
| [`agent-state/init-project.ps1`](./agent-state/init-project.ps1) | `~/.gemini/agent-state/init-project.ps1` | **Script tạo khung dự án an toàn (Idempotent):** Tạo `.agent-state/MEMORY.md` và `.agent-state/HANDOFF.md` cho dự án mà không bao giờ ghi đè tệp cũ đã có dữ liệu. Đã lưu sẵn chuẩn **UTF-8 with BOM** cho Windows PowerShell 5.1. |
| [`.gitignore_global`](./.gitignore_global) | `~/.gitignore_global` | **Global Git Ignore:** Giúp Git trên toàn máy tự động ẩn thư mục `.agent-state/` của mọi project mà không cần đụng vào tệp `.gitignore` chung của nhóm. |

---

## 3. Hướng dẫn Cài đặt Tầng Global từ A–Z (Windows PowerShell)

### Bước 1: Sao chép bộ tệp Global vào `~/.gemini/`

Mở **PowerShell** ngay tại thư mục gốc của repository này và chạy khối lệnh dưới đây (lệnh sẽ tự động thay `<TEN_USER_WINDOWS>` trong `AGENTS.md` bằng đúng tên tài khoản Windows hiện tại của bạn):

```powershell
$geminiDir = Join-Path $HOME ".gemini"
$stateDir  = Join-Path $geminiDir "agent-state"
$rolesDir  = Join-Path $stateDir "roles"
New-Item -ItemType Directory -Path $rolesDir -Force | Out-Null

# 1. Nạp AGENTS.md và tự động điền đúng tên User Windows hiện tại vào các đường dẫn
$utf8NoBom = New-Object System.Text.UTF8Encoding($false)
$agentsContent = [System.IO.File]::ReadAllText((Resolve-Path ".\global\AGENTS.md"), $utf8NoBom)
$agentsContent = $agentsContent.Replace("<TEN_USER_WINDOWS>", $env:USERNAME)
[System.IO.File]::WriteAllText((Join-Path $geminiDir "AGENTS.md"), $agentsContent, $utf8NoBom)

# 2. Sao chép MEMORY.md và HANDOFF_GLOBAL.md (không ghi đè nếu máy bạn đã có sẵn)
if (-not (Test-Path (Join-Path $stateDir "MEMORY.md"))) {
    Copy-Item ".\global\agent-state\MEMORY.md" -Destination (Join-Path $stateDir "MEMORY.md")
}
if (-not (Test-Path (Join-Path $stateDir "HANDOFF_GLOBAL.md"))) {
    Copy-Item ".\global\agent-state\HANDOFF_GLOBAL.md" -Destination (Join-Path $stateDir "HANDOFF_GLOBAL.md")
}

# 3. Sao chép bộ roles và script init-project.ps1 (giữ nguyên mã hóa UTF-8 with BOM của .ps1)
Copy-Item ".\global\agent-state\roles\*.md" -Destination $rolesDir -Force
Copy-Item ".\global\agent-state\init-project.ps1" -Destination (Join-Path $stateDir "init-project.ps1") -Force
```

> [!IMPORTANT]
> Nếu bạn copy thủ công bằng File Explorer thay vì chạy khối lệnh trên, hãy mở `~/.gemini/AGENTS.md` nhấn `Ctrl + H` để thay toàn bộ `<TEN_USER_WINDOWS>` thành tên thư mục người dùng trong `C:\Users\` của bạn.

### Bước 2: Điền thông tin cá nhân & Kích hoạt trong Antigravity

1. Mở `~/.gemini/AGENTS.md` → điền dòng **Hồ sơ** ở Mục 2 theo chuyên ngành/vai trò của bạn.
2. Mở `~/.gemini/agent-state/MEMORY.md` → điền 3–5 dòng bối cảnh cá nhân, cấu hình máy, tài khoản GitHub mặc định và thói quen làm việc (tối đa 40 dòng).
3. Mở Antigravity → vào **Settings → Customizations** → đảm bảo tệp `~/.gemini/AGENTS.md` đang bật ở phạm vi **Global**.

### Bước 3: Bật Global Git Ignore cho toàn máy (Làm 1 lần duy nhất)

Chạy đoạn lệnh sau trong PowerShell thường (không chạy dưới quyền Admin của tài khoản khác) để mọi repo Git trên máy tự động ẩn thư mục `.agent-state/`:

```powershell
$globalIgnore = "$HOME\.gitignore_global"
$utf8NoBom = New-Object System.Text.UTF8Encoding($false)

if (-not (Test-Path $globalIgnore) -or ((Get-Content $globalIgnore -Raw) -notmatch "(?m)^\.agent-state/\s*$")) {
    [System.IO.File]::AppendAllText($globalIgnore, ".agent-state/`r`n", $utf8NoBom)
}
git config --global core.excludesFile $globalIgnore
```

Kiểm chứng lại bằng 2 lệnh:

```powershell
git config --global --get core.excludesFile
Get-Content "$HOME\.gitignore_global"
```

### Bước 4 (Tùy chọn): Gắn lệnh tắt `init-agent` vào PowerShell `$PROFILE`

Nhờ điều khoản **Auto-Bootstrap** trong `AGENTS.md`, Agent đã tự biết tạo `.agent-state/` khi bạn mở dự án mới. Nếu muốn có thêm lệnh `init-agent` để chủ động tạo khung trống từ Terminal trước khi chat, chạy 1 lần:

```powershell
Set-ExecutionPolicy -Scope CurrentUser RemoteSigned
if (-not (Test-Path $PROFILE)) { New-Item -ItemType File -Path $PROFILE -Force | Out-Null }
Add-Content -Path $PROFILE -Value "`nfunction init-agent { & `"$HOME\.gemini\agent-state\init-project.ps1`" @args }"
```

---

## 4. Lưu ý kỹ thuật về Bảng mã (Encoding) trên Windows

- **Tệp `init-project.ps1`:** Bắt buộc giữ định dạng **UTF-8 with BOM** (`EF BB BF`). Windows PowerShell 5.1 mặc định đọc tệp thiếu BOM theo bảng mã Windows-1252, khiến ký tự tiếng Việt có dấu (như chữ `ở` trong `"đã tồn tại"`) bị biến dạng và làm gãy cú pháp chuỗi.
- **Các tệp `.md` và `.gitignore_global`:** Giữ định dạng **UTF-8 không BOM** (nếu `.gitignore_global` có BOM ở đầu tệp, Git có thể bỏ sót quy tắc ở dòng thứ nhất).
