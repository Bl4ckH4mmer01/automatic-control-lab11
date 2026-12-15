%% Lab 11 - Problema 6  (anello di tipo 2: nu = 1 + integratore dell'impianto)
clear; close all; s = tf('s');
Gp = 40/(s^3+3*s^2+4.5*s);  Ga = -0.27;  Gs = 3;  Kd = 3;
Gf = 1/(Kd*Gs)
Rd = @(z,m) (1+s/z)/(1+s/(m*z));       % rete anticipatrice: zero in -z, polo in -m*z
%% Controllore (vedi guida per il ragionamento)
Kc = -0.073;  nu = 1;
Gc = Kc/s^nu * Rd(0.9,18)^2 * Rd(0.065,18)
% Prova: confronta l'anello senza la terza rete (zero basso) -> compare un modo lento
%% Verifica
dist.da={'step',8.5e-3}; dist.dp={'par',3e-3}; dist.ds={'sin',1e-2,50};
spec.er=0.35; spec.eda=1.75e-2; spec.edp=0.375; spec.eds=3.3e-5;
lab11_common(Gp,Ga,Gs,Kd,Gc,dist,spec);
