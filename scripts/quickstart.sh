#!/usr/bin/env bash
set -euo pipefail

SKILL_ID="420"
SKILL_SLUG="fnt-pdf-nd30-vietnamese-renderer"
REPO_URL="https://github.com/vbc-official/fnt-pdf-nd30-vietnamese-renderer.git"
SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"

show_help() {
  cat <<EOF
Usage: bash scripts/quickstart.sh [--info | --inputs | --checklist | --template FILE | --validate FILE | --install DIR]
Skill: [${SKILL_ID}] ${SKILL_SLUG}
EOF
}

show_info() {
  printf 'Skill ID: %s\n' "${SKILL_ID}"
  printf 'Slug:     %s\n' "${SKILL_SLUG}"
  printf 'Repo:     %s\n' "${REPO_URL}"
}

show_inputs() {
  printf 'Required inputs for %s:\n' "${SKILL_SLUG}"
  printf '  - %s: %s\n' "Mẫu HTML/CSS văn bản (Template)" "Template Handlebars/EJS/React SSR chứa Quốc hiệu, Tiêu ngữ, Số ký hiệu, Nội dung và Khối chữ ký."
  printf '  - %s: %s\n' "Dữ liệu đầu vào (JSON Payload)" "Thông tin các bên, bảng hàng hóa/điều khoản, ngày tháng và chữ ký số/ảnh con dấu."
  printf '  - %s: %s\n' "Môi trường chạy Headless Browser" "Playwright hoặc Puppeteer kèm gói font Times New Roman / Liberation Serif cài sẵn trên container Linux."
  printf '  - %s: %s\n' "Cấu hình bảo mật XSS & SSRF" "Cơ chế escape dữ liệu người dùng và chặn tải tài nguyên mạng ngoài khi render HTML."
}

show_checklist() {
  printf 'Verification checklist for %s:\n' "${SKILL_SLUG}"
  printf '%s\n' "1. [ ] Dockerfile đã cài đủ font tiếng Việt chuẩn (Liberation Serif / Noto Serif / Times New Roman) và Playwright."
  printf '%s\n' "2. [ ] Template HTML/CSS mẫu chuẩn thể thức Nghị định 30/2020/NĐ-CP (Quốc hiệu, Tiêu ngữ, bảng lặp header, khối chữ ký chống cắt)."
  printf '%s\n' "3. [ ] PdfRendererService có Browser Pool, chặn network ngoài (chống SSRF) và escape XSS."
  printf '%s\n' "4. [ ] Mẫu file PDF đầu ra đã kiểm tra hiển thị tốt trên Chrome, Adobe Acrobat và khi in A4."
}

MODE="${1:---info}"
case "${MODE}" in
  --help|-h) show_help ;;
  --info) show_info ;;
  --inputs) show_inputs ;;
  --checklist) show_checklist ;;
  --template)
    OUT_FILE="${2:-input-template.json}"
    if command -v python >/dev/null 2>&1; then python "${SCRIPT_DIR}/run_skill.py" --template "${OUT_FILE}"; else node "${SCRIPT_DIR}/validate_skill.js" --template "${OUT_FILE}"; fi
    ;;
  --validate)
    IN_FILE="${2:?Missing input JSON file path}"
    if command -v python >/dev/null 2>&1; then python "${SCRIPT_DIR}/run_skill.py" --validate "${IN_FILE}"; else node "${SCRIPT_DIR}/validate_skill.js" --validate "${IN_FILE}"; fi
    ;;
  --install)
    TARGET_DIR="${2:-.agents/skills/${SKILL_SLUG}}"
    git clone "${REPO_URL}" "${TARGET_DIR}"
    ;;
  *)
    show_help
    exit 1
    ;;
esac
