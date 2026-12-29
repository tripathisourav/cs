# Part 7A: Transport Layer I (Ports, UDP, TCP Basics, Handshake, Flow & Error Control)

> Computer Networks for Placements | Hinglish notes | Part 7A of 18
> Is part mein: Transport layer ka role, ports aur sockets, multiplexing/demultiplexing, UDP (header, use cases), TCP (header, sequence/ack numbers, 3-way handshake, 4-way termination, flow control, error control, retransmission, RTT/RTO), TCP vs UDP comparison, solved numericals.
> Next (7B): TCP congestion control (slow start, congestion avoidance, fast retransmit/recovery), TCP states, SYN flood, window/throughput numericals, socket programming (Python/C).

---

## 1. Transport Layer: Role

### 1.1 Ye kya hai?
**Transport Layer (OSI Layer 4)** **end-to-end, process-to-process** communication deti hai. Network layer (IP) sirf **host se host** tak packet pahunchata hai. Transport layer batati hai **host ke andar kaunsi application (process)** ko data dena hai, aur (TCP mein) ye bhi ensure karti hai ki data **reliable aur ordered** pahunche.

### 1.2 Real-life analogy
**Apartment building mein courier:** IP = **building ka address** (host tak pahunchana). Transport layer = **flat number + watchman** (kaunse flat/resident ko parcel dena hai, aur parcel aaya ya nahi uski receipt).

### 1.3 Kyun zaroori hai?
- Ek computer par **kai applications ek saath** network use karti hain (browser, Spotify, Zoom). IP address se sirf computer pata chalta hai, **kaunsi app** ko data dena hai ye **port number** se pata chalta hai.
- IP **unreliable** hai (packet drop, duplicate, out-of-order). Transport layer (TCP) isko **reliable** banati hai.

### 1.4 Transport layer ke main kaam

| Kaam | Matlab |
|---|---|
| **Process-to-process delivery** | Port numbers se sahi application tak |
| **Segmentation & reassembly** | Bada data chhote segments mein todna, receiver pe jodna |
| **Multiplexing / Demultiplexing** | Kai apps ka data ek hi network pipe se bhejna / receiver pe sahi app ko dena |
| **Reliability** (TCP) | ACK, retransmission, ordering |
| **Flow control** (TCP) | Receiver ko overwhelm na karna |
| **Congestion control** (TCP) | Network ko overwhelm na karna |
| **Connection management** (TCP) | Setup aur teardown |

### 1.5 Connection-oriented vs Connectionless

| Point | Connection-oriented (TCP) | Connectionless (UDP) |
|---|---|---|
| Setup | **Pehle handshake**, phir data | **Seedha data**, koi setup nahi |
| Analogy | **Phone call** (pehle number lagao) | **Postcard / SMS** (bhej do) |
| Reliability | Haan | Nahi |
| State | Dono taraf **connection state** | Koi state nahi |

---

## 2. Ports aur Sockets

### 2.1 Port number
- **16-bit number** (0 se 65,535, total **65,536 ports**). Ye batata hai host ke andar **kaunsi application/service.**
- **Port ranges (IANA):**

| Range | Naam | Kaam |
|---|---|---|
| **0 - 1023** | **Well-known ports** | Standard services (HTTP, SSH, DNS...) |
| **1024 - 49151** | **Registered ports** | Applications (MySQL 3306, RDP 3389...) |
| **49152 - 65535** | **Dynamic / Ephemeral / Private** | Client apps ko temporary source port (OS ke hisaab se range thodi alag ho sakti hai, jaise Linux default ~32768-60999) |

### 2.2 Common ports (INTERVIEW aur MCQ ke liye zaroor yaad karo)

| Port | Protocol | Transport |
|---|---|---|
| 20 / 21 | FTP (data / control) | TCP |
| 22 | SSH (aur SFTP) | TCP |
| 23 | Telnet | TCP |
| 25 | SMTP | TCP |
| **53** | **DNS** | **UDP (mostly), TCP (large/zone transfer)** |
| 67 / 68 | DHCP (server / client) | UDP |
| 69 | TFTP | UDP |
| **80** | **HTTP** | TCP |
| 110 | POP3 | TCP |
| 123 | NTP | UDP |
| 143 | IMAP | TCP |
| 161 / 162 | SNMP (agent / trap) | UDP |
| 179 | BGP | TCP |
| 443 | **HTTPS** | TCP (HTTP/3 = UDP/QUIC) |
| 520 | RIP | UDP |
| 587 | SMTP (submission) | TCP |
| 993 / 995 | IMAPS / POP3S | TCP |
| 3306 | MySQL | TCP |
| 3389 | RDP | TCP |
| 5432 | PostgreSQL | TCP |

### 2.3 Socket
- **Socket = IP address + Port number** (e.g., `192.168.1.25:51234`). Communication ka **endpoint.**
- Ek **TCP connection** ko **4 cheezein (4-tuple)** uniquely pehchanti hain:
  `(Source IP, Source Port, Destination IP, Destination Port)` (protocol ke saath 5-tuple).
- Isliye ek hi server port 80 par **hazaron clients** connect ho sakte hain (har ek ka source IP/port alag).

### 2.4 Multiplexing aur Demultiplexing
- **Multiplexing (sender):** Kai applications ka data **segments** mein, har ek mein **source/destination port** laga ke, network layer ko dena.
- **Demultiplexing (receiver):** Aaye segment ke **destination port** dekh ke **sahi socket/application** ko dena.
  - **UDP socket:** `(Destination IP, Destination Port)` se pehchana jaata hai (alag sources ke packets same socket ko jaate hain).
  - **TCP socket:** **4-tuple** se pehchana jaata hai (har connection ka alag socket).

---

## 3. UDP (User Datagram Protocol)

### 3.1 Ye kya hai?
UDP ek **simple, connectionless, unreliable** transport protocol hai. Ye **bas IP ke upar ports aur (optional) checksum** jodta hai. Data **"datagram"** ke roop mein jaata hai, aur **message boundaries preserve** hoti hain (ek `send` = ek datagram).

### 3.2 Analogy
**Postcard / WhatsApp forward bina "delivered" tick ke:** bhej diya, pata nahi pahunchi ya nahi, koi order ki guarantee nahi, par **bahut fast aur halka.**

### 3.3 UDP Header (sirf 8 bytes)

```
 0                  15 16                 31
+--------------------+--------------------+
|  Source Port (16)  | Destination Port(16)|
+--------------------+--------------------+
|    Length (16)     |   Checksum (16)    |
+--------------------+--------------------+
|              Data (payload)             |
+-----------------------------------------+
```

| Field | Kaam |
|---|---|
| Source Port | Sender ka port (optional, 0 ho sakta hai agar reply nahi chahiye) |
| Destination Port | Receiver ka port |
| **Length** | **Header + data** ki length bytes mein. **Min = 8** |
| **Checksum** | Header + data + **pseudo-header** (IP addresses) ka error check. **IPv4 mein optional, IPv6 mein mandatory** |

### 3.4 UDP ki khasiyat
- **Connectionless** (handshake nahi), **unreliable** (ACK/retransmit nahi), **no ordering**, **no flow control**, **no congestion control.**
- **Fast, low overhead** (8-byte header), **low latency.**
- **Broadcast aur multicast support** karta hai (TCP nahi).
- Reliability **application ko khud** handle karni padti hai agar chahiye (jaise **QUIC**).

### 3.5 Use cases (UDP kab?)
- **DNS** (chhota query/response, handshake ka overhead kyun?), **DHCP**, **TFTP**, **SNMP**, **NTP.**
- **Real-time:** VoIP, video call (Zoom), live streaming, **online gaming** (thoda loss chalta hai, delay nahi).
- **QUIC / HTTP/3** (UDP ke upar reliable protocol).
- Streaming mein **late packet bekaar** hota hai (retransmit ka matlab nahi), isliye UDP behtar.

### 3.6 Max UDP payload
- UDP length field 16-bit -> max total = **65,535 bytes**. IPv4 header (20) aur UDP header (8) ke baad **max data = 65,535 - 20 - 8 = 65,507 bytes.**

---

## 4. TCP (Transmission Control Protocol)

### 4.1 Ye kya hai?
TCP ek **connection-oriented, reliable, ordered, byte-stream** transport protocol hai. Application ko lagta hai ki **ek reliable pipe** hai jisme bytes order mein pahunchte hain.

### 4.2 Analogy
**Registered post with delivery confirmation + phone call:** pehle receiver se confirm karo (handshake), har parcel ki receipt aaye (ACK), kho jaaye to dobara bhejo, aur sab order mein deliver ho.

### 4.3 TCP ki khasiyat
- **Connection-oriented** (3-way handshake)
- **Reliable** (ACK + retransmission), **ordered** (sequence numbers), **duplicate discard**
- **Byte-stream** (message boundaries nahi hoti; bytes ki stream)
- **Full-duplex** (dono taraf ek saath data)
- **Flow control** (receiver window) aur **congestion control**
- **Error detection** (checksum)
- **Point-to-point** (broadcast/multicast nahi)

### 4.4 TCP Header (20 se 60 bytes)

```
 0                   15 16                  31
+---------------------+---------------------+
|   Source Port (16)  | Destination Port(16)|
+---------------------+---------------------+
|           Sequence Number (32)            |
+-------------------------------------------+
|        Acknowledgment Number (32)         |
+------+---------+----------------+---------+
|Header| Reserved|U A P R S F     | Window  |
|Length|  (6)    |R C S S Y I     | Size    |
| (4)  |         |G K H T N N     |  (16)   |
+------+---------+----------------+---------+
|   Checksum (16)    | Urgent Pointer (16)  |
+---------------------+---------------------+
|      Options (0 - 40 bytes) + Padding     |
+-------------------------------------------+
|               Data (payload)              |
+-------------------------------------------+
```

| Field | Size | Kaam |
|---|---|---|
| **Source / Dest Port** | 16 + 16 | Process pehchaan |
| **Sequence Number** | 32 bits | **Is segment ke pehle data byte ka number** (byte-stream numbering) |
| **Acknowledgment Number** | 32 bits | **Agla expected byte** (cumulative ACK) |
| **Data Offset (Header Length)** | 4 bits | Header kitne **32-bit words** ka. **Min 5 (20 B), Max 15 (60 B)** |
| **Flags** | 6 (classic) | URG, ACK, PSH, RST, SYN, FIN (nayi: CWR, ECE, NS) |
| **Window Size** | 16 bits | **Receiver ka advertised window (rwnd)**: kitne bytes aur le sakta hoon |
| **Checksum** | 16 bits | Header + data + pseudo-header (**mandatory**) |
| **Urgent Pointer** | 16 bits | URG set ho to urgent data ka end |
| **Options** | 0-40 B | **MSS, Window Scale, SACK, Timestamps** |

### 4.5 TCP Flags

| Flag | Naam | Kaam |
|---|---|---|
| **SYN** | Synchronize | Connection setup, **ISN** (initial sequence number) sync |
| **ACK** | Acknowledge | **ACK number field valid hai** (handshake ke baad hamesha 1) |
| **FIN** | Finish | Sender ka data khatam, connection band karna |
| **RST** | Reset | **Abrupt close** / galat connection reject |
| **PSH** | Push | Data turant application ko do (buffer mat karo) |
| **URG** | Urgent | Urgent data hai |
| CWR / ECE | | ECN (congestion notification) ke liye |

**Flag byte ko hex mein padhna (useful in MCQs):** FIN = 0x01, SYN = 0x02, RST = 0x04, PSH = 0x08, ACK = 0x10, URG = 0x20. Jaise `0x12` = SYN + ACK, `0x18` = PSH + ACK, `0x11` = FIN + ACK.

### 4.6 MSS (Maximum Segment Size)
- **TCP segment mein max data (payload)** jo ek endpoint receive karna chahta hai. **SYN mein option** ke roop mein exchange hota hai.
- **MSS = MTU - IP header - TCP header = 1500 - 20 - 20 = 1460 bytes** (Ethernet).
- MTU (link layer ki limit, IP packet size) vs **MSS (TCP data)** alag cheezein hain.

### 4.7 Sequence Number aur ACK Number (BAHUT zaroori)

- TCP **bytes ko number** karta hai (segments ko nahi). **ISN (Initial Sequence Number)** random hota hai (security aur old-duplicate bachne ke liye).
- Segment ka **Seq = us segment ke pehle data byte ka number.**
- **ACK number = "ab mujhe agla byte yeh chahiye"** (jitne bytes tak sab mil gaye + 1). **Cumulative.**
- **SYN aur FIN ek sequence number consume** karte hain (data nahi hote par count hote hain). Pure ACK (bina data) consume nahi karta.

**Example:**
```
Client sends: Seq = 1001, 500 bytes data   (bytes 1001 se 1500)
Server ACK  : ACK = 1501                   (agla expected byte)
```

---

## 5. TCP Connection Establishment: 3-Way Handshake

### 5.1 Steps

```
Client                                           Server
(CLOSED)                                         (LISTEN)
   |                                                |
   |-------- SYN, Seq = x ------------------------->|   (1) "Main connect karna chahta hoon, mera ISN x"
   |                                                |
   |<------- SYN+ACK, Seq = y, ACK = x+1 -----------|   (2) "Theek, mera ISN y, tumhara x mil gaya"
   |                                                |
   |-------- ACK, Seq = x+1, ACK = y+1 ------------>|   (3) "Tumhara y mil gaya"
   |                                                |
(ESTABLISHED)                                    (ESTABLISHED)
```

1. **SYN:** Client server ko SYN bhejta hai (Seq = x, random ISN). Client **SYN_SENT.**
2. **SYN-ACK:** Server SYN + ACK bhejta hai (Seq = y apna ISN, ACK = x + 1). Server **SYN_RECEIVED.**
3. **ACK:** Client ACK bhejta hai (Seq = x + 1, ACK = y + 1). Dono **ESTABLISHED.** (Ye 3rd segment data bhi le ja sakta hai.)

**Numeric example:** Client ISN = 100, Server ISN = 300:
- (1) `SYN, Seq=100`
- (2) `SYN+ACK, Seq=300, ACK=101`
- (3) `ACK, Seq=101, ACK=301`
- Ab client 50 bytes bheje: `Seq=101` -> server `ACK=151`.

### 5.2 3-way hi kyun? (interview question)
1. **Dono directions ke ISN sync** karne ke liye: har side ko apna ISN bhejna hai aur dusre se confirmation chahiye. SYN-ACK mein **ek hi segment mein** server ka SYN + client ke SYN ka ACK ho jaata hai (isliye 4 nahi, 3).
2. **2-way kaafi nahi:** Server ko pata nahi chalta ki **client ne uska SYN-ACK receive kiya ya nahi** (client ka receive path confirm nahi). Aur **purana delayed duplicate SYN** aaye to server **galat connection** khol sakta hai (half-open, resources waste). 3rd ACK se client confirm karta hai ki ye request taaza hai.
3. Isse **ye pakka** ho jaata hai ki **dono side bhej aur receive** kar sakte hain.

### 5.3 Cost
Connection setup mein **1 RTT** lagta hai data bhejne se pehle. (Client apna 3rd ACK ke saath data bhej sakta hai, to server ko pehla data byte lagbhag **1.5 RTT** baad milta hai.)

---

## 6. TCP Connection Termination: 4-Way Handshake

### 6.1 Steps (normal close)

```
Client (active closer)                         Server
   |-------- FIN, Seq = u -------------------->|   (1) "Mera data khatam"       -> Client: FIN_WAIT_1
   |<------- ACK, ACK = u+1 -------------------|   (2) "Theek, mil gaya"        -> Server: CLOSE_WAIT ; Client: FIN_WAIT_2
   |           (server abhi bhi data bhej sakta hai: half-close)
   |<------- FIN, Seq = v ---------------------|   (3) "Mera bhi data khatam"   -> Server: LAST_ACK
   |-------- ACK, ACK = v+1 ------------------>|   (4) "Theek"                  -> Client: TIME_WAIT
   |  (client TIME_WAIT mein 2 x MSL rukta hai) |                                  Server: CLOSED
   v
 CLOSED
```

### 6.2 4 steps kyun?
TCP **full-duplex** hai: **har direction ko alag-alag band karna** padta hai. Server ke paas abhi data bhejna baaki ho sakta hai (**half-close**), isliye server ka **ACK (2)** aur **FIN (3)** alag hote hain. Agar server ke paas bhejne ko kuch na ho to wo (2) aur (3) ko **ek hi segment (FIN+ACK)** mein bhej sakta hai -> **3-way close** bhi possible.

### 6.3 TIME_WAIT (2 x MSL) kyun?
- **MSL = Maximum Segment Lifetime** (segment network mein max kitni der zinda, typical 30 s se 2 min; **Linux TIME_WAIT 60 s**).
- Active closer **TIME_WAIT mein 2 x MSL** rukta hai kyunki:
  1. **Aakhri ACK lost** ho gaya to server FIN dobara bhejega, client ko wapas ACK dena hai.
  2. **Purane delayed segments** ko network se mar jaane do, taaki **naye connection (same 4-tuple)** mein confuse na ho.

### 6.4 RST (Reset)
Abrupt close: galat port par segment aaya, ya application crash. Isme normal FIN handshake nahi hota.

---

## 7. Flow Control (TCP)

### 7.1 Ye kya hai?
Receiver ke paas **limited buffer** hai. **Flow control** sender ko **receiver ki speed** ke hisaab se control karta hai, taaki buffer overflow na ho.

### 7.2 Kaise kaam karta hai (sliding window + rwnd)
- Receiver har ACK mein **Window Size (rwnd)** batata hai: "main aur itne bytes le sakta hoon."
- Sender ka **in-flight (unacked) data <= rwnd** (aur congestion window cwnd bhi, wo 7B mein).

```
rwnd = RcvBuffer - (LastByteRcvd - LastByteRead)
Sender: LastByteSent - LastByteAcked <= min(rwnd, cwnd)
```

**Sliding window (byte level):**
```
 Acked    |   Sent, not Acked   |  Can send    | Cannot send yet
 ---------+---------------------+--------------+----------------
          |<------------- window (rwnd) ------->|
```
Jaise-jaise ACK aata hai, window **aage slide** hoti hai.

### 7.3 Zero window
- Receiver ka buffer bhar gaya -> **rwnd = 0** -> sender **ruk jaata hai.**
- Sender **persist timer** se **window probe** (chhota segment) bhejta rehta hai taaki jab window khule to pata chal jaaye (warna deadlock: window update lost ho jaaye to dono wait mein).

### 7.4 Window Scaling
- Window field 16-bit -> max **65,535 bytes**. High bandwidth-delay links ke liye kam hai. **Window Scale option** (SYN mein) se window ko **2^n se multiply**, max shift 14, max window ~ **1 GB.**

### 7.5 Silly Window Syndrome (brief)
Bahut chhote windows/segments (jaise 1 byte) baar-baar bhejne se **header overhead zyada.** Solutions: **Nagle's algorithm** (sender: chhota data jama karke bhejo jab tak pichhla ACK na aaye), **Clark's solution** (receiver: chhoti window advertise mat karo, jab tak buffer ka kaafi hissa free na ho).

### 7.6 Throughput limit (window se)
```
Throughput <= Window size / RTT
```
Window chhoti, RTT bada -> link poora use nahi hota. Isliye **window >= BDP** (Bandwidth x RTT) chahiye.

### 7.7 Flow control vs Congestion control

| Point | Flow Control | Congestion Control |
|---|---|---|
| Kisse bachata hai | **Receiver** overflow | **Network (routers)** overflow |
| Kaun control karta hai | Receiver feedback (**rwnd**) | Sender khud (**cwnd**), network signals se |
| Scope | Do endpoints ke beech | Poore network ka haal |
| Mechanism | Window advertisement | Slow start, congestion avoidance, etc. (7B) |

---

## 8. Error Control, Retransmission, RTT aur RTO

### 8.1 TCP kaise reliable hai? (summary list: interview mein bolo)
1. **Sequence numbers** (order, duplicate pehchan)
2. **ACKs** (cumulative; SACK option se selective)
3. **Retransmission** (timeout ya 3 duplicate ACKs par)
4. **Checksum** (corrupted segment discard)
5. **Flow control** (receiver overflow nahi)
6. **Congestion control** (network overload nahi)
7. **Connection management** (handshake, orderly close)
8. **Reordering aur duplicate removal** receiver par

### 8.2 Kab retransmit hota hai?
- **Timeout (RTO):** Timer expire hone se pehle ACK nahi aaya.
- **Fast Retransmit:** **3 duplicate ACKs** (same ACK number 4 baar) aaye to timeout ka wait kiye bina turant retransmit. (Detail 7B mein.)
- **Duplicate ACK ka matlab:** Receiver ko agla expected byte nahi mila, par uske baad ka data aa raha hai (kuch segment lost/delay).

### 8.3 RTT estimate aur RTO (retransmission timeout)
RTO fixed nahi hota, network ke hisaab se **adaptive** hota hai.

**Formulas (Kurose textbook order):**
```
EstimatedRTT = (1 - alpha) x EstimatedRTT + alpha x SampleRTT        alpha = 1/8 = 0.125
DevRTT       = (1 - beta ) x DevRTT       + beta  x |SampleRTT - EstimatedRTT|   beta = 1/4 = 0.25
RTO          = EstimatedRTT + 4 x DevRTT
```
- (RFC 6298 mein DevRTT/RTTVAR **pehle** update hota hai purane estimate se, phir smoothed RTT. Exam mein jo order diya ho wahi lo; textbook wala upar ka hai.)
- **Karn's algorithm:** **Retransmitted segment ke ACK** se RTT sample **mat lo** (ambiguity: ACK kis transmission ka hai?).
- **Exponential backoff:** Har timeout par **RTO double** (jaise 1 s -> 2 s -> 4 s...) jab tak ACK na aaye. Initial RTO typically **1 s.**

---

## 9. TCP vs UDP (Deep Comparison)

| Point | TCP | UDP |
|---|---|---|
| Connection | **Connection-oriented** (3-way handshake) | **Connectionless** |
| Reliability | **Reliable** (ACK, retransmit) | **Unreliable** (best-effort) |
| Ordering | **Ordered** delivery | **No ordering** |
| Duplicate protection | Haan | Nahi |
| Flow control | **Haan** (rwnd) | Nahi |
| Congestion control | **Haan** | Nahi |
| Header size | **20 - 60 bytes** | **8 bytes** |
| Speed / overhead | Slow, zyada overhead | **Fast, halka** |
| Data unit | **Byte stream** (boundaries nahi) | **Datagram** (boundaries preserve) |
| Checksum | Mandatory | **Optional (IPv4)**, mandatory (IPv6) |
| Broadcast/Multicast | **Nahi** (point-to-point) | **Haan** |
| Full duplex | Haan | Haan |
| State at endpoint | Connection state rakhta hai | Stateless |
| Examples (protocols) | HTTP/HTTPS, FTP, SMTP, SSH, POP3, IMAP | DNS, DHCP, TFTP, SNMP, VoIP, streaming, gaming, QUIC |
| Use jab | **Accuracy zaroori** (file, web, email) | **Speed zaroori**, thoda loss chalta hai (live video/voice) |

> **Interview line:** "TCP = reliability, UDP = speed. Application ki zaroorat dekh ke chunte hain."

### 9.1 DNS UDP kyun use karta hai?
Query/response **chhote** hote hain (ek packet mein), handshake ka overhead (3-way, 1 RTT) bahut zyada hoga. Retry application khud kar leta hai. **TCP use hota hai** jab response bada ho (truncated) ya **zone transfer** ho.

---

## 10. Commands (Transport layer ke connections dekhna)

```
Windows:  netstat -an            (saare connections aur ports, states)
          netstat -ano           (+ PID)
Linux  :  ss -tan                (TCP, all, numeric)   |  ss -uan (UDP)
          ss -tuln               (listening TCP/UDP ports)
          netstat -tuln          (purana tareeka)
Test   :  nc -vz host 80         (netcat: port khula hai ya nahi)
          telnet host 80         (TCP connect test)
```

**Sample `ss -tan` output (illustrative):**
```
State      Recv-Q  Send-Q   Local Address:Port    Peer Address:Port
LISTEN     0       128      0.0.0.0:22           0.0.0.0:*             <- SSH server sun raha hai
ESTAB      0       0        192.168.1.25:51234   203.0.113.10:443      <- ek HTTPS connection
TIME-WAIT  0       0        192.168.1.25:51230   203.0.113.10:443      <- band hua, TIME_WAIT mein
```
- **Local port 51234 = ephemeral** (client side), **Peer port 443 = HTTPS** (server).

---

## 11. Numericals (Solved)

### Numerical 1: UDP header padhna (hex)
**Q.** UDP header (hex): `04 D2 00 35 00 1C 3A 5B`. Source port, destination port, length, data size, checksum?

**Solution:**
- Source port = `04D2` = 4 x 256 + 210 = **1234**
- Destination port = `0035` = **53** (DNS)
- Length = `001C` = **28 bytes** (header + data)
- Data = 28 - 8 = **20 bytes**
- Checksum = `3A5B`

### Numerical 2: TCP header padhna (hex)
**Q.** TCP header ke pehle bytes: `C3 50 00 50 00 00 03 E8 00 00 00 00 70 02 FA F0 ...`. Source/destination port, Seq, ACK, header length, flags, window?

**Solution:**
- Source port = `C350` = 12 x 4096 + 3 x 256 + 5 x 16 + 0 = 49152 + 768 + 80 = **50000**
- Destination port = `0050` = **80** (HTTP)
- Seq = `000003E8` = **1000**
- ACK = `00000000` = **0**
- `70`: Data offset = **7** -> header = 7 x 4 = **28 bytes** (20 + **8 bytes options**)
- `02`: Flags = **SYN** (0x02) -> connection request ka pehla segment
- Window = `FAF0` = 250 x 256 + 240 = **64,240 bytes**

### Numerical 3: Sequence aur ACK numbers (data transfer)
**Q.** Client ISN = 1000, Server ISN = 5000. 3-way handshake ke baad client 500-byte ke 3 segments bhejta hai. Handshake ke segments, data segments ke Seq aur server ke ACK numbers? Dusra segment lost ho jaaye to?

**Solution:**
**Handshake:**
- (1) `SYN, Seq=1000`
- (2) `SYN+ACK, Seq=5000, ACK=1001`
- (3) `ACK, Seq=1001, ACK=5001`

**Data (SYN ne 1 seq consume kiya, isliye data 1001 se shuru):**

| Segment | Seq | Bytes | Server ka ACK |
|---|---|---|---|
| 1 | 1001 | 1001 - 1500 | **1501** |
| 2 | 1501 | 1501 - 2000 | **2001** |
| 3 | 2001 | 2001 - 2500 | **2501** |

**Agar segment 2 lost:** Server ko seg 1 mila -> `ACK=1501`. Seg 3 (Seq=2001) out-of-order aaya -> server **dobara `ACK=1501` (duplicate ACK)** bhejta hai (kyunki agla expected byte abhi 1501 hi hai). Agar kuch aur segments aate to aur duplicate ACKs; 3 duplicate ACKs par **fast retransmit.**

### Numerical 4: Max sizes
**Q.** (a) UDP ka max data (IPv4)? (b) TCP ka theoretical max data per segment (IPv4, bina options)? (c) Ethernet MTU 1500 par MSS? (d) Agar TCP Timestamps option (12 bytes) ho to effective data?

**Solution:**
- (a) 65,535 - 20 (IP) - 8 (UDP) = **65,507 bytes**
- (b) 65,535 - 20 (IP) - 20 (TCP) = **65,495 bytes**
- (c) MSS = 1500 - 20 - 20 = **1460 bytes**
- (d) 1460 - 12 = **1448 bytes**

### Numerical 5: Window se throughput limit
**Q.** TCP window = 65,535 bytes, RTT = 100 ms. Max throughput?

**Solution:**
- Throughput = Window / RTT = (65,535 x 8 bits) / 0.1 s = 524,280 / 0.1 = **5,242,800 bps ~ 5.24 Mbps**
- Chahe link 1 Gbps ho, is window se 5.24 Mbps se zyada nahi milega.

### Numerical 6: Window kitni chahiye (BDP)
**Q.** Link 100 Mbps, RTT 50 ms. Link poora use karne ke liye window?

**Solution:**
- BDP = 100 x 10^6 x 0.05 = 5 x 10^6 bits = **625,000 bytes**
- 625,000 > 65,535, isliye **Window Scaling** zaroori.

### Numerical 7: Flow control (rwnd calculation)
**Q.** Receiver buffer 5000 bytes, LastByteRcvd = 3000, LastByteRead = 1000. rwnd? Sender kitna aur bhej sakta hai (LastByteSent - LastByteAcked = 1200 already in flight)?

**Solution:**
- rwnd = 5000 - (3000 - 1000) = 5000 - 2000 = **3000 bytes**
- Sender aur bhej sakta hai = rwnd - in-flight = 3000 - 1200 = **1800 bytes**

### Numerical 8: RTO calculation
**Q.** EstimatedRTT = 100 ms, DevRTT = 10 ms, SampleRTT = 180 ms, alpha = 0.125, beta = 0.25. Naya RTO? (Textbook order.)

**Solution:**
- EstimatedRTT = 0.875 x 100 + 0.125 x 180 = 87.5 + 22.5 = **110 ms**
- DevRTT = 0.75 x 10 + 0.25 x |180 - 110| = 7.5 + 17.5 = **25 ms**
- RTO = 110 + 4 x 25 = **210 ms**
- Agar timeout ho jaaye to RTO double: **420 ms**, phir **840 ms**...

### Numerical 9: FIN termination aur TIME_WAIT
**Q.** Client ne `FIN, Seq=2501` bheja (2500 tak data bheja ja chuka). Server ke ACK, aur server ne apna `FIN, Seq=7000` bheja to client ka ACK? MSL = 30 s ho to TIME_WAIT?

**Solution:**
- Server ka ACK = FIN ek seq consume karta hai -> **ACK = 2502**
- Client ka last ACK = **ACK = 7001** (server ke FIN ke baad)
- TIME_WAIT = 2 x MSL = 2 x 30 = **60 s**

### Numerical 10: Sequence number wraparound
**Q.** 32-bit sequence number space ek 1 Gbps link par kitne time mein wrap hoga?

**Solution:**
- 2^32 bytes = 4,294,967,296 bytes = 34,359,738,368 bits
- Time = 34,359,738,368 / 10^9 = **~34.36 s**
- (Isliye high-speed links par **PAWS/timestamps** option use hota hai, purane duplicates se bachne ke liye.)

### Practice Problems (answers neeche)

1. UDP header hex: `13 88 00 35 00 10 AB CD`. Ports aur data size?
2. TCP flags byte `0x11`, `0x14`, `0x18`, `0x02`: kaun sa flag combination?
3. Seq = 2000, 300 bytes data. ACK kya aayega? Aur SYN with Seq = 7 ka ACK?
4. Window = 32,768 bytes, RTT = 50 ms. Max throughput?
5. 1 Gbps, RTT 20 ms. Kitna window chahiye (bytes)?
6. EstimatedRTT = 200, DevRTT = 20, SampleRTT = 120 ms (alpha = 1/8, beta = 1/4). Naya RTO?
7. TCP header mein Data Offset = 15 ho to header kitna bada?
8. Client ISN = 4000. Handshake ke baad pehle data byte ka Seq?
9. Connection setup mein kitne segments, aur termination mein kitne (normal)?
10. Ports batao: DNS, HTTPS, SSH, SMTP, POP3, IMAP, FTP control.

**Answers:**
1. Src = `1388` = **5000**; Dst = `0035` = **53**; Length = `0010` = 16 -> data = 16 - 8 = **8 bytes**
2. `0x11` = **FIN+ACK**; `0x14` = **RST+ACK**; `0x18` = **PSH+ACK**; `0x02` = **SYN**
3. ACK = 2000 + 300 = **2300**; SYN Seq=7 ka ACK = **8**
4. 32,768 x 8 = 262,144 bits; / 0.05 = **5,242,880 bps ~ 5.24 Mbps**
5. BDP = 10^9 x 0.02 = 2 x 10^7 bits = **2,500,000 bytes (~2.5 MB)**
6. Est = 0.875 x 200 + 0.125 x 120 = 175 + 15 = **190 ms**; Dev = 0.75 x 20 + 0.25 x |120 - 190| = 15 + 17.5 = **32.5 ms**; RTO = 190 + 4 x 32.5 = **320 ms**
7. 15 x 4 = **60 bytes** (max)
8. SYN ne ek number consume kiya -> **4001**
9. Setup = **3** segments; Termination = **4** segments
10. DNS **53**, HTTPS **443**, SSH **22**, SMTP **25**, POP3 **110**, IMAP **143**, FTP control **21**

---

## 12. Common Mistakes & Confusions

1. **Port aur socket same samajhna.** Port = number; **socket = IP + port.**
2. **ACK number = last received byte** bolna. **Agla expected byte** (last + 1).
3. **SYN/FIN ko sequence number consume na karne wala** maanna. Dono **1 seq consume** karte hain.
4. **TCP message-oriented** samajhna. TCP **byte stream** hai, UDP message-oriented.
5. **UDP mein koi error checking nahi** bolna. Checksum hota hai (optional IPv4 mein).
6. **TCP bilkul guarantee deta hai delivery ki** bolna. Connection toot jaaye to application ko failure milti hai; reliable "best effort with guarantees", par network cut ho to data nahi pahunchega.
7. **Flow control aur congestion control mix karna.** Flow = receiver; congestion = network.
8. **3-way handshake mein sirf 2 steps kaafi** bolna bina wajah ke. Duplicate SYN aur dono taraf ISN sync wala reason do.
9. **Termination ko hamesha 4-way maanna.** Combined FIN+ACK se 3 segments bhi ho sakte hain; RST se abrupt close.
10. **TIME_WAIT server pe** bolna. Aam taur par **active closer** (jis ne pehle FIN bheja, aksar client) TIME_WAIT mein jaata hai.
11. **MSS aur MTU same** samajhna. MTU = IP packet size limit, **MSS = TCP data size** (MTU - 40).
12. **Window size ko bytes ki jagah segments** mein samajhna. TCP window **bytes** mein hota hai.
13. **DNS sirf UDP use karta hai** bolna. Mostly UDP, **bade response / zone transfer par TCP.**
14. **Random ISN ki jagah hamesha 0** maanna. Practically ISN random hota hai (numericals mein diya ho to wahi lo).

---

## 13. Interview Corner

### Frequently Asked Questions

| # | Question | Kitna frequently? |
|---|---|---|
| 1 | TCP vs UDP | **Very frequent** |
| 2 | TCP 3-way handshake | **Very frequent** |
| 3 | TCP connection termination (4-way) | **Very frequent** |
| 4 | Port aur socket kya hain? | **Very frequent** |
| 5 | TCP reliable kaise hai? | **Very frequent** |
| 6 | Flow control vs congestion control | **Very frequent** |
| 7 | 3-way handshake hi kyun, 2-way kyun nahi? | Frequent |
| 8 | Sequence aur acknowledgment numbers | Frequent |
| 9 | TIME_WAIT kya hai, kyun? | Frequent |
| 10 | UDP kab use karte hain? DNS UDP kyun? | Frequent |
| 11 | Common ports | Frequent |
| 12 | MSS vs MTU | Sometimes |
| 13 | Multiplexing/demultiplexing | Sometimes |
| 14 | RTO kaise calculate hota hai? | Sometimes |
| 15 | Zero window / window scaling | Sometimes |

### Model Answers

**Q1. TCP vs UDP?**
"TCP connection-oriented aur reliable hai: handshake se connection banata hai, ACK aur retransmission se reliable delivery, sequence numbers se ordering, aur flow aur congestion control deta hai, par overhead zyada hai aur header 20 se 60 bytes ka hota hai. UDP connectionless aur unreliable hai, sirf 8-byte header, koi guarantee nahi, par fast hai. File transfer, web, email jaise accuracy wale kaam TCP se, aur DNS, VoIP, live streaming, gaming jaise speed wale kaam UDP se hote hain."

**Q2. 3-way handshake?**
"Client SYN bhejta hai apne initial sequence number x ke saath. Server SYN-ACK bhejta hai, apna ISN y aur acknowledgment x+1 ke saath. Client ACK bhejta hai acknowledgment y+1 ke saath. Iske baad connection ESTABLISHED ho jaata hai. Isse dono taraf ke sequence numbers sync hote hain aur dono ki send aur receive capability confirm hoti hai."

**Q3. Termination?**
"TCP full-duplex hai isliye har direction alag band hota hai. Ek side FIN bhejta hai, dusri ACK deti hai; baad mein dusri side apna FIN bhejti hai aur pehli ACK deti hai. Jisne pehle close kiya wo TIME_WAIT mein 2 MSL rukta hai. Isse total 4 segments hote hain, aur FIN+ACK combine ho jaaye to 3."

**Q4. Port aur socket?**
"Port 16-bit number hai jo host ke andar application pehchanta hai. Socket IP address aur port ka combination hai, jo communication ka endpoint hai. Ek TCP connection source IP, source port, destination IP aur destination port ke 4-tuple se uniquely pehchana jaata hai."

**Q5. TCP reliable kaise?**
"Sequence numbers se ordering aur duplicate detection, ACKs se confirmation, timeout ya 3 duplicate ACKs par retransmission, checksum se corruption detection, flow control se receiver overflow aur congestion control se network overload se bachaav, aur connection management se orderly setup aur close."

**Q6. Flow vs congestion control?**
"Flow control sender ko receiver ki buffer capacity ke hisaab se rokta hai, receiver advertised window rwnd se. Congestion control sender ko network ki capacity ke hisaab se rokta hai, congestion window cwnd se. Sender dono ka minimum use karta hai."

**Q7. 3-way hi kyun?**
"Do-way mein server ko pata nahi chalta ki client ne uska SYN-ACK receive kiya ya nahi, aur ek purana delayed duplicate SYN server par galat half-open connection khol sakta hai. Teesre ACK se client confirm karta hai ki request taaza hai aur dono directions ke sequence numbers sync ho jaate hain."

**Q8. Seq aur ACK numbers?**
"TCP bytes ko number karta hai. Sequence number segment ke pehle data byte ka number hota hai. Acknowledgment number wo next byte hai jo receiver expect kar raha hai, yaani cumulative acknowledgment. SYN aur FIN ek sequence number consume karte hain."

**Q9. TIME_WAIT?**
"Connection close karne wala side 2 MSL tak TIME_WAIT mein rehta hai, taaki aakhri ACK lost ho jaaye to server ka FIN dobara aane par ACK de sake, aur purane delayed segments network se khatam ho jaayein jisse naye connection mein confusion na ho."

**Q10. UDP kab, DNS UDP kyun?**
"UDP tab use hota hai jab speed aur low latency zaroori ho aur thoda loss chalta ho, jaise voice, video, gaming, DNS. DNS ke queries aur responses chhote hote hain, isliye TCP handshake ka overhead faltu hoga. Bade responses ya zone transfer ke liye DNS TCP use karta hai."

**Q11. Common ports?**
"HTTP 80, HTTPS 443, SSH 22, FTP 20 aur 21, SMTP 25, DNS 53, DHCP 67 aur 68, POP3 110, IMAP 143, RDP 3389, MySQL 3306."

**Q12. MSS vs MTU?**
"MTU link layer par ek frame mein carry ho sakne wale IP packet ki max size hai, jaise Ethernet par 1500 bytes. MSS TCP segment mein max data hai, jo MTU minus IP aur TCP headers hota hai, yaani 1460 bytes."

**Q13. Multiplexing/demultiplexing?**
"Sender par kai applications ka data ports ke saath segments mein pack hota hai, ye multiplexing hai. Receiver par destination port dekh ke segment sahi socket ko diya jaata hai, ye demultiplexing hai."

**Q14. RTO?**
"TCP RTT ka smoothed estimate aur uska deviation rakhta hai. RTO estimated RTT plus 4 guna deviation hota hai. Timeout hone par RTO double hota jaata hai, aur retransmitted segments se RTT sample nahi liya jaata, ye Karn's algorithm hai."

**Q15. Zero window / window scaling?**
"Jab receiver ka buffer bhar jaaye wo window zero advertise karta hai aur sender rukk jaata hai, par window probes bhejta rehta hai taaki update aane par resume kar sake. Window field 16-bit hone ki wajah se max 65,535 bytes hota hai; window scale option se ye bade links ke liye badhaya jaata hai."

### Cross-question Traps

1. **"ACK number 1501 ka matlab?"** Trap. **Sahi:** Bytes 1500 tak sab mil gaye, **agla expected byte 1501** hai.
2. **"UDP mein koi checksum nahi hota na?"** **Sahi:** Hota hai (IPv4 mein optional, IPv6 mein mandatory).
3. **"SYN flag wale segment mein data hota hai?"** **Sahi:** Normally nahi, par SYN ek sequence number consume karta hai.
4. **"Ek server port 80 par hazaron clients kaise handle karta hai jab port ek hi hai?"** **Sahi:** Har connection 4-tuple (client IP, client port, server IP, server port) se alag hota hai; server har connection ke liye alag socket banata hai.
5. **"TCP mein message boundaries hoti hain?"** **Sahi:** Nahi, byte stream hai; application ko khud boundaries (length prefix/delimiter) handle karni padti hain.
6. **"TCP kitna bhi reliable ho, kya koi guarantee hai ki data pahunche?"** **Sahi:** Nahi, agar network ya peer completely down ho, TCP error report karta hai; wo "reliable if possible, else tell the app".

---

## 14. MCQ Practice

**Q1.** Transport layer ka PDU (TCP)?
(a) Frame (b) Packet (c) Segment (d) Bit
**Ans: (c).**

**Q2.** UDP header size?
(a) 4 bytes (b) 8 bytes (c) 16 bytes (d) 20 bytes
**Ans: (b).**

**Q3.** TCP header ka minimum size?
(a) 8 bytes (b) 16 bytes (c) 20 bytes (d) 60 bytes
**Ans: (c).**

**Q4.** 3-way handshake ka sahi order?
(a) SYN, ACK, SYN-ACK (b) SYN, SYN-ACK, ACK (c) ACK, SYN, SYN-ACK (d) SYN-ACK, SYN, ACK
**Ans: (b).**

**Q5.** Seq = 1000, data = 200 bytes. ACK number?
(a) 1000 (b) 1199 (c) 1200 (d) 1201
**Ans: (c).**

**Q6.** DNS ka default port aur protocol (queries)?
(a) 53 TCP (b) 53 UDP (c) 80 TCP (d) 67 UDP
**Ans: (b).**

**Q7.** Well-known ports ki range?
(a) 0-255 (b) 0-1023 (c) 1024-49151 (d) 49152-65535
**Ans: (b).**

**Q8.** TCP flag `SYN+ACK` ka hex?
(a) 0x02 (b) 0x10 (c) 0x12 (d) 0x18
**Ans: (c).**

**Q9.** TCP connection ko uniquely kaun pehchanta hai?
(a) Sirf destination port (b) Source IP + Destination IP (c) 4-tuple (IP, port, IP, port) (d) MAC addresses
**Ans: (c).**

**Q10.** TIME_WAIT kitni der?
(a) 1 MSL (b) 2 MSL (c) 4 MSL (d) 0
**Ans: (b).**

**Q11.** Ethernet par MSS (bina options)?
(a) 1500 (b) 1480 (c) 1460 (d) 1400
**Ans: (c).**

**Q12.** Kaun sa protocol broadcast/multicast support karta hai?
(a) TCP (b) UDP (c) Dono (d) Dono nahi
**Ans: (b).**

**Q13.** Flow control kaun sa field use karta hai?
(a) Sequence number (b) Window size (c) Urgent pointer (d) Checksum
**Ans: (b).**

**Q14.** Window = 65,535 bytes, RTT = 100 ms. Max throughput (approx)?
(a) 0.5 Mbps (b) 5.2 Mbps (c) 52 Mbps (d) 524 Mbps
**Ans: (b).**

**Q15.** Kaun sa application TCP use karta hai?
(a) DHCP (b) TFTP (c) HTTP (d) SNMP
**Ans: (c).**

**Q16.** Max UDP payload IPv4 mein?
(a) 65,535 (b) 65,515 (c) 65,507 (d) 65,495
**Ans: (c).**

**Q17.** TCP termination mein normally kitne segments?
(a) 2 (b) 3 (c) 4 (d) 5
**Ans: (c).**

**Q18.** SYN segment kitne sequence numbers consume karta hai?
(a) 0 (b) 1 (c) Data length ke barabar (d) 2
**Ans: (b).**

**Q19.** Duplicate ACKs kab bante hain?
(a) Segment lost/out-of-order aane par (b) Flow control par (c) Connection close par (d) Handshake par
**Ans: (a).**

**Q20.** Application ko "byte stream" abstraction kaun deta hai?
(a) UDP (b) IP (c) TCP (d) ICMP
**Ans: (c).**

---

## 15. Quick Revision Cheat-Sheet

- **Transport = process-to-process.** Port **16-bit** (0-1023 well-known, 1024-49151 registered, 49152+ ephemeral). **Socket = IP:port.** TCP connection = **4-tuple.**
- **Ports yaad:** FTP 20/21, SSH 22, Telnet 23, SMTP 25, **DNS 53**, DHCP 67/68, **HTTP 80**, POP3 110, IMAP 143, SNMP 161, BGP 179, **HTTPS 443**, RIP 520, RDP 3389, MySQL 3306.
- **UDP:** 8-byte header (src port, dst port, length, checksum), connectionless, unreliable, fast; DNS/DHCP/VoIP/streaming/gaming/QUIC. **Max payload 65,507.**
- **TCP header:** 20-60 B (Data offset x 4), Seq/ACK 32-bit, flags SYN/ACK/FIN/RST/PSH/URG, **Window 16-bit**, options (MSS, window scale, SACK). **MSS = MTU - 40 = 1460.**
- **Seq** = pehle byte ka number, **ACK** = agla expected byte (cumulative). **SYN/FIN = 1 seq.** **3-way:** SYN(x) -> SYN+ACK(y, x+1) -> ACK(x+1, y+1). **4-way close:** FIN, ACK, FIN, ACK; **TIME_WAIT = 2 MSL.**
- **Flow control** = rwnd (receiver); zero window -> persist/probe; window scale (max ~1 GB); **throughput <= window / RTT**; window >= BDP.
- **Reliability:** seq numbers, ACK, timeout/3 dup ACKs retransmit, checksum. **RTO = EstRTT + 4 x DevRTT** (alpha 1/8, beta 1/4), **Karn's algorithm**, exponential backoff.
- **TCP vs UDP:** reliability vs speed; stream vs datagram; 20-60 B vs 8 B; unicast only vs unicast/multicast/broadcast.

---

> **Part 7A complete.** Next: **Part 7B: Transport Layer II** (TCP congestion control: slow start, congestion avoidance, fast retransmit, fast recovery, ssthresh, cwnd graph example; TCP states; SYN flood; window/throughput/efficiency numericals; Python/C socket programming for TCP aur UDP). Bolo **"next"**.
