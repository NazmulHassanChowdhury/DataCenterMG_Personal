"""PowerPoint version of the Progress Meeting 04 Beamer deck, on the group's template.
Same 40 pages as Slides/PM04_Beamer/main.tex: editable text, tables and shapes; Dymola figures."""
import re
from pptx import Presentation
from pptx.util import Pt, Emu
from pptx.dml.color import RGBColor
from pptx.enum.text import PP_ALIGN, MSO_ANCHOR
from pptx.enum.shapes import MSO_SHAPE, MSO_CONNECTOR
from pptx.oxml.ns import qn
from pptx.opc.packuri import PackURI
from lxml import etree
from PIL import Image

ROOT = 'C:/Users/chowdm5/Documents/GitHub/DataCenterMG_Personal/Slides/'
TPL = ROOT + '20261103_GE_ProgressfMeeting03.pptx'
OUT = ROOT + '20261201_GE_ProgressMeeting04.pptx'
FIG = ROOT + 'PM04_Beamer/figures/'
DATE_OLD, DATE_NEW = '11/03/2026', '12/01/2026'

RED = RGBColor(0xC0, 0x00, 0x00)
RPIRED = RGBColor(0xD6, 0x00, 0x1C)
BLUE = RGBColor(0x14, 0x14, 0xAD)
DARK = RGBColor(0x1F, 0x1F, 0x1F)
BODY = RGBColor(0x26, 0x32, 0x38)
GREY = RGBColor(0x59, 0x59, 0x59)
SOFT = RGBColor(0xF4, 0xF4, 0xF4)
WHITE = RGBColor(0xFF, 0xFF, 0xFF)
GREEN = RGBColor(0x1E, 0x7B, 0x34)
AMBER = RGBColor(0xB2, 0x6B, 0x00)
DYM = RGBColor(0x1C, 0x6C, 0xC8)
KIND = {'why': BLUE, 'exp': AMBER, 'res': GREEN, 'note': RED}
KTITLE = {'why': 'Why this', 'exp': 'Expected', 'res': 'Result (Dymola)', 'note': 'Note'}

prs = Presentation(TPL)


def emu(pt):
    return Emu(int(round(pt * 12700)))


def replace_text_in(shapes, old, new):
    for sh in shapes:
        if sh.has_text_frame:
            for p in sh.text_frame.paragraphs:
                full = ''.join(r.text for r in p.runs)
                if old in full and p.runs:
                    p.runs[0].text = full.replace(old, new)
                    for r in p.runs[1:]:
                        r.text = ''


for lay in prs.slide_layouts:
    replace_text_in(lay.shapes, DATE_OLD, DATE_NEW)
s1 = prs.slides[0]
replace_text_in(s1.shapes, 'Progress Meeting 03', 'Progress Meeting 04')
replace_text_in(s1.shapes, DATE_OLD, DATE_NEW)

sldIdLst = prs.slides._sldIdLst
for sid in list(sldIdLst)[1:-1]:
    prs.part.drop_rel(sid.get(qn('r:id')))
    sldIdLst.remove(sid)
end_sid = list(sldIdLst)[-1]
for k, sl in enumerate(prs.slides):
    sl.part.partname = PackURI(f'/ppt/slides/slide{900 + k}.xml')
    if sl.has_notes_slide:
        sl.notes_slide.part.partname = PackURI(f'/ppt/notesSlides/notesSlide{900 + k}.xml')
LAYOUT = prs.slide_layouts[1]

# ---------------------------------------------------------------- text markup
# `code` -> Consolas, **bold**, _{sub}, ^{sup}
TOK = re.compile(r'(`[^`]+`|\*\*[^*]+\*\*|_\{[^}]*\}|\^\{[^}]*\})')


def add_runs(p, text, size, color=BODY, bold=False, italic=False, mono_color=None):
    for part in TOK.split(text):
        if not part:
            continue
        r = p.add_run()
        f = r.font
        f.size = Pt(size)
        f.color.rgb = color
        f.bold = bold
        f.italic = italic
        f.name = 'Arial'
        if part.startswith('`'):
            r.text = part[1:-1]
            f.name = 'Consolas'
            f.size = Pt(size * 0.95)
            if mono_color is not None:
                f.color.rgb = mono_color
        elif part.startswith('**'):
            r.text = part[2:-2]
            f.bold = True
        elif part.startswith('_{') or part.startswith('^{'):
            r.text = part[2:-1]
            r._r.get_or_add_rPr().set('baseline', '-25000' if part[0] == '_' else '30000')
        else:
            r.text = part


def bulletize(p, level=0):
    pPr = p._p.get_or_add_pPr()
    pPr.set('marL', str(int((11 + 10 * level) * 12700)))
    pPr.set('indent', str(int(-9 * 12700)))
    for tag in ('a:buNone', 'a:buChar', 'a:buAutoNum', 'a:buFont', 'a:buClr'):
        for e in pPr.findall(qn(tag)):
            pPr.remove(e)
    clr = etree.SubElement(pPr, qn('a:buClr'))
    c = etree.SubElement(clr, qn('a:srgbClr'))
    c.set('val', 'C00000')
    bu = etree.SubElement(pPr, qn('a:buChar'))
    bu.set('char', '•' if level == 0 else '–')


def fill_tf(tf, paras, size, color=BODY, align=None, space=2):
    """paras: list of strings; '- ' bullet, '-- ' sub-bullet, '# ' heading (bold dark), '= ' centered equation."""
    first = True
    for t in paras:
        p = tf.paragraphs[0] if first else tf.add_paragraph()
        first = False
        kind = None
        for pre, k in (('-- ', 'sub'), ('- ', 'bul'), ('# ', 'h'), ('= ', 'eq'), ('~ ', 'cap')):
            if t.startswith(pre):
                kind, t = k, t[len(pre):]
                break
        if kind == 'h':
            add_runs(p, t, size + 1, DARK, bold=True)
            p.space_before = Pt(3)
        elif kind == 'eq':
            add_runs(p, t, size + 1.5, DARK, italic=False)
            p.alignment = PP_ALIGN.CENTER
            p.space_before = Pt(3)
            p.space_after = Pt(3)
        elif kind == 'cap':
            add_runs(p, t, size - 1.5, GREY, italic=True)
        else:
            add_runs(p, t, size, color)
        if kind == 'bul':
            bulletize(p, 0)
        elif kind == 'sub':
            bulletize(p, 1)
        if align is not None and kind not in ('eq',):
            p.alignment = align
        p.space_after = Pt(space)


def text(s, x, y, w, h, paras, size=11, anchor=MSO_ANCHOR.TOP, align=None, color=BODY):
    tb = s.shapes.add_textbox(emu(x), emu(y), emu(w), emu(h))
    tf = tb.text_frame
    tf.word_wrap = True
    tf.margin_left = tf.margin_right = Pt(2)
    tf.margin_top = tf.margin_bottom = Pt(1)
    tf.vertical_anchor = anchor
    fill_tf(tf, paras, size, color=color, align=align)
    return tb


def box(s, x, y, w, h, kind, body, title=None, size=10.5):
    col = KIND[kind]
    title = title or KTITLE[kind]
    bodyr = s.shapes.add_shape(MSO_SHAPE.RECTANGLE, emu(x), emu(y), emu(w), emu(h))
    bodyr.fill.solid(); bodyr.fill.fore_color.rgb = SOFT
    bodyr.line.color.rgb = col; bodyr.line.width = Pt(0.75)
    bodyr.shadow.inherit = False
    tf = bodyr.text_frame
    tf.word_wrap = True
    tf.margin_left = tf.margin_right = Pt(5)
    tf.margin_top = Pt(18); tf.margin_bottom = Pt(3)
    tf.vertical_anchor = MSO_ANCHOR.TOP
    fill_tf(tf, body if isinstance(body, list) else [body], size, align=PP_ALIGN.LEFT, space=1)
    bar = s.shapes.add_shape(MSO_SHAPE.RECTANGLE, emu(x), emu(y), emu(w), emu(15))
    bar.fill.solid(); bar.fill.fore_color.rgb = col
    bar.line.color.rgb = col; bar.shadow.inherit = False
    btf = bar.text_frame
    btf.margin_left = Pt(5); btf.margin_top = btf.margin_bottom = Pt(0)
    btf.vertical_anchor = MSO_ANCHOR.MIDDLE
    p = btf.paragraphs[0]; p.alignment = PP_ALIGN.LEFT
    add_runs(p, title, size - 0.5, WHITE, bold=True)
    return bodyr


def _border(cell, color='FFFFFF', w=0.5):
    tcPr = cell._tc.get_or_add_tcPr()
    for tag in ('a:lnL', 'a:lnR', 'a:lnT', 'a:lnB'):
        for e in tcPr.findall(qn(tag)):
            tcPr.remove(e)
        ln = etree.SubElement(tcPr, qn(tag)); ln.set('w', str(int(w * 12700)))
        sf = etree.SubElement(ln, qn('a:solidFill')); c = etree.SubElement(sf, qn('a:srgbClr')); c.set('val', color)
    for tag in ('a:solidFill', 'a:noFill'):
        for e in tcPr.findall(qn(tag)):
            tcPr.remove(e); tcPr.append(e)


def table(s, x, y, colw, rows, size=10, rowh=16, first_bold=False, colors=None, center_cols=()):
    nr, nc = len(rows), len(rows[0])
    gf = s.shapes.add_table(nr, nc, emu(x), emu(y), emu(sum(colw)), emu(rowh * nr))
    tbl = gf.table
    tblPr = tbl._tbl.tblPr
    for a in ('firstRow', 'bandRow'):
        tblPr.set(a, '0')
    for e in tblPr.findall(qn('a:tableStyleId')):
        tblPr.remove(e)
    for j, w in enumerate(colw):
        tbl.columns[j].width = emu(w)
    for i in range(nr):
        tbl.rows[i].height = emu(rowh)
        for j in range(nc):
            cell = tbl.cell(i, j)
            cell.margin_left = cell.margin_right = Pt(4)
            cell.margin_top = cell.margin_bottom = Pt(1.5)
            cell.vertical_anchor = MSO_ANCHOR.MIDDLE
            p = cell.text_frame.paragraphs[0]
            cell.text_frame.word_wrap = True
            if j in center_cols:
                p.alignment = PP_ALIGN.CENTER
            v = str(rows[i][j])
            if i == 0:
                add_runs(p, v, size, WHITE, bold=True)
                cell.fill.solid(); cell.fill.fore_color.rgb = RED
            else:
                c = BODY
                b = first_bold and j == 0
                if colors and (i, j) in colors:
                    c = colors[(i, j)]; b = True
                add_runs(p, v, size, c, bold=b)
                cell.fill.solid()
                cell.fill.fore_color.rgb = SOFT if i % 2 == 0 else WHITE
            _border(cell)
    return gf


def pic(s, name, x, y, w, h, align='c'):
    path = FIG + name
    iw, ih = Image.open(path).size
    sc = min(w / iw, h / ih)
    pw, ph = iw * sc, ih * sc
    px = x + (w - pw) / 2 if align == 'c' else x
    py = y
    return s.shapes.add_picture(path, emu(px), emu(py), emu(pw), emu(ph)), ph


def plot(s, name, x, y, w, h, cap=None):
    """Dymola panel with a red caption above it."""
    if cap:
        text(s, x, y, w, 12, [cap], size=9.5, color=RED)
        for p in s.shapes[-1].text_frame.paragraphs:
            for r in p.runs:
                r.font.bold = True; r.font.color.rgb = RED
        y += 12; h -= 12
    pic(s, name, x, y, w, h)


def frame_rect(s, x, y, w, h):
    b = s.shapes.add_shape(MSO_SHAPE.RECTANGLE, emu(x), emu(y), emu(w), emu(h))
    b.fill.background(); b.line.color.rgb = RGBColor(0xBF, 0xBF, 0xBF); b.line.width = Pt(0.75)
    b.shadow.inherit = False
    return b


def rbox(s, x, y, w, h, txt, fill=SOFT, line=RGBColor(0x80, 0x80, 0x80), size=10, color=DARK, bold=False, shape=MSO_SHAPE.ROUNDED_RECTANGLE):
    b = s.shapes.add_shape(shape, emu(x), emu(y), emu(w), emu(h))
    if fill is None:
        b.fill.background()
    else:
        b.fill.solid(); b.fill.fore_color.rgb = fill
    b.line.color.rgb = line; b.line.width = Pt(0.9); b.shadow.inherit = False
    tf = b.text_frame; tf.word_wrap = True
    tf.margin_left = tf.margin_right = Pt(2); tf.margin_top = tf.margin_bottom = Pt(1)
    tf.vertical_anchor = MSO_ANCHOR.MIDDLE
    lines = txt.split('\n')
    for k, ln in enumerate(lines):
        p = tf.paragraphs[0] if k == 0 else tf.add_paragraph()
        p.alignment = PP_ALIGN.CENTER
        add_runs(p, ln, size, color, bold=bold)
    return b


def line(s, x1, y1, x2, y2, color=DARK, w=1.25, arrow=False):
    c = s.shapes.add_connector(MSO_CONNECTOR.STRAIGHT, emu(x1), emu(y1), emu(x2), emu(y2))
    c.line.color.rgb = color; c.line.width = Pt(w)
    if arrow:
        ln = c.line._get_or_add_ln()
        t = etree.SubElement(ln, qn('a:tailEnd')); t.set('type', 'triangle'); t.set('w', 'med'); t.set('len', 'med')
    return c


def spring(s, x1, x2, y, color=DARK):
    n = 6; dx = (x2 - x1) / n
    pts = [(x1, y)] + [(x1 + dx * (k + 0.5), y + (-4 if k % 2 == 0 else 4)) for k in range(n)] + [(x2, y)]
    fb = s.shapes.build_freeform(emu(pts[0][0]), emu(pts[0][1]), scale=1.0)
    fb.add_line_segments([(emu(a), emu(b)) for a, b in pts[1:]], close=False)
    sh = fb.convert_to_shape()
    sh.fill.background(); sh.line.color.rgb = color; sh.line.width = Pt(1.25); sh.shadow.inherit = False


def new_slide(title, subtitle=None):
    s = prs.slides.add_slide(LAYOUT)
    for ph in list(s.placeholders):
        if ph.placeholder_format.type != 1:
            ph._element.getparent().remove(ph._element)
    s.shapes.title.text = title
    if subtitle:
        tb = s.shapes.add_textbox(emu(22), emu(50), emu(670), emu(22))
        tf = tb.text_frame
        tf.margin_left = tf.margin_right = tf.margin_top = tf.margin_bottom = 0
        tf.vertical_anchor = MSO_ANCHOR.MIDDLE
        add_runs(tf.paragraphs[0], subtitle, 15, RED, bold=True)
    sldIdLst.remove(end_sid); sldIdLst.append(end_sid)
    return s


def notes(s, t):
    s.notes_slide.notes_text_frame.text = t


G = {(r, c): GREEN for r in range(1, 20) for c in range(0, 9)}


def colored(rows, col, mapping):
    out = {}
    for i, r in enumerate(rows):
        if i == 0:
            continue
        v = str(r[col])
        for k, c in mapping.items():
            if v.startswith(k):
                out[(i, col)] = c
    return out


Y0 = 80  # top of the content area

# ===================================================================== 2 Outline
s = new_slide('Outline', 'What is in this deck')
text(s, 24, Y0 + 6, 360, 260, [
    '# 0   The project and the model library',
    '# 1   Generation: multi-mass generator unit',
    '-- models, tests, IEEE First Benchmark Model (FBM) case 1-T',
    '# 2   Data center loads',
    '-- IT, cooling and site-support loads, tests, SMIB results',
    '# 3   Grid-forming inverter REGFM_A1',
    '-- model, OpenIPSL implementation, validation against PSS/E',
    '# 4   Validation status and next steps'], size=13)
box(s, 400, Y0 + 8, 296, 120, 'why', [
    'Every test slide answers three questions:',
    '- **Why this test**: which part of the model it checks.',
    '- **Expected**: the result we must get if the model is right (analytic value, paper value or reference tool).',
    '- **Result**: what Dymola gives.'], title='How to read the test slides', size=11)
box(s, 400, Y0 + 140, 296, 62, 'note',
    'All results: Dymola 2026x, OpenIPSL master (3.2.0-dev), phasor (RMS) simulation. Plots are exported from Dymola.',
    title='Tools', size=11)

# ===================================================================== 3 Project
s = new_slide('The Project: A Data Center Microgrid', 'What we model and why')
bx = [(30, 'Gas-turbine\ngenerator units', 'Generation'), (138, 'Grid-forming\nBESS', 'REGFM_A1 / BESS'), (246, 'Utility grid\n(PCC breaker)', 'OpenIPSL')]
line(s, 24, 190, 360, 190, DARK, 3)
text(s, 340, 192, 40, 14, ['bus'], size=10)
for x, t, pkg in bx:
    rbox(s, x, 118, 100, 40, t, size=10.5)
    line(s, x + 50, 158, x + 50, 190)
    text(s, x, 104, 100, 12, ['`' + pkg + '`'], size=8.5, align=PP_ALIGN.CENTER, color=DYM)
rbox(s, 138, 222, 100, 40, 'AI data center\nIT + cooling + support', size=10.5)
line(s, 188, 190, 188, 222)
text(s, 138, 263, 100, 12, ['`DataCenterLoads`'], size=8.5, align=PP_ALIGN.CENTER, color=DYM)
text(s, 384, Y0 + 2, 316, 200, [
    '**Goal**: a Modelica library, `DataCenterMG`, to study a data center microgrid',
    '- **grid-connected**: utility grid, gas turbines and BESS share the load;',
    '- **islanded**: gas turbines and the grid-forming BESS must hold voltage and frequency alone.',
    '# Why it is hard',
    '- AI training loads pulse at 1–20 Hz; turbine shaft modes are at 15–50 Hz.',
    '- Series capacitors give sub-synchronous resonance; faults give a DC-offset torque.',
    '- Inverters limit their current in a fault, unlike machines.'], size=11)
box(s, 24, 300, 676, 58, 'why',
    'Build each component, test it on its own, then validate it against a reference (PSS/E, papers, PSCAD/EMTP) before the components are combined into the microgrid (Task 2).',
    title='Task 1: component model inventory', size=11)

# ===================================================================== 4 Inventory
s = new_slide('Task 1: Component Inventory and Status', 'Where each component stands')
rows = [['Component', 'What it is', 'Status', 'Validation'],
        ['SHAF25', 'Multi-mass turbine shaft (springs and inertias)', 'Done', 'Modes = FBM paper (0.02 %); PSS/E next'],
        ['GENDCO', 'Synchronous machine with DC-offset torque', 'Done', 'Consistency with GENROU; PSS/E next'],
        ['Generator rotor', 'One inertia with two shaft ends (and split option)', 'Done', 'Analytic swing equation; split → one inertia'],
        ['Generator unit', 'GENDCO + shaft + IEEET1 + GGOV1', 'Done', 'FBM case 1-T; torque = PMECH coupling'],
        ['Data center loads', 'IT (AI pulse), cooling (trip/restart), support', 'Done', 'Consistency checks; PNNL patterns'],
        ['REGFM_A1', 'Droop grid-forming inverter (OpenIPSL)', 'Done', '**PSS/E (PNNL), 7 cases**'],
        ['REGFM_B1', 'Virtual synchronous machine inverter', 'Next', 'PSS/E'],
        ['Dynamic lines', 'Lines with L and C states (network resonance)', 'Next', 'PSCAD'],
        ['DC-link', 'DC-side dynamics of the converters', 'Next', 'PSCAD']]
table(s, 24, Y0 + 2, [120, 255, 60, 241], rows, size=10.5, rowh=26, first_bold=True,
      colors=colored(rows, 2, {'Done': GREEN, 'Next': AMBER}))

# ===================================================================== 5 Package
s = new_slide('DataCenterMG Package Structure', 'Library `DataCenterMG.ComponentInventory`')
rows = [['Package', 'Contents'],
        ['`Generation.SHAF25`', '`BaseShaft`, `Shaft_Scalable` (N masses); tests `FreeChain_FBM`, `FreeChain_Kundur`, `Loaded_FBM`'],
        ['`Generation.GenUnit`', '`GENDCO`, `GeneratorRotor`, `GeneratorRotorSplit`, `MultiMassShaftMechInterface`, `GENDCOTorqueCoupling`, `GenUnitTcoupling`; tests `GeneratorRotor` (4), `Coupling` (2), `GENDCO` (2)'],
        ['`Generation.Examples`', 'FBM case 1-T: data, network, 5 unit examples, 6 step-by-step examples'],
        ['`DataCenterLoads`', '`AITrainingLoad`, `CoolingLoad`, `SiteSupportLoad`, `DataCenterLoad`; signals `AITrainingPulse`, `LoadProfilePlayback`; 7 examples'],
        ['OpenIPSL (dependency)', '`Electrical.GFCs.GFMs.REGFMA1`: REGFM_A1 and its tests (by L. Vanfretti)']]
table(s, 24, Y0 + 2, [130, 340], rows, size=10, rowh=40)
pic(s, 'c_icons.png', 506, Y0 + 6, 196, 130)
text(s, 506, Y0 + 140, 196, 40, ['~ Dymola icons: one-inertia rotor, split rotor, generator unit, data center load, REGFM_A1'], size=10, align=PP_ALIGN.CENTER)

# ===================================================================== 6 Masses & springs
s = new_slide('The Generator Unit as Masses and Springs', 'Why one rigid rotor is not enough')
xs = [70, 160, 250, 340]
for x, n, pc in zip(xs, ['HP', 'IP', 'LPA', 'LPB'], ['30', '26', '22', '22']):
    rbox(s, x, 140, 46, 36, n, fill=RGBColor(0xC6, 0xDA, 0xF2), size=11, shape=MSO_SHAPE.RECTANGLE)
    line(s, x + 23, 108, x + 23, 140, GREEN, 1.5, arrow=True)
    text(s, x - 10, 94, 66, 14, ['T_{m}·' + pc + ' %'], size=10, align=PP_ALIGN.CENTER, color=GREEN)
rbox(s, 440, 134, 62, 48, 'GEN', fill=RGBColor(0xF2, 0xC6, 0xC6), size=12, shape=MSO_SHAPE.RECTANGLE, bold=True)
rbox(s, 540, 142, 40, 32, 'EXC', fill=RGBColor(0xC6, 0xDA, 0xF2), size=10, shape=MSO_SHAPE.RECTANGLE)
for a, b in [(116, 160), (206, 250), (296, 340), (386, 440), (502, 540)]:
    spring(s, a, b, 158)
line(s, 471, 214, 471, 182, RED, 1.5, arrow=True)
text(s, 420, 214, 110, 14, ['−T_{e} (stator field)'], size=10, align=PP_ALIGN.CENTER, color=RED)
text(s, 70, 182, 316, 14, ['`SHAF25` turbine shaft'], size=10, align=PP_ALIGN.CENTER, color=GREY)
text(s, 420, 116, 102, 14, ['`GeneratorRotor`'], size=10, align=PP_ALIGN.CENTER, color=GREY)
text(s, 400, 128, 46, 10, ['flange_a'], size=8, color=GREY)
text(s, 500, 128, 46, 10, ['flange_b'], size=8, color=GREY)
for k, (t, b) in enumerate([
        ('Why masses and springs', 'A steam/gas turbine train is 6 masses on one shaft. Faults and series capacitors excite **torsional modes** (15–50 Hz) that a single inertia cannot show.'),
        ('Why a two-ended rotor', 'The generator sits between turbine and exciter: turbine torque enters at `flange_a`, exciter torque at `flange_b`, T_{e} acts on the rotor body.'),
        ('Why GENDCO', 'A fault near the machine gives a decaying **DC offset** in the stator current and a 60 Hz pulsating torque; GENROU leaves it out.')]):
    box(s, 24 + k * 228, 246, 216, 110, 'why', b, title=t, size=10.5)

# ===================================================================== 7 Generation models
s = new_slide('Generation Models', 'What each block is and where it is used')
rows = [['Model', 'What it is', 'Used in'],
        ['`SHAF25.Shaft_Scalable`', 'N inertias joined by spring-dampers; H in s, K in pu torque/el. rad; turbine torque split per mass', 'Turbine and exciter shafts'],
        ['`GenUnit.GENDCO`', 'GENROU + stator flux transients through X_{ext} (k_{dc} = (X″_{d} + X_{ext})/X″_{d}): DC-offset torque', 'All FBM examples'],
        ['`GenUnit.GeneratorRotor`', 'Generator rotor: **one inertia**, two shaft ends, swing equation', 'Default rotor of the unit'],
        ['`GenUnit.GeneratorRotorSplit`', 'Rotor as **two halves** joined by a spring; gives the torque inside the rotor body', 'Optional (redeclare)'],
        ['`GenUnit.MultiMassShaftMechInterface`', 'Turbine shaft + generator rotor + exciter shaft as one block', '`GenUnitTcoupling`'],
        ['`GenUnit.GENDCOTorqueCoupling`', 'GENDCO without its own swing equation: speed and angle come from the rotor', '`GenUnitTcoupling`'],
        ['`GenUnit.GenUnitTcoupling`', 'Complete unit: GENDCO + IEEET1 + GGOV1 + multi-mass shaft (torque coupled)', 'FBM case 1-T'],
        ['`GenUnit.GenUnit`', 'Same unit with PMECH coupling (machine keeps its swing equation)', 'Reference for the above']]
table(s, 24, Y0 + 2, [205, 330, 141], rows, size=10, rowh=30)

# ===================================================================== 8 GeneratorRotor
s = new_slide('GeneratorRotor: One Inertia With Two Shaft Ends', 'The default generator rotor')
frame_rect(s, 22, Y0 + 2, 330, 270)
pic(s, 'd_GeneratorRotor.png', 26, Y0 + 6, 322, 246)
text(s, 26, Y0 + 254, 322, 14, ['~ Dymola diagram. Dashed blue: inputs used in the text layer.'], size=10.5, align=PP_ALIGN.CENTER)
text(s, 364, Y0 - 2, 336, 50, [
    '= J dω/dt = τ_{a} + τ_{b} − (T_{e} + D·w/(1+w))·T_{b}',
    '~ J = 2H·M_{b}/ω_{m}², T_{b} = M_{b}/ω_{m}, ω_{m} = 2πf·2/p; w = speed deviation in pu'], size=11)
box(s, 364, Y0 + 54, 336, 112, 'why', [
    '- `rotor`: one `Inertia`; turbine on `flange_a`, exciter on `flange_b`.',
    '- `electrical`: torque −T_{e}·T_{b} on the body (not through a shaft).',
    '- `damping`: torque −D·w/(1+w)·T_{b} (OpenIPSL damping term).'], title='How it is built', size=10.5)
box(s, 364, Y0 + 176, 336, 52, 'exp',
    'Divided by T_{b} it is the OpenIPSL swing equation 2H·dw/dt = (P_{m} − D·w)/(1+w) − T_{e}.', title='Check', size=10.5)

# ===================================================================== 9 Split
s = new_slide('GeneratorRotorSplit: Rotor as Two Halves', 'Same interface; shows the torque inside the generator body')
frame_rect(s, 22, Y0 + 2, 330, 270)
pic(s, 'd_GeneratorRotorSplit.png', 26, Y0 + 6, 322, 262)
text(s, 364, Y0 - 2, 336, 70, [
    '= αJ·dω_{T}/dt = τ_{a} − T_{body} − α(T_{e} + T_{d})T_{b}',
    '= (1−α)J·dω_{E}/dt = τ_{b} + T_{body} − (1−α)(T_{e} + T_{d})T_{b}',
    '= T_{body} = c·Δφ + d·Δω,   c = K_{split}·T_{b}·p/2'], size=10.5)
box(s, 364, Y0 + 92, 336, 62, 'why',
    'Turbine and exciter act on **different ends** of the generator; the split gives the body torque `T_gen`, which a rigid rotor cannot.', title='Why', size=10.5)
box(s, 364, Y0 + 164, 336, 62, 'exp',
    'Total inertia unchanged; for K_{split} → ∞ the halves lock and the result must equal `GeneratorRotor`.', title='Check', size=10.5)

# ===================================================================== 10 GENDCO
s = new_slide('GENDCO: Machine With DC-Offset Torque', 'Test `GenUnit.Tests.GENDCO`: GENDCO vs GENROU in the OpenIPSL SMIB')
plot(s, 'gendco_te.png', 22, Y0, 370, 270, 'Electrical torque at fault (2.00 s) and clearing (2.15 s)')
box(s, 404, Y0 + 2, 296, 76, 'why',
    'GENDCO must give the **same steady state** as GENROU and add only the DC-offset torque in a fault. The SMIB with a solid fault is the simplest case that shows both.', title='Why this test')
box(s, 404, Y0 + 86, 296, 84, 'exp', [
    '- Before the fault: T_{e} = 0.400 pu for both.',
    '- During the fault GENROU falls smoothly; GENDCO oscillates and decays (time constant ≈ 42 ms).'])
box(s, 404, Y0 + 178, 296, 84, 'res', [
    '- Steady state: 0.39994 pu for both.',
    '- Fault: GENROU 0.085 to 0.095 pu; GENDCO −1.12 to 1.90 pu, decaying after clearing.'])

# ===================================================================== 11 Tests overview
s = new_slide('Generation Tests: Overview', 'What each test checks, and the outcome')
rows = [['Test', 'Why (what it checks)', 'Expected', 'Outcome'],
        ['`SHAF25.Test.FreeChain_FBM`', 'Inertia and stiffness unit conversions of the shaft', 'FBM modes 15.71, 20.21, 25.55, 32.28, 47.46 Hz', 'Pass'],
        ['`GeneratorRotor.TorqueStep`', 'Swing equation and sign convention, one shaft end', 'Speed ramp 0.1/(2H)', 'Pass'],
        ['`GeneratorRotor.HeldAtSynchronousSpeed`', 'Reference frame: synchronous speed is w = 0', 'Exciter-end torque = T_{m} − T_{e}', 'Pass'],
        ['`GeneratorRotor.SingleVsSplit`', 'Split rotor reduces to one inertia when stiff', '|ΔSPEED| < 10^{−4} pu', 'Pass'],
        ['`GeneratorRotor.TorqueStepBothEnds`', 'Torque balance between both shaft ends', 'New equilibrium speed', 'Pass'],
        ['`GENDCO.SMIB_GENROU / _GENDCO`', 'DC-offset torque only in transients', 'Same steady state', 'Pass'],
        ['`Coupling.SMIB_LumpedMass / _MultiMassShaft`', 'Multi-mass shaft around a machine', 'Same slow swing as lumped', 'Runs']]
table(s, 24, Y0 + 2, [232, 210, 178, 56], rows, size=10, rowh=28, colors=colored(rows, 3, {'Pass': GREEN, 'Runs': AMBER}))
box(s, 24, 322, 676, 36, 'note',
    '“Pass” means the Dymola result equals the expected value within solver tolerance (numbers on the next slides).', title='Reading', size=10.5)

# ===================================================================== 12 Shaft modes
s = new_slide('Test: Shaft Torsional Modes', '`SHAF25.Test.FreeChain_FBM`: six-mass FBM shaft, no machine, linearized')
box(s, 24, Y0 + 14, 330, 104, 'why',
    'The shaft data (H in s, K in pu torque per electrical radian) must be converted to SI inertias and spring constants. If a conversion is wrong, the natural frequencies move. The FBM paper lists the modes of this shaft, so they are an exact target.', title='Why this test')
box(s, 24, Y0 + 128, 330, 56, 'exp',
    'Free chain (no electrical torque) linearized in Dymola at t = 0; eigenvalues of the A matrix (12 states).', title='How')
rows = [['Mode', 'FBM paper (Hz)', 'Dymola (Hz)'], ['0', '0', '0'], ['1', '15.71', '15.712'], ['2', '20.21', '20.211'],
        ['3', '25.55', '25.547'], ['4', '32.28', '32.285'], ['5', '47.46', '47.456']]
table(s, 384, Y0 + 14, [70, 120, 120], rows, size=12, rowh=22, center_cols=(0, 1, 2))
box(s, 384, Y0 + 180, 316, 64, 'res',
    'All five torsional modes within 0.02 % of the paper; damping zero as in the data (largest real part 1×10^{−6}).')

# ===================================================================== 13 TorqueStep + Held
s = new_slide('Tests: Torque Step and Held Rotor', '`GeneratorRotor.TorqueStep` and `.HeldAtSynchronousSpeed`')
plot(s, 'gen_torquestep.png', 24, Y0, 330, 152, 'TorqueStep: +0.1 pu turbine torque at 1 s, H = 1.5 s')
plot(s, 'gen_held.png', 370, Y0, 330, 152, 'Held: exciter end fixed at synchronous speed')
box(s, 24, Y0 + 158, 330, 50, 'why', 'Simplest check of the swing equation and of the pu → N·m conversion (×T_{b}).', title='Why')
box(s, 24, Y0 + 214, 330, 64, 'res', 'Expected 0.1/(2·1.5) = 0.0333 pu/s, 0.0667 pu at 3 s. Dymola: 0.06667 pu; error 4×10^{−17}.')
box(s, 370, Y0 + 158, 330, 50, 'why', 'Checks the reference frame: synchronous speed is w = 0 (not 2πf). The torque leaving the exciter end must be T_{m} − T_{e}.', title='Why')
box(s, 370, Y0 + 214, 330, 64, 'res', 'SPEED stays 0; exciter-end torque 0 before 1 s and 0.100 pu after: as expected.')

# ===================================================================== 14 SingleVsSplit
s = new_slide('Test: Split Rotor vs One Inertia', '`GeneratorRotor.SingleVsSplit`: FBM generator and exciter, K_{split} = 10^{4} pu/rad')
plot(s, 'gen_svs.png', 24, Y0, 330, 180, 'Speed of both rotors (+0.1 pu turbine torque at 1 s)')
plot(s, 'gen_svs_d.png', 370, Y0, 330, 180, 'Difference split − one inertia')
box(s, 24, Y0 + 190, 216, 88, 'why', 'The split rotor is only trustworthy if it reduces to the one-inertia rotor when the body is very stiff.', title='Why this test')
box(s, 254, Y0 + 190, 216, 88, 'exp', 'Speed slope 0.1/(2(H_{gen} + H_{exc})) = 0.0554 pu/s; |ΔSPEED| < 10^{−4} pu.')
box(s, 484, Y0 + 190, 216, 88, 'res', '0.1108 pu at 3 s (slope 0.0554); |ΔSPEED| ≤ 1.6×10^{−7} pu (stiff body ringing, undamped).')

# ===================================================================== 15 Both ends
s = new_slide('Test: Torque Step on Both Shaft Ends', '`GeneratorRotor.TorqueStepBothEnds`: a torque balance gives a new equilibrium')
for k, (n, c) in enumerate([('gen_both_speed.png', 'Speed'), ('gen_both_tgen.png', 'Body torque, zoom at 1 s'), ('gen_both_tgen2.png', 'Body torque, zoom at 2 s')]):
    plot(s, n, 24 + k * 228, Y0, 216, 160, c)
box(s, 24, Y0 + 168, 216, 112, 'why', 'A step on one end makes the speed rise for ever. With +0.1 pu on the turbine end (1 s) and a 0.1 pu load on the exciter end (2 s) the torques balance: the rotor must stop accelerating.', title='Why this test', size=10)
box(s, 252, Y0 + 168, 216, 112, 'exp', 'Ramp 0.1/(2H_{gen}) = 0.0576 pu/s from 1 to 2 s, then constant. Same mean speed for one inertia and split rotors; body torque 0.45 → 0.55 pu.', size=10)
box(s, 480, Y0 + 168, 220, 112, 'res', '0.0576 pu after 2 s (flat); error vs analytic 0; split vs one inertia 10^{−14}. Body twist 6.5×10^{−5} rad (K = 10^{4}), 3.0×10^{−3} rad (K = 200).', size=10)

# ===================================================================== 16 FBM network
s = new_slide('FBM Case 1-T: Network and Data', 'IEEE First Benchmark Model (1977), case 1-T, positive sequence')
frame_rect(s, 22, Y0 + 2, 390, 160)
pic(s, 'd_FBM_Tcoupling.png', 26, Y0 + 8, 382, 130)
text(s, 26, Y0 + 140, 382, 20, ['~ `GenUnitTcoupling_Case1T_GENDCO_IEEET1`: unit – transformer – line – series capacitor – system – infinite bus; fault at bus B'], size=10)
box(s, 22, Y0 + 172, 390, 70, 'why', 'The standard SSR benchmark: published machine, shaft and network data, so every number in the model can be traced and the shaft results compared with the paper.', title='Why the FBM')
rows = [['Item', 'Value (pu, 892.4 MVA)'], ['Generator', '892.4 MVA, Navajo unit'], ['X_{d}, X′_{d}, X″_{d}', '1.79, 0.169, 0.135'],
        ['H HP, IP, LPA, LPB', '0.093, 0.156, 0.859, 0.884 s'], ['H GEN, EXC', '0.868, 0.034 s'], ['Transformer, line', 'j0.14; 0.02 + j0.50'],
        ['Series capacitor', '−j0.371 (case 1-T)'], ['Operating point', 'P = 0.9, PF 0.9 lag'], ['Fault', 'bus B, jX_{F} = 0.04, 1.000–1.075 s']]
table(s, 428, Y0 + 2, [112, 160], rows, size=10, rowh=22)

# ===================================================================== 17 FBM examples
s = new_slide('FBM Examples: What Each One Means', 'Built up one component at a time')
rows = [['Example', 'Meaning', 'Purpose'],
        ['`StepByStepTests.FBM_Case1T_Base`', 'Network + six-mass shaft + GENROU, constant field, frozen governor (partial base)', 'Common base'],
        ['`…Case1T_GENROU_ConstEFD_Frozen`', 'FBM replica: GENROU, constant EFD, constant PMECH', 'Reproduce the paper'],
        ['`…Case1T_GENROU_ConstEFD_Active`', 'As above with an active GGOV1 (generic settings)', 'Governor effect'],
        ['`…Case1T_GENDCO_ConstEFD_Frozen`', 'GENDCO instead of GENROU', 'DC-offset effect'],
        ['`…Case1T_GENROU_IEEET1_Frozen`', 'GENROU with IEEET1 exciter', 'Exciter effect'],
        ['`…Case1T_GENDCO_IEEET1_Frozen`', 'Full unit: shaft + GENDCO + IEEET1 + GGOV1', 'All together'],
        ['`GenUnit_Case1T_GENROU_ConstEFD`', 'Same as replica, unit as one block (`GenUnit`)', 'Block check'],
        ['`GenUnit_Case1T_GENDCO_IEEET1`', 'Full unit as one block, **PMECH coupling**', 'Reference'],
        ['`GenUnitTcoupling_Case1T_GENDCO_IEEET1`', 'Full unit, **torque coupling** with `GeneratorRotor`', 'New coupling'],
        ['`GenUnitTcoupling_Case1T_SplitRotor`', 'As above with `GeneratorRotorSplit` (α = 0.5, K = 200)', 'Body torque']]
table(s, 24, Y0 + 2, [246, 320, 110], rows, size=10, rowh=25)

# ===================================================================== 18 FBM result
s = new_slide('FBM Result: PMECH vs Torque Coupling vs Split Rotor', 'Full unit, fault at bus B 1.000–1.075 s')
for k, (n, c) in enumerate([('gen_fbm_te.png', 'Electrical torque T_{e}'), ('gen_fbm_speed.png', 'Rotor speed deviation'), ('gen_fbm_tgen.png', 'Rotor-body torque (split rotor)')]):
    plot(s, n, 24 + k * 228, Y0, 216, 160, c)
box(s, 24, Y0 + 168, 216, 100, 'why', 'The new torque coupling must not change the answer: with a rigid rotor it has to equal the PMECH unit.', title='Why')
box(s, 252, Y0 + 168, 216, 100, 'exp', 'Torque = PMECH coupling (solver tolerance); split rotor close to them in T_{e}, with a body torque that oscillates after the fault.')
box(s, 480, Y0 + 168, 220, 100, 'res', 'Torque vs PMECH: speed 4.2×10^{−7} pu, T_{e} 1×10^{−4} pu apart. T_{e}: −0.71 to 2.15 pu. Body torque 0.45 pu, −0.20 to 1.26 pu after the fault.')

# ===================================================================== 19 Data center load
s = new_slide('The Data Center Load', '80 MW at compute loading, power usage effectiveness (PUE) 1.3')
x0, wtot = 40, 640
for frac, col, lab, tc in [(61.5 / 80, RGBColor(0x5B, 0x9B, 0xD5), 'IT: P_{0}/PUE = 61.5 MW', WHITE),
                           (14.5 / 80, RGBColor(0x5F, 0xA8, 0x6E), 'cooling 14.5 MW', WHITE),
                           (4 / 80, RGBColor(0xD0, 0x8B, 0x2E), '', WHITE)]:
    w = wtot * frac
    rbox(s, x0, Y0 + 14, w, 32, lab, fill=col, line=col, size=11, color=tc, bold=True, shape=MSO_SHAPE.RECTANGLE)
    x0 += w
text(s, 612, Y0 - 2, 90, 14, ['support 4 MW'], size=9.5, align=PP_ALIGN.RIGHT)
text(s, 36, Y0 + 48, 60, 14, ['~ 0 MW'], size=10)
text(s, 620, Y0 + 48, 60, 14, ['~ 80 MW'], size=10, align=PP_ALIGN.RIGHT)
for k, (t, b) in enumerate([
        ('IT load (AITrainingLoad)', 'GPUs: constant power. AI training alternates **compute** and **rest** phases, so the power pulses at 1–20 Hz (PNNL-38817 pattern).'),
        ('Cooling (CoolingLoad)', 'Motors and chillers **drop out** in a voltage sag and restart after a delay with a ramp. The rest of the site power: P_{0} − P_{IT} − P_{sup}.'),
        ('Site support (SiteSupportLoad)', 'Lighting and offices, f_{support}·P_{0} (5 %). Negligible dynamics: **constant impedance**.')]):
    box(s, 24 + k * 228, Y0 + 74, 216, 110, 'why', b, title=t, size=10.5)
box(s, 24, Y0 + 196, 676, 48, 'note',
    'The three parts react differently to voltage and to the AI pulses; one lumped ZIP load would hide the cooling trip and the pulsing.', title='Why split the site', size=11)

# ===================================================================== 20 Load models
s = new_slide('Load Models', '`DataCenterLoads`: each block and its role')
rows = [['Model', 'What it is'],
        ['`Loads.DataCenterLoad`', 'Site = IT + cooling + support, split by PUE and f_{support}'],
        ['`Loads.AITrainingLoad`', 'IT load (ZIP, constant power) scaled by the AI pulse or a profile'],
        ['`Loads.CoolingLoad`', 'ZIP load with under-voltage trip, restart delay and ramp'],
        ['`Loads.SiteSupportLoad`', 'Constant-impedance load'],
        ['`Loads.ZIP_ExtInput`', 'ZIP load with an external multiplier input'],
        ['`Loads.BaseClasses.baseZIPScaled`', 'Common base: current injection i = (G − jB)·v'],
        ['`Signals.AITrainingPulse`', 'Compute/rest pulse (PNNL `load_ai_train`)'],
        ['`Signals.LoadProfilePlayback`', 'Plays a measured or synthetic profile']]
table(s, 24, Y0 + 2, [200, 250], rows, size=10.5, rowh=28)
frame_rect(s, 490, Y0 + 2, 210, 230)
pic(s, 'd_DataCenterLoad.png', 494, Y0 + 8, 202, 216)
text(s, 490, Y0 + 236, 210, 30, ['~ `DataCenterLoad` in Dymola: one pin, three loads; the IT multiplier input is dashed.'], size=10.5, align=PP_ALIGN.CENTER)

# ===================================================================== 21 Pulse
s = new_slide('IT Load Signal: AI Training Pulse', '`Examples.AITrainingPulseTest`: waveform check of `Signals.AITrainingPulse`')
plot(s, 'pulse2.png', 24, Y0, 380, 270, 'Raw and filtered multiplier')
rows = [['Parameter', 'Value', 'Meaning'], ['`f_slow`', '1 Hz', 'compute/rest cycle'], ['`D_slow`', '0.7', 'share of compute phase'],
        ['`n_fast`', '10', '10 Hz compute blocks'], ['`D_fast`', '0.5', 'duty of each block'], ['`P_rest`', '0.6 pu', 'resting load'], ['`T_step`', '5 ms', 'power-supply filter']]
table(s, 420, Y0 + 2, [80, 60, 140], rows, size=10, rowh=19)
box(s, 420, Y0 + 146, 280, 56, 'why', 'Check the shape before the pulse drives a load: period, duty cycles and levels.', title='Why this test')
box(s, 420, Y0 + 210, 280, 56, 'res', '1 Hz cycle with 0.7 s of 10 Hz blocks, levels 1.0 and 0.6, 5 ms edges: as specified.')

# ===================================================================== 22 Cooling
s = new_slide('Cooling Load: Under-Voltage Trip and Restart', '`Examples.SMIB_CoolingOnly`: cooling alone through a fault at 4.00–4.15 s')
rbox(s, 40, Y0 + 20, 90, 36, 'Connected\nk = 1', size=10.5)
rbox(s, 236, Y0 + 20, 90, 36, 'Tripped\nk = 0', size=10.5)
rbox(s, 138, Y0 + 112, 90, 36, 'Ramping\ndk/dt = 0.5 /s', size=10.5)
line(s, 130, Y0 + 38, 236, Y0 + 38, DARK, 1.25, arrow=True)
text(s, 132, Y0 + 8, 104, 28, ['v < 0.7 pu for 20 ms'], size=9, align=PP_ALIGN.CENTER)
line(s, 268, Y0 + 56, 214, Y0 + 112, DARK, 1.25, arrow=True)
text(s, 250, Y0 + 76, 96, 28, ['≥ 2 s off and v ≥ 0.9'], size=9)
line(s, 150, Y0 + 112, 96, Y0 + 56, DARK, 1.25, arrow=True)
text(s, 60, Y0 + 82, 60, 14, ['k = 1'], size=9)
box(s, 24, Y0 + 170, 330, 62, 'why', 'Contactors and drives drop out in a sag; restarting all at once would cause a second dip, so they wait and ramp.', title='Why')
plot(s, 'cool_vk.png', 370, Y0, 330, 196, 'Measured voltage and connection state')
box(s, 370, Y0 + 202, 330, 62, 'res', 'Trips at 4.028 s (sag 0.44 pu); restarts at 6.03 s (2 s later, v ≥ 0.9); fully back at 8.03 s: as designed.')

# ===================================================================== 23 Current injection
s = new_slide('Numerical Robustness: Current-Injection Form', 'Why the load equations were rewritten')
box(s, 24, Y0 + 4, 330, 112, 'note', [
    '= P + jQ = k·P_{0}·v² + …,    i = (P + jQ)* / v*',
    'v = 0 is also a solution. After a fault the Newton solver could land on it: the load collapsed to v = 0 and never recovered.'],
    title='Before: power form')
box(s, 370, Y0 + 4, 330, 112, 'res', [
    '= i = (G − jB)·v,   G, B from the ZIP terms, bounded',
    'v = 0 gives i = 0: no false root. Same power at the operating point; PSS/E low-voltage characteristic (PQBRAK = 0.7) kept.'],
    title='After: current injection')
rows = [['SMIB_DataCenter in Dymola', 'Before', 'After'], ['Solver failures (division by zero)', '72,120', '0'],
        ['CPU time', '20.4 s', '0.16 s'], ['Voltage right after clearing', '0 pu (collapsed)', '0.99 pu'], ['Cooling restart', 'never', '6.03 s']]
table(s, 150, Y0 + 132, [220, 110, 90], rows, size=11, rowh=22, center_cols=(1, 2))

# ===================================================================== 24 Load examples
s = new_slide('Load Examples: What Each One Means', 'All on an infinite bus behind X = 0.1 pu (100 MVA base)')
rows = [['Example', 'Meaning', 'Expected'],
        ['`AITrainingPulseTest`', 'Pulse signal only', '1 Hz / 10 Hz pattern, levels 1.0 / 0.6'],
        ['`PlaybackLoadTest`', 'IT load follows a profile: NERC ramp 1.9 pu/s for 250 ms, then steps', 'Voltage follows the load steps'],
        ['`SMIB_DataCenter`', 'Whole site: pulses from 1 s, fault X = 0.08 pu at 4.00–4.15 s', 'Sag 0.44 pu, recovery 0.99 pu, cooling trip and restart'],
        ['`SMIB_SeparateLoads`', 'Each load on its own cable, bus and breaker', 'Same bus voltage as the lumped site'],
        ['`SMIB_SupportOnly`', 'Support load alone', 'Constant-impedance response'],
        ['`SMIB_ITOnly`', 'IT load alone', 'Pulsing, no trip'],
        ['`SMIB_CoolingOnly`', 'Cooling alone', 'Trip in the sag, restart after 2 s, ramp']]
table(s, 24, Y0 + 2, [128, 168, 150], rows, size=10, rowh=32)
plot(s, 'playback.png', 486, Y0, 214, 156, 'PlaybackLoadTest')
box(s, 486, Y0 + 164, 214, 68, 'why', 'If a case fails, switching loads off one at a time shows which load causes it.', title='Why separate loads')

# ===================================================================== 25 SMIB_DataCenter
s = new_slide('Result: SMIB_DataCenter', 'AI pulses from 1 s; fault X = 0.08 pu at the data center bus, 4.00–4.15 s')
for k, (n, c) in enumerate([('load_v.png', 'Data center bus voltage'), ('load_p.png', 'Load powers (pu, 100 MVA)'), ('load_k.png', 'Cooling connection')]):
    plot(s, n, 24 + k * 228, Y0, 216, 160, c)
box(s, 24, Y0 + 168, 216, 92, 'why', 'The whole site in one event: pulsing IT load, a deep sag, cooling trip and restart.', title='Why')
box(s, 252, Y0 + 168, 216, 92, 'exp', '0.986 pu before; deep sag in the fault; full recovery at clearing; IT keeps pulsing; cooling back about 4 s after the fault.')
box(s, 480, Y0 + 168, 220, 92, 'res', '0.986 → 0.44 → 0.99 pu; cooling out 4.03 s, restart 6.03 s, back 8.03 s; no solver warnings, 0.16 s CPU.')

# ===================================================================== 26 SeparateLoads
s = new_slide('Result: SMIB_SeparateLoads', 'Each load on its own branch (cable, bus, breaker)')
frame_rect(s, 22, Y0 + 2, 226, 196)
pic(s, 'd_SeparateLoads.png', 26, Y0 + 6, 218, 188)
box(s, 22, Y0 + 206, 226, 64, 'why', 'A test bench to isolate each load; breakers can open any branch during the run.', title='Why')
plot(s, 'sep_v.png', 260, Y0, 216, 196, 'Bus voltages')
box(s, 260, Y0 + 206, 216, 64, 'exp', 'Same main-bus voltage as the lumped site.')
plot(s, 'sep_p.png', 488, Y0, 212, 196, 'Load powers')
box(s, 488, Y0 + 206, 212, 64, 'res', 'Main bus 0.9908 pu vs 0.9909 pu lumped; all three single-load variants run.')

# ===================================================================== 27 REGFM what
s = new_slide('REGFM_A1: What It Is', 'WECC generic droop-controlled grid-forming inverter (PNNL-35110, 2023)')
src = s.shapes.add_shape(MSO_SHAPE.OVAL, emu(50), emu(Y0 + 30), emu(46), emu(46))
src.fill.background(); src.line.color.rgb = DARK; src.line.width = Pt(1.25); src.shadow.inherit = False
src.text_frame.paragraphs[0].alignment = PP_ALIGN.CENTER
src.text_frame.margin_left = src.text_frame.margin_right = 0
src.text_frame.word_wrap = False
add_runs(src.text_frame.paragraphs[0], 'E∠δ', 9.5, DARK)
line(s, 96, Y0 + 53, 130, Y0 + 53)
rbox(s, 130, Y0 + 45, 60, 16, '', fill=SOFT, line=DARK, shape=MSO_SHAPE.RECTANGLE)
text(s, 120, Y0 + 26, 80, 14, ['R_{a} + jX_{L}'], size=10, align=PP_ALIGN.CENTER)
line(s, 190, Y0 + 53, 262, Y0 + 53)
line(s, 262, Y0 + 28, 262, Y0 + 78, DARK, 3)
text(s, 240, Y0 + 10, 50, 14, ['V∠θ'], size=10, align=PP_ALIGN.CENTER)
line(s, 262, Y0 + 53, 300, Y0 + 53)
text(s, 300, Y0 + 46, 40, 14, ['grid'], size=10)
line(s, 200, Y0 + 66, 248, Y0 + 66, RED, 1.25, arrow=True)
text(s, 196, Y0 + 68, 60, 14, ['P, Q, I'], size=10, color=RED, align=PP_ALIGN.CENTER)
rbox(s, 28, Y0 + 106, 70, 32, 'P–f droop\n→ δ', fill=RGBColor(0xE3, 0xEC, 0xF8), size=10)
rbox(s, 118, Y0 + 106, 70, 32, 'Q–V droop\n→ E', fill=RGBColor(0xE3, 0xEC, 0xF8), size=10)
rbox(s, 200, Y0 + 112, 80, 20, 'current limiter', fill=RGBColor(0xF8, 0xE3, 0xE3), size=9.5)
line(s, 63, Y0 + 106, 66, Y0 + 76, DARK, 1, arrow=True)
line(s, 150, Y0 + 106, 90, Y0 + 72, DARK, 1, arrow=True)
line(s, 220, Y0 + 112, 94, Y0 + 66, RED, 1, arrow=True)
text(s, 24, Y0 + 190, 330, 50, ['= P ≈ (E·V/X_{L})·(δ − θ),     Q ≈ E·(E − V)/X_{L}'], size=12)
box(s, 370, Y0 + 2, 330, 92, 'why', 'A grid-following inverter needs a grid to follow. A **grid-forming** inverter is a voltage source: it can supply an island and share load like a machine. The data center BESS must do that when the microgrid is islanded.', title='Why grid-forming')
box(s, 370, Y0 + 102, 330, 76, 'why', 'REGFM_A1 is the first generic positive-sequence GFM model (WECC/PNNL), available in PSS/E: a common reference for utilities and vendors.', title='Why this model')
box(s, 370, Y0 + 186, 330, 62, 'note', 'X_{L} (0.05–0.25 pu) decouples P (angle) from Q (magnitude), which is what makes droop control work.', title='Coupling reactance')

# ===================================================================== 28 Control
s = new_slide('REGFM_A1: Control', 'P–f droop, Q–V droop and limiters')
text(s, 24, Y0 + 4, 380, 270, [
    '# P–f droop and overload control',
    '= ω = ω_{0} + m_{p}·(P_{ref} − P_{inv}) + Δω_{lim},     δ = ∫ω dt',
    'PI loops (k_{ppmax}, k_{ipmax}) keep P_{min} ≤ P ≤ P_{max}.',
    '# Q–V droop',
    '= V_{cmd} = V_{ref} + m_{q}·(Q_{ref} − Q_{inv})',
    'VFlag = 1: PI (k_{pv}, k_{iv}) on the terminal voltage gives E, limited to [E_{min}, E_{max}]; VFlag = 0: E directly. PI loops (k_{pqmax}, k_{iqmax}) keep Q_{min} ≤ Q ≤ Q_{max}. Measurements filtered with T_{pf}, T_{qf}, T_{vf}.'], size=11)
rows = [['Symbol', 'PNNL value', 'Meaning'], ['X_{L}', '0.15 pu', 'coupling reactance'], ['m_{p}, m_{q}', '0.01, 0.05', 'droop gains'],
        ['k_{pv}, k_{iv}', '0, 5.86', 'voltage PI'], ['P_{max}, P_{min}', '0.9, 0', 'P limits'], ['Q_{max}, Q_{min}', '±0.44', 'Q limits'],
        ['E_{max}, E_{min}', '1.15, 0', 'E limits'], ['I_{max}', '2.0 pu', 'fault current limit'], ['VFlag', '1', 'regulate terminal V'], ['QVFlag', '1', 'plant changes V_{ref}']]
table(s, 420, Y0 + 2, [80, 76, 124], rows, size=10.5, rowh=22)

# ===================================================================== 29 Limiter
s = new_slide('REGFM_A1: Fault Current Limiter', 'Clamp (as in PSS/E) or virtual resistor')
frame_rect(s, 22, Y0 + 2, 330, 260)
pic(s, 'd_ClampOrVR.png', 26, Y0 + 6, 322, 232)
text(s, 26, Y0 + 242, 322, 14, ['~ `CurrentLimiters.ClampOrVirtualResistor` in Dymola'], size=10.5, align=PP_ALIGN.CENTER)
text(s, 364, Y0 - 2, 336, 24, ['= I = (E∠δ − V∠θ) / (R_{a} + jX_{L})'], size=11)
box(s, 364, Y0 + 26, 336, 82, 'why', 'If |I| > I_{max}: keep the angle of I, set |I| = I_{max}, and recompute the source voltage E = V + (R_{a} + jX_{L})·I. Back to droop control when |I| < I_{max}.', title='Clamp (PSS/E REGFMA1)')
box(s, 364, Y0 + 116, 336, 62, 'why', 'Adds a resistance in series that grows with the overcurrent; an extra option, not in PSS/E.', title='Virtual resistor (Du 2024)')
box(s, 364, Y0 + 186, 336, 62, 'note', 'Inverters cannot carry machine-like fault currents (typically ≤ 2 pu); the limiter sets the fault behaviour.', title='Why it matters')

# ===================================================================== 30 Variants
s = new_slide('OpenIPSL Implementation: Organization and Variants', '`OpenIPSL.Electrical.GFCs.GFMs.REGFMA1` (L. Vanfretti), built step by step')
pic(s, 'c_variants.png', 24, Y0, 676, 112)
text(s, 24, Y0 + 112, 676, 14, ['~ Dymola icons of the six variants: the shade darkens as features are added; the all-options model `REGFMA1` is white.'], size=10.5, align=PP_ALIGN.CENTER)
rows = [['Variant', 'P and Q limiters', 'Fault current limiter'], ['`Light`', 'no', 'none'], ['`PQLims`', 'yes', 'none'],
        ['`PQLimsAndClamp`', 'yes', 'clamp (as PSS/E)'], ['`PQLimsAndVR`', 'yes', 'virtual resistor'],
        ['`PQLimsAndFCL`', 'yes', 'clamp or virtual resistor inside the voltage source'],
        ['`REGFMA1` (recommended)', 'yes', 'replaceable: clamp (default), virtual resistor, either, none']]
table(s, 24, Y0 + 134, [180, 120, 376], rows, size=10.5, rowh=20)

# ===================================================================== 31 Structure & tests
s = new_slide('OpenIPSL Implementation: Structure and Tests', 'Every component is tested before it is combined')
frame_rect(s, 22, Y0 + 2, 340, 250)
pic(s, 'd_REGFMA1.png', 26, Y0 + 6, 332, 222)
text(s, 26, Y0 + 230, 332, 20, ['~ `Variants.REGFMA1`: Q–V and P–f schemes drive the voltage source through the current limiter'], size=10, align=PP_ALIGN.CENTER)
rows = [['Sub-package', 'Contents'], ['`VoltageSources`', 'voltage behind impedance; with limiter; with virtual-resistor input'],
        ['`Components`', 'droop schemes, P/Q limiters, current limiters'], ['`Variants`', 'the six models'],
        ['`Tests.GFCs…`', 'component tests, combining tests, PNNL validation']]
table(s, 376, Y0 + 2, [100, 224], rows, size=10.5, rowh=30)
box(s, 376, Y0 + 166, 324, 90, 'why', '(1) each component alone; (2) components combined, not encapsulated; (3) the encapsulated variant; (4) PNNL validation cases. The QV scheme is tested once per VFlag/QVFlag setting.', title='Test ladder')

# ===================================================================== 32 Validation setup
s = new_slide('Validation Setup: PNNL Cases vs PSS/E', '`OpenIPSL.Tests.GFCs.GFMs.REGFMA1.PNNL`')
frame_rect(s, 22, Y0 + 2, 290, 120)
pic(s, 'd_PNNL_Base.png', 26, Y0 + 8, 282, 100)
text(s, 22, Y0 + 124, 290, 26, ['~ Two-bus network: inverter at bus 401, line, bus 601 played back (voltage and frequency)'], size=10, align=PP_ALIGN.CENTER)
box(s, 22, Y0 + 156, 290, 100, 'why', 'PNNL published PSS/E results for seven events. Reproducing them shows the OpenIPSL model behaves like the industry implementation, in steady state and in limits.', title='Why')
rows = [['#', 'Test', 'Event (3 s)', 'Expected limiter'], ['1', '`VoltStepDown`', 'V: 1.0 → 0.95 pu', 'not active'], ['2', '`VoltStepUp`', 'V: 1.0 → 1.05 pu', 'not active'],
        ['3', '`FreqStepDown`', 'f: 60 → 59.8 Hz', 'not active'], ['4', '`FreqStepUp`', 'f: 60 → 60.2 Hz', 'not active'],
        ['5', '`Fault01s`', '0.000434 pu, 0.1 s', '2 pu to 3.10 s'], ['6', '`Fault05s`', '0.000434 pu, 0.5 s', '2 pu to 3.61 s'],
        ['7', '`Fault05sHI`', '0.0139 pu, 0.5 s', '2 pu to 3.53 s']]
table(s, 326, Y0 + 2, [24, 104, 130, 116], rows, size=10.5, rowh=20)
box(s, 326, Y0 + 176, 374, 80, 'exp', 'P, Q, terminal voltage V, current magnitude |I|, speed deviation. Reference: PSS/E result from PNNL’s release, played back in the test.', title='Compared signals (pu on 0.1 MVA)')


# ===================================================================== 33-36 Validation plots
def vslide(title, sub, panels, why, exp, res, bsize=10.5):
    s = new_slide(title, sub)
    for k, (n, c) in enumerate(panels):
        plot(s, n, 22 + (k % 2) * 206, Y0 + (k // 2) * 140, 198, 136, c)
    box(s, 434, Y0 + 2, 266, 94, 'why', why, title='What it checks', size=bsize)
    box(s, 434, Y0 + 104, 266, 80, 'exp', exp, size=bsize)
    box(s, 434, Y0 + 192, 266, 86, 'res', res, size=bsize)
    return s


vslide('Validation: Voltage Steps (Cases 1–2)', 'Blue: OpenIPSL REGFM_A1     Red dashed: PSS/E',
       [('pnnl_VoltStepDown_Q.png', 'Step down: Q'), ('pnnl_VoltStepUp_Q.png', 'Step up: Q'), ('pnnl_VoltStepDown_V.png', 'Step down: V'), ('pnnl_VoltStepUp_V.png', 'Step up: V')],
       'The Q–V droop, the voltage PI (VFlag = 1) and the Q limiter: to hold the terminal voltage after a 5 % grid step the inverter needs more reactive power than it may give.',
       'Q moves from −0.026 pu until the Q limiter holds it at Q_{max} = 0.44 (step down) or Q_{min} = −0.44 pu (step up); P returns to 0.6 pu.',
       'Curves overlap. RMS error: Q 6.7×10^{−3} / 7.3×10^{−3}, V 1.1×10^{−3} pu. Largest error is timing: PSS/E steps at 3.003 s, the model at 3.000 s.')
vslide('Validation: Frequency Steps (Cases 3–4)', 'Blue: OpenIPSL REGFM_A1     Red dashed: PSS/E',
       [('pnnl_FreqStepDown_P.png', '60 → 59.8 Hz: P'), ('pnnl_FreqStepUp_P.png', '60 → 60.2 Hz: P'), ('pnnl_FreqStepDown_w.png', '60 → 59.8 Hz: speed'), ('pnnl_FreqStepUp_w.png', '60 → 60.2 Hz: speed')],
       'The P–f droop and the overload control: when the grid frequency changes, P must change by ΔP = Δf/(f_{0}·m_{p}), within [P_{min}, P_{max}].',
       'Δf = ∓0.2 Hz ⇒ ΔP = ±0.33 pu. Down: 0.6 → 0.93 asked, held at P_{max} = 0.90. Up: 0.6 → 0.27 pu.',
       'Down: peak 0.92, settles at 0.900 pu; up: 0.267 pu; as PSS/E. RMS error: P 1.4×10^{−3} pu, speed 1.1×10^{−5} pu.')
vslide('Validation: Fault 0.1 s (Case 5)', 'Fault of 0.000434 pu at bus 401, 3.0–3.1 s; blue: OpenIPSL, red dashed: PSS/E',
       [('pnnl_Fault01s_P.png', 'P'), ('pnnl_Fault01s_Q.png', 'Q'), ('pnnl_Fault01s_V.png', 'V'), ('pnnl_Fault01s_I.png', '|I|')],
       'The fault current limiter (clamp): with the voltage near zero the droop would ask for a very large current; the clamp must hold |I| = I_{max} = 2 pu.',
       '|I| = 2 pu during the fault until about 3.10 s, then recovery to the pre-fault point with PSS/E.',
       '|I| clamped at 2 pu as in PSS/E. RMS error: P 8.1×10^{−3}, Q 5.8×10^{−3}, V 1.4×10^{−4}, |I| 7.6×10^{−3} pu.')
vslide('Validation: Fault 0.5 s (Cases 6–7)', 'Low-impedance (6) and higher-impedance (7) fault; blue: OpenIPSL, red dashed: PSS/E',
       [('pnnl_Fault05s_P.png', 'Case 6: P'), ('pnnl_Fault05sHI_P.png', 'Case 7: P'), ('pnnl_Fault05s_I.png', 'Case 6: |I|'), ('pnnl_Fault05sHI_I.png', 'Case 7: |I|')],
       'A long fault: the clamp acts for 0.5 s and the angle keeps moving; after clearing the droop must resynchronise. Case 7 leaves more voltage at the terminal.',
       '|I| = 2 pu until about 3.61 s (case 6) and 3.53 s (case 7); a power swing after clearing, then the pre-fault point.',
       'Same clamp times and swing. RMS error: P 6.9×10^{−3} / 5.1×10^{−3} pu, |I| 6.6×10^{−3} / 4.4×10^{−3} pu.')

# ===================================================================== 37 Summary
s = new_slide('Validation Summary: All Seven PNNL Cases', 'RMS error of OpenIPSL vs PSS/E, pu on 0.1 MVA')
E = [('VoltStepDown', '4.3e-4 6.7e-3 1.1e-3 2.3e-3 2.2e-6'), ('VoltStepUp', '5.5e-4 7.3e-3 1.1e-3 8.1e-4 2.7e-6'),
     ('FreqStepDown', '1.4e-3 3.6e-4 8.3e-6 1.4e-3 1.1e-5'), ('FreqStepUp', '1.4e-3 3.4e-4 7.1e-6 1.4e-3 1.1e-5'),
     ('Fault01s', '8.1e-3 5.8e-3 1.4e-4 7.6e-3 2.9e-4'), ('Fault05s', '6.9e-3 5.8e-3 1.4e-4 6.6e-3 1.9e-4'), ('Fault05sHI', '5.1e-3 4.2e-3 1.1e-4 4.4e-3 1.9e-4')]


def sci(v):
    m, e = v.split('e')
    return f'{m}×10^{{{e.replace("-", "−")}}}'


rows = [['#', 'Test', 'P', 'Q', 'V', '|I|', 'Speed']] + [[str(i + 1), '`' + n + '`'] + [sci(v) for v in vals.split()] for i, (n, vals) in enumerate(E)]
table(s, 60, Y0 + 2, [26, 128, 90, 90, 90, 90, 90], rows, size=11, rowh=21, center_cols=(0, 2, 3, 4, 5, 6))
box(s, 24, Y0 + 182, 216, 70, 'res', 'Error ≤ 2×10^{−5} pu for all cases and signals: the initialization matches PSS/E.', title='Steady state')
box(s, 252, Y0 + 182, 216, 70, 'res', 'RMS error ≤ 8×10^{−3} pu over each event window.', title='Dynamics')
box(s, 480, Y0 + 182, 220, 70, 'note', '3 ms step timing in cases 1–4; first 0.2 s after clearing in cases 5–7, about PSS/E’s own step-size effect.', title='Largest differences')

# ===================================================================== 38 Validation status
s = new_slide('Validation Status', 'Validate what can be validated; consistency checks for what only this library models')
rows = [['Model', 'Done', 'How', 'Next validation'],
        ['REGFM_A1', 'Validated', 'PNNL PSS/E cases 1–7', 'PSCAD comparison'],
        ['SHAF25 shaft', 'Modes = paper', 'Linearized modes vs FBM (0.02 %)', 'PSS/E SHAF25 time response'],
        ['GENDCO', 'Consistency', 'Same steady state as GENROU; DC-offset torque', 'PSS/E GENDCO on FBM case 1-T'],
        ['Generator rotor', 'Consistency', 'Analytic swing equation; split → one inertia; torque = PMECH', 'FBM shaft torques vs paper'],
        ['Generator unit', 'Consistency', 'FBM case 1-T step by step', 'PSCAD/EMTP benchmark torques'],
        ['Data center loads', 'Consistency', 'Separate vs lumped site; single loads; pulse shape', 'PNNL EMT large-load cases']]
table(s, 24, Y0 + 2, [120, 100, 270, 186], rows, size=10.5, rowh=28, first_bold=True,
      colors=colored(rows, 1, {'Validated': GREEN, 'Modes': GREEN, 'Consistency': AMBER}))
box(s, 24, Y0 + 210, 330, 60, 'why', 'Same model as in a reference tool ⇒ same answer (REGFM_A1, GENDCO, SHAF25 at the start point).', title='Formal validation')
box(s, 370, Y0 + 210, 330, 60, 'why', 'Where this library models more (exciter mass at its true position, split rotor), the answer **should** differ; we show it differs in the expected way.', title='Consistency check')

# ===================================================================== 39 Next steps
s = new_slide('Next Steps', 'Finish Task 1, then build the microgrid')
rows = [['Item', 'Target'], ['Task 1 report: models, tests, repository', '12/15/2026'], ['GENDCO and SHAF25 against PSS/E (FBM case 1-T)', 'Dec 2026'],
        ['REGFM_A1 with the data center (grid-connected and islanded)', 'Dec 2026'], ['REGFM_A1 comparison with PSCAD', 'Jan 2027'],
        ['REGFM_B1 (virtual synchronous machine)', 'Spring 2027'], ['Dynamic lines (network resonance)', 'Spring 2027'],
        ['DC-link dynamics of the converters', 'Spring 2027'], ['Task 2: microgrid assembly and studies', 'Spring 2027']]
table(s, 24, Y0 + 2, [270, 84], rows, size=11, rowh=26)
box(s, 380, Y0 + 2, 320, 150, 'why', [
    '1. PSS/E: GENDCO, SHAF25 and IEEET1/GGOV1 on FBM case 1-T.',
    '2. PSCAD/EMTP: shaft torques and torsional frequencies (FBM).',
    '3. PSCAD: REGFM_A1 and the data center loads.',
    '4. Consistency checks for the two-ended rotor and split rotor.'], title='Validation plan', size=11)
box(s, 380, Y0 + 162, 320, 72, 'note', 'REGFM_A1 open-source validated model (IEEE conference) and modeling framework (International Modelica Conference).', title='Publications', size=11)

prs.save(OUT)
print('saved', OUT, len(prs.slides), 'slides')
