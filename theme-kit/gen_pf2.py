"""Build GRUB PF2 bitmap fonts from a TTF (stand-in for grub-mkfont, which is not available on Windows).

PF2 layout (all integers big-endian):
  FILE "PFF2" | NAME | FAMI | WEIG | SLAN | PTSZ | MAXW | MAXH | ASCE | DESC | CHIX | DATA
  CHIX entry : u32 code point, u8 flags (0), u32 absolute file offset of the glyph
  glyph      : u16 width, u16 height, s16 x offset, s16 y offset (bottom edge above baseline), s16 advance,
               then width*height bits, row-major, MSB first, no per-row padding.

Usage: python gen_pf2.py <ttf> <pixel size> <"Font Name Weight Size"> <family> <normal|bold> <out.pf2>
Also importable: read_pf2() / render() are used to render a proof image from the finished file.
"""
import struct
import sys
from PIL import Image, ImageDraw, ImageFont

CODEPOINTS = (
    list(range(0x20, 0x7F))            # ASCII
    + list(range(0xA0, 0x100))         # Latin-1
    + [0x2013, 0x2014, 0x2018, 0x2019, 0x201C, 0x201D, 0x2022, 0x2026, 0x00B7,
       0x2190, 0x2191, 0x2192, 0x2193, 0x2500, 0x2502, 0x250C, 0x2510, 0x2514, 0x2518,
       0x25A0, 0x25B6, 0x25B8, 0x2713]
)


def rasterise(font, ch, pad):
    """Return (width, height, xoff, yoff, bits) for one character, 1-bit, relative to the baseline origin."""
    size = pad * 4
    img = Image.new("1", (size, size), 0)
    ox, base = pad, pad * 2
    ImageDraw.Draw(img).text((ox, base), ch, font=font, fill=1, anchor="ls")
    box = img.getbbox()
    if box is None:
        return 0, 0, 0, 0, []
    x0, y0, x1, y1 = box
    crop = img.crop(box)
    px = crop.load()
    w, h = crop.size
    bits = [1 if px[x, y] else 0 for y in range(h) for x in range(w)]
    return w, h, x0 - ox, base - y1, bits


def pack_bits(bits):
    out = bytearray((len(bits) + 7) // 8)
    for i, b in enumerate(bits):
        if b:
            out[i >> 3] |= 0x80 >> (i & 7)
    return bytes(out)


def section(tag, payload):
    return tag.encode("ascii") + struct.pack(">I", len(payload)) + payload


def build(ttf, size, name, family, weight, out_path):
    font = ImageFont.truetype(ttf, size, layout_engine=ImageFont.Layout.BASIC)
    ascent, descent = font.getmetrics()
    pad = size * 3
    notdef = rasterise(font, chr(0xFFFF), pad)

    glyphs = []
    for cp in sorted(set(CODEPOINTS)):
        g = rasterise(font, chr(cp), pad)
        if cp > 0x7E and g == notdef:      # not in the font: leave it to GRUB's fallback font
            continue
        adv = int(round(font.getlength(chr(cp))))
        glyphs.append((cp, g, adv))

    max_w = max(max(g[0] for _, g, _ in glyphs), max(a for _, _, a in glyphs))
    max_h = max(ascent + descent, max(g[1] for _, g, _ in glyphs))

    head = b"".join([
        section("FILE", b"PFF2"),
        section("NAME", name.encode("ascii") + b"\0"),
        section("FAMI", family.encode("ascii") + b"\0"),
        section("WEIG", weight.encode("ascii") + b"\0"),
        section("SLAN", b"normal\0"),
        section("PTSZ", struct.pack(">H", size)),
        section("MAXW", struct.pack(">H", max_w)),
        section("MAXH", struct.pack(">H", max_h)),
        section("ASCE", struct.pack(">H", ascent)),
        section("DESC", struct.pack(">H", descent)),
    ])
    chix_len = 9 * len(glyphs)
    data_start = len(head) + 8 + chix_len + 8      # CHIX header + entries + DATA header

    index = bytearray()
    data = bytearray()
    for cp, (w, h, xo, yo, bits), adv in glyphs:
        index += struct.pack(">IBI", cp, 0, data_start + len(data))
        data += struct.pack(">HHhhh", w, h, xo, yo, adv) + pack_bits(bits)

    blob = head + b"CHIX" + struct.pack(">I", chix_len) + bytes(index) + b"DATA" + struct.pack(">I", 0xFFFFFFFF) + bytes(data)
    with open(out_path, "wb") as fh:
        fh.write(blob)
    return len(glyphs), ascent, descent, max_w, max_h, len(blob)


def read_pf2(path):
    """Parse a PF2 file the way GRUB does; raises on any structural problem."""
    raw = open(path, "rb").read()
    pos, info, chix = 0, {}, None
    while True:
        tag = raw[pos:pos + 4].decode("ascii")
        length = struct.unpack(">I", raw[pos + 4:pos + 8])[0]
        pos += 8
        if tag == "DATA":
            break
        body = raw[pos:pos + length]
        pos += length
        if tag == "FILE":
            assert body == b"PFF2", "bad magic"
        elif tag in ("NAME", "FAMI", "WEIG", "SLAN"):
            info[tag] = body.rstrip(b"\0").decode("ascii")
        elif tag in ("PTSZ", "MAXW", "MAXH", "ASCE", "DESC"):
            info[tag] = struct.unpack(">H", body)[0]
        elif tag == "CHIX":
            chix = body
    assert chix and len(chix) % 9 == 0, "bad CHIX"
    for key in ("MAXW", "MAXH", "ASCE", "DESC"):
        assert info.get(key, 0) > 0, key + " must be non-zero (GRUB rejects the font otherwise)"
    glyphs, last = {}, -1
    for i in range(0, len(chix), 9):
        cp, flags, off = struct.unpack(">IBI", chix[i:i + 9])
        assert cp > last, "CHIX not strictly ascending"
        last = cp
        w, h, xo, yo, adv = struct.unpack(">HHhhh", raw[off:off + 10])
        nbytes = (w * h + 7) // 8
        assert off + 10 + nbytes <= len(raw), "glyph runs past end of file"
        glyphs[cp] = (w, h, xo, yo, adv, raw[off + 10:off + 10 + nbytes])
    return info, glyphs


def render(path, text, fg=(236, 234, 230), bg=(10, 10, 11), scale=1):
    info, glyphs = read_pf2(path)
    asc, desc = info["ASCE"], info["DESC"]
    width = sum(glyphs.get(ord(c), glyphs[0x3F])[4] for c in text) + 8
    img = Image.new("RGB", (width, asc + desc + 8), bg)
    px = img.load()
    x, base = 4, 4 + asc
    for c in text:
        w, h, xo, yo, adv, bits = glyphs.get(ord(c), glyphs[0x3F])
        for i in range(w * h):
            if bits[i >> 3] & (0x80 >> (i & 7)):
                gx, gy = x + xo + i % w, base - yo - h + i // w
                if 0 <= gx < img.width and 0 <= gy < img.height:
                    px[gx, gy] = fg
        x += adv
    return img.resize((img.width * scale, img.height * scale), Image.NEAREST) if scale > 1 else img


if __name__ == "__main__":
    ttf, size, name, family, weight, out = sys.argv[1], int(sys.argv[2]), sys.argv[3], sys.argv[4], sys.argv[5], sys.argv[6]
    n, a, d, mw, mh, nbytes = build(ttf, size, name, family, weight, out)
    info, glyphs = read_pf2(out)
    print(f"{out}: '{info['NAME']}' {n} glyphs, ascent {a}, descent {d}, max {mw}x{mh}, {nbytes} bytes, re-read OK ({len(glyphs)} glyphs)")
