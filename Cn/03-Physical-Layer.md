# Part 3: Physical Layer (Placement-Level)

> Computer Networks for Placements | Hinglish notes | Part 3 of 18
> Is part mein: Signals (analog/digital), encoding basics, multiplexing (FDM/TDM/WDM), switching (circuit/packet/message), transmission impairments, Nyquist aur Shannon capacity, aur delay numericals (transmission, propagation, BDP).

> **Placement ke hisaab se priority:** Numericals (Nyquist, Shannon, delays) aur theory (circuit vs packet switching, multiplexing, impairments) yahan se sabse zyada poochhe jaate hain. Encoding (line coding) sirf concept level pe, kyunki ye rarely deep puchha jaata hai.

---

## 1. Physical Layer ka role (quick recap)

### 1.1 Ye kya hai?
Physical Layer (OSI Layer 1) ka kaam hai **raw bits (0 aur 1)** ko **signals** (electrical, light, ya radio) mein badal kar **medium** (cable ya hawa) ke through bhejna, aur receiver pe signals ko wapas bits mein badalna. Ye na address dekhta hai, na errors, sirf **bits ko ek point se dusre point tak pahunchata hai.**

### 1.2 Analogy
Ye us **sadak aur gaadi ke engine** jaisa hai: sadak kaisi hai (cable), gaadi kitni speed se chalegi (bit rate), signal kaise denge (headlight/horn = voltage/light), par gaadi mein kaun baitha hai ya kahan jaana hai, isse Physical layer ko matlab nahi.

### 1.3 Ye layer kya decide karti hai?
- Cable/connector ka type, pin layout, voltage/light levels
- **Bit rate** (kitne bits per second)
- Bit **synchronization** (sender aur receiver ki clock match)
- **Line configuration** (point-to-point ya multipoint), **topology**, **transmission mode** (simplex/half/full duplex), jo Part 1 mein dekhe the

---

## 2. Signals: Analog vs Digital

### 2.1 Data vs Signal
- **Data** = jo information hai (text, voice, video).
- **Signal** = us data ka **electromagnetic (ya optical) roop** jo wire/air mein travel karta hai.

### 2.2 Analog vs Digital Signal

```
ANALOG (continuous, sine wave)         DIGITAL (discrete, 0 aur 1)

   /\      /\                          ___     ___
  /  \    /  \                        |   |   |   |
 /    \  /    \                    ___|   |___|   |___
       \/      \/                      1    0   1   0
```

| Point | Analog | Digital |
|---|---|---|
| Nature | **Continuous** values | **Discrete** values (0 aur 1) |
| Example | Voice, FM radio, purani TV | Computer data, Ethernet |
| Noise ka asar | Noise **signal mein mil jaata hai**, alag karna mushkil | Noise se zyada **immune** (threshold se 0/1 pehchan lete hain) |
| Regeneration | Sirf **amplify** (noise bhi amplify hota hai) | **Regenerate** (saaf signal dobara banta hai) |
| Bandwidth | Kam | Zyada |
| Accuracy / Error | Kam accurate | Zyada accurate, error detect ho sakta hai |

### 2.3 Sine wave ke 3 parameters (yaad rakho)
- **Amplitude:** signal ki height (peak value) = strength/power.
- **Frequency (f):** ek second mein kitne cycles, **Hz** mein. **Period T = 1/f.**
- **Phase:** wave ka starting position (shift), degrees/radians mein.

### 2.4 Bandwidth (Hz mein) vs Bit Rate
- **Bandwidth (analog sense):** Signal ya channel ke **highest aur lowest frequency ka farak**: `B = f_max - f_min`, Hz mein. Jaise telephone voice channel ~ 4 kHz.
- **Bit rate:** Ek second mein kitne **bits** (bps).
- **Baud rate (signal rate):** Ek second mein kitne **signal elements** (symbols).
- **Relation:** `Bit rate = Baud rate x (bits per signal element)`
  - Agar har signal element mein sirf 1 bit hai, to **bit rate = baud rate**. Agar 16 levels hain, to ek symbol 4 bits ($\log_2 16$) leta hai.

---

## 3. Encoding Basics (concept level)

Data ko signal mein badalne ke 4 combos hain, par placement ke liye bas ye do bade ideas aur inke naam yaad rakhna kaafi hai.

### 3.1 Digital data -> Digital signal (Line Coding)

```
Bits:        1    0    1    1    0

NRZ-L:    ___       ___  ___
         |   |_____|   |     |_____        (1 = high, 0 = low; convention book ke hisaab se badal sakti hai)

Manchester: har bit ke BEECH mein transition (clock bhi saath mein aa jaata hai)
```

| Scheme | Idea | Faayda | Nuksan |
|---|---|---|---|
| **Unipolar** | Sirf ek polarity (0 = no voltage, 1 = +V) | Simple | DC component, sync problem |
| **NRZ-L** | 1 = ek level, 0 = doosra level | Simple | **Long 0s ya 1s ki run mein transitions nahi**, sync loss, DC component |
| **NRZ-I** | 1 = level change, 0 = no change | Long 1s theek, par long 0s problem | Long 0s pe sync loss |
| **RZ** | Bit ke beech mein signal zero pe wapas aata hai | Sync better | Bandwidth zyada |
| **Manchester** | **Har bit ke beech mein transition**; transition ki direction bit decide karti hai | **Self-clocking**, sync problem nahi, no DC | **Bandwidth double** chahiye |
| **Differential Manchester** | Mid-bit transition hamesha; bit ke **start** pe transition = 0, no transition = 1 (zyada textbooks mein) | Self-clocking, noise ke against better | Complex |

- **Real use:** Classic **10 Mbps Ethernet = Manchester**. **Token Ring = Differential Manchester**. Modern fast Ethernet/Gigabit Ethernet alag, efficient encodings use karte hain (jaise 4B/5B, 8B/10B, PAM-5 etc., sirf naam yaad rakho).
- **Manchester ki convention:** Kaun si transition 0 aur kaun si 1 hai, books mein **alag hota hai** (IEEE 802.3 aur G.E. Thomas opposite hain). Question mein jo convention di ho wahi lo.
- **Problem jo encoding solve karti hai:** (1) **Synchronization** (sender-receiver clock match), (2) **DC component** hatana, (3) **Error detection** kuch hadd tak.

### 3.2 Digital data -> Analog signal (Modulation, jaise modem mein)
Digital bits ko analog **carrier wave** pe "chadhana":

| Technique | Kya badalta hai | Note |
|---|---|---|
| **ASK** | Amplitude | Noise se asani se affect |
| **FSK** | Frequency | ASK se better noise immunity |
| **PSK** | Phase | Efficient, widely used (BPSK, QPSK) |
| **QAM** | Amplitude + Phase dono | **Zyada bits per symbol** (16-QAM = 4 bits/symbol). Cable modem, Wi-Fi, 4G/5G mein use |

### 3.3 Analog data -> Digital signal (PCM, jaise voice digitization)
**Pulse Code Modulation (PCM)** ke 3 steps: **Sampling -> Quantization -> Encoding.**
- **Nyquist sampling theorem:** Signal ko wapas sahi banane ke liye **sampling rate >= 2 x highest frequency (f_max)**.
- Telephone voice (~4 kHz) -> **8000 samples/sec**, har sample **8 bits** -> **64 kbps** (ye DS0 channel hai).

### 3.4 Analog -> Analog
AM, FM, PM (radio). Yahan sirf naam jaan lo.

---

## 4. Multiplexing

### 4.1 Ye kya hai?
**Multiplexing** = **ek hi link/medium pe multiple signals ko ek saath bhejna** taaki link ki capacity waste na ho. Sender pe **MUX** (multiplexer) signals ko jodta hai, receiver pe **DEMUX** (demultiplexer) alag karta hai.

```
 Input 1 ---\                              /--- Output 1
 Input 2 ----\                            /---- Output 2
 Input 3 -----> [ MUX ]=====link=====[ DEMUX ]-> Output 3
 Input 4 ----/                            \---- Output 4
```

### 4.2 Analogy
Ek **highway pe 4 alag-alag lanes** (FDM), ya ek hi lane pe **traffic signal ke hisaab se baari-baari se gaadiyan** (TDM), ya ek hi road pe **alag-alag colour ki gaadiyan** jinhe filter kar sakte hain (WDM).

### 4.3 Kyun zaroori hai?
Alag-alag link bichhana mehenga hai. Ek high-capacity link ko share kar liya to cost kam hoti hai.

### 4.4 Types

#### (a) FDM: Frequency Division Multiplexing
- **Analog** technique. Total bandwidth ko **alag frequency bands** mein baant dete hain, har channel ko ek band milta hai, **sab simultaneously** chalte hain.
- Channels ke beech **guard bands** (khaali frequency gap) rakhte hain taaki interference na ho.
- **Examples:** Radio/TV broadcasting, cable TV, purane telephone trunks.

```
Frequency ->
| Ch1 |g| Ch2 |g| Ch3 |g| Ch4 |        g = guard band
(sab same time pe, alag frequencies pe)
```

#### (b) TDM: Time Division Multiplexing
- **Digital** technique. Link ka **time** chhote **time slots** mein baanta jaata hai, har channel ko baari-baari se slot milta hai. **Ek time pe ek hi channel poora bandwidth use karta hai.**
- **Synchronous TDM:** Har input ko **fixed slot** milta hai, chahe uske paas data ho ya nahi. Idle slot **waste** hota hai. Simple, par inefficient.
- **Statistical (Asynchronous) TDM:** Slot sirf unhe diya jaata hai jinke paas **data hai**. Efficient, par har slot ke saath **address/identifier** bhejna padta hai (overhead).
- **Example:** T1 line, digital telephone network (PCM), SONET.

```
Time ->
| A1 B1 C1 D1 | A2 B2 C2 D2 | A3 B3 C3 D3 | ...
  <-- frame -->
```

#### (c) WDM: Wavelength Division Multiplexing
- **Optical fiber** ke liye. **FDM ka hi optical version**: alag-alag **wavelength (colour) ki light** ek hi fiber mein ek saath bheji jaati hai (prism jaisa concept).
- **DWDM** (Dense WDM): bahut saare wavelengths, fiber ki capacity bahut badh jaati hai.
- **Use:** Long-haul fiber backbones, undersea cables.

> **Note:** **CDM/CDMA** (Code Division) bhi ek multiplexing/multiple access idea hai (2G/3G), par placement mein bas naam kaafi hai.

### 4.5 FDM vs TDM vs WDM

| Point | FDM | TDM | WDM |
|---|---|---|---|
| Signal type | Analog | Digital (mostly) | Optical |
| Kaise baantta hai | Frequency | Time | Wavelength (light colour) |
| Simultaneous? | Haan (alag frequencies par) | Nahi, baari-baari | Haan |
| Guard needed | Guard **band** | Guard **time** (sync bits) | Wavelength spacing |
| Example | Radio, cable TV | T1, SONET, PCM | Fiber backbone |

---

## 5. Switching Techniques

### 5.1 Ye kya hai?
Bade network mein har device ko har dusre se direct jodna possible nahi (mesh bahut mehenga hai). **Switching** = beech ke nodes (switches/routers) ke through **source se destination tak data pahunchane ka tareeka.**

```
Switching
 |-- Circuit Switching
 |-- Packet Switching
 |      |-- Datagram (connectionless)
 |      |-- Virtual Circuit (connection-oriented)
 |-- Message Switching
```

### 5.2 Circuit Switching
- Data bhejne se pehle **source se destination tak ek dedicated physical path (circuit) establish** hota hai, jisme **bandwidth reserved** rehta hai.
- **3 phases:** (1) **Circuit setup**, (2) **Data transfer**, (3) **Circuit teardown (release).**
- **Analogy:** **Phone call.** Number lagaya, line connect hui, poori call tak line aapke liye reserved, call kaati to free.
- **Example:** Traditional telephone network (PSTN).

| Pros | Cons |
|---|---|
| Constant delay, **no congestion** ek baar circuit ban jaye | **Setup time** lagta hai |
| Data order mein, header kam | **Bandwidth waste** (chup rehne par bhi reserved) |
| Real-time voice ke liye achha | Naye users ko block (busy signal) |

### 5.3 Packet Switching
- Message ko chhote **packets** mein todte hain. Har packet mein header (source, destination, etc.) hota hai. Packets **store-and-forward** tareeke se switches/routers ke through jaate hain. Link ka **share** hota hai (**statistical multiplexing**).
- **Analogy:** Ek bada saaman **kai chhote courier parcels** mein bhejna. Har parcel alag raaste se jaa sakta hai aur destination pe jodte hain.
- **Example:** **Internet.**

**Do tarike:**

| | Datagram (Connectionless) | Virtual Circuit (Connection-oriented) |
|---|---|---|
| Setup | **Nahi** | **Haan** (path pehle bante hain) |
| Routing | **Har packet independently** route hota hai | Ek baar path decide, **sab packets usi path pe** |
| Header | Poora destination address | **VC identifier** (chhota) |
| Order | **Out-of-order** aa sakte hain | **In-order** |
| Failure | Alternate raasta le sakta hai | Path toote to circuit dobara setup |
| Example | **IP (Internet)** | ATM, Frame Relay, X.25, MPLS-jaisi cheezein |

| Pros | Cons |
|---|---|
| Bandwidth ka **efficient use** | **Variable delay (jitter)**, queuing |
| Setup time nahi (datagram) | Packet **loss/congestion** ho sakta hai |
| Robust (alternate paths) | Header overhead, reordering/reassembly chahiye |

### 5.4 Message Switching
- **Poora message ek unit** ki tarah (bina todke) **store-and-forward** hota hai. Har intermediate node poora message receive karke store karta hai, phir aage bhejta hai.
- **Analogy:** Purane zamane ka **telegram/postal system** (poora letter ek station se dusre station).
- **Cons:** Bahut **high delay**, nodes pe **bahut storage** chahiye, ek bada message link block kar sakta hai. Isliye aaj kal rarely use. (Email relay ki store-and-forward nature isse milti-julti hai.)

### 5.5 Comparison Table (bahut puchha jaata hai)

| Point | Circuit | Packet | Message |
|---|---|---|---|
| Path | **Dedicated, pehle se set** | Dynamic / (VC mein pre-set) | Dynamic |
| Setup phase | Haan | Datagram: nahi, VC: haan | Nahi |
| Resource reservation | **Haan** | Nahi (VC mein partial) | Nahi |
| Data unit | Continuous stream | **Chhote packets** | **Poora message** |
| Store-and-forward | Nahi | Haan | Haan |
| Bandwidth utilization | Kam | **Zyada** | Medium |
| Delay | Setup ke baad constant | Variable | **Zyada** |
| Congestion | Setup time pe | Data time pe | Storage/delay |
| Best for | Voice call | Data (Internet) | Non-real-time (purana) |

### 5.6 Delay calculation (Store-and-Forward)

**Packet switching mein total time (propagation delay ignore karke):**

```
Message size = M bits, Packet size = P bits, Link rate = R bps
Hops (links) = k,  Packets n = M / P

Time for one packet to cross one link = P / R
Total time (pipelined) = (k + n - 1) x (P / R)
Total time (without splitting, whole message) = k x (M / R)
```

- Pehla packet k links paar karne mein k x (P/R) time leta hai. Baaki (n-1) packets har ek ke baad **P/R** ke gap se aate hain (pipeline). Isliye splitting se time kam hota hai.

---

## 6. Transmission Impairments

### 6.1 Ye kya hai?
Signal jab medium se guzarta hai to **perfect nahi rehta.** Receiver pe jo signal milta hai wo sender ke signal se thoda alag hota hai. Isko **transmission impairment** kehte hain. Digital signal mein isse **bit errors**, analog mein quality kharab.

### 6.2 Analogy
Door se aati **awaaz**: distance ke saath dheemi ho jaati hai (attenuation), echo/bigad jaati hai (distortion), aur beech mein shor (noise).

### 6.3 Teen main types

#### (1) Attenuation
- Signal ki **strength (energy) distance ke saath kam** hoti hai (medium mein heat ke roop mein energy loss).
- **Fix:** **Amplifier** (analog) ya **Repeater** (digital) lagana.
- **Measure:** **Decibel (dB).**
  ```
  dB = 10 x log10 (P2 / P1)       (P2 = output power, P1 = input power)
  ```
  - Negative dB = **loss** (attenuation), positive dB = **gain** (amplification).
  - Quick yaad: **3 dB = power half ya double**, **10 dB = 10x**, **20 dB = 100x**, **30 dB = 1000x**.

#### (2) Distortion
- Signal ka **shape badal jaata hai**, kyunki alag-alag **frequency components alag speed** se travel karte hain aur alag time pe pahunchte hain (**delay distortion**). Composite signals (kai frequencies wale) mein hota hai.

#### (3) Noise
Signal ke saath **extra, unwanted energy** mil jaati hai.

| Noise type | Kya hai |
|---|---|
| **Thermal noise** | Conductor mein electrons ki random motion se (hamesha rehta hai) |
| **Induced noise** | Motors, appliances, electrical devices se (antenna ki tarah wire pickup karti hai) |
| **Crosstalk** | **Paas wali wire ka signal** is wire mein leak (twisted pair mein twisting se kam hota hai) |
| **Impulse noise** | **Achanak spike** (bijli girna, power surge), thodi der ka par badi energy |
| **Intermodulation** | Alag frequencies ke mix hone se nayi frequencies bann jaati hain (shared medium mein) |

### 6.4 SNR (Signal-to-Noise Ratio)
```
SNR = Average Signal Power / Average Noise Power
SNR(dB) = 10 x log10 (SNR)
```
- **High SNR = achha quality signal**, low SNR = noisy.
- Shannon capacity mein SNR **linear ratio** use hota hai, **dB mein nahi** (dB mein diya ho to pehle ratio nikalo: `SNR = 10^(SNR_dB / 10)`).

---

## 7. Data Rate Limits: Nyquist aur Shannon

Ek channel pe **maximum kitni speed (bps)** se data bhej sakte hain? Do formulas, aur dono ka fark samajhna **bahut zaroori** hai.

### 7.1 Nyquist Bit Rate (**Noiseless** channel)
```
Max Bit Rate = 2 x B x log2(L)       bps

B = channel bandwidth (Hz)
L = number of signal levels
```
- Bina noise ke ideal channel. Isme **zyada levels (L) badhane** se rate badhta hai.
- Binary signal (L = 2): `C = 2B`.
- Practically levels badhane se receiver ko level pehchanna mushkil, isliye noise ke saath **Nyquist limit achieve nahi** hoti.

### 7.2 Shannon Capacity (**Noisy** channel)
```
Capacity C = B x log2(1 + SNR)       bps

B   = bandwidth (Hz)
SNR = signal-to-noise ratio (LINEAR, dB nahi)
```
- Noise ke saath **theoretical maximum** data rate. **Levels ka koi role nahi** is formula mein (SNR decide karta hai).
- **Bandwidth ya SNR badhao to capacity badhegi.**

### 7.3 Dono ek saath diye hon to?
Channel pe dono limits lagti hain. **Dono nikaalo, jo chhota ho wahi answer** (practical max). Shannon se "upper bound" milta hai, aur Nyquist se jo levels diye hain unke hisaab se.
Aur agar numerical mein Shannon se rate nikal kar **levels** nikaalne ko kaha jaaye, to pehle Shannon se C nikaalo, phir Nyquist formula se L (isko "Shannon pehle, phir Nyquist se levels" kehte hain).

### 7.4 Nyquist vs Shannon

| Point | Nyquist | Shannon |
|---|---|---|
| Channel | **Noiseless (ideal)** | **Noisy (real)** |
| Formula | `2 B log2 L` | `B log2 (1 + SNR)` |
| Depends on | Bandwidth, **signal levels** | Bandwidth, **SNR** |
| Gives | Max rate for given levels | **Theoretical upper limit** |
| SNR use | Nahi | **Haan (linear)** |

---

## 8. Delays aur Related Concepts

### 8.1 Ye kya hai?
Ek packet ko source se destination pahunchne mein jo total time lagta hai, wo 4 delays ka sum hota hai (Part 1 mein overview diya tha, ab detail):

```
Total Delay (Latency) = Transmission delay + Propagation delay + Queuing delay + Processing delay
```

### 8.2 Analogy: Toll booth + Highway
Cars ka ek convoy (packet) hai:
- **Transmission delay** = toll booth pe **saari gaadiyaan highway pe chadhane** mein jo time lage (kitni gaadiyaan hain / booth kitni tez chhodta hai).
- **Propagation delay** = highway pe **ek gaadi ko ek chhor se doosre chhor tak** jaane mein jo time lage (distance / speed).
- **Queuing delay** = toll booth pe **line mein khade** rehne ka time.
- **Processing delay** = booth pe **papers check** karne ka time.

### 8.3 Formulas

| Delay | Formula | Depends on |
|---|---|---|
| **Transmission delay (Tt)** | `L / B` (L = packet size in **bits**, B = bandwidth in **bps**) | Packet size, bandwidth |
| **Propagation delay (Tp)** | `d / v` (d = distance in **m**, v = speed in **m/s**) | Distance, medium |
| Queuing delay | Router buffer mein wait; load pe depend (aksar given ya ignore) | Traffic |
| Processing delay | Header check, routing lookup (usually microseconds, aksar ignore) | Router speed |

- **Propagation speed:** Vacuum/air mein ~ **3 x 10^8 m/s**; copper ya fiber mein ~ **2 x 10^8 m/s** (roughly 2/3 of speed of light). Question mein jo diya ho wahi lo.
- **Round Trip Time (RTT)** = packet jaane aur uska reply (ACK) aane ka total time ~ `2 x Tp` (+ transmission delays + queuing).

### 8.4 Bandwidth-Delay Product (BDP)
```
BDP = Bandwidth (bps) x Round-trip time (seconds)   [bits]
```
- Link ki **"pipe" mein ek time pe maximum kitna data "in flight"** ho sakta hai. TCP window size ko BDP ke barabar rakhte hain taaki link poori tarah use ho (Part 7 mein dikhega).
- Kuch books **one-way delay** ke saath BDP define karte hain, kuch **RTT** ke saath. Numerical mein jo diya ho dekho (RTT diya ho to RTT lo).

### 8.5 Transmission vs Propagation delay: common confusion
- **Tt** packet ke **size** aur **link speed** pe depend karta hai, **distance se nahi**.
- **Tp** **distance** aur **medium speed** pe depend karta hai, **packet size se nahi**.
- Isliye 1 byte bhejo ya 1 GB, Tp same hota hai (distance same ho to).

---

## 9. Numericals (Solved)

> **Units ka dhyan rakho:** ms = 10^-3 s, us = 10^-6 s. Kbps = 10^3 bps, Mbps = 10^6 bps. 1 byte = 8 bits. Calculators ke bina log2 ke liye `log2(x) = log10(x) / 0.30103` ya `ln(x) / 0.6931` use karo.

### Numerical 1: Nyquist, binary aur multilevel
**Q.** 3000 Hz noiseless channel pe (a) binary signal, (b) 4-level signal ka max bit rate?

**Solution:**
- (a) L = 2: C = 2 x 3000 x log2(2) = 2 x 3000 x 1 = **6000 bps**
- (b) L = 4: C = 2 x 3000 x log2(4) = 2 x 3000 x 2 = **12000 bps**

### Numerical 2: Nyquist se levels nikaalna
**Q.** 20 kHz noiseless channel pe 200 kbps bhejna hai. Kitne signal levels chahiye?

**Solution:**
- 200000 = 2 x 20000 x log2(L)
- log2(L) = 200000 / 40000 = 5
- L = 2^5 = **32 levels**

### Numerical 3: Shannon capacity (telephone line)
**Q.** B = 3000 Hz, SNR = 35 dB. Max capacity?

**Solution:**
- SNR (linear) = 10^(35/10) = 10^3.5 = 3162.28
- C = 3000 x log2(1 + 3162.28) = 3000 x log2(3163.28)
- log2(3163.28) = 3.5 x log2(10) = 3.5 x 3.3219 = 11.627 (approx.)
- C = 3000 x 11.627 = **~34,882 bps (~34.9 kbps)**

### Numerical 4: dB aur SNR
**Q.** Signal power / Noise power = 1000. SNR dB kitna? Aur agar B = 1 MHz ho to Shannon capacity?

**Solution:**
- SNR(dB) = 10 x log10(1000) = 10 x 3 = **30 dB**
- C = 1 x 10^6 x log2(1 + 1000) = 10^6 x log2(1001)
- log2(1001) = log2(1000) + small = 9.9658 + 0.0014 = 9.9672
- C = **~9.967 Mbps (~9.97 Mbps)**

### Numerical 5: Nyquist aur Shannon dono diye hon (GATE-style)
**Q.** Binary signal 3 kHz channel pe bheja jaata hai, SNR = 20 dB. Maximum achievable data rate?

**Solution:**
- **Nyquist:** C = 2 x 3000 x log2(2) = 6000 bps
- **Shannon:** SNR = 10^(20/10) = 100. C = 3000 x log2(101) = 3000 x 6.658 = ~19,975 bps
- Dono limits lagti hain, **jo chhota hai wahi bottleneck:**
- **Max data rate = 6000 bps (6 kbps)** (kyunki signal binary hai, Nyquist bound tighter hai)

### Numerical 6: Transmission + Propagation delay
**Q.** 1500 bytes ka packet, 10 Mbps link, distance 2500 km, propagation speed 2 x 10^8 m/s. Total delay (queuing/processing ignore karo)?

**Solution:**
- L = 1500 x 8 = 12000 bits
- Tt = 12000 / (10 x 10^6) = 0.0012 s = **1.2 ms**
- Tp = (2500 x 1000 m) / (2 x 10^8) = 2.5 x 10^6 / 2 x 10^8 = 0.0125 s = **12.5 ms**
- Total = 1.2 + 12.5 = **13.7 ms**

### Numerical 7: Bandwidth-Delay Product
**Q.** Link bandwidth 100 Mbps, RTT = 40 ms. BDP kitna hai?

**Solution:**
- BDP = 100 x 10^6 x 40 x 10^-3 = 4 x 10^6 bits
- Bytes mein = 4 x 10^6 / 8 = **500,000 bytes (~500 KB)**
- Matlab link ko poora bhar ke rakhne ke liye ek time pe ~500 KB data "in flight" hona chahiye.

### Numerical 8: Packet switching (store-and-forward) vs bina split
**Q.** 12000-bit message, source se destination tak 3 links (2 routers beech mein), har link 1 Mbps. Propagation delay ignore karo. Total time agar (a) poora message ek saath, (b) 4 packets (har 3000 bits)?

**Solution:**
- (a) Time = k x (M / R) = 3 x (12000 / 10^6) = 3 x 12 ms = **36 ms**
- (b) P = 3000 bits, P/R = 3 ms, n = 4 packets, k = 3
  - Total = (k + n - 1) x (P/R) = (3 + 4 - 1) x 3 ms = 6 x 3 = **18 ms**
- Packetization se time **aadha** ho gaya (pipelining).

### Numerical 9: TDM
**Q.** 4 inputs, har ek 1 Mbps, synchronous TDM, har slot 1 bit ka. Output link ka bit rate, frame duration aur frame rate?

**Solution:**
- Output bit rate = 4 x 1 Mbps = **4 Mbps**
- Har input ka 1 bit = 1 us (1 Mbps pe). Ek frame mein 4 bits (har input se 1) = **1 frame har 1 us ke baad** -> **frame duration = 1 us**, **frame rate = 1,000,000 frames/s**
- Har output bit ka duration = 1 / (4 x 10^6) = **0.25 us**

### Numerical 10: FDM
**Q.** 5 channels, har ek 100 kHz, beech mein 10 kHz ke guard bands. Minimum total bandwidth?

**Solution:**
- 5 channels = 5 x 100 = 500 kHz
- Guard bands = (5 - 1) = 4 x 10 kHz = 40 kHz
- Total = **540 kHz**

### Numerical 11: PCM aur T1
**Q.** (a) Voice ka PCM bit rate (4 kHz bandwidth, 8-bit samples)? (b) T1 line (24 channels) ka total data rate?

**Solution:**
- (a) Sampling rate = 2 x 4000 = 8000 samples/s. Bit rate = 8000 x 8 = **64 kbps**
- (b) Ek frame = 24 channels x 8 bits = 192 bits + **1 framing bit** = **193 bits**. Frames/sec = 8000.
  Rate = 193 x 8000 = **1,544,000 bps = 1.544 Mbps**

### Numerical 12: Baud vs bit rate aur dB
**Q.** (a) 16 signal levels, baud rate 2000 baud. Bit rate? (b) Signal power 10 mW se 5 mW ho gayi. dB?

**Solution:**
- (a) Bits per symbol = log2(16) = 4. Bit rate = 2000 x 4 = **8000 bps**
- (b) dB = 10 x log10(5 / 10) = 10 x log10(0.5) = 10 x (-0.301) = **~-3 dB** (loss)

### Practice Problems (answers neeche)

1. 10 kHz noiseless channel, 8 signal levels: max bit rate?
2. 80 kbps bhejna hai 10 kHz noiseless channel pe. Kitne levels chahiye?
3. B = 2 MHz, SNR = 20 dB: Shannon capacity?
4. 1000-byte packet, 8 Mbps link, distance 3000 km, speed 2 x 10^8 m/s. Tt, Tp aur total?
5. Input power 2 mW, output power 200 mW. Gain dB mein?
6. Link 1 Gbps, RTT 20 ms. BDP in bits aur bytes?
7. 5 TDM sources, har ek 2 Mbps, 1 bit per slot. Output rate aur ek frame ka duration?

**Answers:**
1. C = 2 x 10000 x log2(8) = 2 x 10000 x 3 = **60,000 bps (60 kbps)**
2. 80000 = 2 x 10000 x log2 L -> log2 L = 4 -> L = **16 levels**
3. SNR = 100; C = 2 x 10^6 x log2(101) = 2 x 10^6 x 6.658 = **~13.32 Mbps**
4. L = 8000 bits; Tt = 8000 / (8 x 10^6) = **1 ms**; Tp = 3 x 10^6 / 2 x 10^8 = **15 ms**; Total = **16 ms**
5. dB = 10 x log10(200/2) = 10 x log10(100) = **+20 dB**
6. BDP = 10^9 x 0.02 = **2 x 10^7 bits = 2.5 x 10^6 bytes (2.5 MB)**
7. Output = 5 x 2 = **10 Mbps**; ek input bit = 1 / (2 x 10^6) = 0.5 us, to **frame duration = 0.5 us** (frame rate = 2 x 10^6 frames/s)

---

## 10. Common Mistakes & Confusions

1. **Nyquist aur Shannon ko ulta lagana.** Nyquist = **noiseless**, Shannon = **noisy**. "Levels" diye hon to Nyquist, "SNR" diya ho to Shannon.
2. **Shannon mein SNR dB seedha daal dena.** Pehle **linear ratio** nikalo: `10^(dB/10)`.
3. **Bits aur bytes mix karna** (1 byte = 8 bits). Packet size aksar bytes mein hota hai, bandwidth bits mein.
4. **Units galat.** ms/us/ns ka dhyan, 1 Gbps = 10^9 bps.
5. **Propagation delay ko packet size se jodna.** Tp sirf distance aur medium speed pe depend karta hai.
6. **Bandwidth (Hz) aur bit rate (bps) ko same samajhna.** Dono alag units, alag concepts.
7. **Circuit switching = hamesha wired telephone** sochna. Idea yaad rakho: **dedicated, reserved path**.
8. **Packet switching mein hamesha out-of-order hota hai** sochna. Sirf **datagram** mein possible, virtual circuit mein order maintain hota hai.
9. **Message switching aur packet switching ek hi.** Message mein poora message ek unit, packet mein chhote packets (isliye packet switching faster/pipelined).
10. **Baud rate = bit rate.** Sirf tab jab har signal element 1 bit leta ho.

---

## 11. Interview Corner

### Frequently Asked Questions

| # | Question | Kitna frequently? |
|---|---|---|
| 1 | Circuit switching vs packet switching | **Very frequent** |
| 2 | Transmission delay vs propagation delay (formulas) | **Very frequent** |
| 3 | Multiplexing kya hai? FDM vs TDM vs WDM | **Very frequent** |
| 4 | Bandwidth vs throughput vs latency (recap) | **Very frequent** |
| 5 | Nyquist vs Shannon capacity | Frequent |
| 6 | Analog vs digital signal | Frequent |
| 7 | Attenuation, distortion, noise kya hain? | Frequent |
| 8 | Datagram vs virtual circuit packet switching | Frequent |
| 9 | Synchronous vs statistical TDM | Sometimes |
| 10 | Bandwidth-delay product kya hai aur kyun important? | Sometimes |
| 11 | Baud rate vs bit rate | Sometimes |
| 12 | Manchester encoding kya hai, kyun use hota hai? | Sometimes |

### Model Answers

**Q1. Circuit vs packet switching?**
"Circuit switching mein data bhejne se pehle source aur destination ke beech ek dedicated path banta hai aur resources reserved rehte hain, jaise phone call. Isme delay constant hai par bandwidth waste hoti hai jab line idle ho. Packet switching mein message chhote packets mein tootkar alag-alag ya same path se jaata hai aur link shared hota hai, jaise Internet. Isme bandwidth efficient use hoti hai par delay variable hota hai aur packets lose ya out-of-order ho sakte hain."

**Q2. Transmission vs propagation delay?**
"Transmission delay packet ko link pe daalne mein lagne wala time hai: packet size in bits divided by bandwidth. Propagation delay ek bit ko link ke ek sire se dusre sire tak jaane mein lagne wala time hai: distance divided by propagation speed. Pehla size aur bandwidth pe depend karta hai, doosra distance aur medium pe."

**Q3. Multiplexing?**
"Multiplexing ek link pe multiple signals ek saath bhejne ka tareeka hai. FDM mein link ki frequency range alag bands mein baant dete hain, jaise radio. TDM mein time slots mein baant dete hain, jaise digital telephony. WDM optical fiber mein alag wavelengths ke through hota hai, ye essentially FDM ka optical version hai."

**Q4. Bandwidth, throughput, latency?** (Part 1 ka answer repeat: bandwidth = capacity, throughput = actual rate, latency = delay.)

**Q5. Nyquist vs Shannon?**
"Nyquist formula noiseless channel ke liye hai: 2 B log2(L), jahan L signal levels hain. Shannon formula noisy channel ke liye hai: B log2(1+SNR), jahan SNR linear ratio hai. Nyquist signal levels pe depend karta hai, Shannon noise pe aur ek theoretical upper limit deta hai. Dono diye hon to chhota wala practical limit hota hai."

**Q6. Analog vs digital?**
"Analog signal continuous hota hai, digital discrete. Digital signal noise se zyada immune hai kyunki use regenerate kar sakte hain, jabki analog signal ko amplify karne par noise bhi amplify hota hai."

**Q7. Impairments?**
"Attenuation distance ke saath signal ki strength ka kam hona hai, repeaters ya amplifiers se fix hota hai. Distortion mein signal ka shape badalta hai kyunki alag frequencies alag speed se travel karti hain. Noise unwanted energy hai jaise thermal noise, crosstalk aur impulse noise."

**Q8. Datagram vs virtual circuit?**
"Datagram mein connection setup nahi hota aur har packet independently route hota hai, isliye out-of-order ho sakta hai, jaise IP. Virtual circuit mein pehle path set hota hai aur sab packets usi path pe jaate hain, in-order, ek chhote VC identifier ke saath."

**Q9. Synchronous vs statistical TDM?**
"Synchronous TDM mein har input ko fixed slot milta hai chahe data ho ya nahi, to idle slots waste hote hain. Statistical TDM mein sirf data wale inputs ko slot diya jaata hai, isliye efficient hai, par har slot ke saath address bhejna padta hai."

**Q10. BDP?**
"Bandwidth-Delay Product bandwidth aur RTT ka product hai. Ye batata hai ki link mein ek time pe maximum kitna data in-flight ho sakta hai. TCP window size ko BDP jitna rakhne se link poori tarah utilize hota hai."

**Q11. Baud rate vs bit rate?**
"Baud rate signal elements per second hai aur bit rate bits per second. Bit rate = baud rate x bits per signal element. Agar har symbol mein 4 bits hain to bit rate baud ka 4 guna hota hai."

**Q12. Manchester encoding?**
"Manchester encoding mein har bit ke beech mein ek transition hota hai, jisse clock signal data ke saath hi mil jaata hai, yaani self-clocking. Isse sync problem nahi hoti aur DC component nahi rehta, par bandwidth double lagti hai. Classic 10 Mbps Ethernet mein use hota tha."

### Cross-question Traps

1. **"Zyada levels badhate jao to data rate infinite ho jayega, hai na?"** Trap. **Sahi:** Nyquist formula theoretical hai (noiseless). Real channel mein noise hota hai, isliye **Shannon limit** lagti hai. Levels itne nahi badha sakte ki receiver unhe distinguish na kar sake.
2. **"Packet switching mein delay kam hota hai ya circuit switching mein?"** Trap. **Sahi:** Depends. Circuit mein setup delay hota hai par uske baad constant aur kam delay. Packet mein setup nahi par queuing ki wajah se variable delay. Small/bursty data ke liye packet switching better, continuous real-time stream (voice) ke liye circuit achha.
3. **"Propagation delay badhane ke liye bandwidth badhaye to?"** Bandwidth badhane se **Tt kam** hota hai, **Tp pe koi asar nahi** (wo distance aur medium pe depend karta hai).

---

## 12. MCQ Practice

**Q1.** Noiseless channel, B = 4 kHz, binary signal. Nyquist max bit rate?
(a) 2 kbps (b) 4 kbps (c) 8 kbps (d) 16 kbps
**Ans: (c).** 2 x 4000 x log2(2) = 8000 bps.

**Q2.** Shannon capacity kis par depend karti hai?
(a) Bandwidth aur signal levels (b) Bandwidth aur SNR (c) Distance (d) Packet size
**Ans: (b).**

**Q3.** SNR = 100 (linear). dB mein?
(a) 10 dB (b) 20 dB (c) 100 dB (d) 2 dB
**Ans: (b).** 10 x log10(100) = 20 dB.

**Q4.** 1000-byte packet, 1 Mbps link pe transmission delay?
(a) 1 ms (b) 8 ms (c) 80 ms (d) 125 ms
**Ans: (b).** 8000 bits / 10^6 = 8 ms.

**Q5.** Distance 3000 km, speed 3 x 10^8 m/s. Propagation delay?
(a) 1 ms (b) 10 ms (c) 100 ms (d) 3 ms
**Ans: (b).** 3 x 10^6 / 3 x 10^8 = 0.01 s = 10 ms.

**Q6.** Kaun sa multiplexing optical fiber mein use hota hai?
(a) FDM (b) TDM (c) WDM (d) CDM
**Ans: (c).**

**Q7.** Phone call kis switching ka example hai?
(a) Packet (b) Circuit (c) Message (d) Datagram
**Ans: (b).**

**Q8.** Internet kis switching technique par chalta hai?
(a) Circuit (b) Packet (c) Message (d) Frequency
**Ans: (b).**

**Q9.** Signal strength ka distance ke saath kam hona kya kehlata hai?
(a) Noise (b) Distortion (c) Attenuation (d) Crosstalk
**Ans: (c).**

**Q10.** Baud rate 1000, har signal element 3 bits. Bit rate?
(a) 1000 (b) 3000 (c) 8000 (d) 333
**Ans: (b).**

**Q11.** Nyquist sampling theorem ke hisaab se sampling rate kam se kam kitna hona chahiye?
(a) f_max (b) 2 x f_max (c) f_max / 2 (d) 4 x f_max
**Ans: (b).**

**Q12.** Datagram packet switching mein kya sahi hai?
(a) Setup phase hota hai (b) Sab packets same path (c) Packets out-of-order ho sakte hain (d) Resources reserve hote hain
**Ans: (c).**

**Q13.** 4 inputs har ek 2 Mbps, synchronous TDM (1 bit/slot). Output rate?
(a) 2 Mbps (b) 4 Mbps (c) 8 Mbps (d) 16 Mbps
**Ans: (c).** 4 x 2 = 8 Mbps.

**Q14.** Bandwidth-Delay Product ka formula?
(a) Bandwidth / Delay (b) Bandwidth x RTT (c) Bandwidth + RTT (d) Delay / Bandwidth
**Ans: (b).**

---

## 13. Quick Revision Cheat-Sheet

- **Signal:** Analog (continuous) vs Digital (discrete, noise-immune, regenerate). **Bit rate = Baud x bits/symbol.** **Nyquist sampling:** rate >= 2 x f_max; voice PCM = 8000 x 8 = **64 kbps**; **T1 = 1.544 Mbps**.
- **Line coding:** NRZ (long run = sync loss), **Manchester = mid-bit transition, self-clocking, 2x bandwidth** (10 Mbps Ethernet).
- **Multiplexing:** **FDM** (frequency, analog, guard bands), **TDM** (time slots; sync wastes idle slots, statistical is on-demand), **WDM** (wavelengths, fiber).
- **Switching:** **Circuit** (dedicated, setup/transfer/teardown, phone), **Packet** (store-and-forward, datagram = no setup/out-of-order, VC = setup/in-order, **Internet**), **Message** (poora message, high delay, rare).
- **Impairments:** **Attenuation** (loss, fix = repeater/amplifier, dB), **Distortion** (shape change), **Noise** (thermal, crosstalk, impulse, induced). **dB = 10 log10(P2/P1)**, 3 dB = half/double, 10 dB = 10x.
- **Limits:** **Nyquist = 2 B log2 L** (noiseless), **Shannon = B log2(1 + SNR)** (SNR linear = 10^(dB/10)). Dono diye ho to **chhota** lo.
- **Delays:** **Tt = L (bits) / B (bps)**, **Tp = d / v**, Total = Tt + Tp + Tq + Tproc. **BDP = Bandwidth x RTT**. Store-and-forward pipeline: **(k + n - 1) x P/R**.

---

> **Part 3 complete.** Next: **Part 4A: Data Link Layer I** (framing, error detection: parity, checksum, CRC, aur Hamming code, sab solved numericals ke saath). Bolo **"next"**.
