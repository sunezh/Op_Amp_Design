v {xschem version=3.4.7 file_version=1.2}
G {}
K {}
V {}
S {}
E {}
N -190 -30 -150 -30 {lab=VDPWR}
N -190 -10 -150 -10 {lab=ua[1]}
N -200 -10 -190 -10 {lab=ua[1]}
N -200 -30 -190 -30 {lab=VDPWR}
N -200 10 -150 10 {lab=ua[2]}
N -200 30 -150 30 {lab=VGND}
N 150 -30 200 -30 {lab=ua[0]}
C {2stage_opamp.sym} 0 0 0 0 {name=x1}
C {devices/ipin.sym} -200 -30 0 0 {name=p6 lab=VDPWR}
C {devices/ipin.sym} -200 -10 0 0 {name=p1 lab=ua[1]}
C {devices/ipin.sym} -200 10 0 0 {name=p7 lab=ua[2]}
C {devices/ipin.sym} -200 30 0 0 {name=p8 lab=VGND}
C {devices/opin.sym} 200 -30 0 0 {name=p9 lab=ua[0]}
