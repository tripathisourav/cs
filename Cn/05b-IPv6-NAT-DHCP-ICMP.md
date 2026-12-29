# Part 5B: IP Addressing II (IPv6, NAT/PAT, DHCP, ICMP)

> Computer Networks for Placements | Hinglish notes | Part 5B of 18
> Is part mein: IPv6 (format, compression, address types, header, IPv4 vs IPv6, transition), NAT aur PAT, DHCP (DORA process), ICMP (ping aur traceroute kaise kaam karte hain), solved numericals, interview Q&A, MCQs.
> Pichhla part (5A): IPv4, classful, subnetting, CIDR, VLSM, supernetting.

---

## 1. IPv6

### 1.1 Ye kya hai?
**IPv6** Internet Protocol ka naya version hai jisme address **128-bit** ka hota hai (IPv4 mein 32-bit). Isse bahut zyada addresses milte hain: **2^128 ~ 3.4 x 10^38.**

### 1.2 Real-life analogy
IPv4 = **6-digit PIN code system** jo shehron ke badhne se khatam hone laga. IPv6 = **itna lamba postal system** ki har ret ke kann ko bhi address mil jaaye.

### 1.3 Kyun zaroori hai?
- **IPv4 exhaust ho gaya:** 2^32 (~4.3 billion) addresses, jabki devices (phones, IoT, laptops) us se kahin zyada hain. (IANA ka free pool 2011 mein khatam ho gaya.)
- **NAT** ek **temporary jugaad** tha jisne end-to-end connectivity todi.
- IPv6 ke extra fayde: **simple fixed header**, built-in **autoconfiguration**, behtar multicast, **no broadcast**, security support (IPsec), aur router par fragmentation nahi.

### 1.4 IPv6 address ka format
- **8 groups**, har group **4 hex digits (16 bits)**, groups **colon (:)** se alag.
- Total = 8 x 16 = **128 bits.**

```
Full form : 2001:0db8:0000:0000:0000:ff00:0042:8329
Compressed: 2001:db8::ff00:42:8329
```

### 1.5 Compression ke 2 rules (BAHUT puchha jaata hai)
1. **Leading zeros hata sakte ho** (har group ke). `0db8 -> db8`, `0042 -> 42`, `0000 -> 0`.
2. **Ek ya zyada lagataar all-zero groups** ko **sirf ek baar `::` se** replace kar sakte ho.
   - **`::` ek address mein sirf ek hi baar** aa sakta hai (warna ambiguity: kitne zero groups kahan?).
   - Agar do zero-runs hon to **sabse lambe run** ko compress karo (barabar hon to pehla).
   - Convention (RFC 5952): sirf **ek akele zero group** ko `::` se replace na karo, wahan `0` likho.
- **Expand karna:** `::` mein jitne groups gaayab hain (8 - dikhe hue groups) utne `0000` bhar do.

### 1.6 IPv6 address types

| Type | Matlab | Example / Prefix |
|---|---|---|
| **Unicast** | One-to-one | Global unicast, link-local, unique local, loopback |
| **Multicast** | One-to-group | `ff00::/8` (e.g., `ff02::1` = all nodes, `ff02::2` = all routers) |
| **Anycast** | One-to-nearest (same address kai devices pe) | Unicast range se hi assign hota hai |
| **Broadcast** | **Nahi hota IPv6 mein** (multicast se replace) | - |

**Important prefixes:**

| Prefix | Naam | Kaam |
|---|---|---|
| `2000::/3` | **Global Unicast** | Public, Internet-routable (`2xxx` / `3xxx` se shuru) |
| `fe80::/10` | **Link-local** | Sirf ek link/LAN ke andar, har interface pe automatically, routable nahi |
| `fc00::/7` (practically `fd00::/8`) | **Unique Local (ULA)** | IPv4 ke private addresses jaisa |
| `::1/128` | **Loopback** | IPv4 ke `127.0.0.1` jaisa |
| `::/128` | **Unspecified** | IPv4 ke `0.0.0.0` jaisa |
| `ff00::/8` | **Multicast** | Group communication |
| `2001:db8::/32` | **Documentation** | Examples/books ke liye reserved |

### 1.6.1 Address ka structure (typical)
```
|<------ 64 bit Network Prefix ------>|<------ 64 bit Interface ID ------>|
|  Global routing prefix + Subnet ID  |   Host identifier                |
```
- Ek **/64 subnet** standard hai. Isme **2^64** addresses hote hain (IPv4 ke poore address space ka 2^32 guna!).
- Ek ISP user ko aksar **/48** deta hai: usme **2^16 = 65,536 subnets (/64)** aa jaate hain.

### 1.7 EUI-64: MAC se Interface ID banana
Interface ID ko MAC address se bana sakte hain:
1. MAC ko beech se do hisson mein todo: `00:1A:2B | 3C:4D:5E`
2. Beech mein **`FF:FE`** daalo: `00:1A:2B:FF:FE:3C:4D:5E`
3. **7th bit (U/L bit)** ko **flip** karo (first byte ka second-last bit, yaani value `0x02` ko XOR karo): `00 -> 02`
4. Result: `02:1A:2B:FF:FE:3C:4D:5E` -> interface ID `021a:2bff:fe3c:4d5e`
> **Note:** Aaj ke OS privacy ke liye **random interface ID (privacy extensions)** bhi use karte hain, EUI-64 hamesha nahi.

### 1.8 IPv6 Header (fixed 40 bytes)

```
+----------+---------------+------------------------+
| Version  | Traffic Class |       Flow Label       |
|  (4)     |     (8)       |         (20)           |
+----------+---------------+--------+---------------+
|   Payload Length (16)    | Next   |  Hop Limit    |
|                          | Header |     (8)       |
|                          |  (8)   |               |
+--------------------------+--------+---------------+
|              Source Address (128 bits)             |
+----------------------------------------------------+
|           Destination Address (128 bits)           |
+----------------------------------------------------+
```
- Bits: (4 + 8 + 20) + (16 + 8 + 8) + 128 + 128 = 32 + 32 + 256 = **320 bits = 40 bytes** (fixed).

| IPv6 field | Kaam | IPv4 ka equivalent |
|---|---|---|
| Version | = 6 | Version |
| Traffic Class | QoS/priority | Type of Service (DSCP) |
| **Flow Label** | Same flow ke packets ko pehchanne (real-time traffic) | (naya) |
| Payload Length | Payload size | Total Length |
| **Next Header** | Agla header kaun sa (TCP/UDP/extension) | Protocol |
| **Hop Limit** | Har router pe 1 kam, 0 pe drop | **TTL** |

- **Removed (IPv4 se):** **Header checksum** (upper layers aur link layer check karte hain, router ka kaam kam), **fragmentation fields** (ID, flags, offset: ab sirf source fragment karta hai, **extension header** se), **IHL**, **options** (ab extension headers mein).
- **Extension headers:** Optional features (routing, fragment, authentication, ESP) alag headers mein, **Next Header** se chain hote hain.

### 1.9 IPv4 vs IPv6 (bahut important comparison)

| Point | IPv4 | IPv6 |
|---|---|---|
| Address size | **32 bits** | **128 bits** |
| Total addresses | ~4.3 x 10^9 | ~3.4 x 10^38 |
| Notation | Dotted decimal (`192.168.1.1`) | Hex, colon (`2001:db8::1`) |
| Header size | **20 to 60 bytes** (variable) | **Fixed 40 bytes** |
| Header checksum | **Haan** | **Nahi** |
| Fragmentation | Routers aur source dono | **Sirf source** |
| Broadcast | **Haan** | **Nahi** (multicast/anycast) |
| Address resolution | **ARP** | **NDP** (Neighbor Discovery, ICMPv6) |
| Configuration | Manual ya DHCP | **SLAAC** (auto) ya DHCPv6 |
| NAT | Zaroori (address shortage) | Zaroori nahi |
| Options | IPv4 header options | Extension headers |
| QoS | Type of Service | Traffic Class + Flow Label |
| Security | IPsec optional | IPsec support built-in |

### 1.10 Autoconfiguration aur NDP
- **SLAAC (Stateless Address Autoconfiguration):** Host router se **Router Advertisement (RA)** se prefix sunta hai, apna interface ID jod ke address bana leta hai. Koi DHCP server nahi chahiye.
- **DHCPv6:** Stateful (server se address/options) ya sirf extra info (DNS).
- **NDP (Neighbor Discovery Protocol)** (ICMPv6 par): **ARP ki jagah**. Messages: **Router Solicitation/Advertisement (RS/RA)**, **Neighbor Solicitation/Advertisement (NS/NA)**.
- **Duplicate Address Detection (DAD):** Address use karne se pehle check ki koi aur toh nahi use kar raha.

### 1.11 IPv4 se IPv6 transition (concept)
| Technique | Idea |
|---|---|
| **Dual stack** | Device pe **IPv4 aur IPv6 dono** chalte hain (sabse common) |
| **Tunneling** | IPv6 packet ko **IPv4 packet ke andar** daal kar IPv4 network paar karwana |
| **Translation (NAT64/DNS64)** | IPv6-only aur IPv4-only networks ke beech conversion |

---

## 2. NAT aur PAT

### 2.1 Ye kya hai?
**NAT (Network Address Translation)** router/firewall par ek process hai jo **packet ke IP addresses ko translate** karta hai, khaas kar **private IP <-> public IP.** Isse **ek (ya kuch) public IP** ke peeche poora private network Internet use kar leta hai.

### 2.2 Real-life analogy
Kisi **company ka reception/switchboard**: bahar waalon ko sirf **ek main number** dikhta hai. Andar har employee ka **internal extension** hai. Jab employee bahar call karta hai to operator main number se call lagata hai, aur wapas aane wali call ko sahi extension pe forward karta hai.

### 2.3 Kyun zaroori hai?
- **IPv4 addresses ki kami:** ek public IP se hazaron devices.
- Private IPs Internet pe route nahi hote, isliye bahar jaate waqt public IP chahiye.
- Internal addressing **chhupi** rehti hai (incidental privacy, par ye **security feature nahi**).

### 2.4 NAT ke types

| Type | Kaise | Use |
|---|---|---|
| **Static NAT** | **1 private IP <-> 1 fixed public IP** (permanent mapping) | Server ko bahar se accessible banana (web server) |
| **Dynamic NAT** | Private IPs ko **public IP ke pool** se on-demand assign (many-to-many, par ek time pe pool size tak) | Kam use |
| **PAT / NAPT (Overloading)** | **Kai private IPs -> ek public IP**, alag **port numbers** se pehchaan | **Ghar aur office ka routers (sabse common)** |

### 2.5 PAT kaise kaam karta hai (step-by-step)

Maan lo: PC1 `192.168.1.10`, PC2 `192.168.1.11`, router ka public IP `203.0.113.5`, web server `93.184.216.34:80`.

**Outgoing:**
1. PC1 bhejta hai: **Src `192.168.1.10:50000` -> Dst `93.184.216.34:80`**
2. Router source ko translate karta hai aur table mein entry banata hai: **Src `203.0.113.5:40001` -> Dst `93.184.216.34:80`**
3. PC2 bhi bhejta hai `192.168.1.11:50000` -> router isse `203.0.113.5:40002` bana deta hai (**alag port**).

**NAT/PAT table:**

| Inside Local (private) | Inside Global (public, translated) | Outside (destination) |
|---|---|---|
| 192.168.1.10:50000 | 203.0.113.5:40001 | 93.184.216.34:80 |
| 192.168.1.11:50000 | 203.0.113.5:40002 | 93.184.216.34:80 |

**Incoming reply:**
4. Server reply bhejta hai **Dst `203.0.113.5:40001`**.
5. Router table dekhta hai -> **Dst ko `192.168.1.10:50000` mein badalta hai** aur PC1 ko bhej deta hai.

> **Key idea:** **Port number** wo "extension" hai jo ek public IP ke peeche kai hosts ko alag karta hai.

### 2.6 Terminology (Cisco-style, kabhi kabhi puchha jaata hai)
- **Inside local:** Private (inside) host ka asli IP.
- **Inside global:** Inside host ka **public (translated)** IP.
- **Outside global:** Bahar ke host ka **real public IP.**
- **Outside local:** Bahar ke host ka IP jaise **inside network ko dikhta hai** (aksar same).

### 2.7 NAT ke Pros aur Cons

| Pros | Cons |
|---|---|
| Public IPs bachte hain (IPv4 shortage) | **End-to-end connectivity toot-ti hai** |
| Internal network ka addressing chhupta hai | **Bahar se inbound connection nahi** (port forwarding chahiye) |
| ISP badalne par internal IPs nahi badalne | **Kuch protocols mein dikkat** (FTP active mode, SIP, IPsec) |
| Basic protection (unsolicited inbound blocked, incidental) | Router par **state/overhead**, troubleshooting aur logging mushkil |

- **Port forwarding:** Router ke public IP:port ko ek **fixed private IP:port** se map karna (jaise ghar ke server/game ke liye).
- **CGNAT (Carrier-Grade NAT):** ISP khud bhi NAT karta hai (range `100.64.0.0/10`), isliye customer ko public IP nahi milta.
- **NAT security ka replacement nahi.** Firewall alag cheez hai.
- IPv6 mein NAT ki zaroorat nahi, par firewall phir bhi chahiye.

---

## 3. DHCP (Dynamic Host Configuration Protocol)

### 3.1 Ye kya hai?
**DHCP** ek **application layer protocol** hai jo network par aane wale device ko **automatically IP address aur baaki settings** deta hai: **IP, subnet mask, default gateway, DNS server, lease time.**

### 3.2 Real-life analogy
**Hotel reception:** Aap hotel mein aate ho, reception aapko **room number (IP)** deta hai **kuch din ke liye (lease)**, saath mein hotel ki jaankari (gateway, DNS). Checkout ke baad wahi room kisi aur ko mil jaata hai.

### 3.3 Kyun zaroori hai?
- Manual (static) IP har device pe daalna **time-consuming aur error-prone** (duplicate IPs, galat mask).
- Laptops/phones network badalte rehte hain.
- IP addresses ka **reuse** (jab device chala jaaye, address pool mein wapas).

### 3.4 Protocol details
- **UDP use karta hai.** **Server port 67**, **client port 68.**
- **UDP kyun?** Client ke paas shuru mein IP hi nahi hota, **broadcast** chahiye, aur ye lightweight request-response hai (TCP ka connection setup possible nahi).

### 3.5 DORA Process (BAHUT important, har interview mein)

```
Client (IP nahi hai)                                      DHCP Server
        |                                                      |
        |-- 1. DISCOVER  (broadcast) ------------------------->|
        |     Src 0.0.0.0:68 -> Dst 255.255.255.255:67         |
        |                                                      |
        |<------------------------- 2. OFFER ------------------|
        |     "Ye lo IP 192.168.1.50, mask, gw, DNS, lease"    |
        |                                                      |
        |-- 3. REQUEST  (broadcast) -------------------------->|
        |     "Mujhe wahi 192.168.1.50 chahiye (is server se)" |
        |                                                      |
        |<------------------------- 4. ACKNOWLEDGE ------------|
        |     "Theek hai, lease confirm. Use karo."            |
```

| Step | Message | Kya hota hai |
|---|---|---|
| **D** | **DHCP Discover** | Client **broadcast** karta hai: "koi DHCP server hai?" (Src `0.0.0.0`, Dst `255.255.255.255`) |
| **O** | **DHCP Offer** | Server available IP **offer** karta hai (aur config). Kai servers hon to kai offers aa sakte hain |
| **R** | **DHCP Request** | Client ek offer **accept** karta hai. **Broadcast** hota hai taaki **baaki servers ko pata chale** ki kaunsa offer chuna gaya (unke offers wapas pool mein) |
| **A** | **DHCP Acknowledge** | Server **lease confirm** karta hai. Ab client wo IP use karta hai |

- Uske baad client aksar **ARP probe** se check karta hai ki IP kisi aur ke paas toh nahi (conflict). Conflict mila to **DHCP Decline.**

### 3.6 Lease, Renewal, Release
- **Lease time:** Kitne time ke liye IP mila (e.g., 8 ghante, 24 ghante, 7 din).
- **T1 (50% of lease):** Client **same server ko unicast Request** bhej kar renew karta hai.
- **T2 (87.5% of lease):** Server na mile to **broadcast Request** (rebinding) kisi bhi server se.
- Lease khatam ho gayi aur renew nahi hui -> IP chhodna padega, naya process (Discover) shuru.
- **DHCP Release:** Client apna IP wapas deta hai (`ipconfig /release`).
- **DHCP NAK:** Server ne request reject ki (IP ab valid nahi).
- **DHCP Inform:** Client ko IP pehle se hai, sirf extra config chahiye.

### 3.7 DHCP Relay Agent
Broadcast **router paar nahi karta.** Agar DHCP server alag subnet mein hai to router par **DHCP relay (ip helper)** lagta hai jo client ki broadcast request ko **unicast bana ke server tak** pahunchata hai. Isse ek hi DHCP server kai subnets ko serve kar sakta hai.

### 3.8 Allocation types
| Type | Matlab |
|---|---|
| **Dynamic** | Pool se temporary lease (most common) |
| **Automatic** | Pool se, lekin lease practically permanent |
| **Manual / Reservation** | Specific **MAC -> fixed IP** (printer/server ke liye) |

### 3.9 Agar DHCP server na mile?
- Windows client khud **APIPA (`169.254.x.x`)** le leta hai. Is range mein sirf local link par baat hoti hai, Internet nahi.

### 3.10 Security issues (brief)
- **Rogue DHCP server:** Fake server galat gateway/DNS de (MITM). 
- **DHCP starvation:** Attacker saare IPs khatam kar de.
- **Defense:** **DHCP snooping** (switch trusted port se hi DHCP replies allow karta hai).

### 3.11 DHCP vs Static IP

| Point | DHCP (Dynamic) | Static IP |
|---|---|---|
| Config | Automatic | **Manual** |
| Admin kaam | Kam | Zyada |
| Duplicate IP risk | Kam | **Zyada** (manual galti) |
| IP badalta hai? | Haan (lease ke baad) | Nahi |
| Best for | Laptops, phones, general users | **Servers, printers, routers** |

---

## 4. ICMP (Internet Control Message Protocol)

### 4.1 Ye kya hai?
**ICMP** ek **Network layer protocol** hai (IP protocol number **1**) jo **error reporting aur diagnostic messages** ke liye use hota hai. Ye **IP packet ke andar** travel karta hai. **Ports nahi hote** (TCP/UDP nahi hai).

### 4.2 Real-life analogy
Post office se wapas aane wali **"Return to sender" slip**: "Address nahi mila", "Delivery mein deri ho gayi". ICMP wahi slip hai.

### 4.3 Kyun zaroori hai?
**IP unreliable (best-effort)** hai: packet drop ho jaye to sender ko pata nahi chalta. ICMP **routers/hosts ko sender ko problem batane ka tareeka** deta hai, aur **ping/traceroute** jaise tools isi par bane hain.
> ICMP **IP ko reliable nahi banata**, sirf **report** karta hai.

### 4.4 ICMP message format
```
+--------+--------+-------------------+
| Type   | Code   |    Checksum       |
| 1 byte | 1 byte |     2 bytes       |
+--------+--------+-------------------+
|        Rest of header (4 bytes)     |
+-------------------------------------+
|   Data (error message mein: original IP header + first 8 bytes) |
+-------------------------------------+
```

### 4.5 Important ICMP message types

| Type | Naam | Kab |
|---|---|---|
| **8** | **Echo Request** | `ping` bhejta hai |
| **0** | **Echo Reply** | `ping` ka jawab |
| **3** | **Destination Unreachable** | Code 0: network, 1: host, 3: **port unreachable**, 4: **fragmentation needed but DF set** |
| **11** | **Time Exceeded** | Code 0: **TTL 0 ho gaya** (traceroute isi se kaam karta hai) |
| 5 | Redirect | Router batata hai "behtar route hai" |
| 12 | Parameter Problem | IP header mein galti |
| 4 | Source Quench | Congestion (ab deprecated) |

### 4.5.1 TTL (Time To Live)
- IP header ka **8-bit field**. **Har router par 1 se kam** hota hai. **0 ho jaye** to packet **drop** aur router **ICMP Time Exceeded** bhejta hai.
- **Kyun:** Routing loops mein packet hamesha ghoomta na rahe.
- **Typical initial TTL:** Linux/macOS **64**, Windows **128**, routers/network devices aksar **255.**

### 4.6 Ping kaise kaam karta hai?
1. Source **ICMP Echo Request (type 8)** destination ko bhejta hai.
2. Destination **ICMP Echo Reply (type 0)** wapas bhejta hai.
3. Source **RTT** naapta hai, loss count karta hai.

**Sample output (Windows, illustrative):**
```
C:\> ping 8.8.8.8

Pinging 8.8.8.8 with 32 bytes of data:
Reply from 8.8.8.8: bytes=32 time=18ms TTL=117
Reply from 8.8.8.8: bytes=32 time=17ms TTL=117
Reply from 8.8.8.8: bytes=32 time=20ms TTL=117
Reply from 8.8.8.8: bytes=32 time=18ms TTL=117

Ping statistics for 8.8.8.8:
    Packets: Sent = 4, Received = 4, Lost = 0 (0% loss),
Approximate round trip times in milli-seconds:
    Minimum = 17ms, Maximum = 20ms, Average = 18ms
```
**Linux:** `ping -c 4 8.8.8.8` -> `64 bytes from 8.8.8.8: icmp_seq=1 ttl=117 time=18.2 ms`

**Kaise padhein:**
- `bytes=32` (Windows data) ya `64 bytes` (Linux: 56 data + 8 ICMP header).
- **`time`** = **RTT (round trip time)**.
- **`TTL=117`** = reply packet mein bacha TTL. **Initial 128 maan lo to hops = 128 - 117 = 11** (approx hop count).
- **Lost %** = packet loss.

**Errors ke matlab:**
| Message | Matlab |
|---|---|
| **Request timed out** | Reply nahi aaya (host down, firewall ne ICMP block kiya, route issue) |
| **Destination host unreachable** | Router ko host tak raasta nahi mila |
| **TTL expired in transit** | Packet raaste mein TTL 0 ho gaya (routing loop ya bahut door) |

**Zaroori note:** Ping fail hone ka matlab host down **nahi** hota, bahut jagah firewalls ICMP block karte hain.

### 4.7 Traceroute kaise kaam karta hai? (BAHUT puchha jaata hai)

**Idea:** **TTL ko 1, 2, 3, ... badha ke** har router ko "expose" karna.

**Steps:**
1. Packet bhejo **TTL = 1**. **Pehla router** TTL 0 kar ke packet drop karta hai aur **ICMP Time Exceeded (type 11)** bhejta hai. -> Hop 1 ka IP pata chala.
2. **TTL = 2** bhejo. Pehla router 1 kam karke aage bhejta hai, **doosra router** TTL 0 karke Time Exceeded bhejta hai. -> Hop 2 mil gaya.
3. Aise hi aage... jab tak **destination** tak packet na pahunch jaye.
4. **Destination ki pehchaan:**
   - **Windows `tracert`:** ICMP Echo Request use karta hai -> destination **Echo Reply** deta hai.
   - **Linux `traceroute` (default):** **UDP packets high port** (e.g., 33434+) par bhejta hai -> destination **ICMP Port Unreachable (type 3, code 3)** deta hai. (`-I` option se ICMP use hota hai.)
5. Har hop ke liye **3 probes** (default) bhejte hain aur 3 RTT dikhaate hain.

```
Source ---TTL=1---> [R1] x  <-- ICMP Time Exceeded (R1 ka IP)
Source ---TTL=2---> [R1] --> [R2] x  <-- ICMP Time Exceeded (R2 ka IP)
Source ---TTL=3---> [R1] --> [R2] --> [R3] x  <-- ...
...
Source ---TTL=n---> ... --> [Destination]  <-- Echo Reply / Port Unreachable
```

**Sample output (Linux, illustrative):**
```
$ traceroute 8.8.8.8
traceroute to 8.8.8.8 (8.8.8.8), 30 hops max, 60 byte packets
 1  192.168.1.1 (192.168.1.1)    1.2 ms   1.0 ms   0.9 ms     <- ghar ka router
 2  10.20.0.1 (10.20.0.1)        5.4 ms   5.1 ms   5.3 ms     <- ISP ka pehla router
 3  * * *                                                      <- koi reply nahi (ICMP blocked / rate-limited)
 4  203.0.113.9 (203.0.113.9)   12.8 ms  12.5 ms  12.7 ms
 5  8.8.8.8 (8.8.8.8)           18.1 ms  17.9 ms  18.4 ms     <- destination
```
- **`* * *`** = us hop se reply nahi aaya (firewall ICMP block kare ya router reply na de). Iska matlab path toota **nahi** hota.
- Windows: `tracert 8.8.8.8` | Linux/macOS: `traceroute 8.8.8.8`

### 4.8 Aur ICMP ke use
- **Path MTU Discovery:** DF bit set karke packet bhejte hain, bada ho to router **"Fragmentation needed" (type 3, code 4)** bhejta hai, aur source chhota packet bhejta hai.
- **ICMPv6:** IPv6 ka **zaroori hissa** (NDP, RA/RS, NS/NA). IPv6 mein ICMPv6 block karna problem karta hai.

### 4.9 ICMP se related attacks (brief, Part 9 mein detail)
- **Ping flood:** Bahut saare ping se target ko overwhelm.
- **Smurf attack:** Broadcast address pe ping, **spoofed source (victim ka IP)** -> sab hosts victim ko reply bhejte hain.
- **Ping of Death:** Oversized/malformed ICMP packet se crash (purane systems).
- **ICMP tunneling, redirect abuse.**

---

## 5. Commands (summary)

```
ipconfig /all            (Windows)  IP, mask, gateway, DNS, DHCP server, lease times dekhna
ipconfig /release        DHCP IP chhodna
ipconfig /renew          DHCP se naya IP/renew
ip addr  /  ifconfig     (Linux)  interfaces aur IPs (IPv4 + IPv6)
ping 8.8.8.8             ICMP Echo (connectivity + RTT)
ping -6 / ping6          IPv6 ping
tracert / traceroute     Hops/route dekhna
```

### IPv6 compress/expand Python mein
```python
import ipaddress

a = ipaddress.ip_address("2001:0db8:0000:0000:0000:ff00:0042:8329")
print(a.compressed)   # 2001:db8::ff00:42:8329
print(a.exploded)     # 2001:0db8:0000:0000:0000:ff00:0042:8329

net = ipaddress.ip_network("2001:db8:abcd::/48")
print(net.num_addresses)                       # 2**80
print(len(list(net.subnets(new_prefix=52))))   # 16  (/48 -> /52 = 2^4 subnets)
```

---

## 6. Numericals (Solved)

### Numerical 1: IPv6 compress karna
**Q.** `2001:0DB8:0000:0000:0000:0000:0000:0001` ko compress karo.

**Solution:**
- Leading zeros hatao: `2001:DB8:0:0:0:0:0:1`
- Lagataar zero groups (5 groups) ko `::`: **`2001:db8::1`** (lowercase convention)

### Numerical 2: Kaunsa run compress karna hai?
**Q.** `2001:0db8:0000:0000:0001:0000:0000:0001` compress karo.

**Solution:**
- Groups: `2001 | 0db8 | 0000 | 0000 | 0001 | 0000 | 0000 | 0001`
- Do zero-runs hain (groups 3-4 aur 6-7), dono ki length 2. **`::` sirf ek baar** -> **pehla (barabar hone par)** compress karo.
- **`2001:db8::1:0:0:1`**
- (`2001:db8::1::1` galat hai, kyunki `::` do baar nahi aa sakta.)

### Numerical 3: IPv6 expand karna
**Q.** `2001:db8::8:800:200c:417a` ko poora likho.

**Solution:**
- `::` se pehle 2 groups (`2001`, `db8`), baad mein 4 groups (`8`, `800`, `200c`, `417a`) = 6 groups.
- Missing = 8 - 6 = **2 groups** of zeros.
- Leading zeros bhar ke: **`2001:0db8:0000:0000:0008:0800:200c:417a`**

### Numerical 4: Loopback aur link-local expand
**Q.** `::1` aur `fe80::1` expand karo.

**Solution:**
- `::1` -> 7 zero groups + `0001`: **`0000:0000:0000:0000:0000:0000:0000:0001`**
- `fe80::1` -> `fe80` + 6 zero groups + `0001`: **`fe80:0000:0000:0000:0000:0000:0000:0001`**

### Numerical 5: EUI-64 se IPv6 link-local
**Q.** MAC `00:1A:2B:3C:4D:5E` se link-local IPv6 address banao.

**Solution:**
1. Beech mein `FF:FE`: `00:1A:2B:FF:FE:3C:4D:5E`
2. 7th bit (U/L) flip: first byte `00` = `00000000` -> `00000010` = `02`
3. Interface ID = `02:1A:2B:FF:FE:3C:4D:5E` -> `021a:2bff:fe3c:4d5e`
4. Link-local prefix `fe80::/10` -> **`fe80::21a:2bff:fe3c:4d5e`** (leading zero hata ke)

### Numerical 6: IPv6 address counting
**Q.** (a) IPv6 mein kitne total addresses? (b) Ek /64 subnet mein? (c) /48 mein kitne /64 subnets? (d) Ek /64 IPv4 ke poore address space se kitna bada?

**Solution:**
- (a) 2^128 ~ **3.4 x 10^38**
- (b) Host bits = 128 - 64 = 64 -> 2^64 = **18,446,744,073,709,551,616 (~1.8 x 10^19)**
- (c) /48 -> /64: 16 extra bits -> 2^16 = **65,536 subnets**
- (d) 2^64 / 2^32 = **2^32 guna** (~4.3 billion guna)

### Numerical 7: Ping TTL se hops
**Q.** Ping reply mein `TTL=117`. Remote server ka initial TTL 128 maan lo. Kitne hops door?

**Solution:**
- Hops = initial TTL - received TTL = 128 - 117 = **11 routers (approx)**
- (Agar remote Linux hota, initial 64, to 117 possible hi nahi, isliye 128 hi sensible.)

### Numerical 8: Traceroute probes
**Q.** Destination 8 hops door hai, traceroute har hop pe 3 probes bhejta hai. Total probes?

**Solution:**
- TTL 1 se 8 tak = 8 hops, har pe 3 probes -> 8 x 3 = **24 probes** (packets).

### Numerical 9: DHCP lease timers
**Q.** Lease time = 8 ghante. Renewal (T1) aur rebinding (T2) kab?

**Solution:**
- **T1 = 50%** = 0.5 x 8 = **4 ghante** (unicast renew, same server)
- **T2 = 87.5%** = 0.875 x 8 = **7 ghante** (broadcast rebind)
- Expiry = **8 ghante**

### Numerical 10: DHCP pool size
**Q.** DHCP pool `192.168.1.100` se `192.168.1.150`. Kitne addresses assign ho sakte hain?

**Solution:**
- Count = 150 - 100 + 1 = **51 addresses** (dono ends inclusive).

### Numerical 11: ICMP/ping packet size
**Q.** Linux ping ka default 56 bytes data hai. IP packet ka total size (IPv4 header 20 byte, ICMP header 8 byte)?

**Solution:**
- ICMP message = 56 + 8 = **64 bytes** (Linux "64 bytes from..." yahi hai)
- IP packet = 64 + 20 = **84 bytes** ("56(84) bytes of data")
- Windows (32 data): 32 + 8 + 20 = **60 bytes.**

### Numerical 12: PAT (port se differentiate)
**Q.** Teen PCs ek hi public IP `203.0.113.5` ke peeche, teeno web server `93.184.216.34:80` se connect hote hain. Router kaise alag karta hai?

**Solution:**
- Teeno ke packets ka **source IP translate** hoke `203.0.113.5` ho jaata hai, par router har ek ko **alag source port** deta hai (jaise 40001, 40002, 40003) aur table mein `(private IP:port) <-> (203.0.113.5:port)` save karta hai.
- Reply aane par **destination port** dekh ke sahi PC ko forward karta hai.
- Per public IP theoretically **~65,000 ports** (16-bit) tak simultaneous translations.

### Practice Problems (answers neeche)

1. `2001:0db8:0000:0042:0000:8a2e:0370:7334` ko compress karo.
2. `fe80:0000:0000:0000:0202:b3ff:fe1e:8329` ko compress karo.
3. MAC `00:11:22:33:44:55` se EUI-64 link-local IPv6?
4. Ping reply TTL = 57. Initial TTL 64 hai. Hops?
5. DHCP lease 24 ghante. T1 aur T2?
6. Traceroute 12 hops door destination tak (3 probes/hop). Kul probes?
7. IPv6 header ke kaun se IPv4 fields hata diye gaye?
8. Ek /60 prefix mein kitne /64 subnets?
9. Teen host ek hi public IP ke peeche PAT se Internet use kar rahe hain. Router unhe kaise alag karta hai?
10. Kya DHCP TCP ya UDP use karta hai? Ports?

**Answers:**
1. `2001:db8:0:42:0:8a2e:370:7334` (zero groups lagataar nahi hain, isliye `::` nahi laga sakte; do akele zero ko `0` hi likhte hain)
2. `fe80::202:b3ff:fe1e:8329`
3. `00 -> 02`: `02:11:22:FF:FE:33:44:55` -> `fe80::211:22ff:fe33:4455`
4. 64 - 57 = **7 hops**
5. T1 = **12 ghante**, T2 = 0.875 x 24 = **21 ghante**
6. 12 x 3 = **36 probes**
7. **Header checksum**, **fragmentation fields** (ID, flags, fragment offset), **IHL** (header length), **options** (extension headers mein shift).
8. /60 -> /64: 4 bits -> 2^4 = **16 subnets**
9. **Alag source port numbers** se (PAT/NAPT table).
10. **UDP.** Server **port 67**, client **port 68.**

---

## 7. Common Mistakes & Confusions

1. **`::` ek se zyada baar use karna.** Sirf ek baar, warna ambiguity.
2. **Leading zeros aur trailing zeros confuse.** Sirf **leading zeros** hata sakte ho (`2001:db8:0:42...`, `1000` ko `1` nahi kar sakte).
3. **IPv6 mein broadcast hota hai** sochna. Nahi hota, multicast hai.
4. **IPv6 header variable** samajhna. Base header **fixed 40 bytes**; extension headers alag.
5. **ARP IPv6 mein use hota hai** sochna. Wahan **NDP (ICMPv6).**
6. **NAT ko security feature maan lena.** Security ke liye **firewall** chahiye.
7. **NAT = sirf private -> public** samajhna. PAT mein **port bhi translate** hota hai, aur static NAT 1:1 hai.
8. **DHCP TCP use karta hai** bolna. **UDP 67/68.**
9. **DHCP Request unicast** samajhna. Shuru mein **broadcast** hota hai (baaki servers ko batane ke liye).
10. **ICMP ko transport layer** maanna ya **ports** ki baat karna. ICMP **network layer**, **no ports.**
11. **Ping fail = host down** maan lena. Firewall ICMP block kar sakta hai.
12. **`* * *` = path toot gaya** sochna. Sirf us router ne reply nahi diya.
13. **Traceroute sirf ICMP use karta hai** samajhna. Linux default **UDP**, Windows **ICMP**.
14. **DORA = Discover, Offer, Request, Acknowledge** ka order mix karna.

---

## 8. Interview Corner

### Frequently Asked Questions

| # | Question | Kitna frequently? |
|---|---|---|
| 1 | DHCP kya hai? DORA process | **Very frequent** |
| 2 | NAT kya hai? PAT kaise kaam karta hai? | **Very frequent** |
| 3 | IPv4 vs IPv6 | **Very frequent** |
| 4 | Ping aur traceroute kaise kaam karte hain? | **Very frequent** |
| 5 | ICMP kya hai? Use cases | **Very frequent** |
| 6 | IPv6 kyun chahiye? | Frequent |
| 7 | IPv6 address compression | Frequent |
| 8 | NAT ke pros/cons, port forwarding | Frequent |
| 9 | TTL kya hai? | Frequent |
| 10 | DHCP UDP kyun? Ports? | Sometimes |
| 11 | APIPA kya hai? | Sometimes |
| 12 | IPv6 address types, link-local | Sometimes |
| 13 | DHCP relay agent kyun? | Sometimes |
| 14 | SLAAC / NDP kya hain? | Sometimes |

### Model Answers

**Q1. DHCP aur DORA?**
"DHCP ek protocol hai jo devices ko automatically IP address, subnet mask, default gateway aur DNS jaisi settings deta hai. Ye UDP pe chalta hai, server port 67 aur client port 68. DORA ka matlab Discover, Offer, Request, Acknowledge. Client broadcast Discover bhejta hai, server IP ka Offer deta hai, client us offer ke liye Request bhejta hai, aur server Acknowledge karke lease confirm karta hai."

**Q2. NAT aur PAT?**
"NAT router par private IP addresses ko public IP mein translate karta hai, taaki private network ke devices Internet use kar sakein aur public IPs bachein. PAT ya overloading mein kai private hosts ek hi public IP share karte hain aur router unhe alag source port numbers se pehchanta hai, aur ek translation table maintain karta hai. Reply aane par table dekh ke sahi private host ko forward karta hai."

**Q3. IPv4 vs IPv6?**
"IPv4 32-bit address hai, dotted decimal mein, 4.3 billion addresses, variable header 20 se 60 bytes, broadcast aur ARP use karta hai. IPv6 128-bit hai, hex colon notation, fixed 40-byte header, header checksum nahi, broadcast nahi hota (multicast aur anycast), ARP ki jagah NDP, aur SLAAC se autoconfiguration. IPv6 mein NAT ki zaroorat nahi."

**Q4. Ping aur traceroute?**
"Ping ICMP Echo Request bhejta hai aur Echo Reply aane par RTT aur packet loss naapta hai. Traceroute TTL 1 se shuru karke badhata jaata hai; har router TTL 0 hone par packet drop karke ICMP Time Exceeded bhejta hai, jisse har hop ka IP pata chalta hai, aur destination tak pahunchne par Echo Reply ya Port Unreachable milta hai."

**Q5. ICMP?**
"ICMP Network layer ka protocol hai jo IP packets ke andar jaata hai aur error reporting aur diagnostics ke liye use hota hai, jaise Destination Unreachable, Time Exceeded, aur ping ke Echo Request/Reply. Ye IP ko reliable nahi banata, sirf problems report karta hai, aur ismein ports nahi hote."

**Q6. IPv6 kyun?**
"IPv4 ke addresses khatam ho gaye the. IPv6 128-bit address space deta hai, NAT ki zaroorat khatam karta hai, header simple rakhta hai, autoconfiguration deta hai aur end-to-end connectivity wapas lata hai."

**Q7. IPv6 compression?**
"Do rules: har group ke leading zeros hata sakte hain, aur lagataar all-zero groups ko ek baar double colon se replace kar sakte hain. Double colon ek address mein sirf ek baar aa sakta hai. Jaise 2001:0db8:0000:0000:0000:0000:0000:0001 ka compressed form 2001:db8::1 hai."

**Q8. NAT ke pros/cons?**
"Pros: public IPs bachte hain, internal addressing chhupi rehti hai. Cons: end-to-end connectivity tooti hai, bahar se inbound connections ke liye port forwarding chahiye, kuch protocols jaise FTP active mode, SIP aur IPsec mein dikkat aati hai, aur router par state aur overhead badhta hai. NAT security feature nahi hai, uske liye firewall chahiye."

**Q9. TTL?**
"TTL IP header ka field hai jo har router par ek kam hota hai. Zero ho jaye to packet drop ho jaata hai aur router ICMP Time Exceeded bhejta hai. Isse routing loops mein packet hamesha ghoomta nahi rehta. Traceroute isi ko use karta hai."

**Q10. DHCP UDP kyun?**
"Client ke paas shuru mein IP address nahi hota, isliye broadcast chahiye aur TCP connection possible nahi. Ye ek halka request-response exchange hai, isliye UDP theek hai."

**Q11. APIPA?**
"Agar DHCP server nahi milta to Windows khud 169.254.0.0/16 range se ek link-local address le leta hai. Isse sirf local link par communication hoti hai, Internet nahi."

**Q12. IPv6 address types?**
"Unicast (one-to-one: global unicast 2000::/3, link-local fe80::/10, unique local fc00::/7), multicast (ff00::/8) aur anycast (nearest). Broadcast IPv6 mein nahi hota. Link-local address har interface pe automatically hota hai aur sirf us link par kaam karta hai."

**Q13. DHCP relay?**
"Broadcast router paar nahi karta. Agar DHCP server dusre subnet mein ho to router par relay agent client ki broadcast request ko unicast banakar server tak pahunchata hai, taaki ek hi server kai subnets ko serve kar sake."

**Q14. SLAAC aur NDP?**
"SLAAC mein host router ke Router Advertisement se network prefix leta hai aur apna interface ID jodkar khud address bana leta hai, bina DHCP ke. NDP ICMPv6 par chalta hai aur IPv6 mein ARP ki jagah leta hai: router discovery, neighbor MAC discovery aur duplicate address detection karta hai."

### Cross-question Traps

1. **"NAT security deta hai na?"** Trap. **Sahi:** NAT ke side effect mein unsolicited inbound traffic block ho jaata hai, par ye designed security feature nahi hai. Actual security ke liye stateful firewall chahiye.
2. **"Ping ke liye TCP/UDP port kaun sa?"** Trap. **Sahi:** Koi port nahi. Ping ICMP use karta hai, jo network layer protocol hai.
3. **"DHCP Request unicast hota hai na?"** **Sahi:** Initial Request **broadcast** hota hai (taaki baaki servers ko pata chale). Renewal ke time (T1) unicast hota hai.
4. **"Traceroute mein `* * *` aaya to route toota?"** **Sahi:** Nahi, us router ne reply nahi diya (ICMP blocked/rate-limited). Aage ke hops aa sakte hain.
5. **"IPv6 IPv4 se faster hota hai?"** **Sahi:** Seedha nahi. Header simple hone se router processing thoda halka ho sakta hai, par speed network/bandwidth se aati hai.

---

## 9. MCQ Practice

**Q1.** IPv6 address kitne bits ka hota hai?
(a) 32 (b) 64 (c) 128 (d) 256
**Ans: (c).**

**Q2.** DHCP ke steps ka sahi order?
(a) Discover, Request, Offer, Ack (b) Discover, Offer, Request, Ack (c) Offer, Discover, Request, Ack (d) Request, Offer, Discover, Ack
**Ans: (b).** DORA.

**Q3.** DHCP kaun sa transport protocol aur ports use karta hai?
(a) TCP 67/68 (b) UDP 67/68 (c) UDP 53 (d) TCP 80
**Ans: (b).**

**Q4.** PAT mein ek public IP ke peeche hosts ko kya alag karta hai?
(a) MAC address (b) Port number (c) TTL (d) DNS
**Ans: (b).**

**Q5.** Ping kaun sa protocol use karta hai?
(a) TCP (b) UDP (c) ICMP (d) ARP
**Ans: (c).**

**Q6.** IPv6 mein ARP ki jagah kya use hota hai?
(a) DHCPv6 (b) NDP (c) RARP (d) ICMPv4
**Ans: (b).**

**Q7.** IPv6 base header size?
(a) 20 bytes (b) 32 bytes (c) 40 bytes (d) 60 bytes
**Ans: (c).**

**Q8.** Traceroute router ko kaise pehchanta hai?
(a) ARP se (b) ICMP Time Exceeded se (c) DNS se (d) DHCP se
**Ans: (b).**

**Q9.** `fe80::/10` kis type ka address hai?
(a) Global unicast (b) Link-local (c) Multicast (d) Loopback
**Ans: (b).**

**Q10.** IPv6 loopback address?
(a) :: (b) ::1 (c) fe80::1 (d) ff02::1
**Ans: (b).**

**Q11.** IPv6 mein kaunsa address type nahi hota?
(a) Unicast (b) Multicast (c) Anycast (d) Broadcast
**Ans: (d).**

**Q12.** Static NAT mein mapping kaisi hoti hai?
(a) Many-to-one (b) One-to-one (c) Many-to-many pool (d) One-to-many
**Ans: (b).**

**Q13.** Lease 12 ghante ka hai. T1 (renewal) kab?
(a) 3 hr (b) 6 hr (c) 9 hr (d) 10.5 hr
**Ans: (b).** 50% = 6 hr.

**Q14.** "Time Exceeded" ICMP message kab aata hai?
(a) Packet drop at buffer full (b) TTL 0 ho gaya (c) Port closed (d) Host unreachable
**Ans: (b).**

**Q15.** Kaun sa header field IPv6 mein nahi hai?
(a) Hop Limit (b) Flow Label (c) Header Checksum (d) Next Header
**Ans: (c).**

**Q16.** DHCP Discover ka destination IP?
(a) 0.0.0.0 (b) 255.255.255.255 (c) 127.0.0.1 (d) Server ka IP
**Ans: (b).**

**Q17.** ICMP kis layer ka protocol hai?
(a) Data Link (b) Network (c) Transport (d) Application
**Ans: (b).**

**Q18.** `2001:db8::1::1` kyun galat hai?
(a) Hex galat hai (b) `::` do baar use hua (c) Prefix nahi hai (d) Leading zero nahi
**Ans: (b).**

---

## 10. Quick Revision Cheat-Sheet

- **IPv6:** 128-bit, 8 groups x 4 hex, `::` **ek hi baar**, leading zeros hatao. **No broadcast** (multicast/anycast). Fixed **40-byte header**, no checksum, **Hop Limit** = TTL. ARP -> **NDP**, **SLAAC**/DHCPv6. Prefixes: `2000::/3` global, `fe80::/10` link-local, `fc00::/7` ULA, `::1` loopback, `ff00::/8` multicast. /64 subnet standard, **/48 = 65,536 subnets.**
- **IPv6 EUI-64:** MAC mein beech `FF:FE` + **7th bit flip** (`00 -> 02`).
- **NAT:** private <-> public translate. **Static (1:1), Dynamic (pool), PAT/NAPT (many-to-one, ports se)**. Cons: end-to-end toot-ta hai, inbound ke liye port forwarding. NAT != security.
- **DHCP:** UDP **67 (server) / 68 (client)**. **DORA** (Discover broadcast -> Offer -> Request broadcast -> Ack). **T1 = 50%, T2 = 87.5%** of lease. Relay agent subnets ke liye. Fail hone par **APIPA 169.254.x.x.**
- **ICMP:** Network layer, IP protocol **1**, **no ports.** Echo **8 / 0**, Dest Unreachable **3**, Time Exceeded **11.**
- **Ping:** Echo Request/Reply -> RTT, loss, TTL (hops = initial TTL - received TTL). **Traceroute:** **TTL 1, 2, 3...**, har router **Time Exceeded** deta hai; destination par Echo Reply (Windows) / Port Unreachable (Linux UDP). **`* * *` = us hop ka reply nahi.**
- **TTL** = loops se bachaata hai. Default initial: Linux 64, Windows 128, routers 255.

---

> **Part 5B complete.** IP Addressing ka poora hissa ho gaya. Next: **Part 6: Routing** (routing vs forwarding, static vs dynamic, distance vector/RIP, link state/OSPF, BGP, IPv4 header, fragmentation numericals, router vs L3 switch). Bolo **"next"**.
