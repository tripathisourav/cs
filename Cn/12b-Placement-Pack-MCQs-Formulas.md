# Part 12B: Placement Preparation Pack II (50 MCQs + Formula & Numerical Cheat-Sheet)

> Computer Networks for Placements | Hinglish notes | Part 12B of 18
> Is part mein: **50 most-repeated MCQs** (TCS NQT / Infosys / Wipro / Cognizant / Capgemini / Accenture style) answers aur short explanation ke saath, aur ek **complete formula & numerical cheat-sheet** (delays, Nyquist/Shannon, sliding window, CRC, Hamming, subnetting, fragmentation, TCP, security).
> **Kaise use karein:** Pehle MCQs bina answer dekhe solve karo (timer lagao: 50 questions = 30 minute). Phir galat wale topics ke Part par wapas jao. Cheat-sheet exam se ek raat pehle ek baar zaroor padho.
> Pichhla part (12A): top 50 interview Q&A, scenarios, confused concepts. Next (12C): 2-week revision plan aur answer-structuring tips.

---

## 1. 50 Most-Repeated MCQs

### Section A: Basics, Models, Physical Layer

**Q1.** OSI model mein routing kis layer ka kaam hai?
(a) Data Link (b) Network (c) Transport (d) Session
**Ans: (b).** Network layer (Layer 3) IP addressing aur routing karti hai.

**Q2.** Data Link layer ka PDU kya hai?
(a) Packet (b) Segment (c) Frame (d) Bit
**Ans: (c).** Frame.

**Q3.** Standard TCP/IP model mein kitni layers hain?
(a) 3 (b) 4 (c) 5 (d) 7
**Ans: (b).** Application, Transport, Internet, Network Access.

**Q4.** Kaun sa device Layer 2 par kaam karta hai?
(a) Hub (b) Repeater (c) Switch (d) Router
**Ans: (c).** Switch (hub/repeater L1, router L3).

**Q5.** Full mesh topology mein 8 nodes ke liye total links?
(a) 8 (b) 16 (c) 28 (d) 56
**Ans: (c).** n(n-1)/2 = 8 x 7 / 2 = 28.

**Q6.** Noiseless 4 kHz channel par binary signal ka max bit rate (Nyquist)?
(a) 4 kbps (b) 8 kbps (c) 16 kbps (d) 2 kbps
**Ans: (b).** 2 x 4000 x log2(2) = 8000 bps.

**Q7.** Bandwidth 1 kHz aur SNR = 255 (linear). Shannon capacity?
(a) 1 kbps (b) 2 kbps (c) 8 kbps (d) 255 kbps
**Ans: (c).** 1000 x log2(256) = 1000 x 8 = 8000 bps.

**Q8.** 1000-byte packet, 1 Mbps link par transmission delay?
(a) 1 ms (b) 8 ms (c) 80 ms (d) 125 ms
**Ans: (b).** 8000 bits / 10^6 = 8 ms.

**Q9.** Distance 2000 km, speed 2 x 10^8 m/s. Propagation delay?
(a) 1 ms (b) 10 ms (c) 100 ms (d) 2 ms
**Ans: (b).** 2 x 10^6 / 2 x 10^8 = 0.01 s.

**Q10.** Internet kaun si switching technique use karta hai?
(a) Circuit (b) Packet (c) Message (d) Frequency
**Ans: (b).** Packet switching (IP datagrams).

### Section B: Data Link Layer

**Q11.** Data `1011001` ka even parity bit?
(a) 0 (b) 1 (c) Depends (d) Invalid
**Ans: (a).** 1s = 4 (already even), parity bit 0.

**Q12.** 7 data bits ke liye Hamming code mein minimum parity bits?
(a) 3 (b) 4 (c) 5 (d) 7
**Ans: (b).** 2^r >= 7 + r + 1 -> r = 4.

**Q13.** Generator polynomial x^3 + x + 1 ke liye CRC mein data ke aage kitne zeros?
(a) 2 (b) 3 (c) 4 (d) 1
**Ans: (b).** Degree 3 -> 3 zeros (generator 4 bits).

**Q14.** Stop-and-Wait mein Tt = 1 ms, Tp = 4 ms. Efficiency?
(a) 11.1% (b) 20% (c) 25% (d) 50%
**Ans: (a).** 1 / (1 + 2 x 4) = 1/9 = 11.1%.

**Q15.** Go-Back-N mein 3-bit sequence number ke saath max sender window?
(a) 3 (b) 4 (c) 7 (d) 8
**Ans: (c).** 2^3 - 1 = 7.

**Q16.** Selective Repeat mein 4-bit sequence number ke saath max window?
(a) 4 (b) 8 (c) 15 (d) 16
**Ans: (b).** 2^(4-1) = 8.

**Q17.** Ethernet mein minimum frame size?
(a) 46 bytes (b) 64 bytes (c) 512 bytes (d) 1518 bytes
**Ans: (b).** 64 bytes (46 byte min payload + 18 overhead).

**Q18.** ARP kya resolve karta hai?
(a) MAC to IP (b) IP to MAC (c) Domain to IP (d) Port to IP
**Ans: (b).**

**Q19.** Pure ALOHA ki maximum efficiency?
(a) 18.4% (b) 36.8% (c) 50% (d) 100%
**Ans: (a).** Slotted ALOHA = 36.8%.

**Q20.** HDLC bit stuffing mein kitne consecutive 1s ke baad 0 insert hota hai?
(a) 4 (b) 5 (c) 6 (d) 7
**Ans: (b).**

### Section C: IP Addressing

**Q21.** `192.168.1.1` kaun si class mein hai?
(a) A (b) B (c) C (d) D
**Ans: (c).** 192-223 = Class C.

**Q22.** `/26` mein usable hosts?
(a) 30 (b) 62 (c) 64 (d) 126
**Ans: (b).** 2^6 - 2 = 62.

**Q23.** `200.1.1.130/26` ka network address?
(a) 200.1.1.0 (b) 200.1.1.64 (c) 200.1.1.128 (d) 200.1.1.192
**Ans: (c).** Block 64, 130 -> 128.

**Q24.** `10.1.1.1/8` ka directed broadcast?
(a) 10.1.1.255 (b) 10.1.255.255 (c) 10.255.255.255 (d) 255.255.255.255
**Ans: (c).**

**Q25.** Kaun sa IP private hai?
(a) 172.32.0.1 (b) 172.31.5.5 (c) 192.169.1.1 (d) 11.0.0.1
**Ans: (b).** Private range 172.16 - 172.31.

**Q26.** APIPA address range?
(a) 10.x.x.x (b) 127.x.x.x (c) 169.254.x.x (d) 192.168.x.x
**Ans: (c).** DHCP na milne par.

**Q27.** Ek subnet mein 30 hosts chahiye. Sahi mask?
(a) 255.255.255.192 (b) 255.255.255.224 (c) 255.255.255.240 (d) 255.255.255.248
**Ans: (b).** /27 -> 2^5 - 2 = 30.

**Q28.** DHCP kaun sa transport aur ports use karta hai?
(a) TCP 67/68 (b) UDP 67/68 (c) UDP 53 (d) TCP 80
**Ans: (b).**

**Q29.** IPv6 loopback address?
(a) :: (b) ::1 (c) fe80::1 (d) ff02::1
**Ans: (b).** (IPv6 address 128-bit hai.)

**Q30.** Kaun sa NAT type many-to-one (ports se) hota hai?
(a) Static NAT (b) Dynamic NAT (c) PAT (d) CIDR
**Ans: (c).** PAT/NAPT/overloading.

### Section D: Routing aur Transport

**Q31.** RIP ka max reachable hop count?
(a) 10 (b) 15 (c) 16 (d) 255
**Ans: (b).** 16 = unreachable.

**Q32.** OSPF kaun sa algorithm use karta hai?
(a) Bellman-Ford (b) Dijkstra (c) Kruskal (d) Prim
**Ans: (b).** Link state -> Dijkstra.

**Q33.** IPv4 header ka minimum size aur IHL value?
(a) 20 bytes, IHL 5 (b) 20 bytes, IHL 20 (c) 40 bytes, IHL 10 (d) 60 bytes, IHL 15
**Ans: (a).** Header = IHL x 4.

**Q34.** Total length 4000 (header 20) datagram, MTU 1500. Fragments?
(a) 2 (b) 3 (c) 4 (d) 5
**Ans: (b).** Data 3980 = 1480 + 1480 + 1020.

**Q35.** Aakhri fragment mein MF flag?
(a) 1 (b) 0 (c) DF (d) Koi nahi
**Ans: (b).**

**Q36.** TCP 3-way handshake ka sahi order?
(a) SYN, ACK, SYN-ACK (b) SYN, SYN-ACK, ACK (c) ACK, SYN, SYN-ACK (d) SYN-ACK, SYN, ACK
**Ans: (b).**

**Q37.** Segment `Seq = 500`, 100 bytes data. Receiver ka ACK number?
(a) 500 (b) 599 (c) 600 (d) 601
**Ans: (c).** Agla expected byte = 500 + 100.

**Q38.** TCP aur UDP ke minimum header sizes?
(a) 20 aur 8 (b) 8 aur 20 (c) 20 aur 20 (d) 16 aur 8
**Ans: (a).**

**Q39.** Slow start mein cwnd kaise badhta hai aur timeout par?
(a) Linear, half (b) Exponential, 1 MSS (c) Constant, 0 (d) Exponential, double
**Ans: (b).**

**Q40.** cwnd = 20 MSS par timeout. Naya ssthresh?
(a) 1 (b) 10 (c) 20 (d) 40
**Ans: (b).** cwnd/2 = 10, cwnd = 1.

### Section E: Application aur Security

**Q41.** Email server batane wala DNS record?
(a) A (b) NS (c) MX (d) PTR
**Ans: (c).**

**Q42.** HTTP status 404 ka matlab?
(a) Server error (b) Not Found (c) Forbidden (d) Moved permanently
**Ans: (b).**

**Q43.** HTTPS ka default port?
(a) 80 (b) 443 (c) 8080 (d) 21
**Ans: (b).**

**Q44.** IMAP ka default port?
(a) 25 (b) 110 (c) 143 (d) 993
**Ans: (c).** (993 = IMAPS.)

**Q45.** FTP control connection ka port?
(a) 20 (b) 21 (c) 22 (d) 23
**Ans: (b).** Data = 20.

**Q46.** SSH ka port?
(a) 22 (b) 23 (c) 25 (d) 53
**Ans: (a).** Telnet = 23.

**Q47.** Digital signature banane ke liye kaun si key?
(a) Sender ki public (b) Sender ki private (c) Receiver ki public (d) Receiver ki private
**Ans: (b).**

**Q48.** Kaun sa algorithm symmetric hai?
(a) RSA (b) AES (c) ECC (d) Diffie-Hellman
**Ans: (b).**

**Q49.** SYN flood attack kis security goal par hamla hai?
(a) Confidentiality (b) Integrity (c) Availability (d) Authenticity
**Ans: (c).**

**Q50.** WPA3 mein PSK ki jagah kaun sa handshake?
(a) TKIP (b) SAE (c) RC4 (d) CHAP
**Ans: (b).** SAE offline dictionary attack se bachata hai. (WEP = RC4.)

> **Score:** 45+ = bahut badhiya; 38-44 = achha, galat topics repeat karo; < 38 = jo Part galat hue unhe dobara padho (numericals practice karo).

---

## 2. Formula & Numerical Cheat-Sheet

### 2.1 Units aur constants (pehle yaad karo)
```
1 byte = 8 bits.     Kbps = 10^3 bps,  Mbps = 10^6,  Gbps = 10^9      (network mein decimal)
1 MB (file) = 8 Mb (megabits)         ms = 10^-3 s,  us = 10^-6 s
Speed of light c = 3 x 10^8 m/s       Cable/fiber mein ~ 2 x 10^8 m/s
```
**Rule:** Hamesha **bits aur seconds** mein convert karo, phir formula lagao. **Units likhna mat bhoolo.**

### 2.2 Delays (Part 1, 3)
```
Transmission delay  Tt = L (bits) / B (bps)
Propagation delay   Tp = d (m) / v (m/s)
Total latency       = Tt + Tp + Tqueue + Tprocess
RTT                 ~ 2 x Tp  (+ Tt)
a = Tp / Tt
Bandwidth-Delay Product  BDP = B x RTT       (link mein "in-flight" bits)
Bits on the link (one-way) = B x Tp
Store-and-forward (k links, n packets, P bits each, rate R):  Total = (k + n - 1) x P/R
Whole message (no split): k x M/R
```

### 2.3 Physical layer
```
Nyquist (noiseless):   C = 2 B log2(L)            L = signal levels
Shannon (noisy):       C = B log2(1 + SNR)        SNR linear = 10^(SNR_dB / 10)
SNR_dB = 10 log10(S/N)         dB = 10 log10(P2/P1)       3 dB ~ 2x, 10 dB = 10x, 20 dB = 100x
Dono diye ho to: CHHOTA wala answer (Shannon pehle, phir Nyquist se levels)
Bit rate = Baud rate x log2(L)
Sampling (Nyquist): fs >= 2 x fmax ;  PCM voice = 8000 samples/s x 8 bits = 64 kbps;  T1 = 24 x 64k + 8k = 1.544 Mbps
TDM output rate = sum of inputs ;  FDM bandwidth = sum of channels + (n-1) x guard band
```

### 2.4 Data link: errors (Part 4A)
**Parity:** 1s ki ginti even/odd. **Bit stuffing:** 5 ones ke baad 0 (hamesha).
**Checksum (n-bit words):** sab words add -> carry wapas add (wraparound) -> **complement** = checksum. Receiver: sum + checksum = **all 1s** (complement 0) to OK.
**CRC steps:**
1. Generator degree r (bits = r + 1). Data ke aage **r zeros** append.
2. **Modulo-2 (XOR) division**, leading 1 par XOR, 0 par bas shift.
3. **Remainder (r bits)** = CRC. Frame = data + CRC. Receiver: remainder **0** = OK.
- *Mini example:* data `100100`, gen `1101` -> `100100000 / 1101` -> CRC = **`001`**, frame `100100001`.

**Hamming steps (even parity):**
1. `2^r >= m + r + 1` (m = data bits). (m=4 -> r=3; m=7 -> r=4; m=8 -> r=4; m=11 -> r=4)
2. **Parity bits positions 1, 2, 4, 8...**; baaki data.
3. P1 checks positions with bit0 = 1 (1,3,5,7...), P2 bit1 (2,3,6,7...), P4 bit2 (4,5,6,7...).
4. Receiver syndrome `C4 C2 C1` (binary) = **galat bit ki position**; flip karo.
- *Mini example:* data `1011` -> codeword (pos 1..7) = **`0110011`**.

**Hamming distance:** XOR mein 1s. **Detect = d-1, Correct = floor((d-1)/2).** Standard Hamming d = 3.

### 2.5 Data link: flow control aur MAC (Part 4B)
```
a = Tp / Tt
Stop-and-Wait efficiency  = 1 / (1 + 2a)  = Tt / (Tt + 2Tp)
Sliding window efficiency = N / (1 + 2a)   (max 1)        100% ke liye  N >= 1 + 2a
Seq bits:   GBN:  N + 1 <= 2^k  (max window 2^k - 1)       SR:  2N <= 2^k  (max window 2^(k-1))
GBN: lost frame ke baad sab dobara;  SR: sirf lost frame
With loss prob p:  S&W (1-p)/(1+2a);  SR  N(1-p)/(1+2a);  GBN (1-p)/(1+2ap)   [N >= 1+2a]
Pure ALOHA:    S = G e^(-2G),  max 0.184 at G = 0.5     (vulnerable 2T)
Slotted ALOHA: S = G e^(-G),   max 0.368 at G = 1       (vulnerable T)
CSMA/CD:  Tt >= 2 Tp  ->  min frame (bits) = 2 x Tp x B       (10 Mbps Ethernet: 512 bits = 64 B)
Ethernet frame: 14 header + payload (46-1500) + 4 FCS  =  64 to 1518 B  ;  wire par +8 preamble +12 IFG
```

### 2.6 IP addressing aur subnetting (Part 5)
```
Hosts per subnet  = 2^h - 2         Subnets = 2^s         New prefix = old + s
Block size (interesting octet) = 256 - mask value
Network ID = IP AND Mask          Broadcast = next block - 1         Hosts = Network+1 ... Broadcast-1
CIDR block size = 2^(32 - n)       Start address block size se divisible
Supernet: contiguous + count power of 2 + aligned start;  prefix = old - log2(N)
```
**Subnetting 5-step method:** (1) interesting octet (2) block size = 256 - mask (3) IP kis block mein (4) network = block start, broadcast = next start - 1 (5) hosts +1 / -1, count 2^h - 2.
- *Mini example:* `192.168.1.130/26` -> block 64 -> **Network .128, Broadcast .191, hosts .129-.190 (62).**

**Mask table (last octet):** /25 = 128 (126 hosts), /26 = 192 (62), /27 = 224 (30), /28 = 240 (14), /29 = 248 (6), /30 = 252 (2).
**VLSM:** requirements **bade se chhote** sort -> har ek ke liye power-of-2 block (hosts + 2 <= block) -> start se allocate, alignment dekho.
**Classes:** A 1-126 (/8), B 128-191 (/16), C 192-223 (/24), D 224-239, E 240-255. **Private:** 10/8, 172.16/12, 192.168/16. **APIPA** 169.254/16. **Loopback** 127/8.
**IPv6:** 128-bit, `::` ek hi baar, /64 subnet = 2^64, /48 = 65,536 subnets, header 40 B. **EUI-64:** `FF:FE` + 7th bit flip.
**DHCP lease:** T1 = 50%, T2 = 87.5%. **Ping:** payload = MTU - 28.

### 2.7 Routing, header aur fragmentation (Part 6)
```
IPv4 header = IHL x 4 bytes (min 20, max 60).    Total Length = header + data.
Max data per fragment = floor((MTU - header)/8) x 8
Fragment Offset = (start byte of fragment's data) / 8
MF = 1 except last;  Total length (fragment) = data + 20;  Reassembly sirf destination
Original data = (last offset x 8) + last data
Number of fragments = ceil(data / max data per fragment)
```
- *Mini example:* total 4000, MTU 1500 -> data 3980 -> **1480, 1480, 1020**; offsets **0, 185, 370**; MF **1, 1, 0**; lengths **1500, 1500, 1040.**
- **Distance vector:** `D_x(y) = min over neighbors v { c(x,v) + D_v(y) }`; **RIP max 15, update 30 s, UDP 520.**
- **Dijkstra:** source 0, sabse chhota unvisited chuno, neighbors relax (`d[u] + w < d[v]`), repeat. Negative weights nahi.
- **OSPF cost** = 10^8 / bandwidth (bps) (ref 100 Mbps); path cost = sum. **TTL** har router -1; hops = initial TTL - received TTL.
- **Longest prefix match** = sabse lamba matching prefix.

### 2.8 Transport layer (Part 7)
```
UDP header 8 B (max payload 65,507);   TCP header 20-60 B (Data offset x 4);   MSS = MTU - 40 = 1460
Seq = pehle data byte;  ACK = agla expected byte;  SYN/FIN = 1 seq each
Handshake = 3 segments (1 RTT);  Termination = 4 segments;  TIME_WAIT = 2 x MSL
Flow control:  rwnd = RcvBuffer - (LastByteRcvd - LastByteRead);  window = min(cwnd, rwnd)
Throughput <= Window / RTT ;   Window for 100% >= BDP ;   Utilization = W x Tt / (Tt + RTT)
RTO = EstRTT + 4 x DevRTT ;  EstRTT = 0.875 Est + 0.125 Sample ;  DevRTT = 0.75 Dev + 0.25 |Sample - Est|
Slow start: cwnd double per RTT (1,2,4,8...), k RTT mein 2^k - 1 total segments
Congestion avoidance: +1 MSS per RTT.  Timeout: ssthresh = cwnd/2, cwnd = 1.  3 dup ACK: Reno cwnd = ssthresh
AIMD average throughput ~ 0.75 W / RTT (W = max window)
Seq wrap (32-bit): 2^32 bytes x 8 / link rate   (1 Gbps ~ 34.4 s)
```

### 2.9 Application layer / Web (Part 8)
```
DNS time (uncached) = client-resolver RTT + root + TLD + authoritative RTTs
Non-persistent HTTP: 2 RTT per object        Persistent (no pipelining): 1 RTT handshake + 1 RTT per object
Persistent + pipelining: 1 (handshake) + 1 (base) + 1 (all embedded) = 3 RTT
Parallel connections (non-persistent): base 2 RTT + embedded 2 RTT = 4 RTT
First response:  HTTP = 2 RTT;  HTTPS TLS1.2 = 4;  TLS1.3 = 3;  HTTP/3 = 2 (0-RTT = 1)   [DNS alag]
Cache: Avg delay = h x hit + (1-h) x miss ;  access-link traffic = (1-h) x total
Base64 size = x 4/3 ;  Reverse DNS: octets ulte + .in-addr.arpa ;  MX: kam number = high priority
Load balancing weighted RR: share = weight / sum(weights);  Availability (parallel) = 1 - (1-A)^n
```

### 2.10 Security (Part 9)
```
Symmetric keys for n users = n(n-1)/2 ;   Asymmetric = 2n
Diffie-Hellman: A = g^a mod p, B = g^b mod p, shared s = B^a mod p = A^b mod p
RSA: n = p x q, phi = (p-1)(q-1), e x d = 1 mod phi, c = m^e mod n, m = c^d mod n
Hash hex length = bits / 4 :  MD5 32, SHA-1 40, SHA-256 64, SHA-512 128 ;  birthday collision ~ 2^(n/2)
Keyspace = (charset size)^(length) ;  Time = keyspace / guesses per second
Amplification factor = response size / request size ;  Victim traffic = attacker rate x factor
Encrypt for Bob: Bob PUBLIC | Sign: Alice PRIVATE | Decrypt: Bob PRIVATE | Verify: Alice PUBLIC
```

### 2.11 Wireless / Cloud
```
Wavelength = c / f   (2.4 GHz = 12.5 cm, 5 GHz = 6 cm)       Bluetooth hop = 1/1600 s = 625 us
Cellular capacity C = M x S  (S = channels, M = clusters) ;  channels per cell = S / N
Cloud subnet (AWS): usable = 2^h - 5 ;   Gigabit TCP goodput ~ 1460/1538 x 1 Gbps = ~949 Mbps
```

---

## 3. Calculation Traps (exam mein yahan marks katte hain)

1. **MB vs Mb:** File MB mein, bandwidth Mbps mein. **x 8** karna mat bhoolo.
2. **Hosts = 2^h - 2**, aur subnets 2^s (modern). Question ka convention dekho.
3. **Block size = 256 - mask value**, broadcast = **next block - 1.**
4. **Efficiency formulas mein 2Tp** (RTT), sirf Tp nahi. **a = Tp/Tt.**
5. **Shannon mein SNR linear**, dB nahi. **Pehle 10^(dB/10).**
6. **Nyquist vs Shannon:** dono diye ho to **chhota.**
7. **Fragment data 8 ka multiple** (jaise MTU 576 -> 552). **Offset 8-byte units** mein. **Fragment total length = data + 20.**
8. **Refragmentation mein original MF = 1** to sab sub-fragments mein MF = 1.
9. **ACK = last byte + 1.** **SYN/FIN 1 seq** lete hain.
10. **CRC mein pehle r zeros append**, XOR (borrow nahi).
11. **Hamming syndrome order `C4 C2 C1`.** Parity bits 1, 2, 4, 8.
12. **Window size bytes mein (TCP)**, frames mein (data link protocols). GBN max = 2^k - 1, SR = 2^(k-1).
13. **Ping payload = MTU - 28**, TCP **MSS = MTU - 40.**
14. **Page load:** non-persistent = **2 RTT** per object, persistent = **1 RTT** per object (+ 1 handshake).
15. **Cache hit ratio** se sirf **access-link traffic** ghatta hai, LAN traffic nahi.
16. **Delays ki units** (ms vs us) aur **km to m** conversion.
17. **Reverse DNS** octets **ulte.** **MX kam number = high priority.**
18. **DHCP T1 = 50%, T2 = 87.5%** (lease ka).

---

> **Part 12B complete.** Next: **Part 12C: Placement Pack III** (realistic 2-week CN revision plan, interview/written-test strategy, answer-structuring tips, aur last-day checklist). Ye **aakhri part** hai. Bolo **"next"**.
