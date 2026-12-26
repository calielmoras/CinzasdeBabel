# Retratos com outra expressão, pintados por cima dos que art_gente.py e art_sprites.py desenham. Rode depois deles.
# Uso: python3 tools/art_rostos.py    (grava art/spr/face_<quem>_<humor>.png; a lista de humores está em MOODS, no story.js)
import os
from PIL import Image, ImageDraw
SPR = os.path.join(os.path.dirname(os.path.abspath(__file__)), '..', 'art', 'spr')
C = lambda s: tuple(int(s[i:i+2], 16) for i in (1, 3, 5)) + (255,)
INK = C('#1a0f1e'); WHITE = (255, 255, 255, 255)
# olhos: x de cada um, linha de cima e largura; pele em volta; sobrancelha; boca (x, y, largura); cor da íris
ROSTO = {
  'dag':  dict(xs=(15, 24), y=20, w=4, pele='#ffd9b0', sombra='#c98468', sob='#4a2a35', ysob=18, boca=(18, 29, 5), cboca='#8a3a3a', em='#ffd9b0', iris='#3a2a5a'),
  'abrao': dict(xs=(14, 23), y=19, w=5, pele='#d9a07a', sombra='#8a5644', sob='#d8d0dc', ysob=15, boca=(17, 31, 7), cboca='#8a4a44', em='#e6e0e6', iris='#3a4a5a'),
  'sem':  dict(xs=(14, 23), y=19, w=5, pele='#d8a478', sombra='#a8704e', sob='#fbf6ee', ysob=15, boca=(17, 30, 7), cboca='#7a3434', em='#fbf6ee', iris='#8a5a1a'),
  'isca': dict(xs=(14, 23), y=20, w=5, pele='#f0bd94', sombra='#9a6248', sob='#4a1f24', ysob=16, boca=(18, 30, 6), cboca='#9a4444', em='#f0bd94', iris='#4a5a3a'),
  'ofir': dict(xs=(14, 23), y=20, w=5, pele='#e6b590', sombra='#94614a', sob='#5a2f20', ysob=16, boca=(17, 30, 8), cboca='#8a3a3a', em='#e6b590', iris='#4a3a2a'),
}
def rosto(quem, humor):
    r = ROSTO[quem]; im = Image.open(f'{SPR}/face_{quem}.png').convert('RGBA'); d = ImageDraw.Draw(im); pele = C(r['pele']); w = r['w']; y = r['y']
    x0, yb, wb = r['boca']; d.rectangle((x0-2, yb-1, x0+wb+1, yb+1), fill=C(r['em']))                  # apaga a boca
    for k, x in enumerate(r['xs']):
        d.rectangle((x-1, r['ysob']-1, x+w-1, y+5), fill=pele); dentro = x+w-1 if k == 0 else x-1; fora = x-1 if k == 0 else x+w-1
        if humor == 'triste':                                                                      # olhar baixo, sobrancelha caída para fora
            d.line((x-1, y+2, x+w-1, y+2), fill=INK); d.rectangle((x, y+3, x+w-2, y+4), fill=WHITE); d.rectangle((x+1, y+3, x+2, y+4), fill=C(r['iris'])); d.line((x, y+5, x+w-2, y+5), fill=C(r['sombra']))
            d.line((dentro, r['ysob']-1, fora, r['ysob']+1), fill=C(r['sob']), width=2 if quem != 'dag' else 1)
        elif humor == 'riso':                                                                      # olhos fechados em arco
            d.line((x-1, y+3, x, y+2), fill=INK); d.line((x+1, y+1, x+w-3, y+1), fill=INK); d.line((x+w-2, y+2, x+w-1, y+3), fill=INK); d.line((x-1, r['ysob'], x+w-1, r['ysob']), fill=C(r['sob']), width=2 if quem != 'dag' else 1)
        else:                                                                                      # susto e medo: olho aberto, íris pequena
            d.line((x-1, y-1, x+w-1, y-1), fill=INK); d.rectangle((x-1, y, x+w-1, y+4), fill=WHITE); d.rectangle((x+1, y+1, x+2, y+3), fill=C(r['iris'])); d.line((x-1, y+5, x+w-1, y+5), fill=C(r['sombra']))
            d.line((dentro, r['ysob']-2, fora, r['ysob']-1 + (humor == 'medo')), fill=C(r['sob']), width=2 if quem != 'dag' else 1)
    m = C(r['cboca'])
    if humor == 'triste': d.line((x0+1, yb, x0+wb-2, yb), fill=m); d.point((x0, yb+1), fill=m); d.point((x0+wb-1, yb+1), fill=m)
    elif humor == 'riso': d.line((x0, yb, x0+wb-1, yb), fill=m); d.line((x0+1, yb+1, x0+wb-2, yb+1), fill=m); d.point((x0-1, yb-1), fill=m); d.point((x0+wb, yb-1), fill=m); d.line((x0+1, yb, x0+wb-2, yb), fill=WHITE)
    else: d.rectangle((x0+wb//2-1, yb-1, x0+wb//2+1, yb+1), fill=INK); d.point((x0+wb//2, yb+1), fill=m)
    return im
if __name__ == '__main__':
    for quem, hs in {'dag': ('triste', 'riso', 'susto'), 'abrao': ('triste', 'riso'), 'sem': ('triste', 'medo'), 'isca': ('triste',), 'ofir': ('susto',)}.items():
        for h in hs: rosto(quem, h).save(f'{SPR}/face_{quem}_{h}.png')
