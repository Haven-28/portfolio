"""유튜브 댓글 카드 PNG (ep2 스타일: 3120폭, 회색 둥근 박스, 아이디 없이 내용 + 좋아요).
사용:  python build_comments.py comments.json <출력폴더>
comments.json = [{"name": "c1_algorithm", "text": "댓글 원문", "likes": "1.9천"}, ...]
"""
import json, sys
from pathlib import Path
from PIL import Image, ImageDraw, ImageFont

ASSETS = Path(__file__).resolve().parent.parent / "assets"
W, OUTER, BOX, WHITE, GRAY = 3120, (15, 15, 15), (31, 31, 31), (255, 255, 255), (170, 170, 170)

def font(size):
    for p in [Path.home() / "Library/Fonts/NotoSansKR-Regular.ttf", Path("/Library/Fonts/NotoSansKR-Regular.ttf"),
              Path("/System/Library/Fonts/AppleSDGothicNeo.ttc")]:
        if p.exists(): return ImageFont.truetype(str(p), size)
    sys.exit("한글 폰트 없음: Noto Sans KR 설치 필요")

FT, FN = font(98), font(72)
X0, TOP, LH, MAXW = 123, 118, 132, W - 123 - 160
UP, DOWN = Image.open(ASSETS / "thumb_up.png"), Image.open(ASSETS / "thumb_down.png")

def wrap(d, text):
    lines, cur = [], ""
    for ch in text:
        if d.textlength(cur + ch, font=FT) > MAXW:
            cut = cur.rfind(" ")
            if cut > 0: lines.append(cur[:cut]); cur = cur[cut + 1:] + ch
            else: lines.append(cur); cur = ch
        else: cur += ch
    lines.append(cur)
    return lines[:3]

def card(out, name, text, likes):
    lines = wrap(ImageDraw.Draw(Image.new("RGB", (10, 10))), text)
    H = 516 + LH * (len(lines) - 1)
    im = Image.new("RGB", (W, H), OUTER); d = ImageDraw.Draw(im)
    d.rounded_rectangle((0, 0, W - 1, H - 1), 96, fill=BOX)
    for i, l in enumerate(lines): d.text((X0, TOP + LH * i), l, font=FT, fill=WHITE)
    iy = H - 516 + 300
    im.paste(UP, (110, iy)); d.text((265, iy + 60), likes, font=FN, fill=GRAY, anchor="lm"); im.paste(DOWN, (470, iy))
    im.save(out / f"{name}.png"); print("saved", name, f"{len(lines)}줄", f"{W}x{H}")

if __name__ == "__main__":
    items = json.load(open(sys.argv[1])); out = Path(sys.argv[2]); out.mkdir(parents=True, exist_ok=True)
    for c in items: card(out, c["name"], c["text"], c["likes"])
