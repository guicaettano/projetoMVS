from pathlib import Path
import textwrap


ROOT = Path(__file__).resolve().parent
SOURCE = ROOT / "relatorio_passo_a_passo.md"
OUTPUT = ROOT / "relatorio_passo_a_passo.pdf"

PAGE_W = 595
PAGE_H = 842
LEFT = 46
TOP = 790
LINE_H = 14
MAX_LINES = 53
WRAP = 92


def clean_markdown(line: str) -> list[str]:
    raw = line.rstrip()
    if raw.startswith("# "):
        return ["", raw[2:].upper(), ""]
    if raw.startswith("## "):
        return ["", raw[3:], ""]
    if raw.startswith("### "):
        return ["", raw[4:], ""]
    if raw.startswith("|"):
        return [raw]
    if raw.startswith("- "):
        text = "* " + raw[2:]
        return textwrap.wrap(text, width=WRAP, subsequent_indent="  ") or [""]
    if raw[:3].isdigit() and ". " in raw[:5]:
        return textwrap.wrap(raw, width=WRAP, subsequent_indent="   ") or [""]
    if raw.startswith("```"):
        return []
    if raw == "":
        return [""]
    return textwrap.wrap(raw, width=WRAP) or [""]


def load_lines() -> list[str]:
    lines: list[str] = []
    in_code = False

    for line in SOURCE.read_text(encoding="utf-8").splitlines():
        if line.startswith("```"):
            in_code = not in_code
            lines.append("")
            continue

        if in_code:
            lines.append("    " + line.rstrip())
        else:
            lines.extend(clean_markdown(line))

    compact: list[str] = []
    blank = False
    for line in lines:
        if line == "":
            if not blank:
                compact.append(line)
            blank = True
        else:
            compact.append(line)
            blank = False
    return compact


def esc_pdf(text: str) -> bytes:
    text = text.replace("\\", "\\\\").replace("(", "\\(").replace(")", "\\)")
    return text.encode("cp1252", errors="replace")


def content_stream(lines: list[str], page_no: int, total: int) -> bytes:
    parts: list[bytes] = []
    parts.append(b"BT\n/F1 10 Tf\n")
    y = TOP
    for line in lines:
        parts.append(f"1 0 0 1 {LEFT} {y} Tm ".encode("ascii"))
        parts.append(b"(" + esc_pdf(line) + b") Tj\n")
        y -= LINE_H
    parts.append(b"/F1 8 Tf\n")
    parts.append(f"1 0 0 1 {LEFT} 30 Tm ".encode("ascii"))
    parts.append(b"(" + esc_pdf(f"Pagina {page_no} de {total}") + b") Tj\n")
    parts.append(b"ET\n")
    return b"".join(parts)


def build_pdf(pages: list[list[str]]) -> bytes:
    objects: list[bytes] = []

    def add(obj: bytes) -> int:
        objects.append(obj)
        return len(objects)

    catalog_id = add(b"")
    pages_id = add(b"")
    font_id = add(b"<< /Type /Font /Subtype /Type1 /BaseFont /Helvetica /Encoding /WinAnsiEncoding >>")

    page_ids: list[int] = []
    content_ids: list[int] = []
    total = len(pages)

    for idx, page_lines in enumerate(pages, start=1):
        stream = content_stream(page_lines, idx, total)
        content_id = add(b"<< /Length " + str(len(stream)).encode("ascii") + b" >>\nstream\n" + stream + b"endstream")
        page_id = add(
            f"<< /Type /Page /Parent {pages_id} 0 R /MediaBox [0 0 {PAGE_W} {PAGE_H}] ".encode("ascii")
            + f"/Resources << /Font << /F1 {font_id} 0 R >> >> /Contents {content_id} 0 R >>".encode("ascii")
        )
        content_ids.append(content_id)
        page_ids.append(page_id)

    kids = b" ".join(f"{pid} 0 R".encode("ascii") for pid in page_ids)
    objects[catalog_id - 1] = f"<< /Type /Catalog /Pages {pages_id} 0 R >>".encode("ascii")
    objects[pages_id - 1] = b"<< /Type /Pages /Kids [" + kids + b"] /Count " + str(len(page_ids)).encode("ascii") + b" >>"

    pdf = bytearray(b"%PDF-1.4\n%\xe2\xe3\xcf\xd3\n")
    offsets = [0]
    for i, obj in enumerate(objects, start=1):
        offsets.append(len(pdf))
        pdf.extend(f"{i} 0 obj\n".encode("ascii"))
        pdf.extend(obj)
        pdf.extend(b"\nendobj\n")

    xref_pos = len(pdf)
    pdf.extend(f"xref\n0 {len(objects) + 1}\n".encode("ascii"))
    pdf.extend(b"0000000000 65535 f \n")
    for off in offsets[1:]:
        pdf.extend(f"{off:010d} 00000 n \n".encode("ascii"))
    pdf.extend(
        f"trailer\n<< /Size {len(objects) + 1} /Root {catalog_id} 0 R >>\nstartxref\n{xref_pos}\n%%EOF\n".encode("ascii")
    )
    return bytes(pdf)


def main() -> None:
    lines = load_lines()
    pages = [lines[i:i + MAX_LINES] for i in range(0, len(lines), MAX_LINES)]
    OUTPUT.write_bytes(build_pdf(pages))
    print(f"PDF criado: {OUTPUT}")
    print(f"Paginas: {len(pages)}")


if __name__ == "__main__":
    main()
