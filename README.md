# Xuất file PDF tiếng Việt chuẩn thể thức Nghị định 30/2020 từ HTML/Playwright

> **Nhóm chuyên môn:** Tích hợp Web/App & Fintech Việt Nam | **Kho độc lập:** `vbc-official/fnt-pdf-nd30-vietnamese-renderer` | **Giấy phép:** MIT

Xây dựng dịch vụ xuất file PDF tiếng Việt (hợp đồng, công văn, báo giá, chứng từ) đạt chuẩn thể thức văn bản hành chính Nghị định 30/2020/NĐ-CP từ HTML/CSS bằng Playwright/Puppeteer với font Times New Roman/Noto Serif, lề chuẩn và ngắt trang sạch.

---

## 1. Chức năng cốt lõi của Skill

Skill này giúp AI Agent và người dùng thực hiện trọn vẹn nghiệp vụ **Xuất file PDF tiếng Việt chuẩn thể thức Nghị định 30/2020 từ HTML/Playwright** theo quy trình chuẩn hóa:
1. **Kiểm tra & thu thập đủ đầu vào bắt buộc:** Tự động rà soát 4 trường dữ liệu đầu vào trước khi xử lý.
2. **Thực thi theo quy trình 5 bước chuẩn:** Dẫn dắt từng bước từ phân tích điều kiện, áp dụng căn cứ pháp lý đến hoàn thiện hồ sơ/kết quả đầu ra.
3. **Kiểm soát rủi ro & nghiệm thu:** Áp dụng các quy tắc kiểm soát bắt buộc, cảnh báo lỗi thường gặp và xuất checklist nghiệm thu 4 điểm.

## 2. Khi nào kích hoạt & Câu lệnh gọi mẫu

- Hệ thống cần xuất Hợp đồng kinh tế, Biên bản nghiệm thu, Công văn, Đề nghị thanh toán hoặc Phiếu thu/chi dạng PDF tiếng Việt.
- Các thư viện PDF truyền thống (PDFKit, jsPDF) bị lỗi font tiếng Việt, vỡ bảng biểu hoặc khó căn chỉnh thể thức văn bản hành chính.
- Cần đảm bảo file PDF in ra giấy A4 đúng chuẩn lề, tiêu ngữ Quốc hiệu, header/footer lặp lại và không bị cắt đôi chữ ký ở cuối trang.

**Ví dụ câu lệnh gọi AI Agent (Prompt mẫu):**
- *"Áp dụng skill `fnt-pdf-nd30-vietnamese-renderer` để thực hiện: Xuất file PDF tiếng Việt chuẩn thể thức Nghị định 30/2020 từ HTML/Playwright."*
- *"Kiểm tra dữ liệu đầu vào và lập checklist nghiệm thu cho nghiệp vụ Xuất file PDF tiếng Việt chuẩn thể thức Nghị định 30/2020 từ HTML/Playwright."*
- *"Hướng dẫn chi tiết từng bước và cảnh báo lỗi thường gặp khi làm Xuất file PDF tiếng Việt chuẩn thể thức Nghị định 30/2020 từ HTML/Playwright."*

## 3. Căn cứ pháp lý & Chuẩn nghiệp vụ

- Nghị định 30/2020/NĐ-CP của Chính phủ về công tác văn thư (Phụ lục I quy định thể thức và kỹ thuật trình bày văn bản hành chính).
- Kích thước khổ giấy A4 (210mm x 297mm), định lề chuẩn: lề trên 20-25mm, lề dưới 20-25mm, lề trái 30-35mm, lề phải 15-20mm.
- Font chữ chuẩn văn bản hành chính Việt Nam: Times New Roman (hoặc Liberation Serif / Noto Serif tương đương trên Linux) cỡ chữ 13-14pt, Unicode dựng sẵn (NFC).

## 4. Dữ liệu đầu vào cần chuẩn bị

| Trường dữ liệu | Mô tả & Yêu cầu cụ thể |
| :--- | :--- |
| **Mẫu HTML/CSS văn bản (Template)** | Template Handlebars/EJS/React SSR chứa Quốc hiệu, Tiêu ngữ, Số ký hiệu, Nội dung và Khối chữ ký. |
| **Dữ liệu đầu vào (JSON Payload)** | Thông tin các bên, bảng hàng hóa/điều khoản, ngày tháng và chữ ký số/ảnh con dấu. |
| **Môi trường chạy Headless Browser** | Playwright hoặc Puppeteer kèm gói font Times New Roman / Liberation Serif cài sẵn trên container Linux. |
| **Cấu hình bảo mật XSS & SSRF** | Cơ chế escape dữ liệu người dùng và chặn tải tài nguyên mạng ngoài khi render HTML. |

**Mẫu JSON đầu vào (`input.json`):**
```json
{
  "Mẫu HTML/CSS văn bản (Template)": "<Template Handlebars/EJS/React SSR chứa Quốc hiệu>",
  "Dữ liệu đầu vào (JSON Payload)": "<Thông tin các bên, bảng hàng hóa/điều khoản, ngà>",
  "Môi trường chạy Headless Browser": "<Playwright hoặc Puppeteer kèm gói font Times New>",
  "Cấu hình bảo mật XSS & SSRF": "<Cơ chế escape dữ liệu người dùng và chặn tải tài>"
}
```

## 5. Quy trình thực hiện chi tiết từng bước

### Bước 1: Cài đặt Font chuẩn tiếng Việt và cấu hình CSS @page
  - Cài đặt font Times New Roman (hoặc font tương thích chuẩn metric Liberation Serif / Noto Serif) trực tiếp trong Docker image để không bị fallback sang font xấu trên Linux.
  - Khai báo CSS `@page { size: A4; margin: 20mm 15mm 20mm 30mm; }` và sử dụng `font-family: 'Times New Roman', 'Liberation Serif', serif;` với `font-size: 13.5pt; line-height: 1.4;`.

### Bước 2: Thiết kế Header Quốc hiệu - Tiêu ngữ và Khối chữ ký chuẩn NĐ 30
  - Dùng layout bảng 2 cột cho phần đầu: cột trái là Tên cơ quan/Doanh nghiệp và Số ký hiệu; cột phải là 'CỘNG HÒA XÃ HỘI CHỦ NGHĨA VIỆT NAM' (in hoa, đậm) và 'Độc lập - Tự do - Hạnh phúc' (in thường, đậm, có gạch chân ngắn phía dưới).
  - Đặt thuộc tính CSS `break-inside: avoid; page-break-inside: avoid;` cho khối chữ ký và các dòng bảng `tr` để không bao giờ bị ngắt đôi chữ ký sang trang mới.

### Bước 3: Chống lỗi vỡ bảng nhiều trang và đánh số trang
  - Với bảng dài nhiều trang, đặt `thead { display: table-header-group; }` để tiêu đề bảng tự động lặp lại ở đầu trang mới.
  - Dùng tùy chọn `displayHeaderFooter: true` của Playwright `page.pdf()` với `footerTemplate` để đánh số trang tự động (`Trang <span class="pageNumber"></span> / <span class="totalPages"></span>`).

### Bước 4: Tối ưu hiệu năng và bảo mật khi Render bằng Playwright
  - Tái sử dụng một instance Chromium Browser (hoặc Browser Pool) và mở `BrowserContext` mới cho mỗi request thay vì khởi động lại trình duyệt mỗi lần.
  - Chặn tất cả request ra mạng ngoài (route.abort) và chỉ cho phép tải tài nguyên nội bộ/base64, đồng thời escape toàn bộ biến người dùng để chống XSS/SSRF.

### Bước 5: Chuẩn hóa Unicode NFC và kiểm thử bản in thực tế
  - Chạy `.normalize('NFC')` trên toàn bộ chuỗi văn bản đầu vào để tránh lỗi rớt dấu tiếng Việt khi dữ liệu copy từ macOS (NFD).
  - Xuất thử mẫu PDF dài 1 trang, 3 trang và 10 trang có bảng dài, kiểm tra trực quan lề in, dấu tiếng Việt và vị trí chữ ký số.

## 6. Công thức, Định mức & Quy tắc kiểm soát

- Lề chuẩn A4 theo Nghị định 30/2020/NĐ-CP: Top 20mm, Right 15mm, Bottom 20mm, Left 30mm (lề trái rộng hơn để đóng gáy/lưu trữ).
- Mọi chuỗi đầu vào render PDF phải chuẩn hóa Unicode NFC (`text.normalize('NFC')`) trước khi đưa vào template.
- Bắt buộc đặt `break-inside: avoid` cho khối chữ ký và `thead { display: table-header-group; }` cho bảng dữ liệu dài.

## 7. Lỗi thường gặp & Checklist nghiệm thu

### Lỗi thực tế cần tránh
- [!] Chạy Docker Alpine/Debian thiếu font tiếng Việt có chân (Serif) khiến file PDF ra font mặc định xấu và sai căn lề.
- [!] Không đặt `break-inside: avoid` ở khối chữ ký làm tiêu đề 'ĐẠI DIỆN BÊN A' nằm cuối trang 2 còn chữ ký/con dấu nhảy sang đầu trang 3.
- [!] Khởi tạo và tắt Chromium cho mỗi request xuất PDF làm tốn RAM và CPU, dễ sập server khi nhiều người tải cùng lúc.

### Checklist đầu ra bắt buộc
- [ ] Dockerfile đã cài đủ font tiếng Việt chuẩn (Liberation Serif / Noto Serif / Times New Roman) và Playwright.
- [ ] Template HTML/CSS mẫu chuẩn thể thức Nghị định 30/2020/NĐ-CP (Quốc hiệu, Tiêu ngữ, bảng lặp header, khối chữ ký chống cắt).
- [ ] PdfRendererService có Browser Pool, chặn network ngoài (chống SSRF) và escape XSS.
- [ ] Mẫu file PDF đầu ra đã kiểm tra hiển thị tốt trên Chrome, Adobe Acrobat và khi in A4.

## 8. Hướng dẫn Cài đặt & Cấu trúc Kho

### Cài đặt trực tiếp vào dự án / công cụ AI
```bash
git clone https://github.com/vbc-official/fnt-pdf-nd30-vietnamese-renderer.git
```

- **Antigravity Plugin:** chép thư mục này vào `%USERPROFILE%\.gemini\config\plugins\fnt-pdf-nd30-vietnamese-renderer` (Windows) hoặc `~/.gemini/config/plugins/fnt-pdf-nd30-vietnamese-renderer` (macOS/Linux).
- **Standalone Skill (Antigravity / Claude Code / Codex / Cursor / Gemini CLI):** chép `skills/fnt-pdf-nd30-vietnamese-renderer/` vào `.agents/skills/fnt-pdf-nd30-vietnamese-renderer` hoặc `.claude/skills/fnt-pdf-nd30-vietnamese-renderer`.

### Cấu trúc tệp trong Repository
```text
fnt-pdf-nd30-vietnamese-renderer/
├── SKILL.md                              # Hướng dẫn chuẩn cho AI Agent (YAML + 6 mục)
├── skills/fnt-pdf-nd30-vietnamese-renderer/SKILL.md         # Bản tương thích Plugin/Agents
├── plugin.json                           # Metadata Antigravity Plugin
├── README.md                             # Tài liệu hướng dẫn đầy đủ
└── assets/icon.svg
```

## Giấy phép

MIT License - Copyright (c) 2026 Vietnam Enterprise Community Development Co., Ltd. (VBC).
