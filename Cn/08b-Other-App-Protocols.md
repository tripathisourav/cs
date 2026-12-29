# Part 8B: Application Layer II (FTP, Email, SSH, SNMP, WebSockets, REST, CDN, Proxy, Load Balancer, Caching)

> Computer Networks for Placements | Hinglish notes | Part 8B of 18
> Is part mein: FTP/TFTP, email protocols (SMTP, POP3, IMAP, MIME), Telnet vs SSH, SNMP, WebSockets, REST API basics, CDN, proxy vs reverse proxy, load balancer, web caching, aur "email bhejne par kya hota hai" ka poora flow.
> Chhote related topics hain, isliye **lighter structure**: har topic mein definition, analogy, kaise kaam karta hai, comparison, aur end mein ek saath numericals, mistakes, interview Q&A, MCQs.
> Pichhla part (8A): DNS, HTTP, HTTPS. Next (9): Network Security.

---

## 1. FTP (File Transfer Protocol)

### 1.1 Ye kya hai?
**FTP** ek application layer protocol hai jo **client aur server ke beech files upload/download** karta hai. **TCP** par chalta hai. Khaas baat: FTP **do alag TCP connections** use karta hai.

### 1.2 Analogy
**Reception (control) + godown (data):** Aap reception se baat karte ho ("mujhe file X chahiye", **control connection**), aur saaman ek alag **godown ke darwaze** (**data connection**) se aata hai.

### 1.3 Do connections (BAHUT puchha jaata hai)

| Connection | Port | Kaam | Lifetime |
|---|---|---|---|
| **Control connection** | **21** | Commands aur replies (USER, PASS, LIST, RETR...) | **Poore session** tak persistent |
| **Data connection** | **20** (active mode mein server ka source port) | Actual **file / directory listing** ka transfer | **Har file transfer ke liye naya**, transfer ke baad band |

- Isko **"out-of-band control"** kehte hain: control info (commands) data se **alag channel** par jaati hai. (HTTP mein dono ek hi connection mein hote hain, "in-band".)
- FTP **stateful** hai: server **user ki state** (login, current directory) session mein yaad rakhta hai.

### 1.4 Active mode vs Passive mode

```
ACTIVE MODE (server data connection shuru karta hai)
 Client                                  Server
   |--- control (client:N -> server:21) ---->|
   |--- PORT ip,port (client ka data port) ->|   "Mujhe yahan data bhejo"
   |<-- data (server:20 -> client:port) -----|   SERVER connect karta hai client par

PASSIVE MODE (client data connection shuru karta hai)
   |--- control (client:N -> server:21) ---->|
   |--- PASV ------------------------------->|
   |<-- 227 (server ka ip, random high port)-|
   |--- data (client:M -> server:random) --->|   CLIENT connect karta hai server par
```

| Point | Active | Passive |
|---|---|---|
| Data connection kaun shuru kare | **Server** (port 20 se client ke port par) | **Client** (server ke random port par) |
| Client firewall/NAT | **Problem** (bahar se aane wala connection block) | **Friendly** (client hi connect karta hai) |
| Server firewall | Aasaan (port 20 outbound) | Random high ports kholne padte hain |
| Aaj use | Kam | **Zyada common** |

### 1.5 FTP commands aur reply codes

| Command | Kaam | | Reply code | Matlab |
|---|---|---|---|---|
| USER / PASS | Username / password | | **220** | Service ready |
| LIST / NLST | Directory listing | | **331** | Username OK, password chahiye |
| **RETR** file | **Download** | | **230** | Login success |
| **STOR** file | **Upload** | | 150 | Data connection khul raha hai |
| CWD / PWD | Directory badalna / dikhana | | **226** | Transfer complete |
| TYPE A / I | ASCII / Binary mode | | **530** | Login nahi hua |
| PORT / PASV | Active / Passive data | | **550** | File nahi mili / permission nahi |
| QUIT | Session band | | 221 | Goodbye |

### 1.6 Security aur variants
- **FTP plaintext** hai (username/password bhi), **sniffing** ka khatra. **Anonymous FTP** (`anonymous` user) public files ke liye.
- **FTPS** = FTP + **TLS/SSL** (ports 21 explicit / 990 implicit). **SFTP** = **SSH File Transfer Protocol** (port **22**, **FTP se bilkul alag protocol**, SSH ke upar). Dono ko confuse mat karo.
- **TFTP (Trivial FTP):** **UDP port 69**, **bahut simple**, **no authentication**, chhoti files, **stop-and-wait**; use: network boot (PXE), router/switch ka firmware/config transfer.

---

## 2. Email: SMTP, POP3, IMAP

### 2.1 Email ka architecture

```
 Alice (MUA)            Alice ka mail server        Bob ka mail server         Bob (MUA)
 (Outlook/Gmail app)       (MTA)                       (MTA + MDA)             (Outlook/webmail)
      |                      |                             |                       |
      |--- SMTP (submit) --->|                             |                       |
      |      (587)           |--- DNS MX lookup (bob ka    |                       |
      |                      |    domain) -------------->  |                       |
      |                      |--- SMTP (relay, port 25) -->|                       |
      |                      |                             |  mailbox mein store   |
      |                      |                             |<-- POP3 / IMAP / HTTP |
      |                      |                             |    (bob padhta hai) --|
```

| Term | Full form | Kaam |
|---|---|---|
| **MUA** | Mail User Agent | User ka email client (Outlook, Thunderbird, Gmail app) |
| **MSA** | Mail Submission Agent | Client se mail receive (port 587, authentication) |
| **MTA** | Mail Transfer Agent | Servers ke beech mail **forward/relay** (Postfix, Exchange) |
| **MDA** | Mail Delivery Agent | Mail ko **user ke mailbox** mein deliver |

> **Yaad rakho:** **SMTP = bhejne ka protocol (push)**, **POP3/IMAP = padhne/retrieve karne ke protocol (pull).** Alag-alag kaam.

### 2.2 SMTP (Simple Mail Transfer Protocol)

**Ye kya hai?** **Email bhejne** (client se server, aur server se server) ka protocol. **TCP**, **push** based (sender seedha receiver server ko data "push" karta hai).

**Ports:**
| Port | Use |
|---|---|
| **25** | **Server-to-server (relay)** (ISPs aksar client ke liye block karte hain) |
| **587** | **Message Submission** (client se server, **authentication + STARTTLS**) |
| **465** | SMTPS (implicit TLS) |

**Kaise kaam karta hai (sample dialog):**
```
S: 220 mail.example.com ESMTP ready
C: EHLO client.example.org               <- greet (HELO purana, EHLO extended)
S: 250-mail.example.com Hello
S: 250 STARTTLS
C: MAIL FROM:<alice@example.org>         <- sender (envelope)
S: 250 OK
C: RCPT TO:<bob@example.com>             <- receiver (envelope)
S: 250 OK
C: DATA                                  <- ab message aa raha hai
S: 354 End data with <CR><LF>.<CR><LF>
C: From: Alice <alice@example.org>       <- message headers
C: To: Bob <bob@example.com>
C: Subject: Hello
C:                                       <- blank line (headers khatam)
C: Hi Bob, ye ek test mail hai.
C: .                                     <- sirf ek dot = message khatam
S: 250 OK, queued
C: QUIT
S: 221 Bye
```

**Reply codes:** **220** ready, **250** OK, **354** data bhejo, **221** closing, **421** service unavailable, **450** mailbox busy (temporary), **550** mailbox nahi mila/rejected (permanent).

**Khaas baatein:**
- SMTP **commands ASCII**, aur **message body bhi originally 7-bit ASCII.** Attachments/non-ASCII ke liye **MIME.**
- **Persistent connection:** ek TCP connection par kai messages.
- **Envelope vs Header:** `MAIL FROM` / `RCPT TO` (**envelope**, delivery ke liye) aur `From:` / `To:` (**message header**, display ke liye) alag ho sakte hain (BCC, spoofing isi se).
- **Receiver ka server dhundna:** Domain ka **MX record (DNS)** dekhte hain (kam priority number = pehle).
- Agar destination server down ho to sender ka MTA **retry** karta hai (queue mein rakhta hai).

### 2.3 MIME (Multipurpose Internet Mail Extensions)
- SMTP sirf ASCII text ke liye bana tha. **MIME** non-text data (attachments, images, non-English text) ko **ASCII mein encode** karke bhejne ka tareeka deta hai.
- Headers: `MIME-Version`, `Content-Type` (e.g., `multipart/mixed`, `image/jpeg`), `Content-Transfer-Encoding` (**Base64**, quoted-printable).
- **Base64:** har 3 bytes -> 4 ASCII characters, isliye size **~ 4/3 (~33%) badh jaata hai.**

### 2.4 Email security basics (naam + ek line)
| Technology | Kaam |
|---|---|
| **STARTTLS / TLS** | Email transport encrypt |
| **SPF** | DNS TXT record: domain ki taraf se **kaun se IPs mail bhej sakte hain** |
| **DKIM** | Mail par **digital signature** (public key DNS mein), tampering/spoofing check |
| **DMARC** | SPF/DKIM fail hone par **kya karna hai** (reject/quarantine) policy |

### 2.5 POP3 (Post Office Protocol v3)
- **Mail retrieve** karne ka simple protocol. **TCP 110** (secure: **995 POP3S**).
- Default: mail **server se client par download karke server se delete** ho jaata hai (option se copy server par chhod sakte ho). Isliye **ek device** ke liye theek.
- **Stateless across sessions:** folders/flags ka concept nahi, server sirf ek inbox rakhta hai.
- **States:** Authorization (`USER`, `PASS`) -> Transaction (`STAT`, `LIST`, `RETR`, `DELE`) -> Update (`QUIT`).
- **Replies:** `+OK` / `-ERR`.

```
S: +OK POP3 server ready
C: USER bob
S: +OK
C: PASS ******
S: +OK Logged in
C: STAT
S: +OK 2 3200        (2 messages, 3200 bytes)
C: RETR 1            (message 1 download)
S: +OK ... (message)
C: DELE 1
C: QUIT
```

### 2.6 IMAP (Internet Message Access Protocol)
- **Mail server par hi rehta hai**, client **sync/view** karta hai. **TCP 143** (secure: **993 IMAPS**).
- **Folders (Inbox, Sent, custom), flags (read/unread, deleted), server-side search, partial fetch** (sirf header ya attachment baad mein).
- **Multiple devices** (phone + laptop + webmail) par **same mailbox sync** rehta hai.
- Server par zyada storage aur load, protocol complex.

### 2.6.1 Comparison: SMTP vs POP3 vs IMAP

| Point | SMTP | POP3 | IMAP |
|---|---|---|---|
| Kaam | **Bhejna** (send/relay) | **Download** karna | **Server par manage + sync** |
| Direction | Push | Pull | Pull |
| Port | 25 / 587 / 465 | **110** / 995 | **143** / 993 |
| Mail kahan rehta hai | In-transit | **Client par** (server se delete default) | **Server par** |
| Multi-device | - | **Nahi** (kharab) | **Haan** (best) |
| Folders | - | Nahi | **Haan** |
| Offline access | - | **Achha** (downloaded) | Cache se (client par) |
| Complexity | Medium | **Simple** | Complex |

> **Webmail (Gmail web):** Browser **HTTP/HTTPS** se mail padhta hai; peeche server SMTP se bhejta/receive karta hai.

### 2.7 Email bhejne par kya hota hai? (full flow, scenario question)
Alice (`alice@example.org`) ek mail bhejti hai Bob (`bob@example.com`) ko:
1. Alice **MUA** mein compose karke **Send** dabati hai.
2. MUA apne **outgoing mail server** (MSA/MTA) se **SMTP (587, TLS + login)** se connect hota hai aur mail submit karta hai.
3. Alice ka server **domain `example.com` ka MX record DNS se** nikalta hai (kam priority wala pehle).
4. Ye server **Bob ke mail server** se **SMTP (port 25)** se TCP connect karta hai aur mail relay karta hai (EHLO, MAIL FROM, RCPT TO, DATA...).
5. Bob ka server **SPF/DKIM/DMARC** check karta hai, spam filter lagata hai, phir **MDA** se **Bob ke mailbox** mein store karta hai. (Server down ho to sender retry karta hai.)
6. Bob apna email client kholta hai aur **IMAP (ya POP3, ya HTTPS webmail)** se mail retrieve karta hai.
- **Protocols:** DNS (MX), TCP, TLS, SMTP (send), IMAP/POP3 (read).

---

## 3. Telnet vs SSH

### 3.1 Ye kya hai?
Dono **remote login** protocols hain: kisi doosre computer/router/server ko **terminal (command line)** se door se control karna.

### 3.2 Telnet
- **TCP port 23.** **Sab kuch plaintext** (username, password, commands bhi). **Sniffing** se aasani se chori. **Purana, insecure**, aaj sirf legacy devices/lab mein.
- Useful trick: `telnet host 80` ya `nc` se **kisi port ke open hone ka test.**

### 3.3 SSH (Secure Shell)
- **TCP port 22.** **Encrypted (confidentiality + integrity)**, **strong authentication.**
- **Authentication:** **Password** ya **public-key (key pair)**. Public key server par `authorized_keys` mein, private key client ke paas. **Host key fingerprint** pehli baar verify hoti hai (`known_hosts`) taaki fake server na mile.
- **Features:** secure remote shell, **SCP/SFTP** (secure file transfer), **port forwarding / tunneling**, key-based automation (Git, servers).
- **Handshake (idea):** TCP -> version/algorithm negotiation -> **key exchange (Diffie-Hellman)** -> server host-key se **server authenticate** -> **user authenticate** -> encrypted session.

```
ssh user@192.168.1.10              (login)
ssh-keygen -t ed25519              (key pair banao)
scp file.txt user@host:/tmp/       (secure copy)
ssh -L 8080:localhost:80 user@host (local port forwarding / tunnel)
```

### 3.4 Telnet vs SSH

| Point | Telnet | SSH |
|---|---|---|
| Port | **23** | **22** |
| Security | **Plaintext (insecure)** | **Encrypted** |
| Authentication | Password (plaintext) | Password / **public key** |
| Integrity | Nahi | Haan |
| Extra features | - | **SCP/SFTP, tunneling, port forwarding** |
| Aaj use | Legacy / testing | **Standard** |

---

## 4. SNMP (Simple Network Management Protocol)

### 4.1 Ye kya hai?
**SNMP** network devices (routers, switches, servers, printers) ko **monitor aur manage** karne ka protocol hai (CPU, bandwidth, interface up/down, temperature, config).

### 4.2 Analogy
Ek **bade office ka CCTV/control room:** har device mein ek **sensor (agent)** lagi hai, control room (manager) usse **pooch sakta hai** ("status batao") ya sensor khud **alarm** bhejta hai.

### 4.3 Components

| Component | Kaam |
|---|---|
| **NMS / Manager** | Management station jo devices ko poochhta aur control karta hai (e.g., Zabbix, PRTG) |
| **Agent** | Device par chalne wala software jo info deta hai |
| **MIB (Management Information Base)** | Device ke **manageable objects ki hierarchical tree** (database) |
| **OID (Object Identifier)** | MIB ke har object ka unique number (e.g., `1.3.6.1.2.1.1.5.0` = sysName) |

### 4.4 Operations

| Operation | Kaam |
|---|---|
| **GET** | Ek object ki value maangna |
| **GETNEXT** | MIB tree mein **agla object** |
| **GETBULK** (v2c/v3) | Bahut saare objects ek saath |
| **SET** | Value badalna (config change) |
| **TRAP** | Agent **khud se (unsolicited)** manager ko alert bhejta hai (jaise link down) |
| **INFORM** | Trap jaisa, par **acknowledgement** maangta hai |

- **Ports:** **UDP 161** (agent requests sunta hai), **UDP 162** (manager traps sunta hai). **UDP** use hota hai (halka).
- **Polling (manager poochhe) vs Trap (agent bataye):** Polling regular data ke liye, trap turant events ke liye.

### 4.5 Versions

| Version | Security |
|---|---|
| **SNMPv1** | **Community string** (plaintext password jaisa, e.g., `public`) |
| **SNMPv2c** | Community string + GETBULK, better performance |
| **SNMPv3** | **Authentication + encryption** (user-based security). **Secure choice** |

> Default community strings (`public`/`private`) badalna zaroori hai (security).

---

## 5. WebSockets

### 5.1 Ye kya hai?
**WebSocket** ek protocol hai jo **ek hi TCP connection par full-duplex (dono taraf ek saath) persistent communication** deta hai. HTTP request-response mein server **khud se** client ko data nahi bhej sakta; WebSocket mein bhej sakta hai.

### 5.2 Analogy
HTTP = **har baar naya sawaal-jawab** (client sawaal puchhe tabhi jawab milta hai). WebSocket = **phone call chalu hai**, dono jab chahe bol sakte hain.

### 5.3 Kaise shuru hota hai? (HTTP upgrade handshake)
```
Client -> Server:
GET /chat HTTP/1.1
Host: example.com
Upgrade: websocket
Connection: Upgrade
Sec-WebSocket-Key: dGhlIHNhbXBsZSBub25jZQ==
Sec-WebSocket-Version: 13

Server -> Client:
HTTP/1.1 101 Switching Protocols
Upgrade: websocket
Connection: Upgrade
Sec-WebSocket-Accept: s3pPLMBiTxaQ9kYGzzhZRbK+xOo=
```
- **101 Switching Protocols** ke baad wahi TCP connection **WebSocket frames** (text/binary/ping/pong/close) ke liye use hoti hai.
- **URL:** `ws://` (port 80) aur **`wss://` (port 443, TLS)**.
- **Frame overhead bahut kam** (2-14 bytes header), HTTP headers (kai hundred bytes) har baar nahi bhejne padte.

### 5.4 Use cases
Chat apps, live scores/stock tickers, multiplayer games, collaborative editing, live notifications, IoT dashboards.

### 5.5 Real-time options ki comparison

| Technique | Kaise | Nuksan |
|---|---|---|
| **Polling** | Client har X sec mein request karta hai | Bekaar requests, delay, overhead |
| **Long polling** | Server request hold karke data aane par jawab deta hai | Har baar naya request, overhead |
| **SSE (Server-Sent Events)** | HTTP par **server -> client one-way** stream | Sirf one-way |
| **WebSocket** | **Full-duplex, persistent** | Stateful connections, scaling/load balancing thoda mushkil |

---

## 6. REST API (basics)

### 6.1 Ye kya hai?
**REST (Representational State Transfer)** ek **architectural style** hai (protocol nahi) web services/APIs design karne ka, jisme **resources** ko **URLs** se pehchana jaata hai aur **HTTP methods** se manipulate kiya jaata hai. Aam taur par data **JSON** mein.

### 6.2 Analogy
**Library:** Har kitaab (resource) ka ek unique catalogue number (URL). Aap librarian se kehte ho "kitaab 42 dikhao" (GET), "nayi kitaab add karo" (POST), "kitaab 42 hatao" (DELETE).

### 6.3 REST ke principles (constraints)
1. **Client-Server** (alag ho kar independently evolve).
2. **Stateless:** **Har request mein sab zaroori info** (server client ki state store nahi karta).
3. **Cacheable:** Responses cacheable (ya nahi) batate hain.
4. **Uniform interface:** Resources URI se, standard methods, self-descriptive messages, (HATEOAS: links).
5. **Layered system:** Beech mein proxies/load balancers/CDN ho sakte hain.
6. (Optional) **Code on demand.**

### 6.4 Resources aur CRUD mapping

| Operation | HTTP method | URL example | Success code |
|---|---|---|---|
| **Create** | **POST** | `POST /api/users` | **201 Created** (+ `Location` header) |
| **Read (list)** | **GET** | `GET /api/users` | 200 OK |
| **Read (one)** | **GET** | `GET /api/users/42` | 200 OK |
| **Update (replace)** | **PUT** | `PUT /api/users/42` | 200 / 204 |
| **Update (partial)** | **PATCH** | `PATCH /api/users/42` | 200 / 204 |
| **Delete** | **DELETE** | `DELETE /api/users/42` | 204 No Content |

- **URL mein naam (noun) rakho**, action (verb) nahi: `/users` achha, `/getUsers` kharab.
- **Nested:** `/users/42/orders` (user 42 ke orders).
- Extras: **pagination** (`?page=2&limit=20`), **filtering** (`?status=active`), **versioning** (`/v1/users`), **rate limiting** (**429**).

**Example:**
```
GET /api/users/42 HTTP/1.1
Host: api.example.com
Accept: application/json
Authorization: Bearer <token>

HTTP/1.1 200 OK
Content-Type: application/json

{"id": 42, "name": "Amit", "email": "amit@example.com"}
```

**Python (requests):**
```python
import requests

r = requests.get("https://api.example.com/users/42",
                 headers={"Accept": "application/json"}, timeout=5)
print(r.status_code, r.json())                      # 200 {'id': 42, ...}

r = requests.post("https://api.example.com/users",
                  json={"name": "Amit"}, timeout=5)  # naya user (JSON body)
print(r.status_code, r.headers.get("Location"))      # 201 /users/43
```

### 6.5 REST API authentication (naam)
**API key**, **Basic auth**, **Bearer token / JWT**, **OAuth 2.0** (third-party access delegation, "Login with Google").

### 6.6 REST vs SOAP

| Point | REST | SOAP |
|---|---|---|
| Type | Architectural style | **Protocol** (strict standard) |
| Format | **JSON** (aksar), XML, etc. | **XML only** |
| Transport | **HTTP** (mostly) | HTTP, SMTP, etc. |
| Weight | **Halka, fast** | Heavy |
| Standards | Flexible | Strict (WSDL, WS-Security) |
| Use | Modern web/mobile APIs | Enterprise, banking (formal contracts) |

(REST ke alternatives: **GraphQL** (client exact fields maangta hai), **gRPC** (binary, fast).)

---

## 7. CDN (Content Delivery Network)

### 7.1 Ye kya hai?
**CDN** duniya bhar mein phaile **edge servers (PoPs)** ka network hai jo **content (images, videos, JS/CSS, static pages) ki copies user ke paas** se serve karta hai.

### 7.2 Analogy
Ek bade publisher ka **ek hi godown Mumbai mein** ho aur Delhi, Chennai, Kolkata sabhi wahan se kitaab mangayein to deri hogi. CDN = **har shehar mein local dukaan (edge)** jahan kitaabon ki copy rakhi hai.

### 7.3 Kyun zaroori hai?
- **Kam latency:** User ke paas se content (distance kam = propagation delay kam).
- **Origin par load kam:** Zyada requests edge hi sambhal leta hai.
- **Scalability aur availability:** Traffic spikes handle, ek edge fail to doosra.
- **DDoS absorption**, **TLS termination**, compression.

### 7.4 Kaise kaam karta hai?
1. Website ka content **CDN ke through** serve hone ke liye set hota hai (DNS mein `www.site.com` **CNAME** -> CDN domain).
2. User `www.site.com` resolve karta hai -> **CDN ka DNS** user ki location/latency dekh kar **sabse paas wale edge server ka IP** deta hai (ya **anycast** se nearest edge milta hai).
3. User edge se connect hota hai:
   - **Cache hit:** Edge ke paas copy hai -> **turant jawab.**
   - **Cache miss:** Edge **origin server** se laata hai, **cache karta hai** (Cache-Control/TTL ke hisaab se), aur user ko deta hai.
4. Agle users ko cache se.

```
 User (Delhi) ---> [Edge: Delhi] --(miss)--> [Origin: Mumbai/US]
 User (Delhi) ---> [Edge: Delhi] (hit! turant)
```

| Point | Detail |
|---|---|
| **Pull CDN** | Edge pehli request par origin se khud laata hai (common) |
| **Push CDN** | Aap content pehle se edge par upload karte ho |
| **Cache invalidation / purge** | Content badalne par edge se purani copy hatana |
| **Best for** | **Static content**, video streaming; dynamic/personalized content kam cacheable |
| **Examples** | Cloudflare, Akamai, Amazon CloudFront, Fastly |

---

## 8. Proxy vs Reverse Proxy

### 8.1 Forward Proxy (normal "proxy")
- **Clients ki taraf** baitha hai. Client ki requests **internet par proxy ke naam se** jaati hain (**client ki identity chhup jaati hai**).
- **Use:** Content filtering (office/school), **caching**, anonymity, access control/logging, geo-restriction bypass.
- Client ko **configure** karna padta hai (explicit), ya **transparent proxy** (bina config network interception se).

### 8.2 Reverse Proxy
- **Servers ki taraf** baitha hai. Internet ke clients **reverse proxy se baat karte hain**, wo peeche ke real servers ko forward karta hai (**server ki identity chhup jaati hai**).
- **Use:** **Load balancing**, **SSL/TLS termination**, caching, compression, **security (WAF, DDoS)**, ek URL ke peeche kai microservices.
- **Examples:** Nginx, HAProxy, Cloudflare, AWS ALB.

```
FORWARD PROXY:   [Client] ---> [Proxy] ---> Internet ---> [Server]
                 (proxy client ke behalf mein)

REVERSE PROXY:   [Client] ---> Internet ---> [Reverse Proxy] ---> [Server A / B / C]
                 (proxy servers ke behalf mein)
```

| Point | Forward Proxy | Reverse Proxy |
|---|---|---|
| Kiski taraf | **Client** | **Server** |
| Kise chhupata hai | **Client ki identity** | **Server ki identity/structure** |
| Kaun configure karta hai | Client/network admin | Server side admin |
| Main use | Filtering, anonymity, caching | **Load balancing, SSL, security, caching** |
| Example | Office proxy, VPN-jaisa, Squid | Nginx, HAProxy, Cloudflare |

> **SOCKS proxy:** Lower level (TCP/UDP level), kisi bhi protocol ke liye; HTTP proxy sirf HTTP.

---

## 9. Load Balancer

### 9.1 Ye kya hai?
**Load balancer** incoming traffic ko **kai servers mein baant deta hai** taaki **koi ek server overload na ho**, aur **high availability** ho.

### 9.2 Analogy
**Bank mein token system:** Ek hi counter par bheed nahi, manager (load balancer) customers ko **khaali counter** par bhejta hai.

### 9.3 Faayde
Performance (load baanta), **high availability** (ek server fail to baaki), **scalability** (servers add karo), **health checks** (dead server ko traffic nahi), maintenance bina downtime.

### 9.4 L4 vs L7 Load Balancer

| Point | **Layer 4** (Transport) | **Layer 7** (Application) |
|---|---|---|
| Kya dekhta hai | **IP + port (TCP/UDP)** | **HTTP URL, headers, cookies, content** |
| Decision | Connection level (packet ke content nahi dekhta) | **Content-based routing** (`/api` -> API servers, `/images` -> image servers) |
| Speed | **Zyada fast, halka** | Thoda slow (zyada processing) |
| Extras | Basic | **SSL termination, caching, cookie stickiness, rewrites, WAF** |
| Example | AWS NLB, HAProxy (TCP mode) | AWS ALB, Nginx, HAProxy (HTTP) |

### 9.5 Load balancing algorithms

| Algorithm | Kaise | Kab |
|---|---|---|
| **Round Robin** | Baari-baari se: S1, S2, S3, S1... | Servers barabar capacity ke |
| **Weighted Round Robin** | Capacity ke hisaab se weight (zyada weight = zyada requests) | Servers ki capacity alag |
| **Least Connections** | Jis server par **sabse kam active connections** | Requests ka duration alag-alag |
| **Weighted Least Connections** | Connections / weight | Mix |
| **IP Hash** | `hash(client IP) mod N` -> ek client hamesha **same server** | **Sticky/persistence** chahiye |
| **Least Response Time** | Sabse tez jawab dene wala | Performance-focused |
| **Random** | Random choice | Simple |

- **Session persistence (sticky sessions):** Ek user ki saari requests **same server** par (cookie ya IP hash se), agar server session store karta ho. (Behtar: sessions ko **shared store (Redis)** mein rakho.)
- **Health checks:** LB periodically servers ko ping/HTTP check karta hai, fail server ko pool se hata deta hai.
- **LB khud single point of failure** na ho: **active-passive / active-active LB pair.**
- **Global Server Load Balancing (GSLB):** DNS-based, alag data centers/regions mein traffic baantna.

> **Load balancer vs reverse proxy:** Load balancing ek **function** hai; **reverse proxy** ek **role** hai jo aksar load balancing (aur SSL, caching) karta hai. Practically ek hi device (Nginx) dono kar sakta hai.

---

## 10. Web Caching

### 10.1 Ye kya hai?
**Web cache** (proxy cache) HTTP objects ki **copies store** karta hai taaki **same object dobara maangne par origin server tak na jaana pade.**

### 10.2 Cache ke levels
**Browser cache** (aapke device par) -> **Proxy cache** (office/ISP) -> **CDN/Reverse proxy cache** (edge) -> **Origin server.**

### 10.3 Kaise kaam karta hai
1. Client request cache ko jaati hai.
2. **Cache hit:** Fresh copy hai -> **turant jawab** (origin tak nahi).
3. **Cache miss:** Origin se laao, **store** karo (Cache-Control rules ke hisaab se), client ko do.
4. **Validation (conditional GET):** Purani copy ho to `If-Modified-Since` / `If-None-Match (ETag)` se origin se poocho. **304 Not Modified** aaye to wahi copy use (bandwidth bachti hai).
- **Headers:** `Cache-Control: max-age=3600, public/private, no-cache, no-store`, `ETag`, `Last-Modified`, `Expires`.

### 10.4 Faayde
**Response time kam**, **access link/bandwidth par traffic kam**, **origin server par load kam**, kam cost.

### 10.5 Hit ratio ka asar
```
Average delay = h x (hit delay) + (1 - h) x (miss delay)        h = cache hit ratio
Access link traffic = (1 - h) x (total request traffic)
```

---

## 11. Numericals (Solved)

### Numerical 1: FTP connections ki ginti
**Q.** Ek FTP session mein client 3 files download karta hai (har file ke liye naya data connection). Kul kitne TCP connections?

**Solution:**
- **Control connection:** 1 (poore session ki)
- **Data connections:** har file ke liye 1 -> 3
- **Total = 1 + 3 = 4 TCP connections** (data connection ek-ek karke ya saath mein, par 3 alag).

### Numerical 2: Base64 se email size
**Q.** 3,000,000 bytes ka attachment MIME Base64 se bheja. Encoded size?

**Solution:**
- Base64: 3 bytes -> 4 characters, so size x 4/3.
- 3,000,000 x 4/3 = **4,000,000 bytes (~33% badhna).**
- (Real MIME mein har 76 characters ke baad CRLF line break bhi lagta hai, isse ~2.6% aur badhta hai, ~4.1 MB, par exam mein aksar 4/3 hi poocha jaata hai.)

### Numerical 3: Web cache: link utilization
**Q.** Institution ka access link **15 Mbps**, LAN **100 Mbps**. Request rate = 15 requests/s, average object = 1 Mbit. (a) Cache ke bina access link aur LAN utilization? (b) Cache hit ratio 0.4 ho to?

**Solution:**
- Total traffic = 15 x 1 Mbit = **15 Mbps**.
- (a) Access link utilization = 15 / 15 = **100%** (bahut zyada delay, queue badhta hai). LAN = 15 / 100 = **15%**.
- (b) Miss rate = 0.6 -> access link traffic = 0.6 x 15 = **9 Mbps**; utilization = 9 / 15 = **60%** (delay bahut kam). LAN traffic wahi 15 Mbps (15%) kyunki cache aur clients LAN par hain.

### Numerical 4: Average delay with cache
**Q.** Hit par delay 10 ms, miss par 1 s (1000 ms). Hit ratio 0.4. Average delay?

**Solution:**
- Avg = 0.4 x 10 + 0.6 x 1000 = 4 + 600 = **604 ms**
- Hit ratio 0.8 hota to: 0.8 x 10 + 0.2 x 1000 = 8 + 200 = **208 ms.**

### Numerical 5: CDN latency (RTT model)
**Q.** Page 3 RTT leta hai (handshake + request/response). Origin se RTT = 200 ms, CDN edge se RTT = 20 ms. Time (a) origin se, (b) edge se?

**Solution:**
- (a) 3 x 200 = **600 ms**
- (b) 3 x 20 = **60 ms** (10 guna tez)

### Numerical 6: Load balancer algorithms
**Q.** (a) 10 requests 3 servers par Round Robin: kitne kis par? (b) Weights 3:2:1 par 12 requests? (c) Active connections: S1 = 5, S2 = 3, S3 = 7. Least connections se naya request kis par? (d) IP hash = last octet mod 3: client `192.168.1.10`, `.11`, `.12` kis server index par?

**Solution:**
- (a) 1, 2, 3, 1, 2, 3, 1, 2, 3, 1 -> **S1 = 4, S2 = 3, S3 = 3**
- (b) Total weight = 6; 12 requests: **S1 = 12 x 3/6 = 6, S2 = 4, S3 = 2**
- (c) **S2** (3 connections, sabse kam)
- (d) 10 mod 3 = **1**, 11 mod 3 = **2**, 12 mod 3 = **0** -> indices 1, 2, 0.

### Numerical 7: Availability with load balancer
**Q.** Har server ki availability 99% (0.99). Do servers load balanced (koi bhi ek chal jaye to service up). Combined availability?

**Solution:**
- Dono down hone ki probability = 0.01 x 0.01 = 0.0001
- Availability = 1 - 0.0001 = **0.9999 = 99.99%** (ek server 99% -> 99.99%).

### Numerical 8: Polling vs WebSocket overhead
**Q.** Assume karo har HTTP request-response mein headers ~800 bytes (request) + ~800 bytes (response). Client har 1 s mein poll karta hai, 60 s ke liye. WebSocket mein 60 messages, har ek frame overhead ~6 bytes. Header overhead compare karo.

**Solution:**
- Polling: 60 x (800 + 800) = 60 x 1600 = **96,000 bytes** (sirf headers)
- WebSocket: 60 x 6 = **360 bytes** (handshake ek baar ~ 1 KB alag)
- WebSocket overhead bahut kam (approx. numbers, real headers alag ho sakte hain).

### Practice Problems (answers neeche)

1. FTP: client 5 files upload karta hai (har ke liye naya data connection). Kul connections?
2. 6 MB attachment Base64 mein kitna? (4/3)
3. Cache hit ratio 0.7, hit delay 5 ms, miss delay 200 ms. Average delay?
4. Access link 20 Mbps, traffic 20 Mbps (no cache). Hit ratio 0.5 se utilization?
5. 14 requests, 3 servers, round robin. Distribution?
6. Weights S1:S2 = 2:1, 9 requests. Kitne kis par?
7. 3 servers, har ek 95% available (parallel, koi ek bhi kaafi). Combined availability?
8. CDN: RTT origin 150 ms, edge 15 ms, 4 RTT page. Time dono?
9. SMTP command sequence ka sahi order?
10. POP3 vs IMAP: kaun sa multi-device ke liye behtar aur kyun?

**Answers:**
1. 1 control + 5 data = **6**
2. 6 x 4/3 = **8 MB**
3. 0.7 x 5 + 0.3 x 200 = 3.5 + 60 = **63.5 ms**
4. Miss = 0.5 -> 10 Mbps / 20 Mbps = **50%**
5. 1..14 round robin: S1 = 5, S2 = 5, S3 = 4 (positions 1,4,7,10,13 -> S1; 2,5,8,11,14 -> S2; 3,6,9,12 -> S3)
6. Total weight 3: S1 = 9 x 2/3 = **6**, S2 = **3**
7. Down prob = 0.05^3 = 0.000125 -> **99.9875%**
8. Origin 4 x 150 = **600 ms**; Edge 4 x 15 = **60 ms**
9. **EHLO -> MAIL FROM -> RCPT TO -> DATA -> (message + `.`) -> QUIT**
10. **IMAP**, kyunki mail server par rehta hai aur folders/flags sab devices par sync hote hain; POP3 download karke delete karta hai, to ek device tak limited.

---

## 12. Common Mistakes & Confusions

1. **FTP mein ek hi connection** maanna. **Do:** control (21) + data (20 / passive random).
2. **Active aur passive mein "kaun connect karta hai"** ulta karna. Active: **server** client par; Passive: **client** server par.
3. **SFTP = FTP over SSL** bolna. **SFTP SSH par chalta hai**; **FTPS** hi FTP + TLS hai.
4. **SMTP se mail padhna** bolna. SMTP sirf **bhejne/relay**; padhne ke liye **POP3/IMAP/HTTP.**
5. **POP3 server par folders** rakhta hai sochna. Nahi; **IMAP** rakhta hai.
6. **SMTP port sirf 25.** Client submission **587** (aur 465).
7. **MIME ek protocol jo mail bhejta hai** samajhna. MIME **encoding standard** hai (attachments ke liye), SMTP ke saath use hota hai.
8. **Telnet encrypted hai** ya **SSH port 23** bolna. Telnet 23 plaintext, **SSH 22** encrypted.
9. **SNMP TCP use karta hai.** **UDP 161/162.**
10. **SNMP trap manager ko pooch ke milta hai** samajhna. Trap **agent khud bhejta hai** (unsolicited).
11. **WebSocket HTTP ke bina** shuru hota hai sochna. **HTTP Upgrade (101)** se shuru hota hai.
12. **REST ek protocol hai** bolna. **Architectural style** hai.
13. **REST stateful** samajhna. **Stateless.**
14. **Forward aur reverse proxy ulta.** Forward = client ki taraf; Reverse = server ki taraf.
15. **L4 LB URL dekh sakta hai** bolna. L4 sirf IP/port; **URL/cookies L7.**
16. **CDN origin server ka replacement** sochna. CDN **cache copies** serve karta hai; origin phir bhi zaroori.
17. **Cache hit ratio badhne se LAN utilization badhti hai/ghatti hai** mix karna. **Access link** ka traffic ghatta hai, LAN ka same rehta hai.

---

## 13. Interview Corner

### Frequently Asked Questions

| # | Question | Kitna frequently? |
|---|---|---|
| 1 | SMTP vs POP3 vs IMAP | **Very frequent** |
| 2 | Email bhejne par kya hota hai? | **Very frequent** |
| 3 | FTP kaise kaam karta hai? Active vs passive | **Very frequent** |
| 4 | Telnet vs SSH | **Very frequent** |
| 5 | Proxy vs reverse proxy | **Very frequent** |
| 6 | Load balancer kya hai, algorithms | **Very frequent** |
| 7 | CDN kya hai, kaise kaam karta hai | Frequent |
| 8 | REST API kya hai, principles | Frequent |
| 9 | WebSocket vs HTTP | Frequent |
| 10 | L4 vs L7 load balancer | Frequent |
| 11 | SNMP kya hai | Sometimes |
| 12 | SFTP vs FTPS vs TFTP | Sometimes |
| 13 | MIME kya hai | Sometimes |
| 14 | SPF/DKIM/DMARC | Sometimes |
| 15 | Web caching, conditional GET | Sometimes |

### Model Answers

**Q1. SMTP vs POP3 vs IMAP?**
"SMTP email bhejne aur servers ke beech relay karne ka push protocol hai, ports 25, 587. POP3 mail ko server se client par download karta hai, aur default mein server se delete kar deta hai, isliye single device ke liye theek hai. IMAP mail ko server par hi rakhta hai aur folders aur flags ke saath multiple devices par sync karta hai. Bhejne ke liye SMTP, padhne ke liye POP3 ya IMAP."

**Q2. Email bhejne par kya hota hai?**
"Sender ka email client SMTP submission port 587 se apne mail server ko mail deta hai. Server recipient ke domain ka MX record DNS se nikalta hai aur recipient ke mail server se SMTP port 25 par connect hoke mail relay karta hai. Recipient ka server SPF, DKIM check karke mail ko mailbox mein store karta hai, aur recipient IMAP ya POP3 ya webmail se mail padhta hai."

**Q3. FTP?**
"FTP do TCP connections use karta hai: control connection port 21 jo poore session mein commands ke liye rehta hai, aur data connection jo har file transfer ke liye alag banta hai. Active mode mein server port 20 se client par data connection shuru karta hai, jo client firewall mein problem karta hai. Passive mode mein client server ke diye hue random port par connect karta hai, jo firewall-friendly hai. FTP plaintext hai, secure ke liye SFTP ya FTPS."

**Q4. Telnet vs SSH?**
"Dono remote login ke liye hain. Telnet port 23 par plaintext mein sab kuch bhejta hai, isliye insecure hai. SSH port 22 par encrypted hai, password ya public key authentication deta hai, aur SCP, SFTP, tunneling bhi support karta hai. Isliye aaj SSH hi use hota hai."

**Q5. Proxy vs reverse proxy?**
"Forward proxy clients ki taraf baithta hai aur unki requests internet par bhejta hai, client ki identity chhupata hai, aur filtering ya caching ke liye hota hai. Reverse proxy servers ki taraf baithta hai, clients ki requests peeche ke servers ko forward karta hai, aur load balancing, SSL termination, caching aur security deta hai, server ki identity chhupata hai."

**Q6. Load balancer?**
"Load balancer incoming traffic ko kai servers mein baant deta hai taaki koi server overload na ho aur availability aur scalability mile. Algorithms: round robin, weighted round robin, least connections, IP hash, least response time. Ye health checks se dead servers ko hata deta hai aur sticky sessions bhi de sakta hai."

**Q7. CDN?**
"CDN duniya bhar ke edge servers ka network hai jo content ki copies user ke paas se serve karta hai. User ka DNS request CDN ke DNS se nearest edge IP return karwata hai. Cache hit par edge turant jawab deta hai, miss par origin se laakar cache karta hai. Isse latency kam hoti hai, origin par load kam hota hai aur DDoS absorb hota hai."

**Q8. REST?**
"REST ek architectural style hai jisme resources URLs se pehchane jaate hain aur HTTP methods se manipulate hote hain: GET read, POST create, PUT replace, PATCH partial update, DELETE remove. Principles: client-server, stateless, cacheable, uniform interface aur layered system. Data aam taur par JSON mein hota hai."

**Q9. WebSocket vs HTTP?**
"HTTP request-response hai, server khud se client ko data nahi bhej sakta, aur har request mein headers jaate hain. WebSocket HTTP upgrade handshake se shuru hoke ek persistent full-duplex TCP connection deta hai jisme dono taraf kabhi bhi data bhej sakte hain, kam overhead ke saath. Chat, live data aur games ke liye achha hai."

**Q10. L4 vs L7 LB?**
"Layer 4 load balancer IP aur port dekh ke connection level par decision leta hai, fast hai. Layer 7 HTTP URL, headers aur cookies dekh ke content-based routing karta hai aur SSL termination jaise features deta hai, par thoda slow hai."

**Q11. SNMP?**
"SNMP network devices ko monitor aur manage karne ka protocol hai. Manager devices ke agents se MIB ke objects GET ya SET karta hai, aur agents unsolicited TRAP bhej sakte hain. UDP port 161 aur 162 use hote hain. SNMPv3 authentication aur encryption deta hai."

**Q12. SFTP vs FTPS vs TFTP?**
"SFTP SSH ke upar chalta hai, port 22, aur FTP se alag protocol hai. FTPS FTP hai TLS ke saath. TFTP UDP port 69 par simple, bina authentication wala protocol hai, jo network boot ya device config ke liye use hota hai."

**Q13. MIME?**
"SMTP originally sirf ASCII text ke liye tha. MIME attachments aur non-ASCII data ko ASCII mein encode karke, jaise Base64, aur Content-Type headers ke saath email mein bhejne ka standard hai."

**Q14. SPF, DKIM, DMARC?**
"SPF DNS mein batata hai ki domain ki taraf se kaun se IPs mail bhej sakte hain. DKIM mail par digital signature lagata hai jise public key se verify karte hain. DMARC batata hai ki SPF ya DKIM fail hone par receiver ko kya karna chahiye. Ye spoofing aur phishing rokte hain."

**Q15. Web caching?**
"Cache objects ki copies rakhta hai taaki repeated requests origin tak na jaayein. Purani copy ho to conditional GET se If-Modified-Since ya ETag bheja jaata hai, aur 304 aane par wahi copy use hoti hai. Isse response time, bandwidth aur origin load kam hota hai."

### Cross-question Traps

1. **"POP3 aur IMAP mail bhejte hain na?"** Trap. **Sahi:** Nahi, sirf retrieve karte hain. Bhejne ke liye SMTP.
2. **"Reverse proxy aur load balancer same hain?"** **Sahi:** Load balancing ek function hai, reverse proxy ek role; reverse proxy aksar load balancing karta hai, par SSL, caching, WAF bhi karta hai.
3. **"REST protocol hai na?"** **Sahi:** Nahi, architectural style hai jo HTTP par aam taur par implement hota hai.
4. **"CDN se dynamic content bhi hamesha cache hota hai?"** **Sahi:** Nahi, mostly static content; dynamic/personalized kam cacheable (par CDN routing/TLS/DDoS ke liye phir bhi kaam aa sakta hai).
5. **"WebSocket HTTP se alag port par chalta hai?"** **Sahi:** Wahi 80/443, HTTP Upgrade se shuru hota hai.
6. **"FTP control connection har file ke liye naya banta hai?"** **Sahi:** Nahi, control persistent hai; **data** connection har file ke liye.

---

## 14. MCQ Practice

**Q1.** FTP control connection ka port?
(a) 20 (b) 21 (c) 22 (d) 25
**Ans: (b).**

**Q2.** FTP active mode mein data connection kaun shuru karta hai?
(a) Client (b) Server (c) Router (d) DNS
**Ans: (b).**

**Q3.** SFTP kis par chalta hai?
(a) TLS (b) SSH (c) UDP 69 (d) HTTP
**Ans: (b).**

**Q4.** TFTP kaun sa transport/port?
(a) TCP 69 (b) UDP 69 (c) TCP 21 (d) UDP 21
**Ans: (b).**

**Q5.** SMTP ka default server-to-server port?
(a) 25 (b) 110 (c) 143 (d) 587
**Ans: (a).**

**Q6.** POP3 ka port?
(a) 25 (b) 110 (c) 143 (d) 993
**Ans: (b).**

**Q7.** IMAP ka port?
(a) 110 (b) 143 (c) 25 (d) 995
**Ans: (b).**

**Q8.** Kaun sa protocol mail ko server par rakhke multiple devices par sync karta hai?
(a) SMTP (b) POP3 (c) IMAP (d) FTP
**Ans: (c).**

**Q9.** Attachments ko ASCII mein encode karne ka standard?
(a) MIME (b) SNMP (c) SSH (d) DNS
**Ans: (a).**

**Q10.** Base64 size ko kitna badhata hai?
(a) 1.5x (b) 4/3x (c) 2x (d) Koi change nahi
**Ans: (b).**

**Q11.** Telnet ka port?
(a) 22 (b) 23 (c) 25 (d) 53
**Ans: (b).**

**Q12.** Secure remote login protocol?
(a) Telnet (b) FTP (c) SSH (d) TFTP
**Ans: (c).**

**Q13.** SNMP ke ports?
(a) TCP 25/26 (b) UDP 161/162 (c) TCP 161/162 (d) UDP 53/67
**Ans: (b).**

**Q14.** SNMP mein agent khud se alert bhejta hai, ise kya kehte hain?
(a) GET (b) SET (c) TRAP (d) WALK
**Ans: (c).**

**Q15.** WebSocket handshake ke liye server ka status code?
(a) 200 (b) 101 (c) 301 (d) 204
**Ans: (b).**

**Q16.** Secure WebSocket URL scheme?
(a) ws (b) wss (c) http (d) sws
**Ans: (b).**

**Q17.** REST mein naya resource banane ke liye method?
(a) GET (b) POST (c) DELETE (d) HEAD
**Ans: (b).**

**Q18.** REST principle jisme server client ki state store nahi karta?
(a) Cacheable (b) Layered (c) Stateless (d) Code on demand
**Ans: (c).**

**Q19.** Client ki identity chhupane wala proxy?
(a) Reverse proxy (b) Forward proxy (c) Load balancer (d) CDN
**Ans: (b).**

**Q20.** Content-based (URL) routing kaun sa load balancer karta hai?
(a) L2 (b) L3 (c) L4 (d) L7
**Ans: (d).**

**Q21.** Round robin mein 3 servers aur 9 requests, har server ko?
(a) 2 (b) 3 (c) 4 (d) 9
**Ans: (b).**

**Q22.** Cache hit ratio badhne se kya ghatta hai?
(a) Access link traffic (b) LAN speed (c) Cache size (d) RTT of origin
**Ans: (a).**

---

## 15. Quick Revision Cheat-Sheet

- **FTP:** TCP, **control 21 (persistent) + data 20 (har file ke liye)**, stateful, plaintext. **Active:** server data connection shuru; **Passive:** client shuru (NAT-friendly). **SFTP** (SSH, 22), **FTPS** (FTP+TLS), **TFTP** (UDP 69, no auth).
- **Email:** **SMTP = send/push** (25 relay, **587 submit**, 465), **POP3 = download** (110/995, delete default, single device), **IMAP = server-side sync** (143/993, folders, multi-device). **MX record** se recipient server. **MIME** (Base64 = +33%). **SPF/DKIM/DMARC** anti-spoofing. SMTP flow: EHLO, MAIL FROM, RCPT TO, DATA, `.`, QUIT.
- **Telnet (23, plaintext) vs SSH (22, encrypted, keys, SCP/SFTP, tunneling).**
- **SNMP:** Manager + Agent + **MIB/OID**; GET, GETNEXT, GETBULK, SET, **TRAP**, INFORM; **UDP 161/162**; v3 secure.
- **WebSocket:** HTTP **Upgrade -> 101**, full-duplex persistent, ws/wss. **REST:** style, resources + HTTP methods, **stateless**, JSON; POST 201, DELETE 204.
- **CDN:** edge servers, DNS/anycast to nearest, cache hit/miss, pull/push. **Forward proxy** (client side), **Reverse proxy** (server side: LB, SSL, cache, WAF). **LB:** L4 (IP/port) vs L7 (HTTP content); algorithms RR, weighted RR, least connections, IP hash; health checks, sticky sessions.
- **Web cache:** avg delay = h x hit + (1-h) x miss; access-link traffic = (1-h) x total; conditional GET -> 304.

---

> **Part 8B complete.** Application Layer ka poora hissa ho gaya. Next: **Part 9: Network Security** (CIA triad, symmetric vs asymmetric, hashing, digital signatures, certificates, firewalls, IDS/IPS, VPN, DoS/DDoS, MITM, phishing, spoofing, ARP poisoning, DNS spoofing, sniffing, SQL injection basics, WPA2/WPA3). Bolo **"next"**.
