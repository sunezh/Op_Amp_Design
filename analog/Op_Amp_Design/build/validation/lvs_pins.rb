# Pin-name check for LVS, shared by lvs_cell.lvs (make lvs) and lvs_menu.rb
# (Tools > LVS). Each evaluates this file inside the LVS engine before the PDK
# deck, with prj_pin_cell set to the layout cell being checked and $schematic to
# the LVS netlist, whose top subcircuit xschem2lvs.py names after that cell.
#
# The deck pairs the top-level pins of layout and schematic by connectivity
# only: a pin label on the wrong net (e.g. ua[1] and ua[2] swapped, so the V+ pad
# would be V-) still gives MATCH, and a pin with no label in the layout goes
# unnoticed. This pairs the net of each pin of the schematic's top subcircuit
# with the layout net of the same name, so a label on the wrong net is a
# mismatch, and it stops with an error if the layout has no net of that name
# (label missing, misspelled, or on a layer the deck doesn't read). Case is
# ignored. A layout net with labels of different names is named after all of
# them, joined by commas (VOUT,ua[0]): any of them counts.
#
# It wraps the engine's compare, which the deck calls once the layout is
# extracted and the schematic read. The deck calls compare twice (to compare,
# then `if ! compare` for its exit code): the nets are paired on the first call,
# and the pairing holds for the second. Local variables are prefixed prj_, as in
# the files that evaluate this one.

prj_pin_netlist = $schematic
prj_pins_done = false
define_singleton_method(:compare) do |*args|
  unless prj_pins_done
    prj_pins_done = true
    # The pins as spelled in the netlist (KLayout's netlist reader upper-cases them).
    prj_pins = []
    File.read(prj_pin_netlist).gsub(/\n\+/, " ").each_line do |prj_l|
      prj_t = prj_l.split
      if prj_t[0].to_s.casecmp?(".subckt") && prj_t[1].to_s.casecmp?(prj_pin_cell)
        prj_pins = prj_t[2..-1].reject { |prj_p| prj_p.include?("=") }
      end
    end
    prj_lc = prj_sc = nil
    netlist.each_circuit { |prj_c| prj_lc = prj_c if prj_c.name.casecmp?(prj_pin_cell) }
    schematic.each_circuit { |prj_c| prj_sc = prj_c if prj_c.name.casecmp?(prj_pin_cell) }
    prj_paired = []
    prj_missing = []
    prj_pins.each do |prj_p|
      prj_ln = prj_sn = nil
      prj_lc && prj_lc.each_net do |prj_n|
        prj_ln ||= prj_n if prj_n.name.to_s.split(",").any? { |prj_s| prj_s.casecmp?(prj_p) }
      end
      prj_sc && prj_sc.each_net { |prj_n| prj_sn ||= prj_n if prj_n.name.to_s.casecmp?(prj_p) }
      if prj_ln && prj_sn
        same_nets!(prj_lc, prj_ln, prj_sc, prj_sn)
        prj_paired << (prj_ln.name.casecmp?(prj_p) ? prj_p : "#{prj_p} (layout net #{prj_ln.name})")
      else
        prj_missing << prj_p
      end
    end
    unless prj_missing.empty?
      raise "Pin check: layout cell #{prj_pin_cell} has no net named #{prj_missing.join(', ')} " \
            "(#{prj_missing.size == 1 ? 'a pin' : 'pins'} of the schematic). Label each pin in the " \
            "layout with a text on a label layer the PDK deck reads, e.g. 71/5 for met4 " \
            "(text on the pin layer, 71/16, is not read)."
    end
    if prj_pins.empty?
      puts "Pin check: the schematic's top subcircuit has no pins, so no pin names were checked."
    else
      puts "Pin check: pins paired by name with the layout's nets: #{prj_paired.join(', ')}"
    end
  end
  super(*args)
end
