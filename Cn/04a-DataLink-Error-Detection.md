# Part 4A: Data Link Layer I (Framing, Error Detection, Error Correction)

> Computer Networks for Placements | Hinglish notes | Part 4A of 18
> Is part mein: Data Link Layer ke functions, framing (byte stuffing, bit stuffing), errors ke types, error detection (parity, 2D parity, checksum, CRC), error correction (Hamming code, Hamming distance), sab step-by-step solved numericals ke saath.
> Next part (4B) mein: flow control, sliding window protocols, MAC address, ARP, ALOHA/CSMA, Ethernet, switch, VLAN, STP.

---

## 1. Data Link Layer: Overview

### 1.1 Ye kya hai?
Data Link Layer (OSI Layer 2) **ek hi network ke andar do directly connected nodes ke beech** (node-to-node / hop-to-hop) data ko **reliably frames mein** bhejti hai. Network layer se aaye **packet** ko ye **frame** mein pack karti hai, aur Physical layer ko deti hai.

### 1.2 Real-life analogy
Socho **ek courier company ka local delivery boy**: ek godown se agle godown tak parcel le jaata hai. Wo (1) parcel ko **sahi dabbe mein pack** karta hai (framing), (2) dabbe pe **agle godown ka address** likhta hai (MAC), (3) check karta hai parcel **toot-phoot to nahi gaya** (error detection), (4) dekhta hai agla godown **ek saath kitne parcel le sakta hai** (flow control), (5) road pe **dusre delivery boys se takrao na ho** (access control).

### 1.3 Kyun zaroori hai?
Physical layer sirf bits bhejti hai, usse nahi pata ek frame kahan shuru aur khatam hota hai, bits mein error hua ya nahi, ya receiver itni tez speed handle kar sakta hai ya nahi. Ye sab Data Link Layer sambhalti hai.

### 1.4 Data Link Layer ke functions

| Function | Matlab |
|---|---|
| **Framing** | Bits ke stream ko **frames** mein todna, start/end batana |
| **Physical addressing** | Frame mein sender/receiver ka **MAC address** lagana |
| **Error control** | Errors **detect** karna (aur correct ya retransmit) |
| **Flow control** | Tez sender slow receiver ko overwhelm na kare |
| **Access control (MAC)** | Shared medium pe **kaun kab bhejega** (CSMA/CD etc.) |

> Is part mein **framing aur error control** dekhenge. Flow control, access control, MAC, ARP, Ethernet Part 4B mein.

### 1.5 Sublayers
- **LLC (Logical Link Control):** Upar wali Network layer se interface, flow/error control.
- **MAC (Media Access Control):** Medium access aur MAC addressing.

---

## 2. Framing

### 2.1 Ye kya hai?
Physical layer sirf bits ka stream deti hai. **Framing** = us stream ko **frames** (chhote, defined units) mein todna, taaki receiver ko pata chale **frame kahan se shuru aur kahan khatam hua.**

### 2.2 Analogy
Ek lambi sentence mein **full stops aur capital letters** na ho to pata nahi chalega ek sentence kahan khatam hui. Framing wahi full stop/capital letter hai.

### 2.3 Frame ka general structure
```
+--------+------------------+----------------+---------+--------+
| Header |  Source/Dest MAC |    Payload     | Trailer |  ...   |
|        |  (addresses)     | (Network pkt)  | (CRC)   |        |
+--------+------------------+----------------+---------+--------+
```

### 2.4 Framing ke methods

| Method | Idea | Problem |
|---|---|---|
| **Character (byte) count** | Header mein likha hota hai frame mein kitne bytes hain | **Count corrupt ho jaaye to sync khatam** |
| **Flag bytes + Byte stuffing** | Frame ke start/end pe special **FLAG byte** | Data mein FLAG jaisa byte aa jaaye to confusion |
| **Flag bits + Bit stuffing** | Frame ke start/end pe flag **01111110** | Data mein 01111110 pattern aa jaaye to confusion |
| **Physical layer coding violations** | Encoding mein reserved invalid signals se boundary | Sirf kuch encodings mein possible |

### 2.5 Byte Stuffing (Character Stuffing)
- Frame ke start/end pe **FLAG byte** (e.g., `0x7E` jaise HDLC/PPP mein) hota hai.
- Agar **data ke andar** FLAG byte aa jaaye, to sender uske **pehle ek ESC byte (`0x7D`) insert** karta hai. Agar ESC byte hi data mein aa jaaye, to uske pehle bhi ESC lagta hai. Receiver ESC hata kar agla byte data maanta hai.

**Example:**
```
Original data  :  A  FLAG  B  ESC  C
After stuffing :  A  ESC FLAG  B  ESC ESC  C
(frame ke start/end mein alag se actual FLAG lagta hai)
```

### 2.6 Bit Stuffing (HDLC style)
- Frame **flag = 01111110** se shuru aur khatam hota hai.
- **Rule (sender):** Data mein jab bhi **lagataar 5 ones (11111)** aaye, uske **turant baad ek 0 insert** kar do (aage ka bit 0 ho ya 1, farak nahi padta).
- **Rule (receiver):** 5 ones ke baad aane wala 0 **hata do** (destuff). Agar 5 ones ke baad 0 ke bajaye 1 aur phir 0 aaye (`01111110`), to wo **flag** hai.
- Isse data ke andar flag pattern kabhi nahi aata.

**Example 1:**
```
Original data : 0111111011111
  - Pehle five 1s ke baad 0 insert

Detailed: 0 | 11111 | 1 0 | 11111
Stuffed   : 0 11111 [0] 1 0 11111 [0]
Result    : 011111010111110   (13 bits se 15 bits ban gaye, 2 bits stuff hue)
```
(Neeche numerical 1 mein ek aur example step-by-step solved hai.)

**Fayde:** Variable length frames, transparent data (kuch bhi data bhej sakte ho). **Nuksan:** thoda overhead (stuffed bits).

---

## 3. Errors: Kya hota hai transmission mein?

### 3.1 Ye kya hai?
Transmission impairments (noise, attenuation, etc., Part 3 mein dekhe) ki wajah se **kuch bits flip ho jaate hain** (0 -> 1 ya 1 -> 0). Isko **error** kehte hain.

### 3.2 Types of errors

```
Sent     : 1 0 1 1 0 0 1 0 1 1
Single-bit error :  1 0 1 1 [1] 0 1 0 1 1         (sirf ek bit flip)
Burst error      :  1 0 [0 1 1 1] 1 0 1 1         (consecutive bits ka group, length = 4 yahan,
                                                    pehle error bit se last error bit tak)
```

| Type | Matlab |
|---|---|
| **Single-bit error** | Data unit mein **sirf ek bit** badla. LAN/serial mein kam, par possible |
| **Burst error** | **Do ya zyada bits** badle. Burst length = **pehle corrupted bit se last corrupted bit tak** (beech mein sab bits corrupt hone zaroori nahi). Zyada common (noise kuch der tak rehta hai) |

### 3.3 Redundancy ka idea
Receiver ko bina extra info ke pata nahi chalega error hua ya nahi. Isliye data ke saath **extra (redundant) bits** bhejte hain, jo sirf error check/correct karne ke kaam aate hain.

### 3.4 Error Detection vs Error Correction

| | Detection | Correction |
|---|---|---|
| Kaam | Sirf **pata lagana** ki error hua | Error **dhoondhna aur theek karna** |
| Redundancy | **Kam** | **Zyada** |
| Receiver kya karta hai | Frame discard, **retransmission** (ARQ) maangta hai | Khud theek kar leta hai (**FEC: Forward Error Correction**) |
| Techniques | Parity, Checksum, CRC | Hamming code, Reed-Solomon |
| Kahan use | Ethernet, TCP/IP, Wi-Fi (detection) | Satellite, deep-space, storage (jahan retransmit costly hai) |

> **Practical:** Zyada wired networks (bahut kam errors) mein **detect + retransmit** sasta padta hai. Wireless/satellite mein correction bhi kaam aata hai.

---

## 4. Error Detection Techniques

### 4.1 Simple Parity Check

**Idea:** Data ke saath **1 extra parity bit** jodte hain.
- **Even parity:** Total number of 1s (parity bit mila ke) **even** ho.
- **Odd parity:** Total number of 1s **odd** ho.

```
Data = 1011001 (7 bits), 1s ki ginti = 4 (even)
Even parity bit = 0  ->  10110010
Odd  parity bit = 1  ->  10110011
```

- **Receiver:** 1s ginta hai. Agar parity rule toota (even scheme mein 1s odd mile) to **error detected**.
- **Detects:** **Saare single-bit errors** aur **odd number of bit errors** (1, 3, 5...).
- **Fail hota hai:** **Even number of bit errors** (2, 4...) detect nahi hote (parity phir sahi dikhta hai).
- Overhead: **bahut kam** (1 bit per data unit). Error **correct nahi** kar sakta.

### 4.2 Two-Dimensional (2D) Parity Check
Data ko **rows aur columns** mein rakho, **har row ka aur har column ka** parity bit nikalo (aur corner ka bhi).

```
         c1 c2 c3 c4 | Row parity (even)
Row1:     1  0  1  0 |  0
Row2:     1  1  0  1 |  1
Row3:     0  1  1  0 |  0
Row4:     1  1  1  1 |  0
---------------------+----
Col par.: 1  1  1  0 |  1
```

- **Fayda:** **Single-bit error ko locate aur correct** kar sakta hai (failed row aur failed column ka intersection = galat bit). **Burst errors ka bhi achha detection** (simple parity se behtar).
- **Example:** Row2, col3 ka bit flip hua to Row2 ka parity fail + Col3 ka parity fail -> intersection (Row2, Col3) -> flip karke theek.
- **Limitation:** Kuch combinations (jaise 4 bits rectangle ke corners pe flip) detect nahi hote.

### 4.3 Checksum (Internet Checksum)

**Idea:** Data ko **equal size ke words** (jaise 16-bit) mein todo, unka **sum (one's complement addition, carry wraparound)** nikalo, aur uska **complement** checksum ban jaata hai.

**Sender steps (n-bit words):**
1. Data ko n-bit words mein todo.
2. Sab words ka **sum** karo. Agar **carry** n bits se bahar jaye, usse **wapas add** karo (wraparound).
3. Result ka **one's complement** (0 <-> 1) = **checksum.**
4. Checksum data ke saath bhejo.

**Receiver steps:**
1. Sab words **aur checksum** ka sum karo (wahi wraparound).
2. Result ka complement lo. **Zero** aaya to data **sahi**, nahi to **error.**

- **Real use:** **IP header checksum, TCP aur UDP checksum** (16-bit). **Software** mein calculate hota hai, simple aur fast.
- **Kamzori:** CRC se kamzor. Do errors cancel ho jaayein ya words ka order badal jaaye to pakad nahi paata.

### 4.4 CRC (Cyclic Redundancy Check)

**Idea:** Data ko ek **binary number (polynomial)** maano, ise ek fixed **generator (divisor)** se **modulo-2 division** karo, **remainder (CRC bits)** data ke aage jod do. Receiver wahi division karta hai: **remainder 0 = no error.**

**Real use:** **Ethernet (CRC-32)**, Wi-Fi, PPP. **Hardware** mein implement hota hai (fast, shift registers se).

**Modulo-2 arithmetic:** Add/subtract dono **XOR** hote hain. `0+0=0, 0+1=1, 1+0=1, 1+1=0`. Carry/borrow nahi hota.

**Sender steps:**
1. Generator G ki length **(r + 1) bits** hai (degree r). Data D ke aage **r zeros** append karo.
2. **Modulo-2 division** karo (XOR long division).
3. **Remainder (r bits)** = CRC.
4. **Transmit = Data + CRC** (zeros ki jagah remainder).

**Receiver steps:** Received bits ko G se divide karo. **Remainder = 0 -> accept, otherwise error.**

**Generator polynomial:** Bits ko polynomial maano. `1101` = x^3 + x^2 + 1. `10011` = x^4 + x + 1.

**CRC kya detect karta hai (r = generator ki degree):**
- **Saare single-bit errors** (agar generator mein x^0 term ho aur 1 se zyada terms ho)
- **Saare burst errors jinki length <= r**
- Zyada burst errors ka bhi bahut high probability se
- **Odd number of errors**, agar generator **(x + 1) se divisible** ho
- Isliye checksum/parity se **bahut strong**.

**CRC-32** Ethernet mein: 32-bit CRC (FCS field, frame ke trailer mein).

### 4.5 Comparison Table

| Technique | Overhead | Detects | Kamzori | Kahan use |
|---|---|---|---|---|
| **Simple parity** | 1 bit | Odd no. of bit errors | Even errors miss | Serial (UART), memory |
| **2D parity** | Zyada | Single-bit (correct bhi), burst | Rare patterns miss | Concept, kuch storage |
| **Checksum** | 16 bit (typical) | Most errors | Reordering/compensating errors miss | **IP, TCP, UDP** (software) |
| **CRC** | r bits (e.g., 32) | **Single, burst (<= r), most others** | Chhoti probability of miss | **Ethernet, Wi-Fi** (hardware) |

> **Interview point:** "CRC link layer pe aur checksum upar ki layers pe kyun?" **Answer:** CRC zyada powerful hai aur hardware mein fast hota hai (NIC mein), isliye Data Link layer pe. Checksum software mein simple aur fast hai, aur upar ki layers pe end-to-end double-check ka kaam karta hai (kyunki router ke andar errors, ya software bugs link CRC se nahi pakde jaate).

---

## 5. Error Correction: Hamming Code

### 5.1 Ye kya hai?
**Hamming code** data ke saath kuch **parity bits** jodta hai jo **single-bit error ko locate karke correct** kar sakte hain.

### 5.2 Analogy
Ek **detective** jo ek crime scene (7 bits) ke alag-alag witnesses (parity bits) se sawaal poochhta hai. Har witness ne **kuch hi bits dekhe** hain. Kaun-kaun se witnesses ne "gadbad hai" kaha, uska pattern seedha batata hai **kaun sa bit galat hai.**

### 5.3 Kitne parity bits chahiye?
Data bits = m, parity bits = r. Total = m + r. Condition:
```
2^r >= m + r + 1
```
(Kyunki r parity bits ke 2^r combinations ko: "no error" + "error in any of the (m + r) positions" represent karna hai.)

| m (data bits) | Minimum r | Total bits |
|---|---|---|
| 4 | 3 | 7 (**Hamming (7,4)**) |
| 7 | 4 | 11 |
| 8 | 4 | 12 |
| 11 | 4 | 15 (**Hamming (15,11)**) |
| 16 | 5 | 21 |

### 5.4 Parity bits ki positions aur coverage
- Bit positions **1 se start** hote hain (left se, **ya** books ke hisaab se right se, question mein jo convention ho wahi follow karo).
- **Parity bits powers of 2 wali positions** par: 1, 2, 4, 8, ...
- Baaki positions pe **data bits.**
- **Coverage rule:** Parity bit **P_k (position 2^k)** un sab positions ko check karta hai jinke **binary representation mein wo bit (2^k wali) 1 ho.**

```
Position:        1    2    3    4    5    6    7
Binary:        001  010  011  100  101  110  111
Bit type:       P1   P2   D    P4   D    D    D

P1 (bit0 = 1) checks: 1, 3, 5, 7
P2 (bit1 = 1) checks: 2, 3, 6, 7
P4 (bit2 = 1) checks: 4, 5, 6, 7
```

### 5.5 Sender: Hamming code kaise banate hain (even parity)
1. m data bits ke liye r nikalo.
2. Positions 1..(m+r) banao. Powers of 2 pe parity bits (abhi blank), baaki pe data bits.
3. Har parity bit ki value aisi rakho ki **uske covered positions mein total 1s even** ho.

### 5.6 Receiver: Error kaise dhoondhte hain
1. Har parity group ko dobara check karo (parity bit sahit): result **0** (sahi) ya **1** (galat) = **C1, C2, C4**...
2. **Syndrome** = binary number `C4 C2 C1` (MSB to LSB). 
   - **0** -> no error.
   - **Non-zero** -> **ye hi decimal number** galat bit ki **position** hai. Us bit ko **flip** karo.

### 5.7 Hamming Distance aur Detection/Correction power
- **Hamming distance** do codewords ke beech = **kitni positions pe bits alag hain** (= XOR mein 1s ki ginti).
- **Code ki minimum Hamming distance (d_min):**
  - **Detect** kar sakta hai **d_min - 1** errors tak.
  - **Correct** kar sakta hai **floor((d_min - 1) / 2)** errors tak.
- **Hamming code (standard) ka d_min = 3** -> **2-bit errors detect** aur **1-bit error correct** (SEC). Agar extra overall parity bit jodo to **SEC-DED** (Single Error Correct, Double Error Detect), d_min = 4.

| d_min | Detect | Correct |
|---|---|---|
| 2 | 1 | 0 |
| 3 | 2 | 1 |
| 4 | 3 | 1 |
| 5 | 4 | 2 |
| 7 | 6 | 3 |

---

## 6. Numericals (Solved)

### Numerical 1: Bit stuffing
**Q.** Data `01111110111110` ko HDLC bit stuffing se stuff karo (rule: 5 consecutive 1s ke baad 0 insert).

**Solution:**
Data bits (14 bits): `0 1 1 1 1 1 1 0 1 1 1 1 1 0`
- Bit 1: `0`
- Bits 2-6: `1 1 1 1 1` (paanch 1s) -> inke baad **0 insert** -> `1 1 1 1 1 [0]`
- Bit 7: `1` (chhatha 1; ye ek naye run ka pehla 1 hai) 
- Bit 8: `0`
- Bits 9-13: `1 1 1 1 1` (paanch 1s) -> inke baad **0 insert** -> `1 1 1 1 1 [0]`
- Bit 14: `0`

**Stuffed data = 0 11111 [0] 1 0 11111 [0] 0 = `0111110101111100`** (16 bits, 2 bits stuffed)

### Numerical 2: Bit stuffing, stuffed bits ginna
**Q.** Data `111110111110111110` (18 bits) mein kitne bits stuff honge aur stuffed length?

**Solution:**
- Data: `11111 0 11111 0 11111 0` (teen baar paanch 1s, har baar ke baad original 0)
- Har paanch 1s ke baad ek 0 insert hoga (original 0 hone ke bawajood): **3 stuffed bits.**
- Stuffed: `11111 [0] 0 11111 [0] 0 11111 [0] 0` = `111110011111001111100`
- Length = 18 + 3 = **21 bits**

### Numerical 3: Parity bit nikalna aur error detect karna
**Q.** Data `1011001`. (a) Even parity bit? (b) Odd parity bit? (c) Receiver ko even-parity scheme mein `10110110` mila, kya error hai?

**Solution:**
- 1s ki ginti in `1011001` = 1+0+1+1+0+0+1 = **4** (even)
- (a) Even parity bit = **0** -> codeword `10110010`
- (b) Odd parity bit = **1** -> codeword `10110011`
- (c) Received `10110110`: 1s = 1+0+1+1+0+1+1+0 = **5** (odd). Even parity expected tha, par odd mila -> **Error detected.**

### Numerical 4: 2D parity mein single-bit error correct karna
**Q.** Upar 4.2 wale table mein Row2, Col3 ka bit (0) flip hokar 1 ho gaya. Receiver kaise dhoondhega?

**Solution:**
Received Row2: `1 1 1 1 | 1` (pehle `1 1 0 1 | 1`)
- Row2 check: 1+1+1+1+1 = 5 ones (odd) -> **Row2 parity fail** (even expected).
- Column 3 check: bits `1, 1, 1, 1` + col parity `1` = 5 ones (odd) -> **Col3 parity fail.**
- Baaki rows/columns pass.
- **Error position = (Row2, Col3).** Us bit ko flip karne se `0` wapas mil jaata hai. **Corrected.**

### Numerical 5: Checksum (8-bit words)
**Q.** 8-bit words: `10011001`, `11100010`, `00100100`, `10000100`. Checksum nikalo aur receiver pe verify karo.

**Solution (Sender):**
- Decimal: 10011001 = 153, 11100010 = 226, 00100100 = 36, 10000100 = 132
- Sum = 153 + 226 + 36 + 132 = **547**
- 547 ko binary mein: 547 = 2 x 256 + 35 -> **carry = 2** (10 in binary), lower 8 bits = **35 = 00100011**
- Wraparound: 35 + 2 = **37 = 00100101**
- One's complement: `11011010` (= 218) -> **Checksum = 11011010**

**Verify (Receiver):**
- Sab words + checksum: 547 + 218 = **765** = 2 x 256 + 253 -> 253 + 2 = **255 = 11111111**
- Complement = `00000000` = **0 -> no error.**

### Numerical 6: CRC (step-by-step long division)
**Q.** Data = `100100`, Generator = `1101` (x^3 + x^2 + 1). CRC nikalo.

**Solution:**
- r = 3 (generator degree), isliye data ke aage 3 zeros: `100100000` (9 bits)
- Modulo-2 division (har step mein leading 1 hai to XOR, leading 0 hai to bas shift):

```
Dividend bits: 1 0 0 1 0 0 0 0 0

Step 1: 1001  XOR 1101 = 0100  -> remainder 100,  next bit (0) neeche laao -> 1000
Step 2: 1000  XOR 1101 = 0101  -> remainder 101,  next bit (0) -> 1010
Step 3: 1010  XOR 1101 = 0111  -> remainder 111,  next bit (0) -> 1110
Step 4: 1110  XOR 1101 = 0011  -> remainder 011,  next bit (0) -> 0110
Step 5: 0110  (leading 0, XOR 0000) -> remainder 110, next bit (0) -> 1100
Step 6: 1100  XOR 1101 = 0001  -> remainder 001   (bits khatam)
```
- **Remainder (CRC) = 001**
- **Transmitted frame = 100100 001 = `100100001`**

**Verify:** Receiver `100100001` ko `1101` se divide kare to remainder 0 aana chahiye.
(Polynomial check: x^8 + x^5 mod (x^3 + x^2 + 1): x^3 = x^2 + 1, x^5 = x + 1, x^8 = x. To x^8 + x^5 = x + x + 1 = 1 = `001` ✓. Aur x^8 + x^5 + 1 = 0 ✓.)

### Numerical 7: CRC (classic textbook example)
**Q.** Data = `1101011011`, Generator = `10011` (x^4 + x + 1). CRC aur transmitted frame?

**Solution:**
- r = 4. Data ke aage 4 zeros: `11010110110000` (14 bits)
- Division (har step mein 4-bit remainder, naya bit laao, 5-bit window banao, leading 1 ho to XOR `10011`):

| Step | Naya bit | Window | Leading 1? | Window XOR | New remainder (4 bit) |
|---|---|---|---|---|---|
| Start | (first 4 bits) | | | | 1101 |
| 1 | 0 | 11010 | Haan | 11010 XOR 10011 = 01001 | 1001 |
| 2 | 1 | 10011 | Haan | 10011 XOR 10011 = 00000 | 0000 |
| 3 | 1 | 00001 | Nahi | shift | 0001 |
| 4 | 0 | 00010 | Nahi | shift | 0010 |
| 5 | 1 | 00101 | Nahi | shift | 0101 |
| 6 | 1 | 01011 | Nahi | shift | 1011 |
| 7 | 0 (appended) | 10110 | Haan | 10110 XOR 10011 = 00101 | 0101 |
| 8 | 0 | 01010 | Nahi | shift | 1010 |
| 9 | 0 | 10100 | Haan | 10100 XOR 10011 = 00111 | 0111 |
| 10 | 0 | 01110 | Nahi | shift | 1110 |

- **CRC = 1110**
- **Transmitted frame = `1101011011` + `1110` = `11010110111110`**
- (Polynomial se cross-check kiya: remainder x^3 + x^2 + x = `1110` ✓)

### Numerical 8: Hamming code banana (7,4)
**Q.** Data `1011` ke liye even-parity Hamming code banao.

**Solution:**
- m = 4: 2^r >= 4 + r + 1 -> r = 3 (8 >= 8 ✓). Total = 7 bits.
- Positions: 1(P1), 2(P2), 3(D1), 4(P4), 5(D2), 6(D3), 7(D4)
- Data bits (left to right) positions 3, 5, 6, 7 pe: **pos3 = 1, pos5 = 0, pos6 = 1, pos7 = 1**
- **P1** covers 1, 3, 5, 7: data bits 1, 0, 1 -> 1s = 2 (even) -> **P1 = 0**
- **P2** covers 2, 3, 6, 7: data bits 1, 1, 1 -> 1s = 3 (odd) -> **P2 = 1** (even karne ke liye)
- **P4** covers 4, 5, 6, 7: data bits 0, 1, 1 -> 1s = 2 (even) -> **P4 = 0**

```
Position : 1   2   3   4   5   6   7
Bit      : P1  P2  D1  P4  D2  D3  D4
Value    : 0   1   1   0   0   1   1
```
- **Hamming codeword (position 1 se 7) = `0110011`**

### Numerical 9: Hamming code se error correct karna
**Q.** Upar ka codeword `0110011` bheja gaya. Receiver ko mila `0110111` (position 5 pe galti). Error dhoondho aur correct karo.

**Solution:**
Received: pos1=0, pos2=1, pos3=1, pos4=0, pos5=**1**, pos6=1, pos7=1
- **C1** (1,3,5,7): 0, 1, 1, 1 -> 1s = 3 (odd) -> **C1 = 1**
- **C2** (2,3,6,7): 1, 1, 1, 1 -> 1s = 4 (even) -> **C2 = 0**
- **C4** (4,5,6,7): 0, 1, 1, 1 -> 1s = 3 (odd) -> **C4 = 1**
- **Syndrome = C4 C2 C1 = 101 = 5** -> **error position 5**
- Position 5 ko flip karo (1 -> 0) -> `0110011` ✓ (original wapas mil gaya). Data = positions 3, 5, 6, 7 = **1011** ✓

### Numerical 10: Hamming distance aur capability
**Q.** (a) `10101` aur `11011` ke beech Hamming distance? (b) Code ka d_min = 5. Kitne errors detect aur correct?

**Solution:**
- (a) XOR: `10101` XOR `11011` = `01110` -> 1s = 3 -> **distance = 3**
- (b) Detect = d_min - 1 = **4**; Correct = floor((5 - 1)/2) = **2**

### Practice Problems (answers neeche)

1. Data `0111110111111` ko bit-stuff karo (5 ones ke baad 0).
2. Data `1100101` ke liye even aur odd parity bit?
3. 8-bit words `11001100` aur `10101010` ka checksum?
4. Data `1011`, generator `101` (x^2 + 1). CRC aur transmitted frame?
5. 11 data bits ke liye Hamming code mein kitne parity bits chahiye?
6. Hamming (7,4) codeword `0110011` mein position 6 flip ho gaya (`0110001`). Syndrome kya aayega aur error kahan?
7. Hamming distance `10110` aur `01101` ke beech?
8. Code ka d_min = 7. Detect aur correct capability?
9. Data `1101` ka even-parity Hamming (7,4) codeword (positions 3, 5, 6, 7 pe data)?

**Answers:**
1. Run of five 1s ke baad 0 insert: `0 11111 [0] 0 11111 [0] 1` = **`011111001111101`** (15 bits)
2. `1100101` mein 1s = 4 (even) -> **even parity bit = 0**, **odd parity bit = 1**
3. 204 + 170 = 374 = 256 + 118 -> wraparound 118 + 1 = **119 = 01110111**; complement = **`10001000`**
4. Data `1011` + 2 zeros = `101100`. Division by `101`: first 3 bits `101` XOR `101` = `000` -> R=00; bring `1`: `001` -> R=01; bring `0`: `010` -> R=10; bring `0`: `100` (leading 1) XOR `101` = `001` -> R=01. **CRC = 01**, **frame = `101101`**
5. 2^r >= 11 + r + 1: r=4 -> 16 >= 16 ✓. **4 parity bits** (Hamming (15, 11))
6. Received `0110001`: C1 (1,3,5,7) = 0,1,0,1 -> 0; C2 (2,3,6,7) = 1,1,0,1 -> 1; C4 (4,5,6,7) = 0,0,0,1 -> 1. **Syndrome = C4C2C1 = 110 = 6** -> **position 6** pe error
7. XOR = `11011` -> 1s = 4 -> **distance = 4**
8. Detect = **6** errors, Correct = floor(6/2) = **3** errors
9. pos3=1, pos5=1, pos6=0, pos7=1. P1 (3,5,7: 1,1,1 -> 3 ones) = **1**; P2 (3,6,7: 1,0,1 -> 2 ones) = **0**; P4 (5,6,7: 1,0,1 -> 2 ones) = **0**. Codeword (pos1..7) = **`1010101`**

---

## 7. Common Mistakes & Confusions

1. **Bit stuffing mein "5 ones ke baad agla bit 0 ho to stuff nahi karte" sochna.** Galat. 5 ones ke baad **hamesha** 0 insert hota hai, chahe agla bit kuch bhi ho.
2. **Stuffing ke baad count reset bhoolna.** Stuffed 0 ke baad ones ka count dobara 0 se shuru.
3. **Parity se saari errors pakadne ka daava.** Simple parity **even number of errors** nahi pakadta.
4. **Checksum mein carry ignore karna.** Carry ko wapas **add** (wraparound) karna zaroori hai, aur final mein **complement** lena.
5. **CRC mein zeros append karna bhoolna.** Data ke aage **r zeros** (r = generator degree) pehle jodna hai, sirf data pe division nahi.
6. **CRC mein "borrow" lagana.** Modulo-2 mein **XOR** hota hai, borrow/carry nahi.
7. **Generator length aur r confuse karna.** Generator ke **bits = r + 1**; zeros **r** append karte hain.
8. **Hamming mein parity position galat.** Parity bits **1, 2, 4, 8...** (powers of 2) pe hote hain, data baaki positions pe.
9. **Syndrome ko ulta padhna.** `C4 C2 C1` (MSB = sabse bada parity group). Order galat hua to position galat aayegi.
10. **Hamming distance aur error capability formulas mix.** Detect = d - 1, Correct = floor((d - 1)/2).
11. **Error detection ko correction maan lena.** Parity/checksum/CRC sirf detect karte hain. Correction ke liye Hamming ya retransmission.

---

## 8. Interview Corner

### Frequently Asked Questions

| # | Question | Kitna frequently? |
|---|---|---|
| 1 | Data Link Layer ke functions? | **Very frequent** |
| 2 | Framing kya hai? Bit stuffing/byte stuffing? | **Very frequent** |
| 3 | Error detection techniques (parity, checksum, CRC) | **Very frequent** |
| 4 | CRC kaise kaam karta hai? Ethernet mein kahan? | **Very frequent** |
| 5 | Checksum vs CRC? | Frequent |
| 6 | Error detection vs correction | Frequent |
| 7 | Hamming code kya hai? Parity bits kitne? | Frequent |
| 8 | Single-bit vs burst error | Frequent |
| 9 | Parity ki limitation? | Sometimes |
| 10 | Hamming distance kya hai? | Sometimes |
| 11 | Data link pe CRC, transport pe checksum, dono kyun? | Sometimes (tricky) |
| 12 | Bit stuffing kyun zaroori hai? | Sometimes |

### Model Answers

**Q1. Data Link Layer ke functions?**
"Data Link Layer node-to-node delivery karti hai. Iske main functions hain framing, physical addressing yaani MAC address, error control, flow control aur access control. Ye Network layer ke packets ko frames mein pack karti hai aur Physical layer ko deti hai."

**Q2. Framing aur bit stuffing?**
"Framing ka matlab bits ke stream ko frames mein todna taaki receiver ko frame ka start aur end pata chale. Bit stuffing mein frame flag 01111110 hota hai. Data mein jab bhi lagataar paanch 1s aate hain, sender uske baad ek 0 insert kar deta hai, taaki data mein flag pattern kabhi na bane. Receiver paanch 1s ke baad aane wala 0 hata deta hai."

**Q3. Error detection techniques?**
"Parity mein ek extra bit jodte hain jo 1s ki ginti even ya odd rakhta hai; ye odd number of bit errors detect karta hai. Checksum mein data words ka one's complement sum nikaal ke complement bhejte hain; IP, TCP aur UDP isse use karte hain. CRC mein data ko generator polynomial se modulo-2 divide karke remainder bhejte hain; ye burst errors bhi pakadta hai aur Ethernet mein use hota hai."

**Q4. CRC kaise kaam karta hai?**
"Sender data ke aage r zeros lagata hai, jahan r generator polynomial ki degree hai. Phir modulo-2 division karta hai aur remainder CRC bits ban jaate hain, jo data ke saath bheje jaate hain. Receiver poore received frame ko usi generator se divide karta hai; remainder zero aaye to frame sahi, warna error. Ethernet mein 32-bit CRC frame ke trailer mein FCS field mein hota hai."

**Q5. Checksum vs CRC?**
"Checksum addition-based aur simple hai, software mein fast, par kamzor, jaise words ka order badalne ya errors cancel hone par pakad nahi pata. CRC polynomial division par based hai, hardware mein efficient, aur burst errors ko bahut achhe se detect karta hai. Isliye link layer pe CRC aur upper layers pe checksum use hota hai."

**Q6. Detection vs correction?**
"Detection sirf batata hai ki error hua, aur receiver frame discard karke retransmission maangta hai. Correction mein receiver khud error ki position dhoondh ke theek kar leta hai, par isme zyada redundant bits lagte hain. Wired networks mein detection plus retransmission sasta padta hai, jabki satellite jaise jagah correction use hota hai."

**Q7. Hamming code?**
"Hamming code ek error-correcting code hai jisme data ke saath powers-of-two positions pe parity bits lagte hain. Parity bits r ki condition 2^r >= m + r + 1 se nikalte hain. Receiver parity checks ka syndrome nikalta hai, aur syndrome ki value seedha galat bit ki position batati hai, jise flip karke single-bit error correct ho jaata hai."

**Q8. Single-bit vs burst error?**
"Single-bit error mein sirf ek bit flip hota hai. Burst error mein ek ya zyada consecutive-ish bits galat hote hain, aur burst length pehle galat bit se aakhri galat bit tak naapi jaati hai. Practically burst errors zyada common hain kyunki noise kuch der tak rehta hai."

**Q9. Parity ki limitation?**
"Simple parity sirf odd number of bit errors detect karta hai. Agar do bits flip ho jaayein to 1s ki ginti ka parity same rehta hai aur error pakad mein nahi aata. Isse error correct bhi nahi hota."

**Q10. Hamming distance?**
"Do codewords ke beech Hamming distance wo number hai jitni positions pe unke bits alag hain. Code ki minimum distance d ho to wo d-1 errors detect aur floor of (d-1)/2 errors correct kar sakta hai. Standard Hamming code ki minimum distance 3 hai, isliye ek error correct aur do errors detect karta hai."

**Q11. Link layer pe CRC aur transport pe checksum dono kyun?**
"CRC har hop pe link ke errors pakadta hai. Par router ke andar memory ya software bug se bhi errors aa sakte hain, jo link CRC se nahi pakde jaate kyunki router ek naya frame banakar naya CRC lagata hai. Isliye end-to-end check ke liye transport layer ka checksum bhi rakha gaya hai."

**Q12. Bit stuffing kyun?**
"Taaki data ke andar flag pattern 01111110 kabhi na aaye. Isse receiver frame ke boundary ko galat nahi samjhega aur sender kuch bhi data (transparent) bhej sakta hai."

### Cross-question Traps

1. **"CRC se 100% errors pakde jaate hain?"** Trap. **Sahi:** Nahi. CRC saare burst errors (length <= r) aur zyadatar errors pakadta hai, par bahut kam probability se kuch error patterns (jo generator ke multiple ban jaayein) miss ho sakte hain.
2. **"Hamming code 2 errors correct kar sakta hai na?"** Trap. **Sahi:** Standard Hamming (d_min = 3) sirf **1 error correct** aur **2 errors detect** (par correct nahi) kar sakta hai. Do errors ho to wo galat position batakar galat correction bhi kar sakta hai, jab tak extra parity bit (SEC-DED) na ho.
3. **"Bit stuffing mein data size badhta hai ya ghatta hai?"** Hamesha **badhta ya same** (kabhi ghatta nahi), kyunki sirf bits insert hote hain.

---

## 9. MCQ Practice

**Q1.** HDLC bit stuffing mein kitne consecutive 1s ke baad 0 insert hota hai?
(a) 4 (b) 5 (c) 6 (d) 7
**Ans: (b).**

**Q2.** Data `1011001`. Even parity bit?
(a) 0 (b) 1 (c) Depends (d) Not possible
**Ans: (a).** 1s = 4 (already even).

**Q3.** Simple parity kaun si errors detect nahi kar sakta?
(a) Single-bit (b) 3-bit (c) 2-bit (d) 5-bit
**Ans: (c).** Even number of errors miss ho jaate hain.

**Q4.** CRC mein modulo-2 arithmetic mein addition kiske barabar hai?
(a) AND (b) OR (c) XOR (d) NAND
**Ans: (c).**

**Q5.** Generator polynomial `x^3 + x + 1` ke liye kitne zeros data ke aage append honge?
(a) 2 (b) 3 (c) 4 (d) 1
**Ans: (b).** Degree 3 -> 3 zeros (generator bits = 4).

**Q6.** Hamming code mein 8 data bits ke liye minimum parity bits?
(a) 3 (b) 4 (c) 5 (d) 8
**Ans: (b).** 2^4 = 16 >= 8 + 4 + 1 = 13 ✓ (r = 3 se 8 >= 12 nahi).

**Q7.** Hamming code mein parity bits kin positions pe hote hain?
(a) 1, 3, 5, 7 (b) 1, 2, 4, 8 (c) 2, 3, 5, 7 (d) Koi bhi
**Ans: (b).** Powers of 2.

**Q8.** Min Hamming distance 5 wala code kitne errors correct kar sakta hai?
(a) 1 (b) 2 (c) 3 (d) 4
**Ans: (b).** floor((5-1)/2) = 2.

**Q9.** 8-bit checksum ke liye words ka sum 300 hai. Wraparound ke baad value?
(a) 44 (b) 45 (c) 300 (d) 255
**Ans: (b).** 300 = 256 + 44 -> 44 + 1 = 45.

**Q10.** Ethernet frame mein kaunsa error detection use hota hai?
(a) Parity (b) Checksum (c) CRC-32 (d) Hamming
**Ans: (c).**

**Q11.** Kaun sa technique single-bit error ko correct kar sakta hai?
(a) Simple parity (b) CRC (c) Checksum (d) Hamming code
**Ans: (d).** (2D parity bhi kar sakta hai, par options mein Hamming hai.)

**Q12.** `1101` aur `1011` ki Hamming distance?
(a) 1 (b) 2 (c) 3 (d) 4
**Ans: (b).** XOR = `0110` -> 2 ones.

**Q13.** IP, TCP aur UDP error detection ke liye kya use karte hain?
(a) CRC (b) Hamming (c) Checksum (d) Parity
**Ans: (c).**

**Q14.** Receiver ne Hamming syndrome `011` nikala. Galat bit kaun si position pe?
(a) 1 (b) 2 (c) 3 (d) 7
**Ans: (c).** 011 = 3.

---

## 10. Quick Revision Cheat-Sheet

- **Data Link functions:** Framing, MAC addressing, error control, flow control, access control. PDU = **Frame**. Node-to-node.
- **Framing:** Byte stuffing (FLAG + ESC), **Bit stuffing (flag `01111110`, 5 ones ke baad 0 insert, hamesha)**, char count (fragile).
- **Errors:** Single-bit vs **burst** (burst length = pehle galat bit se last galat bit tak). Detection (retransmit) vs correction (FEC).
- **Parity:** 1 bit, odd-count errors pakadta hai, even-count miss. **2D parity** single-bit correct kar sakta hai.
- **Checksum:** words ka sum, **carry wraparound**, **complement**; receiver: sum + complement = 0. **IP/TCP/UDP** mein.
- **CRC:** data + **r zeros** / generator (**r+1 bits**), **modulo-2 (XOR)**, remainder = CRC, receiver remainder 0 = OK. **Ethernet CRC-32**. Burst <= r detect.
- **Hamming:** **2^r >= m + r + 1**, parity at **1, 2, 4, 8...**, syndrome `C4C2C1` = error position. **d_min = 3**: detect **d-1**, correct **floor((d-1)/2)**.

---

> **Part 4A complete.** Next: **Part 4B: Data Link Layer II** (flow control, Stop-and-Wait, Go-Back-N, Selective Repeat with efficiency numericals, MAC address, ARP/RARP, ALOHA, CSMA/CD/CA, Ethernet frame, switch learning, VLAN, STP). Bolo **"next"**.
