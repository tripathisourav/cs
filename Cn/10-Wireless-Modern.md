# Part 10: Wireless, Mobile & Modern Networking (Brief but Interview-Relevant)

> Computer Networks for Placements | Hinglish notes | Part 10 of 18
> Is part mein: Wi-Fi (802.11 standards, SSID, AP, connection process), Bluetooth, cellular generations (2G se 5G), Wi-Fi vs Ethernet, IoT networking (MQTT/CoAP), SDN, cloud networking (VPC, subnets, gateways), CDN aur edge computing.
> Ye section **brief** hai (roadmap ke hisaab se), isliye har topic mein sirf wahi jo interview/MCQ mein aata hai.
> Pichhla part (9): Network Security. Next (11): Network Tools & Troubleshooting.

---

## 1. Wi-Fi (IEEE 802.11)

### 1.1 Ye kya hai?
**Wi-Fi** = **WLAN (Wireless LAN)** technology, standard **IEEE 802.11.** Devices **radio waves** se **Access Point (AP)** ke through network se jude hote hain. (**Wi-Fi Alliance** certification/brand deta hai.)

### 1.2 Analogy
**Mobile tower jaisa, par ghar/office ke andar:** AP ek chhota "tower" hai jiske paas aap hawa mein se connect hote ho, cable ki zaroorat nahi.

### 1.3 Key terms

| Term | Matlab |
|---|---|
| **STA (Station)** | Wi-Fi client device (laptop, phone) |
| **AP (Access Point)** | Wireless devices ko **wired network se jodta hai** (Layer 2 bridge) |
| **SSID** | Network ka **naam** (jo list mein dikhta hai) |
| **BSSID** | AP ka **MAC address** |
| **BSS** | **Ek AP + uske clients** (infrastructure mode) |
| **ESS** | **Kai APs, same SSID**, ek bada network (**roaming** possible) |
| **IBSS / Ad hoc** | Bina AP ke, devices seedhe (peer-to-peer) |
| **Beacon** | AP har **~100 ms (102.4 ms)** mein SSID/rates/security broadcast karta hai |
| **Channel** | Frequency band ka ek hissa |

> Ghar ka "WiFi router" = **modem + router + switch + AP** ka combo.

### 1.4 Frequency bands aur channels

| Band | Range | Speed | Congestion/Interference | Channels |
|---|---|---|---|---|
| **2.4 GHz** | **Zyada** (deewar paar karta hai) | Kam | **Zyada** (microwave, Bluetooth, padosi) | **Non-overlapping sirf 3: 1, 6, 11** (20 MHz width) |
| **5 GHz** | Kam | **Zyada** | Kam | Bahut saare non-overlapping channels |
| **6 GHz** (Wi-Fi 6E/7) | Kam | Sabse zyada | Bahut kam (naya spectrum) | Bahut zyada (160/320 MHz wide possible) |

- **Kyun 2.4 GHz zyada range?** Wavelength `lambda = c / f`: 2.4 GHz par ~**12.5 cm**, 5 GHz par ~**6 cm.** Lambi wavelength obstacles ko behtar paar karti hai.

### 1.5 802.11 standards (MCQ mein bahut aata hai)

| Standard | Wi-Fi naam | Year | Band | Max (theoretical) | Khaas |
|---|---|---|---|---|---|
| **802.11b** | - | 1999 | 2.4 GHz | **11 Mbps** | Pehla popular |
| **802.11a** | - | 1999 | **5 GHz** | **54 Mbps** | OFDM |
| **802.11g** | - | 2003 | 2.4 GHz | **54 Mbps** | b se compatible |
| **802.11n** | **Wi-Fi 4** | 2009 | 2.4 / 5 | up to **600 Mbps** | **MIMO** |
| **802.11ac** | **Wi-Fi 5** | 2013 | **5 GHz** | up to ~6.9 Gbps | **MU-MIMO (downlink)**, wider channels |
| **802.11ax** | **Wi-Fi 6 / 6E** | 2019+ | 2.4 / 5 (**6E: +6 GHz**) | up to **9.6 Gbps** | **OFDMA**, MU-MIMO up+down, **TWT** (battery), efficiency in crowd |
| **802.11be** | **Wi-Fi 7** | 2024 | 2.4 / 5 / 6 | up to ~46 Gbps | 320 MHz, 4096-QAM, **Multi-Link Operation** |

- **Real speed theoretical se bahut kam** hoti hai (overhead, distance, interference, half-duplex).
- **MIMO** = kai antennas se multiple data streams (speed/range badhti hai).

### 1.6 Wi-Fi ka access method
**CSMA/CA** (Part 4B): listen before talk, random backoff, **ACK**, optional **RTS/CTS** (hidden terminal ke liye). Wi-Fi **half-duplex** hai (ek time par ya send ya receive, shared medium).

### 1.7 Wi-Fi network se kaise judta hai? (step-by-step)
1. **Discovery:** AP **beacons** bhejta hai (passive scan), ya client **probe request** bhejta hai (active scan). Client AP chunta hai (SSID, signal strength).
2. **Authentication (802.11):** Open System auth (formality).
3. **Association:** Client **association request** -> AP **response** (Association ID milti hai). Ab client AP ka member hai.
4. **Security handshake:** **WPA2 4-way handshake / WPA3 SAE** se encryption keys.
5. **DHCP:** Client **DHCP Discover (broadcast)** bhejta hai, AP isse **wired LAN par bridge** karta hai, **router ka DHCP server** IP, mask, gateway, DNS deta hai.
6. **Internet access:** Client **ARP** se gateway ka MAC nikalta hai. Packets AP -> router (**NAT**) -> modem/ISP -> Internet.
- **Roaming:** ESS mein ek AP se doosre par jaate hue connection bina toote switch hota hai.

### 1.8 Wi-Fi vs Ethernet

| Point | Wi-Fi (wireless) | Ethernet (wired) |
|---|---|---|
| Medium | Radio waves | UTP/fiber cable |
| Speed | Kam/variable | **Zyada, stable** |
| Latency/Jitter | Zyada | **Kam** |
| Reliability | Interference, distance | **Zyada reliable** |
| Mobility | **Haan** | Nahi |
| Security | Air mein signal (encryption zaroori) | Physical access chahiye |
| Duplex | **Half** | **Full** (switch ke saath) |
| Access method | **CSMA/CA** | CSMA/CD (half) / none (full duplex) |
| Setup/cost | Aasan, cable nahi | Cabling cost |
| Use | Phones, laptops | Servers, desktops, backbone |

### 1.9 Extender vs Mesh
- **Range extender/repeater:** Signal repeat karta hai (throughput aksar aadha ho jaata hai).
- **Mesh Wi-Fi:** Kai nodes ek **single seamless network** (same SSID, roaming), behtar coverage.

---

## 2. Bluetooth aur chhoti-range technologies

### 2.1 Bluetooth
- **IEEE 802.15.1** se aaya, **PAN** technology. **2.4 GHz ISM band.**
- **FHSS (Frequency Hopping Spread Spectrum):** Classic Bluetooth **79 channels (1 MHz)** par **1600 hops/second** (har hop **625 us**), interference se bachne ke liye.
- **Piconet:** **1 Master + max 7 active slaves** (total 8 active). **Scatternet:** kai piconets ka jurna.
- **Range:** Class 2 ~**10 m**, Class 1 ~100 m.
- **Bluetooth Low Energy (BLE):** Bahut kam power (fitness bands, sensors, beacons), 40 channels (2 MHz).
- **Use:** Earbuds, keyboard/mouse, smartwatch, file share, IoT.

### 2.2 Chhoti-range ki aur technologies

| Tech | Range | Use |
|---|---|---|
| **NFC** | ~4 cm (13.56 MHz) | Contactless payment, tap-to-pair |
| **RFID** | cm se meters | Tags, tracking, access cards |
| **Zigbee** (802.15.4) | ~10-100 m, low power | Smart home, sensors |
| **Z-Wave** | ~30 m | Smart home |
| **LoRa/LoRaWAN** | **Kilometers**, **bahut low power, low data rate** (LPWAN) | Smart agriculture, meters |

### 2.3 Wi-Fi vs Bluetooth
| Point | Wi-Fi | Bluetooth |
|---|---|---|
| Purpose | Internet/LAN access | Device-to-device, accessories |
| Range | ~30-100 m | ~10 m (typical) |
| Speed | **Zyada** | Kam |
| Power | Zyada | **Kam** |
| Topology | Infrastructure (AP) | Piconet (master-slave) |
| Standard | 802.11 | 802.15.1 |

---

## 3. Cellular Networks (Mobile Generations)

### 3.1 Ye kya hai?
**Cellular network** mein poora area **cells** (hexagon jaise) mein baanta hota hai, har cell mein ek **base station (tower)**. Isse **limited frequencies ko baar-baar reuse** karke zyada users serve hote hain.

### 3.2 Concepts

| Concept | Matlab |
|---|---|
| **Cell / Base Station** | BTS (2G), NodeB (3G), **eNodeB (4G)**, **gNodeB (5G)** |
| **Frequency reuse** | Door-door ke cells mein **same frequency dobara** use (cluster size N, jaise 3, 4, 7) |
| **Handoff/Handover** | Call/data chalte hue **ek cell se doosre cell** mein jaana bina toote. **Hard** (pehle toota, phir juda) vs **Soft** (pehle judo, phir toot) |
| **Roaming** | Doosre operator/region ke network par service |
| **Core network** | Switching, authentication, billing, Internet gateway (4G: **EPC**, 5G: **5GC**) |
| **SIM** | Subscriber identity (IMSI) ka card |

### 3.3 Generations (MCQ ke liye table yaad karo)

| Gen | Year (approx.) | Technology | Switching / Data | Speed (typical) | Khaas |
|---|---|---|---|---|---|
| **1G** | 1980s | **AMPS** (analog) | Analog, circuit | ~2.4 kbps | **Sirf voice**, FDMA |
| **2G** | 1990s | **GSM** (TDMA), **CDMA (IS-95)** | **Digital**, circuit | ~9.6-14.4 kbps | **SMS, digital voice**, encryption |
| **2.5G / 2.75G** | late 90s-2000s | **GPRS / EDGE** | Packet data | GPRS ~114 kbps, **EDGE ~384 kbps** | Pehla mobile data |
| **3G** | 2000s | **UMTS/WCDMA**, CDMA2000 | Voice circuit + **data packet** | 384 kbps - 2 Mbps (**HSPA** ~14-42 Mbps) | Mobile internet, video call |
| **4G** | 2010s | **LTE / LTE-Advanced** | **All-IP, sirf packet switched** (voice **VoLTE**) | ~10-100 Mbps typical, peak up to ~1 Gbps | **OFDMA**, MIMO, HD streaming |
| **5G** | 2019+ | **5G NR** | All-IP, flexible | typical 100s Mbps, peak up to ~20 Gbps | **Low latency (1-10 ms)**, massive devices, **network slicing** |

### 3.4 5G ke teen use cases
| Use case | Matlab |
|---|---|
| **eMBB** (Enhanced Mobile Broadband) | Bahut high speed (4K/8K, AR/VR) |
| **URLLC** (Ultra-Reliable Low-Latency) | **~1 ms latency**, self-driving cars, remote surgery, industrial automation |
| **mMTC** (massive Machine-Type Comm.) | **10 lakh devices/km2** (IoT sensors) |

- **5G ki khaasiyat:** **mmWave** (24-100 GHz, bahut fast par kam range, kam obstacle-penetration), **sub-6 GHz** (behtar coverage), **massive MIMO**, **beamforming**, **network slicing** (ek physical network par alag virtual networks), **edge computing (MEC).**

### 3.5 4G vs 5G
| Point | 4G (LTE) | 5G (NR) |
|---|---|---|
| Peak speed | ~1 Gbps | **~20 Gbps** |
| Latency | ~30-50 ms | **~1-10 ms** |
| Device density | ~1 lakh/km2 | **~10 lakh/km2** |
| Spectrum | < 6 GHz | **sub-6 + mmWave** |
| Slicing | Nahi | **Haan** |

### 3.6 Mobile IP (concept, ek line)
Mobile device jab network badalta hai to **IP address same** rakhne ke liye **Mobile IP**: **Home Agent** (home network) aur **Care-of Address** (visited network) se packets forward (tunnel) hote hain.

---

## 4. IoT Networking Basics

### 4.1 Ye kya hai?
**IoT (Internet of Things)** = **sensors/actuators wale chhote devices** jo network se jude hain (smart bulb, fitness band, sensors, CCTV, smart meters).

### 4.2 Architecture
```
 Devices (sensors) --> Gateway --> Network (Wi-Fi/4G/LoRa) --> Cloud (storage, analytics) --> Apps/Dashboard
```

### 4.3 Connectivity options

| Tech | Range | Power | Data rate | Use |
|---|---|---|---|---|
| **Wi-Fi** | ~30-100 m | Zyada | High | Cameras, smart home |
| **BLE** | ~10-50 m | **Bahut kam** | Low | Wearables, beacons |
| **Zigbee/Z-Wave** | 10-100 m | Kam | Low | Smart home mesh |
| **LoRaWAN** | **km** | **Bahut kam** | **Bahut low** | Agriculture, metering |
| **NB-IoT / LTE-M** | Cellular coverage | Kam | Low | Smart meters, trackers |
| **5G mMTC** | Cellular | - | - | Massive IoT |

### 4.4 IoT protocols

| Protocol | Transport | Pattern | Khaas |
|---|---|---|---|
| **MQTT** | TCP (**1883**, TLS **8883**) | **Publish/Subscribe** via **broker** | Halka, **low bandwidth/battery**, **QoS 0/1/2** |
| **CoAP** | **UDP (5683)** | Request/response (RESTful) | **Constrained devices**, HTTP jaisa par halka |
| **HTTP/REST** | TCP | Request/response | Heavy, par simple |
| **AMQP** | TCP | Messaging queue | Enterprise |
| **6LoWPAN** | - | IPv6 over low-power wireless (802.15.4) | Chhote devices ko IPv6 |

**MQTT ka idea:**
```
 [Sensor] --publish "home/livingroom/temp" = 28--> [BROKER] --forward--> [Phone app subscribed to "home/#"]
```
- Devices **seedha ek dusre se baat nahi karte**, **broker** beech mein. **Topic** (hierarchical, `/`). **Wildcards:** `+` (ek level), `#` (multi-level).
- **QoS 0** = at most once (fire & forget), **1** = at least once, **2** = exactly once.
```
mosquitto_sub -h broker.example.com -t "home/#"          (subscribe)
mosquitto_pub -h broker.example.com -t "home/temp" -m 28 (publish)
```

### 4.5 IoT ki challenges
**Security** (default passwords, unpatched firmware, botnets jaise Mirai), **power**, **scalability**, **interoperability** (alag standards), **firmware updates**, privacy.

---

## 5. SDN (Software Defined Networking)

### 5.1 Ye kya hai?
**SDN** mein **control plane (dimaag)** ko **data plane (forwarding)** se **alag** karke **centralized software controller** mein le jaate hain. Traditional network mein har router/switch khud decide karta hai; SDN mein **controller** poore network ka view rakh ke rules (flow rules) switches ko deta hai.

### 5.2 Analogy
**Traditional:** Har chauraahe ka traffic police apni marzi se signal chalata hai. **SDN:** **Central control room** poore shehar ke traffic ko dekh ke har signal ko program karta hai.

### 5.3 Architecture (3 planes)

```
 [ Application plane ]   Apps: routing, firewall, load balancer, monitoring
          | (Northbound API: REST)
 [ Control plane ]       SDN CONTROLLER (ONOS, OpenDaylight): global view, decisions
          | (Southbound API: OpenFlow, NETCONF)
 [ Data plane ]          Switches/Routers: sirf FORWARD karte hain (flow table: match -> action)
```

- **OpenFlow:** Controller aur switches ke beech ka standard protocol. **Flow table entry = Match fields (IP, port, MAC...) + Action (forward, drop, modify) + counters.**

### 5.4 Faayde
**Centralized control/visibility**, **programmability aur automation**, **jaldi policy change**, vendor-neutral hardware, behtar traffic engineering.
**Risks:** Controller **single point of failure** (redundancy chahiye), security (controller compromise), scalability/latency.

### 5.5 Traditional vs SDN
| Point | Traditional | SDN |
|---|---|---|
| Control plane | **Har device mein distributed** | **Centralized controller** |
| Configuration | Device-by-device (CLI) | **Programmatic, central** |
| Flexibility | Kam | **Zyada** |
| Vendor | Aksar locked-in | **Open standards** (OpenFlow) |

> **NFV (Network Function Virtualization):** Firewall, load balancer jaise functions ko **hardware boxes ki jagah software (VMs)** mein chalana. SDN + NFV aksar saath.

---

## 6. Cloud Networking Basics

### 6.1 Ye kya hai?
Cloud (AWS/Azure/GCP) mein aapko **apna virtual, isolated network** milta hai jisme aap servers, databases chalate ho. Concepts sab providers mein milte-julte (naam alag: AWS **VPC**, Azure **VNet**, GCP **VPC**).

### 6.2 Key components

| Component | Matlab |
|---|---|
| **Region / Availability Zone (AZ)** | Region = geographic area; AZ = region ke andar alag data center (fault isolation) |
| **VPC (Virtual Private Cloud)** | Cloud mein **aapka private, isolated network**, ek **CIDR block** ke saath (e.g., `10.0.0.0/16`) |
| **Subnet** | VPC ka chhota hissa (e.g., `10.0.1.0/24`), **ek AZ mein**. **Public subnet** (Internet route) / **Private subnet** (direct Internet nahi) |
| **Route table** | Subnet ke traffic ko kahan bhejna hai |
| **Internet Gateway (IGW)** | VPC <-> Internet (public subnet ke liye) |
| **NAT Gateway** | **Private subnet** ke instances ko **bahar ka Internet access (outbound only)** |
| **Security Group (SG)** | **Instance-level firewall, stateful**, sirf **allow rules** |
| **NACL (Network ACL)** | **Subnet-level firewall, stateless**, **allow + deny**, numbered rules |
| **VPC Peering** | Do VPCs ko private tarah jodna |
| **VPN / Direct Connect** | On-premises network <-> cloud (encrypted VPN / dedicated line) |
| **Transit Gateway** | Kai VPCs/networks ka hub |
| **Elastic/Public IP** | Static public address |
| **Load Balancer** | Servers par traffic baantna |
| **Bastion/Jump host** | Private servers tak secure SSH entry point |

### 6.3 Typical 3-tier architecture
```
 Internet
    |
 [Internet Gateway]
    |
 PUBLIC subnet   (10.0.1.0/24): Load Balancer, NAT Gateway, Bastion host
    |
 PRIVATE subnet  (10.0.2.0/24): Application servers   (Internet seedha nahi; NAT GW se outbound)
    |
 PRIVATE subnet  (10.0.3.0/24): Database               (sirf app servers se access)
```

### 6.4 Security Group vs NACL
| Point | Security Group | NACL |
|---|---|---|
| Level | **Instance/ENI** | **Subnet** |
| State | **Stateful** (return traffic auto-allow) | **Stateless** (dono direction ke rule) |
| Rules | **Sirf Allow** | **Allow + Deny** |
| Evaluation | Saare rules | **Number order, pehla match** |
| Default | Inbound deny, outbound allow | Default NACL sab allow |

### 6.5 Service models (ek line)
**IaaS** (VM, network: AWS EC2), **PaaS** (platform: app deploy, Heroku), **SaaS** (software: Gmail). **Shared responsibility model:** cloud provider infrastructure secure karta hai, **aap apna data, config, access** secure karte ho.

---

## 7. CDN aur Edge Computing

### 7.1 CDN (recap)
Static content ke liye **user ke paas edge cache** (Part 8B). CDN **edge computing ka pehla roop** hai.

### 7.2 Edge Computing
**Edge computing** = **data ko source (user/device) ke paas hi process karna**, door ke central cloud tak bheje bina.
- **Kyun?** **Latency kam** (real-time), **bandwidth bachat**, privacy, offline resilience.
- **Examples:** Self-driving cars, AR/VR, smart factories, **IoT analytics**, video analytics, **5G MEC (Multi-access Edge Computing)**.
- **Fog computing:** Edge aur cloud ke beech ka layer.

| Point | Cloud | Edge |
|---|---|---|
| Location | Central, door data centers | **Source ke paas** |
| Latency | Zyada | **Bahut kam** |
| Compute power | **Zyada, scalable** | Limited |
| Use | Heavy analytics, storage | Real-time decisions |

> Light speed ki limit: fiber mein ~2 x 10^8 m/s, to **1 ms round-trip** ke liye server **~100 km** ke andar hona chahiye. Isliye ultra-low-latency ke liye edge zaroori.

---

## 8. Numericals (Solved)

### Numerical 1: Wavelength
**Q.** 2.4 GHz aur 5 GHz Wi-Fi ki wavelength? (c = 3 x 10^8 m/s)

**Solution:**
- lambda = c / f
- 2.4 GHz: 3 x 10^8 / 2.4 x 10^9 = **0.125 m = 12.5 cm**
- 5 GHz: 3 x 10^8 / 5 x 10^9 = **0.06 m = 6 cm**
- Lambi wavelength = behtar penetration/range (isliye 2.4 GHz ki range zyada).

### Numerical 2: Bluetooth hop time
**Q.** Bluetooth 1600 hops/second. Ek hop (slot) ka time?

**Solution:**
- 1 / 1600 = 0.000625 s = **625 us**
- Piconet mein active devices = 1 master + 7 slaves = **8**.

### Numerical 3: Cellular frequency reuse
**Q.** System ke paas total **490 channels** hain, cluster size **N = 7**. (a) Har cell ko kitne channels? (b) Agar 10 clusters ka area cover karna hai to total simultaneous capacity?

**Solution:**
- (a) Channels per cell k = 490 / 7 = **70**
- (b) Total capacity C = M x S = 10 x 490 = **4,900 channels** (10 clusters = 70 cells, har ek 70 channels = 4,900 ✓)
- Cluster size chhota (N kam) = har cell ko zyada channels = zyada capacity, par interference badhta hai.

### Numerical 4: File download time (Wi-Fi vs 4G vs 5G)
**Q.** 5 GB movie (1 GB = 8000 Mb). (a) Wi-Fi real throughput 200 Mbps, (b) 4G 100 Mbps, (c) 5G 1 Gbps. Time?

**Solution:**
- 5 GB = 5 x 8000 = **40,000 Mb**
- (a) 40,000 / 200 = **200 s ~ 3.3 min**
- (b) 40,000 / 100 = **400 s ~ 6.7 min**
- (c) 40,000 / 1000 = **40 s**

### Numerical 5: Edge latency distance
**Q.** Fiber mein speed 2 x 10^8 m/s. Application ko **round-trip 1 ms** chahiye (processing ignore). Server kitni door tak ho sakta hai?

**Solution:**
- One-way time = 0.5 ms = 5 x 10^-4 s
- Distance = 2 x 10^8 x 5 x 10^-4 = **10^5 m = 100 km**
- Isliye ultra-low-latency apps ke liye edge (nearby) servers.

### Numerical 6: Cloud subnet sizing (AWS example)
**Q.** VPC `10.0.0.0/16`. (a) Kitne `/24` subnets ban sakte hain? (b) AWS har subnet mein 5 addresses reserve karta hai. `/24` aur `/28` subnet mein usable IPs?

**Solution:**
- (a) /16 -> /24: 8 extra bits -> 2^8 = **256 subnets**
- (b) /24: 256 total, **256 - 5 = 251 usable** (traditional 254 nahi, cloud-provider rule alag). /28: 16 - 5 = **11 usable**.
- (Traditional networking mein usable = 2^h - 2; AWS mein reserved 5 (network, router, DNS, future, broadcast), ye provider-specific hai.)

### Numerical 7: Wi-Fi channels
**Q.** 2.4 GHz mein 20 MHz Wi-Fi channels 5 MHz ke gap par hain (1 se 11), har channel ~22 MHz chauda. Kitne non-overlapping channels?

**Solution:**
- Non-overlapping ke liye kam se kam ~25 MHz gap = **5 channel numbers** ka gap.
- Channels: **1, 6, 11** -> **3 non-overlapping channels.** (Isliye padosi APs ko 1/6/11 par rakhte hain.)

### Practice Problems (answers neeche)

1. Wi-Fi 6 aur Wi-Fi 4 ke standards aur max theoretical speeds?
2. 900 channels, cluster size 3. Per cell channels? Cluster size 9 ho to?
3. 2 GB file, 160 Mbps real Wi-Fi speed. Time? (1 GB = 8000 Mb)
4. VPC `172.16.0.0/16` ko `/20` subnets mein baanto. Kitne subnets aur har ek mein AWS-usable IPs?
5. Kaun sa IoT protocol UDP par chalta hai (CoAP/MQTT)? Ports?
6. Bluetooth piconet mein max active slaves? Total?
7. Kaun sa SDN interface controller-switch ke beech hota hai (northbound/southbound)?
8. 5G ke teen use case ke naam?
9. Security group aur NACL: kaun stateful?
10. 5 GHz ki wavelength?

**Answers:**
1. **Wi-Fi 6 = 802.11ax (~9.6 Gbps)**, **Wi-Fi 4 = 802.11n (~600 Mbps)**
2. Cluster 3: 900/3 = **300**; cluster 9: 900/9 = **100**
3. 2 GB = 16,000 Mb; 16,000 / 160 = **100 s**
4. /16 -> /20: 4 bits -> **16 subnets**; /20: 2^12 = 4096 - 5 = **4,091 usable**
5. **CoAP** (UDP **5683**); MQTT TCP **1883/8883**
6. **7 active slaves**, total **8** active (1 master + 7)
7. **Southbound** (OpenFlow); northbound = controller-apps
8. **eMBB, URLLC, mMTC**
9. **Security Group stateful**; NACL stateless
10. 3 x 10^8 / 5 x 10^9 = **6 cm**

---

## 9. Common Mistakes & Confusions

1. **Wi-Fi aur Internet same** samajhna. Wi-Fi sirf LAN access technology hai; Internet alag (ISP).
2. **2.4 GHz zyada fast** bolna. 2.4 GHz ki **range zyada**, 5 GHz ki **speed zyada**.
3. **Router aur AP same.** AP Layer 2 bridge hai, router Layer 3; home "router" combo hota hai.
4. **SSID aur BSSID ulta.** SSID = naam, BSSID = AP ka MAC.
5. **Wi-Fi 6 = sirf 5 GHz.** 802.11ax **2.4 aur 5 GHz** dono par (6E mein 6 GHz).
6. **Bluetooth Wi-Fi ka option** maanna. Dono alag use-case (PAN vs LAN).
7. **4G mein circuit-switched voice** bolna. 4G **all-IP**, voice **VoLTE** (packet).
8. **5G sirf speed ke liye** samajhna. **Latency aur massive IoT** bhi.
9. **mmWave 5G ki range zyada** sochna. Bahut **kam range**, deewaron se ruk jaata hai.
10. **SDN mein data plane bhi controller mein** samajhna. Forwarding **switches** mein; control **controller** mein.
11. **MQTT P2P** samajhna. **Broker-based publish/subscribe.**
12. **Security group stateless** bolna (NACL stateless hai).
13. **Private subnet = bilkul Internet nahi.** **NAT gateway** se outbound Internet ho sakta hai, inbound nahi.
14. **Edge aur CDN same.** CDN content caching; edge computing **compute** bhi karta hai.

---

## 10. Interview Corner

### Frequently Asked Questions

| # | Question | Kitna frequently? |
|---|---|---|
| 1 | Wi-Fi kaise connect hota hai / kaise kaam karta hai? | **Very frequent** |
| 2 | Wi-Fi vs Ethernet | **Very frequent** |
| 3 | 2G, 3G, 4G, 5G farak | **Very frequent** |
| 4 | 2.4 GHz vs 5 GHz | Frequent |
| 5 | SSID, AP, BSS/ESS | Frequent |
| 6 | Wi-Fi standards (802.11n/ac/ax) | Frequent |
| 7 | Bluetooth kaise kaam karta hai? Piconet | Frequent |
| 8 | SDN kya hai? | Frequent |
| 9 | Cloud VPC, public vs private subnet | Frequent |
| 10 | IoT protocols (MQTT vs HTTP) | Sometimes |
| 11 | Edge computing kya hai? | Sometimes |
| 12 | Handoff / frequency reuse | Sometimes |
| 13 | Security group vs NACL | Sometimes |

### Model Answers

**Q1. Wi-Fi kaise connect hota hai?**
"AP beacons mein SSID broadcast karta hai ya client probe request bhejta hai. Client AP chunta hai, authentication aur association karta hai, phir WPA2 ya WPA3 handshake se encryption keys banti hain. Uske baad client DHCP se IP, gateway aur DNS leta hai, ARP se gateway ka MAC nikalta hai, aur traffic AP se router, NAT aur ISP ke through Internet tak jaata hai."

**Q2. Wi-Fi vs Ethernet?**
"Wi-Fi radio waves par chalta hai, mobility aur aasan setup deta hai, par speed, latency aur reliability Ethernet se kam hoti hai, aur ye half-duplex CSMA/CA use karta hai. Ethernet cable par chalta hai, full-duplex, tez, stable aur low latency hai, isliye servers aur backbone ke liye behtar."

**Q3. 2G se 5G?**
"1G analog voice thi. 2G digital voice aur SMS laayi, GSM ya CDMA par. 3G ne mobile internet diya. 4G LTE all-IP hai, OFDMA aur MIMO ke saath, high-speed data aur VoLTE. 5G NR bahut high speed, 1 se 10 ms latency, massive IoT support aur network slicing deta hai, sub-6 GHz aur mmWave par."

**Q4. 2.4 GHz vs 5 GHz?**
"2.4 GHz ki range zyada hai aur deewaron ko behtar paar karta hai, par speed kam aur interference zyada, aur sirf 3 non-overlapping channels: 1, 6, 11. 5 GHz mein speed zyada, channels zyada aur congestion kam, par range kam."

**Q5. SSID, AP, BSS, ESS?**
"SSID Wi-Fi network ka naam hai. AP wireless clients ko wired network se jodta hai. BSS ek AP aur uske clients ka group hai. ESS kai APs ka network hai jisme same SSID hota hai aur clients roam kar sakte hain."

**Q6. Wi-Fi standards?**
"802.11b 11 Mbps 2.4 GHz, 802.11a aur g 54 Mbps, 802.11n (Wi-Fi 4) MIMO ke saath 600 Mbps, 802.11ac (Wi-Fi 5) 5 GHz par MU-MIMO, 802.11ax (Wi-Fi 6) OFDMA aur efficiency ke saath, aur 802.11be (Wi-Fi 7) multi-link operation ke saath."

**Q7. Bluetooth?**
"Bluetooth 2.4 GHz par chhoti range ka PAN technology hai jo frequency hopping se interference se bachta hai. Ek piconet mein 1 master aur 7 active slaves hote hain. BLE kam power ke liye hai, jaise wearables aur sensors mein."

**Q8. SDN?**
"SDN mein control plane ko data plane se alag karke centralized controller mein rakha jaata hai. Controller poore network ka view rakhta hai aur OpenFlow jaise southbound protocol se switches ko forwarding rules deta hai. Isse centralized management, automation aur flexibility milti hai."

**Q9. VPC aur subnets?**
"VPC cloud mein aapka isolated virtual network hai jiska ek CIDR block hota hai. Ise subnets mein baantte hain, har subnet ek AZ mein. Public subnet ka route Internet Gateway ki taraf hota hai, jahan load balancer ya bastion rakhte hain. Private subnet mein app aur database servers hote hain, jo outbound Internet ke liye NAT gateway use karte hain."

**Q10. MQTT vs HTTP?**
"MQTT publish-subscribe protocol hai jisme devices broker ke through topics par message bhejte aur lete hain, halka hai aur low-bandwidth, low-power devices ke liye behtar. HTTP request-response hai aur zyada overhead wala."

**Q11. Edge computing?**
"Edge computing data ko source ke paas process karta hai, central cloud tak bheje bina, taaki latency aur bandwidth kam ho. Self-driving cars, AR/VR aur IoT analytics jaise real-time use cases ke liye zaroori hai."

**Q12. Handoff aur frequency reuse?**
"Cellular mein same frequencies door-door cells mein reuse hoti hain, jisse capacity badhti hai. Handoff mein chalte hue call ya data ek cell se doosre cell mein bina toote shift hota hai."

**Q13. Security group vs NACL?**
"Security group instance level par stateful firewall hai jo sirf allow rules deta hai. NACL subnet level par stateless hai aur allow aur deny dono rules support karta hai, numbered order mein."

### Cross-question Traps

1. **"5 GHz Wi-Fi tez hai to hamesha behtar hai?"** Trap. **Sahi:** Range kam hoti hai; door ya deewaron ke peeche 2.4 GHz behtar ho sakta hai.
2. **"Wi-Fi 6 ka matlab 6 GHz?"** **Sahi:** Nahi, 6 generation (802.11ax); 6 GHz band Wi-Fi 6E se aata hai.
3. **"Private subnet ke servers Internet se kabhi baat nahi kar sakte?"** **Sahi:** Outbound NAT gateway se kar sakte hain; inbound connections direct nahi.
4. **"SDN mein switches kuch decide nahi karte?"** **Sahi:** Forwarding wo karte hain, par rules controller deta hai (aur reactive flow setup mein controller se poochte hain).

---

## 11. MCQ Practice

**Q1.** Wi-Fi ka IEEE standard?
(a) 802.3 (b) 802.11 (c) 802.15 (d) 802.1Q
**Ans: (b).**

**Q2.** 2.4 GHz ke non-overlapping channels?
(a) 1, 2, 3 (b) 1, 6, 11 (c) 1, 5, 9 (d) 2, 7, 12
**Ans: (b).**

**Q3.** Wi-Fi 6 ka IEEE naam?
(a) 802.11n (b) 802.11ac (c) 802.11ax (d) 802.11be
**Ans: (c).**

**Q4.** 802.11a ki band aur speed?
(a) 2.4 GHz, 11 Mbps (b) 5 GHz, 54 Mbps (c) 2.4 GHz, 54 Mbps (d) 5 GHz, 600 Mbps
**Ans: (b).**

**Q5.** Wi-Fi network ka naam?
(a) BSSID (b) SSID (c) ESS (d) MAC
**Ans: (b).**

**Q6.** Wi-Fi kaun sa access method use karta hai?
(a) CSMA/CD (b) CSMA/CA (c) Token passing (d) Pure ALOHA
**Ans: (b).**

**Q7.** Bluetooth piconet mein max active slaves?
(a) 3 (b) 7 (c) 8 (d) 255
**Ans: (b).**

**Q8.** Bluetooth kaun si technique use karta hai?
(a) CSMA/CD (b) FHSS (c) TDM only (d) FDM only
**Ans: (b).**

**Q9.** Pehla digital cellular generation?
(a) 1G (b) 2G (c) 3G (d) 4G
**Ans: (b).**

**Q10.** 4G LTE ki khaasiyat?
(a) Analog (b) Circuit switched only (c) All-IP (d) Sirf SMS
**Ans: (c).**

**Q11.** 5G ka latency target (URLLC)?
(a) ~100 ms (b) ~50 ms (c) ~1 ms (d) ~10 s
**Ans: (c).**

**Q12.** GSM kaun si generation ka technology hai?
(a) 1G (b) 2G (c) 3G (d) 5G
**Ans: (b).**

**Q13.** Cellular mein cell se cell move karte hue call bachana?
(a) Roaming (b) Handoff (c) Multiplexing (d) Beaconing
**Ans: (b).**

**Q14.** SDN mein controller aur switches ka standard protocol?
(a) BGP (b) OpenFlow (c) SNMP (d) STP
**Ans: (b).**

**Q15.** MQTT kaun sa pattern use karta hai?
(a) Request-response (b) Publish-subscribe (c) Client-server only (d) Broadcast
**Ans: (b).**

**Q16.** CoAP kaun sa transport use karta hai?
(a) TCP (b) UDP (c) ICMP (d) SCTP
**Ans: (b).**

**Q17.** Cloud mein private subnet ko outbound Internet kaun deta hai?
(a) Internet Gateway (b) NAT Gateway (c) VPN (d) Bastion
**Ans: (b).**

**Q18.** Stateless subnet-level firewall (cloud)?
(a) Security Group (b) NACL (c) WAF (d) IDS
**Ans: (b).**

**Q19.** Bluetooth ki frequency band?
(a) 900 MHz (b) 2.4 GHz (c) 5 GHz (d) 60 GHz
**Ans: (b).**

**Q20.** Edge computing ka main faayda?
(a) Zyada latency (b) Kam latency (c) Zyada cost (d) Zyada central load
**Ans: (b).**

---

## 12. Quick Revision Cheat-Sheet

- **Wi-Fi = 802.11**, CSMA/CA, half-duplex. **SSID** (naam), **BSSID** (AP MAC), **BSS** (1 AP), **ESS** (kai AP, roaming). Connect: **beacon/probe -> auth -> association -> WPA handshake -> DHCP -> ARP/DNS -> NAT -> Internet.**
- **Standards:** b (11 Mbps, 2.4), a (54, 5), g (54, 2.4), **n = Wi-Fi 4 (600 Mbps, MIMO)**, **ac = Wi-Fi 5 (5 GHz, MU-MIMO)**, **ax = Wi-Fi 6 (OFDMA, 9.6 Gbps, 6E +6 GHz)**, **be = Wi-Fi 7**. **2.4 GHz: range zyada, channels 1/6/11**; **5 GHz: speed zyada, range kam.** `lambda = c/f`.
- **Bluetooth:** 802.15.1, 2.4 GHz, **FHSS (79 ch, 1600 hops/s)**, **piconet = 1 master + 7 slaves**, BLE low power. NFC ~4 cm, Zigbee, LoRa (km, low power).
- **Cellular:** 1G analog; **2G digital (GSM/CDMA, SMS)**; 3G mobile data (UMTS); **4G LTE all-IP (OFDMA, VoLTE)**; **5G (eMBB, URLLC ~1 ms, mMTC, slicing, mmWave).** Frequency reuse (capacity C = M x S), **handoff**.
- **IoT:** device -> gateway -> cloud. **MQTT** (TCP, pub/sub, broker, QoS 0/1/2, 1883/8883), **CoAP** (UDP 5683), LoRaWAN, NB-IoT, 6LoWPAN.
- **SDN:** control plane (controller) alag, data plane (switches); **OpenFlow = southbound**, REST = northbound; NFV = virtual network functions.
- **Cloud:** **VPC (CIDR) -> subnets (per AZ) -> public (IGW) / private (NAT GW)**; **Security Group = stateful, instance, allow-only**; **NACL = stateless, subnet, allow+deny**; peering, VPN/Direct Connect, Transit GW.
- **Edge computing:** data source ke paas process -> kam latency, kam bandwidth; 1 ms RTT => server ~100 km ke andar.

---

> **Part 10 complete.** Next: **Part 11: Network Tools & Troubleshooting** (ping, traceroute/tracert, nslookup/dig, netstat/ss, ipconfig/ifconfig, arp, curl, Wireshark basics, "internet not working" ka step-by-step troubleshooting). Bolo **"next"**.
