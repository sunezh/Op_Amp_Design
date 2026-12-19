v {xschem version=3.4.7 file_version=1.2}
G {}
K {}
V {}
S {}
E {}
T {Note: Some of the lap_pin.sym are hidden (net1, net2, ..., net 5)} -340 320 0 0 0.4 0.4 {}
T {Dummy Devices} -840 -400 0 0 0.4 0.4 {}
N -120 -130 -120 -30 {lab=net1}
N 100 -130 100 -30 {lab=net2}
N -80 -160 60 -160 {lab=net1}
N -60 -160 -60 -110 {lab=net1}
N -120 -110 -60 -110 {lab=net1}
N 100 30 100 50 {lab=net3}
N -120 50 100 50 {lab=net3}
N -120 30 -120 150 {lab=net3}
N -220 180 -160 180 {lab=net4}
N -260 -30 -260 150 {lab=net4}
N -200 130 -200 180 {lab=net4}
N -260 130 -200 130 {lab=net4}
N -120 -230 -120 -190 {lab=VDD}
N -260 -210 -260 -90 {lab=VDD}
N -260 -210 -120 -210 {lab=VDD}
N -120 -210 100 -210 {lab=VDD}
N 100 -210 100 -190 {lab=VDD}
N 380 -50 380 150 {lab=VOUT}
N 100 -80 340 -80 {lab=net2}
N 380 -210 380 -110 {lab=VDD}
N 100 -210 380 -210 {lab=VDD}
N -120 210 -120 250 {lab=VSS}
N -260 210 -260 230 {lab=VSS}
N -260 230 -120 230 {lab=VSS}
N 380 210 380 230 {lab=VSS}
N -120 230 380 230 {lab=VSS}
N -260 180 -260 210 {lab=VSS}
N -120 180 -120 210 {lab=VSS}
N -120 -190 -120 -160 {lab=VDD}
N 100 -190 100 -160 {lab=VDD}
N -120 0 -40 0 {lab=VSS}
N -40 0 100 0 {lab=VSS}
N -160 140 0 140 {lab=net4}
N 0 140 0 180 {lab=net4}
N 0 180 340 180 {lab=net4}
N -160 140 -160 180 {lab=net4}
N 380 130 400 130 {lab=VOUT}
N 380 180 380 210 {lab=VSS}
N 380 -110 380 -80 {lab=VDD}
N -40 0 -40 230 {lab=VSS}
N 360 80 380 80 {lab=VOUT}
N 230 50 230 80 {lab=net5}
N 230 -80 230 -10 {lab=net2}
N -340 -60 -280 -60 {lab=VSS}
N -340 -60 -340 230 {lab=VSS}
N -340 230 -260 230 {lab=VSS}
N 230 80 300 80 {lab=net5}
N 180 20 210 20 {lab=VSS}
N 180 20 180 230 {lab=VSS}
N -780 -270 -760 -270 {lab=VSS}
N -720 -270 -640 -270 {lab=VSS}
N -720 -330 -720 -300 {lab=net3}
N -720 -240 -720 -210 {lab=net3}
N -780 90 -760 90 {lab=VSS}
N -720 90 -640 90 {lab=VSS}
N -720 120 -720 150 {lab=VSS}
N -720 30 -720 60 {lab=VSS}
N -780 -90 -760 -90 {lab=VDD}
N -720 -90 -640 -90 {lab=VDD}
N -720 -150 -720 -120 {lab=VDD}
N -720 -60 -720 -30 {lab=VDD}
N -780 270 -760 270 {lab=VDD}
N -720 270 -640 270 {lab=VDD}
N -720 210 -720 240 {lab=VDD}
N -720 300 -720 330 {lab=VDD}
C {sky130_fd_pr/nfet_01v8.sym} -140 0 0 0 {name=M1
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
C {sky130_fd_pr/nfet_01v8.sym} 120 0 0 1 {name=M2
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
C {sky130_fd_pr/pfet_01v8.sym} -100 -160 0 1 {name=M3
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
C {sky130_fd_pr/pfet_01v8.sym} 80 -160 0 0 {name=M4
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
C {sky130_fd_pr/nfet_01v8.sym} -140 180 0 0 {name=M5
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
C {sky130_fd_pr/nfet_01v8.sym} -240 180 0 1 {name=M6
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
C {sky130_fd_pr/nfet_01v8.sym} 360 180 0 0 {name=M8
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
C {sky130_fd_pr/cap_mim_m3_1.sym} 330 80 3 1 {name=C1 model=cap_mim_m3_1 W=31.6 L=31.6 MF=1 spiceprefix=X}
C {devices/ipin.sym} 140 0 0 1 {name=p3 lab=V+}
C {devices/ipin.sym} -160 0 0 0 {name=p4 lab=V-}
C {devices/opin.sym} 400 130 0 0 {name=p5 lab=VOUT}
C {devices/ipin.sym} -120 -230 0 0 {name=p1 lab=VDD}
C {devices/ipin.sym} -120 250 0 0 {name=p2 lab=VSS}
C {sky130_fd_pr/pfet_01v8.sym} 360 -80 0 0 {name=M7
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
C {sky130_fd_pr/res_xhigh_po_0p69.sym} -260 -60 0 0 {name=R1
W=0.69
L=19
model=res_xhigh_po_0p69
spiceprefix=X
mult=1}
C {sky130_fd_pr/res_xhigh_po_0p69.sym} 230 20 0 0 {name=R2
W=0.69
L=1.25
model=res_xhigh_po_0p69
spiceprefix=X
mult=1}
C {sky130_fd_pr/pfet_01v8.sym} -740 -90 0 0 {name=MD2
L=3
W=8
nf=2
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
C {sky130_fd_pr/pfet_01v8.sym} -740 270 0 0 {name=MD4
L=0.5
W=7
nf=2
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
C {sky130_fd_pr/nfet_01v8.sym} -740 -270 0 0 {name=MD1
L=2
W=20
nf=4 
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
C {sky130_fd_pr/nfet_01v8.sym} -740 90 0 0 {name=MD3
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
C {devices/lab_pin.sym} -780 -270 0 0 {name=p6 sig_type=std_logic lab=VSS}
C {devices/lab_pin.sym} -640 -270 0 1 {name=p7 sig_type=std_logic lab=VSS}
C {devices/lab_pin.sym} -720 -210 0 0 {name=p8 sig_type=std_logic lab=net3}
C {devices/lab_pin.sym} -720 -330 0 0 {name=p9 sig_type=std_logic lab=net3}
C {devices/lab_pin.sym} -780 90 0 0 {name=p14 sig_type=std_logic lab=VSS}
C {devices/lab_pin.sym} -640 90 0 1 {name=p15 sig_type=std_logic lab=VSS}
C {devices/lab_pin.sym} -720 30 0 0 {name=p16 sig_type=std_logic lab=VSS}
C {devices/lab_pin.sym} -720 150 0 0 {name=p17 sig_type=std_logic lab=VSS}
C {devices/lab_pin.sym} -780 -90 0 0 {name=p18 sig_type=std_logic lab=VDD}
C {devices/lab_pin.sym} -640 -90 0 1 {name=p19 sig_type=std_logic lab=VDD}
C {devices/lab_pin.sym} -720 -30 0 0 {name=p20 sig_type=std_logic lab=VDD}
C {devices/lab_pin.sym} -720 -150 0 0 {name=p21 sig_type=std_logic lab=VDD}
C {devices/lab_pin.sym} -780 270 0 0 {name=p22 sig_type=std_logic lab=VDD}
C {devices/lab_pin.sym} -640 270 0 1 {name=p23 sig_type=std_logic lab=VDD}
C {devices/lab_pin.sym} -720 330 0 0 {name=p24 sig_type=std_logic lab=VDD}
C {devices/lab_pin.sym} -720 210 0 0 {name=p25 sig_type=std_logic lab=VDD}
C {devices/lab_pin.sym} -120 -100 0 0 {name=p11 sig_type=std_logic lab=net1 hide=true}
C {devices/lab_pin.sym} 100 -90 0 0 {name=p26 sig_type=std_logic lab=net2 hide=true}
C {devices/lab_pin.sym} -260 90 0 0 {name=p28 sig_type=std_logic lab=net4 hide=true}
C {devices/lab_pin.sym} -120 80 0 0 {name=p29 sig_type=std_logic lab=net3 hide=true}
C {devices/lab_pin.sym} 230 80 0 0 {name=p30 sig_type=std_logic lab=net5 hide=true}
