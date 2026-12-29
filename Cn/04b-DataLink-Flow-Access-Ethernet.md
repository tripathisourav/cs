# Part 4B: Data Link Layer II (Flow Control, Access Control, Ethernet, Switch)

> Computer Networks for Placements | Hinglish notes | Part 4B of 18
> Is part mein: Flow control aur error control (ARQ), Stop-and-Wait, Go-Back-N, Selective Repeat (efficiency numericals), MAC address, ARP/RARP, ALOHA (pure/slotted), CSMA, CSMA/CD, CSMA/CA, Ethernet frame format, switch (learning/forwarding/flooding), hub vs switch vs bridge, VLAN, STP.
> Pichhla part (4A): framing, CRC, checksum, Hamming code.

---

## 1. Flow Control aur Error Control

### 1.1 Ye kya hai?
- **Flow control:** Sender ki speed receiver ki capacity se zyada ho to receiver ke buffer overflow ho jaayenge. **Flow control** sender ko **control** karta hai ki wo receiver ko overwhelm na kare.
- **Error control:** Lost ya corrupted frames ko handle karna, **detect + retransmit** (ARQ = **Automatic Repeat reQuest**).

### 1.2 Analogy
Ek **tez bolne wala dost** aur ek **dheere note karne wala dost**. Agar pehla bolta hi jaaye, to doosra bahut kuch miss kar dega. Isliye doosra bolta hai "ruko, likh raha hoon" (flow control), aur "wo wala wapas bolo" (error control).

### 1.3 Kaise kaam karta hai? (Building blocks)
- **ACK (Acknowledgement):** "Frame mil gaya, sahi tha."
- **NAK (Negative ACK):** "Frame mila par galat tha / miss hua." (Kuch protocols mein)
- **Timeout:** Sender timer lagata hai. Time ke andar ACK nahi aaya to **retransmit**.
- **Sequence numbers:** Frames ko number dete hain taaki **duplicate** aur **out-of-order** pehchan sakein.

### 1.4 Protocols ki family

```
Flow + Error Control (ARQ)
 |-- Stop-and-Wait ARQ          (window = 1)
 |-- Sliding Window ARQ
        |-- Go-Back-N ARQ        (sender window N, receiver window 1)
        |-- Selective Repeat ARQ (sender window N, receiver window N)
```

---

## 2. Stop-and-Wait Protocol

### 2.1 Kaise kaam karta hai?
1. Sender **ek frame** bhejta hai aur timer start karta hai.
2. **ACK aane tak ruk jaata hai** (wait).
3. ACK aaya -> agla frame. Timeout ho gaya -> **wahi frame retransmit**.

```
Sender                          Receiver
  |--- Frame 0 -------------------->|
  |<-------------------- ACK 1 ------|
  |--- Frame 1 -------------------->|
  |<-------------------- ACK 0 ------|
  (har frame ke baad pura RTT wait)
```

### 2.2 Sequence numbers kyun? (sirf 0 aur 1 kaafi)
- **ACK lost** ho gaya -> sender timeout pe frame dobara bhejta hai -> receiver ko **duplicate** milta hai. Sequence number (0/1) se receiver pehchanta hai ye duplicate hai, discard karta hai.
- Isliye Stop-and-Wait mein **1-bit sequence number** (0 aur 1 alternate) chalta hai.

### 2.3 Problems
- **Frame lost:** timeout -> retransmit.
- **ACK lost:** timeout -> retransmit -> receiver duplicate discard + ACK dobara.
- **Premature timeout** (ACK late aaya): duplicate frame, seq numbers handle karte hain.

### 2.4 Efficiency (BAHUT IMPORTANT)
Sender ek frame bhej ke poora **RTT wait** karta hai, isliye channel bahut waste hota hai.

```
a = Tp / Tt        (Tp = propagation delay, Tt = transmission delay)

Cycle time (ek frame ka total time) = Tt + 2 Tp     (ACK ka Tt ignore karte hain)

Efficiency (Utilization) = Tt / (Tt + 2 Tp) = 1 / (1 + 2a)

Throughput = Efficiency x Bandwidth
```

- **a bada hai** (lambi distance, chhote frames) -> **efficiency bahut kam.**
- **Fayda:** Simple, 1 buffer. **Nuksan:** Slow, **bandwidth waste.**

---

## 3. Sliding Window Protocols

### 3.1 Idea
Ek frame ke ACK ka intezaar kiye bina **ek saath kai frames (window)** bhejo (**pipelining**). Jaise-jaise ACKs aate hain, **window aage slide** hoti hai. Isse channel zyada bhara rehta hai.

### 3.2 Analogy
Stop-and-Wait = **ek-ek parcel bhejna aur receipt aane ka wait.** Sliding window = **ek saath 5 parcel bhej do**, jaise-jaise receipt aati hai, naye parcel bhejte raho.

### 3.3 Window aur Sequence Number
- Sequence numbers **k bits** se: 0 se 2^k - 1, phir **wraparound (modulo 2^k).**
- **Sender window:** wo frames jo bheje ja chuke (unacked) ya bheje ja sakte hain.
- **Receiver window:** wo frames jo receiver accept karne ko ready hai.

### 3.4 Go-Back-N (GBN) ARQ

**Rules:**
- **Sender window = N**, **Receiver window = 1** (receiver sirf **in-order** frame accept karta hai).
- Receiver **cumulative ACK** bhejta hai ("ACK n" = n se pehle tak sab mil gaye, ab n chahiye).
- Agar ek frame lost/corrupt ho gaya, to receiver **uske baad aaye sab frames discard** kar deta hai.
- **Sender timeout** pe **us frame se lekar aage ke saare bheje hue frames dobara bhejta hai** ("go back N").

**Example:** Frames 0 se 7 bheje, frame 3 lost.
```
Sender : 0 1 2 3 4 5 6 7
Receiver: accepts 0, 1, 2 -> frame 3 nahi aaya -> 4,5,6,7 DISCARD (out-of-order)
Timeout (frame 3 ka) -> Sender dobara bhejta hai: 3 4 5 6 7  (5 frames retransmit)
```

**Window size limit:** `N <= 2^k - 1`.
- Reason: Agar N = 2^k hota aur saare ACKs lost ho jaate, to retransmitted frame 0 ko receiver **naye window ka frame 0** samajh leta (ambiguity).

| Fayda | Nuksan |
|---|---|
| Receiver simple (1 buffer) | Ek frame lost -> **kai frames ka retransmission** (bandwidth waste) |
| Pipelining se efficient | High error rate pe inefficient |

### 3.5 Selective Repeat (SR) ARQ

**Rules:**
- **Sender window = N**, **Receiver window = N** (receiver **out-of-order frames bhi buffer** karta hai).
- Har frame ka **individual ACK**.
- Sirf **lost/corrupt frame** hi dobara bheja jaata hai (**selective**).
- Receiver frames ko buffer karke **order mein** application ko deta hai.

**Example:** Frames 0-7, frame 3 lost.
```
Receiver: 0, 1, 2 accept; 4, 5, 6, 7 BUFFER (individual ACK bhejta hai); frame 3 ka wait
Sender timeout (sirf frame 3) -> sirf 3 dobara bhejta hai (1 frame retransmit)
Receiver ab 3 aane par 3..7 order mein deliver kar deta hai.
```

**Window size limit:** `N <= 2^(k-1)` (yaani sequence number space ka **aadha**).
- Reason: Sender aur receiver dono ke windows overlap na ho paye, warna naye aur purane frames ka confusion.

| Fayda | Nuksan |
|---|---|
| **Sirf lost frame retransmit**, bandwidth efficient | Receiver complex (buffers, sorting) |
| Error-prone links pe best | Zyada buffer memory |

### 3.6 Stop-and-Wait vs GBN vs SR

| Point | Stop-and-Wait | Go-Back-N | Selective Repeat |
|---|---|---|---|
| Sender window | **1** | **N** | **N** |
| Receiver window | 1 | **1** | **N** |
| Out-of-order frames | Nahi | **Discard** | **Buffer** |
| ACK type | Individual | **Cumulative** | **Individual** |
| Retransmission | Wahi ek frame | Lost frame **+ uske baad sab** | **Sirf lost frame** |
| Max window (k-bit seq) | 1 (1-bit seq) | **2^k - 1** | **2^(k-1)** |
| Efficiency | Sabse kam | Medium-High | **Sabse high** |
| Complexity | Sabse simple | Medium | **Sabse complex** |
| Real use | Concept/simple links | Older (HDLC) | TCP ka selective ACK (SACK) isi idea pe |

### 3.7 Efficiency formulas (sliding window)

```
Efficiency (error-free) = N / (1 + 2a)         (maximum 1, yaani 100%)
                        = N x Tt / (Tt + 2Tp)

Window for 100% utilization: N >= 1 + 2a   (ceiling lo)
```
- Agar N >= 1 + 2a to **efficiency = 100%** (pipe bhar gayi).
- **Sequence bits needed:** GBN: `N + 1 <= 2^k`, SR: `2N <= 2^k`.

**(GATE-level, agar errors ka probability p diya ho):**
- Stop-and-Wait: `(1 - p) / (1 + 2a)`
- Selective Repeat: `N (1 - p) / (1 + 2a)`  (max `1 - p`)
- Go-Back-N (N >= 1 + 2a): `(1 - p) / (1 + 2ap)`

> Ye formulas advanced hain. Service-based tests mein zyadatar error-free formulas aate hain.

---

## 4. MAC Address aur ARP

### 4.1 MAC Address
- **MAC = Media Access Control address.** Har **NIC (network card)** ka **48-bit (6 bytes)** hardware address jo manufacturer burn karta hai (burned-in address).
- Format: **6 bytes hex mein**, jaise `00:1A:2B:3C:4D:5E` (ya `00-1A-2B-3C-4D-5E`).
- **Structure:**
```
 | 3 bytes (24 bit) OUI        | 3 bytes (24 bit) NIC-specific |
 |  Vendor (manufacturer) ID   | Manufacturer ka serial number |
   00 : 1A : 2B                 :  3C : 4D : 5E
```
- **Pehle byte ke 2 special bits:**
  - **LSB (I/G bit):** 0 = **Unicast**, 1 = **Multicast/Broadcast**.
  - Next bit (U/L bit): 0 = **globally unique (universal)**, 1 = locally administered.
- **Broadcast MAC = `FF:FF:FF:FF:FF:FF`** (saare 48 bits 1).
- Total possible = 2^48 (~ 2.8 x 10^14 addresses).
- **Dekhne ke commands:** Windows `ipconfig /all` ya `getmac`; Linux `ip link` / `ifconfig`.
- **Scope:** Sirf **local network (hop-to-hop)** mein kaam aata hai.

### 4.2 MAC vs IP Address

| Point | MAC Address | IP Address |
|---|---|---|
| Layer | Data Link (L2) | Network (L3) |
| Size | **48 bits** | IPv4 = 32 bits, IPv6 = 128 bits |
| Type | **Physical** (hardware) | **Logical** (software-assigned) |
| Kaun deta hai | Manufacturer (NIC mein fixed) | Network admin / DHCP |
| Scope | **Local network (hop-to-hop)** | **End-to-end (global)** |
| Badalta hai? | Normally nahi (spoof ho sakta hai) | Network badalne par badalta hai |
| Format | Hex (`00:1A:2B:3C:4D:5E`) | Dotted decimal (`192.168.1.5`) |
| Analogy | **Insaan ka Aadhaar / DNA** (device ki pehchan) | **Ghar ka postal address** (location) |

### 4.3 ARP: Address Resolution Protocol

**Ye kya hai?** Kisi device ko jab **IP address pata ho par MAC address nahi**, to **ARP** IP se MAC nikalta hai (**IP -> MAC**).

**Kyun zaroori hai?** Frame bhejne ke liye Data Link layer ko **destination MAC** chahiye, par upar ki layers sirf IP jaanti hain.

**Analogy:** Society mein announcement: "**Flat 205 wale kaun hain? Please apna naam batao!**" Flat 205 wala jawab deta hai, "Main hoon Raj".

**Kaise kaam karta hai (same network mein):**
1. Host A (`192.168.1.2`) ko Host B (`192.168.1.5`) ko data bhejna hai. A pehle apna **ARP cache** dekhta hai. Entry nahi mili.
2. A **ARP Request** **broadcast** karta hai (Dest MAC = `FF:FF:FF:FF:FF:FF`): "**Who has 192.168.1.5? Tell 192.168.1.2.**"
3. Network ke sab devices request padhte hain, par **sirf B** (jiska IP match hua) jawab deta hai.
4. B **ARP Reply (unicast)** bhejta hai A ko: "**192.168.1.5 is at BB:BB:BB:BB:BB:BB.**"
5. A **ARP cache** mein entry save karta hai (kuch der ke liye) aur frame bhej deta hai.

```
A --[ARP Req: who has 192.168.1.5?]--> (broadcast, sab ko)
A <--[ARP Reply: 192.168.1.5 is at BB:BB..]-- B (unicast)
```

**Alag network ka destination ho to?** A pehchanta hai ki B alag subnet mein hai (subnet mask se). A **default gateway (router) ke IP** ke liye ARP karta hai aur router ka MAC use karta hai. Frame ka **destination MAC = router ka MAC**, par **destination IP = B ka IP** (end-to-end).

**Important terms:**
- **ARP cache/table:** IP-MAC mappings ka temporary store. Command: `arp -a`.
- **Proxy ARP:** Router kisi aur network ke host ki taraf se ARP reply deta hai.
- **Gratuitous ARP:** Device **apna hi IP** ke liye ARP bhejta hai (IP conflict check, ya IP/MAC change announce karne ke liye).
- **ARP packet fields (idea):** Hardware type, protocol type, operation (**1 = request, 2 = reply**), sender MAC/IP, target MAC/IP.
- **Encapsulation:** ARP seedha **Ethernet frame** mein jaata hai (EtherType `0x0806`), IP packet mein nahi (isliye "Layer 2/3 ke beech").
- **Security issue:** ARP mein koi authentication nahi, isliye **ARP spoofing/poisoning** ho sakta hai (Part 9 mein detail).

### 4.4 RARP: Reverse ARP
- **MAC se IP** nikalta hai (**MAC -> IP**). Pehle **diskless workstations** use karte the jinhe boot time pe apna IP nahi pata hota.
- **Aaj obsolete**, replace ho chuka hai **BOOTP -> DHCP** se. Interview mein bas ye yaad rakho: "RARP: MAC se IP, DHCP ne replace kar diya."

| Point | ARP | RARP |
|---|---|---|
| Resolves | **IP -> MAC** | **MAC -> IP** |
| Status | Aaj bhi use | **Obsolete** (DHCP use hota hai) |

---

## 5. Medium Access Control (Multiple Access Protocols)

### 5.1 Ye kya hai? Kyun zaroori?
Shared medium (jaise ek hi cable ya wireless channel) pe **agar sab ek saath bolenge to collision** hoga aur data kharab. **MAC protocols** decide karte hain **kaun kab bhejega.**

**Analogy:** Ek **classroom**. Agar sab ek saath bolenge to kuch samajh nahi aayega. Rule chahiye: haath utha ke bolo (CSMA), ya teacher bulaye (polling), ya baari-baari (token).

```
Multiple Access Protocols
 |-- Random Access:  ALOHA (Pure, Slotted), CSMA, CSMA/CD, CSMA/CA
 |-- Controlled Access:  Polling, Token passing, Reservation
 |-- Channelization:  FDMA, TDMA, CDMA
```
(Controlled aur channelization sirf naam; random access sabse zyada puchha jaata hai.)

### 5.2 Pure ALOHA
- **Koi bhi station kabhi bhi frame bhej sakta hai.** Ack nahi aaya to **random time wait** karke dobara bhejta hai.
- Frame time = T. **Vulnerable time = 2T** (frame se T pehle aur T baad tak koi aur bheje to collision).
- Throughput: `S = G x e^(-2G)`, **Maximum S = 1/(2e) = 0.184 (18.4%)** at **G = 0.5**.
  - G = average frames per frame-time (offered load, retransmissions sahit).

### 5.3 Slotted ALOHA
- Time ko **slots (size = T)** mein baantte hain. **Station sirf slot ke start pe** bhej sakta hai.
- **Vulnerable time = T** (aadha).
- Throughput: `S = G x e^(-G)`, **Maximum S = 1/e = 0.368 (36.8%)** at **G = 1**.

| Point | Pure ALOHA | Slotted ALOHA |
|---|---|---|
| Time | Continuous | **Slots** (sync chahiye) |
| Vulnerable time | **2T** | **T** |
| Throughput | `G e^(-2G)` | `G e^(-G)` |
| **Max efficiency** | **18.4% (G = 0.5)** | **36.8% (G = 1)** |

### 5.4 CSMA: Carrier Sense Multiple Access
**"Listen before talk":** bhejne se pehle channel **sense** karo; busy hai to mat bhejo. Isse collisions **kam** hote hain, **khatam nahi** (propagation delay ki wajah se do stations ek saath idle dekh sakte hain).

| Variant | Kaise |
|---|---|
| **1-persistent** | Channel busy to sensing jaari rakho; **idle hote hi turant (prob. 1) bhejo.** (Ethernet isi jaisa) |
| **Non-persistent** | Busy to **random time wait**, phir dobara sense. Collision kam, delay zyada |
| **p-persistent** | Idle hai to **probability p** se bhejo, (1-p) se agle slot tak ruko (slotted channels) |

### 5.5 CSMA/CD: Collision Detection (Wired Ethernet, half-duplex)

**Idea: "Listen before talk, aur talk karte waqt bhi listen."**

**Steps:**
1. Channel **sense** karo. Idle to transmit shuru.
2. Transmit karte waqt **collision detect** karte raho (signal level unusually high).
3. Collision hua to: **turant rukk jao**, **jam signal** bhejo (sab ko collision batane ke liye, ~32 bits; kuch books 48), phir **Binary Exponential Backoff**.
4. **Binary Exponential Backoff:** n-th collision ke baad **K ko {0, 1, ..., 2^n - 1}** mein se random chuno, aur **K x (slot time)** wait karo, phir retry. (n ki upar limit 10, aur **16 attempts ke baad give up.**)

**Minimum frame size condition (BAHUT IMPORTANT):**
Sender ko collision tabhi pata chal sakta hai jab wo **abhi bhi transmit kar raha ho.** Worst case mein signal ko end tak jaane aur collision ka signal wapas aane mein **2 x Tp** lagta hai. Isliye:

```
Tt >= 2 x Tp
Minimum frame size (bits) = 2 x Tp x Bandwidth
```
- **Ethernet:** 10 Mbps, **slot time = 51.2 us = 512 bit times** -> **Min frame = 512 bits = 64 bytes.** (Chhota data ho to **padding**.)
- Fast Ethernet (100 Mbps) mein min frame wahi 64 bytes, isliye max network diameter chhota (kyunki Tt 10x kam).

> **Aaj kal:** Modern **switched full-duplex Ethernet** mein collisions hote hi nahi (har port separate link), isliye **CSMA/CD zaroori nahi**, par frame format wahi chalta hai.

### 5.6 CSMA/CA: Collision Avoidance (Wi-Fi, 802.11)

**Kyun CD kaam nahi karta wireless mein?**
- Transmit karte waqt apna signal bahut strong hota hai, isliye **collision detect karna mushkil** (half-duplex radio).
- **Hidden terminal problem:** A aur C, dono B ko sun sakte hain par ek dusre ko nahi. Dono B ko bhejenge to B pe collision, par A/C ko pata nahi.

```
  A ------> B <------ C        (A aur C ek dusre ki range mein nahi: HIDDEN terminals)
```

**Steps (CSMA/CA):**
1. Channel **sense** karo. **DIFS** time tak idle hai to aage badho.
2. **Random backoff** counter chuno aur slot-by-slot ghatao (channel busy ho to counter **pause**).
3. Counter 0 hone par frame bhejo.
4. Receiver sahi frame par **SIFS** baad **ACK** bhejta hai. **ACK nahi mila** = collision maana jaata hai -> **contention window double** karke retry.
5. **(Optional) RTS/CTS:** Sender **RTS (Request To Send)** bhejta hai, AP **CTS (Clear To Send)** broadcast karta hai. Baaki stations CTS sunke **NAV (Network Allocation Vector)** set karke chup ho jaate hain -> hidden terminal problem solve.

### 5.7 CSMA/CD vs CSMA/CA

| Point | CSMA/CD | CSMA/CA |
|---|---|---|
| Full form | Collision **Detection** | Collision **Avoidance** |
| Network | **Wired** (Ethernet, half-duplex) | **Wireless** (Wi-Fi 802.11) |
| Collision | Hone ke baad detect karke handle | **Hone se pehle** avoid karne ki koshish |
| Detection method | Signal strength check | **ACK** ka na aana |
| Special tools | Jam signal, binary backoff | **IFS, random backoff, RTS/CTS, ACK, NAV** |
| Hidden terminal | Nahi | Haan (RTS/CTS se solve) |

### 5.8 Controlled Access (sirf naam)
- **Polling:** Master station baari-baari se poochta hai "kisi ko bhejna hai?".
- **Token passing:** **Token** jiske paas wo bhej sakta hai (Token Ring).
- **Reservation:** Pehle slot reserve, phir data.

---

## 6. Ethernet (IEEE 802.3)

### 6.1 Ye kya hai?
**Ethernet** LAN ka sabse popular wired technology hai, jo **Physical + Data Link** layers define karta hai.

### 6.2 Ethernet standards (naam yaad rakho)

| Name | Speed | Medium | Max segment |
|---|---|---|---|
| 10Base5 | 10 Mbps | Thick coax | 500 m |
| 10Base2 | 10 Mbps | Thin coax | 185 m |
| **10Base-T** | 10 Mbps | UTP (star, hub) | 100 m |
| **100Base-TX** (Fast Ethernet) | 100 Mbps | Cat5 UTP | 100 m |
| **1000Base-T** (Gigabit) | 1 Gbps | Cat5e/6 UTP | 100 m |
| 1000Base-SX/LX | 1 Gbps | Fiber | hundreds of m to km |
| 10GBase-T / fiber | 10 Gbps | Cat6a / fiber | 100 m / long |

(Naam ka matlab: **speed + Base(band) + medium**; "T" = Twisted pair.)

### 6.3 Ethernet Frame Format (IEEE 802.3)

```
+----------+-----+---------+---------+--------+-------------+-----+
| Preamble | SFD | Dest MAC| Src MAC | Type/  |    Data     | FCS |
|  7 bytes | 1 B |  6 B    |  6 B    | Length |  (Payload)  | 4 B |
|          |     |         |         |  2 B   | 46 - 1500 B |     |
+----------+-----+---------+---------+--------+-------------+-----+
|<- sync ->|     |<------- Frame (64 to 1518 bytes) --------->|
```

| Field | Size | Kaam |
|---|---|---|
| **Preamble** | 7 bytes (`10101010` x 7) | Receiver ki clock sync |
| **SFD** (Start Frame Delimiter) | 1 byte (`10101011`) | Frame shuru hone ka signal |
| **Destination MAC** | 6 bytes | Receiver ka MAC |
| **Source MAC** | 6 bytes | Sender ka MAC |
| **Type / Length** | 2 bytes | **Ethernet II:** upar ka protocol (`0x0800` = IPv4, `0x0806` = ARP, `0x86DD` = IPv6). **802.3:** data length. Value >= 1536 (`0x0600`) = Type |
| **Data (Payload)** | **46 to 1500 bytes** | Upar ke layer ka packet (e.g., IP) |
| **FCS (CRC-32)** | 4 bytes | Error detection |

- **Header = 14 bytes** (6 + 6 + 2), **FCS = 4 bytes** -> **overhead = 18 bytes.**
- **Min frame = 64 bytes** (14 + 46 + 4), **Max frame = 1518 bytes** (14 + 1500 + 4). Preamble + SFD (8 bytes) ko count nahi karte.
- **MTU = 1500 bytes** (max payload). **Min payload = 46 bytes** (chhota data ho to **padding** hota hai).
- **VLAN-tagged frame** mein 4 bytes extra: max **1522 bytes**.
- **Jumbo frames:** ~9000 bytes payload (data centers mein, non-standard par common).
- **Inter-Frame Gap (IFG):** 12 bytes (96 bit times) frames ke beech ka gap.

---

## 7. Switch (Layer 2)

### 7.1 Ye kya hai?
Switch ek **Layer 2 device** hai jo **MAC address** dekh ke frame ko **sirf sahi port pe** bhejta hai. Ye **MAC address table (CAM table)** maintain karta hai.

### 7.2 Analogy
Hub = **sab ko chilla ke bolna.** Switch = **ek smart receptionist** jo jaanta hai kaun sa banda kis cabin (port) mein baitha hai aur seedha wahin le jaata hai.

### 7.3 Switch ke teen kaam: Learning, Forwarding, Flooding

1. **Learning:** Frame jis port pe aaya, uska **source MAC** us port se link karke table mein save (`MAC -> Port`).
2. **Forwarding:** **Destination MAC table mein mila** -> frame **sirf us port** pe bhejo. (Agar dest usi port pe hai jahan se aaya, to **filter/drop**.)
3. **Flooding:** Destination MAC **unknown hai** (ya **broadcast/multicast**) -> **incoming port ko chhodkar baaki sab ports** pe bhejo.
- **Aging:** Table ki entry kuch der (default ~300 s, device-dependent) activity na ho to **delete** ho jaati hai.

### 7.4 Worked Example (4 ports, table shuru mein khaali)
Hosts: A (port 1), B (port 2), C (port 3), D (port 4).

| # | Frame | Switch kya karta hai | Table ke baad |
|---|---|---|---|
| 1 | A -> B | A learn (port 1); B unknown -> **flood** ports 2, 3, 4 | A:1 |
| 2 | B -> A | B learn (port 2); A known -> **forward sirf port 1** | A:1, B:2 |
| 3 | C -> A | C learn (port 3); A known -> forward port 1 | A:1, B:2, C:3 |
| 4 | A -> C | A known, C known -> forward **sirf port 3** | same |
| 5 | D -> Broadcast (FF:FF...) | D learn (port 4); broadcast -> **flood** ports 1, 2, 3 | A:1, B:2, C:3, D:4 |

### 7.5 Switching Modes

| Mode | Kaise | Latency | Error frames |
|---|---|---|---|
| **Store-and-Forward** | Poora frame receive, **FCS check**, phir forward | High | **Filter** karta hai |
| **Cut-Through** | Sirf destination MAC (first 6 bytes) padhke forward shuru | **Lowest** | Error wale bhi forward ho sakte hain |
| **Fragment-Free** | Pehle **64 bytes** check (collision fragments filter) phir forward | Medium | Kuch filter |

### 7.6 Domains
- Switch ka **har port ek alag collision domain.** (Isliye modern LAN mein collisions nahi.)
- Saare ports **ek hi broadcast domain** (jab tak **VLAN** na ho). **Router** broadcast domain todta hai.

### 7.7 Hub vs Bridge vs Switch (bahut puchha jaata hai)

| Point | Hub | Bridge | Switch |
|---|---|---|---|
| Layer | 1 | 2 | 2 |
| Ports | Multi | Usually 2 | **Multi (many)** |
| Intelligence | Nahi (broadcast) | MAC table | MAC table |
| Implementation | Hardware, dumb | **Software** based | **Hardware (ASIC)**, fast |
| Collision domain | **Ek (sab)** | Per port | **Per port** |
| Duplex | Half | Half | **Full possible** |
| Frame error check | Nahi | Haan | Haan (store-and-forward mode) |
| Speed | Slow | Medium | **Fast** |

> Simple yaad: **Switch = multi-port bridge**, hardware pe.

### 7.8 Loop ka khatra
Agar switches ke beech **redundant links (loop)** ho to broadcast frames **ghoomte rehte hain** -> **broadcast storm**, MAC table instability, network down. Iska solution **STP** hai.

---

## 8. VLAN (Virtual LAN)

### 8.1 Ye kya hai?
**VLAN** ek physical network ko **logically alag-alag broadcast domains** mein baant deta hai. Alag-alag VLAN ke devices (chahe same switch pe ho) **seedhe baat nahi kar sakte** (router/L3 chahiye).

### 8.2 Analogy
Ek hi **office building** mein **alag-alag floors/departments** (HR, Finance, IT) ke liye **alag intercom groups**. Physical wiring same, par announcement sirf apne group mein sunti hai.

### 8.3 Kyun zaroori hai?
- **Broadcast domain chhota** -> performance behtar.
- **Security** (departments alag).
- **Flexibility:** Physical location se independent grouping.
- Cost kam (alag switches nahi chahiye).

### 8.4 Kaise kaam karta hai?
- **Access port:** Ek hi VLAN ka end-device (PC) jodta hai. Frame untagged.
- **Trunk port:** **Do switches ke beech (ya switch-router)** jo **multiple VLANs ka traffic** le jaata hai. Frames pe **VLAN tag** lagta hai.
- **IEEE 802.1Q tagging:** Ethernet frame mein **4-byte tag** (source MAC ke baad) jodte hain:
```
| TPID (16 bit, 0x8100) | PCP (3 bit, priority) | DEI (1 bit) | VLAN ID (12 bit) |
```
- **VLAN ID 12 bit** -> 4096 values, par **0 aur 4095 reserved**, to **4094 usable VLANs** (1 to 4094).
- **Inter-VLAN communication:** **Router (router-on-a-stick)** ya **Layer-3 switch** se.

---

## 9. STP (Spanning Tree Protocol), brief

### 9.1 Ye kya hai?
**STP (IEEE 802.1D)** redundant links wale switched network mein **loop-free logical tree** banata hai, kuch ports ko **block** karke. Link fail ho to blocked port activate ho jaata hai.

### 9.2 Analogy
Shehar mein **do raaste** hain ek jagah jaane ke liye. Agar dono pe gaadiyan ghoomti rahengi to jam. Isliye **ek raasta band** (blocked), aur doosra chalu. Jab pehla toote tab band wala khol dete hain.

### 9.3 Kaise kaam karta hai? (concept)
1. **Root Bridge election:** Sab switches **BPDU** (Bridge Protocol Data Unit) frames exchange karte hain. **Sabse chhota Bridge ID** (= priority (default 32768) + MAC address) wala **Root Bridge** banta hai.
2. **Root Port:** Har non-root switch pe wo port jisse **Root Bridge tak path cost sabse kam** ho.
3. **Designated Port:** Har segment pe wo port jo us segment ko **Root tak sabse kam cost** se jodta hai.
4. Baaki ports **Blocked**. (Blocked port data forward nahi karta, par BPDU sunta hai.)

**Port states (classic STP):** Blocking -> Listening -> Learning -> Forwarding (convergence ~30 to 50 s). **RSTP (802.1w)** isse bahut tez (kuch seconds) converge karta hai.

**Path cost (classic):** 10 Mbps = 100, 100 Mbps = 19, 1 Gbps = 4, 10 Gbps = 2 (kam cost = behtar).

---

## 10. Numericals (Solved)

### Numerical 1: Stop-and-Wait efficiency
**Q.** Bandwidth 1 Mbps, frame size 1000 bytes, propagation delay (one-way) 20 ms. Efficiency aur throughput? (ACK ka Tt ignore karo.)

**Solution:**
- Frame = 1000 x 8 = 8000 bits -> **Tt = 8000 / 10^6 = 8 ms**
- **Tp = 20 ms** -> a = Tp / Tt = 20 / 8 = 2.5
- Cycle time = Tt + 2Tp = 8 + 40 = **48 ms**
- **Efficiency = Tt / (Tt + 2Tp) = 8 / 48 = 0.1667 = 16.67%** (check: 1 / (1 + 2 x 2.5) = 1/6 ✓)
- **Throughput = 0.1667 x 1 Mbps = 166.67 kbps** (check: 8000 bits / 48 ms = 166,667 bps ✓)

### Numerical 2: Sliding window efficiency aur optimal window
**Q.** Upar wali link pe sliding window N = 4 use karte hain. (a) Efficiency? (b) 100% utilization ke liye minimum window size? (c) Us window ke liye sequence bits (GBN aur SR)?

**Solution:**
- (a) Efficiency = N x Tt / (Tt + 2Tp) = 4 x 8 / 48 = 32 / 48 = **0.667 = 66.67%**; Throughput = **666.7 kbps**
- (b) N >= 1 + 2a = 1 + 2 x 2.5 = **6 frames** (check: 6 x 8 = 48 ms = cycle time ✓, efficiency 100%)
- (c) N = 6:
  - **GBN:** N + 1 = 7 <= 2^k -> k = 3 (2^3 = 8) -> **3 bits**
  - **SR:** 2N = 12 <= 2^k -> k = 4 (2^4 = 16) -> **4 bits**

### Numerical 3: GBN vs SR retransmissions
**Q.** Sender frames 0 se 7 bhejta hai. Frame 3 lost hota hai (baaki sab theek, ACKs theek). GBN aur SR mein kitne frames total transmit honge?

**Solution:**
- **GBN:** Pehle 8 frames bheje. Receiver 3 ke baad ke 4, 5, 6, 7 discard karta hai. Timeout pe sender **3, 4, 5, 6, 7 = 5 frames** dobara bhejta hai. **Total = 8 + 5 = 13.**
- **SR:** Receiver 4, 5, 6, 7 buffer kar leta hai. Sender sirf **3** dobara bhejta hai. **Total = 8 + 1 = 9.**

### Numerical 4: Max window size
**Q.** 4-bit sequence numbers. GBN aur SR mein max window size?

**Solution:**
- **GBN:** 2^4 - 1 = **15**
- **SR:** 2^(4-1) = 2^3 = **8**

### Numerical 5: ALOHA throughput
**Q.** 1 Mbps channel, frame size 1000 bits (T = 1 ms). (a) Pure ALOHA max throughput (frames/sec)? (b) Slotted ALOHA max? (c) G = 0.5 pe dono ka S?

**Solution:**
- T = 1000 / 10^6 = 1 ms. Max possible = 1000 frames/s.
- (a) Pure max S = 1/(2e) = **0.184** -> 0.184 x 1000 = **~184 frames/s** (= ~184 kbps)
- (b) Slotted max S = 1/e = **0.368** -> **~368 frames/s** (= ~368 kbps)
- (c) G = 0.5: 
  - Pure: S = 0.5 x e^(-2 x 0.5) = 0.5 x e^(-1) = 0.5 x 0.3679 = **0.184**
  - Slotted: S = 0.5 x e^(-0.5) = 0.5 x 0.6065 = **0.303**

### Numerical 6: CSMA/CD minimum frame size
**Q.** (a) 10 Mbps Ethernet, end-to-end propagation delay Tp = 25.6 us. Min frame size? (b) 100 Mbps LAN, 1 km cable (one-way), v = 2 x 10^8 m/s. Min frame size?

**Solution:**
- (a) Min frame = 2 x Tp x B = 2 x 25.6 x 10^-6 x 10 x 10^6 = **512 bits = 64 bytes** (Ethernet ka famous number ✓)
- (b) Tp = 1000 / (2 x 10^8) = 5 x 10^-6 s = 5 us. 2Tp = 10 us.
  Min frame = 10 x 10^-6 x 100 x 10^6 = **1000 bits = 125 bytes**

### Numerical 7: Ethernet efficiency aur padding
**Q.** (a) 1500-byte payload ka frame size aur efficiency (i) sirf frame ke hisaab se, (ii) preamble + SFD + IFG ke saath? (b) 20-byte payload ke liye frame size aur padding?

**Solution:**
- (a) Frame = 1500 + 18 = **1518 bytes**. 
  - (i) Efficiency = 1500 / 1518 = **98.81%**
  - (ii) Wire pe total = 1518 + 8 (preamble+SFD) + 12 (IFG) = **1538 bytes**; Efficiency = 1500 / 1538 = **97.53%**
- (b) Min payload = 46 -> **Padding = 46 - 20 = 26 bytes**. Frame = 46 + 18 = **64 bytes.**

### Numerical 8: MAC address padhna
**Q.** MAC `00:1A:2B:3C:4D:5E`: vendor part? NIC part? Unicast ya multicast? Aur `01:00:5E:00:00:FB` kya hai?

**Solution:**
- **OUI (vendor)** = `00:1A:2B`; **NIC-specific** = `3C:4D:5E`.
- First byte `00` = `0000 0000`. **LSB = 0** -> **unicast**. Next bit (U/L) = 0 -> **globally unique.**
- `01:00:5E:00:00:FB`: first byte `01` = `0000 0001`, **LSB = 1** -> **multicast** (ye IPv4 multicast ka MAC range `01:00:5E...` hai).

### Numerical 9: VLAN count aur tagged frame size
**Q.** 802.1Q mein usable VLANs kitne? Max tagged Ethernet frame size?

**Solution:**
- VLAN ID = 12 bits -> 2^12 = 4096; 0 aur 4095 reserved -> **4094 usable.**
- Tagged max frame = 1518 + 4 = **1522 bytes.**

### Practice Problems (answers neeche)

1. Stop-and-Wait: frame 500 bytes, 2 Mbps, Tp = 10 ms. Efficiency aur throughput?
2. Upar wali link pe window N = 5. Efficiency? 100% ke liye minimum window?
3. GBN mein window 15 ke liye sequence bits? SR mein window 15 ke liye?
4. Frames 0 se 9 bheje, frame 5 lost. GBN aur SR mein kitne frames retransmit honge (sirf retransmit)?
5. Pure aur slotted ALOHA, G = 1. Throughput S?
6. 1 Gbps, cable 200 m, v = 2 x 10^8 m/s. CSMA/CD min frame size?
7. Ethernet mein 30-byte payload. Padding kitni, frame size kitna?
8. Link 1 Mbps, frame 1000 bits, one-way Tp = 20 ms. 100% utilization ke liye window? GBN aur SR ke sequence bits?
9. MAC `01:80:C2:00:00:00` unicast ya multicast?
10. Kya VLAN ID 4095 usable hai?

**Answers:**
1. L = 4000 bits, Tt = 4000 / (2 x 10^6) = 2 ms, 2Tp = 20 ms. Efficiency = 2 / (2 + 20) = 2 / 22 = **9.09%**; Throughput = 0.0909 x 2 Mbps = **~181.8 kbps**
2. a = 10 / 2 = 5; 1 + 2a = 11. Efficiency = 5 / 11 = **45.45%**. 100% ke liye **11 frames.**
3. GBN: N + 1 = 16 <= 2^k -> **k = 4**. SR: 2N = 30 <= 2^k -> **k = 5**.
4. **GBN:** 5, 6, 7, 8, 9 = **5 frames**. **SR:** sirf 5 = **1 frame**.
5. Pure: S = 1 x e^(-2) = **0.1353 (13.53%)**. Slotted: S = 1 x e^(-1) = **0.3679 (36.79%)**.
6. Tp = 200 / (2 x 10^8) = 1 us. 2Tp = 2 us. Min frame = 2 x 10^-6 x 10^9 = **2000 bits = 250 bytes**.
7. Padding = 46 - 30 = **16 bytes**. Frame = 46 + 18 = **64 bytes**.
8. Tt = 1000 / 10^6 = 1 ms, Tp = 20 ms, a = 20. N >= 1 + 2a = **41 frames**. GBN: 42 <= 2^k -> **k = 6** (64). SR: 82 <= 2^k -> **k = 7** (128).
9. First byte `01`, LSB = 1 -> **multicast** (ye STP BPDU ka destination address hai).
10. **Nahi**, 4095 (aur 0) reserved hai. Usable 1 se 4094.

---

## 11. Common Mistakes & Confusions

1. **Efficiency formula mein 2Tp bhoolna** (Stop-and-Wait: `Tt / (Tt + 2Tp)`, sirf `Tt/Tp` nahi).
2. **a = Tp / Tt** (ulta nahi). Aur `1 + 2a`, `1 + a` nahi.
3. **GBN window = 2^k** bol dena. Sahi **2^k - 1**. SR ka **2^(k-1)**.
4. **GBN mein receiver window** 1, aur SR mein N. Mix mat karo.
5. **Cumulative ACK (GBN)** vs **individual ACK (SR)**.
6. **ARP ko Layer 3** ya **Layer 2** pe confidently fix kar dena. Ye "L2/L3 ke beech" hai, ARP packet Ethernet frame mein jaata hai.
7. **ARP request unicast** bolna. ARP **request broadcast**, **reply unicast.**
8. **Switch ka broadcast domain** per port samajhna. Per port **collision domain**, broadcast domain ek (VLAN ke bina).
9. **CSMA/CD = wireless** samajhna. CD wired, CA wireless.
10. **Min Ethernet frame 64 bytes mein preamble gin lena.** Nahi, preamble/SFD (8 bytes) alag.
11. **MAC address end-to-end** samajhna. Sirf local hop.
12. **Pure ALOHA max 36.8% / Slotted 18.4%** ulta. Pure = **18.4%**, Slotted = **36.8%**.
13. **Switch learning mein destination MAC** se learn karna. Learning **source MAC** se hoti hai.

---

## 12. Interview Corner

### Frequently Asked Questions

| # | Question | Kitna frequently? |
|---|---|---|
| 1 | Stop-and-Wait vs Go-Back-N vs Selective Repeat | **Very frequent** |
| 2 | Flow control vs error control | **Very frequent** |
| 3 | ARP kya hai aur kaise kaam karta hai? | **Very frequent** |
| 4 | MAC address vs IP address | **Very frequent** |
| 5 | Hub vs Switch vs Bridge | **Very frequent** |
| 6 | Switch kaise MAC table learn karta hai? | **Very frequent** |
| 7 | CSMA/CD vs CSMA/CA | Frequent |
| 8 | Ethernet frame format, min/max size | Frequent |
| 9 | Pure vs Slotted ALOHA | Frequent |
| 10 | VLAN kya hai, kyun? | Frequent |
| 11 | Collision domain vs broadcast domain | Frequent |
| 12 | STP kyun chahiye? | Sometimes |
| 13 | Ethernet mein min frame size 64 bytes kyun? | Sometimes (tricky) |
| 14 | Hidden terminal problem | Sometimes |

### Model Answers

**Q1. Stop-and-Wait vs GBN vs SR?**
"Stop-and-Wait mein sender ek frame bhej ke ACK ka wait karta hai, isliye efficiency bahut kam hoti hai. Go-Back-N mein sender window N hai aur receiver window 1; ek frame lost ho to us frame se lekar aage ke saare frames dobara bhejne padte hain, aur ACK cumulative hota hai. Selective Repeat mein dono windows N hote hain, receiver out-of-order frames buffer karta hai aur sirf lost frame retransmit hota hai, isliye error-prone links pe sabse efficient hai par complex."

**Q2. Flow control vs error control?**
"Flow control ensure karta hai ki tez sender slow receiver ko overwhelm na kare, jaise sliding window se. Error control corrupted ya lost frames ko detect karke retransmit karta hai, ACK, timeout aur sequence numbers se, jise ARQ kehte hain."

**Q3. ARP?**
"ARP IP address se MAC address resolve karta hai. Host ARP request broadcast karta hai ki 'is IP ka owner kaun hai', aur owner apna MAC address ke saath unicast reply deta hai. Mapping ARP cache mein save hoti hai. Agar destination alag network mein ho to host default gateway ke IP ke liye ARP karta hai."

**Q4. MAC vs IP?**
"MAC 48-bit physical address hai jo NIC mein hota hai aur sirf local network mein kaam aata hai. IP logical address hai jo network location batata hai aur end-to-end kaam aata hai. IP badal sakta hai jab device network badle, MAC normally nahi badalta."

**Q5. Hub vs Switch vs Bridge?**
"Hub Layer 1 device hai, jo data saare ports pe broadcast karta hai aur poora ek collision domain hota hai. Bridge aur switch Layer 2 devices hain jo MAC table se frame sirf sahi port pe bhejte hain, aur har port alag collision domain hota hai. Switch essentially multi-port bridge hai jo hardware mein fast chalta hai."

**Q6. Switch MAC table kaise learn karta hai?**
"Switch har aane wale frame ka source MAC us port ke saath table mein save karta hai, ye learning hai. Forward karte waqt destination MAC table mein dekhta hai; mila to sirf us port pe bhejta hai, nahi mila ya broadcast hai to incoming port ke alawa sab ports pe flood karta hai. Purani entries aging time ke baad delete ho jaati hain."

**Q7. CSMA/CD vs CSMA/CA?**
"CSMA/CD wired half-duplex Ethernet mein use hota hai, jahan station transmit karte waqt collision detect karta hai, jam signal bhejta hai aur binary exponential backoff karta hai. CSMA/CA wireless mein use hota hai kyunki wahan collision detect karna mushkil hai; ye random backoff, ACK aur optional RTS/CTS se collisions ko pehle se avoid karne ki koshish karta hai."

**Q8. Ethernet frame?**
"Ethernet frame mein 7 byte preamble, 1 byte SFD, 6 byte destination MAC, 6 byte source MAC, 2 byte type/length, 46 se 1500 byte data aur 4 byte FCS (CRC-32) hota hai. Frame size 64 se 1518 bytes hota hai, preamble aur SFD ko chhodkar."

**Q9. Pure vs Slotted ALOHA?**
"Pure ALOHA mein station kabhi bhi bhej sakta hai, vulnerable time 2T hai aur max efficiency 18.4 percent hai. Slotted ALOHA mein sirf slot ke start pe bhej sakte hain, vulnerable time T hai aur max efficiency 36.8 percent hai."

**Q10. VLAN?**
"VLAN physical network ko logical broadcast domains mein baant deta hai. Isse broadcast traffic kam hota hai, security behtar hoti hai aur grouping physical location se independent ho jaati hai. Switches ke beech trunk links 802.1Q tag lagakar multiple VLANs ka traffic le jaate hain. Alag VLANs ke beech baat karne ke liye router ya Layer-3 switch chahiye."

**Q11. Collision domain vs broadcast domain?**
"Collision domain wo area hai jahan do devices ek saath bhejein to collision ho sakta hai; hub poora ek collision domain hai aur switch ka har port alag. Broadcast domain wo area hai jahan ek broadcast frame sab devices tak pahunchta hai; switch (bina VLAN) ek broadcast domain hai aur router har interface pe alag broadcast domain banata hai."

**Q12. STP kyun?**
"Redundant links se switched network mein loops ban sakte hain jo broadcast storm paida karte hain. STP root bridge elect karke ek loop-free tree banata hai aur extra ports ko block kar deta hai, aur link fail hone par blocked port activate ho jaata hai."

**Q13. Min frame size 64 bytes kyun?**
"CSMA/CD mein sender ko collision tabhi pata chal sakta hai jab wo abhi bhi transmit kar raha ho. Isliye transmission time kam se kam round-trip propagation delay jitna hona chahiye, yaani Tt >= 2Tp. 10 Mbps Ethernet ke liye ye 512 bits yaani 64 bytes aata hai."

**Q14. Hidden terminal problem?**
"Jab do wireless stations ek dusre ki range mein nahi hote par dono ek common receiver ki range mein hote hain, to dono ek saath bhej sakte hain aur receiver pe collision hota hai, par unhe pata nahi chalta. RTS/CTS isse solve karta hai."

### Cross-question Traps

1. **"Switch pe collision hota hai?"** Trap. **Sahi:** Har port alag collision domain aur full-duplex mein collision nahi hota. Par broadcast domain ek hi rehta hai.
2. **"Window size badhate jao to efficiency badhti jayegi?"** Trap. **Sahi:** `N >= 1 + 2a` pe efficiency **100% (cap)** ho jaati hai; usse zyada window badhane se koi faayda nahi.
3. **"ARP reply bhi broadcast hota hai?"** **Sahi:** Nahi, request broadcast, reply unicast.
4. **"Frame mein destination MAC kya hota hai jab packet dusre network ke host ke liye ho?"** **Sahi:** Default gateway (router) ka MAC; destination IP wahi rehta hai (end host ka).

---

## 13. MCQ Practice

**Q1.** Stop-and-Wait ki efficiency kya hai?
(a) Tt / Tp (b) Tt / (Tt + 2Tp) (c) 1 + 2a (d) (Tt + 2Tp) / Tt
**Ans: (b).**

**Q2.** GBN mein k-bit sequence number ke saath max sender window?
(a) 2^k (b) 2^k - 1 (c) 2^(k-1) (d) k
**Ans: (b).**

**Q3.** SR mein 3-bit sequence number ke saath max window?
(a) 8 (b) 7 (c) 4 (d) 3
**Ans: (c).** 2^(3-1) = 4.

**Q4.** Kaun sa protocol out-of-order frames ko buffer karta hai?
(a) Stop-and-Wait (b) Go-Back-N (c) Selective Repeat (d) ALOHA
**Ans: (c).**

**Q5.** ARP kya resolve karta hai?
(a) MAC to IP (b) IP to MAC (c) Domain to IP (d) Port to IP
**Ans: (b).**

**Q6.** Ethernet mein minimum frame size?
(a) 46 bytes (b) 64 bytes (c) 512 bytes (d) 1518 bytes
**Ans: (b).**

**Q7.** Pure ALOHA ki maximum throughput?
(a) 18.4% (b) 36.8% (c) 50% (d) 100%
**Ans: (a).**

**Q8.** Slotted ALOHA ka vulnerable time?
(a) T (b) 2T (c) T/2 (d) 4T
**Ans: (a).**

**Q9.** Wi-Fi kaun sa access method use karta hai?
(a) CSMA/CD (b) CSMA/CA (c) Token passing (d) Pure ALOHA
**Ans: (b).**

**Q10.** Ek 8-port switch mein kitne collision domains (har port pe ek device)?
(a) 1 (b) 2 (c) 8 (d) 16
**Ans: (c).**

**Q11.** Switch jab destination MAC unknown ho to kya karta hai?
(a) Drop (b) Flood (incoming port chhodkar) (c) Sirf router ko bhejta hai (d) ARP bhejta hai
**Ans: (b).**

**Q12.** 802.1Q mein VLAN ID kitne bits ka hota hai?
(a) 8 (b) 10 (c) 12 (d) 16
**Ans: (c).**

**Q13.** Stop-and-Wait: Tt = 1 ms, Tp = 4 ms. Efficiency?
(a) 11.1% (b) 20% (c) 25% (d) 50%
**Ans: (a).** 1 / (1 + 8) = 1/9 = 11.1%.

**Q14.** Broadcast MAC address?
(a) 00:00:00:00:00:00 (b) FF:FF:FF:FF:FF:FF (c) 11:11:11:11:11:11 (d) 255.255.255.255
**Ans: (b).**

**Q15.** Loop-free topology banane ke liye switches kaun sa protocol use karte hain?
(a) ARP (b) STP (c) DHCP (d) RIP
**Ans: (b).**

---

## 14. Quick Revision Cheat-Sheet

- **Flow control** (sender ko slow) vs **error control** (ACK/timeout/ARQ). **Stop-and-Wait:** `eff = Tt / (Tt + 2Tp) = 1 / (1 + 2a)`, `a = Tp / Tt`.
- **Sliding window:** `eff = N / (1 + 2a)` (max 1); **100% ke liye N >= 1 + 2a.** **GBN:** sender N, receiver 1, cumulative ACK, `N <= 2^k - 1`, lost ke baad sab resend. **SR:** sender N, receiver N, individual ACK, `N <= 2^(k-1)`, sirf lost resend.
- **MAC:** 48-bit, 24-bit OUI + 24-bit NIC, broadcast `FF:FF:FF:FF:FF:FF`, hop-to-hop. **ARP:** IP -> MAC, **request broadcast, reply unicast**, cache; RARP obsolete (DHCP).
- **ALOHA:** Pure `18.4%` (vulnerable 2T, G = 0.5), Slotted `36.8%` (vulnerable T, G = 1). **CSMA/CD** (wired): `Tt >= 2Tp`, min frame **64 bytes**, jam + binary backoff. **CSMA/CA** (Wi-Fi): backoff, ACK, RTS/CTS, hidden terminal.
- **Ethernet frame:** Preamble 7 + SFD 1 + Dst 6 + Src 6 + Type 2 + Data **46-1500** + FCS 4. Frame **64 to 1518**; overhead 18 bytes; MTU 1500.
- **Switch:** Learn (source MAC), Forward (known dest), Flood (unknown/broadcast); per-port **collision domain**, ek **broadcast domain** (VLAN ke bina). Hub (L1) < Bridge < Switch (L2, hardware).
- **VLAN:** logical broadcast domains, 802.1Q 4-byte tag, 12-bit ID -> **4094 usable**; inter-VLAN = router/L3 switch. **STP:** root bridge (lowest Bridge ID), block extra ports, loops/broadcast storm se bachata hai.

---

> **Part 4B complete.** Data Link Layer ka poora hissa ho gaya. Next: **Part 5A: IP Addressing I** (IPv4, classful addressing, private/public/special addresses, subnetting, CIDR, VLSM, supernetting, bahut saare solved numericals). Bolo **"next"**.
