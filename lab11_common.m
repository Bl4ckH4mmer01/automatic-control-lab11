function res = lab11_common(Gp,Ga,Gs,Kd,Gc,dist,spec)
% Analisi completa del progetto: L, margini, errori a regime, risposta al gradino.
% dist: struct con campi da, dp, ds = {tipo, ampiezza, (omega)}
s  = tf('s');
Gf = 1/(Kd*Gs);                       % retroazione: Kd = Gr/(Gs*Gf), Gr = 1
L  = minreal(Gc*Ga*Gp*Gs*Gf);         % funzione d'anello
S  = minreal(1/(1+L));   T = minreal(L/(1+L));
[Gm,Pm,~,wc] = margin(L);
fprintf('wc = %.3f rad/s, PM = %.1f deg, GM = %.1f dB\n',wc,Pm,20*log10(Gm));
% errori a regime (valori calcolati con il teorema del valore finale / risposta armonica)
fprintf('|e_r|   = %.4g  (lim %.3g)\n', sserr(Kd*S,{'ramp',1}), spec.er);
fprintf('|e_da|  = %.4g  (lim %.3g)\n', sserr(Gp*S,dist.da),   spec.eda);
fprintf('|e_dp|  = %.4g  (lim %.3g)\n', sserr(S,dist.dp),      spec.edp);
fprintf('|e_ds|  = %.4g  (lim %.3g)\n', sserr(T/Gs,dist.ds),   spec.eds);
% risposta al gradino (normalizzata rispetto a Kd)
W = minreal(Kd*T);
info = stepinfo(W,'SettlingTimeThreshold',0.05,'RiseTimeLimits',[0 1]);
fprintf('s_hat = %.2f %%  tr = %.2f s  ts5 = %.2f s\n',info.Overshoot,info.RiseTime,info.SettlingTime);
figure; margin(L); grid on; title('Bode di L');
figure; nichols(L); ngrid; title('Nichols di L');
figure; step(W); grid on; title('Risposta al gradino y(t)');
res = struct('L',L,'S',S,'T',T,'info',info);
end
function e = sserr(H,d)
switch d{1}
  case 'sin',  e = d{2}*abs(squeeze(freqresp(H,d{3})));
  otherwise
    k = find(strcmp(d{1},{'step','ramp','par'}))-1;     % 0,1,2
    s = tf('s'); e = abs(d{2}*factorial(k)*dcgain(minreal(H/s^k)));
end
end
