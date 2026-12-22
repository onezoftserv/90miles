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
.....gGG
....gGGv
.wwwGvv.
wsssvsC.
wGgvGgs.
wgOOOvs.
wOOOOvs.
wOkOOvs.
wOOgOvs.
CgOOkvs.
COOvvva.
CCsssaa.
""")

draw("agua_hervida", """
...k..k.
..kk.kk.
..k..k..
........
........
.wwwww..
wsssssC.
wzwwzws.
wzMMMMs.
wMMMzLs.
CMMMLLs.
CCsssaa.
.sssaa..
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
...66B..
...6Bb..
..gGGe..
...wGe..
..gwGe..
.gGwGGe.
gGGwGGGe
gW5GGGGe
gW5GW5Ge
gW5GW5Ge
gT6GT6ee
.GeeeeE.
""")

draw("broken_bottle", """
..TToBb..
...yoB...
...yoB...
...yoB...
..yooBb..
.yooooBb.
yooooooBb
yW444456b
yW4rr456b
yo4oooBBb
yT.oo.1Bb
1...1...T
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
.mRR........
mnnnR.......
rRRRr.RRRR..
.RRr.RkkkRr.
RRRRRRRRRRr.
RmRRRRRRRrr.
RRrRRRRrRr..
RRRrRRrRrp..
RRRRrrRRrp..
RRRrRRrRRrp.
RRrRRRRrRrp.
rrrrrrrrrpp.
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
...bb...
...4b...
...44...
.dsssad.
.daaadD.
CwCCCCCs
Cwsss4sa
Cwss44sa
Cws44ssa
C444sssa
CBBBBBba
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
RwRRRRRRwrrp
RwwBBBBwwrrp
RRBBWWBBrrrp
RbBkWWkBbrrp
RRB2222Brrrp
Rrr2p2prrrpp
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
TTTTTTTTT66
66666666666
899999999E.
888888888w.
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
bB..B6btb66.
bBbB6tbtbttt
.bBb6bTbttnt
.bB66bTbtTTt
bB.ttTTtttt.
b...tTTTtt..
.....6h.....
.....6h.....
.....6h.....
......h.....
""")

draw("carnada_dormida", """
...WWWP.....
..WPWWWT....
..5TTPTT....
....4E......
....4E899...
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
....4.......
...454......
.4.565.4....
..45554T111.
4.5W4541mmm1
.455T51mmRm1
..655T1mRRm1
..655T1mRr1.
...6551mRm1.
...6551mR1..
....6651m1..
.....6611...
""")

draw("hutia_raw", """
....666.....
...66BBB.66.
..66BBBBB6B.
..6BBBBBBBBB
..BBBBBBBk4B
b.BBBBbBBBBR
bB.BBBbTT44.
bBBbbBTTTT..
.bbb.bb.bb..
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
....gGG.....
...GkGkG....
G...gGG...G.
GG..gyG..GG.
.GGgGhGvGG..
...gGyGv....
...gGhGv....
.GGgGyGvGG..
GG..GhGv.GG.
G....GOv..G.
......vGv..G
.......GvGG.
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
.......wzM..
..wwz.wwzzM.
.wwzzKzzbzM.
.wzBzzKzzzM.
.zzzzzKBzMM.
6zzzBzKzzMLb
B6zzzMKzMLBb
tBB6LLBBttbb
bttBBbbttBbp
.bbbttttbbp.
..pbbbbbpp..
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

draw("mango", """
........bGG.
.......bvGGv
...ottobGGv.
..otyytooR..
.otyWyttooR.
.otyyyttoooR
otyyytttooRR
ottytttoooRR
.ottttoooRRr
.oottoooRRRr
..ooooRRRrr.
....RRrrr...
""")

draw("guao", """
.....g......
....grG.....
..gggrGGe...
...ggrGe....
....grG.....
.....r......
.gg..r...GG.
gggg.r..GGGG
.ggrrr.rrGGe
gGGG..rrGGe.
.GG...r..ee.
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
.........66.
...TT..6bB..
..T66TBBBBBB
..T6bTbbbbBb
..T66TbBBbbb
...TTbbbbbbp
.TT..ppppppp
T66TBBBBBB..
T6bTbbbBbb..
T66TbBbbbb..
.TTbbbbbbp..
....pppppp..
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
6B..........
66BB........
..6BBs......
....Bosaaaa.
...too..saa.
...too...cC.
...too...c..
...too.CCcCs
...too.wcccs
...too.wCssa
..ttoorwCsa.
..ooorr.....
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
....ttt.....
..ttWWWk.Bb.
.ttWWaWWk.B.
.tWWWWWkWWB.
tWWWWWkWWWWB
tWaWWWDkWWaB
tWWWWRRWkWWB
tWWWRRWWWkWB
.tWRRrWWWWB.
.tBWWWaWWBb.
..BBWWWWBb..
....BBBb....
""")

draw("conch_horn", """
..1nn1......
..T115..4...
.lUlUUi45.4.
111T4Ui5556.
1mm1T4Ui5566
1mRm1455Ui6.
1mRRm15556..
.1rRm15566..
..1Rm15566..
...1m1556...
....11566...
.....66.....
""")

draw("cuchillo_abuelo", """
..........C.
.........wC.
........wCCa
.......wCCsa
......wCCsa.
...y.wCCsa..
...yyCCsa...
....tyha....
..bB.tyh....
.bbBB.h.....
bBtbb.......
.pbp........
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
.....kkk....
.CCCk...k...
CnnDs....k..
.CCs......w.
wCCCs.....w.
CllUU.....C.
wCCCs..w..C.
CllUU..C..C.
wCCCs..CCsC.
CllUU...ss..
.CCs........
CCssa.......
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
.....CCCCCs.
....CCsssssa
....Cs....sa
.....ss..ss.
............
.y.ww.......
..ywwy......
.y.yy.y.....
...WEEFF....
.WWEEFFDDq..
.EEFFDDDDqq.
..FFDDDqqq..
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
.........Cs.
....aadd.sa.
..assaaadds.
.asDDDDDDdd.
asa......ddD
sa........dD
sa........dD
da........dD
dsa......ddD
ddsaaaaaddDq
.dda66ddDDq.
...ddBDDqq..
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
