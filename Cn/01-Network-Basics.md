# Part 1: Introduction & Network Basics

> Computer Networks for Placements | Hinglish notes | Part 1 of 18
> Is part mein: Network kya hai, types (PAN/LAN/MAN/WAN), topologies, transmission modes, cast types, client-server vs P2P, devices, media, aur performance metrics (bandwidth, throughput, latency, jitter, packet loss).

---

## 1. Computer Network kya hai?

### 1.1 Ye kya hai?
Jab **do ya zyada devices** (computer, phone, printer, server) kisi **medium** (cable ya wireless) se jude hote hain taaki wo **data share** kar sakein, use **Computer Network** kehte hain.

Network ke andar har device ko **node** (ya host) kehte hain, aur nodes ke beech ke raaste ko **link** kehte hain.

### 1.2 Real-life analogy
Socho ek **apartment society**. Har flat (device) ke paas apna address hai, society ke andar roads (links) hain, aur watchman/gate (router) bahar ki duniya se connection control karta hai. Flat 101 se flat 205 tak saaman pahunchana = ek device se dusre device tak data bhejna.

### 1.3 Kyun zaroori hai? (Uses)
Network ke bina har computer ek **island** hota. Network se:

| Use | Example |
|---|---|
| **Resource sharing** | Ek printer 50 log use karte hain; shared files; shared internet connection |
| **Communication** | Email, WhatsApp, video call |
| **Centralized data** | Company ka database ek server pe, sab employees access karte hain |
| **Cost saving** | Ek hi internet line/printer sab ke liye |
| **Reliability / backup** | Data ek jagah fail ho to dusri jagah copy mil jaati hai |
| **Scalability** | Naye users/devices aasani se add ho jaate hain |

### 1.4 Internet, Intranet, Extranet (bahut puchha jaata hai)

| Term | Matlab |
|---|---|
| **Internet** | Duniya bhar ke networks ka **network of networks**. Public hai. |
| **Intranet** | Ek organization ka **private** network (jaise company ka internal portal). Sirf employees access kar sakte hain. |
| **Extranet** | Intranet ka controlled hissa jo **bahar ke trusted logon** (partners, vendors) ko access deta hai. |

---

## 2. Network ke Types (size/area ke hisaab se)

### 2.1 Overview

```
PAN  <  LAN  <  MAN  <  WAN
(~10 m) (building/campus) (city) (country/world)
```

| Type | Full form | Coverage | Example | Speed / Ownership |
|---|---|---|---|---|
| **PAN** | Personal Area Network | ~1 to 10 m (apne aas paas) | Phone + Bluetooth earbuds, smartwatch | Technologies: Bluetooth, USB, NFC |
| **LAN** | Local Area Network | Ek room / building / campus (typically up to ~1 km) | College lab, office, ghar ka Wi-Fi | High speed (100 Mbps to 10 Gbps+), private ownership |
| **MAN** | Metropolitan Area Network | Ek city (~ 5 to 50 km range) | Cable TV network, city-wide ISP network, bank branches in city | Medium to high speed |
| **WAN** | Wide Area Network | Country / continent / duniya | **Internet**, bank ke branches poore India mein | Slower than LAN generally, leased lines / ISP use hoti hain |

> **Note:** Coverage ke exact km numbers textbooks mein thode alag hote hain. Interview mein "approx" bol kar concept pe focus karo. Internet sabse bada **WAN** example hai.

### 2.2 Chhote extra terms (ek line yaad rakho)
- **WLAN**: Wireless LAN (Wi-Fi).
- **CAN**: Campus Area Network (kai LANs ek campus mein jude hue).
- **SAN**: Storage Area Network (servers ko storage devices se jodta hai, data centers mein).

### 2.3 LAN vs WAN (comparison)

| Point | LAN | WAN |
|---|---|---|
| Area | Chhota (building/campus) | Bahut bada (country/world) |
| Speed | High | Comparatively low |
| Cost | Kam | Zyada |
| Ownership | Ek organization | Multiple / ISPs / public |
| Error rate | Kam | Zyada |
| Example | College lab | Internet |

---

## 3. Network Topology

### 3.1 Ye kya hai?
**Topology** = network ke devices ka **layout/arrangement**. Do tarah ki hoti hai:
- **Physical topology**: cables aur devices actual mein kaise rakhe hain.
- **Logical topology**: data actual mein kaise flow karta hai.

### 3.2 Analogy
Ek shehar ke raaste: kahin ek hi main road hai jisse sab gali judi hai (bus), kahin ek chowk se sab raaste nikalte hain (star), kahin gol chakkar (ring).

### 3.3 Bus Topology

```
   [PC1]    [PC2]    [PC3]    [PC4]
     |        |        |        |
 ====+========+========+========+====   <- Backbone (single cable)
   (T)                            (T)   T = Terminator
```

- Sab devices ek **common backbone cable** se jude hote hain.
- Dono ends pe **terminator** lagta hai (signal reflection roke).
- Data sab devices tak jaata hai; sirf matching address wala accept karta hai.
- **Pros:** Sasta, kam cable, setup aasan.
- **Cons:** Backbone toot gaya to **poora network down**. Zyada devices = zyada collisions, slow. Fault dhundhna mushkil.
- Old Ethernet (10Base2/10Base5 coaxial) isi pe chalta tha. Aaj kal rarely use hota hai.

### 3.4 Star Topology

```
         [PC1]
           |
[PC4] --- [HUB/SWITCH] --- [PC2]
           |
         [PC3]
```

- Sab devices ek **central device (switch/hub)** se jude hote hain.
- **Aaj ke LANs mein sabse common.**
- **Pros:** Ek device fail hua to baaki chalte hain, naya device add karna easy, fault dhundhna easy.
- **Cons:** **Central device fail = poora network down (single point of failure)**. Cable zyada lagta hai bus se.
- Links = **n** (n devices ke liye n cables, central device alag).

### 3.5 Ring Topology

```
      [PC1]
     /     \
 [PC4]     [PC2]
     \     /
      [PC3]
```

- Har device **exactly 2 neighbours** se jaata hai, aur ek **closed loop** banta hai.
- Data ek direction (ya dual ring mein dono) mein ghoomta hai. Token Ring isi pe tha (token pakdo, tab bhejo).
- **Pros:** Orderly data flow, collision kam (token se), performance heavy load mein bhi theek.
- **Cons:** Ek node/link fail = pura ring affected (single ring mein). Naya device add karne pe network disturb. Dual ring se reliability badhti hai.
- Links = **n**.

### 3.6 Mesh Topology

```
  [A] ------- [B]
   | \       / |
   |   \   /   |
   |     X     |
   |   /   \   |
   | /       \ |
  [D] ------- [C]
```

- **Full mesh:** Har device **har dusre device** se directly jaata hai.
- **Formulas (bahut important):**
  - Links = **n(n-1)/2**
  - Har device pe ports = **n - 1**
- **Pros:** Bahut reliable (ek link fail ho to alternate path), dedicated link = fast, secure.
- **Cons:** Bahut mehenga, cable aur ports bahut zyada, install/manage mushkil.
- **Partial mesh:** Kuch devices hi sab se jude, baaki kam links se. Internet backbone jaisa.

### 3.7 Tree Topology

```
              [Root Switch]
             /             \
      [Switch A]         [Switch B]
       /     \             /     \
    [PC1]   [PC2]       [PC3]   [PC4]
```

- **Star + Bus** ka mix, **hierarchical** structure.
- **Pros:** Scalable, branch-wise management (department-wise).
- **Cons:** Root/backbone fail = branches disconnect. Cabling bada.
- College/company ke LAN mein common.

### 3.8 Hybrid Topology
Do ya zyada alag topologies ko mila kar banaya gaya network (jaise star + ring). Real-world mein almost sab bade networks hybrid hote hain. Flexible hai, par design complex aur costly.

### 3.9 Topology Comparison Table

| Topology | Cables / Links (n nodes) | Failure ka impact | Cost | Aaj use |
|---|---|---|---|---|
| Bus | 1 backbone + n drop lines | Backbone fail = sab down | Sabse kam | Rare |
| Star | n | Centre fail = sab down; ek node fail = sirf wo | Medium | **Sabse common (LAN)** |
| Ring | n | Single ring mein ek fail = affected | Medium | Rare (SONET/FDDI jaisa dual ring) |
| Mesh | n(n-1)/2 | Bahut resilient | Sabse zyada | Backbone/WAN (partial) |
| Tree | n - 1 (approx, hierarchical) | Parent fail = child branch down | Medium | Large LAN |

---

## 4. Transmission Modes

Do devices ke beech data **kis direction mein** ja sakta hai, uske 3 modes hain.

```
SIMPLEX        A ------------> B            (sirf ek direction)

HALF-DUPLEX    A <-----------> B            (dono direction, par ek time mein ek hi)

FULL-DUPLEX    A <===========> B            (dono direction, ek saath)
```

| Mode | Direction | Analogy | Real example |
|---|---|---|---|
| **Simplex** | Sirf one-way | Radio/TV broadcast, ya sirf announcement | Keyboard to computer, TV broadcast, CCTV camera to monitor |
| **Half-duplex** | Two-way, **ek time pe ek hi** | **Walkie-talkie** ("Over") | Hub-based Ethernet (purana), walkie-talkie |
| **Full-duplex** | Two-way, **simultaneous** | **Phone call** | Modern switched Ethernet, mobile call |

> **Interview point:** Hub half-duplex hota hai (collisions hote hain). Modern switch ports full-duplex chalte hain, isliye collision nahi hote.

---

## 5. Unicast, Multicast, Broadcast (aur Anycast)

| Type | Matlab | Analogy | Example |
|---|---|---|---|
| **Unicast** | **One-to-one** | Kisi ek aadmi ko phone call | Aap ek website khol rahe ho (aap aur server) |
| **Multicast** | **One-to-many (selected group)** | WhatsApp group message | IPTV, video conferencing, stock tickers |
| **Broadcast** | **One-to-all** | College mein sab ko PA system pe announcement | ARP request, DHCP Discover |
| **Anycast** | **One-to-nearest** (group mein se sabse paas wala) | Nearest ATM | DNS root servers, CDN (IPv6 mein officially, IPv4 mein bhi use hota hai) |

> Detail mein IP addressing (Part 5) mein dekhenge (multicast = Class D, broadcast addresses, etc.).

---

## 6. Client-Server vs Peer-to-Peer (P2P)

### 6.1 Analogy
- **Client-Server:** Restaurant. Aap (client) order dete ho, kitchen (server) bana ke deta hai. Kitchen sabka order sambhalta hai.
- **P2P:** Dost aapas mein notes exchange kar rahe hain. Koi ek "boss" nahi, sab barabar.

### 6.2 Comparison

| Point | Client-Server | Peer-to-Peer |
|---|---|---|
| Structure | Dedicated **server** + **clients** | Sab nodes equal (peer) |
| Role | Server = service deta hai, client = maangta hai | Har peer client bhi aur server bhi |
| Control | Centralized | Decentralized |
| Security / Management | Aasaan (ek jagah) | Mushkil |
| Cost | Server ki wajah se zyada | Kam |
| Scalability | Server capacity pe depend | Peers badhne par network aur strong |
| Single point of failure | Server fail = service band | Nahi (ek peer gaya to bhi chalta hai) |
| Example | Web (browser + web server), email | BitTorrent, blockchain networks |

---

## 7. Network Devices

Pehle ek **mind map**: kaun sa device kis OSI layer pe kaam karta hai (OSI model Part 2 mein detail se).

```
Layer 1 (Physical)   : Repeater, Hub, Modem (signal level)
Layer 2 (Data Link)  : Switch, Bridge, Access Point (MAC address level)
Layer 3 (Network)    : Router, Layer-3 Switch (IP address level)
Layer 4-7            : Gateway, Firewall (load balancer etc.)
```

### 7.1 Repeater (Layer 1)
- Signal ko **regenerate/amplify** karta hai taaki wo door tak jaa sake (cable mein attenuation hota hai).
- Analogy: Cricket stadium mein doosre sire tak awaaz pahunchane wala loudspeaker.
- Kuch samajhta nahi, bas signal aage badhata hai. 2 ports.

### 7.2 Hub (Layer 1)
- **Multi-port repeater.** Jo data ek port pe aata hai, wo **baaki sab ports pe copy** kar deta hai (broadcast).
- Na MAC address dekhta, na intelligence. **Dumb device.**
- Ek hi **collision domain** aur ek hi **broadcast domain**.
- Half-duplex. Aaj kal practically obsolete.

### 7.3 Bridge (Layer 2)
- Do LAN segments ko jodta hai aur **MAC address** dekh kar decide karta hai frame forward karna hai ya nahi.
- Segments ke beech **collision domain todta hai**.
- Usually 2 ports, software-based. Switch iska advanced version hai.

### 7.4 Switch (Layer 2)
- Multi-port bridge (hardware-based, fast).
- **MAC address table** seekhta hai, aur frame sirf **sahi port pe** bhejta hai (hub ki tarah sabko nahi).
- **Har port apna collision domain** hota hai. Par saare ports (VLAN ke bina) **ek hi broadcast domain** mein hote hain.
- Full-duplex possible.

### 7.5 Router (Layer 3)
- **Alag-alag networks ko jodta hai** aur **IP address** dekh kar packet ka **best path** decide karta hai (routing).
- **Har interface ek alag broadcast domain** hota hai (router broadcast ko aage nahi jaane deta).
- Ghar ka Wi-Fi router actually router + switch + access point + modem ka combo hota hai.

### 7.6 Gateway
- Aisa device/software jo **do bilkul alag protocol/architecture wale networks** ko jodta hai aur **protocol translation** karta hai.
- Higher layers (up to application layer) pe kaam kar sakta hai.
- Yaad rakho: **Default gateway** (IP config mein jo router ka IP hota hai) = aapka network ka exit point. Dono "gateway" ek hi cheez nahi hain, context dekho. Practically default gateway usually router hi hota hai.

### 7.7 Modem
- **Modulator + Demodulator.** Digital data (computer) ko analog signal (telephone/cable line) mein badalta hai aur wapas.
- ISP ki line (DSL/cable/fiber ONT) se aapke ghar ke router tak data lata hai.

### 7.8 Access Point (AP)
- **Wireless devices ko wired network se jodta hai** (Wi-Fi signal deta hai). Layer 2 device, wireless-to-wired bridge ki tarah.

### 7.9 Hub vs Switch vs Router (sabse zyada puchha jaane wala)

| Point | Hub | Switch | Router |
|---|---|---|---|
| OSI Layer | 1 (Physical) | 2 (Data Link) | 3 (Network) |
| Address use karta hai | Koi nahi | **MAC** | **IP** |
| Data bhejta hai | Sab ports pe (broadcast) | Sirf destination port pe | Best path pe, doosre network mein |
| Collision domain | Poora hub = 1 | **Har port = 1** | Har interface = 1 |
| Broadcast domain | 1 | 1 (VLAN ke bina) | **Har interface alag** |
| Intelligence | Nahi | Medium (MAC table) | High (routing table) |
| Duplex | Half | Full | Full |
| Kaam | Devices jodna | LAN ke andar devices jodna | Alag networks jodna |
| Speed | Slow | Fast | Switch se thoda slow (zyada processing) |

---

## 8. Transmission Media

### 8.1 Ye kya hai?
Wo **physical path** jis se signal ek jagah se dusri jagah jaata hai. Do categories: **Guided (wired)** aur **Unguided (wireless)**.

```
Transmission Media
 |-- Guided (Wired)
 |     |-- Twisted Pair (UTP, STP)
 |     |-- Coaxial Cable
 |     |-- Optical Fiber
 |-- Unguided (Wireless)
       |-- Radio waves, Microwave, Infrared, Satellite
```

### 8.2 Twisted Pair Cable
- Copper wires ke **pairs jo ek dusre pe twist** kiye hote hain. Twisting se **noise/interference (crosstalk) kam** hota hai.
- **UTP (Unshielded Twisted Pair):** Sabse common, sasta (LAN cables, Cat5e/Cat6). Connector: **RJ-45**.
- **STP (Shielded):** Upar metal shield, noise se zyada protection, mehenga.
- **Max segment length (Ethernet): 100 m.** Uske baad repeater/switch chahiye.

| Category | Typical speed (Ethernet) | Note |
|---|---|---|
| Cat5e | up to 1 Gbps | Common |
| Cat6 | 1 Gbps (10 Gbps short distance ~55 m) | |
| Cat6a | 10 Gbps up to 100 m | |

### 8.3 Coaxial Cable
- Center copper conductor + insulator + metal shield + outer jacket.
- UTP se zyada shielding aur bandwidth. Cable TV, purane Ethernet (10Base2/10Base5) mein use hota tha.
- Connector: BNC / F-type.

### 8.4 Optical Fiber
- Data **light pulses** ke roop mein glass/plastic ke thread mein jaata hai (total internal reflection se).
- **Pros:** Bahut high bandwidth, bahut door tak (tens of km), **EMI se immune**, secure (tapping mushkil), kam attenuation.
- **Cons:** Mehenga, install/jodna mushkil, fragile.
- **Single-mode fiber (SMF):** Patla core, ek light path, **long distance** (tens of km), laser use hota hai.
- **Multi-mode fiber (MMF):** Moti core, multiple light paths, **short distance** (building/campus), LED use hota hai.

### 8.5 Wireless (Unguided) Media

| Type | Use | Note |
|---|---|---|
| Radio waves | Wi-Fi, Bluetooth, FM radio, mobile | Walls cross kar lete hain, omnidirectional |
| Microwave | Point-to-point links, satellite ground links | Line-of-sight chahiye |
| Infrared | TV remote | Bahut short range, line-of-sight, deewar nahi paar karta |
| Satellite | GPS, DTH TV, remote areas internet | High latency (geostationary ka propagation delay bada) |

### 8.6 Guided Media Comparison

| Point | Twisted Pair | Coaxial | Fiber |
|---|---|---|---|
| Medium | Copper | Copper | Glass/plastic (light) |
| Cost | Sabse kam | Medium | Sabse zyada |
| Bandwidth | Low-Medium | Medium | **Very high** |
| Noise/EMI immunity | Kam (UTP) | Better | **Immune** |
| Distance | ~100 m | Hundreds of metres | Km (tens of km) |
| Use | LAN | Cable TV | Backbone, ISP |

---

## 9. Performance Metrics

### 9.1 Bandwidth
- Link ki **maximum data carrying capacity** (kitna data per second bhej sakte ho), measured in **bits per second (bps)**: Kbps, Mbps, Gbps.
- Analogy: **Road ki chaudai (lanes)**. Jitni zyada lanes, utni zyada gaadiyan ek saath nikal sakti hain.
- (Technical note: signal processing mein bandwidth ka matlab frequency range in Hz bhi hota hai. Placement CN mein mostly "data rate" wala matlab hota hai. Physical Layer mein Hz wala matlab dekhenge.)

### 9.2 Throughput
- **Actual data rate jo real mein mil raha hai**, bandwidth se hamesha **kam ya barabar**.
- Analogy: Road 4 lane hai (bandwidth), par traffic jam/signals ki wajah se gaadiyan actual mein kam nikal rahi hain (throughput).
- Throughput kam hone ke reasons: congestion, errors/retransmissions, protocol overhead (headers), device limits.

### 9.3 Latency (Delay)
- Ek packet ko **source se destination tak pahunchne mein jo total time** lagta hai.
- Analogy: Gaadi ko A se B tak pahunchne mein kitna **time** laga.

```
Total Latency = Transmission Delay + Propagation Delay + Queuing Delay + Processing Delay

Transmission Delay = Packet size (bits) / Bandwidth (bps)
Propagation Delay  = Distance (m) / Propagation speed (m/s)
```

- **RTT (Round Trip Time)** = packet jaane aur uska reply aane ka total time (ping isi ko dikhata hai).
- Detailed numericals Part 3 mein bhi aayenge.

### 9.4 Jitter
- **Packets ke delay mein variation.** (Agar har packet barabar delay se aaye to jitter 0.)
- Analogy: Bus har 10 min pe aani chahiye, par kabhi 5 min, kabhi 20 min mein aati hai. Ye unpredictability = jitter.
- Voice/video call, gaming, live streaming ko bahut affect karta hai. Normal file download pe fark kam padta hai.

### 9.5 Packet Loss
- Kuch packets **destination tak pahunchte hi nahi** (congestion, buffer overflow, bad link, errors ki wajah se).
- Percentage mein measure hota hai. TCP lost packets ko retransmit karta hai, UDP nahi.

### 9.6 Quick relation: Bandwidth vs Latency
- **Bandwidth** = ek second mein kitna bhej sakte ho (**kitna zyada**).
- **Latency** = ek packet ko jaane mein kitna time lagta hai (**kitni jaldi**).
- Pipe ki analogy: Pipe kitni **moti** hai = bandwidth. Pipe kitni **lambi** hai = latency. Moti pipe se zyada paani ek saath aata hai, par pehli boond pahunchne ka time pipe ki lambai se decide hota hai.

### 9.7 Summary Table

| Metric | Kya measure karta hai | Unit | Achha value |
|---|---|---|---|
| Bandwidth | Max capacity | bps, Mbps, Gbps | Zyada |
| Throughput | Actual speed | bps | Bandwidth ke paas |
| Latency | Delay | ms | Kam |
| Jitter | Delay variation | ms | Kam |
| Packet loss | Kho gaye packets | % | 0 ke paas |

---

## 10. Numericals (Solved)

> **Dhyan rakho (bahut common galti):** Bandwidth **bits** mein hota hai (Mbps), file size **bytes** mein (MB). **1 byte = 8 bits.** Isliye pehle MB ko Mb (megabits) mein badlo. (Yahan decimal prefix lete hain: 1 MB = 10^6 bytes, 1 Mbps = 10^6 bits/s.)

### Numerical 1: Mesh topology mein links aur ports
**Q.** Ek full mesh network mein 10 devices hain. Total links aur har device pe kitne ports chahiye?

**Solution:**
- n = 10
- Links = n(n-1)/2 = 10 x 9 / 2 = 90 / 2 = **45 links**
- Ports per device = n - 1 = 10 - 1 = **9 ports**

### Numerical 2: Mesh se devices nikaalna
**Q.** Full mesh mein 28 links hain. Devices kitne hain?

**Solution:**
- n(n-1)/2 = 28, to n(n-1) = 56
- n = 8 try karo: 8 x 7 = 56. Sahi.
- **n = 8 devices**

### Numerical 3: File transfer time (ideal)
**Q.** 100 MB ki file 100 Mbps link pe bhejni hai. Ideal time kitna lagega?

**Solution:**
- File size = 100 MB = 100 x 8 = **800 Mb** (megabits)
- Bandwidth = 100 Mbps
- Time = 800 Mb / 100 Mbps = **8 seconds**

### Numerical 4: Throughput aur utilization
**Q.** Upar wali file actual mein 16 s mein transfer hui. Throughput aur link utilization nikalo.

**Solution:**
- Throughput = 800 Mb / 16 s = **50 Mbps**
- Utilization = Throughput / Bandwidth = 50 / 100 = **50%**

### Numerical 5: Transmission + Propagation delay (intro)
**Q.** 1000 bytes ka packet, 1 Mbps link, distance 2000 km, propagation speed 2 x 10^8 m/s. Total delay (queuing aur processing ignore karo) nikalo.

**Solution:**
- Packet size = 1000 bytes = 8000 bits
- Transmission delay = 8000 bits / (1 x 10^6 bps) = 0.008 s = **8 ms**
- Propagation delay = 2000 km / (2 x 10^8 m/s) = (2 x 10^6 m) / (2 x 10^8 m/s) = 0.01 s = **10 ms**
- Total delay = 8 + 10 = **18 ms**

### Practice Problems (answers neeche)

1. Full mesh mein 15 devices ke liye total links aur har device pe ports kitne honge?
2. 5 MB ki file ko 20 Mbps link pe bhejne ka ideal time? (1 MB = 8 Mb lo)
3. 20 Mbps link pe 10 MB ki file 10 s mein download hui. Throughput aur utilization?
4. Star topology mein 50 nodes hain. Total cables (links) kitne? Central switch fail ho jaye to kya hoga?
5. 500 bytes ka packet, 4 Mbps link. Transmission delay?

**Answers:**
1. Links = 15 x 14 / 2 = **105**; Ports = **14**
2. 5 MB = 40 Mb; Time = 40 / 20 = **2 s**
3. 10 MB = 80 Mb; Throughput = 80 / 10 = **8 Mbps**; Utilization = 8 / 20 = **40%**
4. **50 links**; central switch fail hone par poora network down (single point of failure).
5. 500 bytes = 4000 bits; delay = 4000 / (4 x 10^6) = 0.001 s = **1 ms**

---

## 11. Common Mistakes & Confusions

1. **Bandwidth aur speed ko same samajhna.** Bandwidth capacity hai, speed (throughput) actual hai. "Zyada bandwidth = kam latency" galat hai. Dono alag hain.
2. **Mbps vs MBps.** Mbps = megabits/sec, MBps = megabytes/sec. 100 Mbps = 12.5 MB/s (100/8).
3. **Hub aur switch ko same samajhna.** Hub sab ko bhejta hai, switch sirf destination ko.
4. **Switch broadcast domain todta hai** (galat). Switch **collision domain** todta hai; broadcast domain **router (ya VLAN)** todta hai.
5. **Star topology fail nahi hoti** (galat). Central device = single point of failure.
6. **Mesh formula n(n-1)/2** bhoolna, ya ports ko bhi n(n-1)/2 bol dena. Ports = **n-1** per device.
7. **Internet aur WWW ko same samajhna.** Internet = infrastructure (networks). WWW = us par chalne wali ek service (websites, HTTP).
8. **Modem aur router ko same samajhna.** Modem = ISP line se signal convert karta hai; router = devices ko network mein route karta hai.

---

## 12. Interview Corner

### Frequently Asked Questions

| # | Question | Kitna frequently? |
|---|---|---|
| 1 | Computer Network kya hota hai? Uses? | **Very frequent** |
| 2 | LAN, MAN, WAN mein difference? | **Very frequent** |
| 3 | Network topologies kaun si hain? Star topology ke pros/cons? | **Very frequent** |
| 4 | Hub, Switch, Router mein difference? | **Very frequent** |
| 5 | Simplex, half-duplex, full-duplex? | **Very frequent** |
| 6 | Bandwidth vs Throughput vs Latency? | **Very frequent** |
| 7 | Client-server vs P2P? | Frequent |
| 8 | Unicast, multicast, broadcast? | Frequent |
| 9 | Internet vs Intranet vs Extranet? | Sometimes |
| 10 | Jitter kya hai, kahan matter karta hai? | Sometimes |
| 11 | Twisted pair vs coaxial vs fiber? | Sometimes |
| 12 | Gateway kya hai? Default gateway kya hota hai? | Sometimes |

### Model Answers (bol ke practice karo)

**Q1. Computer Network kya hai?**
"Computer network do ya zyada devices ka group hota hai jo wired ya wireless medium se jude hote hain taaki data aur resources share kar sakein, jaise files, printer ya internet. Iske uses hain communication, resource sharing, centralized data management aur cost saving."

**Q2. LAN, MAN, WAN mein difference?**
"LAN ek chhote area jaise building ya campus ko cover karta hai aur high speed deta hai. MAN ek city ko cover karta hai. WAN country ya duniya ko cover karta hai, jaise Internet. Area badhne ke saath cost aur latency badhti hai aur speed generally kam hoti jaati hai."

**Q3. Star topology ke pros/cons?**
"Star mein sab devices ek central switch se jude hote hain. Fayde: ek node fail ho to baaki chalte hain, naya device add karna aasan, fault finding aasan. Nuksan: central switch fail ho gaya to poora network down ho jaata hai, aur cable zyada lagta hai. Isliye ye aaj ke LANs mein sabse common hai."

**Q4. Hub, Switch, Router mein difference?**
"Hub layer 1 pe kaam karta hai aur data sab ports pe bhejta hai. Switch layer 2 pe MAC address table use karke data sirf sahi port pe bhejta hai. Router layer 3 pe IP address dekh kar alag networks ko jodta hai aur best path choose karta hai. Hub poora ek collision domain hota hai, switch mein har port alag collision domain hota hai, aur router har interface pe alag broadcast domain banata hai."

**Q5. Simplex, half-duplex, full-duplex?**
"Simplex mein data sirf ek direction mein jaata hai, jaise keyboard se computer. Half-duplex mein dono directions mein ja sakta hai par ek time pe ek hi, jaise walkie-talkie. Full-duplex mein dono directions mein ek saath, jaise phone call."

**Q6. Bandwidth, throughput, latency?**
"Bandwidth link ki maximum capacity hai (bps mein). Throughput actual mili hui speed hai jo bandwidth se kam hoti hai. Latency ek packet ko source se destination tak pahunchne mein lagne wala time hai. Road ki analogy: bandwidth lanes ki sankhya, throughput asli traffic flow, latency ek gaadi ka travel time."

**Q7. Client-server vs P2P?**
"Client-server mein ek dedicated server services deta hai aur clients request karte hain; management centralized hota hai par server single point of failure hai. P2P mein har node client aur server dono hota hai; koi central control nahi hota, jaise BitTorrent."

**Q8. Unicast, multicast, broadcast?**
"Unicast one-to-one hai, multicast one-to-selected-group, aur broadcast one-to-all. Example: web browsing unicast hai, video conferencing multicast, aur ARP request broadcast."

**Q9. Internet vs Intranet vs Extranet?**
"Internet global public network hai. Intranet ek organization ka private network hai. Extranet intranet ka controlled access hai jo partners ya vendors ko diya jaata hai."

**Q10. Jitter kya hai?**
"Jitter packets ke delay mein variation hai. Voice ya video call mein ye bahut matter karta hai kyunki packets alag-alag time pe aayenge to awaaz ya video kat kat ke chalegi."

**Q11. Twisted pair vs coaxial vs fiber?**
"Twisted pair sasta hai aur LAN mein use hota hai (100 m tak). Coaxial mein zyada shielding aur bandwidth hai, cable TV mein use hota hai. Fiber light se data bhejta hai, bahut high bandwidth, lambi distance aur EMI immunity deta hai par mehenga hai."

**Q12. Gateway kya hai?**
"Gateway aisa device hai jo alag protocols wale networks ko jodta hai aur translation karta hai. Default gateway wo IP address hai jo aapke device ko local network se bahar jaane ke liye use karna hota hai, usually router ka IP."

### Cross-question Traps (interviewer yahan fasate hain)

1. **"Switch ka broadcast domain kitna hota hai?"** Trap: Log bol dete hain "har port alag broadcast domain". **Sahi:** VLAN ke bina poora switch **ek hi broadcast domain**; collision domain har port ka alag. Broadcast domain router ya VLAN todta hai.
2. **"Zyada bandwidth matlab internet fast, hai na?"** Trap. **Sahi:** Bandwidth capacity hai; page load kitni jaldi hota hai ye **latency aur throughput** dono pe depend karta hai. Satellite internet mein bandwidth zyada ho sakti hai par latency bahut high hoti hai.

---

## 13. MCQ Practice

**Q1.** Kaun sa topology sabse zyada cables maangta hai (n devices ke liye)?
(a) Bus (b) Star (c) Ring (d) Mesh
**Ans: (d).** Full mesh mein n(n-1)/2 links lagte hain.

**Q2.** Full mesh mein 6 devices ke liye total links?
(a) 12 (b) 15 (c) 30 (d) 6
**Ans: (b).** 6 x 5 / 2 = 15.

**Q3.** Ek hub kaunse OSI layer pe kaam karta hai?
(a) Physical (b) Data Link (c) Network (d) Transport
**Ans: (a).** Hub Layer 1 device hai.

**Q4.** Walkie-talkie kaunsa transmission mode use karta hai?
(a) Simplex (b) Half-duplex (c) Full-duplex (d) Multiplex
**Ans: (b).** Dono directions, par ek time pe ek hi.

**Q5.** Aap ek 200 Mbps link pe 50 MB file ideal condition mein kitne time mein bhejoge? (1 MB = 8 Mb)
(a) 1 s (b) 2 s (c) 4 s (d) 8 s
**Ans: (b).** 50 MB = 400 Mb; 400 / 200 = 2 s.

**Q6.** Kaun sa device broadcast domain todta hai (default settings mein)?
(a) Hub (b) Switch (c) Router (d) Repeater
**Ans: (c).** Router. Switch sirf collision domain todta hai.

**Q7.** Ethernet mein UTP cable ki maximum segment length kitni hoti hai?
(a) 10 m (b) 100 m (c) 500 m (d) 1 km
**Ans: (b).** 100 m.

**Q8.** Delay mein variation ko kya kehte hain?
(a) Throughput (b) Bandwidth (c) Jitter (d) Latency
**Ans: (c).** Jitter.

**Q9.** Kaun sa cable EMI se immune hai?
(a) UTP (b) STP (c) Coaxial (d) Optical fiber
**Ans: (d).** Fiber light use karta hai, electrical interference nahi hota.

**Q10.** Star topology ka sabse bada nuksan?
(a) Costly cables (b) Central device single point of failure (c) Slow (d) Collision zyada
**Ans: (b).**

---

## 14. Quick Revision Cheat-Sheet

- **Network types:** PAN (~10 m) < LAN (building) < MAN (city) < WAN (country/world, e.g., Internet).
- **Topologies:** Bus (backbone fail = down), Star (centre fail = down, most common), Ring (loop), Mesh (**links = n(n-1)/2, ports = n-1**), Tree (hierarchical), Hybrid (mix).
- **Modes:** Simplex (one-way), Half-duplex (two-way, ek time pe ek), Full-duplex (two-way simultaneous). **Cast:** Unicast 1-1, Multicast 1-group, Broadcast 1-all.
- **Devices & layers:** Repeater/Hub (L1), Bridge/Switch/AP (L2), Router (L3). Hub = 1 collision domain; Switch = collision domain per port; Router = broadcast domain per interface.
- **Media:** UTP (100 m, RJ-45), Coaxial (cable TV), Fiber (light, high bandwidth, EMI-immune; SMF = long, MMF = short).
- **Metrics:** Bandwidth (capacity) >= Throughput (actual). Latency = transmission + propagation + queuing + processing. Jitter = delay variation.
- **Bits vs bytes:** 1 byte = 8 bits. Mbps / 8 = MB/s. File time = (size in bits) / bandwidth.

---

> **Part 1 complete.** Next: **Part 2: Network Models (OSI, TCP/IP, encapsulation)**. Bolo **"next"**.
