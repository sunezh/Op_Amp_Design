v {xschem version=3.4.7 file_version=1.2}
G {}
K {}
V {}
S {}
E {}
N -310 80 -310 140 {lab=GND}
N -230 80 -230 100 {lab=GND}
N -310 100 -230 100 {lab=GND}
N -310 -150 -310 20 {lab=#net1}
N -310 -150 -90 -150 {lab=#net1}
N -230 -30 -230 20 {lab=#net2}
N -230 -30 -90 -30 {lab=#net2}
N 210 -150 230 -150 {lab=VOUT}
N -90 -90 -90 -30 {lab=#net2}
N -140 -110 -90 -110 {lab=#net3}
N -220 -110 -200 -110 {lab=VOUT}
N -130 -70 -130 20 {lab=#net3}
N -130 -110 -130 -70 {lab=#net3}
N -130 80 -130 100 {lab=GND}
N -230 100 -130 100 {lab=GND}
N -430 80 -430 100 {lab=GND}
N -430 100 -310 100 {lab=GND}
N -430 -130 -430 20 {lab=#net4}
N -430 -130 -90 -130 {lab=#net4}
C {devices/vsource.sym} -310 50 0 0 {name=VDD value=1.8 savecurrent=false}
C {devices/vsource.sym} -230 50 0 0 {name=VSS value=0 savecurrent=false}
C {devices/gnd.sym} -310 140 0 0 {name=l1 lab=GND}
C {devices/code_shown.sym} 30 0 0 0 {name=s1 only_toplevel=false value=".op
.control
* Check Operating Point
op
print v(vout)
ac dec 100 1 1G

* 3 dB bandwidth
let target = maximum(vdb(vout)) - 3
meas ac bandwidth WHEN vdb(vout) = target

* GBW Product
meas ac gbw WHEN vdb(vout) = 0

plot vdb(vout)
.endc"}
C {sky130_fd_pr/corner.sym} 340 -160 0 0 {name=CORNER only_toplevel=false corner=tt}
C {devices/lab_pin.sym} 230 -150 0 1 {name=p1 sig_type=std_logic lab=VOUT}
C {2stage_opamp.sym} 60 -120 0 0 {name=x2}
C {devices/ind.sym} -170 -110 1 0 {name=L3
m=1
value=1T
footprint=1206
device=inductor}
C {devices/capa.sym} -130 50 0 0 {name=C1
m=1
value=1T
footprint=1206
device="ceramic capacitor"}
C {devices/lab_pin.sym} -220 -110 0 0 {name=p2 sig_type=std_logic lab=VOUT}
C {devices/vsource.sym} -430 50 0 0 {name=VCM value="dc 0.9 ac 1" savecurrent=false}
