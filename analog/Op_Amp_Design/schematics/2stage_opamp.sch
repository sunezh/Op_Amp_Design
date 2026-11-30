v {xschem version=3.4.7 file_version=1.2}
G {}
K {}
V {}
S {}
E {}
N -120 -80 -120 20 {lab=#net1}
N 100 -80 100 20 {lab=#net2}
N -80 -110 60 -110 {lab=#net1}
N -60 -110 -60 -60 {lab=#net1}
N -120 -60 -60 -60 {lab=#net1}
N 100 80 100 100 {lab=#net3}
N -120 100 100 100 {lab=#net3}
N -120 80 -120 200 {lab=#net3}
N -220 230 -160 230 {lab=#net4}
N -260 20 -260 200 {lab=#net4}
N -200 180 -200 230 {lab=#net4}
N -260 180 -200 180 {lab=#net4}
N -120 -180 -120 -140 {lab=VDD}
N -260 -160 -260 -40 {lab=VDD}
N -260 -160 -120 -160 {lab=VDD}
N -120 -160 100 -160 {lab=VDD}
N 100 -160 100 -140 {lab=VDD}
N 380 0 380 200 {lab=VOUT}
N 100 -30 340 -30 {lab=#net2}
N 380 -160 380 -60 {lab=VDD}
N 100 -160 380 -160 {lab=VDD}
N -120 260 -120 300 {lab=VSS}
N -260 260 -260 280 {lab=VSS}
N -260 280 -120 280 {lab=VSS}
N 380 260 380 280 {lab=VSS}
N -120 280 380 280 {lab=VSS}
N -260 230 -260 260 {lab=VSS}
N -120 230 -120 260 {lab=VSS}
N -120 -140 -120 -110 {lab=VDD}
N 100 -140 100 -110 {lab=VDD}
N -120 50 -40 50 {lab=VSS}
N -40 50 100 50 {lab=VSS}
N -160 190 0 190 {lab=#net4}
N 0 190 0 230 {lab=#net4}
N 0 230 340 230 {lab=#net4}
N -160 190 -160 230 {lab=#net4}
N 380 180 400 180 {lab=VOUT}
N 380 230 380 260 {lab=VSS}
N 380 -60 380 -30 {lab=VDD}
N -40 50 -40 280 {lab=VSS}
N 360 130 380 130 {lab=VOUT}
N 230 100 230 130 {lab=#net5}
N 230 -30 230 40 {lab=#net2}
N -340 -10 -280 -10 {lab=VSS}
N -340 -10 -340 280 {lab=VSS}
N -340 280 -260 280 {lab=VSS}
N 230 130 300 130 {lab=#net5}
N 180 70 210 70 {lab=VSS}
N 180 70 180 280 {lab=VSS}
C {sky130_fd_pr/nfet_01v8.sym} -140 50 0 0 {name=M1
L=2
W=40
nf=8 
mult=1
ad="'int((nf+1)/2) * W/nf * 0.29'" 
pd="'2*int((nf+1)/2) * (W/nf + 0.29)'"
as="'int((nf+2)/2) * W/nf * 0.29'" 
ps="'2*int((nf+2)/2) * (W/nf + 0.29)'"
nrd="'0.29 / W'" nrs="'0.29 / W'"
sa=0 sb=0 sd=0
model=nfet_01v8
spiceprefix=X
}
C {sky130_fd_pr/nfet_01v8.sym} 120 50 0 1 {name=M2
L=2
W=40
nf=8 
mult=1
ad="'int((nf+1)/2) * W/nf * 0.29'" 
pd="'2*int((nf+1)/2) * (W/nf + 0.29)'"
as="'int((nf+2)/2) * W/nf * 0.29'" 
ps="'2*int((nf+2)/2) * (W/nf + 0.29)'"
nrd="'0.29 / W'" nrs="'0.29 / W'"
sa=0 sb=0 sd=0
model=nfet_01v8
spiceprefix=X
}
C {sky130_fd_pr/pfet_01v8.sym} -100 -110 0 1 {name=M3
L=3
W=16
nf=4
mult=1
ad="'int((nf+1)/2) * W/nf * 0.29'" 
pd="'2*int((nf+1)/2) * (W/nf + 0.29)'"
as="'int((nf+2)/2) * W/nf * 0.29'" 
ps="'2*int((nf+2)/2) * (W/nf + 0.29)'"
nrd="'0.29 / W'" nrs="'0.29 / W'"
sa=0 sb=0 sd=0
model=pfet_01v8
spiceprefix=X
}
C {sky130_fd_pr/pfet_01v8.sym} 80 -110 0 0 {name=M4
L=3
W=16
nf=4
mult=1
ad="'int((nf+1)/2) * W/nf * 0.29'" 
pd="'2*int((nf+1)/2) * (W/nf + 0.29)'"
as="'int((nf+2)/2) * W/nf * 0.29'" 
ps="'2*int((nf+2)/2) * (W/nf + 0.29)'"
nrd="'0.29 / W'" nrs="'0.29 / W'"
sa=0 sb=0 sd=0
model=pfet_01v8
spiceprefix=X
}
C {sky130_fd_pr/nfet_01v8.sym} -140 230 0 0 {name=M5
L=1
W=8
nf=2 
mult=1
ad="'int((nf+1)/2) * W/nf * 0.29'" 
pd="'2*int((nf+1)/2) * (W/nf + 0.29)'"
as="'int((nf+2)/2) * W/nf * 0.29'" 
ps="'2*int((nf+2)/2) * (W/nf + 0.29)'"
nrd="'0.29 / W'" nrs="'0.29 / W'"
sa=0 sb=0 sd=0
model=nfet_01v8
spiceprefix=X
}
C {sky130_fd_pr/nfet_01v8.sym} -240 230 0 1 {name=M6
L=1
W=8
nf=2 
mult=1
ad="'int((nf+1)/2) * W/nf * 0.29'" 
pd="'2*int((nf+1)/2) * (W/nf + 0.29)'"
as="'int((nf+2)/2) * W/nf * 0.29'" 
ps="'2*int((nf+2)/2) * (W/nf + 0.29)'"
nrd="'0.29 / W'" nrs="'0.29 / W'"
sa=0 sb=0 sd=0
model=nfet_01v8
spiceprefix=X
}
C {sky130_fd_pr/nfet_01v8.sym} 360 230 0 0 {name=M8
L=1
W=64
nf=16 
mult=1
ad="'int((nf+1)/2) * W/nf * 0.29'" 
pd="'2*int((nf+1)/2) * (W/nf + 0.29)'"
as="'int((nf+2)/2) * W/nf * 0.29'" 
ps="'2*int((nf+2)/2) * (W/nf + 0.29)'"
nrd="'0.29 / W'" nrs="'0.29 / W'"
sa=0 sb=0 sd=0
model=nfet_01v8
spiceprefix=X
}
C {sky130_fd_pr/cap_mim_m3_1.sym} 330 130 3 1 {name=C1 model=cap_mim_m3_1 W=31.6 L=31.6 MF=1 spiceprefix=X}
C {devices/ipin.sym} 140 50 0 1 {name=p3 lab=V+}
C {devices/ipin.sym} -160 50 0 0 {name=p4 lab=V-}
C {devices/opin.sym} 400 180 0 0 {name=p5 lab=VOUT}
C {devices/ipin.sym} -120 -180 0 0 {name=p1 lab=VDD}
C {devices/ipin.sym} -120 300 0 0 {name=p2 lab=VSS}
C {sky130_fd_pr/pfet_01v8.sym} 360 -30 0 0 {name=M7
L=0.5
W=28
nf=8
mult=1
ad="'int((nf+1)/2) * W/nf * 0.29'" 
pd="'2*int((nf+1)/2) * (W/nf + 0.29)'"
as="'int((nf+2)/2) * W/nf * 0.29'" 
ps="'2*int((nf+2)/2) * (W/nf + 0.29)'"
nrd="'0.29 / W'" nrs="'0.29 / W'"
sa=0 sb=0 sd=0
model=pfet_01v8
spiceprefix=X
}
C {sky130_fd_pr/res_xhigh_po_0p69.sym} -260 -10 0 0 {name=R1
W=0.69
L=19
model=res_xhigh_po_0p69
spiceprefix=X
mult=1}
C {sky130_fd_pr/res_xhigh_po_0p69.sym} 230 70 0 0 {name=R2
W=0.69
L=1.25
model=res_xhigh_po_0p69
spiceprefix=X
mult=1}
