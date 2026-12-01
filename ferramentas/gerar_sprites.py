"""Gera os sprites em pixel art do Sertão Veredas.

Uso (na raiz do projeto):
    python3 ferramentas/gerar_sprites.py

Requer Pillow e NumPy (pip install pillow numpy).
Os PNGs são gravados em assets/arte/. Para mudar cores ou formas,
edite as paletas e parâmetros abaixo e rode o script de novo.
"""

import math
import os
import random

import numpy as np
from PIL import Image

RAIZ = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
SAIDA = os.path.join(RAIZ, "assets", "arte")

BAYER = np.array(
    [[0, 8, 2, 10], [12, 4, 14, 6], [3, 11, 1, 9], [15, 7, 13, 5]], dtype=float
) / 16.0


def cor(h, a=255):
    h = h.lstrip("#")
    return (int(h[0:2], 16), int(h[2:4], 16), int(h[4:6], 16), a)


def misturar(c1, c2, t):
    return tuple(int(round(int(c1[i]) + (int(c2[i]) - int(c1[i])) * t)) for i in range(4))


def ruido(x, y, semente=0):
    """Ruído determinístico entre 0 e 1."""
    n = (x * 374761393 + y * 668265263 + semente * 982451653) & 0xFFFFFFFF
    n = ((n ^ (n >> 13)) * 1274126177) & 0xFFFFFFFF
    return ((n ^ (n >> 16)) & 0xFFFF) / 65535.0


def quantizar(v, niveis, x, y):
    """Converte v (0..1) num índice de 0 a niveis-1 com pontilhado Bayer."""
    v = min(max(v, 0.0), 1.0)
    f = v * (niveis - 1)
    base = int(math.floor(f))
    if f - base > BAYER[y % 4, x % 4]:
        base += 1
    return min(base, niveis - 1)


def nova_imagem(w, h):
    return np.zeros((h, w, 4), dtype=np.uint8)


def salvar(img, *caminho):
    destino = os.path.join(SAIDA, *caminho)
    os.makedirs(os.path.dirname(destino), exist_ok=True)
    Image.fromarray(img, "RGBA").save(destino)
    return destino


def contornar(img, material, cores_contorno):
    """Pinta 1 px de contorno em volta dos pixels opacos."""
    h, w = material.shape
    saida = img.copy()
    for y in range(h):
        for x in range(w):
            if material[y, x]:
                continue
            for dx, dy in ((1, 0), (-1, 0), (0, 1), (0, -1)):
                nx, ny = x + dx, y + dy
                if 0 <= nx < w and 0 <= ny < h and material[ny, nx]:
                    saida[y, x] = cores_contorno[material[ny, nx]]
                    break
    return saida


def desenhar_texto(img, linhas, mapa, x0=0, y0=0):
    for y, linha in enumerate(linhas):
        for x, ch in enumerate(linha):
            if ch in mapa:
                img[y0 + y, x0 + x] = mapa[ch]


# ---------------------------------------------------------------------------
# Chão do sertão (célula do tabuleiro), 32x32
# ---------------------------------------------------------------------------

PALETA_CHAO = [cor("#8f5a33"), cor("#a96d3f"), cor("#c08450"), cor("#d39b62")]
CHAO_RACHADURA = cor("#5a3420")
CHAO_BORDA_RACHA = cor("#e2b47a")
PEDRA = [cor("#d8c4a6"), cor("#a8927a"), cor("#7a6552")]
CAPIM = [cor("#b8a45a"), cor("#8a7a3e")]


def gerar_rachaduras(n, semente):
    rng = random.Random(semente)
    racha = np.zeros((n, n), dtype=bool)

    def caminhar(x, y, dx, dy, passos, pode_ramificar):
        for _ in range(passos):
            racha[y % n, x % n] = True
            x += dx
            y += dy
            if rng.random() < 0.4:
                if dx != 0:
                    y += rng.choice((-1, 1))
                else:
                    x += rng.choice((-1, 1))
            if pode_ramificar and rng.random() < 0.12:
                caminhar(x, y, dy or rng.choice((-1, 1)), dx or rng.choice((-1, 1)),
                         rng.randint(3, 5), False)

    caminhar(3, 9, 1, 0, 13, True)
    caminhar(19, 22, 1, 0, 11, True)
    caminhar(24, 4, 0, 1, 7, False)
    return racha


def chao(destacado=False):
    n = 32
    img = nova_imagem(n, n)
    racha = gerar_rachaduras(n, 7)
    for y in range(n):
        for x in range(n):
            t = 2 * math.pi / n
            v = (0.5 + 0.16 * math.sin(t * (x + 2 * y))
                 + 0.12 * math.sin(t * (3 * x - y) + 1.3)
                 + 0.10 * math.sin(t * (2 * x + 3 * y) + 2.1)
                 + (ruido(x, y, 1) - 0.5) * 0.3)
            img[y, x] = PALETA_CHAO[quantizar(v, 4, x, y)]
    for y in range(n):
        for x in range(n):
            if racha[y, x]:
                img[y, x] = CHAO_RACHADURA
            elif racha[(y - 1) % n, x]:
                img[y, x] = CHAO_BORDA_RACHA

    # pedrinhas (canto claro em cima à esquerda, sombra embaixo)
    for px, py, larg in ((7, 20, 3), (26, 13, 2), (13, 28, 2), (28, 29, 2)):
        for dy in range(2):
            for dx in range(larg):
                img[py + dy, px + dx] = PEDRA[0] if (dx == 0 and dy == 0) else PEDRA[1]
        for dx in range(1, larg + 1):
            img[(py + 2) % n, (px + dx) % n] = PEDRA[2]

    # tufo de capim seco
    tufo = [(0, 0, 1), (1, -1, 0), (1, -2, 0), (2, 0, 1), (3, -1, 0), (-1, -1, 1), (2, -1, 1)]
    for tx, ty in ((5, 5), (16, 16)):
        for dx, dy, c in tufo:
            img[(ty + dy) % n, (tx + dx) % n] = CAPIM[c]

    if destacado:
        luz = cor("#ffe9a8")
        for y in range(n):
            for x in range(n):
                img[y, x] = misturar(tuple(img[y, x]), luz, 0.22)
        moldura = cor("#fff3c4")
        moldura_suave = cor("#f2cf72")
        for i in range(n):
            for x, y in ((i, 0), (i, n - 1), (0, i), (n - 1, i)):
                img[y, x] = moldura_suave
        for cx, cy in ((0, 0), (n - 1, 0), (0, n - 1), (n - 1, n - 1)):
            sx = 1 if cx == 0 else -1
            sy = 1 if cy == 0 else -1
            for k in range(6):
                img[cy, cx + sx * k] = moldura
                img[cy + sy * k, cx] = moldura
                img[cy + sy, cx + sx * k] = moldura
                img[cy + sy * k, cx + sx] = moldura
    return img


# ---------------------------------------------------------------------------
# Árvores da caatinga, 32x32, em três estados de vida
# ---------------------------------------------------------------------------

SOMBRA_CHAO = (40, 24, 14, 90)
FOLHA_SECA = [cor("#c8904a"), cor("#9c6a36"), cor("#7a4e28"), cor("#5a3820")]
FOLHAS_MORRENDO = [cor("#cfa462"), cor("#a87a42"), cor("#7a5530"), cor("#563a22")]


def tronco_aroeira(y):
    """Tronco levemente torto, mais largo na base."""
    desvio = 1 if y < 24 else 0
    if y >= 28:
        return list(range(14 + desvio, 19 + desvio))
    if y >= 23:
        return list(range(15 + desvio, 18 + desvio))
    return list(range(15 + desvio, 17 + desvio))


def tronco_umburana(y):
    """Tronco grosso e reto, com raízes largas."""
    if y >= 28:
        return list(range(12, 21))
    if y >= 26:
        return list(range(13, 20))
    return list(range(14, 19))


def tronco_barauna(y):
    """Tronco fino e alto."""
    if y >= 28:
        return list(range(14, 19))
    return list(range(15, 17))


ESPECIES = {
    # Aroeira-do-sertão: copa redonda, verde-claro, casca cinza-amarronzada.
    "aroeira": dict(
        casca=[cor("#b09a84"), cor("#86705c"), cor("#5e4a3b")],
        casca_contorno=cor("#2e2219"),
        casca_descascando=None,
        folhas={
            "saudavel": [cor("#b5d572"), cor("#76a84a"), cor("#4c7c3a"), cor("#2f5530")],
            "ferida": [cor("#d6cc6e"), cor("#a3a24a"), cor("#767a3a"), cor("#4f5430")],
            "morrendo": FOLHAS_MORRENDO,
        },
        folha_contorno={
            "saudavel": cor("#1b2b1c"),
            "ferida": cor("#2b2a18"),
            "morrendo": cor("#2e2016"),
        },
        tronco=tronco_aroeira,
        topo_tronco=20,
        forquilha=(16, 20),
        copa=[(13, 8, 5), (20, 8, 5), (9, 14, 5), (23, 14, 5), (16, 12, 7)],
        galhos=[(13, 8), (20, 8), (9, 14), (23, 14), (16, 11)],
        copa_morrendo=[(12, 8, 2.5), (21, 9, 2.2), (16, 12, 3.2), (8, 14, 1.6)],
        gravetos=[(13, 8, 11, 5), (13, 8, 15, 4), (20, 8, 22, 4), (20, 8, 18, 5),
                  (9, 14, 5, 11), (23, 14, 27, 11), (16, 11, 16, 6)],
    ),
    # Umburana-de-cheiro: copa larga e achatada, tronco grosso de casca
    # acobreada que descasca em placas claras. É a mais resistente (vida 60).
    "umburana": dict(
        casca=[cor("#c98a5e"), cor("#9a5f3c"), cor("#6a3e26")],
        casca_contorno=cor("#2e1a10"),
        casca_descascando=cor("#e6bf94"),
        folhas={
            "saudavel": [cor("#cfd683"), cor("#97b456"), cor("#658a42"), cor("#40602f")],
            "ferida": [cor("#e0d274"), cor("#b5a84c"), cor("#887d3a"), cor("#5c5630")],
            "morrendo": FOLHAS_MORRENDO,
        },
        folha_contorno={
            "saudavel": cor("#1f2b16"),
            "ferida": cor("#2d2a16"),
            "morrendo": cor("#2e2016"),
        },
        tronco=tronco_umburana,
        topo_tronco=16,
        forquilha=(16, 16),
        copa=[(7, 12, 4.5), (25, 12, 4.5), (11, 8, 5), (21, 8, 5), (16, 10, 6)],
        galhos=[(7, 12), (25, 12), (11, 8), (21, 8), (16, 9)],
        copa_morrendo=[(9, 11, 2.2), (23, 11, 2.4), (15, 8, 2.8)],
        gravetos=[(7, 12, 3, 10), (25, 12, 29, 10), (11, 8, 8, 5), (21, 8, 24, 5),
                  (16, 9, 16, 4)],
    ),
    # Baraúna: árvore alta de copa estreita e folhagem verde-escura azulada,
    # tronco fino e cinza-escuro. Purifica muito, mas é frágil (vida 10).
    "barauna": dict(
        casca=[cor("#9a958c"), cor("#6e6a63"), cor("#4a4742")],
        casca_contorno=cor("#1e1d1b"),
        casca_descascando=None,
        folhas={
            "saudavel": [cor("#8fc27a"), cor("#4f8a52"), cor("#2f6142"), cor("#1d3f30")],
            "ferida": [cor("#c2c070"), cor("#8f9550"), cor("#646c3e"), cor("#3f4830")],
            "morrendo": FOLHAS_MORRENDO,
        },
        folha_contorno={
            "saudavel": cor("#0f2119"),
            "ferida": cor("#262816"),
            "morrendo": cor("#2e2016"),
        },
        tronco=tronco_barauna,
        topo_tronco=20,
        forquilha=(16, 20),
        copa=[(16, 5, 4), (13, 10, 4.5), (19, 10, 4.5), (15, 15, 4.5), (17, 14, 4), (16, 10, 5)],
        galhos=[(16, 5), (13, 10), (19, 10), (15, 15), (17, 14)],
        copa_morrendo=[(16, 6, 2), (13, 11, 2), (19, 12, 2.2), (16, 15, 2.4)],
        gravetos=[(16, 5, 14, 2), (16, 5, 18, 2), (13, 10, 10, 8), (19, 10, 22, 8), (15, 15, 12, 13),
                  (17, 14, 20, 12)],
    ),
}


def linha(x0, y0, x1, y1):
    pontos = []
    dx, dy = abs(x1 - x0), -abs(y1 - y0)
    sx, sy = (1 if x0 < x1 else -1), (1 if y0 < y1 else -1)
    erro = dx + dy
    while True:
        pontos.append((x0, y0))
        if x0 == x1 and y0 == y1:
            return pontos
        e2 = 2 * erro
        if e2 >= dy:
            erro += dy
            x0 += sx
        if e2 <= dx:
            erro += dx
            y0 += sy


def arvore(especie, estado):
    cfg = ESPECIES[especie]
    n = 32
    img = nova_imagem(n, n)
    material = np.zeros((n, n), dtype=int)  # 0 vazio, 1 casca, 2 folha
    casca_cores = cfg["casca"]
    forquilha = cfg["forquilha"]

    def casca(x, y, tom):
        if 0 <= x < n and 0 <= y < n:
            img[y, x] = casca_cores[tom]
            material[y, x] = 1

    # tronco
    for y in range(cfg["topo_tronco"], 30):
        xs = cfg["tronco"](y)
        for i, x in enumerate(xs):
            tom = 0 if i == 0 else (2 if i == len(xs) - 1 else 1)
            if ruido(x, y, 3) > 0.8:
                tom = 2
            casca(x, y, tom)
            descascando = cfg["casca_descascando"]
            if descascando is not None and 0 < i < len(xs) - 1 and ruido(x, y // 2, 7) > 0.8:
                img[y, x] = descascando

    # galhos da forquilha até o centro de cada tufo da copa
    for gx, gy in cfg["galhos"]:
        for x, y in linha(forquilha[0], forquilha[1], gx, gy):
            casca(x, y, 1)
            if gx < forquilha[0] and y > gy + 1:
                casca(x, y + 1, 2)

    if estado == "morrendo":
        for x0, y0, x1, y1 in cfg["gravetos"]:
            for x, y in linha(x0, y0, x1, y1):
                casca(x, y, 1)

    # copa
    if estado == "saudavel":
        tufos = cfg["copa"]
    elif estado == "ferida":
        tufos = [(cx, cy, r - 1) for cx, cy, r in cfg["copa"]]
    else:
        tufos = cfg["copa_morrendo"]

    paleta = cfg["folhas"][estado]
    for y in range(n):
        for x in range(n):
            escolhido = None
            for cx, cy, r in tufos:
                borda = (ruido(x, y, 11) - 0.5) * 1.6
                if math.hypot(x - cx, y - cy) < r + borda:
                    escolhido = (cx, cy, r)
            if escolhido is None:
                continue
            cx, cy, r = escolhido
            if estado == "ferida" and ruido(x, y, 5) < 0.13:
                continue
            if estado == "morrendo" and ruido(x, y, 5) < 0.25:
                continue
            nx, ny = (x - cx) / r, (y - cy) / r
            luz = nx * -0.6 + ny * -0.8
            v = (0.55 + 0.4 * luz - 0.15 * ((y - 3) / 16.0)
                 + (ruido(x // 2, y // 2, 13) - 0.5) * 0.3
                 + (ruido(x, y, 17) - 0.5) * 0.25)
            indice = 3 - min(max(int(v * 4), 0), 3)
            if estado == "ferida" and ruido(x, y, 6) > 0.86:
                img[y, x] = FOLHA_SECA[indice]
            else:
                img[y, x] = paleta[indice]
            material[y, x] = 2

    # folhas caídas no chão
    if estado != "saudavel":
        caidas = [(9, 29), (23, 30)] if estado == "ferida" else [(8, 29), (11, 30), (22, 29), (25, 30)]
        for x, y in caidas:
            img[y, x] = FOLHA_SECA[1]
            material[y, x] = 3

    img = contornar(img, material, {
        1: cfg["casca_contorno"], 2: cfg["folha_contorno"][estado], 3: FOLHA_SECA[3],
    })

    # sombra no chão
    for y in range(28, 32):
        for x in range(n):
            if img[y, x, 3] == 0 and ((x - 16.5) / 8.0) ** 2 + ((y - 30.5) / 1.7) ** 2 <= 1:
                img[y, x] = SOMBRA_CHAO
    return img


# ---------------------------------------------------------------------------
# Ícones da interface, 16x16
# ---------------------------------------------------------------------------

def icone_vida():
    linhas = [
        "................",
        "................",
        "..oooo....oooo..",
        ".oRRRRo..oRRRRo.",
        "oRHHRRRooRRRRRro",
        "oRHRRRRRRRRRRRro",
        "oRRRRRRRRRRRRRro",
        "oRRRRRRRRRRRRrro",
        ".oRRRRRRRRRRrro.",
        "..oRRRRRRRRrro..",
        "...oRRRRRRrro...",
        "....oRRRRrro....",
        ".....oRRrro.....",
        "......orro......",
        ".......oo.......",
        "................",
    ]
    assert all(len(l) == 16 for l in linhas)
    img = nova_imagem(16, 16)
    desenhar_texto(img, linhas, {
        "o": cor("#3a1418"), "R": cor("#d9434b"), "r": cor("#9e2a34"), "H": cor("#ffb3a8"),
    })
    return img


def icone_credito():
    img = nova_imagem(16, 16)
    ouro = [cor("#fff0a8"), cor("#f7cf4a"), cor("#dca12a"), cor("#a8701c")]
    for y in range(16):
        for x in range(16):
            d = math.hypot(x - 7.5, y - 7.5)
            if d > 7.2:
                continue
            if d > 6.3:
                img[y, x] = cor("#4e3210")
                continue
            luz = ((x - 7.5) * -0.6 + (y - 7.5) * -0.8) / 6.3
            if 4.4 < d < 5.3:
                luz -= 0.6
            img[y, x] = ouro[3 - min(max(int((0.5 + 0.5 * luz) * 4), 0), 3)]
    broto = [
        "....gg",
        "...gLg",
        "..gLg.",
        ".gLg..",
        ".gg...",
        ".s....",
        "s.....",
    ]
    desenhar_texto(img, broto, {"g": cor("#2f6f2e"), "L": cor("#7cc45a"), "s": cor("#6a4a1a")}, 5, 4)
    return img


def icone_poluicao():
    """Chaminé soltando fumaça."""
    linhas = [
        ".......oooooo...",
        "......oLLLLMMo..",
        ".....oLLLMMMMDo.",
        "..oo.oLMMMMMDDo.",
        ".oLMo.oMMMDDDo..",
        ".oMDo..oooooo...",
        "..oo.ooo........",
        "....oLMDo.......",
        "...ooooooo......",
        "...oBBBBBo......",
        "...obbbbbo......",
        "...oRRRRro......",
        "...oRrRRro......",
        "...oRRRrro......",
        "...oRRRRro......",
        "...ooooooo......",
    ]
    assert all(len(l) == 16 for l in linhas)
    img = nova_imagem(16, 16)
    desenhar_texto(img, linhas, {
        "o": cor("#1e1a19"), "L": cor("#b3adaa"), "M": cor("#7d7774"), "D": cor("#514c4a"),
        "R": cor("#b9553c"), "r": cor("#843726"), "B": cor("#8a7f78"), "b": cor("#5e5550"),
    })
    return img


# ---------------------------------------------------------------------------
# Cenário de fundo, 320x180 (escala 4x para 1280x720), 4 níveis de poluição
# ---------------------------------------------------------------------------

NIVEIS = {
    "limpo": dict(topo="#3f8fd6", horizonte="#c4e6f2", sol="#fff6c8", brilho="#fff0a0",
                  serra="#8fb0c4", veg=["#7c9a52", "#5a7840", "#3e5530"], solo=["#d6a466", "#c08a4e", "#a3703c"],
                  nevoa="#d8c8a8", nevoa_forca=0.0, fumaca=0, nuvens=True),
    "baixa": dict(topo="#5f92bf", horizonte="#d4dccb", sol="#fff0c0", brilho="#f8e3a0",
                  serra="#9aa9ae", veg=["#86935a", "#647442", "#46532f"], solo=["#cfa064", "#b8864c", "#9c6c3a"],
                  nevoa="#cdbb98", nevoa_forca=0.25, fumaca=1, nuvens=True),
    "media": dict(topo="#7f8784", horizonte="#cbb88e", sol="#f4dca0", brilho="#e4c27e",
                  serra="#9a9282", veg=["#8c8858", "#6a6842", "#4c4a30"], solo=["#c49a62", "#ad824a", "#906638"],
                  nevoa="#b8a27a", nevoa_forca=0.45, fumaca=2, nuvens=False),
    "alta": dict(topo="#5a5046", horizonte="#a8865c", sol="#e8a868", brilho="#c08050",
                 serra="#7e6c58", veg=["#7c6c48", "#5c5036", "#423826"], solo=["#b08858", "#987244", "#7c5a34"],
                 nevoa="#8e7656", nevoa_forca=0.65, fumaca=4, nuvens=False),
}

HORIZONTE = 118
# Faixa x 40..72 fica livre para a fábrica animada (fabrica_quadros.png).


def mandacaru(img, x, base, altura, tons):
    h, w = img.shape[:2]

    def p(px, py, tom):
        if 0 <= px < w and 0 <= py < h:
            img[py, px] = tons[tom]

    for y in range(base - altura, base):
        p(x - 1, y, 0)
        p(x, y, 1)
        p(x + 1, y, 2)
    p(x, base - altura - 1, 1)
    for lado, altura_braco, comprimento in ((-1, altura // 2, altura // 3), (1, altura // 3 * 2, altura // 4)):
        yb = base - altura_braco
        for k in range(1, 4):
            p(x + lado * (1 + k), yb, 1)
            p(x + lado * (1 + k), yb + 1, 2)
        bx = x + lado * 4
        for y in range(yb - comprimento, yb + 1):
            p(bx - 1, y, 0)
            p(bx, y, 1)
            p(bx + 1, y, 2)


def arbusto(img, cx, base, raio, tons, semente):
    h, w = img.shape[:2]
    for y in range(int(base - raio * 2), base + 1):
        for x in range(int(cx - raio * 1.6), int(cx + raio * 1.6) + 1):
            if not (0 <= x < w and 0 <= y < h):
                continue
            d = math.hypot((x - cx) / 1.5, y - (base - raio))
            if d < raio + (ruido(x, y, semente) - 0.5) * 1.5:
                luz = ((x - cx) * -0.6 + (y - base + raio) * -0.8) / raio
                img[y, x] = tons[2 - quantizar(0.5 + 0.5 * luz, 3, x, y)]


def arvore_distante(img, cx, base, tons_tronco, tons_copa):
    h, w = img.shape[:2]
    for y in range(base - 12, base):
        img[y, cx] = tons_tronco
        img[y, cx + 1] = tons_tronco
    for x, y in linha(cx, base - 10, cx - 5, base - 15) + linha(cx + 1, base - 9, cx + 6, base - 14):
        img[y, x] = tons_tronco
    for cx2, cy2, r in ((cx - 5, base - 16, 4), (cx + 6, base - 15, 4), (cx, base - 19, 5)):
        for y in range(cy2 - r, cy2 + r + 1):
            for x in range(cx2 - r - 2, cx2 + r + 3):
                if 0 <= x < w and 0 <= y < h:
                    d = math.hypot((x - cx2) / 1.4, y - cy2)
                    if d < r + (ruido(x, y, 31) - 0.5) * 1.4:
                        luz = ((x - cx2) * -0.6 + (y - cy2) * -0.8) / r
                        img[y, x] = tons_copa[2 - quantizar(0.5 + 0.5 * luz, 3, x, y)]


def cenario(nivel):
    cfg = NIVEIS[nivel]
    w, h = 320, 180
    img = nova_imagem(w, h)

    # céu em degradê pontilhado
    topo, horiz = cor(cfg["topo"]), cor(cfg["horizonte"])
    faixas = [misturar(topo, horiz, i / 7) for i in range(8)]
    for y in range(HORIZONTE + 1):
        t = (y / HORIZONTE) ** 1.3
        for x in range(w):
            img[y, x] = faixas[quantizar(t, 8, x, y)]

    # sol com halo
    sx, sy, sr = 248, 38, 11
    sol, brilho = cor(cfg["sol"]), cor(cfg["brilho"])
    for y in range(sy - 24, sy + 25):
        for x in range(sx - 24, sx + 25):
            d = math.hypot(x - sx, y - sy)
            if d <= sr:
                img[y, x] = sol
            elif d <= sr + 10:
                t = 1 - (d - sr) / 10
                if BAYER[y % 4, x % 4] < t * 0.7:
                    img[y, x] = misturar(tuple(img[y, x]), brilho, 0.6)

    # nuvens claras (só com o céu limpo)
    if cfg["nuvens"]:
        branco, sombra = cor("#ffffff"), cor("#dbe9f0")
        for nx0, ny0, largura in ((40, 30, 34), (130, 52, 26), (190, 22, 20)):
            for y in range(ny0 - 6, ny0 + 4):
                for x in range(nx0, nx0 + largura):
                    meio = nx0 + largura / 2
                    alt = 5 * math.cos((x - meio) / largura * math.pi) + (ruido(x // 3, 0, 41) - 0.5) * 3
                    if ny0 - alt <= y <= ny0 + 2:
                        img[y, x] = sombra if y >= ny0 else branco

    # serra ao longe
    serra = cor(cfg["serra"])
    for x in range(w):
        topo_serra = int(102 + 7 * math.sin(x / 37.0) + 4 * math.sin(x / 13.0 + 1) + 2 * math.sin(x / 5.0))
        for y in range(topo_serra, HORIZONTE + 1):
            img[y, x] = serra

    # solo, mais escuro perto do jogador
    solo = [cor(c) for c in cfg["solo"]]
    for y in range(HORIZONTE + 1, h):
        t = (y - HORIZONTE) / (h - HORIZONTE)
        for x in range(w):
            v = 1 - t + (ruido(x, y, 51) - 0.5) * 0.35
            img[y, x] = solo[2 - quantizar(v, 3, x, y)]
    racha = cor(cfg["solo"][2])
    rng = random.Random(3)
    for _ in range(14):
        x, y = rng.randint(0, w - 1), rng.randint(HORIZONTE + 8, h - 2)
        for _ in range(rng.randint(4, 10)):
            if 0 <= x < w and 0 <= y < h:
                img[y, x] = misturar(racha, cor("#000000"), 0.25)
            x += 1
            y += rng.choice((-1, 0, 0, 1))

    # vegetação da caatinga na linha do horizonte
    veg = [cor(c) for c in cfg["veg"]]
    tronco = misturar(veg[2], cor("#3a2a1c"), 0.5)
    for cx, raio in ((14, 4), (86, 5), (101, 3), (168, 4), (214, 5), (282, 4), (310, 3)):
        arbusto(img, cx, HORIZONTE + 2, raio, veg, cx)
    arvore_distante(img, 120, HORIZONTE + 2, tronco, veg)
    arvore_distante(img, 232, HORIZONTE + 3, tronco, veg)
    for x, altura in ((26, 22), (150, 16), (265, 26), (300, 14)):
        mandacaru(img, x, HORIZONTE + 3, altura, veg)

    # fumaça de queimadas ao longe
    fumaca = cor(cfg["nevoa"])
    fumaca_escura = misturar(fumaca, cor("#3a3028"), 0.35)
    for i, (fx, fy) in enumerate([(190, 108), (284, 112), (130, 112), (96, 112)][: cfg["fumaca"]]):
        for k in range(30):
            cx = fx + k * 0.55 + 2.5 * math.sin(k / 4.0 + i)
            cy = fy - k * 2.4
            r = 2.5 + k * 0.5
            for y in range(int(cy - r), int(cy + r) + 1):
                for x in range(int(cx - r), int(cx + r) + 1):
                    if 0 <= x < w and 0 <= y < h and math.hypot(x - cx, y - cy) <= r:
                        densidade = 1 - k / 30
                        if BAYER[y % 4, x % 4] < densidade * 0.85:
                            img[y, x] = fumaca_escura if (x - cx) > r * 0.3 else fumaca

    # névoa de poluição, mais forte perto do horizonte
    forca = cfg["nevoa_forca"]
    if forca > 0:
        nevoa = cor(cfg["nevoa"])
        for y in range(h):
            perto = math.exp(-(((y - HORIZONTE) / 45.0) ** 2))
            t = forca * (0.35 + 0.65 * perto)
            for x in range(w):
                t_px = min(max(t + (BAYER[y % 4, x % 4] - 0.5) * 0.25, 0), 1)
                t_px = round(t_px * 4) / 4
                img[y, x] = misturar(tuple(img[y, x]), nevoa, t_px)
    return img


def main():
    gerados = []
    gerados.append(salvar(chao(False), "tabuleiro", "chao_vazio.png"))
    gerados.append(salvar(chao(True), "tabuleiro", "chao_destacado.png"))
    for especie in ESPECIES:
        for estado in ("saudavel", "ferida", "morrendo"):
            gerados.append(salvar(arvore(especie, estado), "arvores", f"{especie}_{estado}.png"))
    gerados.append(salvar(icone_vida(), "icones", "vida.png"))
    gerados.append(salvar(icone_credito(), "icones", "credito.png"))
    gerados.append(salvar(icone_poluicao(), "icones", "poluicao.png"))
    for nivel in NIVEIS:
        gerados.append(salvar(cenario(nivel), "cenario", f"ceu_{nivel}.png"))
    for caminho in gerados:
        print(os.path.relpath(caminho, RAIZ))


if __name__ == "__main__":
    main()
