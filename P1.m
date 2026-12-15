%% Lab 11 - Problema 1
clear; close all; s = tf('s');
Gp = 25/(s^3+3.3*s^2+2*s);  Ga = 0.095;  Gs = 1;  Kd = 1;
Gf = 1/(Kd*Gs)                          % = 1
%% Passo 1: guadagno e tipo del controllore (vincoli statici)
% ramp. ref : 1/(Kc*Ga*12.5)  <= 0.15   -> Kc >= 5.614
% da cost.  : 5.5e-3/(Kc*Ga)  <= 0.015  -> Kc >= 3.86
Kc = 6;  nu = 0;
%% Passo 2: vincoli dinamici (sovraelong., tr, ts) -> zeta, Tp, Sp, wc
sh = 0.10; zeta = abs(log(sh))/sqrt(pi^2+log(sh)^2)
Tp_dB = 20*log10(1/(2*zeta*sqrt(1-zeta^2)))
k = sqrt(sqrt(1+4*zeta^4)-2*zeta^2);
wc_tr = k*(pi-acos(zeta))/(sqrt(1-zeta^2)*3)   % da tr <= 3 s
wc_ts = k*3/(zeta*12)                          % da ts <= 12 s
%% Passo 3: anello "di partenza" e lettura a wc* = 1.2 rad/s
L0 = Kc/s^nu*Ga*Gp*Gs*Gf;
wcs = 1.2; [m0,ph0] = bode(L0,wcs); ph0 = mod(ph0,360)-360; fprintf('|L0| = %.2f dB, arg = %.1f deg\n',20*log10(m0),ph0);
%% Passo 4: rete anticipatrice (fase mancante) + rete attenuatrice (modulo in eccesso)
phi = (-180+65) - ph0;                         % fase da recuperare
md  = (1+sind(phi))/(1-sind(phi));  taud = sqrt(md)/wcs;
Rd  = (1+taud*s)/(1+taud*s/md);
mi  = m0*sqrt(md);                              % modulo da togliere (lineare)
taui = mi/(wcs/10);                             % zero della rete una decade sotto wc
Ri  = (1+taui*s/mi)/(1+taui*s);
Gc  = Kc/s^nu*Rd*Ri
%% Passo 5: verifica
dist.da={'step',5.5e-3}; dist.dp={'sin',2e-2,0.02}; dist.ds={'sin',1e-1,40};
spec.er=0.15; spec.eda=1.5e-2; spec.edp=5e-4; spec.eds=5e-4;
lab11_common(Gp,Ga,Gs,Kd,Gc,dist,spec);
