#!/usr/bin/env node
"use strict";

const fs = require("fs");
const path = require("path");

const SKILL_SPEC = {
  "id": "420",
  "slug": "fnt-pdf-nd30-vietnamese-renderer",
  "title": "Xuất file PDF tiếng Việt chuẩn thể thức Nghị định 30/2020 từ HTML/Playwright",
  "description": "Xây dựng dịch vụ xuất file PDF tiếng Việt (hợp đồng, công văn, báo giá, chứng từ) đạt chuẩn thể thức văn bản hành chính Nghị định 30/2020/NĐ-CP từ HTML/CSS bằng Playwright/Puppeteer với font Times New Roman/Noto Serif, lề chuẩn và ngắt trang sạch.",
  "category": "Tích hợp Web/App & Fintech Việt Nam",
  "language": "vi",
  "nd30Compliant": false,
  "inputsRequired": [
    {
      "field": "Mẫu HTML/CSS văn bản (Template)",
      "detail": "Template Handlebars/EJS/React SSR chứa Quốc hiệu, Tiêu ngữ, Số ký hiệu, Nội dung và Khối chữ ký."
    },
    {
      "field": "Dữ liệu đầu vào (JSON Payload)",
      "detail": "Thông tin các bên, bảng hàng hóa/điều khoản, ngày tháng và chữ ký số/ảnh con dấu."
    },
    {
      "field": "Môi trường chạy Headless Browser",
      "detail": "Playwright hoặc Puppeteer kèm gói font Times New Roman / Liberation Serif cài sẵn trên container Linux."
    },
    {
      "field": "Cấu hình bảo mật XSS & SSRF",
      "detail": "Cơ chế escape dữ liệu người dùng và chặn tải tài nguyên mạng ngoài khi render HTML."
    }
  ],
  "workflowSteps": [
    {
      "stepTitle": "Cài đặt Font chuẩn tiếng Việt và cấu hình CSS @page",
      "actions": [
        "Cài đặt font Times New Roman (hoặc font tương thích chuẩn metric Liberation Serif / Noto Serif) trực tiếp trong Docker image để không bị fallback sang font xấu trên Linux.",
        "Khai báo CSS `@page { size: A4; margin: 20mm 15mm 20mm 30mm; }` và sử dụng `font-family: 'Times New Roman', 'Liberation Serif', serif;` với `font-size: 13.5pt; line-height: 1.4;`."
      ]
    },
    {
      "stepTitle": "Thiết kế Header Quốc hiệu - Tiêu ngữ và Khối chữ ký chuẩn NĐ 30",
      "actions": [
        "Dùng layout bảng 2 cột cho phần đầu: cột trái là Tên cơ quan/Doanh nghiệp và Số ký hiệu; cột phải là 'CỘNG HÒA XÃ HỘI CHỦ NGHĨA VIỆT NAM' (in hoa, đậm) và 'Độc lập - Tự do - Hạnh phúc' (in thường, đậm, có gạch chân ngắn phía dưới).",
        "Đặt thuộc tính CSS `break-inside: avoid; page-break-inside: avoid;` cho khối chữ ký và các dòng bảng `tr` để không bao giờ bị ngắt đôi chữ ký sang trang mới."
      ]
    },
    {
      "stepTitle": "Chống lỗi vỡ bảng nhiều trang và đánh số trang",
      "actions": [
        "Với bảng dài nhiều trang, đặt `thead { display: table-header-group; }` để tiêu đề bảng tự động lặp lại ở đầu trang mới.",
        "Dùng tùy chọn `displayHeaderFooter: true` của Playwright `page.pdf()` với `footerTemplate` để đánh số trang tự động (`Trang <span class=\"pageNumber\"></span> / <span class=\"totalPages\"></span>`)."
      ]
    },
    {
      "stepTitle": "Tối ưu hiệu năng và bảo mật khi Render bằng Playwright",
      "actions": [
        "Tái sử dụng một instance Chromium Browser (hoặc Browser Pool) và mở `BrowserContext` mới cho mỗi request thay vì khởi động lại trình duyệt mỗi lần.",
        "Chặn tất cả request ra mạng ngoài (route.abort) và chỉ cho phép tải tài nguyên nội bộ/base64, đồng thời escape toàn bộ biến người dùng để chống XSS/SSRF."
      ]
    },
    {
      "stepTitle": "Chuẩn hóa Unicode NFC và kiểm thử bản in thực tế",
      "actions": [
        "Chạy `.normalize('NFC')` trên toàn bộ chuỗi văn bản đầu vào để tránh lỗi rớt dấu tiếng Việt khi dữ liệu copy từ macOS (NFD).",
        "Xuất thử mẫu PDF dài 1 trang, 3 trang và 10 trang có bảng dài, kiểm tra trực quan lề in, dấu tiếng Việt và vị trí chữ ký số."
      ]
    }
  ],
  "rules": [
    "Lề chuẩn A4 theo Nghị định 30/2020/NĐ-CP: Top 20mm, Right 15mm, Bottom 20mm, Left 30mm (lề trái rộng hơn để đóng gáy/lưu trữ).",
    "Mọi chuỗi đầu vào render PDF phải chuẩn hóa Unicode NFC (`text.normalize('NFC')`) trước khi đưa vào template.",
    "Bắt buộc đặt `break-inside: avoid` cho khối chữ ký và `thead { display: table-header-group; }` cho bảng dữ liệu dài."
  ],
  "pitfalls": [
    "Chạy Docker Alpine/Debian thiếu font tiếng Việt có chân (Serif) khiến file PDF ra font mặc định xấu và sai căn lề.",
    "Không đặt `break-inside: avoid` ở khối chữ ký làm tiêu đề 'ĐẠI DIỆN BÊN A' nằm cuối trang 2 còn chữ ký/con dấu nhảy sang đầu trang 3.",
    "Khởi tạo và tắt Chromium cho mỗi request xuất PDF làm tốn RAM và CPU, dễ sập server khi nhiều người tải cùng lúc."
  ],
  "checklist": [
    "Dockerfile đã cài đủ font tiếng Việt chuẩn (Liberation Serif / Noto Serif / Times New Roman) và Playwright.",
    "Template HTML/CSS mẫu chuẩn thể thức Nghị định 30/2020/NĐ-CP (Quốc hiệu, Tiêu ngữ, bảng lặp header, khối chữ ký chống cắt).",
    "PdfRendererService có Browser Pool, chặn network ngoài (chống SSRF) và escape XSS.",
    "Mẫu file PDF đầu ra đã kiểm tra hiển thị tốt trên Chrome, Adobe Acrobat và khi in A4."
  ]
};

function buildTemplate() {
  const tpl = {};
  for (const item of SKILL_SPEC.inputsRequired) {
    tpl[item.field] = "";
  }
  return tpl;
}

function validateInput(payload) {
  const present = [];
  const missing = [];
  for (const item of SKILL_SPEC.inputsRequired) {
    const val = payload[item.field];
    if (val === undefined || val === null || String(val).trim() === "") missing.push(item.field);
    else present.push(item.field);
  }
  const total = SKILL_SPEC.inputsRequired.length;
  const score = total > 0 ? Math.round((present.length / total) * 1000) / 10 : 100;
  return { slug: SKILL_SPEC.slug, ready: missing.length === 0, readinessPercent: score, presentFields: present, missingFields: missing };
}

function main() {
  const args = process.argv.slice(2);
  const tplIdx = args.indexOf("--template");
  if (tplIdx !== -1 && args[tplIdx + 1]) {
    const target = path.resolve(args[tplIdx + 1]);
    fs.writeFileSync(target, JSON.stringify(buildTemplate(), null, 2) + "\n", "utf8");
    console.log("Created template:", target);
    return;
  }
  const valIdx = args.indexOf("--validate");
  if (valIdx !== -1 && args[valIdx + 1]) {
    const result = validateInput(JSON.parse(fs.readFileSync(path.resolve(args[valIdx + 1]), "utf8")));
    console.log(JSON.stringify(result, null, 2));
    if (!result.ready) process.exitCode = 2;
    return;
  }
  if (args.includes("--checklist")) {
    SKILL_SPEC.checklist.forEach((item, i) => console.log(`${i + 1}. [ ] ${item}`));
    return;
  }
  console.log(JSON.stringify({
    id: SKILL_SPEC.id,
    slug: SKILL_SPEC.slug,
    title: SKILL_SPEC.title,
    category: SKILL_SPEC.category,
    requiredFields: SKILL_SPEC.inputsRequired.map((x) => x.field),
  }, null, 2));
}

if (require.main === module) {
  main();
}

module.exports = { SKILL_SPEC, buildTemplate, validateInput };
