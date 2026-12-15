# Lab 11 – Automatic Control: guida passo-passo

L'idea di questa guida: **ogni problema si risolve con la stessa ricetta in 5 passi**.
Il Problema 1 è spiegato riga per riga; per gli altri trovi i conti essenziali e il progetto finale,
così puoi rifarli da solo seguendo lo stesso schema. Tutti i risultati sono stati verificati numericamente
(simulazione + risposta in frequenza). Gli script MATLAB sono in questa cartella (`P1.m` … `P8.m` + `lab11_common.m`).

---

## 0. Lo schema e le formule che usiamo sempre

```
 r → Gr → (+) → Gc → Ga → (+ da) → Gp → (+ dp) → y
           ↑(−)                                  │
           └──── Gf ←── (+ ds) ←── Gs ←──────────┘
```

* **Gf (feedback gain)**: si sceglie per ottenere il guadagno statico desiderato:
  `Kd = Gr/(Gs·Gf)`  ⇒  **Gf = 1/(Kd·Gs)** (Gr = 1).
* **Funzione d'anello**: `L = Gc·Ga·Gp·Gs·Gf = Gc·Ga·Gp / Kd`
* **Controllore**: `Gc(s) = Kc/s^ν · Rd(s) · Ri(s)`
  * rete anticipatrice  `Rd = (1+τd s)/(1+τd s/md)`  → aggiunge fase (max `asin((md−1)/(md+1))` a ω = √md/τd) e alza il modulo di √md lì
  * rete attenuatrice `Ri = (1+τi s/mi)/(1+τi s)` → abbassa il modulo di mi alle alte frequenze, quasi senza toccare la fase se messa ~1 decade sotto ωc
* **Errore** `e = Kd·r − y`. I contributi:

| sorgente | e(s) | come si calcola a regime |
|---|---|---|
| riferimento r | `Kd·S·r` | teorema del valore finale |
| da (ingresso impianto) | `−Gp·S·da` | valore finale |
| dp (uscita) | `−S·dp` | valore finale / `ap·|S(jωp)|` se sinusoidale |
| ds (sensore) | `(T/Gs)·ds` | `as·|T(jωs)|/Gs` se sinusoidale |

  con `S = 1/(1+L)`, `T = L/(1+L)`.

> ⚠️ Lo schema è quello delle slide (da entra tra Ga e Gp, ds all'uscita del sensore). Lo si verifica con i
> risultati del foglio: ad es. P4 dà |Kc| ≥ 41.6 per da proprio se da entra **dopo** Ga. Per P5–P8 (Gs ≠ 1)
> confronta comunque con lo schema delle tue slide.

### Le 5 fasi
1. **Vincoli statici** (S1–S3 e disturbi polinomiali) → tipo ν del controllore e |Kc| minimo, segno di Kc.
2. **Disturbi sinusoidali** → vincoli in frequenza: `|S(jω)| ≤ M_S` a bassa freq., `|T(jω)| ≤ M_T` ad alta freq.
3. **Specifiche dinamiche** (ŝ, tr, ts) → ζ, picchi Tp/Sp (→ margine di fase), intervallo per ωc.
4. **Progetto** su Bode/Nichols: leggo L₀ = (Kc/s^ν)·Ga·Gp/Kd alla ωc* scelta, metto reti anticipatrici per la fase e una rete attenuatrice (o riduco Kc, se è libero) per il modulo.
5. **Verifica** con simulazione: se una specifica non torna, si ritocca ωc* / margine / posizione delle reti.

### Formule della fase 3 (sistema del 2° ordine "modello")
* `ζ = |ln ŝ| / √(π² + ln² ŝ)`
* `Tp = 1/(2ζ√(1−ζ²))` (picco di |T|), `Sp` dalla formula delle slide (picco di |S|)
* margine di fase "equivalente": `PM ≈ atan( 2ζ / √(√(1+4ζ⁴) − 2ζ²) )`
* `ωc/ωn = √(√(1+4ζ⁴) − 2ζ²)`
* rise time (0→100%): `ωn·tr = (π − acos ζ)/√(1−ζ²)`  ⇒ ωc minima
* settling 5%: `ts ≈ 3/(ζ ωn)` ⇒ ωc minima

| P | ŝ | ζ | Tp [dB] | Sp [dB] | PM richiesto ≈ | ωc ≥ (tr) | ωc ≥ (ts) |
|---|---|---|---|---|---|---|---|
| 1 | 10% | 0.59 | 0.41 | 2.68 | 57–59° | 0.66 | 0.31 |
| 2 | 8%  | 0.63 | 0.21 | 2.47 | 58–61° | 0.81 | 0.33 |
| 3 | 12% | 0.56 | 0.66 | 2.88 | 55–56° | 0.97 | 0.50 |
| 4 | 15% | 0.52 | 1.06 | 3.20 | 53° | 0.55 | 0.32 |
| 5 | 12% | 0.56 | 0.66 | 2.88 | 55–56° | 0.78 | 0.80 |
| 6 | 9%  | 0.61 | 0.30 | 2.58 | 58–60° | 0.85 | 0.44 |
| 7 | 13% | 0.55 | 0.79 | 2.99 | 54–55° | 1.07 | 0.69 |
| 8 | 14% | 0.53 | 0.92 | 3.09 | 53–54° | 0.77 | 0.33 |

> Queste sono **stime** (il sistema reale non è un 2° ordine): servono a scegliere ωc* e PM; la parola finale la dà la simulazione.
> In pratica conviene puntare a un PM di qualche grado in più (60–70°) perché la rete attenuatrice "ruba" fase e i dipoli lenti aumentano la sovraelongazione.

---

## Problema 1 — svolto per intero

`Gp = 25/(s³+3.3s²+2s) = 25/(s(s+0.8)(s+2.5))`, Ga = 0.095, Gs = 1, Kd = 1 ⇒ **Gf = 1**.

**Osservazioni sull'impianto**: un polo nell'origine (tipo 1), poli in −0.8 e −2.5.
Guadagno "di velocità" di Gp: `lim s·Gp = 25/2 = 12.5`. Ga·Gp > 0 ⇒ **Kc > 0**.

### Passo 1 – vincoli statici
* **(S2) rampa, |e_r| ≤ 0.15.** L'impianto ha già 1 integratore ⇒ con ν = 0 l'anello è di tipo 1 e l'errore a rampa è finito:
  `e_r = Kd·R0 / Kv`, `Kv = lim s·L = Kc·Ga·12.5/Kd = 1.1875·Kc`
  ⇒ `1/(1.1875 Kc) ≤ 0.15` ⇒ **Kc ≥ 5.614** ✅ (coincide col foglio).
* **(S3) da costante, |e_da| ≤ 1.5·10⁻².** `e = −Gp·S·da`; per s→0 `Gp/(1+L) → Gp/L = Kd/(Gc·Ga)` = `1/(0.095·Kc)`
  ⇒ `5.5·10⁻³/(0.095 Kc) ≤ 0.015` ⇒ **Kc ≥ 3.86** ✅.

  (Nota: l'integratore di Gp *non* annulla l'effetto di da perché da entra **prima** dell'integratore.)
* Scelta: **ν = 0, Kc = 6** (un po' sopra il minimo per avere margine).

### Passo 2 – disturbi sinusoidali
* **(S4) dp**: `|e| = ap·|S(jωp)| ≤ 5·10⁻⁴` ⇒ `|S(jω)| ≤ 5·10⁻⁴/2·10⁻² = 0.025` ⇒ **M_S^LF = −32 dB per ω ≤ 0.02**,
  cioè `|L(jω)| ≳ +32 dB` per ω ≤ 0.02 (zona proibita in basso a sinistra sul Bode).
* **(S5) ds**: `|e| = as·|T(jωs)|/Gs ≤ 5·10⁻⁴` ⇒ `|T| ≤ 0.005` ⇒ **M_T^HF = −46 dB per ω ≥ 40**,
  cioè `|L(jω)| ≲ −46 dB` per ω ≥ 40.
* Il foglio traduce questi vincoli in ωc ≥ 0.25 e ωc ≤ 1.4: è una regola "a occhio" che assume una pendenza media di L di circa −30 dB/dec tra ωp (o ωs) e ωc. Utile per orientarsi; poi si controlla sul Bode vero.

### Passo 3 – specifiche dinamiche
ŝ ≤ 10% ⇒ ζ = 0.59 ⇒ Tp = 0.41 dB, Sp = 2.68 dB, PM ≈ 58°.
tr ≤ 3 s ⇒ ωc ≥ 0.66; ts ≤ 12 s ⇒ ωc ≥ 0.31.
**Finestra per ωc: circa 0.66 … 1.4 rad/s.** Scelgo **ωc\* = 1.2** (verso l'alto: risposta più rapida, il tail della rete attenuatrice si esaurisce prima → ts più piccolo).

### Passo 4 – progetto
Anello di partenza `L₀ = 6·0.095·25/(s(s+0.8)(s+2.5)) = 14.25/(s(s+0.8)(s+2.5))`.
Letto a ω = 1.2: **|L₀| = +9.45 dB, ∠L₀ = −172°**.

Cosa manca?
* **fase**: per PM ≈ 60° (+5° di scorta per la rete attenuatrice) voglio ∠L = −115° ⇒ servono **φ = 57°** di anticipo.
* **modulo**: devo portarlo a 0 dB.

1. **Rete anticipatrice** con massimo di fase proprio a ωc\*:
   `md = (1+sin φ)/(1−sin φ) = 11.4`, `τd = √md / ωc* = 2.81 s`
   ⇒ `Rd = (1+2.81 s)/(1+0.247 s)`. Aggiunge +57° e **+10.6 dB** a 1.2 rad/s.
2. Ora |L| a 1.2 vale 9.45 + 10.6 ≈ **20 dB** ⇒ **rete attenuatrice** con `mi = 10^(20/20) = 10`,
   zero una decade sotto ωc\*: `τi/mi = 1/0.12` ⇒ `τi = 83.4 s`
   ⇒ `Ri = (1+8.34 s)/(1+83.4 s)`. Perde ~5° di fase a ωc (per questo avevo chiesto 5° in più).

   *Perché non riduco Kc invece della rete attenuatrice?* Perché Kc ≥ 5.614 è obbligatorio (errore a rampa):
   la rete attenuatrice abbassa il modulo **solo** a frequenze medio-alte, lasciando intatto il guadagno a bassa frequenza.

**Controllore finale**
```
Gc(s) = 6 · (1+2.81 s)/(1+0.247 s) · (1+8.34 s)/(1+83.4 s) ,      Gf = 1
```

### Passo 5 – verifica (valori calcolati)
| spec | ottenuto | limite | |
|---|---|---|---|
| ωc / PM / GM | 1.21 rad/s / 59.7° / 14.1 dB | | |
| \|e_r\| (rampa) | 0.140 | 0.15 | ✅ |
| \|e_da\| | 9.6·10⁻³ | 1.5·10⁻² | ✅ |
| \|e_dp\| | 1.1·10⁻⁴ | 5·10⁻⁴ | ✅ |
| \|e_ds\| | 2.5·10⁻⁵ | 5·10⁻⁴ | ✅ |
| ŝ | 8.5 % | 10 % | ✅ |
| tr (0→100%) | 1.67 s | 3 s | ✅ |
| ts,5% | 10.7 s | 12 s | ✅ |

**Cosa ho imparato iterando** (prova anche tu a cambiare `wcs` in `P1.m`):
* con ωc\* = 0.8–1.0 e zero della rete attenuatrice a ωc/10 tutto torna **tranne ts** (14–15 s): la coppia polo-zero lenta della rete attenuatrice crea un "codino" lento nella risposta al gradino;
* alzare ωc\* (1.2) spinge anche la rete attenuatrice più in alto ⇒ codino più rapido ⇒ ts = 10.7 s;
* avvicinare lo zero della rete attenuatrice (ωc/4) accorcia il codino ma ruba fase ⇒ sale ŝ.

---
## Problema 2

`Gp = 40/(s²+3s+4.5)` (tipo 0, poli complessi −1.5 ± j1.5, guadagno statico 40/4.5 = 8.89), **Ga = −0.09 < 0 ⇒ Kc < 0**. Gs = 1, Kd = 1 ⇒ Gf = 1.

**Passo 1**
* Rampa con |e_r| ≤ 0.35 finito ⇒ serve anello di tipo 1 ⇒ **ν = 1**. `Kv = |Kc|·0.09·8.89 = 0.8|Kc|` ⇒ `1/(0.8|Kc|) ≤ 0.35` ⇒ |Kc| ≥ 3.57.
* da costante: con ν = 1 l'integratore è **prima** del punto di ingresso di da ⇒ e_da = 0 (nessun vincolo).
* dp rampa (Dp0 = 3·10⁻³): `e = Dp0/Kv ≤ 10⁻³` ⇒ **|Kc| ≥ 3.75** (vincolo più stringente).
* Scelta: **Kc = −4, ν = 1**.

**Passo 2** ds: `|T(jω)| ≤ 2·10⁻⁴/10⁻² = 0.02` ⇒ **M_T^HF = −34 dB per ω ≥ 50**.

**Passo 3** ζ = 0.63, PM ≈ 60°, ωc ≥ 0.81 (tr).

**Passo 4** A ωc\* = 2.2: |L₀| = −0.1 dB, ∠L₀ = −183° ⇒ φ = 68° (per PM obiettivo 65°).
Troppa fase per una rete sola (servirebbe md ≈ 26) ⇒ **due reti uguali** da 34°: md = 3.53, τd = 0.854 s.
Dopo le reti il modulo è +10.9 dB ⇒ rete attenuatrice mi = 3.5 con zero a ωc/7: τi = 11.13 s.
```
Gc(s) = −4/s · [(1+0.854 s)/(1+0.242 s)]² · (1+3.18 s)/(1+11.13 s)
```
**Verifica**: ωc = 2.22, PM = 58.5°, e_r = 0.31, e_da = 0, e_dp = 9.4·10⁻⁴, e_ds = 4·10⁻⁶, ŝ = 6.4 %, tr = 1.04 s, ts = 7.1 s ✅

---

## Problema 3

`Gp = 100/(s²+5.5s+4.5) = 100/((s+1)(s+4.5))` (tipo 0, guadagno 22.2), Ga = 0.014 > 0 ⇒ Kc > 0. Gf = 1.

**Passo 1**
* Rampa ⇒ **ν = 1**, `Kv = Kc·0.014·22.2 = 0.311 Kc ≤`… ⇒ `1/(0.311Kc) ≤ 0.15` ⇒ **Kc ≥ 21.43**.
* da costante ⇒ e_da = 0 grazie a ν = 1.
* Scelta **Kc = 22, ν = 1**.

**Passo 2**
* dp: `|S| ≤ 2·10⁻³/0.16 = 0.0125` ⇒ **−38 dB per ω ≤ 0.03**
* ds: `|T| ≤ 8·10⁻⁴/0.2 = 0.004` ⇒ **−48 dB per ω ≥ 60**

**Passo 3** ζ = 0.56, PM ≈ 56°, ωc ≥ 0.97 (tr) — e dal vincolo su ds ωc ≲ 1.9.

**Passo 4** A ωc\* = 1.8: |L₀| = +4.7 dB, ∠L₀ = −172.7° ⇒ φ = 62.7° (PM obiettivo 70°) ⇒ una rete md = 17, τd = 2.29 s.
Modulo dopo la rete +17 dB ⇒ mi = 7.07, zero a ωc/5 ⇒ τi = 19.6 s.
```
Gc(s) = 22/s · (1+2.29 s)/(1+0.135 s) · (1+2.78 s)/(1+19.6 s)
```
**Verifica**: ωc = 1.83, PM = 59.7°, e_r = 0.146, e_da = 0, e_dp = 8.1·10⁻⁴, e_ds = 6.8·10⁻⁵, ŝ = 9.9 %, tr = 1.06 s, ts = 5.9 s ✅

---

## Problema 4

`Gp = −30/(s(s+1)(s+2))` (tipo 1, guadagno di velocità −15) ⇒ Ga·Gp < 0 ⇒ **Kc < 0**. Gf = 1.

**Passo 1** (ν = 0 basta: l'impianto ha già l'integratore)
* rampa: `Kv = |Kc|·0.006·15 = 0.09|Kc|` ⇒ `1/(0.09|Kc|) ≤ 0.25` ⇒ |Kc| ≥ 44.4
* da: `Da0/(|Kc|·Ga) ≤ 10⁻²` ⇒ |Kc| ≥ 41.6
* dp rampa: `Dp0/Kv ≤ 1.5·10⁻³` ⇒ **|Kc| ≥ 62.96**
* Scelta **Kc = −65, ν = 0**.

**Passo 2** ds: `|T| ≤ 5·10⁻⁴/0.05 = 0.01` ⇒ **−40 dB per ω ≥ 40**.

**Passo 3** ζ = 0.52, PM ≈ 53°, ωc ≥ 0.55.

**Passo 4** A ωc\* = 1.5: |L₀| = +4.8 dB, ∠L₀ = −183° ⇒ φ = 73° (PM obiettivo 70°) ⇒ **tre reti** da 24.4°: md = 2.41, τd = 1.034 s.
Modulo dopo +16.2 dB ⇒ mi = 6.46, zero a ωc/5 ⇒ τi = 21.5 s.
```
Gc(s) = −65 · [(1+1.034 s)/(1+0.430 s)]³ · (1+3.33 s)/(1+21.5 s)
```
**Verifica**: ωc = 1.53, PM = 59.5°, e_r = 0.171, e_da = 6.4·10⁻³, e_dp = 1.45·10⁻³ (limite 1.5·10⁻³, giusto giusto: ecco perché Kc non può scendere), e_ds = 2·10⁻⁵, ŝ = 13.4 %, tr = 1.26 s, ts = 7.9 s ✅

---
## Problemi 5–8: cosa cambia

Sono "gemelli" di P1–P4 (stesso impianto o quasi), ma con **Gs ≠ 1 e Kd ≠ 1** e disturbi più "cattivi".

**1) Gf non è più 1.** `Gf = 1/(Kd·Gs)`:

| P | Gs | Kd | Gf | `Ga/Kd` (quello che conta in L) |
|---|---|---|---|---|
| 5 | 2 | 4 | 1/8 | 0.38/4 = 0.095 (come P1) |
| 6 | 3 | 3 | 1/9 | −0.27/3 = −0.09 (come P2) |
| 7 | 0.5 | 8 | 1/4 | 0.112/8 = 0.014 (come P3) |
| 8 | 10 | 10 | 1/100 | 0.06/10 = 0.006 (come P4) |

Quindi `L = Gc·Ga·Gp/Kd` è identica a quella del problema "gemello": il testo è costruito apposta!

**2) Nei vincoli su ds compare Gs**: `|e_ds| = as·|T(jωs)|/Gs` ⇒ `|T| ≤ e_max·Gs/as`.

**3) Disturbi a rampa/parabola ⇒ ν = 1 obbligatorio**, e quindi anello di **tipo 2** (integratore di Gc + integratore di Gp).

### Passo 1–2 per ciascuno

* **P5**: da = Da0·t (rampa) entra **prima** dell'integratore dell'impianto ⇒ con ν = 0 l'errore diverge ⇒ **ν = 1**.
  `|e_da| = Da0·Kd/(Kc·Ga) = 0.0579/Kc < 5.8` ⇒ Kc > 0.01 (praticamente libero). Rampa di riferimento: e_r = 0 (tipo 2).
  dp: `|S| ≤ 3.6·10⁻⁴/0.02 = 0.018` (−35 dB, ω ≤ 0.02). ds: `|T| ≤ 1.25·10⁻⁴·2/0.1 = 2.5·10⁻³` (−52 dB, ω ≥ 40).
* **P6**: dp = Dp0·t² (parabola) ⇒ serve tipo 2 ⇒ **ν = 1**; `e = 2Dp0/Ka`, `Ka = lim s²L = 0.8|Kc|` ⇒ |Kc| > 0.02.
  da costante ⇒ e_da = 0. ds: `|T| ≤ 3.3·10⁻⁵·3/10⁻² = 9.9·10⁻³` (−40 dB, ω ≥ 50). Kc < 0 (Ga < 0).
* **P7**: da rampa ⇒ **ν = 1**, `Da0·Kd/(Kc·Ga) = 0.107/Kc < 2.14` ⇒ Kc > 0.05.
  dp: `|S| ≤ 5.1·10⁻³/0.16 = 0.032` (−30 dB, ω ≤ 0.03). ds: `|T| ≤ 1.6·10⁻³·0.5/0.2 = 4·10⁻³` (−48 dB, ω ≥ 60).
* **P8**: dp parabola ⇒ **ν = 1**, `Ka = 0.09|Kc|`, `2·8.5·10⁻³/(0.09|Kc|) < 0.94` ⇒ |Kc| > 0.2. Kc < 0 (Gp < 0).
  ds: `|T| ≤ 1.6·10⁻⁵·10/0.05 = 3.2·10⁻³` (−50 dB, ω ≥ 40).

**Novità importante**: qui |Kc| ha un minimo minuscolo ⇒ **Kc è un grado di libertà**: invece della rete attenuatrice si sceglie Kc in modo che |L(jωc\*)| = 1.

### Passo 4 – perché qui il progetto "classico" non basta (ed è la parte istruttiva)

Con tipo 2 la fase di L parte da **−180°** a bassa frequenza e i poli dell'impianto la abbassano ancora: a ω ≈ 1 in P5 si è a −253°. Servono ~130° di anticipo ⇒ 3 reti.

Primo tentativo (P5, "ricetta" di P1): 3 reti uguali da 46° centrate su ωc\* = 1, Kc ricavato dal modulo (Kc ≈ 0.095).
Margine di fase 65°, tutto bene sul Bode… ma in simulazione **ŝ = 15 % e ts = 14 s** ❌.
Guardando i poli in anello chiuso si trova una **coppia complessa lenta (≈ −0.23 ± j0.23)**: tra ω ≈ 0.1 e 0.5 la fase di L resta vicina a −180° con |L| > 1, e il sistema chiuso ha un modo lento poco smorzato. Il PM "vede" solo cosa succede a ωc, non questo!

**Soluzione**: spostare una rete anticipatrice **molto in basso** (zero a ~0.1, md ≈ 20) per sollevare la fase già a basse frequenze, e usare le altre due con zero vicino ai poli dell'impianto (≈ 1 rad/s), che quasi li compensano. Così la fase sta ben sopra −180° su tutta la banda sotto ωc.

Con la notazione `Rd(z,m) = (1+s/z)/(1+s/(m·z))` (zero in −z, polo in −m·z):

| P | Gc(s) | Gf |
|---|---|---|
| 5 | `0.1/s · Rd(0.8,18)² · Rd(0.1,20)` | 1/8 |
| 6 | `−0.073/s · Rd(0.9,18)² · Rd(0.065,18)` | 1/9 |
| 7 | `0.67/s · Rd(0.9,18)² · Rd(0.15,20)` | 1/4 |
| 8 | `−3.76/s · Rd(1,19)² · Rd(0.23,20)` | 1/100 |

(Questi valori li ho trovati iterando numericamente su posizione degli zeri, md e Kc, e poi arrotondati.
Quando li rifai tu: parti da questa struttura e ritocca Kc per spostare ωc.)

### Passo 5 – verifica

| P | ωc | PM | e_r | e_da | e_dp | e_ds | ŝ | tr | ts,5% |
|---|---|---|---|---|---|---|---|---|---|
| 5 | 1.74 | 62° | 0 | 0.58 (<5.8) | 6.6·10⁻⁵ (<3.6·10⁻⁴) | 2.7·10⁻⁵ (<1.25·10⁻⁴) | 6.2 % | 1.16 s | 1.6 s |
| 6 | 1.98 | 61° | 0 | 0 | 0.103 (<0.375) | 7·10⁻⁷ (<3.3·10⁻⁵) | 4.3 % | 1.22 s | 3.2 s |
| 7 | 3.03 | 62° | 0 | 0.16 (<2.14) | 6.8·10⁻⁴ (<5.1·10⁻³) | 1.7·10⁻⁴ (<1.6·10⁻³) | 4.9 % | 0.72 s | 1.9 s |
| 8 | 2.14 | 64° | 0 | 0 | 0.050 (<0.94) | 7.7·10⁻⁶ (<1.6·10⁻⁵) | 7.0 % | 0.92 s | 6.4 s |

Tutte le specifiche rispettate ✅ (e_r = 0 perché l'anello è di tipo 2.)

---

## Come usare gli script MATLAB
1. Metti tutti i file nella stessa cartella ed esegui `P1.m` … `P8.m`.
2. Ogni script stampa |L₀| e fase a ωc\*, i parametri delle reti, poi `lab11_common` stampa ωc, PM, GM, gli errori a regime con i limiti accanto, ŝ / tr / ts e apre Bode, Nichols (con `ngrid`: controlla le curve Tp e Sp) e risposta al gradino.
3. **Esercizio consigliato**: in `P1.m` cambia `wcs` (0.8, 1.0, 1.2) e il "/10" della rete attenuatrice; in `P5.m` sostituisci `Rd(0.1,20)` con una terza `Rd(0.8,18)` e osserva cosa succede: ωc crolla a 0.38 rad/s, PM 38°, ŝ ≈ 41 %, ts ≈ 22 s (risposta lenta e oscillante).

> Nota: i tempi sono calcolati con tr = tempo per raggiungere il 100 % e ts con banda ±5 %. Se il tuo docente usa tr 10–90 %, i valori sono ancora più comodi.
