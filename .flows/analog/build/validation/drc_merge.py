# Merge Magic's DRC results and the antenna results into the KLayout DRC report,
# so that all of them open as one report in KLayout's Marker Browser. Run by
# `make drc`.
#
# The merged report has three top categories:
#   klayout  every rule of the PDK's KLayout deck (sky130A_mr.drc) with its markers,
#            copied unchanged, including the sub-cell references the deck uses for
#            markers found inside placed cells;
#   magic    one sub-category per rule Magic reported (magic_drc.tcl output), with a
#            box marker per error, in the checked cell's coordinates;
#   antenna  one sub-category per layer whose antenna rule is broken, with one
#            marker per gate net: the gate, the layer's shapes connected to it, and
#            the ratio as a text. poly, licon and the contacts (mcon to via4) come
#            from KLayout (check_cell.py, antenna_klayout), li1 and met1 to met5
#            from Magic (magic_antenna.tcl, antenna).
#
# Magic's contact results are left out: Magic miscounts the cuts (see
# check_cell.py and the README), and check_cell.py checks the contacts instead.
#
# usage: klayout -b -r drc_merge.py -rd klayout=<klayout.lyrdb> -rd magic=<magic.txt> \
#                -rd antenna_klayout=<antenna_klayout.txt> -rd antenna=<antenna.txt> \
#                -rd out=<merged.lyrdb>
# Without antenna_klayout and antenna, the report has no antenna category.
import re
import pya

antenna = globals().get("antenna")
antenna_klayout = globals().get("antenna_klayout")
# SkyWater's contact limits: cut area / gate area, + per um2 of diffusion on the net
CONTACTS = {"mcon": (3, 18, "li1"), "via": (6, 36, "met1"), "via2": (6, 36, "met2"),
            "via3": (6, 36, "met3"), "via4": (6, 36, "met4")}

src = pya.ReportDatabase("")
src.load(klayout)  # noqa: F821  (klayout, magic and out come from -rd)

dst = pya.ReportDatabase("")
dst.description = "SKY130 DRC: KLayout deck + Magic"
dst.top_cell_name = src.top_cell_name
dst.original_file = src.original_file
dst.generator = "drc_merge.py: " + src.generator

# Cells first, then their references (each needs its parent's new id).
cells = {}
for c in src.each_cell():
    cells[c.rdb_id()] = dst.create_cell(c.name(), c.variant(), c.layout_name())
for c in src.each_cell():
    for r in c.each_reference():
        cells[c.rdb_id()].add_reference(pya.RdbReference(r.trans, cells[r.parent_cell_id].rdb_id()))

kl_top = dst.create_category("klayout")
kl_top.description = "KLayout: the PDK deck sky130A_mr.drc (FEOL, BEOL, off-grid)"
cats = {}


def copy_categories(children, parent):
    for c in children:
        n = dst.create_category(parent, c.name())
        n.description = c.description
        cats[c.rdb_id()] = n
        copy_categories(c.each_sub_category(), n)


copy_categories(src.each_category(), kl_top)
for item in src.each_item():
    new = dst.create_item(cells[item.cell_id()].rdb_id(), cats[item.category_id()].rdb_id())
    for v in item.each_value():
        new.add_value(v)

mg_top = dst.create_category("magic")
mg_top.description = "Magic: full sky130 rule set (sky130A.tech, drc(full))"
top = dst.cell_by_qname(src.top_cell_name)
if top is None:
    top = dst.create_cell(src.top_cell_name)
mg_cats = {}
with open(magic) as f:  # noqa: F821
    for line in f:
        line = line.rstrip("\n")
        if not line or line.startswith("#"):
            continue
        coords, why = line.split("\t", 1)
        x1, y1, x2, y2 = (float(v) for v in coords.split())
        m = re.search(r"\(([^()]+)\)\s*$", why)  # rule id at the end, e.g. "(met1.1)"
        name = m.group(1) if m else why
        cat = mg_cats.get(name)
        if cat is None:
            cat = mg_cats[name] = dst.create_category(mg_top, name)
            cat.description = why
        elif why not in cat.description.split("; "):
            cat.description += "; " + why
        new = dst.create_item(top.rdb_id(), cat.rdb_id())
        new.add_value(pya.DBox(x1, y1, x2, y2))
        new.add_value(why)



def shape(text):
    """A box ("x1 y1 x2 y2") or a polygon outline ("x1 y1 x2 y2 x3 y3 ..."), in um,
    as a polygon in nm (Magic's grid is 5 nm, KLayout's 1 nm, so nm is exact)."""
    v = [round(float(x) * 1000) for x in text.split()]
    if len(v) == 4:
        return pya.Polygon(pya.Box(*v))
    return pya.Polygon([pya.Point(v[i], v[i + 1]) for i in range(0, len(v), 2)])


def category(layer, check):
    cat = an_cats.get(layer)
    if cat is None:
        cat = an_cats[layer] = dst.create_category(an_top, layer)
        if layer == "poly":
            cat.description = ("poly of a gate: sidewall area (perimeter x 0.18 um) / gate "
                               "area over 50 (SkyWater .poly.1). When poly is etched, a gate is "
                               "connected only to its own poly. Checked by KLayout.")
        elif layer == "licon":
            cat.description = ("licon cuts on the poly of a gate: cut area / gate area over 3 "
                               "(SkyWater .licon.1). Checked by KLayout.")
        elif layer in CONTACTS:
            limit, per_um2, below = CONTACTS[layer]
            cat.description = (f"{layer} cuts on the {below} of a gate's net: cut area / gate "
                               f"area over {limit}, or over {limit} + {per_um2} x the area in "
                               "um2 of the diffusion on the net (SkyWater). Checked by KLayout.")
        else:
            cat.description = (f"{layer} connected to a gate: sidewall area (perimeter x "
                               "thickness) / gate area over the limit. Checked by Magic.")
    return cat


def add_antenna(path, checker):
    with open(path) as f:
        for line in f:
            line = line.rstrip("\n")
            if not line or line.startswith("#"):
                continue
            layer, ratio, limit, check, shapes = line.split("\t")
            if checker == "Magic" and check.endswith(" contact"):
                continue  # Magic miscounts the cuts: check_cell.py checks the contacts
            factor = float(ratio) / float(limit)
            # 3 decimals just over a limit, where 2 would show 1.00
            factor_text = f"{factor:.2f}" if factor >= 1.005 else f"{factor:.3f}"
            item = dst.create_item(top.rdb_id(), category(layer, check).rdb_id())
            gate, *rest = [shape(s) for s in shapes.split(";")]
            item.add_value(gate.bbox().to_dtype(0.001) if gate.is_box() else gate.to_dtype(0.001))
            # The other gates and shapes (Magic: tiles), merged into polygons.
            for poly in pya.Region(rest).merged().each():
                item.add_value(poly.to_dtype(0.001))
            if checker == "KLayout":
                item.add_value(f"{factor_text} x the allowed antenna ratio "
                               f"(KLayout: {check} = {ratio} > {limit})")
            else:
                # Magic scales every ratio to its largest limit (400) when it prints
                # them, so for li1 only ratio / limit means anything.
                item.add_value(f"{factor_text} x the allowed antenna ratio (Magic, plane "
                               f"{check}: effective antenna ratio {ratio} > limit {limit})")


if antenna or antenna_klayout:
    an_top = dst.create_category("antenna")
    an_top.description = ("Antenna rules (SkyWater rules/antenna), checked layer by layer as "
                          "each is etched: poly, licon and the contacts (mcon to via4) by "
                          "KLayout (check_cell.py), li1 and met1 to met5 by Magic's "
                          "antennacheck (sky130A.tech)")
    an_cats = {}
    if antenna_klayout:
        add_antenna(antenna_klayout, "KLayout")
    if antenna:
        add_antenna(antenna, "Magic")

dst.save(out)  # noqa: F821
