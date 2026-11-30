v {xschem version=3.4.7 file_version=1.2}
G {}
K {}
V {}
S {}
E {}
N -140 60 -140 120 {lab=GND}
N -60 60 -60 80 {lab=GND}
N -140 80 -60 80 {lab=GND}
N -140 -160 -140 0 {lab=#net1}
N -140 -160 80 -160 {lab=#net1}
N 380 -160 400 -160 {lab=VOUT}
N 30 -120 80 -120 {lab=#net2}
N -50 -120 -30 -120 {lab=VOUT}
N -60 -60 -60 -0 {lab=#net3}
N -60 -60 80 -60 {lab=#net3}
N 80 -100 80 -60 {lab=#net3}
N 40 -120 40 -30 {lab=#net2}
N 40 30 40 50 {lab=#net4}
N -140 120 40 120 {lab=GND}
N 40 110 40 120 {lab=GND}
N -250 60 -250 80 {lab=GND}
N -250 80 -140 80 {lab=GND}
N -250 -140 -250 0 {lab=#net5}
N -250 -140 80 -140 {lab=#net5}
C {devices/vsource.sym} -140 30 0 0 {name=VDD value=1.8 savecurrent=false}
C {devices/vsource.sym} -60 30 0 0 {name=VSS value=0 savecurrent=false}
C {devices/gnd.sym} -140 120 0 0 {name=l1 lab=GND}
C {devices/vsource.sym} -250 30 0 0 {name=VCM value="dc 0.9 ac 1" savecurrent=false}
C {devices/code_shown.sym} 450 60 0 0 {name=s1 only_toplevel=false value=".op
.control
* Check Operating Point
op
print v(vout)
ac dec 100 1 1G

* CMRR
let A_cm = vdb(vout)[0]
print A_cm
print (74.35635 - A_cm)

plot vdb(vout)
.endc"}
C {sky130_fd_pr/corner.sym} 480 -150 0 0 {name=CORNER only_toplevel=false corner=tt}
C {devices/lab_pin.sym} 400 -160 0 1 {name=p1 sig_type=std_logic lab=VOUT}
C {devices/vsource.sym} 40 0 0 0 {name=VDIFF value="dc 0 ac 1" savecurrent=false}
C {2stage_opamp.sym} 230 -130 0 0 {name=x1}
C {devices/ind.sym} 0 -120 1 0 {name=L3
m=1
value=1T
footprint=1206
device=inductor}
C {devices/capa.sym} 40 80 0 0 {name=C1
m=1
value=1T
footprint=1206
device="ceramic capacitor"}
C {devices/lab_pin.sym} -50 -120 0 0 {name=p2 sig_type=std_logic lab=VOUT}
