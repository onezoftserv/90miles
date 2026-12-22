"""The item icons of the bag, drawn by hand in rows of palette keys (cada-cosa-de-la-bolsa).

Each drawing below is the inside of an icon, about 12x12 letters of paint.KEYS ("." is clear). It is
set in the middle of a 16x16 picture, with its foot on the row where every item stands, and gets its
black outline here, so a drawing holds only the thing itself. Light comes from the top left; every
material steps through three or four tones.

Writes the source tools/art/fixes/items/<id>.png and the game's game/assets/art/items/<id>.png, the
same picture that items.py builds from it, checked by items.py's own rules (box, palette, outline, no
two silhouettes alike) and one more, no more than half outline. Nothing is written when a rule refuses
a drawing. It touches these icons only and reads no pack, so it runs on any checkout. Standard library
only; the same bytes every run.

Usage: python3 -I tools/art/bag_icons.py [--only <id>,<id>] [--check]
--check writes nothing and exits 1 when a tracked file differs from what this script draws.
"""
import argparse
import pathlib
import sys

sys.path.insert(0, str(pathlib.Path(__file__).resolve().parent))

import items  # noqa: E402
import paint  # noqa: E402
import palette  # noqa: E402
import png  # noqa: E402
import rim  # noqa: E402

SIZE = items.ICON
# The largest drawing: the 14x14 box. Its colours keep to the 12x12 inside, for the outline; only a
# thin black line may use the ring.
BOX = 14
# The row a drawing's foot stands on, and the one for a low thing (it hangs a little higher, so it
# does not sink to the bottom of the bag's slot).
FOOT = 13
LOW_FOOT = 12
LOW = 9

DRAWINGS = {}


def draw(name, text):
    rows = text.strip("\n").split("\n")
    width = max(len(row) for row in rows)
    if name in DRAWINGS:
        raise ValueError(f"{name}: drawn twice")
    if width > BOX or len(rows) > BOX - 1 or any(len(row) != width for row in rows):
        raise ValueError(f"{name}: {width}x{len(rows)}, rows {[len(row) for row in rows]}")
    DRAWINGS[name] = rows


def icon(name):
    """The 16x16 picture of one drawing, outlined. A "k" drawn in the clear stays a thin black line (a
    wire, a string): only the coloured parts grow an outline."""
    rows = DRAWINGS[name]
    image = paint.canvas(SIZE, SIZE)
    foot = LOW_FOOT if len(rows) <= LOW else FOOT
    paint.stamp(image, rows, (SIZE - len(rows[0])) // 2, foot + 1 - len(rows))
    drawn = image.copy()
    for y in range(SIZE):
        for x in range(SIZE):
            if paint.key_at(drawn, x, y) == "." and any(
                    paint.key_at(drawn, x + dx, y + dy) not in ".k" for dx, dy in rim.NEIGHBOURS):
                paint.dot(image, x, y, "k")
    return image


# --- Water, bottles, jars and cans ------------------------------------------------------------------

draw("agua_de_piscina", """
......gGG
.....gGGv
.....Gvv.
wCCCvCCCs
wggvggggs
wGGGGGGvs
wGGOGkGvs
wGGGGGOvs
CGOGGvvva
CCCCCCssa
.ssssaaa.
""")

draw("agua_hervida", """
...k..k..
..k..k...
...k..k..
.........
.........
wCCCCCCCs
wzczzczcs
wMMMMMMLs
wMzMMMMLs
wMMMMzLLs
CMMMMLLLa
CCCCCCssa
.ssssaaa.
""")

draw("bolsa_de_agua", """
sCsCsCsCsC
CwCwCwCwCs
.CwwwCCCs.
CwwwwUCCCs
CwwwUUCCCs
CwwUlUUCCs
CwUlUUUUCs
CwUlUUUUCs
CwCUUUUCCs
.CwCUUCCs.
CsCsCsCsCs
sasasasasa
""")

draw("bottle_note", """
.eGGGGGe....
eGwwwwGGe...
GwGGGGGGGesT
GG44r444GGtT
Gg44r444eet6
eGTTrTTTee6B
eGGGGGGve...
.eeeeeee....
""")

draw("broken_bottle", """
..sCCa..
...wG...
..gwGe..
..gwGe..
.gwGGGe.
gw4444Ge
gw4rr4Ge
gw4444Ge
gwGGGeGe
gGGeGG.w
gG.wG...
w...w...
""")

draw("bidon", """
.hy..RRRR..
.hy.RkkkRr.
RRRRRRRRRRr
RmRRRRRRRrr
RRrRRRRrRrr
RRRrRRrRRrr
RRRRrrRRRrr
RRRRrrRRRrp
RRRrRRrRRrp
RRrRRRRrRrp
RRRRRRRRrrp
rrrrrrrrrpp
""")

draw("botija", """
........kkk.
........k.k.
........k.k.
.rrRRRkkkkk.
.nnRkRRkk.kk
RRRRRRRrr.kk
RmRRRRRrr...
RRrRRrRrr...
RRRrrRRrp...
RRrRRrRrp...
RRRRRRrrp...
rrrrrrrpp...
""")

draw("chismosa", """
...o....
..oyo...
..oyyo..
.oywyo..
..oyyo..
.dsssad.
.daaadD.
CwCCCCCs
Cwooooos
Cwooooos
Cwooohhs
Csssssaa
""")

draw("chismosa_seca", """
...n....
...k....
...E4...
.dsssad.
.daaadD.
CwaE4aas
Cwaa4das
CwaE4dds
Cwaadads
Cwadddds
Csssssaa
""")

draw("cerveza", """
..sCCCs.
.CswksCa
.saaaadd
yywyytoh
yywyytoh
rrRrrrrp
4WWWW45B
rrRrrrrp
yywyytoh
yywyytoh
tthtthhb
.saaadd.
""")

draw("canned_food", """
..CwwwwCCs..
.CsssssssCa.
sCCwwCCCCsad
RR4B444B4rrp
RR44BBB44rrp
RR44kBk44rrp
RR4422244rrp
RR4444444rrp
Rrrrrrrrrrpp
sCwCCCssaaad
.saaaaaaadd.
""")

draw("compota", """
.........sC.
........sCa.
..yy.o.sCa..
.oyyooysCo..
sCooyoooRoCa
sCsCCCCCCsaa
swCsssssaaad
saaaaaaadddd
swCsssssaaad
saaaaaaadddd
swCsssssaaad
.saaaaaaddd.
""")

draw("caldero", """
...kkkkkk...
.kk......kk.
k..........k
k.CwwwwCCs.k
.CnnnnnnnnsD
CwCnnnnnnssa
CwsCCssssaad
swsssssaaadd
sCsssssaaddD
asssaaaaddDq
Dadaddddqdqq
.nDqnDqnnnn.
""")

draw("azucar", """
....wwW...
..wwWwwW4.
.wWwwWwwEw
5E5w5W5EtB
555555555B
56665555BB
555555556B
555555555B
555555556B
566655556B
66666666Bb
BBBBBBBBbb
""")

# --- Papers, letters, charts, photos and books ------------------------------------------------------
# The books share one build: a spine on the left, page edges on the right and at the foot.

draw("cancionero", """
WWWWWWWW..
W4444444T.
W4nnnnnn55
W4nnnnnn4T
W4n4444n4T
W4n4444n4T
Wnn444nn4T
Wnn444nn4T
W44444444T
WaaTaaaT4T
W44444444T
5TTTTTTTT5
""")

draw("carta_de_caridad", """
.WWWWWWWWWW6
46WWWWWWWW6T
446WWWWWW6TT
4446WWWW6TTT
44446WW6TTTT
444446644TTT
4ii4iii44RcT
444444444RRT
4iiii4i44TTT
TTTTTTTTT55.
""")

draw("cartas_de_la_yuma", """
...CwwwwwwwC
..Cwwwwwwwws
.CwwwwwwwwCs
RRUURRUURRUs
wwwwwwwRrwCU
wiiiwwwrRwCR
wwwwwwwwwwCR
rrrrrrrrrrrr
wiiiiiwwwwCU
wwwwwwwwwwCR
UURRUURRUURR
""")

draw("la_lista", """
..wwwwwwww..
.CwwwwwwwwC.
CCwaaawaawC.
CCwwwwwwwwC.
CCwaawaaawyo
CCwwwwwwwyoh
CCwaaaawyoh.
CCwwwwwyohC.
CCwaaw4ohwC.
CCwwwwn4wwC.
CCwwwwwwwwC.
.sssssssss..
""")

draw("charts", """
4WWWWWWWWWT6
6TTTTTTTTT6b
.KKKKGGKKKK.
.LKKGGSKKrK.
.KKKKSKKrKK.
.KLKKKKrKKK.
.KKKKrrKKLK.
.KKKrKKKKKK.
.SKrKKKKSGK.
.GSrKLKSGGG.
4WWWWWWWWWT6
6TTTTTTTTT6b
""")

draw("cartas_de_caridad", """
.4WWWWWWWWT.
.iiiiiiiyii.
.iiiiiiyyyi.
.iiwiiiiyii.
.iiiiwiiiii.
.iiiiiiwiii.
.iiiiiiiiii.
.iiiiiwiiwi.
.iinnniwwin.
.nnnnnnnnnn.
4WWWWWWWWWT6
6TTTTTTTTT6b
""")

draw("foto_del_hijo", """
wwwwwwwwwC
wzzzzzzwzC
wzzbbzwzzC
wzz23wzzzC
wzwwwwzzzC
wJ2ww2JJwC
wJUUUUUUJC
wKlUiUUiKC
wSSSSSSSSC
wwwwwwwwwC
wwwwwwwwwC
CCCCCCCCCs
""")

draw("foto_familia", """
wwwwwwwwwwwC
wXXbbXXXnnXC
wXX33XXX22XC
wXWWWWbbRRRC
wXWWWW33RRRC
wXWWWyyyRRRC
wXWWWyyyRRrC
wXiiiyoyRrrC
wwwwwwwwwwwC
CCCCCCCCCCCs
""")

draw("cuaderno_maestra", """
pRRRRRRRR..
pRRRRRRRRE.
pRRzMMRRRw.
pRzGGMKRRE.
pRMGGGMKRw.
pRMMGMMKRE.
pRKMMMGKRw.
pRRKKKKRrE.
pRRRhRRRrw.
pRRhhhRrrE.
prrrrrrrrw.
.wEwEwEwE..
""")

draw("cuaderno_yunior", """
JlUUUUUU...
JUUUUwUl4..
JUUUwwCl44E
JUUUwJCUUUw
JUUUwwCUUUE
JUURwwCRUUw
JUURwwCRUUE
JUUUyoyUUUw
JUUUUoUUUiE
JUwwwwwUUiw
JiiiiiiiiiE
.wEwEwEwEw.
""")

draw("diario_capitan", """
qvvvvvvvvv..
qvvvttvvvvE.
qvvvttvvvvwE
qGvvvtvvvvEw
qvvttttvvvwE
qvvvvtvvOvEw
qvtvvtvvtvwE
qvttvtvttvEw
qvvttttthvwE
qvOvvtvvvvEw
qqqqqqqqqqwE
.EwEwEwEwEw.
""")

draw("diario_periodo_especial", """
pbBbbbbbbb..
pbbbbbbbbbE.
pb4444444bw.
pb4iii4i4bE.
pb4444444bw.
pb4ii4ii4bE.
pb4444444bw.
pbbbbbbbbbE.
pbBbbbbbbpw.
pbbbbbbbbpE.
ppppppppppw.
.EwEwErEwE..
""")

draw("libreta_ramon", """
899999999..
89CCCCCC9E.
89CC6CCC9w.
89CC6wCC9E.
89CC6wwC9w.
89CBBBBB9E.
89UlUlUU9w.
TTTT66TTTT6
6B6T66B66BB
8996T6999w.
888688688E.
.EwEwEwEw..
""")

# --- From the sea and the bush, raw and cooked ------------------------------------------------------
# What is raw is in the animal's own colours; what is cooked is brown or orange, with grill marks.

draw("fish_raw", """
.....8889...
98..899999s.
989899s9asss
.989s9sskwCs
.89ssCsasCCs
98.CCwCsCwC.
8...CwwwCC..
.....ss.....
""")

draw("fish_cooked", """
.....bBB6...
bB..B6ttt66.
bBbB6tb6bttt
.bBb6ttb6nTt
.bB66tb6bTTt
bB.ttTtbtTt.
b...tTTTtt..
.....6h.....
.....6h.....
.....6h.....
......h.....
""")

draw("carnada_dormida", """
....4WPW....
...WWWWWPT..
...5PWWWTT..
.....4E.....
.....899E...
98..899999s.
989899s9asss
.989s9skksCs
.89ssCsasCCs
98.CCwCsCwC.
8...CwwwCC..
""")

draw("crab_raw", """
RR..w..w..RR
R.R.k..k.R.R
RRR.R..R.RRR
.rR2RRRRRrR.
..R2mRRRRr..
.RRmRRRRRrr.
r.RRRRRRrr.p
r.rRrRrRrr.p
.r.rrrrrp.p.
r..p....p..p
""")

draw("crab_cooked", """
oo........oo
o.T......T.o
ooo......ooo
.rooTToooor.
..oTToooor..
.oTooobooor.
r.ooobooor.r
r.robooror.r
.r.rrrrrr.r.
r..r....r..r
""")

draw("conch", """
.....4......
....454.....
..4.565.4...
.4545554T4..
..5W454T55..
.65WT1mm15..
..65T1mRm15.
..6551RRR1..
...6551RR1..
....655mR1..
.....65m1...
......61....
""")

draw("hutia_raw", """
....BBBB....
..BB66BBBb..
.B666BBBB2B.
B66BBBBBB2Bb
B6BBBBBBBBBB
BBBBBbBBkkBR
bBBbbbBBBBTb
.bbbbbTTb4b.
b...........
.bbbpppp....
""")

draw("hutia_cooked", """
......6666..
.....6tT666.
....6tTt66BB
....6tt66BBb
....66666BBb
....B66BBBb.
...4BBBBbb..
..44.bbb....
.44.........
4444........
.44.........
""")

draw("iguana_raw", """
.....y.y....
G...y.GGGG..
vG.y.GgGkGGG
.GG.GgGGGGGO
.vGGGgGGvOO.
..GgGGGGvhh.
..GGgGGvv.h.
.GGGvvvGG...
.vG....vGG..
""")

draw("iguana_cooked", """
....t6......
...tTt6.....
6..6Tt6..6..
.B6.tt.6B...
..B6bb6B....
...tTtB.....
...bbbb.....
...tTtB6....
.6B6bb.B6...
6B..tt..B6.6
....6tt...6B
.....6t6666.
""")

draw("bird_eggs", """
...wzz.wzz..
..wzzMwzzM..
.bzzBzzzzMb.
tbzzzMwzzBbB
BtbzzwzzzMbb
hBtbbzzMbbBb
bhtBtbbBtBbp
.bBtBhtBBbp.
..bbBbbbpp..
""")

draw("bistec_toronja", """
...CCCCCC...
.CCww4444CC.
Cw44tbttt4CC
Cw4tbttbtt4s
C4tbttbttbts
Cs6ttbttbB6s
sCsyyyyyyosa
.sCCssssssa.
...saaaaa...
""")

# --- Plants and wood --------------------------------------------------------------------------------

draw("aloe", """
.....gG.....
.....gGe....
gG...gGe..gG
gGe.gGGe.gGe
.gGegGGegGe.
.gGGeGGeGGe.
..gGeGGeGe..
gG.gGGGGe.Ge
.gGGgGGeGGe.
..vGGgeGev..
...vvevvv...
""")

draw("coco", """
....6666....
..6tt666BB..
.6tTt666BBb.
6tTnt6n6BBbb
6tt66666BBbb
6t666n66BBbp
6666666BBbbp
6B6BBBBBbbbp
.B6BBBBbbbp.
..BBBbbbbp..
....bbpp....
""")

draw("guanabana", """
.....h.....
..vGGhGvv..
.GgGGGvGev.
GgGvGGGGeve
GGGGGvGGGee
GvGGGGGwwwe
GGGvGGwkwwC
.GGGGwwwwkC
.vGGvwkwwwC
..GGGwwwkC.
...vGwwwC..
....vCCC...
""")

draw("guao", """
.....g......
...g.Gre.e..
....gGrGe...
...gGGrGGe..
....GGrGe...
g.....r...e.
.gG.p.r.gG..
gGrGe.rgGrGe
GGGrGrrrGGG.
.GGGre.rGGe.
..e.e.p..e..
......p.....
""")

draw("hicaco", """
......GGg...
..GG.eGGGg..
.GGge.eeGG..
..ee.b.be...
.11mRb.PPi..
1w1mRrPmPPi.
11mmRrPPPPi.
mmmRRrPPPin.
.RRrr.iiin..
""")

draw("hongo_playa", """
...1WWW.....
..WWWWPWT...
.WPWWWWWT5..
WWWWPWWPTT5.
5TTTTTTTT55.
..aE4E5.....
...E4E..1WT.
...E4E.WPWT5
...E45.555T5
..vE4EG.45..
.vGGvGGvEG..
""")

draw("jaguey", """
..G.........
..vP........
..PPP.......
.PmPPP.11...
PmPPPPi1R1..
PmPPPi1RyR1.
PPPPPi1RRyR1
PPPPii1yRRR1
iPPPii1RRyRP
.iiii.P1RR1P
.......PPPP.
""")

draw("driftwood", """
.........WEE
..WE....WEEF
..EEF..WEEFF
...EFFWEEFFa
....EEEEFFa.
....WEEFFa..
...WEEFFa...
.TTTEEFa....
TttTTEFa....
TtBtTFa.....
TttTTa......
.TTT........
""")

draw("hardwood", """
..666.......
.6tTt6333333
.6TBt63B333B
.6ttt6BBBBBB
..666bbbBbbp
.666........
6tTt6333333.
6TBt6B333B33
6ttt6BBBBBBB
.666bbBbbbbp
...pppppppp.
""")

draw("habanos", """
......6BBBBb
....6yrBBBb.
..6BByrbbb..
wsBBBBrb....
.sabbbk.6BBb
..k.k66yrBBb
...6BByrBbb.
.6BBBByrbb..
wsBBBBbb....
CsaBbb......
.sa.........
""")

# --- Tools ------------------------------------------------------------------------------------------

draw("binoculars", """
..sad..sad..
..dDq..dDq..
.adDDssdDDq.
adDDqnnadDDq
adDDqssadDDq
adDDqnnadDDq
adDDq..adDDq
saaadkksaaad
wzcMLkkwzcML
zcMLKkkzcMLK
.MLK....MLK.
""")

draw("bomba_achique", """
BBBB........
.ss.........
ytthaaa.....
ytth..ca....
ytth..c.....
ytth..c.....
ytthkCCcCCCs
ytthkCcccccs
ytthkswssssa
ytthkCwsssad
ddddkswsssad
DDDDk.ssaa..
""")

draw("compass", """
....yytt....
..yywwwwth..
.ytwwawwwth.
.ywwwwwwRwt.
yywwwwRRwwwh
ywawwrRRwwah
twwwUUrwwwCh
twwwUUwwwwCh
.twUwwwwwCh.
.thwwwawCCh.
..thwwCChh..
....hhhV....
""")

draw("brujula_rota", """
....yttt....
..yyWWWW....
.ytWWaWW.n..
.tWWWWaaWnh.
yWWWWaRWaWWh
tWWWWRRWWWWh
tWWWakRWWWWh
tWWas.WWWWCh
.tWsaWWWWCV.
.thWWWWWWCV.
..thWWWWhV..
....hhVV....
""")

draw("conch_horn", """
........11..
.....4.4mm1.
...4.T5WmRm1
..4TrTT5mRr1
4WT5rT5WmRr1
nTT5rT5TmRr1
n5T6r6TTmRr1
.565r665mRm1
....r66.mmm.
.....r..11..
""")

draw("cuchillo_abuelo", """
..........C.
.........wC.
........wCCa
.......wCCsa
......wCCsa.
...y.wCCsa..
...tyCCsa...
..WytyCa....
.WW4tth.....
W4b4T.h.....
44T4T.......
.T55........
""")

draw("knife", """
C...........
wCs.........
wwCs........
.wwCs.......
.wwwCs......
..wwwCs.....
..CwwwCa....
...CwwwaD...
....CCanDn..
.....s.nDnn.
........nDnn
.........nn.
""")

draw("fishing_line", """
.CwwwCs.....
CsaaaaCa....
sCwCCssa....
wwwwwCCs....
lllllUUi....
wwwwwCCskkk.
lllllUUi...k
wwwwwCCs...k
lllllUUi..ss
sCwCCssa.s.s
.saaaad....s
........ssss
""")

draw("flare", """
......w..y..
....y.ywyo.y
.....ywwwyo.
....oywwwwyo
.....oywwyy.
....RRoyyo.y
...RRrro.o..
..WWrr......
.WWEr.......
RRrr........
RRrp........
.rp.........
""")

draw("flint_steel", """
..CCssssa...
.CsaaaaadD..
.Cs.....sd..
.sCs...sa...
....y.......
..y.wy..y...
...ywwy.....
....DsFa....
...DsFaadD..
..DdFaaddDq.
.DddaadDDqq.
..DDDDDqq...
""")

draw("gps", """
.qd.....
.qd.....
yyyyyytt
yqqqqqqh
yqOvOvqh
yqOkOvqh
yqkkkvqh
yqOvvvqh
yqqqqqqh
ydtrtdth
ytdtdtth
.thhhhV.
""")

# --- Things found -----------------------------------------------------------------------------------
# The rag, and what is made of it, are the same blue.

draw("cloth", """
..lll..lUU..
.llllJJlUUU.
llllllllUUUi
lUllllllUUJi
.UllllllUi..
..llllTTUi..
..lUllTTUi..
..lUlllUUi..
..lllUlUUi..
..lU.lUUi...
...l..U.....
""")

draw("gloves", """
......lU....
...lUklUklU.
...lUklUklU.
...lUklUklU.
lU.lllllllUi
lUkllllllUUi
.lllllTTlUUi
..llllTTlUi.
...lllllUUi.
...wEwEwEw..
...EwEwEwE..
""")

draw("jaba_amarrada", """
..ll....lU..
..lUl..lUi..
...lUttUi...
....6ttB....
...lltB6Ui..
..lllUtUUi..
.lwllU6UUUi.
.lllUltUUUi.
ttTttttTtt6B
.lllUl6UUii.
.UllUltUUi..
..UUUU6iii..
""")

draw("fins", """
..qdq..qdq..
..nnq..nnq..
..qdq..qdq..
..XNK..XNK..
.XNNK..XNNK.
.XJNK..XJNK.
XNJNK..XNJNK
XNJNK..XNJNK
XJNJK..XJNJK
XJNJK..XJNJK
XJNJK..XJNJK
.X.N....X.N.
""")

draw("inner_tube", """
...adaadd...
.dssaaaaddD.
dsCsaaaaddDD
dsad....ddDq
dsa......dDq
ddad....dDDq
dddaaaadDDqq
DddoodddDDqq
.DdTodDDDqq.
...DDDqqqq..
""")

draw("camara_bici", """
....saad....
..saaddddD..
.sad....ddD.
.ad......dD.
sa........dD
ad........RR
ad........RR
dd........dD
.dD..yt..dD.
.dDD.yt.DDq.
..dDDttDDq..
....DDqq....
""")

draw("fuel_hose", """
...RRRRR....
.RmRRRRRRr..
.RmrrrrrRRr.
RmrRRRRRrRr.
RRrRr.rRrRr.
RRrR...RrRr.
RRrRr.rRrRr.
RRrRRRRRrRr.
.RRrrrrrRRr.
.rRRRRRRRRyt
..rrrrrrrrth
..........y.
""")

draw("cargador_solar", """
wCCCCCCCCs..
ClUsUUsUwa..
CUUsUUswUa..
Cssssswssa..
CUUsUwsikkkk
CUisUiskdaad
saaaaaakdGGd
..k....kdGqd
..k....kdqqd
..kkk..kdddd
....kkkkdaad
........DDDD
""")

draw("casete_son", """
sssssssssssa
sWWWWWWWWWTd
sWyyyyyyyoTd
sWrrrrrrrrTd
snnsnnnnsnnd
snswsBBswsnd
snnsnnnnsnnd
sddddddddddd
aDrDsDsDsDDD
.DDDDDDDDDD.
""")

draw("cuc_coin", """
......yytt..
.....yWyyth.
....kkkyytth
..yyyykkytth
.yWyyyyykyth
yWyyhyyytkhh
yyyhhhyytkh.
yyhhhhhytk..
yyyhhhyyth..
yyhytyhtth..
.ytttttth...
..hhhhhh....
""")

draw("dominoes", """
.WWWWW......
.WkWkT.WWWWW
.WWkWT.WkWWT
.WkWkT.WWWWT
.saaad.WWWkT
.WkWWT.saaad
.WWWWT.WWWWT
.WWWkT.WWkWT
6tttttttttt6
tBBBBBBBBBbp
6B3BBbBBBBbp
bbbbbbbbbbpp
""")

draw("fardo", """
...nd..nq...
.qdsqttdsqq.
qdssqtTqdqqn
dsqqqtTqqqnn
dqqqdtTqqdqn
ttttttTttttB
TTTTTtTtttBB
dqqqqtTqqqnn
qdsqqtTqdqnn
qqdqqtTqqqnn
.nqqntBqnnn.
""")


def mostly_outline(image):
    """Whether more than half of an icon's pixels are its black outline."""
    keys = [paint.key_at(image, x, y) for y in range(SIZE) for x in range(SIZE)]
    return keys.count("k") * 2 > SIZE * SIZE - keys.count(".")


def shared_silhouettes(images):
    """The pictures of `images` (id to icon) with the silhouette of another item, drawn here or not."""
    shapes = {path.stem: items.mask(png.read_png(path)) for path in sorted(items.DEFAULT_OUT.glob("*.png"))}
    shapes.update({name: items.mask(image) for name, image in images.items()})
    return [f"{name} and {other} share one silhouette" for name in images for other in shapes
            if other != name and shapes[other] == shapes[name] and (other not in images or name < other)]


def problems_in(images):
    """What the rules for item icons refuse in `images`, a line each."""
    colours, outline = palette.load_palette(), paint.RGBA["k"][:3]
    problems = []
    for name, image in images.items():
        problems.extend(items.icon_problems(image, name, colours, outline))
        if mostly_outline(image):
            problems.append(f"{name}: more than half of it is outline")
    return problems + shared_silhouettes(images)


def main(argv=None):
    parser = argparse.ArgumentParser(description=__doc__.splitlines()[0])
    parser.add_argument("--only", default="", help="comma-separated ids; all of them when left out")
    parser.add_argument("--check", action="store_true", help="write nothing; exit 1 when a tracked file differs")
    args = parser.parse_args(argv)
    names = [name for name in args.only.split(",") if name] or list(DRAWINGS)
    images = {name: icon(name) for name in names}
    problems = problems_in(images)
    changed = [(folder / f"{name}.png", name) for name in names for folder in (items.DEFAULT_FIXES, items.DEFAULT_OUT)]
    changed = [(path, name) for path, name in changed
               if not path.is_file() or png.read_png(path).pixels != images[name].pixels]
    if args.check:
        problems.extend(f"differs: {path}" for path, _name in changed)
    for line in problems:
        print(f"bag_icons: {line}", file=sys.stderr)
    if problems:
        return 1
    if not args.check:
        for path, name in changed:
            png.write_png(path, images[name])
        print(f"bag_icons: {len(names)} icons, {len(changed)} files written")
    return 0


if __name__ == "__main__":
    sys.exit(main())
