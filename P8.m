%% Lab 11 - Problema 8  (anello di tipo 2: nu = 1 + integratore dell'impianto)
clear; close all; s = tf('s');
Gp = -30/(s^3+3*s^2+2*s);  Ga = 0.06;  Gs = 10;  Kd = 10;
Gf = 1/(Kd*Gs)
Rd = @(z,m) (1+s/z)/(1+s/(m*z));       % rete anticipatrice: zero in -z, polo in -m*z
%% Controllore (vedi guida per il ragionamento)
Kc = -3.76;  nu = 1;
Gc = Kc/s^nu * Rd(1,19)^2 * Rd(0.23,20)
% Prova: confronta l'anello senza la terza rete (zero basso) -> compare un modo lento
%% Verifica
dist.da={'step',2.5e-3}; dist.dp={'par',8.5e-3}; dist.ds={'sin',5e-2,40};
spec.er=0.25; spec.eda=1e-2; spec.edp=0.94; spec.eds=1.6e-5;
lab11_common(Gp,Ga,Gs,Kd,Gc,dist,spec);
