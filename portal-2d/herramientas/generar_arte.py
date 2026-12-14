"""Genera el arte pixel art de placeholder del prototipo.

Ejecutar desde la raíz del proyecto:
    python herramientas/generar_arte.py

Crea:
- arte/tiles.png                    atlas 32x16 (tile 0 = piedra, tile 1 = superficie portalable)
- arte/jugador/*.png                frames 12x16 (idle, correr, salto, caída)
- arte/portales/{naranja,azul}_N.png frames 20x10 (anillo que pulsa)
"""
from pathlib import Path
from PIL import Image, ImageDraw

RAIZ = Path(__file__).resolve().parent.parent
ARTE = RAIZ / "arte"

def lienzo(ancho, alto):
    return Image.new("RGBA", (ancho, alto), (0, 0, 0, 0))

def px(img, x, y, color):
    if 0 <= x < img.width and 0 <= y < img.height:
        img.putpixel((x, y), color)

def rect(img, x0, y0, x1, y1, color):
    for y in range(y0, y1 + 1):
        for x in range(x0, x1 + 1):
            px(img, x, y, color)

# ---------- Tiles 16x16 ----------
def generar_tiles():
    img = lienzo(32, 16)
    # Tile 0: piedra oscura con juntas de ladrillo
    piedra, junta, luz = (74, 78, 92, 255), (46, 49, 60, 255), (96, 101, 118, 255)
    rect(img, 0, 0, 15, 15, piedra)
    for y in (0, 5, 10, 15):
        rect(img, 0, y, 15, y, junta)
    for x, y0 in ((4, 1), (11, 1), (0, 6), (7, 6), (13, 6), (4, 11), (11, 11)):
        rect(img, x, y0, x, y0 + 3, junta)
    rect(img, 1, 1, 3, 1, luz)
    rect(img, 1, 7, 3, 7, luz)
    # Tile 1: panel metálico claro con franjas cian (portalable)
    base, borde, cian = (196, 206, 214, 255), (120, 132, 146, 255), (90, 220, 255, 255)
    ox = 16
    rect(img, ox, 0, ox + 15, 15, base)
    rect(img, ox, 0, ox + 15, 0, borde)
    rect(img, ox, 15, ox + 15, 15, borde)
    rect(img, ox, 0, ox, 15, borde)
    rect(img, ox + 15, 0, ox + 15, 15, borde)
    for x in (ox + 4, ox + 11):
        rect(img, x, 3, x, 12, cian)
    img.save(ARTE / "tiles.png")

# ---------- Jugador 12x16 ----------
PIEL, PELO, CHAQUETA, PANTALON, BOTA, OJO = (242, 198, 160, 255), (92, 56, 37, 255), (43, 45, 66, 255), (29, 53, 87, 255), (17, 17, 17, 255), (20, 20, 20, 255)

def cuerpo(img, dy=0):
    """Cabeza y torso, desplazados dy hacia abajo para la respiración."""
    rect(img, 3, 0 + dy, 8, 0 + dy, PELO)       # pelo
    rect(img, 3, 1 + dy, 8, 4 + dy, PIEL)       # cara
    rect(img, 3, 1 + dy, 3, 1 + dy, PELO)
    px(img, 4, 3 + dy, OJO)
    px(img, 7, 3 + dy, OJO)
    rect(img, 2, 5 + dy, 9, 9 + dy, CHAQUETA)   # torso
    rect(img, 1, 6 + dy, 1, 8 + dy, CHAQUETA)   # brazo izq
    rect(img, 10, 6 + dy, 10, 8 + dy, CHAQUETA) # brazo der
    px(img, 1, 9 + dy, PIEL)
    px(img, 10, 9 + dy, PIEL)

def jugador_idle(n):
    img = lienzo(12, 16)
    dy = 0 if n == 0 else 1
    cuerpo(img, dy)
    rect(img, 3, 10 + dy, 4, 13, PANTALON)
    rect(img, 7, 10 + dy, 8, 13, PANTALON)
    rect(img, 3, 14, 4, 14, BOTA)
    rect(img, 7, 14, 8, 14, BOTA)
    return img

def jugador_correr(n):
    img = lienzo(12, 16)
    cuerpo(img)
    # piernas alternadas
    patrones = [
        ((2, 12, 4, 13), (7, 10, 8, 13)),
        ((3, 11, 4, 13), (6, 12, 7, 13)),
        ((5, 10, 7, 13), (4, 12, 5, 13)),
        ((6, 11, 7, 13), (2, 12, 3, 13)),
    ]
    a, b = patrones[n]
    rect(img, a[0], a[1], a[2], a[3], PANTALON)
    rect(img, b[0], b[1], b[2], b[3], PANTALON)
    rect(img, a[0], a[3] + 1, a[2], a[3] + 1, BOTA)
    rect(img, b[0], b[3] + 1, b[2], b[3] + 1, BOTA)
    return img

def jugador_salto():
    img = lienzo(12, 16)
    cuerpo(img)
    rect(img, 2, 10, 4, 12, PANTALON)
    rect(img, 7, 10, 9, 11, PANTALON)
    rect(img, 2, 13, 4, 13, BOTA)
    rect(img, 8, 12, 9, 12, BOTA)
    return img

def jugador_caida():
    img = lienzo(12, 16)
    cuerpo(img)
    rect(img, 3, 10, 4, 12, PANTALON)
    rect(img, 7, 10, 8, 12, PANTALON)
    rect(img, 3, 13, 4, 13, BOTA)
    rect(img, 7, 13, 8, 13, BOTA)
    return img

def generar_jugador():
    d = ARTE / "jugador"
    for n in range(2):
        jugador_idle(n).save(d / f"idle_{n}.png")
    for n in range(4):
        jugador_correr(n).save(d / f"correr_{n}.png")
    jugador_salto().save(d / "salto.png")
    jugador_caida().save(d / "caida.png")

# ---------- Portales 20x10 ----------
COLORES_PORTAL = {
    "naranja": ((255, 140, 0), (255, 214, 120)),   # #ff8c00
    "azul": ((0, 128, 255), (150, 210, 255)),      # #0080ff
}

def generar_portales():
    for nombre, (principal, claro) in COLORES_PORTAL.items():
        for n in range(4):
            img = lienzo(20, 10)
            d = ImageDraw.Draw(img)
            # anillo exterior que pulsa en grosor, interior con brillo
            grosor = 1 if n in (0, 2) else 2
            d.ellipse((0, 0, 19, 9), fill=principal + (255,))
            d.ellipse((grosor + 1, 2, 18 - grosor, 7), fill=(20, 24, 36, 255))
            brillo = claro + (255,) if n % 2 == 0 else principal + (255,)
            d.ellipse((5 + n % 2, 3, 14 - n % 2, 6), fill=brillo)
            img.save(ARTE / "portales" / f"{nombre}_{n}.png")

if __name__ == "__main__":
    generar_tiles()
    generar_jugador()
    generar_portales()
    print("Arte generado en", ARTE)
