# Check the cell that `make drc` / `make lvs` are about to run on:
#   - stop (exit 1) if the GDS has no cell of that name, and list the top cells it has;
#   - warn if the cell is empty: DRC would report 0 violations and LVS 0 devices;
#   - warn about other top cells, i.e. cells not placed in it, which are not checked
#     (only if the cell is a top cell itself: for a sub-cell, e.g. `make lvs CELL=...`,
#     the rest of the layout is left out on purpose).
# For `make drc` it then works on the cell flattened, which saves a KLayout start
# (about 2 s) per step done here:
#   - antenna=<file>: checks the antenna rules for poly, licon and the contacts
#     (mcon to via4), which Magic's antenna check (magic_antenna.tcl) doesn't
#     apply or counts wrongly (see below);
#   - flat=<file>: writes the flattened cell into a GDS file of its own, which
#     Magic DRC (magic_drc.tcl) and the antenna check read instead of the layout.
#
# Magic can't take the hierarchy as drawn: it interprets the GDS layers of each
# cell on its own when it reads the file, and only part of the result passes up
# to the cells it is placed in. An n-well drawn in a parent cell, over a pmos18
# PCell (which draws no n-well) and an n-tap cell, is then missing in those
# sub-cells. Magic reports false n-well, tap and latch-up errors there, and its
# extraction doesn't see the pfet, so the antenna check skips its gate. With
# every shape in one cell, Magic reads the layout as drawn. (Magic's own `gds
# flatglob *` is no fix: a sub-cell flattened that way reads as empty, so `make
# drc CELL=<sub-cell>` reports no errors.)
#
# Antenna rules for poly and licon (SkyWater .poly.1 and .licon.1,
# https://skywater-pdk.readthedocs.io/en/main/rules/antenna.html): when poly is
# etched, and when the licon holes are opened, a gate is connected only to its own
# poly. So a gate's "net" here is the merged poly shape it sits under, together
# with any other gates under the same shape, and:
#   poly:  sidewall area (perimeter x 0.18 um) / gate area <= 50
#   licon: area of the licon cuts on that poly / gate area <= 3
# Neither rule has diode relief: nothing connects the gate to diffusion yet. The
# whole poly outline counts, including the poly over the gate. Magic's check starts
# one layer up, at li1, so it never applies these two rules.
#
# Antenna rules for the contacts (SkyWater mcon, via, via2, via3 and via4): when
# a layer of cuts is etched, its holes open onto the layer below, which is
# connected to the gate only through the layers under it. So for each cut layer
# the nets are traced up to the layer the cuts sit on, and:
#   cut area on the net / gate area on the net <= 3 for mcon, 6 for via to via4,
# raised by 18 (mcon) or 36 (vias) x the area in um2 of the diffusion on the net
# (drains, sources, taps, diodes: joined to it through licon). As in the PDK's
# LVS deck, a resistor body (marked on <layer>/13) splits a net, and via3 and
# via4 over a MIM capacitor's top plate (capm, cap2m) don't count, as they don't
# sit on the metal below. Magic applies
# these rules too, but miscounts the cuts: it works out the number of cuts in each
# contact area with the area's width and the cut size in different units, so a
# 40 x 40 array of via cuts counts as 49 (see README). drc_merge.py leaves Magic's
# contact results out.
#
# The antenna file gets one line per gate net over a limit, in the format of
# magic_antenna.tcl's output (drc_merge.py reads both):
#   <layer><TAB><ratio><TAB><limit><TAB><what was measured><TAB><gate>;<shape>;...
# with shapes in microns: "x1 y1 x2 y2" for a box, "x1 y1 x2 y2 x3 y3 ..." for a
# polygon's outline. The gate comes first, then the other gates and the poly
# shape (poly) or the cuts (licon, contacts). The last line is "# total <n>".
#
# usage: klayout -b -r check_cell.py -rd gds=<file.gds> -rd cell=<cell name> \
#            [-rd antenna=<antenna.txt>] [-rd flat=<flat.gds>]
import sys
import pya

POLY_THICKNESS = 0.18  # um, SkyWater FLT for poly
POLY_MAX = 50          # .poly.1
LICON_MAX = 3          # .licon.1
# li1 to met4, each with the cuts that sit on it and SkyWater's limits for them:
# layer, its resistor marker, cuts, cut layer, cuts left out where over, limit,
# + per um2 of diffusion on the net
CONTACTS = (
    ((67, 20), (67, 13), "mcon", (67, 44), None, 3, 18),
    ((68, 20), (68, 13), "via", (68, 44), None, 6, 36),
    ((69, 20), (69, 13), "via2", (69, 44), None, 6, 36),
    ((70, 20), (70, 13), "via3", (70, 44), (89, 44), 6, 36),  # capm: MIM top plate
    ((71, 20), (71, 13), "via4", (71, 44), (97, 44), 6, 36),  # cap2m: MIM top plate
)

ly = pya.Layout()
ly.read(gds)  # noqa: F821  (gds and cell come from -rd, as do antenna and flat)
others = [c.name for c in ly.top_cells() if c.name != cell]  # noqa: F821

if not ly.has_cell(cell):  # noqa: F821
    print(f"Cell {cell} not found in {gds}. Its top cells: {', '.join(others)}")  # noqa: F821
    print("Set TOP_LAYOUT in config.mk to its top cell, or CELL=<cell> on the command line for a sub-cell.")
    sys.exit(1)

if ly.cell(cell).bbox().empty():  # noqa: F821
    print(f"WARNING: cell {cell} is empty, so there is nothing to check.")  # noqa: F821
if others and ly.cell(cell).is_top():  # noqa: F821
    print(f"WARNING: not checked, as they are not placed in {cell}: {', '.join(others)}")  # noqa: F821


def shape_text(polygon, dbu):
    """A polygon in microns: 4 numbers for a box, else the points of its outline."""
    if polygon.is_box():
        b = polygon.bbox().to_dtype(dbu)
        coords = (b.left, b.bottom, b.right, b.top)
    else:
        coords = [v for p in polygon.to_dtype(dbu).each_point_hull() for v in (p.x, p.y)]
    return " ".join(f"{v:.4f}" for v in coords)


def poly_licon_antenna(c):
    dbu = ly.dbu
    layers = {name: ly.layer(*ld) for name, ld in
              (("poly", (66, 20)), ("diff", (65, 20)), ("licon", (66, 44)))}

    def near(layer, box):  # the shapes of a layer around one poly shape
        return pya.Region(c.begin_shapes_rec_overlapping(layers[layer], box))

    lines = []
    for p in pya.Region(c.begin_shapes_rec(layers["poly"])).merged().each():
        shape = pya.Region(p)
        gates = near("diff", p.bbox()) & shape
        gate_area = gates.area() * dbu * dbu
        if gate_area <= 0:
            continue
        n = gates.count()
        gate_text = f"gate area {gate_area:.4f} um2 ({n} gate{'' if n == 1 else 's'})"
        gate_shapes = [shape_text(g, dbu) for g in gates.each()]
        perimeter = p.perimeter() * dbu
        ratio = perimeter * POLY_THICKNESS / gate_area
        if ratio > POLY_MAX:
            lines.append(("poly", ratio, POLY_MAX,
                          f"poly sidewall {perimeter * POLY_THICKNESS:.3f} um2 (perimeter "
                          f"{perimeter:.2f} um x {POLY_THICKNESS} um) / {gate_text}",
                          gate_shapes + [shape_text(p, dbu)]))
        cuts = near("licon", p.bbox()) & shape
        ratio = cuts.area() * dbu * dbu / gate_area
        if ratio > LICON_MAX:
            lines.append(("licon", ratio, LICON_MAX,
                          f"licon area {cuts.area() * dbu * dbu:.4f} um2 ({cuts.count()} cuts) "
                          f"/ {gate_text}",
                          gate_shapes + [shape_text(k, dbu) for k in cuts.each()]))
    return lines


def plural(n, word):
    return f"{n} {word}{'' if n == 1 else 's'}"


def contact_antenna(c):
    dbu = ly.dbu
    lines = []
    for k, (_, _, name, cut_layer, _, limit0, per_diffusion) in enumerate(CONTACTS):
        if c.bbox(ly.layer(*cut_layer)).empty():
            continue  # no such cuts in the cell
        l2n = pya.LayoutToNetlist(pya.RecursiveShapeIterator(ly, c, []))

        def layer(ld, layer_name):
            return l2n.make_layer(ly.layer(*ld), layer_name)

        poly_drawn = layer((66, 20), "poly_drawn")
        diff = layer((65, 20), "diff")
        gate = poly_drawn & diff
        diffusion = (diff - poly_drawn) + layer((65, 44), "tap")
        poly = poly_drawn - layer((66, 13), "poly_res")
        licon = layer((66, 44), "licon")
        for layer_name, region in (("gate", gate), ("diffusion", diffusion), ("poly", poly)):
            l2n.register(region, layer_name)
        for region in (gate, diffusion, poly, licon):
            l2n.connect(region)
        l2n.connect(gate, poly)
        l2n.connect(poly, licon)
        l2n.connect(diffusion, licon)
        # li1 and up to the layer the cuts sit on, each with the cuts on it; `below`
        # ends as the cuts this rule counts
        below = licon
        for i, (ld, res, _, cut_ld, over, _, _) in enumerate(CONTACTS[:k + 1]):
            metal = layer(ld, f"layer{i}") - layer(res, f"res{i}")
            l2n.register(metal, f"metal{i}")
            layer_cuts = layer(cut_ld, f"cuts{i}")
            if over:
                layer_cuts = layer_cuts - layer(over, f"over{i}")
                l2n.register(layer_cuts, f"cuts{i}_counted")
            l2n.connect(metal)
            l2n.connect(layer_cuts)
            l2n.connect(below, metal)
            l2n.connect(metal, layer_cuts)
            below = layer_cuts
        l2n.extract_netlist()
        for net in l2n.netlist().circuit_by_name(c.name).each_net():
            gates = l2n.shapes_of_net(net, gate, True)
            cuts = l2n.shapes_of_net(net, below, True).merged()
            gate_area = gates.area() * dbu * dbu
            if gate_area <= 0 or cuts.is_empty():
                continue
            cut_area = cuts.area() * dbu * dbu
            diffusion_area = l2n.shapes_of_net(net, diffusion, True).area() * dbu * dbu
            limit = limit0 + per_diffusion * diffusion_area
            ratio = cut_area / gate_area
            if ratio <= limit * (1 + 1e-9):  # 1e-9: rounding, e.g. 40 via cuts on 0.15 um2
                continue
            what = (f"{name} area {cut_area:.4f} um2 ({plural(cuts.count(), 'cut')}) / gate "
                    f"area {gate_area:.4f} um2 ({plural(gates.count(), 'gate')})")
            if diffusion_area > 0:
                what += (f" with {diffusion_area:.4f} um2 of diffusion (limit {limit0} + "
                         f"{per_diffusion} x {diffusion_area:.4f})")
            lines.append((name, ratio, f"{limit:.2f}" if diffusion_area > 0 else limit0, what,
                          [shape_text(g, dbu) for g in gates.each()]
                          + [shape_text(p, dbu) for p in cuts.each()]))
    return lines


antenna = globals().get("antenna")
flat = globals().get("flat")
if antenna or flat:
    c = ly.cell(cell)  # noqa: F821
    c.flatten(-1, True)
if antenna:
    lines = poly_licon_antenna(c) + contact_antenna(c)
    with open(antenna, "w") as f:
        for layer, ratio, limit, what, shapes in lines:
            f.write(f"{layer}\t{ratio:.2f}\t{limit}\t{what}\t{';'.join(shapes)}\n")
        f.write(f"# total {len(lines)}\n")
if flat:
    opt = pya.SaveLayoutOptions()
    opt.format = "GDS2"
    opt.clear_cells()
    opt.add_this_cell(c.cell_index())
    ly.write(flat, opt)
