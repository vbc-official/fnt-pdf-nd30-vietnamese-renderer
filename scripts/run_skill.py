#!/usr/bin/env python3
"""Python runner and input validator for fnt-pdf-nd30-vietnamese-renderer."""

import argparse
import json
import sys
from pathlib import Path
from typing import Any, Dict, List

SKILL_SPEC: Dict[str, Any] = json.loads(r"""{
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
}""")


def build_template() -> Dict[str, str]:
    """Create starter JSON keyed by every required field."""
    return {item["field"]: "" for item in SKILL_SPEC["inputsRequired"]}


def validate_payload(payload: Dict[str, Any]) -> Dict[str, Any]:
    """Validate input JSON against required fields."""
    missing: List[str] = []
    present: List[str] = []
    for item in SKILL_SPEC["inputsRequired"]:
        field = item["field"]
        val = payload.get(field)
        if val is None or (isinstance(val, str) and not val.strip()):
            missing.append(field)
        else:
            present.append(field)
    total = len(SKILL_SPEC["inputsRequired"])
    score = round((len(present) / total) * 100, 1) if total else 100.0
    return {
        "skill": SKILL_SPEC["slug"],
        "ready": len(missing) == 0,
        "readinessPercent": score,
        "presentFields": present,
        "missingFields": missing,
    }


def render_runbook(payload: Dict[str, Any]) -> str:
    """Render structured Markdown runbook from supplied inputs."""
    lines = [
        f"# Runbook: [{SKILL_SPEC['id']}] {SKILL_SPEC['title']}",
        f"- Category: {SKILL_SPEC['category']}",
        "",
        "## Provided Inputs",
    ]
    for item in SKILL_SPEC["inputsRequired"]:
        field = item["field"]
        lines.append(f"- **{field}**: {payload.get(field, '<missing>')}")
    lines.append("")
    lines.append("## Workflow Steps")
    for idx, step in enumerate(SKILL_SPEC["workflowSteps"], start=1):
        lines.append(f"{idx}. **{step['stepTitle']}**")
        for act in step["actions"]:
            lines.append(f"   - {act}")
    lines.append("")
    lines.append("## Checklist")
    for chk in SKILL_SPEC["checklist"]:
        lines.append(f"- [ ] {chk}")
    return "\n".join(lines)


def main() -> int:
    parser = argparse.ArgumentParser(description=f"Runner for {SKILL_SPEC['slug']}")
    parser.add_argument("--info", action="store_true")
    parser.add_argument("--checklist", action="store_true")
    parser.add_argument("--template", metavar="FILE")
    parser.add_argument("--validate", metavar="FILE")
    parser.add_argument("--runbook", metavar="FILE")
    args = parser.parse_args()

    if args.template:
        out_path = Path(args.template)
        out_path.write_text(json.dumps(build_template(), indent=2, ensure_ascii=False) + "\n", encoding="utf-8")
        print(f"Wrote starter input template to {out_path}")
        return 0
    if args.validate:
        data = json.loads(Path(args.validate).read_text(encoding="utf-8"))
        report = validate_payload(data)
        print(json.dumps(report, indent=2, ensure_ascii=False))
        return 0 if report["ready"] else 2
    if args.runbook:
        data = json.loads(Path(args.runbook).read_text(encoding="utf-8"))
        print(render_runbook(data))
        return 0
    if args.checklist:
        for idx, chk in enumerate(SKILL_SPEC["checklist"], start=1):
            print(f"{idx}. [ ] {chk}")
        return 0

    print(json.dumps({
        "id": SKILL_SPEC["id"],
        "slug": SKILL_SPEC["slug"],
        "title": SKILL_SPEC["title"],
        "category": SKILL_SPEC["category"],
        "requiredInputCount": len(SKILL_SPEC["inputsRequired"]),
        "workflowStepCount": len(SKILL_SPEC["workflowSteps"]),
    }, indent=2, ensure_ascii=False))
    return 0


if __name__ == "__main__":
    sys.exit(main())
