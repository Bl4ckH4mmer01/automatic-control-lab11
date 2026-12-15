%% Lab 11 - Problema 7  (anello di tipo 2: nu = 1 + integratore dell'impianto)
clear; close all; s = tf('s');
Gp = 100/(s^3+5.5*s^2+4.5*s);  Ga = 0.112;  Gs = 0.5;  Kd = 8;
Gf = 1/(Kd*Gs)
Rd = @(z,m) (1+s/z)/(1+s/(m*z));       % rete anticipatrice: zero in -z, polo in -m*z
%% Controllore (vedi guida per il ragionamento)
Kc = 0.67;  nu = 1;
Gc = Kc/s^nu * Rd(0.9,18)^2 * Rd(0.15,20)
% Prova: confronta l'anello senza la terza rete (zero basso) -> compare un modo lento
%% Verifica
dist.da={'ramp',1.5e-3}; dist.dp={'sin',16e-2,0.03}; dist.ds={'sin',2e-1,60};
spec.er=0.15; spec.eda=2.14; spec.edp=5.1e-3; spec.eds=1.6e-3;
lab11_common(Gp,Ga,Gs,Kd,Gc,dist,spec);
