v {xschem version=3.4.7 file_version=1.2}
G {}
K {}
V {}
S {}
E {}
N -300 -90 -300 10 {lab=#net1}
N -300 -90 -60 -90 {lab=#net1}
N -210 -30 -210 10 {lab=#net2}
N -210 -30 -60 -30 {lab=#net2}
N -300 70 -300 130 {lab=GND}
N -210 70 -210 90 {lab=GND}
N -300 90 -210 90 {lab=GND}
N -140 -70 -60 -70 {lab=#net3}
N -140 -70 -140 10 {lab=#net3}
N -140 70 -140 130 {lab=GND}
N -80 -50 -80 20 {lab=VOUT}
N -80 -50 -60 -50 {lab=VOUT}
N 240 -90 290 -90 {lab=VOUT}
N -80 20 270 20 {lab=VOUT}
N 270 -90 270 20 {lab=VOUT}
C {devices/code_shown.sym} 120 130 0 0 {name=s1 only_toplevel=false value=".op
.control
op
print v(vout)
print i(vtest)
ac dec 100 1 1G
let zin_vec = 1 / abs(i(vtest))
meas ac zin find zin_vec at=1k
plot zin_vec
.endc"}
C {sky130_fd_pr/corner.sym} 360 -20 0 0 {name=CORNER only_toplevel=false corner=tt}
C {devices/vsource.sym} -300 40 0 0 {name=VDD value=1.8 savecurrent=false}
C {devices/vsource.sym} -210 40 0 0 {name=VSS value=0 savecurrent=false}
C {devices/gnd.sym} -300 130 0 0 {name=l1 lab=GND}
C {devices/lab_pin.sym} 290 -90 0 1 {name=p1 sig_type=std_logic lab=VOUT}
C {devices/gnd.sym} -140 130 0 0 {name=l2 lab=GND}
C {devices/vsource.sym} -140 40 0 0 {name=VTEST value="dc 0.9 ac 1" savecurrent=false}
C {2stage_opamp.sym} 90 -60 0 0 {name=x1}
