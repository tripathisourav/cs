# Part 5A: IP Addressing I (IPv4, Classful, Subnetting, CIDR, VLSM, Supernetting)

> Computer Networks for Placements | Hinglish notes | Part 5A of 18
> Is part mein: IPv4 address structure, classful addressing (A-E), special/private/public addresses, subnet mask, subnetting, CIDR, VLSM, supernetting, aur bahut saare fully solved numericals.
> **Placement tip:** Subnetting TCS NQT / Infosys / Wipro / GATE sab mein bahut aata hai. Is part ke numericals khud pen-paper se practice karo, sirf padhne se nahi chalega.
> Next (5B): IPv6, NAT/PAT, DHCP, ICMP.

---

## 1. IP Address kya hai?

### 1.1 Ye kya hai?
**IP (Internet Protocol) address** network par har device (interface) ka **logical address** hota hai, jisse data sahi device tak pahunchta hai. **IPv4** mein ye **32-bit** ka hota hai.

### 1.2 Real-life analogy
**Postal address** jaisa: `Flat 205, Green Park Society, Pin 462001`. 
- **PIN code + society** = kis **area/network** mein (**Network ID**)
- **Flat number** = us area mein kaun sa ghar (**Host ID**)

IP address bhi do hisson mein banta hai: **Network part + Host part.**

### 1.3 Kyun zaroori hai?
MAC address flat (no structure) hota hai, usse poori duniya mein routing possible nahi. IP address **hierarchical** hai (network + host), isliye routers sirf **network part** dekh ke packet ko sahi disha mein bhej dete hain.

### 1.4 IPv4 Format

```
32 bits  ->  4 octets (8 bits each)  ->  dotted decimal

Binary : 11000000 . 10101000 . 00001010 . 00000101
Decimal:   192    .   168    .    10    .     5
         (octet 1)  (octet 2)  (octet 3)  (octet 4)
```
- Har octet ki range **0 se 255** (kyunki 8 bits: 2^8 = 256 values).
- **Total IPv4 addresses = 2^32 = 4,294,967,296 (~4.3 billion)**. Ye kam pad gaye, isliye NAT aur IPv6 aaye (5B mein).
- Ek IP jaise `192.168.1.256` **invalid** hai (256 > 255).

### 1.5 Decimal <-> Binary conversion (bahut zaroori skill)

**Bit values (left se right):** `128  64  32  16  8  4  2  1`

**Decimal -> Binary:** Value mein se bade se chhota bit value minus karte jao.
- `192` = 128 + 64 -> `11000000`
- `168` = 128 + 32 + 8 -> `10101000`
- `10` = 8 + 2 -> `00001010`
- `5` = 4 + 1 -> `00000101`

**Binary -> Decimal:** 1 wale bits ke values jodo. `10101000` = 128 + 32 + 8 = **168**.

**Yaad rakhne wali table (mask ke octets):**

| Binary | Decimal | Binary | Decimal |
|---|---|---|---|
| 10000000 | **128** | 11111000 | **248** |
| 11000000 | **192** | 11111100 | **252** |
| 11100000 | **224** | 11111110 | **254** |
| 11110000 | **240** | 11111111 | **255** |

---

## 2. Classful Addressing

### 2.1 Ye kya hai?
Shuruaati Internet mein IP addresses ko **fixed 5 classes (A, B, C, D, E)** mein baanta gaya. **Pehle octet (first few bits)** se pata chalta hai address kis class ka hai, aur network/host part kitne bits ka hai.

### 2.2 Classes table (MCQ ke liye sabse important)

| Class | Pehle bits | First octet range | Network bits / Host bits | Default mask | Networks | Hosts per network |
|---|---|---|---|---|---|---|
| **A** | **0** | **1 - 126** (0 aur 127 reserved) | 8 / 24 | `255.0.0.0` (/8) | 2^7 = 128 (126 usable) | 2^24 - 2 = **16,777,214** |
| **B** | **10** | **128 - 191** | 16 / 16 | `255.255.0.0` (/16) | 2^14 = **16,384** | 2^16 - 2 = **65,534** |
| **C** | **110** | **192 - 223** | 24 / 8 | `255.255.255.0` (/24) | 2^21 = **2,097,152** | 2^8 - 2 = **254** |
| **D** | **1110** | **224 - 239** | Multicast (no net/host split) | - | - | - |
| **E** | **1111** | **240 - 255** | Reserved / Experimental | - | - | - |

**Full ranges:**
- Class A: `0.0.0.0` to `127.255.255.255`
- Class B: `128.0.0.0` to `191.255.255.255`
- Class C: `192.0.0.0` to `223.255.255.255`
- Class D: `224.0.0.0` to `239.255.255.255`
- Class E: `240.0.0.0` to `255.255.255.255`

**Address space ka share:** A = 50%, B = 25%, C = 12.5%, D = 6.25%, E = 6.25%.

> **Class A mein 126 kyun?** `0.x.x.x` ("this network") aur `127.x.x.x` (**loopback**) special hain, to usable Class A networks = 2^7 - 2 = 126.
> **Hosts mein "-2" kyun?** Host bits all-0 = **Network address**, all-1 = **Broadcast address.** Ye dono kisi host ko assign nahi hote.

### 2.3 Class pehchanne ka shortcut
Sirf **pehla octet** dekho:
```
1  - 126  -> A
128 - 191 -> B
192 - 223 -> C
224 - 239 -> D (Multicast)
240 - 255 -> E
```
Example: `10.5.6.7` -> A, `150.1.1.1` -> B, `200.5.5.5` -> C, `230.1.1.1` -> D, `245.0.0.1` -> E.

### 2.4 Classful ki problem
- **Class A** bahut bada (1.6 crore hosts), kisi ek organization ko itne nahi chahiye -> **waste.**
- **Class C** bahut chhota (254), medium organization ke liye kam.
- **Class B** (65,534) bhi aksar zaroorat se bada -> **waste.**
- Solution: **Subnetting** (andar baantna) aur **CIDR** (classless).

### 2.5 Network ID, Broadcast, Host range (classful)
Class C example `200.10.20.30` (mask 255.255.255.0):
- **Network ID** (host bits all 0) = `200.10.20.0`
- **Directed broadcast** (host bits all 1) = `200.10.20.255`
- **Usable hosts** = `200.10.20.1` se `200.10.20.254` (254 hosts)

---

## 3. Special aur Reserved Addresses

| Address | Naam | Matlab |
|---|---|---|
| `0.0.0.0` | "This host" / default route | Boot time pe jab host ko apna IP nahi pata; routing table mein **default route** (`0.0.0.0/0`) |
| **Host bits all 0** (e.g., `192.168.1.0/24`) | **Network address** | Poore network ka pehchaan, host ko assign nahi |
| **Host bits all 1** (e.g., `192.168.1.255/24`) | **Directed broadcast** | Us network ke **saare hosts** ke liye |
| `255.255.255.255` | **Limited broadcast** | **Apne local network** ke sab hosts (router isse aage nahi bhejta) |
| `127.0.0.0/8` (e.g., **`127.0.0.1`**) | **Loopback** | Device khud ko hi bhejta hai (testing: `ping 127.0.0.1`). Poora `127.x.x.x` block loopback hai, sirf `127.0.0.1` nahi |
| `169.254.0.0/16` | **APIPA** (Link-local) | DHCP server na mile to Windows khud ye IP le leta hai (e.g., `169.254.x.x`). Matlab "DHCP fail hua" |
| `224.0.0.0/4` | **Multicast** (Class D) | Group communication |

### 3.1 Private vs Public IP

**Private IP:** Sirf **local network (LAN)** ke andar use hote hain, **Internet pe route nahi hote.** Alag-alag organizations same private IPs reuse kar sakte hain. **RFC 1918** ranges:

| Class | Private range | CIDR | Total addresses |
|---|---|---|---|
| A | `10.0.0.0` - `10.255.255.255` | `10.0.0.0/8` | 16,777,216 (1 network) |
| B | `172.16.0.0` - `172.31.255.255` | `172.16.0.0/12` | 1,048,576 (16 Class-B networks) |
| C | `192.168.0.0` - `192.168.255.255` | `192.168.0.0/16` | 65,536 (256 Class-C networks) |

**Public IP:** Internet pe **globally unique**, ISP/IANA se milte hain, Internet pe route hote hain.

| Point | Private IP | Public IP |
|---|---|---|
| Scope | Sirf LAN ke andar | Poore Internet pe |
| Uniqueness | Sirf apne network mein unique | **Globally unique** |
| Cost | Free | ISP se milta hai (paid/allotted) |
| Internet access | Seedha nahi, **NAT** chahiye (5B mein) | Seedha |
| Example | `192.168.1.10`, `10.0.0.5` | `8.8.8.8`, `142.250.x.x` |

> **Trap:** `172.32.0.1` **public** hai (private range sirf 172.16 se 172.31). `172.15.x.x` bhi public.

### 3.2 Unicast, Multicast, Broadcast addressing
- **Unicast:** Class A/B/C addresses. 
- **Multicast:** Class D (`224.0.0.0` se `239.255.255.255`).
- **Broadcast:** Directed (`x.x.x.255` jaisa) aur limited (`255.255.255.255`).

---

## 4. Subnet Mask aur Subnetting

### 4.1 Subnet Mask kya hai?
**Subnet mask** ek **32-bit number** hai jo batata hai IP address ka kaunsa hissa **network** hai aur kaunsa **host.**
- Mask mein **1s = network (+ subnet) bits**, **0s = host bits.** (1s hamesha left se continuous, phir 0s.)
- Example: `255.255.255.0` = `11111111.11111111.11111111.00000000` = **/24** (24 ones).
- **Network ID nikalne ka tareeka: `IP AND Mask`** (bitwise AND).

**Analogy:** Mask ek **stencil** hai: jahan 1 hai wahan se network part dikhta hai, jahan 0 hai wahan host part chhup jaata hai.

### 4.2 Host local hai ya remote? (interview concept)
Jab host A ko host B ko data bhejna hota hai:
1. A apne **IP AND mask** se apna network ID nikalta hai.
2. B ka **IP AND (A ka mask)** se B ka network ID nikalta hai.
3. **Dono same** -> B local hai -> seedha (ARP se MAC nikaal ke) bhejo. **Alag** -> **default gateway (router)** ko bhejo.

### 4.3 Subnetting kya hai?
Ek bade network ko **chhote sub-networks (subnets)** mein todna, **host bits se kuch bits "udhaar" (borrow) lekar** subnet bits banane ke liye.

```
Pehle (Class C):  [ Network 24 bits | Host 8 bits ]
Baad (s bits borrow): [ Network 24 | Subnet s bits | Host (8 - s) bits ]
```

**Kyun zaroori hai?**
- IP addresses ki **waste kam.**
- **Broadcast domain chhota** -> performance behtar.
- **Security / organization** (departments alag).
- **Management** aasan.

### 4.4 Subnetting ke formulas

Maan lo s = subnet ke liye borrowed bits, h = bache hue host bits.

```
Number of subnets          = 2^s
Hosts per subnet (usable)  = 2^h - 2
Naya prefix length         = original prefix + s
Block size (subnet jump)   = 256 - (mask value in the "interesting octet")  = 2^h  (us octet ke bits mein)
```

> **Note (older rule):** Purane notes mein subnets = **2^s - 2** (subnet-zero aur all-ones subnet ko exclude karte the). **Modern (CIDR) mein 2^s** allowed hai. Agar question mein na likha ho to **2^s** lo, aur agar options mein dono dikhein to question ka context dekho ("classful era" ya "subnet-zero allowed").

### 4.5 Subnet mask chart (Class C, last octet)

| Prefix | Mask (last octet) | Borrowed bits s | Subnets (2^s) | Host bits h | Usable hosts (2^h - 2) | Block size |
|---|---|---|---|---|---|---|
| /24 | 0 | 0 | 1 | 8 | 254 | 256 |
| /25 | **128** | 1 | 2 | 7 | **126** | 128 |
| /26 | **192** | 2 | 4 | 6 | **62** | 64 |
| /27 | **224** | 3 | 8 | 5 | **30** | 32 |
| /28 | **240** | 4 | 16 | 4 | **14** | 16 |
| /29 | **248** | 5 | 32 | 3 | **6** | 8 |
| /30 | **252** | 6 | 64 | 2 | **2** | 4 |
| /31 | 254 | 7 | 128 | 1 | 0 (special, neeche) | 2 |
| /32 | 255 | 8 | 256 | 0 | 1 (host route) | 1 |

> **/31:** RFC 3021 ke hisaab se **point-to-point links** pe use hota hai (dono addresses usable). **/32:** ek single host (host route).

### 4.6 Subnetting ke steps (step-by-step method, "interesting octet" trick)

**Given: IP address + mask (ya prefix).** Network ID, broadcast, host range nikalna:
1. Mask ka **interesting octet** pehchano (wo octet jo na 255 hai na 0).
2. **Block size = 256 - mask value** us octet mein.
3. Us octet ka IP value kis **block (multiple of block size)** mein girta hai dekho. Wo multiple = **network ID** us octet mein. (Baaki octets: mask 255 wale = IP jaise, mask 0 wale = 0.)
4. **Broadcast** = **next block ka start - 1** us octet mein (aur baad ke octets 255).
5. **First host** = network ID + 1, **Last host** = broadcast - 1.
6. **Usable hosts** = 2^h - 2.

---

## 5. CIDR (Classless Inter-Domain Routing)

### 5.1 Ye kya hai?
CIDR mein **class ka concept khatam.** Network part ki length **kisi bhi bit tak** ho sakti hai. Address likhte hain **`IP/prefix-length`** (slash notation): `192.168.1.0/26`, `10.4.0.0/13`.

### 5.2 Kyun zaroori hai?
- **Classful waste:** 300 hosts chahiye to Class C (254) kam, Class B (65,534) bahut zyada. CIDR mein **/23 (510 hosts)** de sakte hain.
- **Routing table size:** CIDR se **route aggregation** (supernetting) possible, jisse Internet routing tables chhote rehte hain.

### 5.3 CIDR block ke rules
- Prefix `/n` ka matlab **pehle n bits network.** Block mein addresses = **2^(32 - n).**
- Block ka **starting address, block size se divisible** hona chahiye (alignment).

### 5.4 Common CIDR table

| Prefix | Mask | Total addresses | Usable hosts |
|---|---|---|---|
| /8 | 255.0.0.0 | 16,777,216 | 16,777,214 |
| /16 | 255.255.0.0 | 65,536 | 65,534 |
| /20 | 255.255.240.0 | 4,096 | 4,094 |
| /22 | 255.255.252.0 | 1,024 | 1,022 |
| /23 | 255.255.254.0 | 512 | 510 |
| /24 | 255.255.255.0 | 256 | 254 |
| /25 | 255.255.255.128 | 128 | 126 |
| /26 | 255.255.255.192 | 64 | 62 |
| /27 | 255.255.255.224 | 32 | 30 |
| /28 | 255.255.255.240 | 16 | 14 |
| /29 | 255.255.255.248 | 8 | 6 |
| /30 | 255.255.255.252 | 4 | 2 |

### 5.5 Classful vs CIDR

| Point | Classful | CIDR (Classless) |
|---|---|---|
| Network size | Fixed (A/B/C) | **Flexible (any /n)** |
| Notation | Class se pata (default mask) | **Slash notation (IP/n)** |
| Address waste | **Zyada** | **Kam** |
| Route aggregation | Nahi | **Haan** |
| Routing protocols | RIPv1 (mask nahi bhejta) | RIPv2, OSPF, BGP (mask bhejte hain) |

---

## 6. VLSM (Variable Length Subnet Mask)

### 6.1 Ye kya hai?
Normal (**FLSM**, Fixed Length) subnetting mein **sab subnets ek jaise size ke** hote hain. **VLSM** mein **ek hi network ko alag-alag size ke subnets** mein baanta jaata hai (alag-alag masks), **zaroorat ke hisaab se.**

### 6.2 Kyun zaroori hai?
Ek department mein 100 hosts, doosre mein sirf 10, aur router-to-router link mein sirf 2 chahiye. FLSM mein sab ko 100+ hosts wala bada subnet dena padta (waste). VLSM mein **jitna chahiye utna hi** milta hai.

### 6.3 VLSM allocation ke rules (steps)
1. Saari requirements **bade se chhote** (descending order) sort karo.
2. Har requirement ke liye **chhota se chhota power of 2** (hosts + 2 <= block size) chuno. (Block size = 2^h, usable = 2^h - 2.)
3. **Sabse bada pehle**, address space ke **shuru** se allocate karo.
4. Agla subnet **pichhle subnet ke broadcast ke baad wale address** se shuru.
5. Overlap na ho, aur har subnet ka start **apne block size se divisible** ho.

---

## 7. Supernetting (Route Aggregation)

### 7.1 Ye kya hai?
Subnetting ka ulta: **kai chhote contiguous networks ko ek bade network (supernet) mein jodna**, ek hi route entry se advertise karne ke liye. Mask **chhota** (prefix kam) ho jaata hai.

### 7.2 Rules (valid supernet ke liye)
1. Networks **contiguous** (lagataar) hon.
2. Number of networks **power of 2** ho (2, 4, 8, ...).
3. **Pehle network ka address (relevant octet mein) us number se divisible** ho. (Alignment rule: e.g., 4 networks ke liye start 0, 4, 8, ... hona chahiye.)

### 7.3 Prefix kaise nikalte hain
N networks (power of 2) ko jodna hai to prefix = **original prefix - log2(N)**. (4 Class C /24 networks -> 24 - 2 = **/22**.)

---

## 8. Commands aur Code (short)

### 8.1 Host ki IP config dekhna
```
Windows:  ipconfig            (detail ke liye: ipconfig /all)
Linux  :  ip addr   (ya: ifconfig)
```
Sample output (Windows `ipconfig`):
```
IPv4 Address. . . . . . . . . . . : 192.168.1.25      <- host ka IP
Subnet Mask . . . . . . . . . . . : 255.255.255.0     <- mask (/24)
Default Gateway . . . . . . . . . : 192.168.1.1       <- router ka IP (bahar jaane ka darwaza)
```
- Agar IP `169.254.x.x` dikhe -> **APIPA**, yaani DHCP se IP nahi mila.

### 8.2 Python se subnet calculation (checker ki tarah)
```python
import ipaddress

# Ek IP aur mask ka subnet
net = ipaddress.ip_network("192.168.1.130/26", strict=False)
print(net.network_address)     # 192.168.1.128
print(net.broadcast_address)   # 192.168.1.191
print(net.netmask)             # 255.255.255.192
print(net.num_addresses)       # 64  (total, usable = 62)

hosts = list(net.hosts())      # usable hosts
print(hosts[0], hosts[-1], len(hosts))   # 192.168.1.129 192.168.1.190 62

# /24 ko /27 subnets mein todna
for s in ipaddress.ip_network("192.168.1.0/24").subnets(new_prefix=27):
    print(s)   # 192.168.1.0/27, 192.168.1.32/27, ... 192.168.1.224/27
```
Exam mein calculator nahi milega, par is code se apne manual answers verify kar sakte ho.

---

## 9. Numericals (Solved)

> **Dhyan rakho:** Har numerical mein steps likhe hain. **Interesting octet + block size** wala method sabse tez hai. Binary AND se verify karo.

### Numerical 1: Network ID, broadcast, host range (given IP/prefix)
**Q.** `192.168.1.130/26` ka network ID, broadcast address, first/last usable host aur total usable hosts?

**Solution:**
- /26 -> mask = `255.255.255.192`. Interesting octet = **4th**, mask value 192.
- Block size = 256 - 192 = **64**. Blocks (4th octet): 0, 64, 128, 192.
- IP ka 4th octet = 130 -> **128 se 191 ke block mein** (128 <= 130 < 192).
- **Network ID = 192.168.1.128**
- **Broadcast = next block (192) - 1 = 192.168.1.191**
- **First host = 192.168.1.129, Last host = 192.168.1.190**
- Host bits h = 32 - 26 = 6 -> usable = 2^6 - 2 = **62**

**Binary AND verify:** `130 = 10000010`, `192 = 11000000` -> AND = `10000000` = **128** ✓

### Numerical 2: Class C ko subnets mein baantna (requirement: subnets)
**Q.** `192.168.10.0/24` ko kam se kam **6 subnets** mein baantna hai. Mask, subnets, hosts per subnet aur saare subnet ranges?

**Solution:**
- 2^s >= 6 -> **s = 3** (2^3 = 8 subnets)
- Naya prefix = 24 + 3 = **/27** -> mask **255.255.255.224**
- Host bits h = 5 -> hosts = 2^5 - 2 = **30** per subnet
- Block size = 256 - 224 = **32**

| Subnet # | Network ID | First host | Last host | Broadcast |
|---|---|---|---|---|
| 1 | 192.168.10.0 | .1 | .30 | .31 |
| 2 | 192.168.10.32 | .33 | .62 | .63 |
| 3 | 192.168.10.64 | .65 | .94 | .95 |
| 4 | 192.168.10.96 | .97 | .126 | .127 |
| 5 | 192.168.10.128 | .129 | .158 | .159 |
| 6 | 192.168.10.160 | .161 | .190 | .191 |
| 7 | 192.168.10.192 | .193 | .222 | .223 |
| 8 | 192.168.10.224 | .225 | .254 | .255 |

(8 subnets mile, 6 ki zaroorat thi, 2 future ke liye bache.)

### Numerical 3: Hosts ki requirement se mask (Class B)
**Q.** `172.16.0.0/16` ko aise subnet karo ki har subnet mein **kam se kam 500 hosts** ho sakein. Mask, subnets ki sankhya aur pehle do subnets?

**Solution:**
- Hosts: 2^h - 2 >= 500 -> **h = 9** (2^9 - 2 = 510 >= 500; h = 8 se sirf 254)
- Prefix = 32 - 9 = **/23** -> mask = `255.255.254.0`
- Borrowed bits s = 23 - 16 = **7** -> subnets = 2^7 = **128**
- Interesting octet = **3rd** (mask 254), block size = 256 - 254 = **2**
- **Subnet 1:** `172.16.0.0/23` -> hosts `172.16.0.1` se `172.16.1.254`, broadcast `172.16.1.255`
- **Subnet 2:** `172.16.2.0/23` -> hosts `172.16.2.1` se `172.16.3.254`, broadcast `172.16.3.255`
- Hosts per subnet = **510**

### Numerical 4: Class A ko 1000 subnets mein
**Q.** `10.0.0.0/8` se kam se kam **1000 subnets** chahiye. Mask aur hosts per subnet?

**Solution:**
- 2^s >= 1000 -> **s = 10** (2^10 = 1024)
- Prefix = 8 + 10 = **/18** -> mask = `255.255.192.0`
- Host bits h = 32 - 18 = 14 -> hosts = 2^14 - 2 = 16384 - 2 = **16,382**

### Numerical 5: Dusra IP, /28 prefix
**Q.** `200.10.20.75/28` ka network ID, broadcast aur host range?

**Solution:**
- /28 -> mask `255.255.255.240`, block size = 256 - 240 = **16**. Blocks: 0, 16, 32, 48, **64**, 80...
- 75 -> **64 se 79 ke block mein**
- **Network ID = 200.10.20.64**, **Broadcast = 200.10.20.79**
- **Host range = 200.10.20.65 se 200.10.20.78**, hosts = 2^4 - 2 = **14**

### Numerical 6: Mask octet 3rd mein (/20)
**Q.** `150.150.150.150` mask `255.255.240.0` (/20). Network ID, broadcast, hosts?

**Solution:**
- Interesting octet = **3rd** (240). Block size = 256 - 240 = **16**
- 3rd octet = 150 -> 150 / 16 = 9.375 -> **9 x 16 = 144**
- **Network ID = 150.150.144.0**
- Next block start = 160 -> **Broadcast = 150.150.159.255**
- **Host range = 150.150.144.1 se 150.150.159.254**
- Host bits = 12 -> hosts = 2^12 - 2 = **4,094**

**Binary verify:** 150 = `10010110`; 240 = `11110000` -> AND = `10010000` = **144** ✓. Broadcast: host bits (last 4 of 3rd octet) 1 kar do -> `10011111` = **159** ✓.

### Numerical 7: Do IPs same subnet mein hain?
**Q.** `192.168.5.37` aur `192.168.5.62`, mask `255.255.255.224` (/27). Same subnet?

**Solution:**
- Block size = 256 - 224 = 32. Blocks: 0, 32, 64...
- 37 -> block 32 se 63 (network `.32`, broadcast `.63`)
- 62 -> block 32 se 63 mein bhi.
- **Haan, same subnet.** (Dono ka network ID = 192.168.5.32.)
- AND check: 37 = `00100101`, 62 = `00111110`, mask 224 = `11100000` -> dono AND = `00100000` = 32 ✓.
- Agar doosra IP `192.168.5.65` hota to **alag subnet** (block 64-95).

### Numerical 8: Hosts count se mask nikalna
**Q.** Ek LAN mein **60 hosts** hain. Sabse chhota subnet mask (Class C)?

**Solution:**
- 2^h - 2 >= 60 -> h = 6 (62 >= 60 ✓). (h = 5 se sirf 30)
- Prefix = 32 - 6 = **/26** -> mask **255.255.255.192**
- Usable hosts = **62**

### Numerical 9: CIDR block ka range
**Q.** CIDR block `130.65.0.0/19`: mask, total addresses, first aur last address?

**Solution:**
- /19 -> host bits = 13 -> total addresses = 2^13 = **8,192** (usable 8,190)
- Mask: 19 = 8 + 8 + 3 -> `255.255.224.0`. Interesting octet = 3rd, block size = 256 - 224 = **32**
- Block: 3rd octet 0 se 31
- **First = 130.65.0.0**, **Last (broadcast) = 130.65.31.255**

### Numerical 10: CIDR route aggregation
**Q.** Networks `192.168.0.0/24`, `192.168.1.0/24`, `192.168.2.0/24`, `192.168.3.0/24` ko ek route mein aggregate karo.

**Solution:**
- 4 networks (power of 2 ✓), contiguous ✓, start 0 (divisible by 4 ✓)
- Prefix = 24 - log2(4) = 24 - 2 = **/22**
- 3rd octet binary: 0 = `000000 00`, 1 = `000000 01`, 2 = `000000 10`, 3 = `000000 11`. Pehle 6 bits common (`000000`), isliye mask 3rd octet = `11111100` = 252
- **Supernet = 192.168.0.0/22**, mask **255.255.252.0**, total addresses = 1024

**Counter-example (trap):** `192.168.1.0/24` aur `192.168.2.0/24` ko **/23 mein aggregate nahi kar sakte** (kyunki `/23` block `192.168.0.0/23` (0-1) ya `192.168.2.0/23` (2-3) hota hai, 1 aur 2 alag blocks mein hain). Start 1, 2 ke multiple nahi.

### Numerical 11: VLSM (poora solved example)
**Q.** Network `192.168.1.0/24`. Requirements: **LAN-A: 100 hosts, LAN-B: 50 hosts, LAN-C: 25 hosts, LAN-D: 10 hosts, aur 2 router-to-router point-to-point links (har ek mein 2 hosts).** VLSM se subnets design karo.

**Solution:**
**Step 1: Sort karo (descending)** aur block size chuno (usable >= hosts):

| Requirement | Hosts | Block (power of 2, usable >= need) | Prefix | Mask (last octet) |
|---|---|---|---|---|
| LAN-A | 100 | 128 (usable 126) | **/25** | 128 |
| LAN-B | 50 | 64 (usable 62) | **/26** | 192 |
| LAN-C | 25 | 32 (usable 30) | **/27** | 224 |
| LAN-D | 10 | 16 (usable 14) | **/28** | 240 |
| Link-1 | 2 | 4 (usable 2) | **/30** | 252 |
| Link-2 | 2 | 4 (usable 2) | **/30** | 252 |

Total = 128 + 64 + 32 + 16 + 4 + 4 = **248 <= 256** ✓ (fit ho jaata hai).

**Step 2: Allocate (bade se chhota, start se):**

| Subnet | Network | Mask | Host range | Broadcast |
|---|---|---|---|---|
| LAN-A | 192.168.1.0/25 | 255.255.255.128 | .1 - .126 | .127 |
| LAN-B | 192.168.1.128/26 | 255.255.255.192 | .129 - .190 | .191 |
| LAN-C | 192.168.1.192/27 | 255.255.255.224 | .193 - .222 | .223 |
| LAN-D | 192.168.1.224/28 | 255.255.255.240 | .225 - .238 | .239 |
| Link-1 | 192.168.1.240/30 | 255.255.255.252 | .241 - .242 | .243 |
| Link-2 | 192.168.1.244/30 | 255.255.255.252 | .245 - .246 | .247 |

- **Bacha hua:** `192.168.1.248` se `.255` (8 addresses) future ke liye free.
- **FLSM se compare:** Agar fixed size lete to 100 hosts wala /25 sab ke liye lena padta, aur ek /24 se sirf **2 subnets** milte. 6 subnets ki requirement poori nahi hoti. VLSM ne kaam kar diya.

### Numerical 12: Supernetting
**Q.** Class C networks `205.16.32.0`, `205.16.33.0`, `205.16.34.0`, `205.16.35.0` ko supernet karo. Mask aur valid hai ya nahi?

**Solution:**
- 4 networks (power of 2 ✓), contiguous ✓, 3rd octet 32 **divisible by 4 ✓** -> valid.
- Prefix = 24 - 2 = **/22**, supernet = **205.16.32.0/22**, mask = **255.255.252.0**
- Total addresses = 2^10 = 1024.

**Invalid example:** `200.1.1.0`, `200.1.2.0`, `200.1.3.0`, `200.1.4.0` -> 4 networks hain par start `1` **4 se divisible nahi** -> **ek supernet mein nahi aa sakte.**

### Practice Problems (answers neeche)

1. In IPs ki class batao: `10.5.6.7`, `150.1.1.1`, `200.5.5.5`, `230.1.1.1`, `245.0.0.1`.
2. `172.20.45.99/20` ka network ID, broadcast, host range aur hosts?
3. `192.168.50.0` ko mask `255.255.255.224` se subnet kiya. Subnets aur hosts per subnet?
4. Class C `200.10.10.0` ko 5 subnets chahiye, har ek mein kam se kam 25 hosts. Kaunsa mask?
5. Kam se kam 40 hosts ke liye sabse chhota mask?
6. `10.1.1.1/24` aur `10.1.2.1/24` same subnet mein hain?
7. VLSM: `192.168.10.0/24` mein requirements: **60, 30, 14, 2** hosts. Subnets allocate karo.
8. CIDR block `200.10.0.0/21` ka range aur total addresses?
9. `220.8.16.0` se start hone wale 4 Class C networks ka supernet?
10. `192.168.1.77/28` ka network ID aur broadcast?
11. `172.31.5.5` aur `172.32.5.5`, kaun sa private hai?

**Answers:**
1. **A, B, C, D, E**
2. /20 -> 3rd octet block 16. 45 = `00101101`, AND `11110000` = `00100000` = 32. **Network = 172.20.32.0**, **Broadcast = 172.20.47.255**, **Hosts = 172.20.32.1 se 172.20.47.254**, hosts = 2^12 - 2 = **4,094**
3. Mask 224 -> s = 3 -> **8 subnets**, h = 5 -> **30 hosts** per subnet
4. Subnets: 2^s >= 5 -> s = 3 (8 subnets). Hosts: 2^5 - 2 = 30 >= 25 ✓. **Mask = /27 = 255.255.255.224**
5. 2^h - 2 >= 40 -> h = 6 (62) -> **/26 (255.255.255.192)**
6. **Nahi.** (Network IDs `10.1.1.0` aur `10.1.2.0`, alag subnets /24 pe.)
7. Block sizes: 60 -> 64 (/26), 30 -> 32 (/27), 14 -> 16 (/28), 2 -> 4 (/30).
   - `192.168.10.0/26` (0-63, hosts .1-.62, bcast .63)
   - `192.168.10.64/27` (64-95, hosts .65-.94, bcast .95)
   - `192.168.10.96/28` (96-111, hosts .97-.110, bcast .111)
   - `192.168.10.112/30` (112-115, hosts .113-.114, bcast .115)
8. /21 -> host bits 11 -> **2048 addresses**. 3rd octet mask = 248 (block 8). **200.10.0.0 se 200.10.7.255**
9. 220.8.16.0, .17.0, .18.0, .19.0: 16 divisible by 4 ✓ -> **220.8.16.0/22**, mask **255.255.252.0**
10. 77 -> block 64 (/28 block 16: 64-79). **Network = 192.168.1.64**, **Broadcast = 192.168.1.79**, hosts .65 - .78
11. `172.31.5.5` **private** (range 172.16 - 172.31). `172.32.5.5` **public.**

---

## 10. Common Mistakes & Confusions

1. **Hosts = 2^h, "-2" bhool jaana.** Usable hosts = **2^h - 2** (network aur broadcast hata ke).
2. **Class A ke networks 128 samajhna.** Usable **126** (0 aur 127 reserved).
3. **127.0.0.1 hi loopback maanna.** Poora **127.0.0.0/8** loopback hai.
4. **Private range 172.16.x.x - 172.255.x.x samajhna.** Sahi: **172.16.0.0 - 172.31.255.255.**
5. **Block size = 256 - mask** hota hai (interesting octet mein); poore mask se nahi.
6. **Broadcast = next block - 1**, network ID + block size nahi.
7. **Prefix aur mask mix:** /27 = 255.255.255.224 (**224**, 240 nahi).
8. **Subnets 2^s - 2 ya 2^s?** Question ka convention dekho. Modern = 2^s.
9. **VLSM mein chhota subnet pehle allocate karna.** Hamesha **bade se chhota.** Alignment bhi dekho.
10. **Supernetting mein non-aligned networks jodna.** Start divisible hona chahiye (e.g., 4 networks -> start multiple of 4).
11. **`.255` ko hamesha broadcast maan lena.** `192.168.1.255/23` actually ek **valid host** hai (network `192.168.0.0/23` ka). Broadcast = host bits all 1, mask dekho.
12. **Network ID ko host ko assign karna** ya **broadcast address** assign karna. Dono invalid hain.
13. **Class D/E ko host address maanna.** D multicast, E reserved.

---

## 11. Interview Corner

### Frequently Asked Questions

| # | Question | Kitna frequently? |
|---|---|---|
| 1 | IPv4 address kya hai? Format? | **Very frequent** |
| 2 | IP address classes (A-E), ranges | **Very frequent** |
| 3 | Subnetting kya hai aur kyun? | **Very frequent** |
| 4 | Subnet mask kya hota hai? Network ID kaise nikalte hain? | **Very frequent** |
| 5 | Private vs public IP | **Very frequent** |
| 6 | Classful vs CIDR | Frequent |
| 7 | Loopback address, APIPA | Frequent |
| 8 | Hosts per subnet formula, "-2" kyun | Frequent |
| 9 | Limited broadcast vs directed broadcast | Sometimes |
| 10 | VLSM kya hai, FLSM se difference | Sometimes |
| 11 | Supernetting kya hai? | Sometimes |
| 12 | Host kaise decide karta hai ki destination local hai ya remote? | Sometimes (tricky) |
| 13 | Default gateway kya hota hai? | Frequent |

### Model Answers

**Q1. IPv4 address?**
"IPv4 address 32-bit ka logical address hota hai jo network par har device ko uniquely pehchanta hai. Ise 4 octets mein dotted decimal form mein likhte hain, jaise 192.168.1.10. Isme network part aur host part hota hai, aur total 2^32 yaani lagbhag 4.3 billion addresses possible hain."

**Q2. Classes?**
"Classful addressing mein 5 classes hain. Class A ka first octet 1 se 126 hota hai, default mask 255.0.0.0, aur 16 million se zyada hosts. Class B 128 se 191, mask 255.255.0.0, 65,534 hosts. Class C 192 se 223, mask 255.255.255.0, 254 hosts. Class D 224 se 239 multicast ke liye, aur Class E 240 se 255 experimental."

**Q3. Subnetting?**
"Subnetting mein ek bade network ko host bits se kuch bits udhaar leke chhote subnets mein todte hain. Isse IP waste kam hota hai, broadcast domain chhota hota hai, performance aur security behtar hoti hai, aur management aasan hota hai."

**Q4. Subnet mask aur network ID?**
"Subnet mask 32-bit number hai jisme 1s network part aur 0s host part dikhate hain. Network ID nikalne ke liye IP address aur subnet mask ka bitwise AND karte hain."

**Q5. Private vs public IP?**
"Private IPs sirf local network mein use hote hain aur Internet par route nahi hote. Ye RFC 1918 ke hisaab se 10.0.0.0/8, 172.16.0.0/12 aur 192.168.0.0/16 hain. Public IPs globally unique hote hain aur Internet par route hote hain. Private IP se Internet jaane ke liye NAT chahiye."

**Q6. Classful vs CIDR?**
"Classful mein network size fixed hota tha (A, B, C), jisse bahut addresses waste hote the. CIDR mein prefix length kuch bhi ho sakti hai, slash notation mein likhte hain, jaise 192.168.1.0/26. Isse flexible allocation aur route aggregation possible hota hai."

**Q7. Loopback aur APIPA?**
"Loopback address 127.0.0.1 hai (poora 127.0.0.0/8 block), jo device khud ko test karne ke liye use hota hai. APIPA 169.254.0.0/16 range hai jo Windows tab khud assign kar leta hai jab DHCP server se IP nahi milta."

**Q8. Hosts formula mein -2 kyun?**
"Har subnet ka pehla address (host bits sab 0) network address hota hai aur aakhri address (host bits sab 1) broadcast address hota hai. Ye dono kisi host ko assign nahi hote, isliye usable hosts 2^h minus 2 hote hain."

**Q9. Limited vs directed broadcast?**
"Limited broadcast 255.255.255.255 hai, jo sirf local network tak jaata hai aur router ise aage nahi bhejta. Directed broadcast kisi specific network ke saare hosts ke liye hota hai, jaise 192.168.1.255, jahan host bits sab 1 hote hain."

**Q10. VLSM?**
"VLSM mein ek hi network ko alag-alag size ke subnets mein baantte hain, alag masks ke saath, taaki har segment ko utne hi addresses mile jitne chahiye. Allocation largest requirement se shuru karke chhote ki taraf hoti hai. FLSM mein sab subnets same size ke hote hain."

**Q11. Supernetting?**
"Supernetting mein kai contiguous chhote networks ko ek bade network mein jodte hain, taaki routing table mein ek hi entry rahe. Iske liye networks contiguous hone chahiye, unki sankhya power of 2 ho aur starting address aligned ho."

**Q12. Local ya remote kaise decide karta hai?**
"Host apne IP aur subnet mask ka AND karke apna network ID nikalta hai, aur destination IP ka bhi usi mask se AND karta hai. Dono same hon to destination local hai aur seedha bhejta hai (ARP se MAC nikaal ke). Alag hon to packet default gateway ko bhejta hai."

**Q13. Default gateway?**
"Default gateway local network ke router ka IP address hota hai, jo host us time use karta hai jab destination alag network mein ho. Ye host ke liye bahar ki duniya ka exit point hai."

### Cross-question Traps

1. **"192.168.1.255 hamesha broadcast hai?"** Trap. **Sahi:** Mask pe depend karta hai. /24 mein broadcast hai, par /23 mein (`192.168.0.0/23`) ye ek valid host address hai.
2. **"127.0.0.1 ke alawa koi loopback address hai?"** Trap. **Sahi:** Haan, poora 127.0.0.0/8 loopback hai, par practically sirf 127.0.0.1 use hota hai.
3. **"Do subnets ke beech communication ke liye kya chahiye?"** **Sahi:** Router (ya L3 switch). Subnet alag broadcast domain hota hai.
4. **"Subnetting se total hosts badhte hain ya ghatte hain?"** **Sahi:** Total usable hosts **ghatte** hain (har subnet mein 2 addresses network/broadcast ke jaate hain). Benefits waste aur performance mein milte hain, count mein nahi.
5. **"/30 mein kitne hosts?"** **Sahi:** 2 usable (4 - 2). (Modern note: /31 point-to-point links pe dono addresses use ho sakte hain, RFC 3021.)

---

## 12. MCQ Practice

**Q1.** `192.168.1.1` kaun si class mein hai?
(a) A (b) B (c) C (d) D
**Ans: (c).** 192-223 -> Class C.

**Q2.** Class B network mein usable hosts?
(a) 254 (b) 65,534 (c) 65,536 (d) 16,777,214
**Ans: (b).** 2^16 - 2.

**Q3.** `/26` ka subnet mask?
(a) 255.255.255.128 (b) 255.255.255.192 (c) 255.255.255.224 (d) 255.255.255.240
**Ans: (b).**

**Q4.** Kaun sa IP private hai?
(a) 172.32.0.1 (b) 172.31.5.5 (c) 192.169.1.1 (d) 11.0.0.1
**Ans: (b).** 172.16-172.31 private.

**Q5.** `/29` mein usable hosts?
(a) 2 (b) 6 (c) 8 (d) 14
**Ans: (b).** 2^3 - 2.

**Q6.** `200.1.1.130/26` ka network address?
(a) 200.1.1.0 (b) 200.1.1.64 (c) 200.1.1.128 (d) 200.1.1.192
**Ans: (c).** Block 64, 130 -> 128.

**Q7.** `10.1.1.1/8` ka directed broadcast?
(a) 10.1.1.255 (b) 10.1.255.255 (c) 10.255.255.255 (d) 255.255.255.255
**Ans: (c).**

**Q8.** Class A ka default mask?
(a) 255.0.0.0 (b) 255.255.0.0 (c) 255.255.255.0 (d) 255.255.255.255
**Ans: (a).**

**Q9.** APIPA range?
(a) 10.x.x.x (b) 127.x.x.x (c) 169.254.x.x (d) 192.168.x.x
**Ans: (c).**

**Q10.** Class C se 4 bits borrow karne par subnets aur mask?
(a) 8, /27 (b) 16, /28 (c) 16, /29 (d) 4, /26
**Ans: (b).** 2^4 = 16, 24 + 4 = /28.

**Q11.** First octet 230 kis class ka hai?
(a) B (b) C (c) D (d) E
**Ans: (c).** Multicast.

**Q12.** Loopback ka standard address?
(a) 0.0.0.0 (b) 127.0.0.1 (c) 255.255.255.255 (d) 169.254.0.1
**Ans: (b).**

**Q13.** Mask `255.255.255.248` mein hosts per subnet?
(a) 2 (b) 6 (c) 8 (d) 14
**Ans: (b).** /29.

**Q14.** Class C network ko mask `255.255.255.192` se subnet karne par subnets aur hosts per subnet?
(a) 2 aur 126 (b) 4 aur 62 (c) 8 aur 30 (d) 4 aur 64
**Ans: (b).**

**Q15.** Class B mein total networks (2^14)?
(a) 126 (b) 16,384 (c) 2,097,152 (d) 65,534
**Ans: (b).**

**Q16.** Kaun sa IP invalid hai?
(a) 192.168.1.255 (b) 10.0.0.256 (c) 172.16.0.1 (d) 8.8.8.8
**Ans: (b).** Octet 256 > 255.

**Q17.** 4 contiguous Class C networks ko supernet karne par prefix?
(a) /21 (b) /22 (c) /23 (d) /20
**Ans: (b).** 24 - 2.

**Q18.** `255.255.255.255` kya hai?
(a) Loopback (b) Limited broadcast (c) Network address (d) Default route
**Ans: (b).**

---

## 13. Quick Revision Cheat-Sheet

- **IPv4 = 32 bits = 4 octets (0-255).** Total 2^32 addresses. **Network ID = IP AND Mask.** Hosts = **2^h - 2.**
- **Classes (first octet):** A 1-126 (/8), B 128-191 (/16), C 192-223 (/24), D 224-239 (multicast), E 240-255 (reserved). 127 = loopback.
- **Private:** `10.0.0.0/8`, `172.16.0.0/12` (172.16-172.31), `192.168.0.0/16`. **APIPA:** `169.254.0.0/16`. **Limited broadcast:** `255.255.255.255`. **Default route:** `0.0.0.0/0`.
- **Subnetting formulas:** Subnets = **2^s**, Hosts = **2^h - 2**, new prefix = old + s. **Block size = 256 - mask (interesting octet).**
- **Mask octets:** 128, 192, 224, 240, 248, 252, 254, 255 = /25 ... /32 (Class C ke last octet mein). Hosts: **126, 62, 30, 14, 6, 2.**
- **Method:** Block size nikalo -> IP kis block mein -> Network ID (block start) -> Broadcast (next block - 1) -> hosts (+1 / -1).
- **CIDR:** `IP/prefix`, block = 2^(32 - n). **VLSM:** bade se chhote allocate, alignment dekho. **Supernetting:** contiguous + power of 2 + aligned, prefix = old - log2(N).

---

> **Part 5A complete.** Next: **Part 5B: IP Addressing II** (IPv6, NAT/PAT, DHCP DORA, ICMP: ping aur traceroute). Bolo **"next"**.
