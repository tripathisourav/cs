# Part 2: Network Models (OSI, TCP/IP, Encapsulation)

> Computer Networks for Placements | Hinglish notes | Part 2 of 18
> Is part mein: Layering kyun, OSI ke 7 layers (function, PDU, protocols, devices), TCP/IP ke 4 layers, OSI vs TCP/IP, encapsulation/de-encapsulation ka poora walkthrough, aur header-overhead numericals.

---

## 1. Layered Model kyun chahiye?

### 1.1 Ye kya hai?
Network communication ek bahut bada kaam hai: signal bhejna, errors pakadna, raasta dhundhna, reliable delivery, encryption, app se baat karna. **Poore kaam ko chhote-chhote layers mein baant diya jaata hai**, har layer ka ek fixed kaam hota hai, aur wo sirf apne upar-neeche wali layer se baat karti hai. Is design ko **Network Model / Protocol Stack** kehte hain.

### 1.2 Real-life analogy: Courier / Post
Aap Delhi se Mumbai apne dost ko ek letter bhej rahe ho:

1. Aap letter likhte ho (**content**).
2. Envelope mein daalte ho, uspe address likhte ho.
3. Post office usse bag mein daalta hai, sorting center bhejta hai.
4. Truck/train usse ek city se dusri city le jaati hai.
5. Mumbai mein ulta process: bag khulta hai, local postman envelope laata hai, dost envelope kholke letter padhta hai.

Har step mein alag log/department kaam karte hain, aur kisi ko dusre ka andar ka kaam jaanne ki zaroorat nahi. **Yehi layering hai.**

### 1.3 Kyun zaroori hai? (Benefits)

| Benefit | Matlab |
|---|---|
| **Modularity** | Ek layer badli (jaise Wi-Fi se Ethernet), baaki layers ko fark nahi padta |
| **Simplicity** | Bada problem chhote parts mein, samajhna aur debug karna aasan |
| **Standardization** | Alag companies ke devices (Cisco, Dell, Apple) aapas mein baat kar paate hain |
| **Interoperability** | Same protocol follow karne wale koi bhi devices kaam karte hain |
| **Easy troubleshooting** | "Layer 1 problem hai ya Layer 3?" kehkar problem narrow karte hain |

---

## 2. OSI Model

### 2.1 Ye kya hai?
**OSI = Open Systems Interconnection.** ISO (International Organization for Standardization) ne **1984** mein banaya. Ye ek **theoretical reference model** hai jo networking ko **7 layers** mein baantta hai. Real internet isse thoda alag (TCP/IP) chalta hai, par OSI interviews aur concept samajhne ke liye **sabse zyada puchha jaata hai.**

### 2.2 Layers yaad rakhne ka mnemonic

```
Neeche se upar (Layer 1 -> 7):  Please Do Not Throw Sausage Pizza Away
                                Physical, Data link, Network, Transport, Session, Presentation, Application

Upar se neeche (Layer 7 -> 1):  All People Seem To Need Data Processing
                                Application, Presentation, Session, Transport, Network, Data link, Physical
```

### 2.3 Poora picture

```
 Layer 7  | Application   | User ke apps ke liye network services (HTTP, FTP, SMTP, DNS)
 Layer 6  | Presentation  | Translation, Encryption, Compression
 Layer 5  | Session       | Session start / maintain / end, synchronization
 ---------+---------------+-----------------------------------------------
 Layer 4  | Transport     | End-to-end (process-to-process) delivery, ports, TCP/UDP
 Layer 3  | Network       | Logical addressing (IP), Routing
 Layer 2  | Data Link     | Node-to-node delivery, MAC address, framing, error detection
 Layer 1  | Physical      | Bits ko signal mein bhejna (cable, voltage, Wi-Fi radio)
```

> **Upper layers (5-7)** = software/user-facing, **Lower layers (1-4)** = data transport. Layers 1-3 ko "network support layers" aur 5-7 ko "user support layers" bhi kehte hain, 4 dono ke beech ka bridge hai.

### 2.4 Har Layer detail mein

#### Layer 7: Application Layer
- **Kaam:** User ke **applications** ko network access dena (browser, email client). Ye khud application nahi hai (Chrome Application Layer nahi hai), balki wo **protocols** jo applications use karti hain.
- **Protocols:** HTTP, HTTPS, FTP, SMTP, POP3, IMAP, DNS, DHCP, Telnet, SSH, SNMP.
- **PDU:** Data / Message.
- **Devices:** Gateway, application-level firewall / proxy.

#### Layer 6: Presentation Layer
- **Kaam (3 cheezein yaad rakho):**
  1. **Translation:** Data formats ka conversion (ASCII <-> Unicode, alag systems ke data representation).
  2. **Encryption / Decryption:** Data secure karna.
  3. **Compression:** Data ka size kam karna.
- **Examples:** JPEG, MPEG, GIF, ASCII, SSL/TLS (TLS ko aksar yahin ya Session/Transport ke beech mana jaata hai, neeche "controversies" dekho).
- **PDU:** Data.

#### Layer 5: Session Layer
- **Kaam:** Do devices ke beech **session (conversation)** **start, maintain, aur terminate** karna. **Dialog control** (kaun kab bolega) aur **synchronization** (checkpoints daalna, taaki fail hone par poora data dobara na bhejna pade).
- Analogy: Phone call lagana, baat jaari rakhna, call kaatna.
- **Examples:** NetBIOS, RPC, session management (login sessions).
- **PDU:** Data.

#### Layer 4: Transport Layer
- **Kaam:** **End-to-end (process-to-process) delivery.** Data ko **segments** mein todna (segmentation), **port numbers** se sahi application tak pahunchana, **reliability, flow control, error control, congestion control** (TCP mein).
- **Protocols:** **TCP, UDP** (aur SCTP).
- **PDU:** **Segment** (TCP) / **Datagram** (UDP).
- **Address:** **Port number.**
- **Devices:** Layer-4 firewall, load balancer.

#### Layer 3: Network Layer
- **Kaam:** **Logical addressing (IP address)** aur **routing** (source se destination tak best path dhundhna) across multiple networks. **Host-to-host (source to destination)** delivery.
- **Protocols:** IP (IPv4/IPv6), ICMP, IGMP, routing protocols (OSPF, etc., neeche controversy dekho).
- **PDU:** **Packet** (datagram).
- **Address:** **IP address.**
- **Devices:** **Router**, Layer-3 switch.

#### Layer 2: Data Link Layer
- **Kaam:** **Node-to-node (hop-to-hop)** delivery, ek hi network ke andar. **Framing** (bits ko frames mein baandhna), **physical addressing (MAC)**, **error detection** (CRC), **flow control**, **access control** (kaun kab medium use karega, jaise CSMA/CD).
- Do sub-layers: **LLC** (Logical Link Control) aur **MAC** (Media Access Control).
- **Protocols:** Ethernet, Wi-Fi (802.11), PPP, HDLC, ARP (controversy neeche).
- **PDU:** **Frame.**
- **Address:** **MAC address.**
- **Devices:** **Switch, Bridge, NIC, Access Point.**

#### Layer 1: Physical Layer
- **Kaam:** **Raw bits (0/1)** ko **electrical/optical/radio signals** mein badal kar medium pe bhejna. Cables, connectors, voltage levels, bit rate, synchronization, topology, transmission mode (simplex/duplex) define karta hai.
- **Examples:** Ethernet cables, fiber, RJ-45, Wi-Fi radio signals, Bluetooth radio.
- **PDU:** **Bit.**
- **Devices:** **Hub, Repeater, Modem, cables, NIC (physical part).**

### 2.5 Master Table (Interview aur MCQ ke liye sabse important)

| Layer | Name | PDU | Address | Main Function | Protocols / Examples | Devices |
|---|---|---|---|---|---|---|
| 7 | Application | Data | URL / domain | Network services for apps | HTTP, FTP, SMTP, DNS, DHCP, SSH | Gateway |
| 6 | Presentation | Data | - | Translation, encryption, compression | JPEG, MPEG, ASCII, TLS (debated) | Gateway |
| 5 | Session | Data | - | Session setup/maintain/close, sync | NetBIOS, RPC | Gateway |
| 4 | Transport | **Segment** / Datagram | **Port** | Process-to-process, reliability | TCP, UDP | Firewall (L4), load balancer |
| 3 | Network | **Packet** | **IP** | Routing, logical addressing | IP, ICMP, OSPF | **Router**, L3 switch |
| 2 | Data Link | **Frame** | **MAC** | Node-to-node, framing, error detection | Ethernet, PPP, ARP, 802.11 | **Switch**, Bridge, NIC, AP |
| 1 | Physical | **Bit** | - | Signal transmission | Cables, RJ-45, radio | **Hub**, Repeater, Modem |

### 2.6 Delivery ke 3 levels (bahut puchha jaata hai)

| Layer | Delivery kis level ka | Address |
|---|---|---|
| Data Link (2) | **Hop-to-hop / node-to-node** (ek link se agle link) | MAC |
| Network (3) | **Host-to-host** (source se destination machine tak) | IP |
| Transport (4) | **Process-to-process** (ek app se dusri app tak) | Port |

Analogy: Delhi se Mumbai ek **building ke flat** tak courier. Ek city se agli city = hop-to-hop (L2), Delhi se Mumbai building tak = host-to-host (L3), building ke andar sahi flat/insaan tak = process-to-process (L4).

---

## 3. TCP/IP Model

### 3.1 Ye kya hai?
**TCP/IP model (Internet model)** wo practical model hai jis par **real Internet chalta hai.** Ye OSI se pehle ARPANET (US Department of Defense) ke liye bana tha, isliye isko DoD model bhi kehte hain. Isme **4 layers** hain (kuch books mein 5, neeche note dekho).

### 3.2 Layers

```
 TCP/IP Layer          | OSI equivalent         | Protocols
 ----------------------+------------------------+----------------------------------
 4. Application        | 7 + 6 + 5              | HTTP, HTTPS, FTP, SMTP, DNS, DHCP, SSH
 3. Transport          | 4                      | TCP, UDP
 2. Internet           | 3                      | IP, ICMP, ARP*, IGMP
 1. Network Access     | 2 + 1                  | Ethernet, Wi-Fi, PPP
    (Link / Host-to-Network)
```

- **Application Layer:** OSI ki Application + Presentation + Session ko ek mein mila diya. Translation, encryption, session management apps khud sambhaalte hain.
- **Transport Layer:** End-to-end delivery. **TCP** (reliable, connection-oriented) aur **UDP** (fast, connectionless).
- **Internet Layer:** Logical addressing aur routing. **IP** is layer ka dil hai. Packets ko "datagram" bhi kehte hain.
- **Network Access (Link) Layer:** Physical aur Data Link dono. Ek hi network ke andar delivery aur actual transmission.

> **5-layer hybrid model:** Kuch textbooks (jaise Kurose-Ross) TCP/IP ko **5 layers** mein dikhate hain: Application, Transport, Network, Link, Physical (Network Access ko Link + Physical mein tod ke). Interview mein 4-layer version zyada standard hai. Dono mention kar sakte ho.

### 3.3 Protocol-wise layer mapping

| TCP/IP layer | Common protocols |
|---|---|
| Application | HTTP/HTTPS, FTP, SMTP, POP3, IMAP, DNS, DHCP, Telnet, SSH, SNMP, TLS/SSL (debated) |
| Transport | TCP, UDP |
| Internet | IPv4, IPv6, ICMP, IGMP, (ARP debated), (OSPF debated) |
| Network Access | Ethernet, Wi-Fi, PPP, MAC protocols |

---

## 4. OSI vs TCP/IP (Comparison Table)

| Point | OSI | TCP/IP |
|---|---|---|
| Full form | Open Systems Interconnection | Transmission Control Protocol / Internet Protocol |
| Layers | **7** | **4** (ya 5) |
| Developed by | ISO (1984) | US DoD / ARPANET (pehle se, 1970s) |
| Nature | **Theoretical reference model** | **Practical, actually use hota hai** |
| Approach | Pehle model bana, phir protocols | Pehle protocols bane, phir model describe hua |
| Protocol dependency | **Protocol independent**, generic | **Protocol specific** (TCP/IP suite ke liye) |
| Session/Presentation | Alag layers hain | Application layer mein hi merge |
| Physical + Data link | 2 alag layers | 1 layer (Network Access) |
| Network layer service | Connectionless **aur** connection-oriented | **Sirf connectionless** (IP) |
| Transport layer service | Sirf connection-oriented | Connection-oriented (TCP) **aur** connectionless (UDP) |
| Clear separation of service/interface/protocol | Haan, clearly defined | Nahi, utna clear nahi |
| Reliability | Sirf transport/upper mein | Transport (TCP) mein |

> **Yaad rakhne ka shortcut:** OSI = "Model pehle, protocols baad mein" (theory). TCP/IP = "Protocols pehle, model baad mein" (practice).

---

## 5. Encapsulation aur De-encapsulation

### 5.1 Ye kya hai?
- **Encapsulation:** Sender side pe data jaise-jaise **upar se neeche** layers se guzarta hai, **har layer apna header (kabhi-kabhi trailer bhi) jodti hai.** Pichhli layer ka poora PDU ab is layer ka **payload (data)** ban jaata hai.
- **De-encapsulation:** Receiver side pe data **neeche se upar** jaata hai, aur **har layer apna header hata deti hai (strip karti hai)** aur payload upar bhej deti hai.

### 5.2 Analogy
**Matryoshka (nesting) dolls** ya **parcel packing**: Pehle chhota dabba (data), usse bade dabbe (TCP header wala segment) mein daalo, phir usse bhi bade dabbe mein (IP), phir sabse bade carton (Ethernet frame) mein. Receiver ek-ek karke dabbe kholta hai.

### 5.3 Poora Walkthrough (TCP/IP style, example: browser HTTP request)

```
SENDER (Computer A)                                   RECEIVER (Web Server B)

Application   [      HTTP Data (GET /index.html)      ]         ^  De-encapsulate
                          |                                     |
Transport     [TCP Hdr |      HTTP Data      ]   = SEGMENT      |
                          |                                     |
Internet      [IP Hdr | TCP Hdr | HTTP Data ]    = PACKET       |
                          |                                     |
Network       [Eth Hdr | IP Hdr | TCP Hdr | Data | Eth Trailer]  = FRAME
Access                    |                                     |
Physical      1 0 1 1 0 0 1 ... (bits as signals) ------------->+
```

**Step-by-step (sender):**
1. **Application layer:** Browser HTTP request banata hai: `GET /index.html`. Ye **data** hai.
2. **Transport layer:** TCP header jodta hai (source port ~ random e.g. 52341, destination port 80, sequence number, flags, checksum...). Ab ye **segment** hai.
3. **Internet (Network) layer:** IP header jodta hai (source IP, destination IP, TTL, protocol = TCP). Ab ye **packet** hai.
4. **Data Link layer:** Ethernet header jodta hai (destination MAC, source MAC, type) aur **trailer (FCS/CRC)**. Ab ye **frame** hai.
5. **Physical layer:** Frame ko **bits** mein badal kar signal ke roop mein cable/air mein bhejta hai.

**Receiver side (ulta):**
1. Physical: signal ko bits mein badalta hai.
2. Data Link: frame ka FCS check karta hai (error?), destination MAC apna hai ya nahi dekhta, Ethernet header/trailer hataata hai.
3. Network: IP header dekhta hai (destination IP apna hai?), header hataata hai.
4. Transport: TCP header dekh kar port 80 wale process (web server) ko sahi segment deta hai, header hataata hai, ordering/ACK handle karta hai.
5. Application: HTTP request process karta hai.

### 5.4 Har layer ka header kya batata hai

| Layer | Header mein kya hota hai (basic) |
|---|---|
| Transport | Source port, Destination port, Sequence/ACK number (TCP), flags, checksum |
| Network | Source IP, Destination IP, TTL, Protocol, header checksum |
| Data Link | Source MAC, Destination MAC, EtherType, + **FCS (trailer)** |

> **Dhyan:** Sirf **Data Link layer** header ke saath **trailer** bhi jodti hai (FCS). Baaki layers sirf header.

### 5.5 Router ke through jaate waqt kya hota hai? (BAHUT IMPORTANT concept)

Maan lo A aur B alag networks mein hain, beech mein ek Router R hai.

```
 [A] ----(LAN 1)----- [Switch] ---- [Router R] ----(LAN 2)---- [B]

 A -> Switch: Frame { SrcMAC = A,        DstMAC = R(LAN1 side) | SrcIP = A | DstIP = B }
 R -> B     : Frame { SrcMAC = R(LAN2),  DstMAC = B            | SrcIP = A | DstIP = B }
```

- **Switch** sirf Layer 2 tak dekhta hai (MAC address padh kar frame forward karta hai). Frame ko khol ke upar nahi jaata.
- **Router** frame ko **Layer 3 tak de-encapsulate** karta hai, IP address dekh kar routing table se next hop chunta hai, phir **naya frame (naya Ethernet header)** banata hai aur bhejta hai.
- **Rule:** **IP address (source/destination) end-to-end same rehte hain, MAC address har hop pe badalte hain.** (NAT ko ignore karo is point pe.)

> Isi wajah se interviews mein puchha jaata hai: "Packet ko ek router paar karte waqt kya change hota hai?" Answer: **MAC addresses (aur TTL kam hota hai, header checksum update)**, IP addresses nahi (bina NAT ke).

### 5.6 Peer-to-peer communication (logical)
Har layer **logically** apne **same layer wale peer** se baat karti hai (jaise A ka Transport layer B ke Transport layer se TCP header ke through), par **physically** data neeche jaata hai aur wapas upar aata hai.

---

## 6. Protocols ki Layer Placement: kahan books mein farak aata hai

Accuracy rule ke hisaab se ye controversies yaad rakho (interview mein "depends" bolna acceptable hai agar wajah bata do):

| Protocol | Commonly kahan maana jaata hai | Debate |
|---|---|---|
| **ARP** | Layer 2/3 ke beech ("Layer 2.5"). Zyada tar notes mein **Network layer (OSI L3)** ya Data Link | IP ko MAC mein resolve karta hai, par ye IP packet mein encapsulate nahi hota, seedha Ethernet frame mein jaata hai |
| **ICMP** | **Network layer (L3)** | Ye IP ke upar IP packet ke payload mein jaata hai, kuch log isse L4-like manaate hain, par standard answer: **Network layer** |
| **DHCP, DNS** | **Application layer** | DHCP UDP (port 67/68) use karta hai, DNS mostly UDP (port 53) |
| **TLS/SSL** | OSI mein **Presentation (L6)** ya Session ke aas-paas; TCP/IP mein **Application ke neeche / Transport ke upar** | Standard answer: Presentation layer (encryption ki wajah se) |
| **OSPF** | **Network layer** (IP ke upar seedha, protocol number 89) | Kuch TCP/IP books ise Application kehte hain |
| **RIP** | Application layer (UDP port 520 pe chalta hai) | Functionally routing protocol (Network layer ka kaam) |
| **BGP** | Application layer (TCP port 179 pe chalta hai) | Functionally routing protocol |

> **Safe rule:** Agar MCQ mein option "Network layer" ho aur routing protocol ki baat ho, to Network layer answer hota hai. ARP/RARP puchhe jaayein aur options mein Data Link aur Network dono ho, to **Network layer** (GATE-type/standard) ya **Data Link** (kuch syllabus), question ke context mein dekho. Interview mein dono bata do: "ARP IP se MAC resolve karta hai, aksar L2/L3 ke beech mana jaata hai".

---

## 7. Numericals (Solved): Encapsulation Overhead

> **Header sizes (yaad rakho):**
> - Ethernet header = 14 bytes (6 DstMAC + 6 SrcMAC + 2 EtherType), Ethernet trailer FCS = 4 bytes, **total 18 bytes**
> - IPv4 header (minimum, no options) = **20 bytes**
> - TCP header (minimum, no options) = **20 bytes**
> - UDP header = **8 bytes**
> - Ethernet **MTU** (max payload of frame) = 1500 bytes

### Numerical 1: TCP/IP/Ethernet overhead aur efficiency
**Q.** 500 bytes ka application data TCP, IPv4 aur Ethernet se bheja gaya. Total frame size, overhead aur efficiency kitni?

**Solution:**
- Data = 500 bytes
- + TCP header = 20 -> segment = 520 bytes
- + IP header = 20 -> packet = 540 bytes
- + Ethernet header 14 + trailer 4 = 18 -> frame = 558 bytes
- Overhead = 20 + 20 + 18 = **58 bytes**
- Efficiency = useful data / total = 500 / 558 = 0.8961 = **89.61%**

### Numerical 2: Maximum efficiency in Ethernet with TCP
**Q.** Ethernet mein ek TCP segment ka max data (MSS) kitna ho sakta hai aur us case mein efficiency kya hogi?

**Solution:**
- MTU (max IP packet) = 1500 bytes
- IP header = 20, TCP header = 20, to max TCP data (MSS) = 1500 - 20 - 20 = **1460 bytes**
- Frame size = 1460 + 20 + 20 + 18 = 1518 bytes
- Efficiency = 1460 / 1518 = 0.9618 = **96.18%**

### Numerical 3: UDP ke saath chhota message
**Q.** 100 bytes data UDP, IPv4 aur Ethernet se bheja. Efficiency?

**Solution:**
- UDP header = 8, IP = 20, Ethernet = 18 -> overhead = 46 bytes
- Frame = 100 + 46 = 146 bytes
- Efficiency = 100 / 146 = 0.6849 = **68.49%**
- Observation: Chhote data mein header ka overhead % bahut zyada hota hai.

### Numerical 4: Generic layering overhead
**Q.** Ek application 200 bytes ka message bhejti hai. Neeche ke 3 layers (transport, network, data link) har ek 40 bytes ka header jodte hain. Total transmitted bytes aur overhead percentage?

**Solution:**
- Total = 200 + 3 x 40 = 200 + 120 = **320 bytes**
- Overhead = 120 / 320 = 0.375 = **37.5%**

### Numerical 5: Header se bytes bachana
**Q.** 4 layers hain, har layer header add karti hai: 10, 20, 20, 30 bytes. Application data 300 bytes. Overhead kitne % hai (total frame ke hisaab se)?

**Solution:**
- Total headers = 10 + 20 + 20 + 30 = 80 bytes
- Total = 300 + 80 = 380 bytes
- Overhead % = 80 / 380 = 0.2105 = **21.05%**

### Practice Problems (answers neeche)

1. 1000 bytes data TCP + IPv4 + Ethernet (18 bytes) se bheja. Frame size aur efficiency?
2. UDP + IPv4 + Ethernet se 1472 bytes data. Frame size? Kya ye MTU ke andar hai?
3. Application message 600 bytes; transport 20, network 20, data link (header+trailer) 18 bytes. Total bytes aur overhead %?
4. Agar 1460 bytes ke bajaye 40 bytes (jaise ek ACK-type payload) TCP+IP+Ethernet se bheje, efficiency? (Ethernet minimum payload padding ko ignore karo.)
5. Kya router ke paar jaate hue source IP badalta hai? Kya source MAC badalta hai?

**Answers:**
1. Frame = 1000 + 20 + 20 + 18 = 1058 bytes; Efficiency = 1000 / 1058 = **94.52%**
2. IP packet = 1472 + 8 + 20 = 1500 bytes (exactly MTU); Frame = 1500 + 18 = **1518 bytes**. Haan, MTU ke andar (exactly max).
3. Total = 600 + 20 + 20 + 18 = **658 bytes**; Overhead = 58 / 658 = **8.81%**
4. Frame = 40 + 58 = 98 bytes; Efficiency = 40 / 98 = **40.82%** (real Ethernet mein minimum payload 46 bytes hota hai to padding lagti, par us case ko hum ignore kar rahe hain)
5. Source IP **nahi badalta** (bina NAT), source MAC **badalta hai** (router ka outgoing interface MAC ban jaata hai).

---

## 8. Common Mistakes & Confusions

1. **Layer order ulta bolna.** Layer 1 = Physical (neeche), Layer 7 = Application (upar).
2. **"Application layer matlab Chrome/browser".** Browser application hai; Application layer wo **protocols** (HTTP, SMTP...) hain jo browser use karta hai.
3. **PDU names mix karna.** Transport = segment (TCP)/datagram (UDP), Network = packet, Data Link = frame, Physical = bits.
4. **MAC address end-to-end sochna.** MAC sirf **hop-to-hop** (local network) valid hai. IP end-to-end hai.
5. **Router sirf Layer 3 par hai, to frame nahi dekhta, aisa sochna.** Router frame receive karke Layer 2 header hataata hai, Layer 3 par kaam karta hai, phir naya L2 header lagata hai.
6. **Switch ko Layer 3 device bolna.** Normal switch Layer 2 hai. Layer-3 switch alag cheez hai (routing capability ke saath).
7. **TCP/IP mein 7 layers sochna.** Standard TCP/IP 4 layers (ya 5).
8. **"OSI use hota hai internet mein".** Nahi, Internet **TCP/IP** par chalta hai. OSI reference model hai.
9. **Trailer sab layers mein hota hai.** Sirf **Data Link layer** (FCS) trailer jodti hai.

---

## 9. Interview Corner

### Frequently Asked Questions

| # | Question | Kitna frequently? |
|---|---|---|
| 1 | OSI model ke 7 layers batao aur har ka kaam | **Very frequent** |
| 2 | TCP/IP model ke layers? | **Very frequent** |
| 3 | OSI vs TCP/IP ka difference | **Very frequent** |
| 4 | Encapsulation kya hai? Data har layer pe kya hota hai? | **Very frequent** |
| 5 | Har layer ka PDU kya hai? | **Very frequent** |
| 6 | Router/Switch/Hub kis layer par kaam karte hain? | **Very frequent** |
| 7 | MAC address vs IP address, kaun kahan use hota hai? | Frequent |
| 8 | Session aur Presentation layer ka kaam? | Frequent |
| 9 | Data link layer ke sub-layers? | Sometimes |
| 10 | Router se guzarte waqt packet mein kya change hota hai? | Frequent |
| 11 | ARP kis layer mein aata hai? | Sometimes (tricky) |
| 12 | OSI model kyun use hota hai agar internet TCP/IP pe chalta hai? | Sometimes |

### Model Answers

**Q1. OSI ke 7 layers?**
"OSI mein 7 layers hain, neeche se upar: Physical, Data Link, Network, Transport, Session, Presentation, Application. Physical bits ko signal mein bhejti hai. Data Link frames aur MAC addressing se node-to-node delivery karti hai. Network IP addressing aur routing karti hai. Transport process-to-process delivery, ports aur reliability deti hai. Session connection manage karti hai. Presentation translation, encryption aur compression karti hai. Application user ke apps ko network services deti hai jaise HTTP, FTP, SMTP."

**Q2. TCP/IP ke layers?**
"TCP/IP mein 4 layers hain: Application, Transport, Internet aur Network Access. Application OSI ke upar ke 3 layers ke barabar hai, Transport wahi hai, Internet OSI ki Network layer hai, aur Network Access Data Link aur Physical ko milakar banti hai."

**Q3. OSI vs TCP/IP?**
"OSI 7 layers ka theoretical reference model hai jo protocol independent hai. TCP/IP 4 layers ka practical model hai jis par real Internet chalta hai. OSI mein Session aur Presentation alag layers hain, TCP/IP mein ye Application mein merge hain. Network layer pe OSI dono connectionless aur connection-oriented support karta hai, jabki TCP/IP sirf connectionless (IP). Transport layer pe OSI sirf connection-oriented, jabki TCP/IP mein TCP aur UDP dono."

**Q4. Encapsulation kya hai?**
"Sender side pe data jaise-jaise upar ki layer se neeche jaata hai, har layer apna header jodti hai aur pichhli layer ke PDU ko apna payload bana leti hai. Application data se segment, phir packet, phir frame (header ke saath trailer bhi), aur aakhir mein bits. Receiver side pe ulta hota hai, jise de-encapsulation kehte hain, jahan har layer apna header hata deti hai."

**Q5. PDUs?**
"Application/Presentation/Session pe data ya message, Transport pe segment (TCP) ya datagram (UDP), Network pe packet, Data Link pe frame, aur Physical pe bits."

**Q6. Devices aur layers?**
"Hub aur repeater Physical layer pe kaam karte hain. Switch, bridge aur access point Data Link pe, MAC address ke basis par. Router Network layer pe, IP address ke basis par."

**Q7. MAC vs IP?**
"MAC address 48-bit physical (hardware) address hai, NIC mein hota hai, aur sirf local network (hop-to-hop) mein kaam aata hai. IP address logical address hai, network location batata hai, aur end-to-end source se destination tak same rehta hai (bina NAT ke)."

**Q8. Session aur Presentation layer?**
"Session layer devices ke beech sessions start, maintain aur terminate karti hai aur synchronization checkpoints deti hai. Presentation layer data ka translation (formats), encryption aur compression handle karti hai."

**Q9. Data link ke sub-layers?**
"Do sub-layers: LLC (Logical Link Control), jo upar wali Network layer se interface aur flow/error control handle karti hai, aur MAC (Media Access Control), jo medium access aur MAC addressing handle karti hai."

**Q10. Router se guzarte waqt kya change hota hai?**
"IP addresses same rehte hain (bina NAT). Router ek naya Layer 2 frame banata hai, to source aur destination MAC addresses badal jaate hain. Saath hi TTL 1 se kam hota hai aur IP header checksum dobara calculate hota hai."

**Q11. ARP kis layer mein?**
"ARP IP address se MAC address resolve karta hai. Ye Layer 2 aur 3 ke beech aata hai, isliye kuch books ise Data Link aur kuch Network layer mein rakhte hain. Zyada tar notes mein ise Network layer ka protocol bataya jaata hai, par ye ek known ambiguity hai."

**Q12. OSI kyun padhte hain jab internet TCP/IP pe chalta hai?**
"OSI ek common vocabulary deta hai, jaise 'Layer 2 switch' ya 'Layer 7 load balancer'. Troubleshooting mein bhi ye layer-by-layer problem isolate karne mein help karta hai. Concepts samajhne ke liye ye ek acha reference hai."

### Cross-question Traps

1. **"Presentation layer TCP/IP mein kahan hai?"** Trap. **Sahi:** TCP/IP mein alag Presentation layer nahi hai, ye Application layer mein merge hai (apps/libraries khud encryption, formatting handle karte hain).
2. **"Segment aur packet mein kya farak hai?"** Trap. **Sahi:** Segment Transport layer ka PDU (TCP header + data) hai; packet Network layer ka PDU (IP header + segment). Packet segment ko **contain** karta hai.
3. **"Kya sirf Data Link layer trailer lagati hai?"** Haan, FCS (CRC) trailer ke roop mein, standard Ethernet ke case mein. (Zyadatar upper layers sirf header jodti hain.)

---

## 10. MCQ Practice

**Q1.** OSI model mein routing kis layer ka kaam hai?
(a) Data Link (b) Network (c) Transport (d) Session
**Ans: (b).** Network layer routing aur logical addressing karti hai.

**Q2.** Data Link layer ka PDU kya hai?
(a) Packet (b) Segment (c) Frame (d) Bit
**Ans: (c).**

**Q3.** Process-to-process delivery kis layer ki responsibility hai?
(a) Data Link (b) Network (c) Transport (d) Application
**Ans: (c).** Port numbers se.

**Q4.** TCP/IP model mein kitni layers hain (standard)?
(a) 3 (b) 4 (c) 5 (d) 7
**Ans: (b).**

**Q5.** Encryption aur compression OSI ki kaun si layer karti hai?
(a) Session (b) Application (c) Presentation (d) Transport
**Ans: (c).**

**Q6.** Kaun sa device Layer 2 par kaam karta hai?
(a) Hub (b) Router (c) Switch (d) Repeater
**Ans: (c).**

**Q7.** Ek 200-byte message pe Transport 20, Network 20, Data Link (header+trailer) 18 bytes jodte hain. Total size?
(a) 238 (b) 240 (c) 258 (d) 218
**Ans: (c).** 200 + 20 + 20 + 18 = 258.

**Q8.** Router se guzarte waqt kaun sa address (bina NAT) change hota hai?
(a) Source IP (b) Destination IP (c) Source MAC (d) Port number
**Ans: (c).** MAC addresses har hop pe badalte hain.

**Q9.** Frame ke end mein FCS kis layer ka hissa hai?
(a) Network (b) Data Link (c) Physical (d) Transport
**Ans: (b).**

**Q10.** Kaun sa statement sahi hai?
(a) OSI practical model hai (b) TCP/IP mein 7 layers hain (c) TCP/IP mein Session aur Presentation alag layers nahi hain (d) UDP Network layer protocol hai
**Ans: (c).**

**Q11.** Hop-to-hop delivery kis layer ki responsibility hai?
(a) Physical (b) Data Link (c) Network (d) Transport
**Ans: (b).**

**Q12.** Ethernet mein TCP segment ka maximum data (MSS, bina options ke) kitna hota hai?
(a) 1500 (b) 1480 (c) 1460 (d) 1518
**Ans: (c).** 1500 - 20 (IP) - 20 (TCP) = 1460 bytes.

---

## 11. Quick Revision Cheat-Sheet

- **OSI (7 -> 1):** Application, Presentation, Session, Transport, Network, Data Link, Physical. Mnemonic: *All People Seem To Need Data Processing*.
- **PDUs:** Data -> **Segment** -> **Packet** -> **Frame** -> **Bits**. **Addresses:** Port (L4), IP (L3), MAC (L2).
- **Devices:** Hub/Repeater (L1), Switch/Bridge/AP (L2), Router (L3). **Delivery:** L2 hop-to-hop, L3 host-to-host, L4 process-to-process.
- **TCP/IP (4 layers):** Application (= OSI 5+6+7), Transport, Internet, Network Access (= OSI 1+2). Real Internet isi pe chalta hai; OSI sirf reference.
- **Encapsulation:** upar se neeche header add; **Data Link ke saath trailer (FCS)** bhi. De-encapsulation: neeche se upar header remove.
- **Router par:** IP same, **MAC badalta hai**, TTL kam, checksum update. **Header sizes:** Ethernet 14 + 4, IPv4 20, TCP 20, UDP 8, **MSS = 1460** (MTU 1500).
- **Placement ambiguities:** ARP (L2/L3), ICMP (L3), DHCP/DNS (App), TLS (Presentation/between), OSPF (L3), RIP/BGP (App by transport, routing by function).

---

> **Part 2 complete.** Next: **Part 3: Physical Layer** (signals, multiplexing, switching, impairments, Nyquist/Shannon, delay numericals). Bolo **"next"**.
