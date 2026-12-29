# Part 6: Routing (Network Layer)

> Computer Networks for Placements | Hinglish notes | Part 6 of 18
> Is part mein: Routing vs forwarding, routing table, longest prefix match, static vs dynamic routing, Distance Vector (RIP, count-to-infinity), Link State (OSPF, Dijkstra), BGP aur Autonomous Systems, IPv4 header, fragmentation numericals (MTU, offset, MF), network-layer congestion control (brief), router vs Layer-3 switch.
> Pichhla part (5B): IPv6, NAT, DHCP, ICMP.

---

## 1. Routing vs Forwarding

### 1.1 Ye kya hai?
- **Forwarding (data plane):** Router ko jab ek **packet mile**, to **routing table dekh ke** usse **sahi outgoing interface / next hop** par bhejna. **Har packet ka kaam, bahut tez** (microseconds).
- **Routing (control plane):** Routing table **banana aur update karna**, yaani **best path nikalna** (routing algorithms/protocols se). **Kabhi-kabhi** hota hai (jab network badle).

### 1.2 Real-life analogy
Highway pe **GPS/map banana = routing** (kaunsa raasta best hai). **Chauraahe pe sign dekh ke mudna = forwarding.**

### 1.3 Kyun zaroori hai?
Router ek packet ko **source se destination tak** kai networks paar karwata hai. Har router ko pata hona chahiye **"is destination ke liye agla router kaun hai?"**. Ye jaankari routing se milti hai.

### 1.4 Router kya kya karta hai? (functions)
1. **Path determination** (routing protocols se best path).
2. **Packet forwarding** (routing table lookup).
3. **Layer 2 header rewrite** (naya MAC, TTL kam, checksum update).
4. **Broadcast domain todna** (har interface alag broadcast domain).
5. Extra: NAT, DHCP server/relay, ACL/firewall, QoS.

### 1.5 Router ke andar (concept)
```
 Input ports --> [ Switching Fabric ] --> Output ports (queue/buffer)
                          ^
                          |
              [ Routing Processor ]  <- routing protocols chalate hain, table banate hain
              (control plane)             (forwarding table ko update karta hai)
```

### 1.6 Packet forwarding ke steps (ek router par)
1. Frame aaya -> **destination MAC apna hai?** Haan to L2 header hatao.
2. IP header **checksum verify**, **TTL kam (-1)**. TTL = 0 ho gaya to **drop + ICMP Time Exceeded** bhejo.
3. **Header checksum dobara** calculate (kyunki TTL badla).
4. **Routing table mein destination IP dhundo** (**longest prefix match**).
5. **Next hop** (ya directly connected to destination) ka **MAC ARP se** nikalo.
6. **Naya L2 frame** banao aur outgoing interface se bhej do.

---

## 2. Routing Table aur Longest Prefix Match

### 2.1 Routing table kya hota hai?
Router ke andar **destination networks ki list**, aur har ek ke liye **kaha bhejna hai**.

| Field | Matlab |
|---|---|
| **Destination (network/prefix)** | Kaunsa network (e.g., `192.168.1.0/24`) |
| **Next hop** | Agla router ka IP |
| **Outgoing interface** | Kis port se bhejna hai |
| **Metric** | Cost/distance (hop count, bandwidth etc.) |

Entries aati hain 3 tarah se: **Directly connected** (router ke interfaces ke networks), **Static** (admin ne daali), **Dynamic** (routing protocols se).

### 2.2 Default route
`0.0.0.0/0` = **"baaki sab kuch"** ke liye. Agar koi specific entry match na ho to packet **default route** (aksar ISP ki taraf) se bhej dete hain. Ghar ke router mein ye ISP ki taraf hota hai.

### 2.3 Longest Prefix Match (BAHUT important)
Agar **ek se zyada entries match** karein, to **sabse lambe prefix (sabse specific)** wali entry chuni jaati hai.

**Example routing table:**

| Destination | Next hop |
|---|---|
| `192.168.1.0/24` | R1 |
| `192.168.1.128/25` | R2 |
| `192.168.0.0/16` | R3 |
| `0.0.0.0/0` (default) | R4 |

| Packet ka destination | Kaun si entries match? | Chuni gayi (longest) | Next hop |
|---|---|---|---|
| `192.168.1.200` | /24, /25 (128-255 ✓), /16, default | **/25** | **R2** |
| `192.168.1.50` | /24, /16, default (/25 me 50 nahi aata) | **/24** | **R1** |
| `192.168.77.5` | /16, default | **/16** | **R3** |
| `8.8.8.8` | sirf default | **/0** | **R4** |

### 2.4 Administrative Distance (AD) aur Metric (concept)
- **Metric:** **Ek hi protocol ke andar** best path chunne ka number (kam = behtar).
- **Administrative Distance:** **Alag-alag sources** (static, OSPF, RIP) same destination batayein to kise **trust** karna hai (kam AD = zyada trusted). **Vendor-specific (Cisco typical values):**

| Source | AD |
|---|---|
| Directly connected | 0 |
| Static route | 1 |
| eBGP | 20 |
| OSPF | 110 |
| RIP | 120 |
| iBGP | 200 |

---

## 3. Static vs Dynamic Routing

| Point | Static Routing | Dynamic Routing |
|---|---|---|
| Kaun table banata hai | **Admin manually** | **Routing protocols** (RIP, OSPF, BGP) |
| Failure par | **Automatic adjust nahi**, admin ko badalna padta hai | **Automatically** naya path dhundh leta hai |
| Overhead (CPU/bandwidth) | **Kam** (koi protocol traffic nahi) | Zyada (updates exchange) |
| Security | Zyada (kuch advertise nahi hota) | Kam (updates se info leak/attack) |
| Scalability | **Chhote networks** | **Bade networks** |
| Config | Simple (small), badi network mein mushkil | Initial setup complex |
| Use case | Stub networks, default route to ISP | Enterprise, ISP, Internet |

> **Floating static route:** Backup route jisko **zyada AD** dete hain; main (dynamic) route fail hone par hi active hota hai.

---

## 4. Routing Protocols ki Classification

```
Routing Protocols
 |-- Interior Gateway Protocols (IGP)  : ek Autonomous System (AS) ke ANDAR
 |      |-- Distance Vector : RIP (EIGRP bhi, Cisco, "advanced DV")
 |      |-- Link State      : OSPF, IS-IS
 |
 |-- Exterior Gateway Protocols (EGP)  : AS ke BEECH
        |-- Path Vector     : BGP
```

### 4.1 Autonomous System (AS)
**AS** = ek **single administrative control** ke andar networks aur routers ka group (jaise ek ISP, university, bada company) jiski **common routing policy** hoti hai. Har AS ko ek **AS Number (ASN)** milta hai. **Internet = AS ka network of networks.**

### 4.2 IGP vs EGP

| Point | IGP (Interior) | EGP (Exterior) |
|---|---|---|
| Kahan | **AS ke andar** | **Alag-alag AS ke beech** |
| Goal | **Best (shortest/fastest) path** | **Policy + reachability** (kaunsa route lena hai, business agreement) |
| Examples | RIP, OSPF, EIGRP, IS-IS | **BGP** |
| Scale | Organization | **Poora Internet** |

---

## 5. Distance Vector Routing (Bellman-Ford) aur RIP

### 5.1 Ye kya hai?
Har router **sirf apne direct neighbors** ko **apni poori routing table (distance vector)** periodically bhejta hai. Router **"neighbors se suni hui baaton"** ke basis par apni table update karta hai. Isse **"Routing by rumor"** kehte hain (kisi ke paas poore network ka map nahi).

**Analogy:** Aap sirf apne padosiyon se poochhte ho "Tum Mumbai kitni door ho?" aur jawab + padosi tak ka distance jodkar apni table banate ho.

### 5.2 Bellman-Ford equation
```
D_x(y) = min over all neighbors v of { c(x, v) + D_v(y) }

D_x(y) : x se y tak ka least cost
c(x, v): x se direct neighbor v tak ka cost
D_v(y) : neighbor v ka y tak ka cost (jo v ne bheja)
```

### 5.3 Kaise kaam karta hai (steps)
1. Shuru mein router ko sirf **directly connected** networks ka distance pata hota hai (baaki = infinity).
2. Periodically **apna vector neighbors ko bhejta hai.**
3. Neighbor ka vector mile to har destination ke liye `cost to neighbor + neighbor ka cost` nikalta hai aur **chhota wala** rakhta hai.
4. Jab tak koi change nahi hota (**convergence**), tab tak repeat.

### 5.4 Solved Example (Distance Vector)
**Topology:** Routers **A, B, C, D**. Links (cost): **A-B = 2, A-C = 5, B-C = 1, C-D = 3.**

```
        2          1
   A ------- B ------- C ------- D
    \_________________/   3
           5          (A-C = 5)
```

**Initial tables** (har router sirf direct neighbors jaanta hai):

| Router | to A | to B | to C | to D |
|---|---|---|---|---|
| A | 0 | 2 | 5 | inf |
| B | 2 | 0 | 1 | inf |
| C | 5 | 1 | 0 | 3 |
| D | inf | inf | 3 | 0 |

**Round 1** (sab neighbors ke vectors se update):
- **A:** to C = min(5 direct, via B: 2 + 1 = **3**) -> **3 (via B)**; to D = via C: 5 + 3 = **8** (via B ka D abhi inf) -> 8 (via C)
- **B:** to D = via C: 1 + 3 = **4** (via C)
- **C:** to A = min(5, via B: 1 + 2 = **3**) -> **3 (via B)**
- **D:** to A = 3 + 5 = 8 (via C); to B = 3 + 1 = **4** (via C)

**Round 2:**
- **A:** to D = min(via C: 5 + 3 = 8, **via B: 2 + 4 = 6**) -> **6 (via B)**
- **D:** to A = min(8, **via C: 3 + 3 = 6**) -> **6 (via C)** (kyunki C ka A tak ab 3 hai)

**Final converged tables (cost / next hop):**

| Router | to A | to B | to C | to D |
|---|---|---|---|---|
| **A** | 0 | 2 (B) | **3 (B)** | **6 (B)** |
| **B** | 2 (A) | 0 | 1 (C) | **4 (C)** |
| **C** | **3 (B)** | 1 (B) | 0 | 3 (D) |
| **D** | **6 (C)** | **4 (C)** | 3 (C) | 0 |

(Check: D to A = D-C-B-A = 3 + 1 + 2 = 6 ✓.)

### 5.4.1 Ek aur typical numerical (update calculation)
**Q.** Router A ke neighbors: **B (cost 2)** aur **C (cost 3)**. B ka vector: N1 = 4, N2 = 2, N3 = 7. C ka vector: N1 = 6, N2 = 1, N3 = 3. A ki nayi table?

**Solution:**
- N1 = min(2 + 4 = **6**, 3 + 6 = 9) = **6 via B**
- N2 = min(2 + 2 = **4**, 3 + 1 = **4**) = **4** (tie: via B ya C)
- N3 = min(2 + 7 = 9, 3 + 3 = **6**) = **6 via C**

### 5.5 RIP (Routing Information Protocol)
- **Distance Vector** protocol. **Metric = hop count.**
- **Max hop count = 15**, **16 = infinity (unreachable).**
- Updates **har 30 second** mein poori table ke saath.
- **UDP port 520.**
- **RIPv1:** classful (subnet mask nahi bhejta), **broadcast** updates. **RIPv2:** classless (mask bhejta hai, VLSM/CIDR support), **multicast `224.0.0.9`**. **RIPng** = IPv6 ke liye (UDP 521).
- **AD = 120.**
- **Faayde:** Simple. **Nuksan:** **Slow convergence**, 15 hop limit (bade network ke liye nahi), **count-to-infinity**, bandwidth waste (poori table baar-baar), hop count mein link speed ka dhyan nahi.

### 5.6 Count-to-Infinity Problem (BAHUT puchha jaata hai)

**Setup:** Linear network: **A --1-- B --1-- C**. Network **C** tak: B ka cost = 1, A ka cost = 2 (via B).

**C aur B ka link toot jaata hai.** B ko C tak ka raasta nahi mila. Par **A ne B ko bataya tha "main C tak 2 mein pahunch sakta hoon"**. B sochta hai "A ke through jaa sakta hoon: 1 + 2 = 3" aur table update karta hai (3, via A). Ab A ko B se pata chalta hai "B 3 mein pahunchta hai" -> A sochta hai 1 + 3 = **4**. Aise ek-doosre par bharosa karke **cost badhta jaata hai**, **infinity tak**:

| Update # | B ka cost to C | A ka cost to C |
|---|---|---|
| (link toota) | inf (actually 3 via A) | 2 |
| 1 | **3** | 2 |
| 2 | 3 | **4** |
| 3 | **5** | 4 |
| 4 | 5 | **6** |
| ... | ... | ... |
| aakhir | 16 (RIP ka "infinity") | 16 |

Packets beech mein **routing loop** mein ghoomte rehte hain (A <-> B) jab tak TTL khatam na ho.

**Solutions:**

| Technique | Idea |
|---|---|
| **Define infinity = 16** (RIP) | Count jaldi 16 par ruk jaata hai (limit) |
| **Split Horizon** | Router **jis neighbor se route seekha, usi ko wo route wapas advertise nahi karta.** (A ne C ka route B se seekha, to B ko C ke baare mein nahi batayega.) |
| **Split Horizon with Poison Reverse** | Wapas advertise karta hai, par **metric = infinity (16)** ke saath (ye explicitly batata hai "mere through mat aao") |
| **Triggered updates** | Link fail hote hi **turant** update bhejo, 30-second timer ka wait nahi |
| **Hold-down timers** | Route fail hone ke baad kuch der **naye updates ignore** karo us route ke liye |

> **Note:** **Split horizon** sirf **do routers wale loops** solve karta hai, **teen ya zyada routers ke loops** ke liye poori guarantee nahi.

---

## 6. Link State Routing aur OSPF

### 6.1 Ye kya hai?
Har router **poore network ka map (topology)** banata hai. Wo apne **links aur unke costs** ki jaankari **sab routers ko flood** karta hai. Fir har router **khud Dijkstra algorithm** chala ke **shortest path tree** banata hai.

**Analogy:** Har aadmi ke paas **poore shehar ka map** (Google Maps jaisa), aur wo khud best raasta nikalta hai. (Distance vector mein sirf padosi ka bataya hua "ye raasta lo" hota hai.)

### 6.2 Steps
1. **Neighbor discovery:** **Hello** packets se direct neighbors pata karo.
2. **Link State Advertisement (LSA/LSP) banao:** "Mera neighbor X (cost c1), Y (cost c2)..."
3. **Flood:** LSA **poore area ke saare routers** ko bhejo (har router aage forward karta hai).
4. Sabke paas **identical Link State Database (LSDB)** (poora map).
5. Har router **Dijkstra (SPF)** chala ke apni **shortest path tree** banata hai -> routing table.
6. Link change ho to **sirf changed LSA flood** hota hai (poori table nahi).

### 6.3 Dijkstra's Algorithm (steps)
1. Source ka distance = 0, baaki = infinity. Sab nodes "unvisited".
2. **Sabse chhota distance wala unvisited node** chuno -> "visited" mark karo.
3. Uske **neighbors ke distance relax** karo: `new = dist[u] + cost(u, v)`, agar `new < dist[v]` to update (aur previous node note).
4. Jab tak saare nodes visited na ho jaayein, repeat.

### 6.3.1 Solved Example (Dijkstra)
**Graph (source = A):** Edges: **A-B = 2, A-C = 4, B-C = 1, B-D = 7, C-E = 3, D-E = 2, D-F = 1, E-F = 5.**

| Step | Visited (chuna gaya) | A | B | C | D | E | F | Notes |
|---|---|---|---|---|---|---|---|---|
| 0 | - | 0 | inf | inf | inf | inf | inf | Start |
| 1 | **A** | 0 | **2 (A)** | **4 (A)** | inf | inf | inf | A ke neighbors |
| 2 | **B** (2) | 0 | 2 | **3 (B)** | **9 (B)** | inf | inf | C: 2+1 = 3 < 4; D: 2+7 = 9 |
| 3 | **C** (3) | 0 | 2 | 3 | 9 | **6 (C)** | inf | E: 3+3 = 6 |
| 4 | **E** (6) | 0 | 2 | 3 | **8 (E)** | 6 | **11 (E)** | D: 6+2 = 8 < 9; F: 6+5 = 11 |
| 5 | **D** (8) | 0 | 2 | 3 | 8 | 6 | **9 (D)** | F: 8+1 = 9 < 11 |
| 6 | **F** (9) | 0 | 2 | 3 | 8 | 6 | 9 | Done |

**Final shortest distances from A:**
- B = **2** (A-B)
- C = **3** (A-B-C)
- E = **6** (A-B-C-E)
- D = **8** (A-B-C-E-D)
- F = **9** (A-B-C-E-D-F)
- A ki routing table: sab destinations ka **next hop = B** (kyunki sab shortest paths B se hoke jaate hain).

### 6.4 OSPF (Open Shortest Path First)
- **Link State** IGP. **Open standard** (RFC), bade enterprise networks mein sabse common.
- **Algorithm:** Dijkstra (SPF).
- **Metric = Cost**, jo bandwidth par based hota hai: **`cost = reference bandwidth / interface bandwidth`** (reference default **100 Mbps** = 10^8 bps).
  - 10 Mbps -> 10, 100 Mbps -> 1, 1 Gbps -> 0.1 (round up **1**, isliye modern networks mein reference BW badhate hain).
- **Transport:** OSPF **seedha IP ke upar** (**IP protocol number 89**), **TCP/UDP nahi.**
- **Multicast addresses:** **`224.0.0.5`** (all OSPF routers), **`224.0.0.6`** (DR/BDR).
- **Areas:** Bade network ko **areas** mein baantte hain, **Area 0 = backbone.** Isse LSA flooding aur SPF computation chhota rehta hai (scalability).
- **DR/BDR (Designated Router / Backup DR):** Shared (broadcast) networks par har router sabse adjacency na banaye, isliye ek DR elect hota hai.
- **Hello interval** (broadcast networks par) default **10 s**, **dead interval 40 s.**
- **AD = 110.** **OSPFv3** = IPv6 ke liye.
- **Fayde:** Fast convergence, loop-free, VLSM/CIDR support, scalable (areas). **Nuksan:** Zyada CPU/memory, config complex.

### 6.5 Distance Vector vs Link State

| Point | Distance Vector (RIP) | Link State (OSPF) |
|---|---|---|
| Kya jaanta hai router | **Sirf neighbors ki baat** (rumor) | **Poora network map** |
| Kya bhejta hai | **Poori routing table**, neighbors ko | **Sirf link info (LSA)**, **sabko (flood)** |
| Kab bhejta hai | **Periodically** (30 s) | **Change hone par** (+ periodic refresh) |
| Algorithm | Bellman-Ford | **Dijkstra** |
| Convergence | **Slow** | **Fast** |
| Loops / Count-to-infinity | **Haan** problem | Nahi (kam chance) |
| CPU/Memory | Kam | **Zyada** |
| Bandwidth use | Zyada (periodic full table) | Kam (par initial flooding zyada) |
| Scalability | **Chhote** networks | **Bade** networks |
| Example | RIP | OSPF, IS-IS |

---

## 7. BGP (Border Gateway Protocol)

### 7.1 Ye kya hai?
**BGP** Internet ka **exterior gateway protocol** hai, jo **alag-alag Autonomous Systems (ISPs, large organizations) ke beech** routing information exchange karta hai. Internet **BGP ki wajah se chalta hai.**

### 7.2 Key points
- **Path Vector protocol:** Har route ke saath **AS_PATH** (kin kin ASes se hokar gaya) bhi bheja jaata hai.
- **Loop prevention:** Agar router apna hi **ASN AS_PATH mein dekhe** to route reject.
- **TCP port 179** (reliable delivery, TCP use karta hai).
- **eBGP** (alag ASes ke beech, AD 20) aur **iBGP** (ek hi AS ke andar BGP routers ke beech, AD 200).
- **Policy-based:** Sirf shortest path nahi, **business agreements** (customer/peer/provider), cost, preference ke hisaab se best path chuna jaata hai (jaise **Local Preference, shortest AS_PATH** etc.).
- **Slow convergence**, par bahut **stable aur scalable** (hazaron networks).
- **Sensitive:** Galat BGP announcement (**BGP hijacking/route leak**) se poore Internet ke raaste galat ho sakte hain.

### 7.3 RIP vs OSPF vs BGP

| Point | RIP | OSPF | BGP |
|---|---|---|---|
| Type | Distance Vector | Link State | **Path Vector** |
| Scope | IGP | IGP | **EGP** (inter-AS) |
| Metric | Hop count (max 15) | Cost (bandwidth) | Path attributes / policy |
| Transport | **UDP 520** | **IP protocol 89** | **TCP 179** |
| Updates | Har 30 s (full table) | Event-driven (LSA) | Incremental (changes) |
| Convergence | Slow | **Fast** | Slow-ish |
| Scalability | Small | Medium-Large | **Internet scale** |
| AD | 120 | 110 | 20 (eBGP) / 200 (iBGP) |

---

## 8. IPv4 Packet Header

### 8.1 Header layout (32-bit rows)

```
 0        4        8                16      19                       31
+--------+--------+----------------+-------------------------------+
|Version |  IHL   | Type of Service|        Total Length           |
| (4)    | (4)    |      (8)       |            (16)               |
+--------+--------+----------------+--+--+--+----------------------+
|        Identification (16)        |R |DF|MF|  Fragment Offset (13)|
+-----------------+-----------------+--+--+--+----------------------+
|   TTL (8)      |   Protocol (8)   |      Header Checksum (16)     |
+-----------------+-----------------+-------------------------------+
|                     Source IP Address (32)                         |
+--------------------------------------------------------------------+
|                  Destination IP Address (32)                       |
+--------------------------------------------------------------------+
|              Options (0 - 40 bytes)   |   Padding                  |
+--------------------------------------------------------------------+
```
**Minimum header = 20 bytes, maximum = 60 bytes.**

### 8.2 Fields explained

| Field | Size | Kaam |
|---|---|---|
| **Version** | 4 bits | IP version = **4** |
| **IHL (Header Length)** | 4 bits | Header ki length **32-bit words** mein. Min **5** (= 20 bytes), max **15** (= 60 bytes). `Header bytes = IHL x 4` |
| **Type of Service (DSCP/ECN)** | 8 bits | QoS/priority |
| **Total Length** | 16 bits | **Header + data** ka size bytes mein. Max **65,535 bytes** |
| **Identification** | 16 bits | Ek datagram ke **saare fragments mein same** (reassembly ke liye) |
| **Flags** | 3 bits | Bit 0 reserved (0), **DF** (Don't Fragment), **MF** (More Fragments) |
| **Fragment Offset** | 13 bits | Fragment ka original datagram mein position, **8-byte units** mein |
| **TTL** | 8 bits | Har router pe -1; 0 pe drop (+ ICMP Time Exceeded) |
| **Protocol** | 8 bits | Upar ka protocol: **6 = TCP, 17 = UDP, 1 = ICMP, 89 = OSPF** |
| **Header Checksum** | 16 bits | **Sirf header** ka checksum, **har router pe dobara** calculate (kyunki TTL change hota hai) |
| **Source IP / Destination IP** | 32 bits each | Sender aur receiver ka IP |
| **Options** | 0-40 bytes | Rarely use (record route, timestamp) |

- **Data ka max size** = 65,535 - 20 = **65,515 bytes** (minimum header ke saath).

---

## 9. Fragmentation

### 9.1 Ye kya hai? Kyun?
Alag-alag links ka **MTU (Maximum Transmission Unit)** alag hota hai (**Ethernet = 1500 bytes**). Agar IP datagram **MTU se bada** ho aur raaste mein chhote MTU wala link aaye, to router datagram ko **chhote fragments** mein todta hai.

### 9.2 Rules (YAAD RAKHO)
1. **DF = 1** aur datagram bada hai -> router **drop** karta hai + **ICMP "Fragmentation needed" (type 3, code 4)** bhejta hai.
2. **DF = 0** -> fragment kar sakta hai.
3. **Har fragment ka apna IP header** (20 bytes) hota hai. **Same Identification.**
4. **Har fragment (aakhri ko chhodkar) ka data size 8 ka multiple** hona chahiye (kyunki offset 8-byte units mein hota hai).
5. **Max data per fragment** = `floor((MTU - header) / 8) x 8`.
6. **Fragment Offset** = `(is fragment ke data ka starting byte position) / 8`.
7. **MF = 1** sab fragments mein **sirf aakhri ko chhodkar**; **aakhri fragment mein MF = 0.**
8. **Total Length (fragment)** = data + 20 (header).
9. **Reassembly sirf destination host par** hota hai (beech ke routers nahi jodte). Kabhi **refragmentation** bhi ho sakti hai (chhote MTU wale link par).
10. Agar kisi ek fragment ka loss ho jaaye to **poora datagram bekaar** (retransmit pe).

### 9.3 Fragmentation ke nuksan
Router par overhead, fragment loss = poora datagram lost, security issues (fragmentation attacks). Isliye **Path MTU Discovery** (DF = 1 + ICMP) use hoti hai.

---

## 10. Network Layer Congestion Control (brief)

### 10.1 Ye kya hai?
**Congestion** = network mein **zyada packets** aa gaye jitne handle ho sakein -> router queues bharti hain -> **delay badhta hai, packets drop**, throughput gir jaata hai.

### 10.2 Approaches

| Type | Idea | Example |
|---|---|---|
| **Open-loop (prevention)** | Congestion hone se **pehle roko** | Traffic shaping/policing, admission control, good routing |
| **Closed-loop (feedback)** | Congestion **detect** karke source ko batao | Choke packet, backpressure, **ECN**, TCP ka congestion control (Part 7) |
| **Load shedding** | Buffer bharne par packets **drop** | RED (Random Early Detection) |

### 10.3 Traffic shaping: Leaky Bucket vs Token Bucket

| Point | Leaky Bucket | Token Bucket |
|---|---|---|
| Output | **Constant rate** (burst ko smooth) | **Burst allow** (jitne tokens, utna) |
| Bursty input | Buffer/discard | Tokens jama hon to turant bhej do |
| Analogy | **Chhed wali balti** (pani constant tapakta hai) | **Token jama kar ke** kharch karna |
| Use | Strict rate limit | Flexible, bursts allowed |

> TCP congestion control (slow start, congestion avoidance) **Transport layer** ka hissa hai, Part 7 mein detail se.

---

## 11. Router vs Layer-3 Switch

### 11.1 Layer-3 Switch kya hai?
**Layer 3 switch** ek switch hai jo **hardware (ASIC)** mein **IP routing** bhi kar sakta hai. LAN ke andar **VLANs ke beech routing** ke liye bahut use hota hai (inter-VLAN routing).

### 11.2 Comparison

| Point | Router | Layer-3 Switch |
|---|---|---|
| Routing | **Haan** (software/hardware) | **Haan** (hardware, fast) |
| Switching (L2) | Limited | **Haan, bahut ports** |
| Ports | Kam | **Zyada (24/48)** |
| Speed | Thoda slow (zyada processing) | **Bahut tez (ASIC wire-speed)** |
| WAN interfaces / protocols | **Haan** (serial, ISP links, BGP, NAT, VPN) | Zyadatar **nahi** (LAN-focused) |
| Features | NAT, VPN, firewall, WAN, QoS, full routing protocols | Inter-VLAN routing, basic routing |
| Use | **Networks ko jodna, Internet/WAN** | **Campus/data center ke andar** |
| Cost | Per-port zyada | Per-port kam |

---

## 12. Commands aur Code

### 12.1 Routing table dekhna
```
Windows:  route print      (ya  netstat -r)
Linux  :  ip route         (ya  route -n , netstat -rn)
```
**Sample `ip route` output:**
```
default via 192.168.1.1 dev wlan0 proto dhcp metric 600
192.168.1.0/24 dev wlan0 proto kernel scope link src 192.168.1.25
```
- `default via 192.168.1.1`: **default route**, gateway `192.168.1.1`.
- `192.168.1.0/24 dev wlan0 ... scope link`: **directly connected** network, `wlan0` se.
- `metric 600`: route ka metric.

**Static route (Linux / Cisco style):**
```
Linux : sudo ip route add 10.0.0.0/24 via 192.168.1.2
Cisco : ip route 10.0.0.0 255.255.255.0 192.168.1.2
```

### 12.2 Dijkstra Python mein (Section 6.3.1 ka verify)
```python
import heapq

graph = {
    'A': {'B': 2, 'C': 4},
    'B': {'A': 2, 'C': 1, 'D': 7},
    'C': {'A': 4, 'B': 1, 'E': 3},
    'D': {'B': 7, 'E': 2, 'F': 1},
    'E': {'C': 3, 'D': 2, 'F': 5},
    'F': {'D': 1, 'E': 5},
}

def dijkstra(src):
    dist = {n: float('inf') for n in graph}
    prev = {}
    dist[src] = 0
    pq = [(0, src)]                      # (distance, node) min-heap
    while pq:
        d, u = heapq.heappop(pq)
        if d > dist[u]:                  # purani (stale) entry skip
            continue
        for v, w in graph[u].items():
            if d + w < dist[v]:          # relax
                dist[v] = d + w
                prev[v] = u
                heapq.heappush(pq, (dist[v], v))
    return dist, prev

dist, prev = dijkstra('A')
print(dist)   # {'A': 0, 'B': 2, 'C': 3, 'D': 8, 'E': 6, 'F': 9}
```

---

## 13. Numericals (Solved)

### Numerical 1: Longest prefix match
**Q.** Routing table: `10.0.0.0/8 -> R1`, `10.1.0.0/16 -> R2`, `10.1.2.0/24 -> R3`, `0.0.0.0/0 -> R4`. Packet destination `10.1.2.55`, `10.1.9.9`, `10.9.9.9`, `11.1.1.1` ke liye next hop?

**Solution:**
- `10.1.2.55`: matches /8, /16, /24, default -> **longest /24 -> R3**
- `10.1.9.9`: matches /8, /16, default (/24 nahi: 10.1.9 != 10.1.2) -> **/16 -> R2**
- `10.9.9.9`: matches /8, default -> **/8 -> R1**
- `11.1.1.1`: sirf default -> **R4**

### Numerical 2: Fragmentation (basic)
**Q.** Total length **4000 bytes** ka datagram (header 20), MTU **1500.** Fragments ki sankhya aur har ek ki details?

**Solution:**
- Data = 4000 - 20 = **3980 bytes**
- Max data per fragment = 1500 - 20 = 1480 (1480/8 = 185 ✓, 8 ka multiple)
- Fragments: 1480, 1480, baaki = 3980 - 2960 = **1020** -> **3 fragments**

| Fragment | Data | Total Length | Offset (bytes/8) | MF |
|---|---|---|---|---|
| F1 | 1480 | 1500 | 0 | 1 |
| F2 | 1480 | 1500 | 1480/8 = **185** | 1 |
| F3 | 1020 | 1040 | 2960/8 = **370** | **0** |

### Numerical 3: 4 fragments
**Q.** Total length **5000 bytes**, MTU **1500**, header 20. Fragments aur offsets?

**Solution:**
- Data = 4980. Per fragment max 1480. 4980 = 3 x 1480 (= 4440) + **540**.
- **4 fragments:** data 1480, 1480, 1480, 540.
- Offsets: **0, 185, 370, 555** (4440/8 = 555 ✓).
- Total lengths: 1500, 1500, 1500, **560.** MF = 1, 1, 1, **0.**

### Numerical 4: "8 ka multiple" wala trap (MTU 576)
**Q.** Datagram total length **1400** (header 20), MTU **576.** Fragmentation?

**Solution:**
- Data = 1380. MTU - header = 556. **556 / 8 = 69.5** -> **69 x 8 = 552** (max data, 8 ka multiple).
- Fragments: 552, 552, baaki = 1380 - 1104 = **276** -> **3 fragments.**
- Offsets: 0, **69** (552/8), **138** (1104/8).
- Total lengths: 572, 572, **296.** MF = 1, 1, **0.**

### Numerical 5: Refragmentation
**Q.** Fragment: **total length 1500, data 1480, offset 185, MF = 1.** Ab ek link jiska **MTU = 576**. Is fragment ko aur todna hai.

**Solution:**
- Max data per fragment = 552 (upar jaise). Data 1480 = 552 + 552 + **376.** -> **3 sub-fragments.**
- Starting offset 185 se: **185**, 185 + 69 = **254**, 254 + 69 = **323.**
- Total lengths: 572, 572, **396** (376 + 20).
- **MF = 1 teeno mein** (kyunki original fragment mein MF = 1 tha, yaani aur data aage aana baaki hai, isliye last sub-fragment mein bhi **MF = 1**).

### Numerical 6: Last fragment se original size
**Q.** Ek datagram ka aakhri fragment: **offset 370, data 1020 bytes, MF = 0.** Original datagram ka total length (header 20)?

**Solution:**
- Original data = offset x 8 + last data = 370 x 8 + 1020 = 2960 + 1020 = **3980**
- Total length = 3980 + 20 = **4000 bytes.**

### Numerical 7: Next offset
**Q.** Ek fragment: offset **100**, data **800 bytes**, MF = 1. Agle fragment ka offset?

**Solution:**
- Is fragment ka starting byte = 100 x 8 = 800. Ye 800 bytes ka data -> agla fragment 800 + 800 = **1600** byte se shuru.
- Next offset = 1600 / 8 = **200.**

### Numerical 8: Header length (IHL) aur TTL
**Q.** (a) IHL = 7 to header kitne bytes? (b) Packet ka TTL 64 hai, 10 routers paar karta hai. Receiver ko TTL?

**Solution:**
- (a) Header = 7 x 4 = **28 bytes** (20 + 8 bytes options).
- (b) TTL = 64 - 10 = **54.**

### Numerical 9: OSPF cost
**Q.** Reference bandwidth 100 Mbps. Path mein links: 10 Mbps, 100 Mbps, 10 Mbps. Total OSPF cost? Aur 1 Gbps link ka cost?

**Solution:**
- Cost = 10^8 / bandwidth(bps): 10 Mbps = 10^8 / 10^7 = **10**, 100 Mbps = **1**.
- Path cost = 10 + 1 + 10 = **21**.
- 1 Gbps: 10^8 / 10^9 = 0.1 -> minimum cost **1** (isliye 100 Mbps aur 1 Gbps dono ka cost 1, aur reference bandwidth badhane ki zaroorat).

### Numerical 10: Count-to-infinity steps
**Q.** RIP mein B ka C tak cost jab link toota, B ne 3 (A ke through) kar liya. Har update mein cost 1 badhta hai (alternately A, B). Kitne updates mein ek router ka cost 16 (infinity) pahunchega?

**Solution:**
- Costs ka sequence: B=3, A=4, B=5, A=6, ..., har update mein **+1** (A aur B baari-baari).
- 3 se 16 tak pahunchne mein **13 updates** (3 -> 4 -> ... -> 16).
- Matlab slow convergence, isliye **RIP infinity = 16** rakha gaya.

### Practice Problems (answers neeche)

1. Routing table: `172.16.0.0/16 -> X`, `172.16.5.0/24 -> Y`, `0.0.0.0/0 -> Z`. Packet `172.16.5.10`, `172.16.9.1`, `8.8.8.8` kahan jaayenge?
2. Total length 3000 bytes (header 20), MTU 1000. Fragments, offsets, MF?
3. Dijkstra: edges **P-Q = 3, P-R = 1, R-Q = 1, Q-S = 4, R-S = 6, S-T = 2.** Source P. Sab shortest distances aur path to T?
4. DV: Router A ke neighbors **B (cost 1), C (cost 4)**. B ka vector: X = 5, Y = 2. C ka vector: X = 1, Y = 7. A ki nayi entries?
5. Last fragment: offset **185, data 600, MF = 0.** Original datagram ka total length (header 20)?
6. Ek fragment: offset **150, data 400, MF = 1.** Agla offset?
7. RIP mein kitne hops tak reach, aur 16 ka matlab?
8. OSPF cost (ref 100 Mbps): 10 Mbps aur 1 Gbps ka?
9. TTL 64 hai aur packet 12 routers paar karta hai. Final TTL?
10. Kaun sa routing protocol UDP 520, kaun sa TCP 179, kaun sa IP protocol 89 use karta hai?

**Answers:**
1. `172.16.5.10` -> **Y** (/24 longest); `172.16.9.1` -> **X** (/16); `8.8.8.8` -> **Z** (default)
2. Data 2980. Max data per fragment: 980 -> floor(980/8) = 122 -> 122 x 8 = **976**. Fragments: 976, 976, 976, **52** (976 x 3 = 2928; 2980 - 2928 = 52) -> **4 fragments.** Offsets: 0, 122, 244, **366**. Total lengths: 996, 996, 996, **72**. MF: 1, 1, 1, **0**.
3. R = **1** (P-R), Q = min(3, 1+1) = **2** (via R), S = min(Q: 2+4 = 6, R: 1+6 = 7) = **6** (via Q), T = 6 + 2 = **8**. Path to T: **P -> R -> Q -> S -> T** (cost 8).
4. X = min(1 + 5 = 6, 4 + 1 = **5**) = **5 via C**; Y = min(1 + 2 = **3**, 4 + 7 = 11) = **3 via B**
5. Original data = 185 x 8 + 600 = 1480 + 600 = **2080**; total length = **2100** bytes.
6. Starting byte 150 x 8 = 1200; next = 1200 + 400 = 1600 -> **200**.
7. **15 hops** tak; **16 = unreachable (infinity).**
8. 10 Mbps -> **10**; 1 Gbps -> **1** (0.1 rounds to minimum 1).
9. 64 - 12 = **52**.
10. **RIP: UDP 520**, **BGP: TCP 179**, **OSPF: IP protocol 89** (na TCP, na UDP).

---

## 14. Common Mistakes & Confusions

1. **Routing aur forwarding same samajhna.** Routing = table banana (control plane), forwarding = packet bhejna (data plane).
2. **Longest prefix match mein "sabse chhota prefix" ya "pehla match" lena.** **Sabse lamba (specific) prefix.**
3. **OSPF TCP/UDP use karta hai** bolna. Seedha **IP (protocol 89).**
4. **RIP ka max hop 16** bolna. Max reachable **15**, 16 = infinity.
5. **Split horizon se count-to-infinity poora solve** maan lena. Sirf chhote loops; poori solution ke liye aur techniques chahiye.
6. **Fragment offset bytes mein likhna.** **8-byte units** mein.
7. **Fragment data ko 8 ke multiple na banana** (jaise 556 ya 1480 se bhi chhota MTU case mein).
8. **MF = 0 sirf original datagram ke last mein** sochna. Refragmentation mein original MF = 1 wale fragment ke sab sub-fragments mein **MF = 1.**
9. **Total length mein header bhoolna.** Fragment ki total length = data + **20**.
10. **Intermediate router fragments ko reassemble karta hai** sochna. **Sirf destination host.**
11. **Header checksum data ko cover karta hai** sochna. Sirf **header.**
12. **BGP IGP hai** bolna. **EGP** (inter-AS), path vector, TCP 179.
13. **Metric aur AD ko same samajhna.** Metric = ek protocol ke andar; AD = protocols ke beech trust.
14. **Dijkstra mein visited node ko dobara relax karna / negative weights.** Dijkstra **negative edge weights** ke saath kaam nahi karta.

---

## 15. Interview Corner

### Frequently Asked Questions

| # | Question | Kitna frequently? |
|---|---|---|
| 1 | Routing vs forwarding | **Very frequent** |
| 2 | Static vs dynamic routing | **Very frequent** |
| 3 | Distance vector vs link state | **Very frequent** |
| 4 | RIP kya hai? Limitations? | **Very frequent** |
| 5 | OSPF kya hai? | **Very frequent** |
| 6 | Count-to-infinity aur split horizon | Frequent |
| 7 | BGP aur Autonomous System | Frequent |
| 8 | IPv4 header ke fields | Frequent |
| 9 | Fragmentation, MTU, kaun reassemble karta hai | Frequent |
| 10 | Longest prefix match | Frequent |
| 11 | Router vs L3 switch vs switch | Frequent |
| 12 | TTL ka kaam | Frequent |
| 13 | Default route / default gateway | Sometimes |
| 14 | IGP vs EGP | Sometimes |
| 15 | Administrative distance vs metric | Sometimes |

### Model Answers

**Q1. Routing vs forwarding?**
"Routing wo process hai jisme router routing protocols se best paths nikaal kar routing table banata hai. Forwarding wo process hai jisme router har incoming packet ke liye table dekh kar next hop chuna aur packet ko outgoing interface se bhejta hai. Routing control plane hai aur kabhi-kabhi hoti hai, forwarding data plane hai aur har packet par hoti hai."

**Q2. Static vs dynamic routing?**
"Static routing mein admin manually routes daalta hai; isme overhead kam aur security zyada hoti hai par link fail hone par apne aap adjust nahi hota, isliye chhote networks ke liye theek hai. Dynamic routing mein routers protocols jaise RIP, OSPF, BGP se khud routes seekhte hain aur failure par naya path dhundh lete hain, isliye bade networks mein use hota hai."

**Q3. Distance vector vs link state?**
"Distance vector mein router apne neighbors ko apni poori routing table periodically bhejta hai aur sirf neighbors ki jaankari par depend karta hai, jaise RIP. Ye Bellman-Ford use karta hai aur slow converge karta hai, count-to-infinity problem hota hai. Link state mein har router apne links ki jaankari poore network mein flood karta hai, sabke paas poora map hota hai aur har router Dijkstra se shortest path khud nikalta hai, jaise OSPF. Ye tez converge karta hai par CPU aur memory zyada leta hai."

**Q4. RIP?**
"RIP ek distance vector IGP hai jisme metric hop count hota hai, maximum 15 hops, aur 16 ka matlab unreachable. Ye har 30 second mein poori table UDP port 520 par bhejta hai. Simple hai par slow convergence, count-to-infinity aur 15-hop limit ki wajah se chhote networks ke liye hi theek hai."

**Q5. OSPF?**
"OSPF ek link state IGP hai jo Dijkstra algorithm use karta hai. Metric cost hota hai jo bandwidth par based hai. Ye seedha IP ke upar protocol number 89 se chalta hai, areas mein baantkar scale karta hai, Area 0 backbone hota hai, aur tez converge karta hai."

**Q6. Count-to-infinity aur split horizon?**
"Distance vector mein jab ek link fail hota hai to routers ek dusre se galat route seekhte rehte hain aur cost dheere-dheere badhta jaata hai, isko count-to-infinity kehte hain. Solutions: infinity ko 16 define karna, split horizon, jisme router jis neighbor se route seekhta hai usi ko wo route wapas advertise nahi karta, poison reverse jisme wapas infinity metric ke saath advertise karta hai, triggered updates aur hold-down timers."

**Q7. BGP aur AS?**
"Autonomous System ek single administrative control ke andar networks ka group hai, jise ASN milta hai. BGP exterior gateway protocol hai jo alag ASes ke beech routing exchange karta hai. Ye path vector protocol hai jo AS_PATH se loops rokta hai, TCP port 179 use karta hai, aur policy-based decisions leta hai, sirf shortest path nahi. Poora Internet BGP par chalta hai."

**Q8. IPv4 header fields?**
"Minimum 20 bytes ka header hai: Version, IHL, Type of Service, Total Length, Identification, Flags (DF, MF), Fragment Offset, TTL, Protocol, Header Checksum, Source IP, Destination IP, aur optional Options. IHL 32-bit words mein hota hai, fragment offset 8-byte units mein, aur header checksum har router par dobara calculate hota hai kyunki TTL badalta hai."

**Q9. Fragmentation?**
"Agar datagram link ke MTU se bada ho aur DF bit 0 ho, to router use fragments mein todta hai. Har fragment ka apna IP header hota hai, same Identification, offset 8-byte units mein, aur MF sab fragments mein 1 sirf aakhri mein 0. Reassembly sirf destination host par hoti hai. Agar DF 1 ho to packet drop hota hai aur ICMP Fragmentation Needed bheja jaata hai."

**Q10. Longest prefix match?**
"Jab routing table mein ek se zyada entries destination se match karein, to router sabse lambe prefix wali yaani sabse specific entry chunta hai. Jaise 192.168.1.200 ke liye /25 entry /24 aur /16 se pehle chuni jaayegi."

**Q11. Router vs L3 switch vs switch?**
"Switch Layer 2 par MAC se frames forward karta hai. Router Layer 3 par IP se alag networks ko jodta hai aur WAN, NAT, VPN jaise features deta hai. Layer-3 switch hardware mein routing bhi kar sakta hai, bahut tez hota hai, aur LAN ke andar VLANs ke beech routing ke liye use hota hai."

**Q12. TTL?**
"TTL har router par ek kam hota hai; zero hone par packet drop hota hai aur ICMP Time Exceeded bheja jaata hai. Isse routing loops mein packets hamesha ghoomte nahi rehte."

**Q13. Default route?**
"0.0.0.0/0 wo route hai jo tab use hota hai jab destination ke liye koi specific entry match na ho. Ghar ke router mein ye ISP ki taraf point karta hai."

**Q14. IGP vs EGP?**
"IGP ek Autonomous System ke andar routing karta hai aur best path pe focus karta hai, jaise RIP aur OSPF. EGP alag ASes ke beech routing karta hai aur policy aur reachability pe focus karta hai, jaise BGP."

**Q15. AD vs metric?**
"Metric ek hi routing protocol ke andar alag paths mein se best chunne ke kaam aata hai. Administrative distance alag sources, jaise static, OSPF aur RIP, ke beech trust decide karta hai; jiska AD kam ho wo preferred hota hai."

### Cross-question Traps

1. **"Beech ka router fragments ko jodta hai na?"** Trap. **Sahi:** Nahi, reassembly sirf destination host par hota hai.
2. **"OSPF TCP ya UDP?"** Trap. **Sahi:** Dono nahi, seedha IP (protocol 89).
3. **"Dijkstra negative weights ke saath chalta hai?"** **Sahi:** Nahi. Negative weights ke liye Bellman-Ford (jo distance vector ki base hai).
4. **"Kya OSPF mein loops nahi hote?"** **Sahi:** Har router ke paas same map hota hai isliye loops bahut kam hote hain, par transient inconsistencies mein ho sakte hain.
5. **"Hop count se best path hamesha milta hai?"** **Sahi:** Nahi, RIP link speed ignore karta hai; ek 1 Gbps ke 3 hops ek 56k link ke 1 hop se behtar ho sakte hain.

---

## 16. MCQ Practice

**Q1.** RIP ka maximum hop count (reachable)?
(a) 10 (b) 15 (c) 16 (d) 255
**Ans: (b).** 16 = unreachable.

**Q2.** OSPF kaun sa algorithm use karta hai?
(a) Bellman-Ford (b) Dijkstra (c) Prim (d) Kruskal
**Ans: (b).**

**Q3.** BGP kaun sa transport protocol/port use karta hai?
(a) UDP 520 (b) TCP 179 (c) UDP 179 (d) IP 89
**Ans: (b).**

**Q4.** Longest prefix match mein kaunsi entry chuni jaati hai?
(a) Sabse chhota prefix (b) Sabse lamba prefix (c) Pehli entry (d) Random
**Ans: (b).**

**Q5.** IPv4 header ka minimum size?
(a) 16 bytes (b) 20 bytes (c) 24 bytes (d) 60 bytes
**Ans: (b).**

**Q6.** IHL = 5 ka matlab header kitne bytes ka?
(a) 5 (b) 10 (c) 20 (d) 40
**Ans: (c).** 5 x 4.

**Q7.** Fragment offset kis unit mein hota hai?
(a) Bits (b) Bytes (c) 8 bytes (d) 4 bytes
**Ans: (c).**

**Q8.** Fragmentation ke baad reassembly kahan hoti hai?
(a) Har router (b) Next router (c) Destination host (d) Source host
**Ans: (c).**

**Q9.** Count-to-infinity kis protocol type mein hota hai?
(a) Link State (b) Distance Vector (c) Path Vector (d) Static
**Ans: (b).**

**Q10.** Split horizon kya karta hai?
(a) Route ko jis neighbor se mila usi ko wapas advertise nahi karta (b) Packets drop karta hai (c) TTL badhata hai (d) Routes delete karta hai
**Ans: (a).**

**Q11.** Datagram total length 4000 (header 20), MTU 1500. Fragments?
(a) 2 (b) 3 (c) 4 (d) 5
**Ans: (b).** Data 3980: 1480 + 1480 + 1020.

**Q12.** Aakhri fragment mein MF flag?
(a) 1 (b) 0 (c) DF (d) Reserved
**Ans: (b).**

**Q13.** Kaun sa protocol Exterior Gateway Protocol hai?
(a) RIP (b) OSPF (c) BGP (d) EIGRP
**Ans: (c).**

**Q14.** IP header mein Protocol field ka value TCP ke liye?
(a) 1 (b) 6 (c) 17 (d) 89
**Ans: (b).** 6 = TCP, 17 = UDP, 1 = ICMP.

**Q15.** Default route kaisa likhte hain?
(a) 255.255.255.255/32 (b) 0.0.0.0/0 (c) 127.0.0.0/8 (d) 224.0.0.0/4
**Ans: (b).**

**Q16.** OSPF ka AD (Cisco default)?
(a) 90 (b) 110 (c) 120 (d) 200
**Ans: (b).**

**Q17.** Dijkstra negative edge weights ke saath?
(a) Sahi chalta hai (b) Sahi nahi chalta (c) Sirf directed graphs mein chalta hai (d) Sirf trees mein
**Ans: (b).**

**Q18.** Kaun si technique routers ko "poora network map" deti hai?
(a) Distance vector (b) Link state (c) Static (d) Hot potato
**Ans: (b).**

---

## 17. Quick Revision Cheat-Sheet

- **Routing** = table banana (control plane). **Forwarding** = packet bhejna (data plane). **Longest prefix match** (sabse specific). **Default route = 0.0.0.0/0.** **Metric** (andar), **AD** (protocols ke beech: static 1, eBGP 20, OSPF 110, RIP 120).
- **Distance Vector (Bellman-Ford, RIP):** neighbors ko poori table, hop count, **max 15 (16 = inf)**, 30 s, **UDP 520**. **Count-to-infinity** -> **split horizon, poison reverse, triggered updates, hold-down, infinity = 16.**
- **Link State (Dijkstra, OSPF):** poora map, LSA flood, fast convergence. **OSPF: IP protocol 89**, cost = 10^8/bw, areas (Area 0), DR/BDR, `224.0.0.5/6`. **BGP: path vector, EGP, TCP 179, AS_PATH, policy-based.**
- **IPv4 header:** 20-60 bytes; IHL x 4; Total Length (header + data); ID, DF/MF, Offset (**8-byte units**); TTL; Protocol (6 TCP, 17 UDP, 1 ICMP, 89 OSPF); **checksum sirf header, har hop pe re-calc.**
- **Fragmentation:** data per fragment = `floor((MTU - 20)/8) x 8`; offset = start byte / 8; **MF = 1 except last**; total length = data + 20; **reassembly sirf destination**; refragmentation mein original MF = 1 sab sub-fragments mein 1.
- **Congestion (network layer):** open-loop (shaping, admission) vs closed-loop (feedback); **Leaky bucket = constant rate**, **Token bucket = burst allow.**
- **L3 switch** = hardware routing, LAN/VLAN; **Router** = WAN, NAT, VPN, BGP.

---

> **Part 6 complete.** Network Layer ka poora hissa ho gaya. Next: **Part 7A: Transport Layer I** (ports, sockets, multiplexing, UDP, TCP header, 3-way handshake, 4-way termination, sequence/ack numbers, flow control). Bolo **"next"**.
