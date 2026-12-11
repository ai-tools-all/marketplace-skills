---
name: two-up
description: Impose a PDF 2-up — two source pages side by side on one landscape sheet, for printing a book at half the paper. Use when asked to make a PDF 2-up / two-up / "2 pages per sheet" / side-by-side / booklet-style, to halve a PDF's page count for printing, or to tighten the gutter, trim page whitespace, or add a binding margin on an imposed PDF.
---

# 2-up PDF imposition

`scripts/pdf2up` takes a PDF and emits one where each landscape sheet carries two
consecutive source pages, left and right. 687 pages become 344 sheets.

It is a [uv](https://docs.astral.sh/uv/) inline script — dependencies are declared in
its header, so it needs no install and no virtualenv. First run resolves `pypdf` into
uv's cache; later runs start instantly.

```bash
scripts/pdf2up book.pdf                          # -> "book 2up.pdf" beside the input
scripts/pdf2up book.pdf out.pdf --paper a4       # fit onto A4 landscape
scripts/pdf2up book.pdf --trim 34 --margin-left 36
scripts/pdf2up book.pdf --pages 1-100 --rtl
```

## Options

| flag | effect |
|---|---|
| `--paper` | `auto` (default — sheet sized to the content, so nothing is rescaled), `a4`/`a3`/`letter`/`legal`/`tabloid`, or `WxH` in points |
| `--trim` | crop each **source** page: `N`, `LR,TB`, or `L,R,T,B` in points |
| `--margin` | space around the finished **sheet**, same forms as `--trim` |
| `--margin-left/-right/-top/-bottom` | override one side |
| `--gutter` | extra space between the two pages |
| `--divider` | dashed hairline down the middle, as a fold/cut guide |
| `--rtl` | right-to-left order, for Urdu/Arabic-style books |
| `--pages` | range, e.g. `1-100,150,200-` |
| `--password` | for encrypted input |
| `--no-optimize` | skip the closing qpdf pass |

## The gap in the middle is not a setting

The most common complaint about a 2-up is that the two pages sit too far apart. That
gap is **not** the gutter — it is the two facing pages' own inner margins added
together, so a book with 45pt side margins shows a ~90pt trench down the middle no
matter what `--gutter` is set to. Close it with `--trim`, which crops the source
pages, then use `--margin-left` to put back a binding margin on the outside:

```bash
scripts/pdf2up book.pdf --trim 34,34,32,26 --margin 10 --margin-left 34
```

### Pick trim values by measuring, not guessing

Too much trim silently eats content, so measure the real ink bounds first. Render a
sample of pages at 72dpi (1px ≈ 1pt) and take the minimum whitespace across them:

```python
# uv run --with pillow python - <<'PY'   (after: pdftoppm -r 72 -gray -png in.pdf /tmp/s)
from PIL import Image
import glob
for f in sorted(glob.glob("/tmp/s-*.png")):
    im = Image.open(f).convert("L").point(lambda v: 255 if v < 235 else 0)
    W, H = im.size
    l, t, r, b = im.getbbox()
    print(f, "L", l, "R", W - r, "T", t, "B", H - b)
PY
```

Trim to a little less than the minimum. Sample across the whole document — a chapter
opener or a full-page table will have tighter margins than a body page.

Scanned/downloaded books often carry a watermark footer (`Downloaded from …`) in a
band of its own near the bottom edge. Profile the ink row by row to find where that
band ends and real content begins, then set the bottom trim between the two — that
removes the watermark cleanly instead of slicing the glyphs in half.

## Implementation notes

- **Clipping rides on the cropbox.** Trimmed-off content must not spill into the
  facing page or the margins. Wrapping each merge in an explicit `q … re W n … Q`
  does *not* work: pypdf's `_merge_page_writer` calls `isolate_graphics_state()` on
  the existing content, which closes your clip before the merged page is drawn. What
  works is setting the source page's **cropbox** — pypdf emits `re W n` from the
  cropbox inside the merged page's own content stream, so the clip travels with the
  page's ctm. The script therefore writes the trim into the cropbox and lets geometry
  fall out of it.
- **Page rotation.** `--trim` sides refer to the page *as displayed*. For a page with
  `/Rotate 90`, 180 or 270 the sides are remapped onto the page's own axes before the
  cropbox is written.
- **Imposition bloats files ~10x** because resources are copied per sheet. The script
  closes with a `qpdf --object-streams=generate --recompress-flate` pass when qpdf is
  on PATH; on a 687-page book that turned 70MB back into 7.8MB. `--no-optimize` skips
  it.
- **Encrypted inputs** are decrypted with an empty password by default, so
  print-restricted PDFs come out printable.
- Sheets are sized per pair, so mixed page sizes in one document are handled.
