# Part 11: Network Tools & Troubleshooting

> Computer Networks for Placements | Hinglish notes | Part 11 of 18
> Is part mein: ping, traceroute/tracert, nslookup/dig, netstat/ss, ipconfig/ifconfig/ip, arp, route, curl, nc/telnet, Wireshark basics, aur **"Internet not working"** ka step-by-step troubleshooting (classic interview scenario).
> **Note:** Capture/scan tools (Wireshark, nmap) sirf **apne ya authorized network** par chalao.
> Pichhla part (10): Wireless, mobile, modern networking. Next (12): Placement Preparation Pack.

---

## 1. Tools ka overview

### 1.1 Kyun zaroori?
Interview mein aksar poochha jaata hai "**ye command kya karta hai?**" aur "**network issue kaise debug karoge?**" Tools ko **OSI layers** se jod ke samajhne se troubleshooting logical ho jaati hai.

### 1.2 Quick map (Windows vs Linux)

| Kaam | Windows | Linux/macOS | Layer / Protocol |
|---|---|---|---|
| IP config dekhna | `ipconfig /all` | `ip addr` / `ifconfig` | L3 |
| Connectivity test | `ping` | `ping` | ICMP (L3) |
| Route trace | `tracert` | `traceroute` / `mtr` | ICMP/UDP, TTL |
| DNS lookup | `nslookup` | `dig` / `nslookup` / `host` | DNS (L7) |
| Connections/ports | `netstat -ano` | `ss -tulnp` / `netstat` | L4 |
| ARP table | `arp -a` | `ip neigh` / `arp -a` | L2/L3 |
| Routing table | `route print` / `netstat -r` | `ip route` | L3 |
| HTTP test | `curl` (Win 10+) | `curl` / `wget` | L7 |
| Port test | `Test-NetConnection host -Port 80` / `telnet` | `nc -vz host 80` | L4 |
| DNS cache clear | `ipconfig /flushdns` | `sudo resolvectl flush-caches` | DNS |
| Packet capture | Wireshark | Wireshark / `tcpdump` | All |

---

## 2. ping

### 2.1 Ye kya hai?
**ICMP Echo Request/Reply** se **reachability** aur **RTT** test karta hai (Part 5B). **Network layer** tool.

### 2.2 Useful options

| Option | Windows | Linux |
|---|---|---|
| Count | `-n 10` | `-c 10` |
| Continuous | `-t` | (default) |
| Packet size | `-l 1000` | `-s 1000` |
| Don't fragment | `-f` | `-M do` |
| IPv6 | `-6` | `ping -6` / `ping6` |
| Interval | - | `-i 0.5` |

### 2.3 Sample output (Linux, illustrative)
```
$ ping -c 4 8.8.8.8
PING 8.8.8.8 (8.8.8.8) 56(84) bytes of data.
64 bytes from 8.8.8.8: icmp_seq=1 ttl=117 time=18.2 ms
64 bytes from 8.8.8.8: icmp_seq=2 ttl=117 time=17.9 ms
64 bytes from 8.8.8.8: icmp_seq=3 ttl=117 time=20.1 ms
64 bytes from 8.8.8.8: icmp_seq=4 ttl=117 time=18.5 ms

--- 8.8.8.8 ping statistics ---
4 packets transmitted, 4 received, 0% packet loss, time 3005ms
rtt min/avg/max/mdev = 17.9/18.7/20.1/0.9 ms
```
- **time** = RTT, **ttl** = bacha TTL (hops ka andaza: initial TTL - ttl), **% packet loss** = kitne reply nahi aaye, **mdev** = jitter ka andaza.

### 2.4 Errors ka matlab

| Message | Matlab | Aam wajah |
|---|---|---|
| **Request timed out** | Reply nahi aaya (packet drop) | Host down, **firewall ICMP block**, route issue |
| **Destination host unreachable** | Kisi router/host ne bataya "raasta nahi" (ICMP type 3) | Gateway/route missing, host down (same LAN mein ARP fail) |
| **Destination net unreachable** | Router ke paas us network ka route nahi | Routing issue |
| **TTL expired in transit** | TTL 0 ho gaya (routing loop/bahut door) | Loop |
| **Ping request could not find host** / `Name or service not known` | **DNS resolve nahi hua** | DNS problem |
| **General failure / transmit failed** | Local interface/stack problem | Adapter disabled, driver, IP config |

### 2.5 ping ka layered test sequence (classic)
```
1) ping 127.0.0.1         -> TCP/IP stack theek hai? (loopback)
2) ping <apna IP>         -> NIC/driver theek hai?
3) ping <default gateway> -> LAN (cable/Wi-Fi/switch/router) theek hai?
4) ping 8.8.8.8           -> Internet (ISP/WAN) IP se reachable hai?
5) ping google.com        -> DNS bhi kaam kar raha hai?
```
- **Ping fail hone ka matlab host down nahi** (ICMP block ho sakta hai).

### 2.6 MTU test (ping se)
- **Don't-fragment** ke saath badi packet bhejke path MTU pata karo: Windows `ping -f -l 1472 8.8.8.8`, Linux `ping -M do -s 1472 8.8.8.8`.
- **Max payload = MTU - 28** (20 IP + 8 ICMP). Ethernet 1500 -> **1472.** "Packet needs to be fragmented but DF set" aaye to size kam karo.

---

## 3. traceroute / tracert

### 3.1 Ye kya hai?
**Source se destination tak ke har router (hop)** ki list aur har hop ka RTT dikhata hai. **TTL 1, 2, 3...** bhej ke **ICMP Time Exceeded** se hops pehchanta hai (Part 5B).

### 3.2 Commands
```
tracert example.com                (Windows, ICMP Echo)
traceroute example.com             (Linux, default UDP high ports)
traceroute -I example.com          (Linux, ICMP)
traceroute -T -p 443 example.com   (TCP SYN; firewalls ke liye)
tracert -d example.com / traceroute -n   (DNS naam resolve mat karo, fast)
mtr example.com                    (traceroute + ping continuous, per-hop loss)
pathping example.com               (Windows: tracert + loss stats)
```

### 3.3 Output kaise padhein (illustrative)
```
 1    1 ms    1 ms    1 ms  192.168.1.1         <- ghar ka router (gateway)
 2    5 ms    5 ms    6 ms  10.20.0.1           <- ISP ka pehla router
 3     *       *       *    Request timed out.  <- us router ne reply nahi diya (filtered)
 4   12 ms   12 ms   13 ms  203.0.113.9
 5   18 ms   18 ms   19 ms  8.8.8.8             <- destination
```
- **RTT achanak bada jump** kisi hop par = congestion/long link (par agar aage ke hops phir kam ho jaayein to wo router sirf ICMP reply mein slow tha).
- **`* * *`** = reply nahi (ICMP filtered/rate-limited), **path toota nahi** (agar aage hops aa rahe hon).
- **Last hop tak nahi pahunchta aur sab `*`** = us point ke baad block/down.
- **Use:** **Problem kaha hai** (local, ISP, ya destination) localize karna.

---

## 4. nslookup aur dig (DNS tools)

### 4.1 Commands

```
nslookup example.com                  (default DNS server se)
nslookup example.com 8.8.8.8          (specific server se)
nslookup -type=MX example.com         (mail records)
nslookup -type=NS example.com

dig example.com                       (poora output)
dig example.com A +short              (sirf IP)
dig @8.8.8.8 example.com              (Google DNS se)
dig example.com MX
dig -x 203.0.113.10                   (reverse lookup)
dig +trace example.com                (root -> TLD -> authoritative chain)
host example.com                      (simple)
```

### 4.2 Sample `dig` output (illustrative)
```
;; QUESTION SECTION:
;example.com.            IN  A

;; ANSWER SECTION:
example.com.     297     IN  A   203.0.113.10        <- 297 = bacha TTL (cached answer)

;; Query time: 22 msec                                  <- DNS lookup ka time
;; SERVER: 192.168.1.1#53                               <- kis DNS server ne jawab diya
;; flags: qr rd ra                                      <- ra = recursion available
;; status: NOERROR                                      <- NXDOMAIN = naam hai hi nahi
```

### 4.3 DNS troubleshooting logic
- **IP se ping chale par naam se nahi** = DNS problem.
- `nslookup example.com 8.8.8.8` chale par default server se na chale = **local DNS server galat/down.**
- **NXDOMAIN** = domain exist nahi karta (spelling/expired). **SERVFAIL** = server error. **Timeout** = DNS server unreachable.
- Fix: DNS server badlo (8.8.8.8 / 1.1.1.1), `ipconfig /flushdns`, `hosts` file check.

---

## 5. ipconfig / ifconfig / ip

### 5.1 Commands
```
Windows:  ipconfig                 (basic)
          ipconfig /all            (MAC, DHCP, DNS, lease sab)
          ipconfig /release        (DHCP IP chhodna)
          ipconfig /renew          (naya IP maangna)
          ipconfig /flushdns       (DNS cache clear)
          ipconfig /displaydns     (DNS cache dekhna)
Linux  :  ip addr                  (ya ifconfig)
          ip link                  (interfaces up/down, MAC)
          ip route                 (routing table)
          sudo dhclient -r && sudo dhclient    (DHCP renew; distro ke hisaab se)
```

### 5.2 Sample `ipconfig /all` (illustrative)
```
Wireless LAN adapter Wi-Fi:
   Physical Address. . . . . . . . . : AA-BB-CC-11-22-33     <- MAC
   DHCP Enabled. . . . . . . . . . . : Yes
   IPv4 Address. . . . . . . . . . . : 192.168.1.25(Preferred)
   Subnet Mask . . . . . . . . . . . : 255.255.255.0         <- /24
   Lease Obtained. . . . . . . . . . : 23 December 2026 09:00
   Lease Expires . . . . . . . . . . : 23 December 2026 17:00 <- 8 ghante ki lease
   Default Gateway . . . . . . . . . : 192.168.1.1           <- router
   DHCP Server . . . . . . . . . . . : 192.168.1.1
   DNS Servers . . . . . . . . . . . : 192.168.1.1, 8.8.8.8
```

### 5.3 Kya check karna hai
| Dikha | Matlab |
|---|---|
| **169.254.x.x** | **APIPA:** DHCP se IP nahi mila |
| **0.0.0.0 / No IP** | Adapter disconnected/disabled |
| **Gateway galat subnet** mein (e.g., IP 192.168.1.x, gateway 192.168.2.1) | **Misconfiguration** (gateway reach nahi hoga) |
| **Duplicate IP** warning | IP conflict (do devices same IP) |
| DNS server missing/galat | Naam resolve nahi hoga |

---

## 6. netstat / ss

### 6.1 Ye kya hai?
**Transport layer ka view:** kaun si **TCP/UDP connections** khuli hain, kaun se **ports listen** kar rahe hain, aur kaunsa **process** use kar raha hai.

### 6.2 Commands aur flags
```
Windows:  netstat -an            (sab connections, numeric)
          netstat -ano           (+ PID) ; process dhundo: tasklist | findstr <PID>
          netstat -ano | findstr :80      (port 80 kaun use kar raha hai)
          netstat -s             (protocol statistics)
          netstat -r             (routing table)
Linux  :  ss -tan                (TCP all numeric)
          ss -tuln               (listening TCP/UDP ports)
          ss -tulnp              (+ process)  [sudo]
          lsof -i :80            (port 80 ka process)
```
**Flags:** `-a` all, `-n` numeric (DNS naam nahi), `-t` TCP, `-u` UDP, `-l` listening, `-p` process, `-o`/`-ano` PID, `-r` routing, `-s` stats.

### 6.3 Output samajhna (illustrative)
```
Proto  Local Address          Foreign Address        State
TCP    0.0.0.0:80             0.0.0.0:0              LISTENING     <- web server sun raha hai
TCP    192.168.1.25:51234     203.0.113.10:443       ESTABLISHED   <- HTTPS connection chal raha
TCP    192.168.1.25:51230     203.0.113.10:443       TIME_WAIT     <- abhi band hua
TCP    192.168.1.25:51300     203.0.113.99:22        SYN_SENT      <- connect karne ki koshish, jawab nahi (firewall/host down)
```
- **Bahut `SYN_RECEIVED`** = SYN flood ka shak; **bahut `CLOSE_WAIT`** = app socket close nahi kar rahi; **`SYN_SENT` atka** = destination unreachable/filtered.
- **Use cases:** "Port already in use" error, malware ke unknown outbound connections, server listening check.

---

## 7. arp

### 7.1 Commands
```
arp -a            (ARP cache: IP -> MAC)      [Windows/Linux]
ip neigh          (Linux)
arp -d *          (Windows: cache clear, admin)
arp -s 192.168.1.1 aa-bb-cc-dd-ee-ff   (static entry)
```
### 7.2 Sample
```
Interface: 192.168.1.25
  Internet Address      Physical Address      Type
  192.168.1.1           aa-bb-cc-00-00-01     dynamic    <- gateway
  192.168.1.40          aa-bb-cc-00-00-28     dynamic
```
### 7.3 Troubleshooting
- Gateway ka **MAC sahi dikh raha hai?** (router ke label ya admin page se match).
- **Do alag IPs ka same MAC** = shak (**ARP spoofing**) ya proxy ARP.
- **`incomplete`/missing entry** = us IP se ARP reply nahi aaya (device down/alag VLAN).
- **Duplicate IP:** ek IP ke liye do MAC.

---

## 8. curl (aur wget)

### 8.1 Ye kya hai?
Command line se **HTTP/HTTPS (aur kai protocols)** requests bhejne ka tool. **Application layer debugging** ke liye bahut useful.

### 8.2 Common usage
```
curl https://example.com                   (page body)
curl -I https://example.com                (sirf headers: HEAD request)
curl -v https://example.com                (verbose: DNS, TCP, TLS, request/response headers)
curl -L http://example.com                 (redirects follow karo)
curl -o page.html https://example.com      (file mein save)
curl -X POST -d "name=Raj&age=21" https://example.com/form
curl -H "Content-Type: application/json" -d '{"name":"Amit"}' https://api.example.com/users
curl -s -o /dev/null -w "%{http_code}\n" https://example.com       (sirf status code)
curl --resolve example.com:443:203.0.113.10 https://example.com    (DNS bypass, specific IP par test)
```

### 8.3 Timing breakdown (DNS/TCP/TLS/HTTP kitna time) - bahut useful
```
curl -s -o /dev/null -w "dns:%{time_namelookup}s  tcp:%{time_connect}s  tls:%{time_appconnect}s  ttfb:%{time_starttransfer}s  total:%{time_total}s\n" https://example.com
# dns:0.020s  tcp:0.045s  tls:0.092s  ttfb:0.140s  total:0.150s    (illustrative)
```
- Ye **cumulative times** hain: DNS 20 ms; TCP connect tak 45 ms (yaani handshake ~25 ms); TLS tak 92 ms; **TTFB** (first byte) 140 ms; total 150 ms. **Part 8A ke RTT model** ko real mein dekhne ka tareeka.

### 8.4 `curl -v` ka output kaise padhein (idea)
```
* Trying 203.0.113.10:443...           <- DNS ho gaya, TCP connect
* Connected to example.com (203.0.113.10) port 443
* TLSv1.3 (OUT), TLS handshake, Client hello
* ... certificate verify ok.            <- TLS cert check
> GET / HTTP/2                          <- hamari request ('>' = bheja)
> Host: example.com
< HTTP/2 200                            <- server ka response ('<' = aaya)
< content-type: text/html
```

### 8.5 Port test
```
nc -vz example.com 443          (Linux/macOS: connection ho paya?)
telnet example.com 80           (TCP connect test; connect hua to port open)
Test-NetConnection example.com -Port 443    (Windows PowerShell)
```

---

## 9. Baaki useful tools (naam + kaam)

| Tool | Kaam |
|---|---|
| `route print` / `ip route` | Routing table (default route sahi hai?) |
| `nmap` | Port/host scan (**sirf apne/authorized network par**) |
| `tcpdump` | CLI packet capture (`sudo tcpdump -i eth0 port 53`) |
| `whois` | Domain/IP registration info |
| `iperf3` | **Bandwidth/throughput** test (server-client) |
| `mtr` | traceroute + ping continuous (per-hop loss/latency) |
| `speedtest` | Internet speed (download/upload/ping) |
| `hostname` | Machine ka naam |
| `netsh wlan show interfaces` (Win) | Wi-Fi signal, SSID, channel, link speed |

---

## 10. Wireshark (basics)

### 10.1 Ye kya hai?
**Wireshark** ek **packet analyzer (sniffer)** hai jo network interface se **packets capture** karke **protocol-wise decode** dikhata hai. **tcpdump** uska command-line cousin hai.

### 10.2 Analogy
Network ka **"CCTV recording"**: har packet jo guzra, usko pause karke dekh sakte ho.

### 10.3 Interface (3 panes)
1. **Packet List:** har packet ek line (No., Time, Source, Destination, Protocol, Length, Info).
2. **Packet Details:** selected packet ke **layers** (Frame -> Ethernet -> IP -> TCP -> HTTP/TLS...) expandable, jaise OSI layers.
3. **Packet Bytes:** raw hex + ASCII.

### 10.4 Capture filter vs Display filter
| Point | Capture filter | Display filter |
|---|---|---|
| Kab lagta hai | **Capture shuru hone se pehle** (sirf match wale save) | **Capture ke baad**, dikhane ke liye |
| Syntax | BPF: `port 53`, `host 192.168.1.5` | Wireshark: `dns`, `ip.addr == 192.168.1.5` |
| Use | File size kam rakhna | Analysis |

### 10.5 Important display filters

| Filter | Matlab |
|---|---|
| `ip.addr == 192.168.1.5` | Is IP ka traffic (src ya dst) |
| `ip.src == 192.168.1.5` / `ip.dst == ...` | Sirf source / destination |
| `tcp.port == 80` / `udp.port == 53` | Port-wise |
| `http` / `dns` / `arp` / `icmp` / `tls` | Protocol-wise |
| `tcp.flags.syn == 1 && tcp.flags.ack == 0` | Sirf **SYN** (connection attempts) |
| `tcp.analysis.retransmission` | **Retransmissions** (loss/congestion ka sanket) |
| `tcp.analysis.duplicate_ack` | Duplicate ACKs |
| `http.request.method == "POST"` | POST requests |
| `tls.handshake.type == 1` | TLS **Client Hello** |
| `frame contains "password"` | Payload mein text (plaintext protocols mein) |
- Operators: `==`, `!=`, `&&`, `||`, `contains`.
- **Follow TCP Stream** (right-click): poori conversation ek jagah. **Statistics -> Conversations / IO Graph / Protocol Hierarchy.**

### 10.6 Website kholte waqt capture mein kya dikhta hai (illustrative)

| # | Time (s) | Source -> Destination | Protocol | Info |
|---|---|---|---|---|
| 1 | 0.000 | 192.168.1.25 -> Broadcast | **ARP** | Who has 192.168.1.1? |
| 2 | 0.001 | 192.168.1.1 -> 192.168.1.25 | **ARP** | 192.168.1.1 is at AA:BB:... |
| 3 | 0.002 | 192.168.1.25 -> 192.168.1.1 | **DNS** | Standard query A example.com |
| 4 | 0.022 | 192.168.1.1 -> 192.168.1.25 | **DNS** | Response A 203.0.113.10 |
| 5 | 0.023 | 192.168.1.25 -> 203.0.113.10 | **TCP** | 51234 -> 443 **[SYN]** Seq=0 |
| 6 | 0.068 | 203.0.113.10 -> 192.168.1.25 | **TCP** | 443 -> 51234 **[SYN, ACK]** Seq=0 Ack=1 |
| 7 | 0.068 | 192.168.1.25 -> 203.0.113.10 | **TCP** | **[ACK]** Seq=1 Ack=1 |
| 8 | 0.069 | 192.168.1.25 -> 203.0.113.10 | **TLSv1.3** | **Client Hello** |
| 9 | 0.115 | 203.0.113.10 -> 192.168.1.25 | **TLSv1.3** | Server Hello, Certificate... |
| 10 | 0.120 | 192.168.1.25 -> 203.0.113.10 | **TLS/HTTP2** | Application Data (encrypted request) |

- **Observations:** DNS time = 0.022 - 0.002 = **20 ms.** TCP handshake RTT = SYN (0.023) se SYN-ACK (0.068) = **45 ms.**
- Wireshark **relative sequence numbers** (Seq=0) dikhata hai (asli ISN random hota hai).
- **HTTPS ka content encrypted** dikhega (sirf IP, port, TLS handshake metadata). Plaintext HTTP/FTP/Telnet ka content dikhta hai, isliye encryption zaroori.

### 10.7 Wireshark se kya diagnose hota hai
- **Slow connection:** SYN ke baad SYN-ACK late (**high RTT**) ya baar-baar SYN retransmit (**firewall/loss**).
- **Retransmissions/duplicate ACKs** zyada = packet loss/congestion.
- **DNS slow/NXDOMAIN.**
- **TCP RST** = connection reject/abrupt close (port closed ya firewall).
- **ARP storms/duplicates** = loop ya spoofing.
- **TCP Zero Window** = receiver buffer bhar gaya (slow application).

### 10.8 tcpdump equivalents
```
sudo tcpdump -i eth0                       (sab traffic)
sudo tcpdump -i eth0 port 53               (DNS)
sudo tcpdump -i eth0 host 192.168.1.5 and tcp port 80
sudo tcpdump -i eth0 -w capture.pcap       (file mein save; baad mein Wireshark mein kholo)
```

---

## 11. Troubleshooting Methodology

### 11.1 Approaches
| Approach | Kaise |
|---|---|
| **Bottom-up** | **Physical se upar** (cable -> IP -> DNS -> app) |
| **Top-down** | **Application se neeche** (browser error -> DNS -> IP -> cable) |
| **Divide and conquer** | **Beech (Layer 3, ping) se shuru**, result ke hisaab se upar ya neeche |
| **Follow the path** | Source se destination tak hop-by-hop (traceroute) |
| **Compare with working** | Dusre device/network se compare |

### 11.2 General steps
1. **Problem define** karo (kya fail ho raha hai, kab se, kitne users).
2. **Scope** (ek device, ek network, ya sab).
3. **Information jama** (error message, config, logs).
4. **Hypothesis banao** aur **ek-ek change** karke test karo.
5. **Fix lagao**, **verify** karo, **document** karo.

---

## 12. Classic Scenario: "Internet nahi chal raha" (Step-by-Step)

### 12.1 Flowchart (concept)

```
 Internet kaam nahi kar raha
        |
 (1) Scope: sirf mera device? ya sab devices? 
        |-- Sab devices -> Router/modem/ISP issue (step 6)
        |-- Sirf mera device ->
 (2) Physical/Wi-Fi: cable lagi? Wi-Fi connected? Airplane mode? 
        |
 (3) ipconfig: valid IP mila?  
        |-- 169.254.x.x / koi IP nahi -> DHCP problem (renew, router check)
        |-- Galat subnet/gateway   -> config theek karo
        |
 (4) ping 127.0.0.1 -> ping apna IP -> ping GATEWAY
        |-- Gateway fail -> LAN problem (Wi-Fi/cable/switch/router/VLAN)
        |
 (5) ping 8.8.8.8 (IP se)
        |-- Fail -> WAN/ISP problem (modem/router/ISP outage), tracert se dekho kaha ruk raha
        |
 (6) ping google.com (naam se)
        |-- Fail (par 8.8.8.8 chala) -> DNS problem (nslookup, DNS badlo, flushdns)
        |
 (7) Browser/curl: ping chale par site na khule?
        |-- Proxy settings, certificate/date-time, firewall/antivirus, browser cache, HTTPS block
        |
 (8) Sirf slow? -> speed test, ping loss/jitter, Wi-Fi interference (5 GHz/Ethernet), background downloads, mtr
```

### 12.2 Table: symptom -> cause -> tool -> fix

| Symptom | Possible cause | Tool/Check | Fix |
|---|---|---|---|
| Wi-Fi/LAN icon par "No connectivity" | Cable/NIC/Wi-Fi off/AP down | Link light, `ip link`, adapter status | Cable badlo, Wi-Fi on, NIC enable |
| **IP = 169.254.x.x** | **DHCP server unreachable** | `ipconfig /all` | `ipconfig /release` + `/renew`, router/DHCP check, cable/Wi-Fi |
| IP mila par **gateway ping fail** | Gateway down, galat subnet, VLAN, Wi-Fi isolation | `ping gateway`, `arp -a` | Router restart, config/VLAN theek |
| **Gateway ok, 8.8.8.8 fail** | **ISP/modem/WAN down**, router NAT/route issue | `tracert 8.8.8.8` | Modem/router restart, ISP se contact |
| **8.8.8.8 ok, naam se fail** | **DNS problem** | `nslookup`, `dig` | DNS 8.8.8.8/1.1.1.1 set, `flushdns` |
| **Kuch sites khulti, kuch nahi** | DNS (specific domain), site down, routing/firewall, **IPv6 issue** | `nslookup`, `curl -v`, `tracert` | DNS badlo, firewall/proxy |
| **Browser mein certificate error** | **Galat date/time**, expired/self-signed cert, MITM | System time, `curl -v` | Time sync, cert dekho, proxy hatao |
| **Slow internet** | Congestion, **packet loss**, Wi-Fi weak/interference, bandwidth hog | `ping` loss/jitter, speed test, `mtr` | 5 GHz/Ethernet, bandwidth-hog band, ISP |
| **Connection refused** | Host up, **port band** (RST) | `nc -vz`, `ss -tuln` (server par) | Service start/port sahi |
| **Connection timed out** | Packets drop: firewall/host down/route | `traceroute`, firewall rules | Firewall allow, route fix |
| **IP conflict** warning | Do devices same IP | `arp -a`, router DHCP table | DHCP use karo, static IP hatao |
| **Intermittent drops** | Loose cable, weak Wi-Fi, overheating router, driver | Continuous `ping -t`, logs | Cable/router/driver |

### 12.3 "Refused" vs "Timed out" vs "Unreachable" (interview point)
| Message | Matlab |
|---|---|
| **Connection refused** | **Host reachable**, par us port par **koi service nahi** (TCP **RST** aaya) |
| **Connection timed out** | **Koi jawab hi nahi** (packets **drop**: firewall DROP, host down, route nahi) |
| **Destination host/net unreachable** | **Router ne explicitly bataya** raasta nahi (**ICMP type 3**) |

---

## 13. Numericals (Solved)

### Numerical 1: Packet loss aur RTT average
**Q.** 10 pings bheje, 8 ke reply aaye. RTTs (ms) 18, 20, 17, 25 (4 sample liye). Packet loss % aur average RTT, jitter (mean deviation)?

**Solution:**
- Loss = (10 - 8) / 10 = **20%**
- Avg RTT = (18 + 20 + 17 + 25) / 4 = 80 / 4 = **20 ms**
- Deviations: |18-20| = 2, |20-20| = 0, |17-20| = 3, |25-20| = 5 -> mean deviation = 10 / 4 = **2.5 ms**

### Numerical 2: TTL se hops
**Q.** Ping reply `TTL=54` (Linux server, initial 64) aur `TTL=118` (initial 128). Hops?

**Solution:**
- 64 - 54 = **10 hops**
- 128 - 118 = **10 hops**

### Numerical 3: MTU test (ping size)
**Q.** (a) Ethernet MTU 1500 par DF ping ka max payload? (b) PPPoE link MTU 1492 par?

**Solution:**
- Max payload = MTU - 20 (IP) - 8 (ICMP) = MTU - 28
- (a) 1500 - 28 = **1472 bytes**
- (b) 1492 - 28 = **1464 bytes**
- Isse bada payload DF ke saath bheja to "needs fragmentation" error.

### Numerical 4: Wireshark se handshake RTT aur DNS time
**Q.** Capture: DNS query t = 0.002 s, DNS response t = 0.022 s; TCP SYN t = 0.023 s, SYN-ACK t = 0.068 s, ACK t = 0.068 s. DNS time aur network RTT?

**Solution:**
- DNS lookup time = 0.022 - 0.002 = **20 ms**
- SYN se SYN-ACK = **one RTT** = 0.068 - 0.023 = **45 ms** (client se server ka RTT)

### Numerical 5: Subnet/gateway misconfiguration
**Q.** Host `192.168.1.50/24`, gateway `192.168.2.1`. Kya problem hai?

**Solution:**
- Host network = 192.168.1.0/24. Gateway 192.168.2.1 **alag subnet** mein hai (192.168.2.0/24).
- Host gateway ko **direct reach nahi** kar sakta (ARP sirf apne subnet mein) -> **Internet nahi chalega.**
- **Fix:** Gateway = `192.168.1.1` (ya jo router ka us subnet mein IP hai).

### Numerical 6: Gigabit link par TCP throughput ~940 Mbps kyun?
**Q.** 1 Gbps Ethernet par TCP ka max achievable data (goodput)?

**Solution:**
- Har frame wire par: payload 1460 (MSS) + TCP 20 + IP 20 + Ethernet 14 + FCS 4 + preamble/SFD 8 + IFG 12 = **1538 bytes**
- Useful data = 1460 bytes
- Efficiency = 1460 / 1538 = 0.9493 -> **~949 Mbps** (TCP/ACK overhead aur options se practically ~**940 Mbps**).
- Isliye "1 Gbps" link par speedtest ~940 Mbps dikhta hai, ye normal hai.

### Numerical 7: Traceroute probes aur ping count
**Q.** Destination 9 hops door; traceroute har hop par 3 probes. Kul probes? Windows `ping` default kitne packets bhejta hai?

**Solution:**
- 9 x 3 = **27 probes**
- Windows `ping` default **4 packets** (Linux default continuous jab tak Ctrl+C).

### Practice Problems (answers neeche)

1. 20 pings mein 3 lost. Loss %?
2. TTL = 117 (initial 128). Hops?
3. MTU 1400 par DF ping ka max payload?
4. IP 169.254.10.5 dikha. Matlab aur next step?
5. `ping 8.8.8.8` chala, `ping google.com` fail. Kaunsa component suspect?
6. `Connection refused` vs `timed out` ka farak?
7. Capture: SYN t = 1.000, SYN-ACK t = 1.080. RTT? TLS handshake (TLS 1.3) ke liye pehla response kitna time baad aayega (TCP + TLS 1 RTT)?
8. 1 Gbps link par TCP goodput ~ kitna (1460/1538)?
9. Windows command batao: (a) DNS cache clear, (b) port 443 kaun use kar raha hai, (c) ARP table.
10. Linux: listening ports with process dekhne ka command?

**Answers:**
1. 3 / 20 = **15%**
2. 128 - 117 = **11 hops**
3. 1400 - 28 = **1372 bytes**
4. **APIPA**, DHCP se IP nahi mila. Router/DHCP/cable/Wi-Fi check, `ipconfig /release` + `/renew`.
5. **DNS** (resolver/server galat ya down), IP connectivity theek hai.
6. Refused = host reachable, port band (RST). Timed out = koi jawab nahi (drop/down/firewall).
7. RTT = 1.080 - 1.000 = **80 ms**. TLS 1.3 ke baad HTTP request jaayegi: pehla response = TCP (1 RTT) + TLS (1 RTT) + HTTP (1 RTT) = **3 RTT = 240 ms** (DNS alag).
8. 1460/1538 = 0.9493 -> **~949 Mbps**
9. (a) `ipconfig /flushdns`; (b) `netstat -ano | findstr :443`; (c) `arp -a`
10. `sudo ss -tulnp`

---

## 14. Common Mistakes & Confusions

1. **Ping fail = host down** maan lena. ICMP block ho sakta hai.
2. **Traceroute `* * *` = path toota** sochna. Sirf us hop ne reply nahi diya.
3. **IP se chale, naam se na chale** = network problem samajhna. Ye **DNS** problem hai.
4. **169.254.x.x ko normal IP** maanna. APIPA = DHCP fail.
5. **`netstat` sirf Windows** samajhna. Linux par `ss` modern hai.
6. **`ipconfig` Linux par** try karna. Linux: `ip addr` / `ifconfig`.
7. **Capture filter aur display filter same** samajhna.
8. **Wireshark HTTPS ka content** padh lega sochna. Encrypted dikhta hai.
9. **Wireshark mein absolute sequence numbers** hamesha. Default **relative.**
10. **Refused aur timed out same** bolna.
11. **traceroute har hop ko "problem" bata deta hai** sochna. High RTT sirf us router ke ICMP response ki slowness bhi ho sakti hai.
12. **Troubleshooting mein ek saath kai changes** karna. Ek-ek change karke test karo.
13. **Sirf "restart karo" jawab dena.** Interview mein **systematic layers** (IP -> gateway -> internet -> DNS -> app) batao.

---

## 15. Interview Corner

### Frequently Asked Questions

| # | Question | Kitna frequently? |
|---|---|---|
| 1 | "Internet kaam nahi kar raha": kaise troubleshoot karoge? | **Very frequent** |
| 2 | ping kaise kaam karta hai? Kya batata hai? | **Very frequent** |
| 3 | traceroute kaise kaam karta hai? | **Very frequent** |
| 4 | nslookup vs dig | Frequent |
| 5 | netstat/ss ka use | Frequent |
| 6 | ipconfig/ifconfig kya dikhata hai? | Frequent |
| 7 | Wireshark kya hai? Filters? | Frequent |
| 8 | Ping chalta hai par website nahi khulti: kyun? | Frequent |
| 9 | "Connection refused" vs "timed out" | Frequent |
| 10 | arp -a kya dikhata hai? | Sometimes |
| 11 | curl -v kya dikhata hai? | Sometimes |
| 12 | Path MTU kaise test karte hain? | Sometimes |
| 13 | Capture mein TCP handshake kaise pehchanoge? | Sometimes |
| 14 | Kaunsa port kaun use kar raha hai kaise dekhein? | Sometimes |

### Model Answers

**Q1. Internet kaam nahi kar raha, kaise troubleshoot karoge?**
"Pehle scope dekhta hoon, sirf mera device ya sab devices. Phir physical aur Wi-Fi connection check karta hoon. ipconfig se dekhta hoon ki valid IP, mask, gateway aur DNS mile hain ya nahi; 169.254 matlab DHCP fail. Phir bottom-up ping karta hoon: loopback, apna IP, default gateway. Gateway fail ho to local LAN ya router problem. Gateway chale par 8.8.8.8 fail ho to ISP ya WAN problem, aur traceroute se dekhta hoon kahan ruk raha hai. 8.8.8.8 chale par naam fail ho to DNS problem, nslookup se confirm karke DNS server badalta hoon ya cache flush karta hoon. Agar ping sab chale par browser na khule to proxy, certificate, firewall ya browser ki problem. Slow ho to packet loss, jitter, Wi-Fi interference aur speed test dekhta hoon. Har step mein ek change karke test karta hoon."

**Q2. ping?**
"Ping ICMP Echo Request bhejta hai aur Echo Reply ka wait karta hai, isse reachability, RTT, packet loss aur TTL se hop estimate milta hai. Ye Network layer ka test hai, par agar firewall ICMP block kare to ping fail ho sakta hai bhale hi host up ho."

**Q3. traceroute?**
"Traceroute TTL 1 se shuru karke badhata jaata hai. Har router TTL 0 hone par packet drop karke ICMP Time Exceeded bhejta hai, jisse us hop ka IP aur RTT pata chalta hai. Destination tak pahunchne par Windows mein Echo Reply aur Linux ke default UDP mode mein Port Unreachable milta hai."

**Q4. nslookup vs dig?**
"Dono DNS query tools hain. nslookup simple aur Windows par available hai. dig Linux par zyada detailed output deta hai, jaise flags, TTL, query time, aur options jaise +trace aur +short, scripting ke liye behtar."

**Q5. netstat/ss?**
"Ye open connections, listening ports aur unki state dikhate hain. netstat -ano mein process ID bhi milta hai. ss modern Linux alternative hai, jaise ss -tulnp. Isse port conflict, unknown outbound connections aur SYN_RECV ya CLOSE_WAIT jaisi states dikhti hain."

**Q6. ipconfig/ifconfig?**
"Ye interface ka IP, subnet mask, default gateway, DNS servers, MAC address aur DHCP lease dikhate hain. ipconfig /release aur /renew DHCP IP refresh karte hain, aur /flushdns DNS cache clear karta hai."

**Q7. Wireshark?**
"Wireshark packet analyzer hai jo interface se packets capture karke layer-wise decode karta hai. Capture filter capture ke time par traffic limit karta hai, display filter capture ke baad dikhane ke liye. Jaise ip.addr, tcp.port, dns, aur tcp.analysis.retransmission. Isse handshake, retransmissions, DNS delays aur resets diagnose karte hain."

**Q8. Ping chale par website nahi khule?**
"Ping ICMP network layer ka test hai, jabki website HTTP ya HTTPS par DNS, TCP aur TLS par depend karti hai. Wajah ho sakti hai DNS problem, port 80 ya 443 firewall block, proxy settings, galat system time se certificate error, ya server par service down. curl -v aur nslookup se dekhte hain."

**Q9. Refused vs timed out?**
"Refused ka matlab host reachable hai par us port par koi service nahi, to RST aata hai. Timed out ka matlab koi jawab hi nahi aaya, jaise firewall packets drop kar raha hai ya host ya route down hai."

**Q10. arp -a?**
"Ye local ARP cache dikhata hai, yaani IP se MAC mappings. Isse gateway ka MAC verify, duplicate IP ya ARP spoofing ka shak, aur local reachability check hoti hai."

**Q11. curl -v?**
"Ye request ka poora process dikhata hai: DNS resolve, TCP connect, TLS handshake aur certificate, bheje gaye request headers aur server ke response headers. Application layer debugging ke liye bahut useful hai."

**Q12. Path MTU test?**
"Don't-fragment flag ke saath alag-alag size ke ping bhejte hain, jaise Windows par ping -f -l 1472. Max payload MTU minus 28 hota hai; Ethernet par 1472. Isse bada size fail ho to path MTU chhota hai."

**Q13. Capture mein handshake?**
"Filter lagate hain tcp.flags.syn == 1. Teen packets dikhte hain: SYN, SYN-ACK, ACK, aur SYN se SYN-ACK ka time ek RTT hota hai."

**Q14. Port ka process?**
"Windows par netstat -ano | findstr :PORT se PID milta hai aur tasklist se process. Linux par ss -tulnp ya lsof -i :PORT."

### Cross-question Traps

1. **"Ping 8.8.8.8 chala to Internet theek hai?"** Trap. **Sahi:** IP connectivity theek hai, par DNS ya application layer par problem ho sakti hai.
2. **"Traceroute mein ek hop par 500 ms aa gaya, wahi problem hai?"** **Sahi:** Zaroori nahi; agar aage ke hops mein kam ho gaya to wo router sirf ICMP reply mein slow tha; loss/latency jo aage tak jaati hai wahi asli.
3. **"DHCP se IP mila to Internet chalega hi?"** **Sahi:** Nahi, gateway, DNS, ISP link aur firewall bhi chahiye.
4. **"Wireshark se HTTPS password dekh sakte hain?"** **Sahi:** Normally nahi, TLS encrypted hai (jab tak session keys na hon).
5. **"Windows ka tracert aur Linux ka traceroute same packets bhejte hain?"** **Sahi:** Nahi; Windows ICMP, Linux default UDP.

---

## 16. MCQ Practice

**Q1.** ping kaun sa protocol use karta hai?
(a) TCP (b) UDP (c) ICMP (d) ARP
**Ans: (c).**

**Q2.** Windows mein route trace command?
(a) traceroute (b) tracert (c) pathfind (d) route -t
**Ans: (b).**

**Q3.** DHCP fail hone par Windows ka IP?
(a) 127.0.0.1 (b) 169.254.x.x (c) 192.168.0.1 (d) 10.0.0.1
**Ans: (b).**

**Q4.** DNS cache clear karne ka Windows command?
(a) ipconfig /renew (b) ipconfig /flushdns (c) netstat -d (d) arp -d
**Ans: (b).**

**Q5.** ARP cache dekhne ka command?
(a) arp -a (b) netstat -r (c) route print (d) nslookup
**Ans: (a).**

**Q6.** Listening ports ke saath process Linux par?
(a) ss -tulnp (b) ping -p (c) ipconfig /all (d) tracert
**Ans: (a).**

**Q7.** Ping reply TTL = 118, initial 128. Hops?
(a) 8 (b) 10 (c) 118 (d) 128
**Ans: (b).**

**Q8.** Ethernet par DF ping ka max payload?
(a) 1500 (b) 1480 (c) 1472 (d) 1460
**Ans: (c).**

**Q9.** `* * *` traceroute mein kya dikhata hai?
(a) Path toota (b) Us hop se reply nahi aaya (c) Destination reached (d) Loop
**Ans: (b).**

**Q10.** IP se ping ho par naam se na ho:
(a) Cable fault (b) DNS problem (c) NIC down (d) DHCP fail
**Ans: (b).**

**Q11.** Wireshark ka display filter for DNS?
(a) port 53 (b) dns (c) tcp.dns (d) udp == dns
**Ans: (b).** (`port 53` capture filter hai.)

**Q12.** TCP SYN packets filter?
(a) tcp.flags.syn == 1 && tcp.flags.ack == 0 (b) tcp.syn (c) syn == true (d) ip.syn
**Ans: (a).**

**Q13.** "Connection refused" ka matlab?
(a) Host down (b) Host reachable, port band (c) DNS fail (d) Firewall drop
**Ans: (b).**

**Q14.** Kaunsa command routing table dikhata hai?
(a) route print (b) arp -a (c) nslookup (d) ping
**Ans: (a).**

**Q15.** Capture filter ka syntax kaisa hai?
(a) BPF (jaise `port 80`) (b) Wireshark display syntax (c) SQL (d) Regex
**Ans: (a).**

**Q16.** curl se sirf headers?
(a) curl -v (b) curl -I (c) curl -o (d) curl -L
**Ans: (b).**

**Q17.** Linux par `ipconfig` ka equivalent?
(a) ip addr (b) tracert (c) netstat -r (d) hostname
**Ans: (a).**

**Q18.** Windows ping default kitne packets?
(a) 1 (b) 4 (c) 10 (d) Continuous
**Ans: (b).**

**Q19.** SYN se SYN-ACK ka time kya hai?
(a) Handshake ka ek RTT (b) DNS time (c) TLS time (d) Jitter
**Ans: (a).**

**Q20.** Default gateway galat subnet mein ho to?
(a) Internet chalega (b) Host gateway tak nahi pahunchega (c) DNS fail (d) APIPA
**Ans: (b).**

---

## 17. Quick Revision Cheat-Sheet

- **ping** (ICMP echo): reachability, RTT, loss, TTL. Sequence: **127.0.0.1 -> apna IP -> gateway -> 8.8.8.8 -> google.com.** Timeout != host down. DF ping: **payload = MTU - 28** (1472).
- **traceroute/tracert:** TTL 1, 2, 3...; ICMP Time Exceeded; Windows ICMP, Linux UDP; `* * *` = reply nahi. `mtr`/`pathping` loss stats.
- **nslookup/dig:** DNS test; `dig +trace`, `+short`, `@server`; **NXDOMAIN / SERVFAIL / timeout.** IP se ping ok + naam fail = DNS.
- **ipconfig /all** (IP, mask, gateway, DNS, MAC, lease), `/release`, `/renew`, `/flushdns`; Linux `ip addr`, `ip route`. **169.254 = APIPA.**
- **netstat -ano / ss -tulnp:** connections, listening ports, PID; states (SYN_SENT stuck, many SYN_RECV, CLOSE_WAIT). **arp -a:** IP-MAC cache. **route print / ip route.**
- **curl:** `-I` headers, `-v` DNS/TCP/TLS/HTTP, `-L`, `-w` timing (DNS, TCP, TLS, TTFB). `nc -vz host port`.
- **Wireshark:** 3 panes; **capture filter (BPF) vs display filter**; `ip.addr`, `tcp.port`, `dns`, `tcp.flags.syn==1`, `tcp.analysis.retransmission`; Follow TCP Stream; HTTPS encrypted; RTT = SYN -> SYN-ACK.
- **Troubleshooting flow:** scope -> physical/Wi-Fi -> IP config -> gateway -> 8.8.8.8 (WAN) -> DNS -> app/proxy/cert -> slow (loss/jitter). **Refused** = port closed (RST), **timed out** = dropped, **unreachable** = ICMP type 3. Ek time par ek change.

---

> **Part 11 complete.** Next: **Part 12: Placement Preparation Pack** (3 parts: **12A** top 50 interview Q&A + scenario questions + commonly confused concepts; **12B** 40-50 MCQs + formula/numerical cheat-sheet; **12C** 2-week revision plan + answer-structuring tips). Bolo **"next"**.
