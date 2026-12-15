%% Lab 11 - Problema 4
clear; close all; s = tf('s');
Gp = -30/(s^3+3*s^2+2*s);  Ga = 0.006;  Gs = 1;  Kd = 1;
Gf = 1/(Kd*Gs)
%% Passo 1: vincoli statici -> tipo nu e guadagno Kc (vedi guida)
Kc = -65;  nu = 0;
%% Passo 3: anello di partenza letto a wc*
L0 = Kc/s^nu*Ga*Gp*Gs*Gf;
wcs = 1.5; [m0,ph0] = bode(L0,wcs); ph0 = mod(ph0,360) - 360;   % fase in (-360,0]
fprintf('|L0(j%.2f)| = %.2f dB, arg = %.1f deg\n',wcs,20*log10(m0),ph0);
%% Passo 4: reti correttrici
PMt = 70; nl = 3;                       % margine di fase obiettivo, n. reti anticipatrici
phi = ((-180+PMt) - ph0)/nl;                % fase recuperata da ogni rete
md  = (1+sind(phi))/(1-sind(phi));  taud = sqrt(md)/wcs;
Rd  = ((1+taud*s)/(1+taud*s/md))^nl;
mi  = m0*md^(nl/2);                         % modulo in eccesso dopo le anticipatrici
Ri  = 1;
if mi > 1, taui = mi/(wcs/5); Ri = (1+taui*s/mi)/(1+taui*s); end
fprintf('md = %.3f (x%d), taud = %.4f, mi = %.3f\n',md,nl,taud,mi);
Gc  = Kc/s^nu*Rd*Ri
%% Passo 5: verifica
dist.da={'step',2.5e-3}; dist.dp={'ramp',8.5e-3}; dist.ds={'sin',5e-2,40};
spec.er=0.25; spec.eda=1e-2; spec.edp=1.5e-3; spec.eds=5e-4;
lab11_common(Gp,Ga,Gs,Kd,Gc,dist,spec);
