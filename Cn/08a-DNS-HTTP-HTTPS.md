# Part 8A: Application Layer I (DNS, HTTP, HTTPS/TLS)

> Computer Networks for Placements | Hinglish notes | Part 8A of 18
> Is part mein: Application layer ka overview, **DNS** (hierarchy, resolution, recursive vs iterative, record types, caching, nslookup/dig), **HTTP** (request/response, methods, status codes, headers, cookies/sessions, caching, HTTP/1.0 vs 1.1 vs 2 vs 3), **HTTPS/TLS** (handshake, certificates, CA, symmetric vs asymmetric), aur **"browser mein URL type karne par kya hota hai"** ka poora walkthrough.
> Pichhla part (7B): congestion control, TCP states, SYN flood, sockets.
> Next (8B): FTP, SMTP, POP3, IMAP, SSH/Telnet, SNMP, WebSockets, REST, CDN, proxy, load balancer, web caching.

---

## 1. Application Layer: Overview

### 1.1 Ye kya hai?
**Application Layer (OSI Layer 7)** wo layer hai jahan **network services user ke applications ko milti hain.** Yahan **protocols** (HTTP, DNS, SMTP...) hote hain jo **client-server (ya P2P)** model par kaam karte hain. Ye layer **transport layer (TCP/UDP) ke upar** chalti hai.

### 1.2 Analogy
Neeche ki layers = **sadak, truck, post office**. Application layer = **chitthi ki bhasha aur format**: "Dear Sir..." wali formal letter (HTTP), phone book dekhna (DNS), email ka format (SMTP).

### 1.3 Application layer protocol kya define karta hai?
- **Message types** (request, response)
- **Syntax** (message ke fields kaise hain) aur **semantics** (matlab)
- **Rules** (kab kaun kya bhejega)
- Kaunsa **transport** (TCP ya UDP) aur **port**

### 1.4 Quick table (ports yaad rakhna)

| Protocol | Kaam | Transport | Port |
|---|---|---|---|
| **HTTP** | Web pages | TCP | 80 |
| **HTTPS** | Secure web | TCP (HTTP/3: UDP) | 443 |
| **DNS** | Naam -> IP | UDP (mostly), TCP | 53 |
| FTP | File transfer | TCP | 20/21 |
| SMTP | Email bhejna | TCP | 25 (587) |
| POP3 / IMAP | Email padhna | TCP | 110 / 143 |
| SSH / Telnet | Remote login | TCP | 22 / 23 |
| DHCP | IP assign | UDP | 67/68 |

---

## 2. DNS (Domain Name System)

### 2.1 Ye kya hai?
**DNS** ek **distributed, hierarchical database** hai jo **human-readable domain names** (`www.google.com`) ko **IP addresses** (`142.250.x.x`) mein badalta hai (**name resolution**). Isse "Internet ki phone book" kehte hain.

### 2.2 Real-life analogy
**Phone ki contact list:** Aap "Mummy" tap karte ho, phone number (IP) khud nikal ke call lagta hai. Number yaad rakhne ki zaroorat nahi. Par DNS ek **ek contact list nahi, poori duniya ki hierarchical directory** hai (STD code -> exchange -> number).

### 2.3 Kyun zaroori hai?
- Insaan **naam** yaad rakhte hain, computers **IP** se baat karte hain.
- **Ek jagah se** (ek bada file se) poori duniya ka mapping possible nahi (scale, update, single point of failure), isliye **hierarchical + distributed.**
- Server ka IP badal sakta hai, naam wahi rehta hai.
- Extra kaam: **email routing (MX), load balancing, CDN, reverse lookup.**

### 2.4 DNS hierarchy (namespace)

```
                        . (Root)
                        |
       +----------------+----------------+----------------+
      .com            .org             .in              .edu         <- TLD (Top-Level Domain)
       |               |                |
   +---+----+       example.org      +---+---+
 google.com amazon.com               co.in  ac.in                    <- Second-level / Authoritative
    |
 +--+----+
 www   mail   (subdomains)                                           <- www.google.com., mail.google.com.
```

- **FQDN (Fully Qualified Domain Name):** poora naam **trailing dot** ke saath: `www.example.com.` (dot = root).
- **Root servers:** **13 logical root server addresses (A se M)**, par **hazaron physical instances** (**anycast** se duniya bhar mein).
- **TLD servers:** `.com`, `.org`, `.net` (gTLD), `.in`, `.uk` (ccTLD, country code), `.edu`, `.gov` (sponsored).
- **Authoritative servers:** Domain ke **asli records** rakhte hain (example.com ka NS).
- **Zone:** Namespace ka wo hissa jisko ek admin manage karta hai. **Delegation** (NS records) se parent child ko point karta hai.

### 2.5 DNS servers ke types

| Type | Kaam |
|---|---|
| **Stub resolver** | Aapke OS/browser mein, query bhejta hai (DNS client) |
| **Recursive resolver (local DNS / ISP DNS)** | Aapki taraf se **poora resolution** karta hai aur **cache** rakhta hai. Examples: ISP ka DNS, `8.8.8.8` (Google), `1.1.1.1` (Cloudflare) |
| **Root server** | "Is TLD (.com) ka server kaun hai?" batata hai |
| **TLD server** | "Is domain ke authoritative NS kaun hain?" batata hai |
| **Authoritative server** | **Final answer** (domain ka IP/record) deta hai |

### 2.6 Resolution process (step-by-step): `www.example.com`

**Pehle local caches** (browser cache -> OS cache -> `hosts` file) check hote hain. **Cache miss** hone par:

```
 [Browser/OS stub]
        |  (1) www.example.com ka IP? (RECURSIVE query)
        v
 [Local Recursive Resolver (ISP / 8.8.8.8)]  --cache check--> miss
        |
        |-- (2) www.example.com? ------------------> [ROOT server]
        |<-- (3) "Mujhe nahi pata, .com TLD ka NS ye hai" (referral)
        |
        |-- (4) www.example.com? ------------------> [.com TLD server]
        |<-- (5) "example.com ke NS: ns1.example.com (IP)" (referral)
        |
        |-- (6) www.example.com? ------------------> [example.com AUTHORITATIVE]
        |<-- (7) "www.example.com = 203.0.113.10" (A record, TTL)
        |
        |  (8) Cache karo (TTL tak) aur client ko jawab
        v
 [Browser/OS stub]  <- IP mil gaya; ab TCP connection khulega
```

- Resolver ne root se shuru kiya (root hints se uska IP pata hota hai).
- **Cache** mein TLD ya authoritative ke NS bhi save hote hain, isliye aksar root tak jaana nahi padta.

### 2.7 Recursive vs Iterative query (BAHUT puchha jaata hai)

| Point | Recursive query | Iterative query |
|---|---|---|
| Kaun kaam karta hai | **Contact kiya gaya server poora kaam kare** aur final answer de | Server **jo pata hai wo (ya referral)** batata hai, aage **querier khud** puchhe |
| Burden | Server par **zyada** | Server par kam |
| Example | **Stub resolver -> Local resolver** | **Local resolver -> Root/TLD/Authoritative** |
| Flag | RD (Recursion Desired) = 1 | RD = 0 / referral milta hai |
| Analogy | Dost se kaho "pata laa ke batao" | Dost kehta hai "Ramesh se poocho, wo Suresh ka number jaanta hai" |

> Real mein: **client -> resolver = recursive**, **resolver -> root/TLD/auth = iterative.**

### 2.8 DNS Record Types (Resource Records)

| Record | Naam | Kaam | Example |
|---|---|---|---|
| **A** | Address | Domain -> **IPv4** | `example.com. A 203.0.113.10` |
| **AAAA** | IPv6 Address | Domain -> **IPv6** | `example.com. AAAA 2001:db8::10` |
| **CNAME** | Canonical Name | **Alias** (ek naam dusre naam ka alias) | `www.example.com. CNAME example.com.` |
| **MX** | Mail Exchange | **Email server** (priority ke saath, **kam number = high priority**) | `example.com. MX 10 mail.example.com.` |
| **NS** | Name Server | Domain ke **authoritative servers** | `example.com. NS ns1.example.com.` |
| **TXT** | Text | Free text: **SPF, DKIM, domain verification** | `"v=spf1 include:_spf.example.com ~all"` |
| **PTR** | Pointer | **Reverse lookup** (IP -> naam) | `10.113.0.203.in-addr.arpa. PTR example.com.` |
| **SOA** | Start of Authority | Zone ki info (primary NS, serial, refresh/retry/expire, min TTL) | - |
| **SRV** | Service | Service ka host + port | (VoIP, etc.) |

- **CNAME ka restriction:** Zone apex (`example.com` bina `www`) par normally CNAME nahi laga sakte (kyunki NS/SOA bhi wahan hote hain).
- **Reverse DNS:** IP ke octets **ulte** karke `.in-addr.arpa`: `203.0.113.10` -> **`10.113.0.203.in-addr.arpa`.**
- **MX example:** `10 mail1`, `20 mail2` -> pehle **10 wala** (mail1) try hota hai, fail hone par 20.

### 2.9 DNS Caching aur TTL
- Har record ke saath **TTL (seconds)**: kitni der cache mein rakhna hai. TTL khatam -> dobara query.
- **Caching levels:** Browser -> OS (stub) -> Router -> **ISP/Resolver** -> (authoritative).
- **Faayde:** Fast (kam delay), root/TLD servers par load kam. **Nuksan:** Record badle to **propagation delay** (purani cached value TTL tak chalti rehti hai).
- **Negative caching:** "Domain exist nahi karta" (**NXDOMAIN**) answer bhi cache hota hai.
- TTL chhota = jaldi change reflect, par zyada queries. TTL bada = kam load, par slow change.

### 2.10 DNS message (brief)
- **Port 53**, **UDP** (default, single packet), **TCP** (bade response, **zone transfer (AXFR)**, ya TC (truncated) flag aane par).
- Header (12 bytes): **ID** (query-response match), flags (**QR** query/response, **AA** authoritative answer, **TC** truncated, **RD/RA** recursion desired/available, **RCODE**), aur 4 counts (Question, Answer, Authority, Additional).
- **RCODE:** 0 = NOERROR, 3 = **NXDOMAIN** (naam hai hi nahi), 2 = SERVFAIL.
- Classic UDP limit **512 bytes** (EDNS0 se zyada).

### 2.11 DNS aur load balancing / CDN
- Ek naam ke **kai A records** -> **round-robin DNS** (alag alag clients ko alag IP).
- **CDN** (Part 8B): CNAME se user ko **nearest edge server** par bhejna.

### 2.12 DNS security aur privacy (brief, Part 9 mein detail)
- **DNS spoofing / cache poisoning:** Resolver ke cache mein fake record daalna.
- **DNSSEC:** Records ko **digitally sign** karta hai (authenticity), par encryption nahi deta.
- **DoH (DNS over HTTPS) / DoT (DNS over TLS):** DNS queries ko **encrypt** karte hain (privacy).

### 2.13 Commands: nslookup, dig

```
nslookup example.com            (Windows/Linux/macOS)
nslookup -type=MX example.com
dig example.com                 (Linux/macOS)
dig example.com MX
dig +trace example.com          (root -> TLD -> authoritative poora chain dikhata hai)
dig -x 203.0.113.10             (reverse lookup)
```

**Sample `nslookup` output (illustrative):**
```
> nslookup example.com
Server:   192.168.1.1          <- jis DNS server se poocha (local resolver)
Address:  192.168.1.1#53

Non-authoritative answer:      <- cache se aaya jawab (authoritative se seedha nahi)
Name:     example.com
Address:  203.0.113.10
```

**Sample `dig` (short) (illustrative):**
```
$ dig example.com A +noall +answer
example.com.    297    IN    A    203.0.113.10
```
- `297` = **bacha hua TTL (seconds)**, matlab ye jawab resolver ke cache se aaya (original TTL 300 tha).
- `IN` = Internet class, `A` = record type.

---

## 3. HTTP (HyperText Transfer Protocol)

### 3.1 Ye kya hai?
**HTTP** web ka **application layer protocol** hai jisse **browser (client)** **web server** se resources (HTML, images, JSON, video) maangta hai. Ye **request-response** model par chalta hai, **TCP** par (port **80**), aur **stateless** hai.

### 3.2 Real-life analogy
**Restaurant:** Aap (client) **waiter** ko order dete ho (**request**), kitchen (server) khana bhejti hai (**response**). **Stateless** matlab waiter har baar aapko pehli baar aaya customer samajhta hai, jab tak aap koi **token (cookie)** na dikhao.

### 3.3 Kyun zaroori hai?
Web par browser aur servers (alag companies, alag systems) ko **common bhasha** chahiye resources maangne/dene ke liye. HTTP wo standard hai.

### 3.4 URL ka structure

```
  https://www.example.com:443/products/shoes?color=red&size=9#reviews
  |_____| |_____________| |__| |____________| |______________| |______|
  scheme       host       port     path           query        fragment
```
- **Scheme:** protocol (http, https, ftp). **Host:** server ka naam (DNS se IP). **Port:** default 80/443. **Path:** resource. **Query:** `key=value` params. **Fragment:** page ke andar section (browser-side, server ko nahi jaata).
- **URI** (identifier) bada concept; **URL** (locator, kahan hai) uska ek type.

### 3.5 HTTP Request format

```
GET /index.html HTTP/1.1            <- Request line: METHOD  PATH  VERSION
Host: www.example.com               <- Headers (HTTP/1.1 mein Host mandatory)
User-Agent: Mozilla/5.0
Accept: text/html
Accept-Language: en-US
Connection: keep-alive
                                    <- BLANK LINE (headers khatam)
(body: GET mein aksar khaali)
```

**POST example (body ke saath):**
```
POST /login HTTP/1.1
Host: www.example.com
Content-Type: application/x-www-form-urlencoded
Content-Length: 18

user=amit&pass=123
```

### 3.6 HTTP Response format

```
HTTP/1.1 200 OK                     <- Status line: VERSION  CODE  REASON
Date: Tue, 22 Dec 2026 10:00:00 GMT <- Headers
Server: nginx
Content-Type: text/html; charset=UTF-8
Content-Length: 1256
Set-Cookie: sessionid=abc123; HttpOnly
                                    <- BLANK LINE
<!DOCTYPE html> ... (body: HTML/JSON/image)
```

### 3.7 HTTP Methods

| Method | Kaam | Safe? | Idempotent? |
|---|---|---|---|
| **GET** | Resource **padhna** | Haan | Haan |
| **HEAD** | Sirf **headers** (body nahi) | Haan | Haan |
| **POST** | Naya data **bhejna/create**, action trigger | Nahi | **Nahi** |
| **PUT** | Resource **poora replace/create** | Nahi | Haan |
| **PATCH** | Resource ka **hissa update** | Nahi | Aam taur par nahi |
| **DELETE** | Resource **delete** | Nahi | Haan |
| **OPTIONS** | Kaunse methods allowed (CORS preflight) | Haan | Haan |

- **Safe:** server ki state change nahi karta. **Idempotent:** same request baar-baar karne se result wahi (ek baar ke barabar).

### 3.8 GET vs POST

| Point | GET | POST |
|---|---|---|
| Data kahan | **URL (query string)** | **Request body** |
| Visibility | URL mein dikhta hai (history, logs) | URL mein nahi |
| Size limit | URL length limit (browser/server dependent) | Practically bada data |
| Cached/bookmarked | **Haan** | Nahi (normally) |
| Idempotent/safe | Haan | **Nahi** |
| Use | Data padhna, search | Form submit, login, create |
| Security | Sensitive data (password) **mat bhejo** | Behtar, par **HTTPS zaroori** |

### 3.9 HTTP Status Codes (BAHUT important)

| Class | Matlab | Common codes |
|---|---|---|
| **1xx** | Informational | 100 Continue, 101 Switching Protocols (WebSocket upgrade) |
| **2xx** | **Success** | **200 OK**, **201 Created**, 204 No Content |
| **3xx** | **Redirection** | **301 Moved Permanently**, **302 Found (temporary)**, **304 Not Modified**, 307/308 |
| **4xx** | **Client error** | **400 Bad Request**, **401 Unauthorized** (login chahiye), **403 Forbidden** (permission nahi), **404 Not Found**, 405 Method Not Allowed, 408 Timeout, 429 Too Many Requests |
| **5xx** | **Server error** | **500 Internal Server Error**, 501 Not Implemented, **502 Bad Gateway**, **503 Service Unavailable**, **504 Gateway Timeout** |

**Fark yaad rakho:**
- **401 vs 403:** 401 = "tum kaun ho? (authenticate karo)", 403 = "tumhe pata hai tum kaun ho, par **allowed nahi**".
- **301 vs 302:** 301 = permanent (browsers/search engines cache karte hain), 302 = temporary.
- **502 vs 504:** 502 = upstream server se **invalid response**, 504 = upstream se **time par response nahi aaya.**

### 3.10 Important HTTP Headers

| Direction | Header | Kaam |
|---|---|---|
| Request | **Host** | Kaunsa website (virtual hosting, HTTP/1.1 mein mandatory) |
| Request | User-Agent | Browser/client ki info |
| Request | Accept / Accept-Language / Accept-Encoding | Kaunsa format/language/compression chahiye |
| Request | **Cookie** | Stored cookies bhejna |
| Request | **Authorization** | Credentials/token |
| Request | If-Modified-Since / **If-None-Match** | Conditional GET (caching) |
| Request | Referer | Kis page se aaye |
| Both | **Content-Type**, **Content-Length** | Body ka type/size |
| Response | **Set-Cookie** | Client ko cookie set karwana |
| Response | **Cache-Control**, Expires, **ETag**, Last-Modified | Caching rules |
| Response | **Location** | Redirect ka naya URL (3xx ke saath) |
| Response | Content-Encoding (gzip) | Body compressed hai |
| Response | Server | Server software |

### 3.11 HTTP stateless hai; Cookies aur Sessions

**Stateless:** Server har request ko **independent** maanta hai, pichhli request yaad nahi rakhta. Isliye login, shopping cart ke liye **state** ka kuch tareeka chahiye: **cookies/sessions.**

**Cookie ka flow:**
```
1. Client -> Server:  GET /login  (koi cookie nahi)
2. Server -> Client:  200 OK  +  Set-Cookie: sessionid=abc123
3. Client (agli har request): GET /cart   Cookie: sessionid=abc123
4. Server sessionid se pehchanta hai ye kaun user hai (session data server pe)
```

**Cookie attributes (security):**
| Attribute | Kaam |
|---|---|
| **Expires / Max-Age** | Kab tak valid (nahi diya to **session cookie**, browser band hone par delete) |
| **Domain / Path** | Kis site/path ke saath bhejna |
| **Secure** | Sirf **HTTPS** par bhejo |
| **HttpOnly** | **JavaScript se access nahi** (XSS se chori mushkil) |
| **SameSite** | Cross-site requests mein bhejna ya nahi (CSRF se bachaav) |

**Cookies vs Sessions:**

| Point | Cookie | Session |
|---|---|---|
| Data kahan store | **Client (browser)** | **Server** (client ko sirf session ID cookie mein) |
| Security | Kam (user dekh/badal sakta hai) | Zyada |
| Size | ~4 KB limit | Server memory/DB tak |
| Lifetime | Expiry tak | Timeout/logout tak |

(**Token-based auth (JWT)** bhi common hai, jisme state client ke token mein hoti hai, server session store nahi karta.)

### 3.12 HTTP Caching (brief)
- **Conditional GET:** Client `If-Modified-Since` ya `If-None-Match: "etag"` bhejta hai. Server ne resource change nahi kiya to **304 Not Modified** (body nahi) -> bandwidth bachti hai.
- **Cache-Control:** `max-age=3600` (1 ghante tak fresh), `no-cache` (har baar validate), `no-store` (cache hi mat karo), `public/private`.
- **ETag:** resource ka version fingerprint.

### 3.13 Persistent aur Non-persistent connections

| Type | Matlab | Cost |
|---|---|---|
| **Non-persistent (HTTP/1.0 default)** | **Har object ke liye naya TCP connection** | Har object = **2 RTT** (1 handshake + 1 request/response) |
| **Persistent (HTTP/1.1 default, `keep-alive`)** | **Ek TCP connection** par kai requests | Handshake sirf ek baar |
| **Persistent + Pipelining** | **Pichhle response ka wait kiye bina** kai requests bhejo | Aur kam RTT (par HTTP/1.1 pipelining practically kam use, head-of-line blocking) |

### 3.14 HTTP versions: 1.0 vs 1.1 vs 2 vs 3

| Point | HTTP/1.0 | HTTP/1.1 | HTTP/2 | HTTP/3 |
|---|---|---|---|---|
| Transport | TCP | TCP | TCP (aksar TLS ke saath) | **QUIC (UDP)** |
| Connection | **Non-persistent** | **Persistent** (default) | **Ek connection, multiplexing** | Ek QUIC connection, multiplexing |
| Format | Text | Text | **Binary framing** | Binary |
| Parallel requests | Alag connections | Browser 6 parallel connections/host, pipelining (rare) | **Ek connection par multiple streams** | Multiple streams (**TCP HOL nahi**) |
| Header compression | Nahi | Nahi | **HPACK** | **QPACK** |
| Host header | Optional | **Mandatory** | (:authority) | (:authority) |
| Head-of-line blocking | - | **Haan** (request level) | Request level nahi, par **TCP level par haan** | **Nahi** (stream independent) |
| Extra | - | Chunked transfer, caching, range requests | Server push (ab kam use), prioritization | **Built-in TLS 1.3, 0-RTT, connection migration** (WiFi se mobile data par jaane par bhi connection) |

> **HOL (Head-of-Line) blocking:** Line mein aage wale item ke atakne se peeche wale bhi ruk jaate hain.

---

## 4. HTTPS aur TLS

### 4.1 Ye kya hai?
**HTTPS = HTTP over TLS** (Transport Layer Security; pehle SSL). Ye HTTP ko **encrypt** karta hai, port **443.** TLS **TCP ke upar, HTTP ke neeche** baithta hai.

### 4.2 Kyun zaroori hai? (HTTP ki problems)
HTTP **plaintext** hai, isliye:
- **Eavesdropping:** WiFi mein koi password/cookies **sniff** kar sakta hai.
- **Tampering:** Beech mein koi page badal sakta hai (ads inject).
- **Impersonation:** Fake server asli ban sakta hai.

### 4.3 HTTPS teen cheezein deta hai
| Property | Matlab | Kaise |
|---|---|---|
| **Confidentiality** | Koi padh na sake | **Symmetric encryption** (AES) |
| **Integrity** | Data beech mein badla na ho | **MAC / AEAD** (hash based) |
| **Authentication** | Server wahi hai jo claim kar raha hai | **Digital certificate** + public key crypto |

### 4.4 Symmetric vs Asymmetric Encryption (BAHUT puchha jaata hai)

| Point | Symmetric | Asymmetric |
|---|---|---|
| Keys | **Ek hi shared key** (encrypt + decrypt) | **Key pair: public + private** |
| Speed | **Bahut tez** | **Slow** (100-1000x) |
| Use | **Bulk data encryption** | **Key exchange, digital signature, authentication** |
| Problem | **Key kaise share karein safely?** | Key distribution aasan (public key sabko do) |
| Examples | **AES**, ChaCha20, DES | **RSA**, **ECC**, Diffie-Hellman |
| Analogy | **Ek chaabi** jo dono ke paas | **Taala (public) jo koi bhi laga sake, par kholne ki chaabi (private) sirf mere paas** |

- **HTTPS dono ka combo (Hybrid) use karta hai:** **Asymmetric** se secure tareeke se **session key** agree karte hain, phir actual data **symmetric** (fast) se encrypt hota hai.

### 4.5 Digital Certificate aur CA
- **Digital certificate (X.509):** Ek "ID card" jo batata hai **ye public key is website ki hai.** Isme: **Subject (domain), public key, issuer (CA), validity (start/end), digital signature of CA, SAN (alternate names).**
- **CA (Certificate Authority):** Trusted third party jo certificate **sign** karti hai (jaise Let's Encrypt, DigiCert). **Browsers/OS mein trusted root CAs ki list** hoti hai.
- **Chain of trust:** `Leaf certificate (website)` <- signed by `Intermediate CA` <- signed by `Root CA` (browser mein pehle se trusted).
- **Browser kya check karta hai:** (1) Certificate **trusted CA se signed**, chain valid, (2) **expired nahi**, (3) **domain name match** (SAN), (4) **revoked nahi** (CRL/OCSP).
- Fail hone par **warning page** ("Your connection is not private"): self-signed, expired, wrong domain.

### 4.6 TLS Handshake (simple samajh, TLS 1.2 style)

```
Client                                                      Server
  |                                                            |
  |--- (TCP 3-way handshake pehle ho chuka) ------------------>|
  |                                                            |
  |-- 1. ClientHello ------------------------------------------>|
  |      (TLS version, cipher suites ki list, Client Random)    |
  |                                                            |
  |<-- 2. ServerHello -----------------------------------------|
  |      (chosen cipher suite, Server Random)                   |
  |<-- 3. Certificate (server ka certificate + public key) ------|
  |<-- 4. ServerHelloDone ---------------------------------------|
  |                                                            |
  |  [Client certificate verify karta hai (CA chain, domain, validity)]
  |                                                            |
  |-- 5. ClientKeyExchange ---------------------------------->|
  |      (Pre-master secret, server ke public key se encrypted  |
  |       ya ECDHE key share)                                   |
  |-- 6. ChangeCipherSpec + Finished (encrypted) ------------->|
  |                                                            |
  |  [Dono: client random + server random + pre-master          |
  |   se SAME session keys nikaalte hain]                       |
  |                                                            |
  |<-- 7. ChangeCipherSpec + Finished (encrypted) -------------|
  |                                                            |
  |======= Ab HTTP data SYMMETRIC key se ENCRYPTED ===========|
```

**Samajhne wali baatein:**
- **Public key (asymmetric)** sirf **handshake mein** (key exchange aur authentication) use hota hai.
- **Session key (symmetric)** se **saara data** encrypt hota hai (fast).
- **Pre-master secret** kabhi network par plaintext mein nahi jaata.
- **Finished message:** Handshake ka integrity check (kisi ne beech mein chhed-chhad nahi ki).
- **Cipher suite example:** `TLS_ECDHE_RSA_WITH_AES_128_GCM_SHA256` = key exchange **ECDHE**, authentication **RSA**, encryption **AES-128-GCM**, hash **SHA-256.**
- **Forward secrecy (PFS):** **Ephemeral (ECDHE) keys** use hone se agar future mein server ki private key leak ho jaaye, to **purane recorded traffic decrypt nahi** hoga. (Pure RSA key exchange mein ye nahi hota.)

### 4.7 TLS 1.2 vs TLS 1.3 (brief)

| Point | TLS 1.2 | TLS 1.3 |
|---|---|---|
| Handshake | **2 RTT** | **1 RTT** (resumption par **0-RTT**, replay risk ke saath) |
| Key exchange | RSA ya (EC)DHE | **Sirf (EC)DHE** (forward secrecy mandatory) |
| Weak ciphers | Kuch allowed | **Hata diye** |
| Certificate | Plaintext handshake mein | Handshake ka zyada hissa **encrypted** |

> **SSL** (SSL 2.0/3.0) **deprecated aur insecure** hai. "SSL/TLS" naam aaj bhi bolchaal mein chalta hai, par actually TLS use hota hai.

### 4.8 HTTP vs HTTPS

| Point | HTTP | HTTPS |
|---|---|---|
| Security | **Plaintext** | **Encrypted (TLS)** |
| Port | **80** | **443** |
| Certificate | Nahi | **Haan** (CA signed) |
| Authentication | Nahi | Server (aur optionally client) authenticate |
| Integrity | Nahi | Haan |
| Speed | Thoda fast (kam overhead) | TLS overhead (par HTTP/2, TLS 1.3 se negligible) |
| Browser sign | "Not secure" | Padlock |
| SEO/Features | - | Zaroori (HTTP/2, service workers, geolocation) |

> **Padlock ka matlab:** connection encrypted aur certificate valid hai. **Ye guarantee nahi** ki website khud "safe/trustworthy" hai (phishing sites bhi HTTPS le sakti hain).
> **HSTS (HTTP Strict Transport Security):** Server header se browser ko bolta hai "hamesha HTTPS hi use karo".

### 4.9 HTTPS ki time cost (RTT model)
Pehli request ke liye (browser se server, 1 RTT):

| Scenario | RTTs jab tak pehla response milta hai |
|---|---|
| HTTP (plain) | TCP **1** + HTTP **1** = **2 RTT** |
| HTTPS (TLS 1.2) | TCP **1** + TLS **2** + HTTP **1** = **4 RTT** |
| HTTPS (TLS 1.3) | TCP **1** + TLS **1** + HTTP **1** = **3 RTT** |
| HTTP/3 (QUIC, 1-RTT handshake) | QUIC+TLS **1** + HTTP **1** = **2 RTT** |
| HTTP/3 (0-RTT resumption) | **1 RTT** (request pehle packet ke saath) |

(DNS lookup alag se aage lagta hai.)

### 4.10 Commands (HTTP/HTTPS dekhna)

```
curl -I https://example.com            (sirf response headers)
curl -v https://example.com            (verbose: DNS, TCP, TLS handshake, request/response)
openssl s_client -connect example.com:443 -servername example.com    (certificate chain, TLS version dekhna)
```
**Sample `curl -I` (illustrative):**
```
HTTP/2 200
content-type: text/html; charset=UTF-8
content-length: 1256
cache-control: max-age=3600
server: nginx
```
**Raw HTTP request (Python socket se):**
```python
import socket

host = "example.com"
req = f"GET / HTTP/1.1\r\nHost: {host}\r\nConnection: close\r\n\r\n"   # \r\n\r\n = blank line (headers end)

with socket.create_connection((host, 80)) as s:      # TCP handshake yahin
    s.sendall(req.encode())
    data = b""
    while chunk := s.recv(4096):                     # server close karne tak padho
        data += chunk

print(data.decode(errors="ignore").split("\r\n\r\n")[0])   # sirf headers
# HTTP/1.1 200 OK
# Content-Type: text/html ...
```
(Internet chahiye. `requests` library se: `requests.get("https://example.com").status_code`.)

---

## 5. Poora Walkthrough: Browser mein URL type karne par kya hota hai?

**Example:** Aap browser mein `https://www.example.com/index.html` likhke Enter dabate ho.

| # | Step | Kaun / Kaunsi layer | Detail |
|---|---|---|---|
| 1 | **URL parse** | Browser (App) | Scheme = https, host = www.example.com, port = 443 (default), path = /index.html |
| 2 | **Cache / HSTS check** | Browser | Browser cache mein page hai? HSTS list mein hai (HTTPS force)? Fresh cache mila to network jaana hi nahi |
| 3 | **DNS resolution** | App (DNS, UDP 53) | Browser cache -> OS cache -> `hosts` file -> **recursive resolver** -> (root -> TLD -> authoritative). Result: **IP** (e.g., 203.0.113.10) |
| 4 | **Routing decision** | Network (IP) | Destination IP **bahar ke network** mein hai? Subnet mask se pata chala -> **default gateway** ko bhejna |
| 5 | **ARP** | Data Link | Gateway ka **MAC** chahiye -> ARP request (broadcast) -> reply. (Cache mein ho to skip) |
| 6 | **TCP 3-way handshake** | Transport | Client -> SYN, Server -> SYN-ACK, Client -> ACK. (Source port = ephemeral, destination = 443) |
| 7 | **TLS handshake** | Presentation/Transport ke upar | ClientHello, ServerHello, Certificate verify, key exchange, session keys. (1-2 RTT) |
| 8 | **HTTP request** (encrypted) | Application | `GET /index.html HTTP/1.1`, `Host: www.example.com`, cookies, etc. |
| 9 | **Packet journey** | Network + Data Link | Packet **kai routers** se guzarta hai: har router **TTL kam**, **routing table lookup** (longest prefix match), **naya L2 frame (MAC badalta, IP wahi)**. **NAT** (ghar ke router par): private IP -> public IP + port |
| 10 | **Server side** | Server | Load balancer -> web server (nginx/Apache) -> application server -> **database** query -> response taiyar |
| 11 | **HTTP response** | Application | `HTTP/1.1 200 OK` + headers + HTML body (TLS se encrypted, TCP segments mein toota hua) |
| 12 | **Browser rendering** | Browser | TCP se bytes jode, TLS decrypt, **HTML parse -> DOM**, CSS/JS/images ke liye **aur HTTP requests** (same connection par HTTP/2 multiplexing), render |
| 13 | **Connection reuse / close** | Transport | Persistent connection (keep-alive) rakhta hai ya FIN se 4-way close |

**Layer-wise protocols:** DNS (App) -> TCP (Transport) -> TLS -> HTTP (App) -> IP (Network) -> ARP/Ethernet/Wi-Fi (Data Link) -> signals (Physical). Poora "Part 12" mein scenario answer ke format mein dubara aayega.

> **Interview tip:** Is question ka jawab **DNS -> TCP -> TLS -> HTTP -> response -> render** ke order mein dena, aur beech mein **ARP/NAT/routing** ka zikr karna extra marks dilata hai.

---

## 6. Numericals (Solved)

> **Dhyan:** Bina diye hue **transmission time, processing time ignore** karte hain. 1 RTT = request + response ka chakkar.

### Numerical 1: DNS lookup time (uncached vs cached)
**Q.** Client se local resolver tak RTT = 10 ms. Resolver se root = 30 ms, TLD = 40 ms, authoritative = 50 ms (RTT). Total DNS time (a) kuch bhi cached nahi, (b) TLD NS cached hai, (c) answer cached hai?

**Solution:**
- (a) 10 + 30 + 40 + 50 = **130 ms**
- (b) Root aur TLD skip: 10 + 50 = **60 ms**
- (c) Sirf client-resolver: **10 ms**

### Numerical 2: TTL aur authoritative load
**Q.** Resolver ko same domain ke liye har 30 s mein query aati hai. Record TTL = 120 s. 120 s mein kitni queries aayeengi, kitni authoritative server tak jaayengi?

**Solution:**
- 120 / 30 = **4 queries**.
- Pehli query cache miss -> authoritative tak. Agli 3 (TTL ke andar) **cache se.** Authoritative tak = **1 query** (aur har 120 s mein 1).

### Numerical 3: HTTP page load time (4 modes)
**Q.** Page mein **1 base HTML + 10 embedded objects.** RTT = 100 ms. Transmission time aur DNS ignore. Total time agar:
(a) Non-persistent, serial (ek ek karke)
(b) Non-persistent, 10 parallel connections (embedded objects ke liye)
(c) Persistent, no pipelining
(d) Persistent, with pipelining

**Solution:**
- (a) Har object = 2 RTT (1 handshake + 1 req/resp). 11 objects x 2 = **22 RTT = 2200 ms**
- (b) Base = 2 RTT. Phir 10 objects **parallel**, ek round = 2 RTT. Total = 2 + 2 = **4 RTT = 400 ms**
- (c) 1 RTT (handshake) + 1 RTT (base) + 10 x 1 RTT (har object ek RTT) = **12 RTT = 1200 ms**
- (d) 1 (handshake) + 1 (base) + 1 (saare 10 pipelined) = **3 RTT = 300 ms**

### Numerical 4: Pehla response kitne RTT mein (TLS versions)
**Q.** RTT = 50 ms. Pehla response aane tak (DNS ignore): HTTP, HTTPS (TLS 1.2), HTTPS (TLS 1.3), HTTP/3 (QUIC)?

**Solution:**
- HTTP = 2 RTT = **100 ms**
- TLS 1.2 = 1 + 2 + 1 = 4 RTT = **200 ms**
- TLS 1.3 = 1 + 1 + 1 = 3 RTT = **150 ms**
- HTTP/3 = 1 + 1 = 2 RTT = **100 ms** (0-RTT resumption par **50 ms**)

### Numerical 5: Web cache se average delay
**Q.** Proxy cache hit rate 0.4. Hit par delay 10 ms, miss par 200 ms. Average delay?

**Solution:**
- Avg = 0.4 x 10 + 0.6 x 200 = 4 + 120 = **124 ms**

### Numerical 6: Content-Length nikalna
**Q.** POST body `name=Raj&age=21`. Content-Length?

**Solution:**
- `name=Raj` = 8 chars, `&` = 1, `age=21` = 6 -> 8 + 1 + 6 = **15 bytes**

### Numerical 7: Reverse DNS name
**Q.** IP `192.0.2.5` ka PTR record naam?

**Solution:**
- Octets ulte karo: `5.2.0.192` + `.in-addr.arpa` = **`5.2.0.192.in-addr.arpa`**

### Numerical 8: MX priority
**Q.** MX records: `10 mail1.x.com`, `5 mail2.x.com`, `20 mail3.x.com`. Mail kis server ko pehle jaayega?

**Solution:**
- **Kam number = high priority.** Order: **5 (mail2)** -> 10 (mail1) -> 20 (mail3). Pehle **mail2.**

### Practice Problems (answers neeche)

1. Client-resolver RTT 5 ms, root 20, TLD 30, auth 40. Total DNS time (a) uncached (b) TLD cached (c) answer cached?
2. Page = 1 base + 5 objects, RTT = 80 ms. Time: (a) non-persistent serial (b) non-persistent 5 parallel (c) persistent no pipelining (d) persistent with pipelining?
3. Kaun sa status code: permanent redirect, not modified, unauthorized, forbidden, created, service unavailable, gateway timeout?
4. `203.0.113.45` ka reverse DNS naam?
5. RTT = 40 ms. HTTPS TLS 1.2, TLS 1.3, HTTP/3 ka first response time?
6. POST body `user=amit&pass=123` ki Content-Length?
7. Cache hit ratio 0.7, hit delay 5 ms, miss 100 ms. Average?
8. HTTP/3 kaun sa transport aur port use karta hai?
9. DNS TTL 300 s hai. Record badal diya gaya. Worst case kitni der tak purana IP resolvers return kar sakte hain?
10. 401 aur 403 ka farak?

**Answers:**
1. (a) 5 + 20 + 30 + 40 = **95 ms**; (b) 5 + 40 = **45 ms**; (c) **5 ms**
2. 6 objects (1 base + 5): (a) 6 x 2 = **12 RTT = 960 ms**; (b) base 2 + parallel 2 = **4 RTT = 320 ms**; (c) 1 + 1 + 5 = **7 RTT = 560 ms**; (d) 1 + 1 + 1 = **3 RTT = 240 ms**
3. **301**, **304**, **401**, **403**, **201**, **503**, **504**
4. **`45.113.0.203.in-addr.arpa`**
5. TLS 1.2: 4 RTT = **160 ms**; TLS 1.3: 3 RTT = **120 ms**; HTTP/3: 2 RTT = **80 ms**
6. `user=amit` (9) + `&` (1) + `pass=123` (8) = **18 bytes**
7. 0.7 x 5 + 0.3 x 100 = 3.5 + 30 = **33.5 ms**
8. **QUIC over UDP, port 443**
9. Worst case **~300 s (5 minutes)** (jis resolver ne abhi cache kiya ho)
10. **401** = authentication chahiye (login karo); **403** = authenticated ho ya nahi, par **permission nahi.**

---

## 7. Common Mistakes & Confusions

1. **DNS sirf UDP use karta hai** bolna. Mostly UDP; **TCP** bade response aur zone transfer ke liye.
2. **Recursive aur iterative ulta** karna. **Client -> resolver = recursive**, **resolver -> servers = iterative.**
3. **Root server sirf 13 machines** samajhna. **13 addresses (A-M), hazaron instances (anycast).**
4. **CNAME ko IP se map** karna. CNAME **naam se naam** (alias), A record naam se IP.
5. **MX mein bada number = high priority** samajhna. **Kam number = high.**
6. **Cached DNS answer ko "authoritative"** maanna. Resolver ka cached jawab **non-authoritative** hota hai.
7. **HTTP stateful hai** bolna. **Stateless**; state cookies/sessions se.
8. **HTTP aur HTTPS port ulta.** HTTP **80**, HTTPS **443.**
9. **HTTPS mein poora data asymmetric se encrypt** hota hai samajhna. **Sirf handshake mein asymmetric**, data **symmetric.**
10. **POST secure hai** bolna. POST body URL mein nahi dikhti, par **encryption nahi** (HTTPS chahiye).
11. **401 aur 403 same** samajhna.
12. **Padlock = site safe/legit** maanna. Padlock = **encrypted connection + valid certificate**, site ki honesty nahi.
13. **HTTP/2 multiplexing se HOL blocking poori khatam** maanna. TCP level HOL baaki; **HTTP/3 (QUIC) solve** karta hai.
14. **TLS handshake TCP ke pehle** hota hai sochna. **TCP handshake pehle, TLS baad mein** (QUIC mein dono merge).
15. **Fragment (#) server ko jaata hai** bolna. Browser-side hota hai.

---

## 8. Interview Corner

### Frequently Asked Questions

| # | Question | Kitna frequently? |
|---|---|---|
| 1 | DNS kya hai? Kaise kaam karta hai? | **Very frequent** |
| 2 | Browser mein URL type karne par kya hota hai? | **Very frequent** |
| 3 | HTTP vs HTTPS | **Very frequent** |
| 4 | HTTPS / TLS handshake kaise kaam karta hai? | **Very frequent** |
| 5 | GET vs POST | **Very frequent** |
| 6 | HTTP status codes (200, 301, 401, 403, 404, 500, 502, 503) | **Very frequent** |
| 7 | Recursive vs iterative DNS query | Frequent |
| 8 | DNS record types (A, AAAA, CNAME, MX, NS, TXT, PTR) | Frequent |
| 9 | Cookies vs sessions, HTTP stateless | Frequent |
| 10 | Symmetric vs asymmetric encryption | Frequent |
| 11 | HTTP/1.1 vs HTTP/2 vs HTTP/3 | Frequent |
| 12 | Digital certificate aur CA kya hain? | Frequent |
| 13 | DNS caching, TTL | Sometimes |
| 14 | Persistent vs non-persistent connection | Sometimes |
| 15 | Idempotent methods | Sometimes |

### Model Answers

**Q1. DNS?**
"DNS ek distributed hierarchical database hai jo domain names ko IP addresses mein convert karta hai. Browser pehle apne aur OS ke cache dekhta hai, phir local recursive resolver ko query bhejta hai. Resolver cache miss par root server se shuru karta hai, jo TLD server ka referral deta hai, TLD server authoritative server ka referral deta hai, aur authoritative server final IP deta hai. Resolver jawab cache karke client ko deta hai, TTL ke saath."

**Q2. URL type karne par kya hota hai?**
"Browser URL parse karta hai aur cache ya HSTS dekhta hai. Phir DNS se domain ka IP nikalta hai. Phir TCP 3-way handshake hota hai, aur HTTPS ho to TLS handshake. Phir HTTP request bheji jaati hai jo routers se guzarte hue, har hop par MAC badalte hue, aur NAT ke saath server tak jaati hai. Server load balancer, web server aur database se response banata hai. Browser response ko decrypt karke HTML parse karta hai, aur CSS, JS, images ke liye aur requests karke page render karta hai."

**Q3. HTTP vs HTTPS?**
"HTTP plaintext hai aur port 80 par chalta hai, isliye sniffing aur tampering ho sakti hai. HTTPS HTTP ko TLS ke upar chalata hai, port 443, jisse confidentiality, integrity aur server authentication milti hai, certificate ke saath."

**Q4. TLS handshake?**
"Client ClientHello bhejta hai TLS version, cipher suites aur random ke saath. Server ServerHello, apna certificate aur random bhejta hai. Client certificate ko CA chain, validity aur domain se verify karta hai, phir key exchange karta hai, jisse dono taraf same session keys nikalte hain. Finished messages ke baad saara data symmetric encryption se bheja jaata hai. Public key crypto sirf handshake mein authentication aur key exchange ke liye hota hai."

**Q5. GET vs POST?**
"GET data URL mein bhejta hai, safe aur idempotent hai, cache aur bookmark hota hai, aur data padhne ke liye use hota hai. POST data request body mein bhejta hai, idempotent nahi, aur form submit, login jaise create ya action ke liye use hota hai. Sensitive data ke liye POST ke saath bhi HTTPS zaroori hai."

**Q6. Status codes?**
"2xx success jaise 200 OK, 201 Created. 3xx redirect jaise 301 permanent, 302 temporary, 304 not modified. 4xx client error jaise 400 bad request, 401 unauthorized, 403 forbidden, 404 not found. 5xx server error jaise 500 internal error, 502 bad gateway, 503 service unavailable, 504 gateway timeout."

**Q7. Recursive vs iterative?**
"Recursive query mein queried server poora kaam karke final answer deta hai, jaise client se local resolver. Iterative mein server jo jaanta hai ya referral deta hai aur querier khud aage puchhta hai, jaise resolver se root, TLD aur authoritative servers."

**Q8. Record types?**
"A record domain ko IPv4 se map karta hai aur AAAA IPv6 se. CNAME alias hai. MX mail server batata hai, jisme kam priority number pehle try hota hai. NS authoritative name servers batata hai. TXT mein SPF, DKIM jaise text hota hai. PTR reverse lookup ke liye hai."

**Q9. Cookies vs sessions?**
"HTTP stateless hai, isliye state ke liye cookies aur sessions use hote hain. Cookie client side par store hoti hai aur har request ke saath jaati hai. Session data server par hota hai aur client ke paas sirf session ID cookie mein hoti hai. Session zyada secure hai."

**Q10. Symmetric vs asymmetric?**
"Symmetric mein ek hi shared key encrypt aur decrypt karti hai, fast hai par key share karna problem hai, jaise AES. Asymmetric mein public aur private key ka pair hota hai, slow hai par key distribution aur authentication ke liye acha hai, jaise RSA. HTTPS dono use karta hai: asymmetric se session key agree hoti hai aur symmetric se data encrypt hota hai."

**Q11. HTTP versions?**
"HTTP/1.0 mein har object ke liye naya TCP connection. HTTP/1.1 mein persistent connections, Host header aur chunked transfer, par head-of-line blocking. HTTP/2 mein ek connection par multiplexing, binary framing aur header compression. HTTP/3 QUIC par UDP ke upar chalta hai, TCP ka head-of-line blocking nahi, built-in TLS 1.3 aur faster handshake."

**Q12. Certificate aur CA?**
"Digital certificate ek document hai jo batata hai ki ek public key kis domain ki hai, aur jisme issuer, validity aur CA ka signature hota hai. CA ek trusted third party hai jo certificate sign karti hai. Browser chain of trust se verify karta hai ki certificate trusted root CA tak jaata hai, expire nahi hua, aur domain match karta hai."

**Q13. DNS caching aur TTL?**
"Resolvers aur OS DNS answers ko TTL tak cache karte hain, jisse delay aur root/TLD load kam hota hai. TTL kam rakho to changes jaldi reflect hote hain par queries zyada hoti hain, aur bada rakho to load kam par change slow propagate hota hai."

**Q14. Persistent vs non-persistent?**
"Non-persistent mein har object ke liye naya TCP connection hota hai, jisse har object ke liye 2 RTT lagte hain. Persistent mein ek connection par kai requests hote hain, to handshake sirf ek baar. HTTP/1.1 mein default persistent hai."

**Q15. Idempotent methods?**
"Idempotent wo method hai jise baar-baar bhejne se bhi server par result ek baar ke barabar hota hai. GET, HEAD, PUT, DELETE, OPTIONS idempotent hain. POST nahi hai, jaise payment ya order create baar-baar karne se multiple orders ban sakte hain."

### Cross-question Traps

1. **"DNS UDP ya TCP?"** Trap. **Sahi:** Dono. Normal queries UDP 53; large responses/zone transfers TCP 53 (aur DoT TCP 853).
2. **"HTTPS mein data public key se encrypt hota hai na?"** **Sahi:** Nahi, data symmetric key se; public key sirf handshake mein.
3. **"HTTPS website 100% safe hoti hai?"** **Sahi:** Nahi, sirf transport encrypted aur server authenticated hai; site phishing/malicious ho sakti hai.
4. **"Cookie hamesha server ko bhejna zaroori hai?"** **Sahi:** Cookie domain/path/Secure/SameSite rules ke hisaab se bheji jaati hai.
5. **"HTTP stateless hai to login kaise yaad rehta hai?"** **Sahi:** Cookies/session ID ya tokens se, har request ke saath bheje jaate hain.
6. **"`https://` URL mein DNS lookup kab hota hai, TLS ke baad?"** **Sahi:** Pehle. DNS -> TCP -> TLS -> HTTP.
7. **"Reverse DNS kaise hota hai?"** **Sahi:** IP ke octets ulte karke `in-addr.arpa` mein PTR record.

---

## 9. MCQ Practice

**Q1.** DNS ka default port?
(a) 25 (b) 53 (c) 80 (d) 443
**Ans: (b).**

**Q2.** DNS queries ke liye default transport?
(a) TCP (b) UDP (c) ICMP (d) SCTP
**Ans: (b).**

**Q3.** Domain ko IPv6 se kaun sa record map karta hai?
(a) A (b) AAAA (c) CNAME (d) MX
**Ans: (b).**

**Q4.** Mail server batane wala record?
(a) NS (b) MX (c) TXT (d) PTR
**Ans: (b).**

**Q5.** Client se local resolver tak query kaisi hoti hai?
(a) Iterative (b) Recursive (c) Broadcast (d) Multicast
**Ans: (b).**

**Q6.** HTTP status 404 ka matlab?
(a) Server error (b) Not Found (c) Forbidden (d) Redirect
**Ans: (b).**

**Q7.** Permanent redirect ka code?
(a) 200 (b) 301 (c) 302 (d) 304
**Ans: (b).**

**Q8.** HTTP ke baare mein sahi?
(a) Stateful (b) Stateless (c) Encrypted by default (d) Sirf UDP par
**Ans: (b).**

**Q9.** HTTPS ka default port?
(a) 80 (b) 8080 (c) 443 (d) 21
**Ans: (c).**

**Q10.** HTTPS mein bulk data kis se encrypt hota hai?
(a) RSA public key (b) Symmetric session key (c) Hash (d) Digital signature
**Ans: (b).**

**Q11.** Kaun sa HTTP version QUIC use karta hai?
(a) 1.0 (b) 1.1 (c) 2 (d) 3
**Ans: (d).**

**Q12.** HTTP/1.1 mein kaun sa header mandatory hai?
(a) Cookie (b) Host (c) Accept (d) Referer
**Ans: (b).**

**Q13.** Idempotent method nahi hai?
(a) GET (b) PUT (c) DELETE (d) POST
**Ans: (d).**

**Q14.** "403" ka matlab?
(a) Login chahiye (b) Access forbidden (c) Not found (d) Gateway timeout
**Ans: (b).**

**Q15.** Certificate ko sign kaun karta hai?
(a) Browser (b) CA (c) DNS (d) ISP
**Ans: (b).**

**Q16.** Non-persistent HTTP mein ek object ke liye kitne RTT (transmission ignore)?
(a) 1 (b) 2 (c) 3 (d) 4
**Ans: (b).**

**Q17.** TLS 1.3 handshake kitne RTT?
(a) 0 (b) 1 (c) 2 (d) 3
**Ans: (b).**

**Q18.** Reverse DNS ke liye kaun sa domain?
(a) in-addr.arpa (b) reverse.com (c) ptr.net (d) arpa.in
**Ans: (a).**

**Q19.** `HttpOnly` cookie attribute kya rokta hai?
(a) JavaScript se cookie padhna (b) HTTPS use (c) Expiry (d) Cross-site bhejna
**Ans: (a).**

**Q20.** DNS cache poisoning kya hai?
(a) Server crash (b) Resolver cache mein fake record daalna (c) Packet sniffing (d) DHCP attack
**Ans: (b).**

---

## 10. Quick Revision Cheat-Sheet

- **DNS:** naam -> IP, hierarchical (Root -> TLD -> Authoritative), **port 53** (UDP, TCP bade/AXFR), resolver caches with **TTL.** **Client -> resolver recursive**, **resolver -> servers iterative.** Records: **A, AAAA, CNAME (alias), MX (kam = high), NS, TXT (SPF/DKIM), PTR (reverse, in-addr.arpa), SOA.** 13 root addresses (A-M), anycast. `nslookup`, `dig +trace`.
- **HTTP:** request-response, **stateless**, TCP **80.** Request = line + headers + blank + body; Response = status line + headers + blank + body. **Methods:** GET/HEAD (safe), POST (non-idempotent), PUT/DELETE (idempotent), PATCH, OPTIONS. **Codes:** 2xx OK, 3xx redirect (301 perm, 302 temp, 304 not modified), 4xx client (400, **401 login**, **403 forbidden**, 404), 5xx server (500, 502, 503, 504).
- **State:** cookies (client, Set-Cookie/Cookie; Secure, HttpOnly, SameSite) vs sessions (server, session ID). **Caching:** If-Modified-Since/ETag -> 304, Cache-Control.
- **Versions:** 1.0 non-persistent, **1.1 persistent + Host header**, **2 multiplexing + HPACK + binary**, **3 QUIC/UDP, no TCP HOL, 0-RTT.** Page-load: non-persistent = 2 RTT/object; persistent = 1 RTT/object; pipelining = ~1 RTT for all.
- **HTTPS = HTTP + TLS, port 443.** Provides confidentiality, integrity, authentication. **Hybrid:** asymmetric (handshake, key exchange, signatures) + symmetric (data, AES). **Certificate (X.509), CA, chain of trust**, checks: signature, validity, domain, revocation. **TLS 1.2 = 2 RTT, TLS 1.3 = 1 RTT**; forward secrecy = ECDHE.
- **First-byte RTTs:** HTTP 2, HTTPS TLS1.2 = 4, TLS1.3 = 3, HTTP/3 = 2 (0-RTT = 1).
- **URL walkthrough:** parse -> cache/HSTS -> DNS -> routing/ARP -> TCP -> TLS -> HTTP -> server -> response -> render.

---

> **Part 8A complete.** Next: **Part 8B: Application Layer II** (FTP, SMTP, POP3, IMAP, Telnet vs SSH, SNMP, WebSockets, REST API basics, CDN, proxy vs reverse proxy, load balancer, web caching). Bolo **"next"**.
