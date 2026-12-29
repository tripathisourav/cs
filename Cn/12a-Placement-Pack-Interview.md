# Part 12A: Placement Preparation Pack I (Interview Q&A, Scenarios, Confused Concepts)

> Computer Networks for Placements | Hinglish notes | Part 12A of 18
> Is part mein: **Top 50 most-asked CN interview questions** (rapid-fire, bolne layak short answers), **7 classic scenario questions** (fully answered), aur **commonly confused concepts** ki comparison tables.
> **Kaise use karein:** Pehle Q&A ko **zubaani bolke** practice karo (har answer 20-40 second). Detail chahiye to jis topic ka part hai wahan wapas jao (har question ke aage part ka reference diya hai).
> **Legend:** ★ = **very frequently asked** (pehle ye yaad karo).

---

## 1. Top 50 Interview Questions (Rapid-Fire)

### A. Basics aur Models (Part 1-2)

**1. ★ Computer network kya hai?** *(P1)*
Do ya zyada devices ka group jo wired ya wireless medium se jude hain taaki data aur resources (files, printer, internet) share kar sakein.

**2. ★ LAN, MAN, WAN mein difference?** *(P1)*
LAN ek building/campus (high speed, private). MAN ek city. WAN country/world ko cover karta hai, jaise Internet. Area badhne par cost aur latency badhti hai, speed aam taur par kam hoti hai.

**3. ★ OSI model ke 7 layers aur PDU?** *(P2)*
Physical (bit), Data Link (frame), Network (packet), Transport (segment/datagram), Session, Presentation, Application (data). Mnemonic: *Please Do Not Throw Sausage Pizza Away.*

**4. ★ OSI vs TCP/IP?** *(P2)*
OSI 7 layers ka theoretical reference model hai; TCP/IP 4 layers ka practical model hai jis par Internet chalta hai. TCP/IP mein Session, Presentation, Application mein merge hain aur Physical+Data Link ek (Network Access).

**5. ★ Encapsulation kya hai?** *(P2)*
Sender par har layer upar wali layer ke PDU ko payload bana ke apna header (Data Link trailer bhi) jodti hai: data -> segment -> packet -> frame -> bits. Receiver par ulta (de-encapsulation).

**6. ★ Hub, switch aur router mein difference?** *(P1, 4B)*
Hub L1, sab ports par broadcast. Switch L2, MAC table se sirf sahi port par. Router L3, IP se alag networks ko jodta hai. Switch har port alag collision domain; router har interface alag broadcast domain.

**7. ★ Bandwidth, throughput, latency?** *(P1, 3)*
Bandwidth = link ki max capacity; throughput = actual mili speed; latency = packet ko source se destination pahunchne ka time (transmission + propagation + queuing + processing).

**8. Star topology ke pros aur cons?** *(P1)*
Pros: ek node fail ho to baaki chalte hain, add/debug aasan. Cons: central switch single point of failure, cable zyada.

### B. Data Link Layer (Part 3-4)

**9. ★ MAC address vs IP address?** *(P4B)*
MAC 48-bit physical/hardware address, local network (hop-to-hop) mein. IP logical address, end-to-end routing ke liye. MAC fixed, IP network ke saath badalta hai.

**10. ★ ARP kya hai?** *(P4B)*
IP se MAC resolve karta hai. Host ARP request broadcast karta hai, owner unicast reply deta hai; mapping ARP cache mein save hoti hai. Dusre network ke liye gateway ka MAC resolve hota hai.

**11. ★ Error detection techniques (parity, checksum, CRC)?** *(P4A)*
Parity ek bit se odd errors pakadta hai. Checksum (IP/TCP/UDP) words ka one's complement sum hai. CRC polynomial division se bits jodta hai, burst errors bhi pakadta hai aur Ethernet mein CRC-32 hota hai.

**12. ★ Stop-and-Wait vs Go-Back-N vs Selective Repeat?** *(P4B)*
Stop-and-Wait window 1, efficiency 1/(1+2a). GBN mein sender window N, receiver 1, lost frame ke baad sab dobara. SR mein dono N, sirf lost frame dobara, receiver buffer karta hai. Max window GBN 2^k - 1, SR 2^(k-1).

**13. ★ CSMA/CD vs CSMA/CA?** *(P4B)*
CSMA/CD wired Ethernet mein collision detect karke jam signal aur backoff. CSMA/CA wireless mein collision avoid karta hai (random backoff, ACK, RTS/CTS) kyunki wahan detect karna mushkil hai.

**14. VLAN kya hai?** *(P4B)*
Ek physical network ko logically alag broadcast domains mein baantna (802.1Q tag, 4094 usable VLANs). Broadcast kam, security behtar. VLANs ke beech baat ke liye router ya L3 switch.

### C. IP Addressing (Part 5)

**15. ★ IPv4 address classes?** *(P5A)*
A: 1-126 (/8), B: 128-191 (/16), C: 192-223 (/24), D: 224-239 multicast, E: 240-255 reserved. 127.x loopback.

**16. ★ Subnetting kya hai, kyun?** *(P5A)*
Bade network ko host bits borrow karke chhote subnets mein todna. IP waste kam, broadcast domain chhota, security aur management behtar.

**17. ★ Network ID kaise nikalte hain? Hosts per subnet?** *(P5A)*
IP aur subnet mask ka bitwise AND. Usable hosts = 2^h - 2 (network aur broadcast hata ke), subnets = 2^s.

**18. ★ Private vs public IP?** *(P5A)*
Private (10/8, 172.16/12, 192.168/16) sirf LAN mein, Internet par route nahi, NAT chahiye. Public globally unique aur Internet par routable.

**19. CIDR aur VLSM?** *(P5A)*
CIDR classless addressing hai (IP/prefix), aggregation deta hai. VLSM mein ek network ko alag-alag size ke subnets mein baantte hain, bade requirement se pehle.

**20. ★ IPv4 vs IPv6?** *(P5B)*
IPv4 32-bit, IPv6 128-bit. IPv6 mein fixed 40-byte header, no header checksum, no broadcast, ARP ki jagah NDP, SLAAC autoconfiguration, NAT ki zaroorat nahi.

**21. ★ NAT aur PAT?** *(P5B)*
NAT private IPs ko public IP mein translate karta hai. PAT mein kai private hosts ek public IP share karte hain aur router alag source port numbers se alag karta hai (translation table).

**22. ★ DHCP DORA?** *(P5B)*
Discover (client broadcast), Offer (server IP offer karta hai), Request (client offer accept, broadcast), Acknowledge (server lease confirm). UDP 67/68. Fail hone par APIPA 169.254.x.x.

**23. ★ Ping aur traceroute kaise kaam karte hain?** *(P5B, 11)*
Ping ICMP Echo Request/Reply se RTT aur loss naapta hai. Traceroute TTL 1, 2, 3... bhejta hai; har router TTL 0 par ICMP Time Exceeded bhejta hai, isse har hop ka IP milta hai.

**24. Loopback aur APIPA?** *(P5A)*
Loopback 127.0.0.1 (poora 127.0.0.0/8) khud ko test karne ke liye. APIPA 169.254.0.0/16, DHCP na milne par automatic link-local IP.

### D. Routing (Part 6)

**25. ★ Routing vs forwarding?** *(P6)*
Routing = routing table banana (best path nikalna, control plane). Forwarding = har packet ko table dekh ke next hop par bhejna (data plane).

**26. ★ Distance vector vs link state (RIP vs OSPF)?** *(P6)*
DV (RIP, Bellman-Ford) neighbors ko poori table bhejta hai, slow convergence, hop count max 15. LS (OSPF, Dijkstra) poora network map flood karta hai, fast convergence, cost bandwidth se, bade networks ke liye.

**27. Count-to-infinity aur solutions?** *(P6)*
DV mein link fail hone par routers ek-doosre par bharosa karke cost badhate rehte hain. Solutions: infinity = 16, split horizon, poison reverse, triggered updates, hold-down.

**28. BGP aur AS?** *(P6)*
AS ek single administration ke networks ka group hai (ASN). BGP path vector EGP hai jo ASes ke beech routing karta hai, TCP 179, AS_PATH se loops rokta hai, policy-based.

**29. ★ MTU, fragmentation aur TTL?** *(P6)*
MTU link ka max IP packet size (Ethernet 1500). Bada packet fragments mein tootta hai (offset 8-byte units, MF flag), reassembly sirf destination par. TTL har router par -1, 0 par drop + ICMP Time Exceeded (loops se bachaata hai).

### E. Transport Layer (Part 7)

**30. ★ TCP vs UDP?** *(P7A)*
TCP connection-oriented, reliable, ordered, flow aur congestion control, 20-60 byte header. UDP connectionless, unreliable, fast, 8-byte header, multicast/broadcast support. Web/email/file TCP se; DNS, VoIP, streaming, gaming UDP se.

**31. ★ TCP 3-way handshake?** *(P7A)*
SYN (seq=x) -> SYN-ACK (seq=y, ack=x+1) -> ACK (ack=y+1). Isse dono taraf ke sequence numbers sync hote hain aur dono ki send/receive capability confirm hoti hai.

**32. ★ 4-way termination aur TIME_WAIT?** *(P7A)*
Har direction alag band hota hai: FIN, ACK, FIN, ACK. Pehle close karne wala 2 MSL TIME_WAIT mein rehta hai taaki aakhri ACK lost ho to FIN dobara handle ho aur purane segments mar jaayein.

**33. ★ Port vs socket?** *(P7A)*
Port 16-bit number jo process pehchanta hai. Socket = IP + port. TCP connection 4-tuple (src IP, src port, dst IP, dst port) se uniquely pehchana jaata hai.

**34. ★ Flow control vs congestion control?** *(P7A-B)*
Flow control receiver ko overflow se bachata hai (rwnd). Congestion control network ko overload se bachata hai (cwnd). Sender window = min(cwnd, rwnd).

**35. ★ TCP congestion control?** *(P7B)*
Slow start (cwnd har RTT double, ssthresh tak), phir congestion avoidance (+1 MSS per RTT). Timeout par ssthresh = cwnd/2 aur cwnd = 1. 3 duplicate ACKs par fast retransmit aur (Reno) fast recovery. AIMD se sawtooth.

**36. ★ TCP reliable kaise hai?** *(P7A)*
Sequence numbers, ACKs, timeout/dup-ACK se retransmission, checksum, flow aur congestion control, ordering aur duplicate removal, connection management.

**37. SYN flood attack?** *(P7B)*
Spoofed SYNs bhejke server ki half-open (SYN_RECEIVED) queue bhar di jaati hai, legitimate clients reject ho jaate hain. Defense: SYN cookies, backlog/timeout tuning, rate limiting, firewall.

### F. Application Layer (Part 8)

**38. ★ DNS kaise kaam karta hai? Record types?** *(P8A)*
Browser/OS cache dekhne ke baad local recursive resolver root -> TLD -> authoritative server se IP laata hai aur TTL tak cache karta hai. Records: A (IPv4), AAAA (IPv6), CNAME (alias), MX (mail, kam number = high priority), NS, TXT, PTR (reverse).

**39. Recursive vs iterative query?** *(P8A)*
Recursive mein server poora kaam karke final answer deta hai (client -> resolver). Iterative mein server referral deta hai aur querier khud aage puchta hai (resolver -> root/TLD/authoritative).

**40. ★ HTTP vs HTTPS aur TLS?** *(P8A)*
HTTP plaintext (port 80), HTTPS = HTTP over TLS (port 443) jo confidentiality, integrity aur server authentication deta hai. Handshake mein certificate verify, asymmetric/ECDHE se session key, phir symmetric (AES) se data.

**41. ★ GET vs POST aur status codes?** *(P8A)*
GET data URL mein, safe aur idempotent, cache hota hai. POST data body mein, create/action, idempotent nahi. Codes: 200 OK, 301/302 redirect, 304 not modified, 401 unauthorized, 403 forbidden, 404 not found, 500 server error, 502/503/504.

**42. Cookies vs sessions?** *(P8A)*
HTTP stateless hai. Cookie client mein store hoti hai aur har request ke saath jaati hai. Session data server par hota hai, client ke paas sirf session ID hoti hai (zyada secure).

**43. ★ SMTP, POP3, IMAP?** *(P8B)*
SMTP email bhejne/relay (25, 587). POP3 download karta hai (110), default server se delete, single device. IMAP server par rakhke folders ke saath multi-device sync (143).

**44. FTP active vs passive; Telnet vs SSH?** *(P8B)*
FTP do connections (control 21, data 20/random). Active mein server data connection shuru karta hai, passive mein client (NAT-friendly). Telnet 23 plaintext, SSH 22 encrypted with keys, tunneling aur SCP/SFTP.

**45. REST aur WebSocket?** *(P8B)*
REST resources ko URLs se aur HTTP methods se manipulate karne ka stateless architectural style hai (JSON). WebSocket HTTP upgrade (101) ke baad persistent full-duplex connection deta hai (chat, live data).

**46. ★ CDN, proxy vs reverse proxy, load balancer?** *(P8B)*
CDN edge servers se content user ke paas serve karta hai. Forward proxy client ki taraf (identity chhupata, filtering). Reverse proxy server ki taraf (load balancing, SSL termination, cache). Load balancer traffic servers mein baanta hai (round robin, least connections, IP hash; L4 vs L7).

### G. Security (Part 9)

**47. ★ CIA triad aur symmetric vs asymmetric?** *(P9)*
Confidentiality, Integrity, Availability. Symmetric (AES) ek shared key, fast, bulk data. Asymmetric (RSA, ECC) public-private pair, slow, key exchange aur signatures ke liye; practice mein hybrid.

**48. ★ Hashing vs encryption; digital signature?** *(P9)*
Hashing one-way fixed digest (integrity, password storage with salt); encryption reversible (confidentiality). Digital signature = hash ko sender ki private key se sign, public key se verify; authentication, integrity, non-repudiation deta hai.

**49. ★ Firewall, IDS/IPS, VPN?** *(P9)*
Firewall rules se traffic allow/block (stateless, stateful, application, NGFW). IDS detect+alert (passive), IPS detect+block (inline). VPN public network par encrypted tunnel (IPsec AH/ESP, OpenVPN, WireGuard).

**50. ★ Common attacks?** *(P9)*
DoS/DDoS (availability), MITM (ARP poisoning, evil twin), spoofing, DNS spoofing, phishing, sniffing, SQL injection (parameterized queries se bachaav), XSS/CSRF. Wi-Fi: WEP broken, WPA2 AES, WPA3 SAE.

---

## 2. Classic Scenario Questions (Fully Answered)

### Scenario 1: ★ "Browser mein google.com type karne par kya hota hai?"

**Interview mein is order mein bolo (ek flow):**

1. **URL parse + cache:** Browser scheme (https), host (google.com), port (443), path nikalta hai. Pehle **browser cache** aur **HSTS list** dekhta hai. Fresh copy ho to network jaana hi nahi.
2. **DNS resolution:** Browser cache -> OS cache -> `hosts` file -> **local recursive resolver** (ISP/8.8.8.8, UDP 53). Cache miss par resolver **root -> .com TLD -> google.com ke authoritative server** se IP laata hai aur TTL tak cache karta hai. Result: server ka IP.
3. **Routing decision:** Host apne IP aur mask se dekhta hai ki server **bahar ke network** mein hai, isliye packet **default gateway** ko jaayega. Gateway ka MAC **ARP** se milta hai (cache mein na ho to).
4. **TCP 3-way handshake:** Client (ephemeral source port) -> server IP:443: **SYN -> SYN-ACK -> ACK.** Ghar ka router **NAT** se private IP ko public IP + port mein badalta hai. (Agar **HTTP/3** ho to TCP ki jagah **QUIC over UDP 443**, handshake TLS ke saath merge.)
5. **TLS handshake:** ClientHello (versions, cipher suites) -> ServerHello + **certificate** -> client **CA chain, validity, domain** verify karta hai -> **ECDHE** key exchange -> dono **session keys** nikalte hain -> Finished. Ab data **AES (symmetric)** se encrypted.
6. **HTTP request:** `GET / HTTP/1.1` (ya HTTP/2), `Host: google.com`, cookies, headers (encrypted).
7. **Packet ka safar:** Har router par **TTL - 1**, **routing table lookup (longest prefix match)**, **naya L2 header (MAC badalta, IP wahi)**. Beech mein **CDN/load balancer/reverse proxy** request pakad sakta hai.
8. **Server side:** Load balancer -> web server -> application -> (cache/database) -> response taiyar.
9. **HTTP response:** `200 OK` + headers + HTML. Data **TCP segments** mein toota hua aata hai, **ACKs**, **flow control (rwnd)** aur **congestion control (cwnd)** ke saath.
10. **Rendering:** Browser TLS decrypt karke **HTML parse -> DOM**, CSS/JS/images ke liye **aur HTTP requests** (same connection par multiplexing), phir page **render.**
11. **Connection:** Persistent (keep-alive) rehta hai ya **FIN** se close.

**Layer summary:** DNS (App) -> TCP (Transport) -> TLS -> HTTP (App) -> IP (Network) -> ARP/Ethernet/Wi-Fi (Data Link) -> signals (Physical).
**Extra marks:** NAT, ARP, TTL, MAC-badalta-IP-nahi, HSTS, HTTP/3 ka zikr.

---

### Scenario 2: ★ "Router aur switch mein difference?"

| Point | Switch | Router |
|---|---|---|
| OSI layer | **L2 (Data Link)** | **L3 (Network)** |
| Address | **MAC** | **IP** |
| Kaam | **LAN ke andar** devices jodna | **Alag networks** jodna, **best path** chunna |
| Table | MAC address table | Routing table |
| Forwarding | Learning/forwarding/flooding | Longest prefix match + naya L2 frame |
| Collision domain | **Har port alag** | Har interface alag |
| Broadcast domain | **Ek (VLAN ke bina)** | **Har interface alag (broadcast nahi paar karta)** |
| Extra | VLAN, STP, port security | NAT, DHCP, ACL/firewall, VPN, routing protocols |

**Scenario se samjhao:**
- **PC A -> PC B (same LAN):** A **ARP** se B ka MAC nikalta hai, frame **switch** ke through **sirf B ke port** par. Router involve nahi.
- **PC A -> Server C (alag network):** A destination IP alag subnet ka dekh ke frame **router (gateway) ke MAC** par bhejta hai (**IP = C ka**). Switch frame router tak pahunchata hai. Router L2 header hata ke **IP dekhta hai, routing table se next hop**, naya frame banata hai.
- **Closing line:** "Switch LAN ke andar MAC se, router networks ke beech IP se; broadcast domain router (ya VLAN) todta hai, switch nahi."

---

### Scenario 3: ★ "TCP 3-way handshake explain karo"

```
Client                                   Server
 |-- SYN, Seq = x -------------------------->|   (CLOSED -> SYN_SENT)      server LISTEN
 |<-- SYN+ACK, Seq = y, Ack = x+1 -----------|   (server: SYN_RECEIVED)
 |-- ACK, Seq = x+1, Ack = y+1 -------------->|   (dono ESTABLISHED)
```
**Numeric example:** x = 100, y = 300: `SYN(100)` -> `SYN+ACK(300, ack 101)` -> `ACK(101, ack 301)`. Phir client 50 bytes bheje: `Seq=101` -> server `Ack=151`.

**Bolne wali baatein:**
1. **SYN:** Client apna **ISN (x, random)** bhejta hai, connection maangta hai.
2. **SYN-ACK:** Server apna **ISN (y)** bhejta hai aur client ka x **ack** karta hai (x+1).
3. **ACK:** Client server ka y ack karta hai. Ye **third segment data bhi le ja sakta hai.**
- **Kyun 3?** Dono directions ke **sequence numbers sync** hone chahiye aur dono ki **send/receive capability confirm.** **2-way** mein server ko pata nahi chalta ki client ne uska SYN-ACK receive kiya, aur **purana delayed duplicate SYN** galat connection khol sakta hai (**half-open**). Teesre ACK se client confirm karta hai ki request taaza hai.
- **SYN aur FIN ek sequence number consume** karte hain. **Cost = 1 RTT.** **Attack:** SYN flood (half-open queue bharna), defense SYN cookies.

---

### Scenario 4: ★ "HTTPS kaise kaam karta hai?"

**Problem:** HTTP plaintext hai (sniffing, tampering, impersonation). **HTTPS = HTTP + TLS** (port 443) teen cheezein deta hai: **confidentiality, integrity, authentication.**

**Steps:**
1. **TCP handshake** (1 RTT).
2. **ClientHello:** TLS version, **cipher suites**, **client random.**
3. **ServerHello:** chosen cipher suite, **server random**, **digital certificate** (server ki public key + domain + CA signature).
4. **Certificate verification:** Client check karta hai: **trusted CA chain** (root CA browser mein), **validity period**, **domain match (SAN)**, **revocation** (CRL/OCSP). Fail par browser warning.
5. **Key exchange:** **ECDHE** (ya RSA) se dono **session keys** nikalte hain; **public-key crypto sirf yahan** (authentication + key agreement). Server apni **private key** se handshake sign karke apni pehchan prove karta hai.
6. **Finished messages:** Handshake integrity verify.
7. **Data transfer:** Poora HTTP traffic **symmetric encryption (AES-GCM)** se encrypted aur **integrity-protected.**

**Key points:**
- **Hybrid:** asymmetric (handshake) + symmetric (bulk data, fast).
- **Forward secrecy:** ephemeral ECDHE se purani recorded traffic future key leak se bhi decrypt nahi hoti.
- **TLS 1.2 = 2 RTT, TLS 1.3 = 1 RTT** (0-RTT resumption).
- **Padlock** = encrypted + valid cert; site ke "trustworthy" hone ki guarantee nahi (phishing HTTPS par bhi). **HSTS** browser ko hamesha HTTPS force karta hai.

---

### Scenario 5: ★ "DNS kaise kaam karta hai?"

1. **Kya hai:** Distributed hierarchical database jo **domain name -> IP** (aur mail, reverse, etc.) map karta hai. Port **53** (UDP, bade response/zone transfer par TCP).
2. **Hierarchy:** **Root (.) -> TLD (.com, .in) -> authoritative (example.com)** (13 root addresses, anycast se hazaron instances).
3. **Resolution (www.example.com):**
   - Browser cache -> OS cache -> hosts file.
   - **Stub resolver -> local recursive resolver** (**recursive query**).
   - Resolver cache miss: **root** se pooch -> root **.com TLD** ka referral deta hai; **TLD** se pooch -> **example.com ke NS** ka referral; **authoritative** se pooch -> **A record (IP) + TTL.** Ye teen **iterative queries** hain.
   - Resolver **TTL tak cache** karke client ko jawab deta hai.
4. **Records:** A, AAAA, CNAME, MX, NS, TXT (SPF/DKIM), PTR, SOA.
5. **Caching aur TTL:** Delay aur load kam, par change ka propagation delay (TTL tak). Negative caching (NXDOMAIN).
6. **Security:** DNS spoofing/cache poisoning; **DNSSEC** (signing), **DoH/DoT** (encryption).
7. **Tools:** `nslookup`, `dig +trace`.

---

### Scenario 6: ★ "Email bhejne par kya hota hai?"

(Alice `alice@example.org` -> Bob `bob@example.com`)
1. Alice **MUA** (Outlook/Gmail) mein compose karke Send. MUA apne **mail server (MSA/MTA)** se **SMTP port 587 (TLS + login)** par mail submit karta hai. Attachments **MIME (Base64)** se encode hote hain.
2. Alice ka server **example.com ka MX record DNS se** nikalta hai (kam priority number pehle).
3. Wo **Bob ke mail server** se **SMTP (port 25)** par TCP connection banata hai aur dialog chalta hai: `EHLO`, `MAIL FROM`, `RCPT TO`, `DATA` (message + `.`), `QUIT`. Server down ho to **retry/queue.**
4. Bob ka server **SPF/DKIM/DMARC** aur spam check karke mail **mailbox mein store** (MDA) karta hai.
5. Bob **IMAP (ya POP3, ya HTTPS webmail)** se mail retrieve karta hai.
- **Yaad rakho:** **SMTP = push (bhejna)**, **IMAP/POP3 = pull (padhna).** Protocols: DNS (MX), TCP, TLS, SMTP, IMAP/POP3.

---

### Scenario 7: ★ "Wi-Fi Internet se kaise connect hota hai?"

1. **Discovery:** AP **beacons** (SSID, security) broadcast karta hai (ya client **probe request** bhejta hai). Client SSID chunta hai.
2. **Authentication + Association (802.11):** Client AP se associate hota hai (Association ID milti hai).
3. **Security handshake:** **WPA2 4-way handshake / WPA3 SAE** se session encryption keys. Ab wireless link encrypted.
4. **DHCP:** Client **DHCP Discover (broadcast)** bhejta hai; AP ise **wired LAN par bridge** karta hai; router ka **DHCP server** **IP, subnet mask, default gateway, DNS** deta hai (DORA).
5. **Internet access:** Client **ARP** se gateway ka MAC nikalta hai. Packets **client -> AP (L2) -> router (L3) -> NAT (private -> public IP:port) -> modem/ISP -> Internet.**
6. **DNS** se naam resolve, phir normal TCP/TLS/HTTP.
- **Access method:** **CSMA/CA** (half-duplex). **AP L2 device**, **router L3 + NAT** karta hai (ghar ka "WiFi router" dono combo).

---

### Scenario 8 (Bonus): "ping google.com karne par kya hota hai?"
1. **DNS:** `google.com` -> IP (UDP 53).
2. Host check karta hai ki destination bahar ka hai -> **gateway ka MAC (ARP).**
3. **ICMP Echo Request (type 8)** ko **IP packet** mein (protocol = 1, TTL), phir **Ethernet frame** mein bhejta hai (**ICMP mein ports nahi**).
4. Router **NAT** + routing se aage bhejte hain; har hop **TTL - 1**, MAC badalta.
5. Destination **ICMP Echo Reply (type 0)** bhejta hai. Source **RTT**, TTL, loss dikhata hai.

---

## 3. Commonly Confused Concepts (Comparison Tables)

### 3.1 ★ TCP vs UDP
| Point | TCP | UDP |
|---|---|---|
| Connection | Haan (3-way handshake) | Nahi |
| Reliability/Order | Reliable, ordered | Best-effort, no order |
| Flow/Congestion control | Haan | Nahi |
| Header | 20-60 B | 8 B |
| Data unit | Byte stream | Datagram (boundaries preserve) |
| Speed/overhead | Slow/zyada | Fast/kam |
| Broadcast/multicast | Nahi | Haan |
| Use | Web, email, FTP, SSH | DNS, DHCP, VoIP, streaming, gaming |
**Trick:** TCP = Reliability, UDP = Speed.

### 3.2 ★ Hub vs Switch vs Router
| Point | Hub | Switch | Router |
|---|---|---|---|
| Layer | 1 | 2 | 3 |
| Address | - | MAC | IP |
| Forwards | Sab ports par | Sahi port par | Best path par |
| Collision domain | 1 (sab) | **Har port** | Har interface |
| Broadcast domain | 1 | 1 (VLAN ke bina) | **Har interface** |
| Intelligence | Nahi | MAC table | Routing table |

### 3.3 ★ IP vs MAC
| Point | IP | MAC |
|---|---|---|
| Layer | Network (L3) | Data Link (L2) |
| Size | 32/128 bit | 48 bit |
| Type | Logical (assigned) | Physical (burned-in) |
| Scope | **End-to-end** | **Hop-to-hop (local)** |
| Router se guzarne par | **Same (bina NAT)** | **Har hop badalta** |
| Resolve | DNS (name -> IP), ARP (IP -> MAC) | - |

### 3.4 ★ Public vs Private IP
| Point | Public | Private |
|---|---|---|
| Uniqueness | Globally unique | Sirf apne network mein |
| Internet routing | Haan | **Nahi** (NAT chahiye) |
| Ranges | Baaki sab | 10/8, 172.16/12, 192.168/16 |
| Cost | ISP se milta hai | Free |

### 3.5 ★ DNS vs DHCP
| Point | DNS | DHCP |
|---|---|---|
| Kaam | **Naam -> IP** | **Device ko IP + config dena** |
| Port/Transport | 53, UDP (TCP) | 67/68, UDP |
| Kab | Har website/naam lookup par | Network join par (lease) |
| Process | Hierarchical queries | DORA |
| Analogy | **Phone book** | **Hotel reception (room allot)** |

### 3.6 ★ HTTP vs HTTPS
| Point | HTTP | HTTPS |
|---|---|---|
| Encryption | Nahi | **TLS** |
| Port | 80 | 443 |
| Certificate | Nahi | Haan (CA) |
| Security | Sniffing/tampering | Confidentiality, integrity, authentication |

### 3.7 ★ Stateful vs Stateless
| Context | Stateful | Stateless |
|---|---|---|
| **Firewall** | **Connection table** rakhta hai, return traffic auto-allow | **Har packet alag** rules se |
| **Protocol** | Server session yaad rakhta hai (**FTP, TCP**) | Har request independent (**HTTP, UDP, DNS**) |
| Fayda | Secure, context | Fast, scalable, simple |
(HTTP stateless hai, state **cookies/sessions** se; REST bhi stateless.)

### 3.8 ★ Symmetric vs Asymmetric Encryption
| Point | Symmetric | Asymmetric |
|---|---|---|
| Keys | Ek shared | Public + private |
| Speed | Fast | Slow |
| Use | Bulk data | Key exchange, signatures |
| Keys for n users | n(n-1)/2 | 2n |
| Examples | AES, DES | RSA, ECC, DH |

### 3.9 Hashing vs Encryption vs Encoding
| Point | Hashing | Encryption | Encoding |
|---|---|---|---|
| Reversible? | **Nahi** | **Haan (key se)** | **Haan (key nahi)** |
| Goal | Integrity | Confidentiality | Format conversion (Base64, URL) |
| Security | Haan | Haan | **Nahi (secret nahi)** |

### 3.10 Collision domain vs Broadcast domain
| Point | Collision domain | Broadcast domain |
|---|---|---|
| Matlab | Jahan do devices ek saath bheje to collision | Jahan broadcast sab tak pahunche |
| Hub | 1 | 1 |
| Switch | **Har port alag** | **Ek** (VLAN se tode) |
| Router | Har interface alag | **Har interface alag** |

### 3.11 Flow control vs Congestion control
| | Flow Control | Congestion Control |
|---|---|---|
| Kisse bachata | Receiver | **Network** |
| Window | rwnd | **cwnd** |
| Kaun | Receiver feedback | Sender (network signals se) |

### 3.12 Routing vs Forwarding / Switching vs Routing
- **Routing:** table banana (control plane). **Forwarding:** packet bhejna (data plane).
- **Switching:** MAC based, LAN ke andar (L2). **Routing:** IP based, networks ke beech (L3).

### 3.13 Bandwidth vs Throughput vs Latency vs Jitter
| | Matlab | Unit |
|---|---|---|
| Bandwidth | Max capacity | bps |
| Throughput | Actual rate | bps |
| Latency | Delay (one-way/RTT) | ms |
| Jitter | Delay ki variation | ms |
| Packet loss | Kho gaye packets | % |

### 3.14 Proxy vs Reverse Proxy vs VPN
| | Forward Proxy | Reverse Proxy | VPN |
|---|---|---|---|
| Kiski taraf | Client | Server | Client-network ya site-site |
| Chhupata | Client identity | Server identity | Traffic (encrypt) |
| Main kaam | Filtering/caching | LB, SSL, WAF | **Encrypted tunnel** |

### 3.15 Firewall vs IDS vs IPS
| | Firewall | IDS | IPS |
|---|---|---|---|
| Kaam | Rules se allow/deny | **Detect + alert** | **Detect + block** |
| Position | Edge, inline | Out-of-band (copy) | **Inline** |

### 3.16 Cookies vs Sessions
| | Cookie | Session |
|---|---|---|
| Store | **Client** | **Server** (ID cookie mein) |
| Security | Kam | Zyada |

### 3.17 POP3 vs IMAP; FTP vs SFTP vs FTPS
- **POP3:** download + delete, single device. **IMAP:** server par sync, multi-device. **SMTP:** sirf bhejna.
- **FTP:** plaintext, ports 21/20. **FTPS:** FTP + TLS. **SFTP:** **SSH** par (port 22), alag protocol.

### 3.18 Authentication vs Authorization; SSL vs TLS
- **Authentication:** tum kaun ho. **Authorization:** tumhe kya karne ki permission hai.
- **SSL** purana (insecure, deprecated); **TLS** uska successor (1.2, **1.3**). "SSL certificate" naam bolchaal mein chalta hai.

### 3.19 Unicast vs Multicast vs Broadcast vs Anycast
- **Unicast** 1-1, **Multicast** 1-group, **Broadcast** 1-all (IPv6 mein nahi), **Anycast** 1-nearest.

### 3.20 Segment vs Packet vs Frame vs Datagram
- **Segment** = TCP (Transport). **Datagram** = UDP (Transport) / IP datagram (Network). **Packet** = Network (IP). **Frame** = Data Link. **Bits** = Physical.

---

## 4. Rapid "Trap" Facts (interview mein galti yahan hoti hai)

1. **Switch broadcast domain todta hai?** **Nahi**, collision domain todta hai; broadcast domain router/VLAN.
2. **Router par IP badalta hai?** **Nahi (bina NAT)**; **MAC badalta hai**, TTL kam hota hai.
3. **ACK number = last byte?** **Nahi**, **next expected byte.**
4. **ICMP kis layer?** **Network.** Ports nahi hote.
5. **OSPF TCP/UDP?** Dono nahi, seedha **IP protocol 89.**
6. **DNS sirf UDP?** Mostly UDP, **bade response/zone transfer par TCP.**
7. **HTTPS mein data asymmetric se?** **Nahi**, symmetric; asymmetric sirf handshake mein.
8. **HTTPS = safe site?** **Nahi**, sirf encrypted connection + valid cert.
9. **TCP guarantee delivery?** Reliable, par connection toot jaaye to app ko failure milti hai.
10. **/30 mein 2 hosts, 2^h - 2** (network aur broadcast hata ke).
11. **TIME_WAIT** active closer par, **CLOSE_WAIT** passive closer par (app ka close baaki).
12. **NAT security feature?** **Nahi**; firewall chahiye.
13. **Ping fail = host down?** **Nahi**, ICMP block ho sakta hai.
14. **WPA3 mein PSK?** **SAE** (offline dictionary attack se protection).
15. **RIP max hop 15**, 16 = unreachable.

---

> **Part 12A complete.** Next: **Part 12B: Placement Pack II** (40-50 most repeated MCQs from TCS NQT/Infosys/Wipro/Cognizant/Capgemini/Accenture style tests, aur complete formula + numerical cheat-sheet: delay formulas, sliding window, subnetting, CRC, Hamming, fragmentation, Shannon/Nyquist). Bolo **"next"**.
