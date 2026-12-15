%% Lab 11 - Problema 2
clear; close all; s = tf('s');
Gp = 40/(s^2+3*s+4.5);  Ga = -0.09;  Gs = 1;  Kd = 1;
Gf = 1/(Kd*Gs)
%% Passo 1: vincoli statici -> tipo nu e guadagno Kc (vedi guida)
Kc = -4;  nu = 1;
%% Passo 3: anello di partenza letto a wc*
L0 = Kc/s^nu*Ga*Gp*Gs*Gf;
wcs = 2.2; [m0,ph0] = bode(L0,wcs); ph0 = mod(ph0,360) - 360;   % fase in (-360,0]
fprintf('|L0(j%.2f)| = %.2f dB, arg = %.1f deg\n',wcs,20*log10(m0),ph0);
%% Passo 4: reti correttrici
PMt = 65; nl = 2;                       % margine di fase obiettivo, n. reti anticipatrici
phi = ((-180+PMt) - ph0)/nl;                % fase recuperata da ogni rete
md  = (1+sind(phi))/(1-sind(phi));  taud = sqrt(md)/wcs;
Rd  = ((1+taud*s)/(1+taud*s/md))^nl;
mi  = m0*md^(nl/2);                         % modulo in eccesso dopo le anticipatrici
Ri  = 1;
if mi > 1, taui = mi/(wcs/7); Ri = (1+taui*s/mi)/(1+taui*s); end
fprintf('md = %.3f (x%d), taud = %.4f, mi = %.3f\n',md,nl,taud,mi);
Gc  = Kc/s^nu*Rd*Ri
%% Passo 5: verifica
dist.da={'step',8.5e-3}; dist.dp={'ramp',3e-3}; dist.ds={'sin',1e-2,50};
spec.er=0.35; spec.eda=1.75e-2; spec.edp=1e-3; spec.eds=2e-4;
lab11_common(Gp,Ga,Gs,Kd,Gc,dist,spec);
