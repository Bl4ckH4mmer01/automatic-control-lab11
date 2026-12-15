%% Lab 11 - Problema 5  (anello di tipo 2: nu = 1 + integratore dell'impianto)
clear; close all; s = tf('s');
Gp = 25/(s^3+3.3*s^2+2*s);  Ga = 0.38;  Gs = 2;  Kd = 4;
Gf = 1/(Kd*Gs)
Rd = @(z,m) (1+s/z)/(1+s/(m*z));       % rete anticipatrice: zero in -z, polo in -m*z
%% Controllore (vedi guida per il ragionamento)
Kc = 0.1;  nu = 1;
Gc = Kc/s^nu * Rd(0.8,18)^2 * Rd(0.1,20)
% Prova: confronta l'anello senza la terza rete (zero basso) -> compare un modo lento
%% Verifica
dist.da={'ramp',5.5e-3}; dist.dp={'sin',2e-2,0.02}; dist.ds={'sin',1e-1,40};
spec.er=0.15; spec.eda=5.8; spec.edp=3.6e-4; spec.eds=1.25e-4;
lab11_common(Gp,Ga,Gs,Kd,Gc,dist,spec);
