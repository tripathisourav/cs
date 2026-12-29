# Part 9: Network Security (Placement-Level)

> Computer Networks for Placements | Hinglish notes | Part 9 of 18
> Is part mein: CIA triad, cryptography basics (symmetric, asymmetric, Diffie-Hellman, RSA), hashing, digital signatures, certificates/PKI, firewalls, IDS/IPS, VPN (IPsec), common attacks (DoS/DDoS, MITM, spoofing, ARP poisoning, DNS spoofing, phishing, sniffing, SQL injection), SSL/TLS recap, WPA2/WPA3, aur solved numericals.
> **Note:** Ye notes **defensive understanding** ke liye hain. Koi bhi scan/test tool sirf **apne ya authorized systems** par chalao.
> Pichhla part (8B): FTP, email, SSH, SNMP, WebSockets, REST, CDN, proxy, LB, caching.

---

## 1. Security Basics

### 1.1 Network Security kya hai?
**Network security** = network aur usse guzarte data ko **unauthorized access, misuse, modification, aur disruption** se bachane ke tareeke (policies, tools, protocols).

### 1.2 Analogy
**Ghar ki security:** Gate par guard (firewall), ghar ke andar CCTV aur alarm (IDS/IPS), tijori mein ya locker mein keemti saaman (encryption), aur ID check karke andar aane dena (authentication).

### 1.3 CIA Triad (BAHUT important)

| Goal | Matlab | Kaise achieve | Attack example |
|---|---|---|---|
| **Confidentiality** | Sirf authorized log data padh sakein | **Encryption**, access control | Sniffing, data breach |
| **Integrity** | Data beech mein **badla na jaye** | **Hashing, digital signature, MAC** | MITM tampering |
| **Availability** | Service **hamesha uplabdh** rahe | Redundancy, backups, DDoS protection | **DoS/DDoS**, ransomware |

### 1.4 Aur zaroori terms

| Term | Matlab |
|---|---|
| **Authentication** | "Tum kaun ho?" (identity prove karna) |
| **Authorization** | "Tumhe kya karne ki permission hai?" |
| **Accounting/Auditing** | "Tumne kya kiya?" (logs) |
| **AAA** | Authentication + Authorization + Accounting (**RADIUS** UDP 1812/1813, **TACACS+** TCP 49) |
| **Non-repudiation** | Sender baad mein inkaar na kar sake ("maine nahi bheja") (**digital signature**) |
| **Threat / Vulnerability / Risk** | Threat = khatra (hacker); Vulnerability = kamzori (unpatched software); Risk = dono ka milkar nuksan ka chance |
| **Zero-day** | Aisi kamzori jiska abhi tak patch nahi aaya |

**Authentication factors:** **Something you know** (password, PIN), **something you have** (phone OTP, smart card), **something you are** (fingerprint, face). **MFA (Multi-Factor Authentication)** = kam se kam do alag factors.

### 1.5 Attack types
- **Passive attack:** Sirf **sunna/dekhna**, data badalna nahi (sniffing, traffic analysis). **Detect karna mushkil**, prevent encryption se.
- **Active attack:** **Data badalna/inject karna ya service rokna** (MITM, DoS, replay, spoofing). **Detect aasaan**, prevent mushkil.

### 1.6 Security principles
- **Defense in depth** (kai layers: firewall + IDS + encryption + antivirus)
- **Least privilege** (sirf zaroori permission)
- **Default deny** (jo allowed nahi wo blocked)
- **Zero Trust** ("never trust, always verify", network ke andar wale ko bhi nahi)
- **Segmentation** (VLAN/DMZ se network todna)

---

## 2. Cryptography Basics

### 2.1 Ye kya hai?
**Cryptography** = data ko aisi form (**ciphertext**) mein badalna jo bina **key** ke samajh na aaye. **Plaintext** --(encrypt, key)--> **Ciphertext** --(decrypt, key)--> **Plaintext.**

### 2.2 Chhota example: Caesar cipher (concept)
Har letter ko `k` jagah aage khiska do. `k = 3`: `A->D`, `B->E`, ... `HELLO` -> **`KHOOR`**. (Bahut kamzor, sirf concept samajhne ke liye; 25 keys try karke tod sakte hain.)

### 2.3 Symmetric Key Cryptography
- **Ek hi shared secret key** encrypt aur decrypt dono ke liye.
- **Fast**, bulk data ke liye. **Problem:** key **dono tak safely kaise pahunchein (key distribution)?**
- **Algorithms:** **AES** (current standard; block size **128 bit**, key **128/192/256 bit**, rounds 10/12/14), **DES** (56-bit key, **ab insecure**), **3DES** (legacy), ChaCha20 (stream).
- **Block cipher modes:** ECB (insecure, patterns leak), **CBC**, **CTR/GCM** (GCM = encryption + authentication).
- **Keys ki ginti:** n users aapas mein secure baat karein to symmetric mein **n(n-1)/2 keys** chahiye (scale nahi karta).

### 2.4 Asymmetric (Public Key) Cryptography
- **Key pair: Public key (sabko do) + Private key (secret).**
- Ek se encrypt, **dusri se decrypt.**
  - **Confidentiality:** **Receiver ke public key** se encrypt -> sirf receiver ki **private key** se decrypt.
  - **Digital signature:** **Sender ki private key** se sign -> **sender ke public key** se verify.
- **Slow**, isliye chhota data (keys, hashes) ke liye. **Algorithms:** **RSA** (2048+ bit), **ECC** (chhoti key, same security: 256-bit ECC ~ 3072-bit RSA), **Diffie-Hellman** (key exchange), DSA/ECDSA.
- **Keys ki ginti:** n users ke liye sirf **2n keys** (har user ke paas ek pair).

### 2.5 Symmetric vs Asymmetric

| Point | Symmetric | Asymmetric |
|---|---|---|
| Keys | **Ek shared key** | **Public + Private pair** |
| Speed | **Bahut tez** | **Slow** |
| Key distribution | **Problem** | Aasan (public key open) |
| Keys (n users) | **n(n-1)/2** | **2n** |
| Use | **Bulk data** encryption | **Key exchange, signatures, authentication** |
| Examples | AES, DES, 3DES | RSA, ECC, DH, DSA |
| Key size (typical) | 128-256 bit | 2048-4096 bit (RSA) |

> **Hybrid approach (practice):** Asymmetric se **session key** safely exchange, phir symmetric se data. (**TLS, SSH, PGP** aisa hi karte hain.)

### 2.6 Diffie-Hellman Key Exchange
**Idea:** Do parties **public channel par** baat karke ek **shared secret** nikaal lete hain, bina secret directly bheje.
1. Public: prime **p**, generator **g**.
2. Alice secret **a** chunti hai, bhejti hai **A = g^a mod p**. Bob secret **b**, bhejta hai **B = g^b mod p**.
3. Alice: **s = B^a mod p**. Bob: **s = A^b mod p**. Dono ka **same s** (= g^(ab) mod p).
- Eavesdropper ko p, g, A, B pata hain, par **a ya b nikaalna (discrete log) mushkil.**
- **Kamzori:** **Authentication nahi** deta -> **MITM** ho sakta hai (isliye certificates/signatures saath chahiye). **Ephemeral DH (DHE/ECDHE)** se **forward secrecy.**

### 2.7 RSA (concept + chhota numerical)
1. Do primes **p, q** chuno, **n = p x q**, **phi = (p-1)(q-1)**.
2. **e** chuno (**gcd(e, phi) = 1**). **d** nikalo: **e x d = 1 (mod phi)**.
3. **Public key = (e, n)**, **Private key = (d, n)**.
4. **Encrypt:** `c = m^e mod n`. **Decrypt:** `m = c^d mod n`.
- Security **n ko factor karne ki mushkil** par based hai.

---

## 3. Hashing

### 3.1 Ye kya hai?
**Hash function** kisi bhi size ke data ko **fixed size ke "fingerprint" (digest)** mein badalta hai. **One-way** (digest se original nahi nikal sakte).

### 3.2 Properties
| Property | Matlab |
|---|---|
| **Deterministic** | Same input -> same hash |
| **Fixed output** | Input chahe 1 byte ho ya 1 GB, output size fixed |
| **One-way (pre-image resistance)** | Hash se data nahi nikal sakte |
| **Avalanche effect** | Input mein ek bit badla -> hash bilkul alag |
| **Collision resistance** | Do alag inputs ka same hash dhundna practically impossible |

### 3.3 Common algorithms

| Algorithm | Output | Status |
|---|---|---|
| **MD5** | 128 bit (32 hex chars) | **Broken** (collisions), sirf checksums, security ke liye nahi |
| **SHA-1** | 160 bit (40 hex) | **Broken/deprecated** |
| **SHA-256 (SHA-2)** | 256 bit (64 hex) | **Secure, widely used** |
| **SHA-512** | 512 bit (128 hex) | Secure |
| **SHA-3** | 224-512 bit | Latest standard |

**Uses:** **Integrity check** (file download hash), **password storage**, **digital signatures**, blockchain, **HMAC.**

### 3.4 Hash vs Encryption

| Point | Hashing | Encryption |
|---|---|---|
| Reversible? | **Nahi (one-way)** | **Haan** (key se decrypt) |
| Key | Nahi (HMAC mein haan) | **Haan** |
| Output size | **Fixed** | Input ke hisaab se |
| Goal | **Integrity**, verification | **Confidentiality** |

### 3.4.1 Password storage (important)
- Password **plaintext mein kabhi store mat karo.** **Hash** karke store karo.
- Sirf hash kaafi nahi: **rainbow tables / precomputed attacks.** Isliye **Salt** (har user ke liye random value, hash se pehle jodo) + **slow hash** (**bcrypt, scrypt, Argon2, PBKDF2**) use karo.
- **Salt** ka fayda: same password ka alag-alag hash, precomputed tables bekaar.

### 3.5 HMAC
**HMAC = Hash + secret key.** Sender aur receiver ke paas **shared key**, message ke saath **HMAC tag** bhejte hain. Receiver recompute karke match karta hai. **Integrity + authentication** (par non-repudiation nahi, kyunki key dono ke paas hai).

---

## 4. Digital Signature aur PKI

### 4.1 Digital Signature
**Ye kya hai?** Message ke **hash ko sender ki private key se encrypt (sign)** karna. Receiver **sender ke public key se verify** karta hai.

```
SENDER (Alice)                                    RECEIVER (Bob)
 Message --hash--> H1                              Message --hash--> H2
 H1 --sign (Alice ki PRIVATE key)--> Signature     Signature --verify (Alice ki PUBLIC key)--> H1'
 Send: Message + Signature  ------------------>    H2 == H1' ?  Haan = valid, nahi = tampered/fake
```

**Kya milta hai:**
| Property | Kaise |
|---|---|
| **Authentication** | Sirf Alice ki private key se ye signature ban sakta tha |
| **Integrity** | Message badla to hash match nahi karega |
| **Non-repudiation** | Alice baad mein inkaar nahi kar sakti |
| **Confidentiality** | **Nahi** milta (message plaintext hai, encrypt alag se karna padega) |

### 4.2 Keys ka sahi use (yaad rakho)

| Kaam | Kaun si key |
|---|---|
| Alice **Bob ko encrypted message** bheje | **Bob ki PUBLIC key** se encrypt |
| Bob wo message **decrypt** kare | **Bob ki PRIVATE key** se |
| Alice **sign** kare | **Alice ki PRIVATE key** se |
| Bob **signature verify** kare | **Alice ki PUBLIC key** se |

### 4.3 Digital Certificate aur PKI
- **Certificate (X.509)** public key ko ek identity (domain/person) se **bind** karta hai, **CA ke signature** ke saath (Part 8A mein detail).
- **PKI (Public Key Infrastructure):** CA (certificate jaari), RA (identity verify), certificate store, **revocation** (**CRL / OCSP** se pata chalta hai certificate revoke hua ya nahi).
- **Chain of trust:** Root CA -> Intermediate CA -> Website certificate.

### 4.4 SSL/TLS recap (Part 8A ke saath jod ke)
**TLS** transport (TCP) par **confidentiality (symmetric AES), integrity (MAC/AEAD), authentication (certificate)** deta hai. Handshake: **hellos -> certificate -> key exchange (asymmetric/ECDHE) -> session keys -> encrypted data.** **TLS 1.3** = 1 RTT, sirf ECDHE (forward secrecy). **SSL deprecated.**
- **TLS par attacks (naam):** SSL stripping (HTTPS ko HTTP downgrade; **HSTS** se rokte hain), downgrade attacks, expired/forged certs, **Heartbleed** (OpenSSL bug).

---

## 5. Firewalls

### 5.1 Ye kya hai?
**Firewall** ek security device/software hai jo **network traffic ko rules ke hisaab se allow ya block** karta hai. **Trusted (internal) aur untrusted (Internet) network ke beech** rakha jaata hai.

### 5.2 Analogy
**Society ka gate:** Guard har aane wale ka naam, kaam aur flat number dekhta hai aur rules ke hisaab se andar jaane deta hai ya mana kar deta hai.

### 5.3 Types

| Type | Kaise kaam karta hai | Layer | Faayda / Nuksan |
|---|---|---|---|
| **Packet-filtering (stateless)** | Har packet ko **alag se** dekhta hai: **source/dest IP, port, protocol** rules (ACL) se | L3/L4 | **Fast, simple**; connection context nahi samajhta, spoofing se dhoka khaa sakta hai |
| **Stateful inspection** | **Connection state table** rakhta hai (TCP handshake, established connections). Sirf valid connections ke packets allow | L3/L4 (+) | **Zyada secure**, return traffic auto-allow; thoda zyada resources |
| **Application-layer / Proxy firewall** | **Application data (HTTP, FTP)** tak dekhta hai, beech mein proxy ban ke | L7 | **Deep inspection**, content filtering; **slow**, resource-heavy |
| **NGFW (Next-Gen)** | Stateful + **DPI**, IPS, application awareness, user identity, malware filtering | L3-L7 | Zyada features, mehenga |
| **WAF (Web Application Firewall)** | **HTTP/HTTPS traffic** specifically (SQLi, XSS filter) | L7 | Web apps ke liye |

- **Host-based firewall** (ek device par, Windows Defender Firewall, iptables) vs **Network firewall** (poore network ke liye).
- **Default deny** best practice: sirf zaroori traffic allow.

### 5.4 DMZ (Demilitarized Zone)
Public-facing servers (web, mail) ko **alag network (DMZ)** mein rakhte hain, **internal network aur Internet ke beech.** Agar DMZ server compromise ho, to attacker seedha internal LAN tak nahi pahunchta.

```
 Internet --- [Firewall] --- DMZ (Web, Mail, DNS servers)
                  |
              Internal LAN (PCs, DB servers)
```

### 5.5 ACL rule (example)
Rules **upar se neeche, pehla match** lagta hai, end mein **implicit deny.**
```
1. ALLOW  TCP  any -> 192.168.1.10 : 80
2. ALLOW  TCP  any -> 192.168.1.10 : 443
3. DENY   TCP  any -> any          : 23      (Telnet band)
4. DENY   ALL  (implicit deny)
```

### 5.6 Stateless vs Stateful firewall

| Point | Stateless | Stateful |
|---|---|---|
| Decision | **Har packet alag** (rules se) | **Connection state** ke saath |
| Return traffic | Alag rule chahiye | **Auto-allow** (established) |
| Speed | Zyada fast | Thoda slow |
| Security | Kam | **Zyada** |
| Table | Nahi | **State table** |

---

## 6. IDS aur IPS

### 6.1 Ye kya hain?
- **IDS (Intrusion Detection System):** Network/system ko **monitor karke suspicious activity detect** karta hai aur **alert** deta hai. **Passive** (traffic ki copy dekhta hai, block nahi karta).
- **IPS (Intrusion Prevention System):** IDS jaisa, par **inline** baitha hai aur **malicious traffic ko block/drop** kar deta hai (**active**).

**Analogy:** IDS = **CCTV + alarm** (chor dikhne par bajta hai). IPS = **CCTV + automatic gate lock** (chor ko roak bhi deta hai).

### 6.2 Detection methods
| Method | Kaise | Pros/Cons |
|---|---|---|
| **Signature-based** | Known attack patterns (virus signature) match | Accurate known attacks par, **naye (zero-day) nahi pakadta** |
| **Anomaly-based** | Normal behavior seekhta hai, deviation = suspicious | Naye attacks pakad sakta hai, **false positives zyada** |
| **Hybrid** | Dono | Behtar |

### 6.3 Types
- **NIDS/NIPS** (Network-based, network traffic), **HIDS/HIPS** (Host-based, ek machine ke logs/files/processes).
- **False Positive** = galat alarm (normal traffic ko attack bola); **False Negative** = asli attack miss.

### 6.4 IDS vs IPS vs Firewall

| Point | Firewall | IDS | IPS |
|---|---|---|---|
| Kaam | Rules se **allow/deny** | **Detect + alert** | **Detect + block** |
| Position | Network edge (inline) | **Out-of-band** (copy/mirror) | **Inline** |
| Action | Block/allow | Sirf alert | **Block/drop** |
| Dekhta kya hai | Headers/ports/state | Pattern/behavior | Pattern/behavior |
| Traffic par asar | Haan | **Nahi** (passive) | Haan (latency add) |

> **Honeypot:** Jaan-bujh kar banaya **nakli vulnerable system** jo attackers ko lalchata hai taaki unki techniques dekhi/study ki ja sakein.

---

## 7. VPN (Virtual Private Network)

### 7.1 Ye kya hai?
**VPN** public network (Internet) par **encrypted "tunnel"** banata hai, jisse data **private network jaisa secure** travel karta hai.

### 7.2 Analogy
Highway par ek **sealed, tinted-glass armoured van** jisme aapka saaman jaa raha hai. Bahar se raaste mein koi dekh nahi sakta andar kya hai.

### 7.3 Kyun zaroori hai?
- **Confidentiality** public WiFi par.
- **Remote employees** ko office network se secure jodna.
- **Do offices (branches)** ko Internet par secure jodna (leased line ki jagah).
- IP chhupana, geo-restrictions.

### 7.4 Types
| Type | Kaise |
|---|---|
| **Remote-access VPN** | Ek user (laptop) -> company network |
| **Site-to-site VPN** | Ek office network <-> doosra office network (gateways ke beech) |

### 7.5 Tunneling aur Encryption
- **Tunneling:** Original packet ko **ek naye packet ke andar encapsulate** karna (naya outer header).
- **Encryption:** Andar ka packet encrypt.

### 7.6 VPN protocols

| Protocol | Notes |
|---|---|
| **IPsec** | Network layer, **IP packets** secure. Do protocols: **AH** (IP protocol **51**, authentication + integrity, **encryption nahi**), **ESP** (IP protocol **50**, **encryption + integrity/authentication**). **IKE** (**UDP 500**, NAT-T par **4500**) keys negotiate karta hai |
| **SSL/TLS VPN (OpenVPN, etc.)** | Transport/app level, **TLS** par, firewall-friendly (port 443 ho sakta) |
| **WireGuard** | Modern, fast, simple |
| **L2TP/IPsec** | L2TP tunnel + IPsec encryption |
| **PPTP** | **Purana, insecure (obsolete)** |

**IPsec modes:**
| Mode | Matlab | Use |
|---|---|---|
| **Transport mode** | Sirf **payload** protect, **original IP header** same | Host-to-host |
| **Tunnel mode** | **Poora original IP packet** encrypt, **naya outer IP header** | **Site-to-site VPN gateways** |

### 7.7 VPN vs Proxy
| Point | VPN | Proxy |
|---|---|---|
| Encryption | **Haan** (poore device ka traffic) | Aksar nahi |
| Scope | **System-wide** (sab apps) | Per-app (browser) |
| Layer | Network (IPsec) / Transport | Application (HTTP) / session (SOCKS) |
| Use | Security, remote access | Caching, filtering, anonymity |

> **Split tunneling:** Sirf company traffic VPN se, baaki seedha Internet se.

---

## 8. Common Network Attacks aur Defense

### 8.1 Malware (quick table)

| Type | Kya hai |
|---|---|
| **Virus** | Host file se chipak ke phailta hai, **user action** se chalta |
| **Worm** | **Khud se phailta hai network par**, host file nahi chahiye |
| **Trojan** | **Useful dikhne wala** par andar malicious |
| **Ransomware** | Files **encrypt** karke ransom maangta hai |
| **Spyware / Keylogger** | Chupke se info/keystrokes churata hai |
| **Rootkit** | Deep chhup kar admin access banaye rakhta hai |
| **Botnet** | Infected machines ka network (**DDoS** ke liye) |

### 8.2 Sniffing (Packet Sniffing)
- **Passive attack:** Network traffic **capture** karna (**Wireshark, tcpdump**, NIC **promiscuous mode** mein).
- **Plaintext protocols** (HTTP, FTP, Telnet, POP3) par passwords/data dikhta hai. Hub networks mein aasan, switch mein (ARP poisoning/MAC flooding se).
- **Defense:** **Encryption (HTTPS, SSH, VPN)**, switches, port security, WPA2/3.

### 8.3 Spoofing (naqli pehchaan)

| Type | Kya |
|---|---|
| **IP spoofing** | Fake source IP (DoS, reflection attacks) |
| **MAC spoofing** | Fake MAC (filter bypass) |
| **ARP spoofing** | Fake ARP replies (neeche detail) |
| **DNS spoofing** | Fake DNS answers (neeche) |
| **Email spoofing** | Fake "From" address (phishing) |
- **Defense:** **Ingress/egress filtering (uRPF)**, **SPF/DKIM/DMARC**, DNSSEC, port security.

### 8.4 ARP Poisoning (ARP Spoofing)
**Kyun possible?** ARP mein **koi authentication nahi** (Part 4B).
**Kaise:**
1. Attacker LAN mein hai. Victim ko **fake ARP reply** bhejta hai: "**Gateway ka IP (192.168.1.1) is mere (attacker ke) MAC par hai.**"
2. Gateway ko bhi fake reply: "Victim ka IP mere MAC par hai."
3. Dono ka traffic **attacker se hokar** jaata hai -> **MITM** (sniff/modify).
```
 Normal : [Victim] <----------> [Gateway]
 Attack : [Victim] <--> [ATTACKER] <--> [Gateway]
```
**Defense:** **Dynamic ARP Inspection (DAI)** (switch par), **static ARP entries** (critical hosts), **port security**, **DHCP snooping**, **encryption (HTTPS/VPN)**, ARP monitoring tools.

### 8.5 DNS Spoofing / Cache Poisoning
**Kaise:** Attacker resolver ke cache mein **fake DNS record** daal deta hai (resolver ke asli answer se pehle **forged response** bhejke, query ID/port guess karke). Phir users `bank.com` kholte hain to **attacker ke fake server** par jaate hain.
**Defense:** **DNSSEC** (records digitally signed), **source port + transaction ID randomization**, **DoH/DoT**, trusted resolvers, short TTL / cache flush, HTTPS certificate check (fake site ka cert match nahi karega).

### 8.6 MITM (Man-in-the-Middle)
Attacker **do parties ke beech** chupke se baitha hai, data **padhta/badalta** hai.
- **Tareeke:** ARP poisoning, **rogue AP / Evil Twin** (nakli WiFi, same naam), DNS spoofing, **SSL stripping**, compromised router.
- **Defense:** **HTTPS/TLS + certificate validation, HSTS**, VPN, WPA2/3, DAI, **public WiFi par sensitive kaam na karo**, certificate warnings ko ignore na karo.

### 8.7 DoS aur DDoS
- **DoS:** Ek source se service ko **unavailable** banana. **DDoS (Distributed):** **Kai compromised machines (botnet)** se ek saath. **Availability** par attack.

| Category | Attack | Kaise |
|---|---|---|
| **Volumetric** | UDP flood, ICMP flood, **Amplification/Reflection** (DNS, NTP, Memcached) | **Bandwidth bhar do** |
| | **Smurf** | ICMP echo **broadcast** par **spoofed source (victim)**, sab replies victim ko |
| **Protocol** | **SYN flood** (Part 7B), Ping of Death | Server/firewall ke **resources/state** khatam |
| **Application layer** | **HTTP flood**, **Slowloris** (adhoore headers bhej ke connections hold) | Web server ke connections/CPU khatam |

- **Amplification:** Attacker **chhoti request spoofed IP (victim)** se bhejta hai, server **badi response victim** ko bhejta hai. **Amplification factor = response size / request size.**
- **Defense:** **Rate limiting**, **traffic scrubbing/DDoS protection services**, **CDN/anycast**, **SYN cookies**, **blackholing**, WAF, ingress filtering (anti-spoofing), capacity badhana, redundancy.

### 8.8 Phishing aur Social Engineering
**Phishing:** Fake email/SMS/website se **password, OTP, card details** churana (bank/company ban ke).

| Type | Matlab |
|---|---|
| **Spear phishing** | **Specific person/company** ko targeted |
| **Whaling** | **Bade officers (CEO)** ko targeted |
| **Vishing / Smishing** | Voice call / **SMS** se |
| **Clone phishing** | Asli email ki copy mein malicious link |

**Pehchan:** Urgent/darane wala message, galat spelling, **suspicious sender/URL** (`paypa1.com`), unexpected attachment, personal info maangna.
**Defense:** **User awareness**, **MFA**, email filtering/SPF-DKIM-DMARC, URL check karna, password manager, "link click mat karo, site khud type karo".
**Social engineering:** Technology nahi, **insaan** ko target (pretexting, baiting, tailgating).

### 8.9 SQL Injection (basics)
**Kya hai?** Web app **user input ko seedha SQL query mein jod deti hai**, attacker aisa input deta hai jo **query ka matlab badal de.** Database leak/modify/delete ho sakta hai.

**Vulnerable code (concept):**
```python
# GALAT: input ko seedha string mein jodna
query = f"SELECT * FROM users WHERE name = '{name}' AND pw = '{pw}'"
```
Attacker `name` mein dalta hai: `' OR '1'='1' --`. Query ban jaati hai:
```sql
SELECT * FROM users WHERE name = '' OR '1'='1' --' AND pw = ''
```
`'1'='1'` hamesha **true** hai aur `--` baaki ko comment bana deta hai -> **bina password ke login.**

**Defense (sahi tareeka):**
```python
# SAHI: parameterized query / prepared statement
cur.execute("SELECT * FROM users WHERE name = ? AND pw = ?", (name, pw))
```
- **Prepared statements/parameterized queries** (data aur code alag), **input validation**, **least privilege** DB user, ORM, **WAF**, error messages chhupana, **password hash** compare karna.

### 8.10 XSS aur CSRF (naam + ek line)
- **XSS (Cross-Site Scripting):** Attacker **malicious JavaScript** website mein inject karta hai jo **doosre users ke browser mein chalti hai** (cookies churana). Defense: **output encoding/escaping**, CSP, **HttpOnly cookies.**
- **CSRF (Cross-Site Request Forgery):** User ke **logged-in browser** se **uske ignore kiye bina** request bhejwana. Defense: **CSRF tokens**, **SameSite cookies**.

### 8.11 Dusre attacks (yaad rakhne ke liye)
| Attack | Idea | Defense |
|---|---|---|
| **Brute force / Dictionary** | Passwords ke saare/common combos try | **Strong passwords, lockout, MFA, rate limiting** |
| **Credential stuffing** | Leak hue passwords doosre sites par try | Unique passwords, MFA |
| **Replay attack** | Pichhla valid message dobara bhejna | **Nonce, timestamp, sequence numbers** |
| **Session hijacking** | Session ID/cookie chura ke user ban jaana | HTTPS, **HttpOnly/Secure cookies**, session timeout |
| **MAC flooding** | Switch ki CAM table bhar do -> switch **hub jaisa** ban jaata hai (sniffing) | **Port security** |
| **Port scanning** | Khule ports/services dhundna (nmap) | Firewall, unused ports band, IDS |
| **Rogue DHCP** | Fake DHCP server galat gateway/DNS de | **DHCP snooping** |
| **VLAN hopping** | Ek VLAN se doosre mein ghusna | Trunk config, native VLAN badlo |

---

## 9. Wireless Security: WEP, WPA, WPA2, WPA3

### 9.1 Kyun alag?
Wireless signal **hawa mein** hai, koi bhi **sun sakta hai**, isliye wireless ko **apni encryption + authentication** chahiye.

### 9.2 Evolution

| Standard | Encryption | Key points | Status |
|---|---|---|---|
| **WEP** | **RC4**, 24-bit IV | **Bahut kamzor** (IV chhota, repeat hota hai, minutes mein tut jaata hai) | **Insecure, kabhi mat use karo** |
| **WPA** | **TKIP** (RC4 based) | WEP ka interim fix | **Deprecated** |
| **WPA2** | **AES-CCMP** (128-bit) | Strong encryption. **Personal (PSK):** shared passphrase. **Enterprise (802.1X/RADIUS):** har user ka alag login | **Widely used**; kamzori: **offline dictionary attack** (4-way handshake capture karke weak passphrase guess), **KRACK**, WPS |
| **WPA3** | AES-GCMP (Enterprise mein 192-bit suite) | **SAE (Dragonfly)** handshake: **offline dictionary attack se protection**, **forward secrecy**, **Protected Management Frames mandatory**, **OWE (Enhanced Open)** open networks mein bhi encryption | **Latest, recommended** |

### 9.3 WPA2-Personal vs Enterprise
| Point | Personal (PSK) | Enterprise (802.1X) |
|---|---|---|
| Authentication | **Ek shared passphrase** sab ke liye | **Har user ka username/password ya certificate**, **RADIUS server** |
| Use | Ghar/chhota office | Company/campus |
| Security | Passphrase leak = sab affected | **Behtar**, user-wise revoke |

### 9.4 WPA2 4-way handshake (idea)
Client aur AP **PMK** (passphrase + SSID se bana) se **PTK** (session encryption key) derive karte hain, **nonces** exchange karke, bina key directly bheje. (Attacker ye handshake capture karke **offline passphrase guess** kar sakta hai, isliye **strong passphrase** zaroori; WPA3 SAE isse rokta hai.)

### 9.5 Wireless best practices
- **WPA3 (ya WPA2-AES) + strong passphrase** (12+ chars).
- **WPS band karo** (PIN weak).
- Router **firmware update**, default admin password badlo.
- **Guest network** alag, **SSID hide karna / MAC filtering sirf thodi si madad** (asli security nahi).
- **Rogue AP / Evil twin** se savdhan; public WiFi par **VPN**.

---

## 10. Commands aur Code (defensive demo)

### 10.1 Hashing aur HMAC (Python)
```python
import hashlib, hmac, os

# 1) Plain hash (integrity check)
print(hashlib.sha256(b"hello").hexdigest())
# 2cf24dba5fb0a30e26e83b2ac5b9e29e1b161e5c1fa7425e73043362938b9824   (64 hex = 256 bit)
print(hashlib.md5(b"hello").hexdigest())
# 5d41402abc4b2a76b9719d911017c592   (32 hex = 128 bit, MD5 insecure)

# 2) Avalanche: ek letter badlo, poora hash alag
print(hashlib.sha256(b"hellp").hexdigest())   # bilkul alag output

# 3) HMAC (hash + secret key): integrity + authentication
key = b"shared-secret"
tag = hmac.new(key, b"transfer 500", hashlib.sha256).hexdigest()
ok = hmac.compare_digest(tag, hmac.new(key, b"transfer 500", hashlib.sha256).hexdigest())  # timing-safe compare
print(ok)   # True

# 4) Password hashing with SALT (real apps mein bcrypt/argon2 behtar)
salt = os.urandom(16)
digest = hashlib.pbkdf2_hmac("sha256", b"MyP@ssw0rd", salt, 200_000)   # slow hash (iterations)
print(salt.hex(), digest.hex())
```

### 10.2 SQL injection se bachaav (safe code, sqlite3)
```python
import sqlite3
conn = sqlite3.connect(":memory:")
cur = conn.cursor()
cur.execute("CREATE TABLE users(name TEXT, pw TEXT)")
cur.execute("INSERT INTO users VALUES ('amit', 'secret')")

name = "' OR '1'='1' --"          # attacker input
cur.execute("SELECT * FROM users WHERE name = ? AND pw = ?", (name, "x"))   # parameterized
print(cur.fetchall())             # []  (injection fail, input sirf data maana gaya)
```

### 10.3 Useful commands
```
openssl dgst -sha256 file.txt                 (file ka SHA-256, download integrity verify)
openssl s_client -connect example.com:443     (TLS certificate/version dekhna)
arp -a                                        (ARP table; duplicate MAC dikhe to ARP poisoning ka shak)
nmap -sS 192.168.1.0/24                       (SIRF APNE network par: open ports dekhna)
netstat -an / ss -tan                         (kaun si connections khuli hain)
Wireshark                                     (traffic capture, authorized network par)
```
> `nmap` ya sniffing **sirf apne ya likhit permission wale systems par**; baaki par illegal.

---

## 11. Numericals (Solved)

### Numerical 1: Keys ki ginti (symmetric vs asymmetric)
**Q.** (a) 10 users, (b) 100 users aapas mein secure communication chahte hain. Symmetric aur asymmetric mein kitni keys?

**Solution:**
- Symmetric = n(n-1)/2; Asymmetric = 2n
- (a) n = 10: Symmetric = 10 x 9 / 2 = **45**; Asymmetric = **20**
- (b) n = 100: Symmetric = 100 x 99 / 2 = **4,950**; Asymmetric = **200**

### Numerical 2: Caesar cipher
**Q.** Shift = 3. `HELLO` encrypt karo; `KHOOR` decrypt karo.

**Solution:**
- Encrypt: H(+3)=K, E(+3)=H, L(+3)=O, L(+3)=O, O(+3)=R -> **KHOOR**
- Decrypt = shift 3 peeche: K->H, H->E, O->L, O->L, R->O -> **HELLO**

### Numerical 3: Diffie-Hellman
**Q.** p = 23, g = 5, Alice ka secret a = 4, Bob ka b = 3. Shared secret?

**Solution:**
- Alice A = g^a mod p = 5^4 mod 23 = 625 mod 23 = 625 - 598 = **4**
- Bob B = g^b mod p = 5^3 mod 23 = 125 mod 23 = 125 - 115 = **10**
- Alice: s = B^a mod p = 10^4 mod 23 = 10000 mod 23 = 10000 - 9982 = **18**
- Bob: s = A^b mod p = 4^3 mod 23 = 64 mod 23 = 64 - 46 = **18**
- **Shared secret = 18** (dono ka same ✓).

### Numerical 4: RSA
**Q.** p = 3, q = 11, e = 3. n, phi, d nikalo. m = 4 encrypt karke decrypt karo.

**Solution:**
- n = 3 x 11 = **33**; phi = (3-1)(11-1) = 2 x 10 = **20**
- e = 3 (gcd(3, 20) = 1 ✓). d: 3d mod 20 = 1 -> d = **7** (3 x 7 = 21 = 1 mod 20 ✓)
- Public key = (3, 33), Private key = (7, 33)
- Encrypt: c = 4^3 mod 33 = 64 mod 33 = **31**
- Decrypt: m = 31^7 mod 33. 31 = -2 (mod 33), (-2)^7 = -128; 128 mod 33 = 29 -> -29 mod 33 = **4** ✓ (original message wapas).

### Numerical 5: Password cracking time
**Q.** 8-character password, har char 62 options (a-z, A-Z, 0-9). Attacker 10^9 guesses/second. Worst-case time?

**Solution:**
- Keyspace = 62^8 = **218,340,105,584,896 ~ 2.18 x 10^14**
- Time = 2.18 x 10^14 / 10^9 = **218,340 s** = 218,340 / 3600 = **~60.65 hours** = **~2.5 days**
- Length badhao to exponentially badhta hai (jaise 12 chars: 62^12 ~ 3.2 x 10^21 -> ~100 saal).
- **6-digit PIN:** 10^6 = 10 lakh combinations, par **account lockout** se 3 tries mein safe (3/10^6).

### Numerical 6: Hash lengths aur collision bound
**Q.** (a) MD5, SHA-1, SHA-256, SHA-512 ka hex length? (b) n-bit hash mein collision dhoondhne ke liye lagbhag kitne tries (birthday)?

**Solution:**
- (a) 4 bit = 1 hex char: MD5 128/4 = **32**, SHA-1 160/4 = **40**, SHA-256 256/4 = **64**, SHA-512 512/4 = **128** hex characters.
- (b) Birthday bound ~ **2^(n/2)**: 128-bit hash -> ~**2^64** tries, 256-bit -> ~2^128.

### Numerical 7: DDoS amplification
**Q.** Attacker 60 byte ki DNS request spoofed IP se bhejta hai, server 3000 byte response victim ko bhejta hai. Attacker ke paas 100 Mbps upload. Amplification factor aur victim par traffic?

**Solution:**
- Factor = 3000 / 60 = **50x**
- Victim par traffic = 100 Mbps x 50 = **5000 Mbps = 5 Gbps**

### Numerical 8: AES brute force
**Q.** AES-128 ki key space aur 10^12 keys/second se brute-force time?

**Solution:**
- Keys = 2^128 ~ 3.4 x 10^38
- Time = 3.4 x 10^38 / 10^12 = 3.4 x 10^26 seconds
- Years = 3.4 x 10^26 / (3.15 x 10^7) ~ **1.08 x 10^19 saal** (universe ki umar ~1.4 x 10^10 saal se bahut zyada) -> practically brute force impossible.

### Numerical 9: Firewall ACL evaluation
**Q.** ACL: (1) ALLOW TCP any -> 192.168.1.10:80, (2) ALLOW TCP any -> 192.168.1.10:443, (3) DENY TCP any -> any:23, (4) implicit DENY. Packets:
(a) TCP 8.8.8.8 -> 192.168.1.10:443
(b) TCP 8.8.8.8 -> 192.168.1.20:23
(c) UDP 8.8.8.8 -> 192.168.1.10:53
(d) TCP 1.2.3.4 -> 192.168.1.10:80

**Solution (upar se neeche, first match):**
- (a) Rule 2 match -> **ALLOW**
- (b) Rule 1, 2 match nahi; Rule 3 (port 23) match -> **DENY**
- (c) UDP hai, rule 1-3 (TCP) match nahi -> implicit deny -> **DENY**
- (d) Rule 1 match -> **ALLOW**

### Practice Problems (answers neeche)

1. 50 users: symmetric aur asymmetric keys?
2. Caesar shift 5: `NETWORK` encrypt?
3. RSA: p = 5, q = 7, e = 5, m = 2. n, phi, d, c?
4. DH: p = 17, g = 3, a = 5, b = 6. Shared secret?
5. SHA-512 aur MD5 ka hex length?
6. 6-char password, charset 36 (a-z + 0-9), 10^6 guesses/s. Worst-case time?
7. 40 byte request, 2000 byte response, attacker 20 Mbps. Victim par traffic?
8. Alice ko Bob ke liye (a) message encrypt (b) sign (c) Bob decrypt (d) signature verify, kaun si key?
9. Kaun sa attack SYN flood hai: volumetric, protocol, ya application? Kaun sa CIA goal affect?
10. WPA2 aur WPA3 ke authentication handshake mein kya fark hai?

**Answers:**
1. Symmetric = 50 x 49 / 2 = **1,225**; Asymmetric = **100**
2. N+5=S, E+5=J, T+5=Y, W+5=B, O+5=T, R+5=W, K+5=P -> **SJYBTWP**
3. n = **35**; phi = 4 x 6 = **24**; e x d = 1 mod 24 -> d = **5** (25 mod 24 = 1); c = 2^5 mod 35 = **32**; decrypt: 32^5 mod 35 = **2** ✓
4. A = 3^5 mod 17 = 243 mod 17 = **5**; B = 3^6 mod 17 = 729 mod 17 = **15**; s = B^a = 15^5 mod 17 = **2**; (check: A^b = 5^6 mod 17 = 15625 mod 17 = **2** ✓)
5. SHA-512 = **128 hex**, MD5 = **32 hex**
6. 36^6 = 2,176,782,336 ~ 2.18 x 10^9; / 10^6 = ~**2177 s ~ 36.3 minutes**
7. Factor = 2000/40 = **50x**; traffic = 20 x 50 = **1000 Mbps = 1 Gbps**
8. (a) **Bob ki public**; (b) **Alice ki private**; (c) **Bob ki private**; (d) **Alice ki public**
9. **Protocol attack** (resources/state exhaust); **Availability** par asar.
10. WPA2-PSK mein 4-way handshake **offline dictionary attack ke liye capture** ho sakta hai; WPA3 **SAE** mein har guess ke liye attacker ko **online interaction** chahiye, aur **forward secrecy** milti hai.

---

## 12. Common Mistakes & Confusions

1. **Encryption aur hashing same samajhna.** Encryption reversible (key), hashing one-way.
2. **Digital signature se confidentiality** milti hai sochna. Nahi, sirf authentication, integrity, non-repudiation.
3. **Sign public key se, encrypt private key se** bolna. **Encrypt (receiver ki) public se, sign (sender ki) private se.**
4. **Symmetric keys n(n-1)/2, asymmetric 2n** ulta kar dena.
5. **Diffie-Hellman encrypt karta hai** bolna. Ye **key exchange** hai, authentication nahi deta (MITM).
6. **MD5/SHA-1 ko secure** maanna. Dono **broken**; SHA-256+ use karo.
7. **Password ko encrypt karke store** karna. **Salted slow hash** karo (bcrypt/Argon2).
8. **Firewall IDS ki jagah** maanna. Firewall rules se allow/deny; IDS detect+alert; IPS detect+block.
9. **IDS inline block karta hai** sochna. IDS **passive/alert**; IPS **inline/block**.
10. **VPN anonymity guarantee** maanna. VPN provider ko traffic dikh sakta hai; ye mainly secure tunnel hai.
11. **HTTPS = website safe** maanna. Phishing sites bhi HTTPS rakh sakti hain.
12. **DoS aur DDoS same** maanna. DDoS **distributed** (botnet) hota hai.
13. **ARP poisoning internet par** sochna. **Local network (LAN)** ka attack hai.
14. **SSID hide karna / MAC filtering = security** maanna. Bahut kamzor, asli security WPA2/3 se.
15. **WPA3 mein SAE = same PSK** maanna. SAE **PSK ki jagah** hai aur offline attacks se bachata hai.
16. **Virus aur worm same.** Worm khud network par phailta hai; virus ko host file/user action chahiye.
17. **SQL injection sirf login form** par sochna. Koi bhi input jo query mein jaaye.

---

## 13. Interview Corner

### Frequently Asked Questions

| # | Question | Kitna frequently? |
|---|---|---|
| 1 | CIA triad | **Very frequent** |
| 2 | Symmetric vs asymmetric encryption | **Very frequent** |
| 3 | Hashing vs encryption | **Very frequent** |
| 4 | Digital signature kaise kaam karta hai? | **Very frequent** |
| 5 | Firewall kya hai, types | **Very frequent** |
| 6 | IDS vs IPS | **Very frequent** |
| 7 | VPN kya hai, kaise kaam karta hai | **Very frequent** |
| 8 | DoS vs DDoS, defense | **Very frequent** |
| 9 | MITM attack | Frequent |
| 10 | ARP poisoning | Frequent |
| 11 | DNS spoofing | Frequent |
| 12 | Phishing aur types | Frequent |
| 13 | SQL injection aur prevention | Frequent |
| 14 | XSS vs CSRF | Frequent |
| 15 | WPA2 vs WPA3, WEP kyun insecure | Frequent |
| 16 | HTTPS kaise secure karta hai | Frequent |
| 17 | Password storage kaise karte hain (salt) | Sometimes |
| 18 | Stateful vs stateless firewall | Sometimes |
| 19 | Zero trust, defense in depth | Sometimes |

### Model Answers

**Q1. CIA triad?**
"CIA ka matlab Confidentiality, Integrity, Availability. Confidentiality ka matlab sirf authorized log data dekh sakein, encryption se. Integrity ka matlab data beech mein badla na jaye, hashing aur digital signature se. Availability ka matlab service hamesha uplabdh rahe, redundancy aur DDoS protection se."

**Q2. Symmetric vs asymmetric?**
"Symmetric mein ek hi shared key encrypt aur decrypt dono ke liye hoti hai, fast hai par key distribution problem hai, jaise AES. Asymmetric mein public aur private key ka pair hota hai, slow hai par key exchange aur signatures ke liye acha hai, jaise RSA. Practice mein dono milke use hote hain: asymmetric se session key exchange, aur symmetric se bulk data."

**Q3. Hashing vs encryption?**
"Hashing one-way hai, input se fixed size ka digest banta hai jise wapas original mein nahi badal sakte, integrity ke liye. Encryption reversible hai, key se decrypt ho jaata hai, confidentiality ke liye. Passwords ko hash karke salt ke saath store karte hain, encrypt karke nahi."

**Q4. Digital signature?**
"Sender message ka hash nikaalta hai aur use apni private key se sign karta hai. Receiver sender ki public key se signature verify karta hai aur apne nikaale hash se compare karta hai. Match ho to message authentic aur unchanged hai, aur sender inkaar nahi kar sakta, yaani non-repudiation. Isse confidentiality nahi milti."

**Q5. Firewall?**
"Firewall network traffic ko rules ke basis par allow ya block karta hai. Packet-filtering firewall har packet ke IP aur port dekhta hai, stateful firewall connection state track karta hai, application firewall ya proxy L7 content tak dekhta hai, aur NGFW mein deep packet inspection aur IPS jaise features hote hain. Best practice default deny hai."

**Q6. IDS vs IPS?**
"IDS suspicious traffic ko detect karke alert deta hai, wo passive hota hai aur traffic ke copy par chalta hai. IPS inline baitha hai aur malicious traffic ko actively block ya drop karta hai. Dono signature-based ya anomaly-based detection use kar sakte hain."

**Q7. VPN?**
"VPN public network par ek encrypted tunnel banata hai, jisse data private network jaisa secure jaata hai. Original packet ko encrypt karke naye packet mein encapsulate karte hain. Types: remote-access aur site-to-site. Protocols: IPsec, jo AH aur ESP use karta hai, OpenVPN, WireGuard."

**Q8. DoS vs DDoS?**
"DoS mein ek source se service ko unavailable banate hain. DDoS mein kai compromised machines yaani botnet se ek saath attack hota hai, isliye rokna mushkil hai. Types: volumetric jaise UDP flood aur amplification, protocol jaise SYN flood, aur application layer jaise HTTP flood. Defense: rate limiting, scrubbing services, CDN, SYN cookies aur anti-spoofing filters."

**Q9. MITM?**
"MITM mein attacker do parties ke beech chupke se baitha hai aur data padhta ya badalta hai. Tareeke: ARP poisoning, evil twin WiFi, DNS spoofing, SSL stripping. Defense: HTTPS ke saath certificate validation aur HSTS, VPN, strong WiFi security aur ARP inspection."

**Q10. ARP poisoning?**
"ARP mein authentication nahi hota, isliye attacker fake ARP replies bhejke victim ko bata sakta hai ki gateway ka IP uske MAC par hai. Isse victim ka traffic attacker se hokar jaata hai, jo MITM banata hai. Defense: Dynamic ARP Inspection, static ARP entries, port security aur encryption."

**Q11. DNS spoofing?**
"Attacker resolver ke cache mein fake DNS record daal deta hai, jisse users sahi domain par bhi attacker ke server par pahunchte hain. Defense: DNSSEC, source port aur transaction ID randomization, DoH ya DoT, aur HTTPS certificate verification."

**Q12. Phishing?**
"Phishing mein fake email, SMS ya website se password ya OTP churaya jaata hai. Spear phishing specific person ko, whaling bade executives ko target karta hai. Defense: user awareness, MFA, email filtering aur URL check karna."

**Q13. SQL injection?**
"Jab application user input ko seedha SQL query mein jodti hai, attacker aisa input deta hai jo query ka logic badal de, jaise OR 1=1, jisse authentication bypass ya data leak ho sakta hai. Prevention: parameterized queries ya prepared statements, input validation, least privilege aur WAF."

**Q14. XSS vs CSRF?**
"XSS mein attacker malicious script website mein inject karta hai jo doosre users ke browser mein chalti hai, jaise cookie churana; defense output encoding aur CSP. CSRF mein user ke logged-in browser se uski jaankari ke bina request bhejwayi jaati hai; defense CSRF tokens aur SameSite cookies."

**Q15. WPA2 vs WPA3?**
"WEP RC4 aur chhote IV ki wajah se bahut jaldi tut jaata hai. WPA2 AES-CCMP use karta hai, par PSK mein 4-way handshake capture karke offline dictionary attack possible hai. WPA3 SAE handshake use karta hai jo offline attack rokta hai, forward secrecy deta hai, aur protected management frames mandatory karta hai."

**Q16. HTTPS kaise secure karta hai?**
"TLS se confidentiality symmetric encryption se, integrity MAC se, aur server authentication certificate se milti hai. Handshake mein asymmetric ya ECDHE se session key banti hai, phir data us key se encrypt hota hai."

**Q17. Password storage?**
"Password ko plaintext ya reversible encryption se store nahi karte. Random salt ke saath slow hash jaise bcrypt, scrypt, Argon2 ya PBKDF2 se hash karke store karte hain. Salt se same password ka alag hash banta hai aur rainbow tables bekaar ho jaati hain."

**Q18. Stateful vs stateless firewall?**
"Stateless firewall har packet ko alag se rules se dekhta hai, fast hai par context nahi samajhta. Stateful firewall connection state table rakhta hai, isliye established connections ke return traffic ko automatically allow karta hai aur zyada secure hai."

**Q19. Zero trust aur defense in depth?**
"Zero trust ka principle hai never trust, always verify, network ke andar wale ko bhi nahi. Defense in depth mein security kai layers mein hoti hai, jaise firewall, IDS, encryption aur access control, taaki ek layer fail ho to baaki bacha lein."

### Cross-question Traps

1. **"Encrypt karne ke liye private key use hoti hai na?"** Trap. **Sahi:** Confidentiality ke liye **receiver ki public key**; **sign** karne ke liye sender ki private key.
2. **"VPN use karne se hum bilkul anonymous aur safe hain?"** **Sahi:** Nahi, VPN provider ko traffic dikh sakta hai; HTTPS ke bina bhi endpoints par plaintext ho sakta hai; malware se nahi bachata.
3. **"Hash ko decrypt kaise karte hain?"** **Sahi:** Nahi kar sakte, hash one-way hai; crack sirf guess + compare se hota hai.
4. **"Firewall virus se bhi bacha leta hai?"** **Sahi:** Sirf traffic rules; malware ke liye antivirus/IPS/NGFW inspection.
5. **"HTTPS site hai to safe hi hai?"** **Sahi:** Nahi, phishing sites bhi HTTPS le sakti hain.
6. **"Diffie-Hellman mein MITM kaise?"** **Sahi:** DH authentication nahi deta; attacker dono se alag key exchange karke beech mein baith sakta hai, isliye signatures/certificates chahiye.
7. **"Salt secret hota hai?"** **Sahi:** Nahi, salt secret nahi hota (hash ke saath store hota hai); uska kaam precomputed tables aur identical-hash problem rokna hai.

---

## 14. MCQ Practice

**Q1.** CIA mein "I" ka matlab?
(a) Identity (b) Integrity (c) Internet (d) Intrusion
**Ans: (b).**

**Q2.** DoS attack kis goal par attack hai?
(a) Confidentiality (b) Integrity (c) Availability (d) Authentication
**Ans: (c).**

**Q3.** AES kaisa algorithm hai?
(a) Asymmetric (b) Symmetric (c) Hash (d) Signature
**Ans: (b).**

**Q4.** RSA kaisa algorithm hai?
(a) Symmetric (b) Hash (c) Asymmetric (d) Stream cipher
**Ans: (c).**

**Q5.** 100 users ke symmetric system mein kitni keys?
(a) 200 (b) 4950 (c) 9900 (d) 100
**Ans: (b).** 100 x 99 / 2.

**Q6.** Digital signature banane ke liye kaun si key?
(a) Receiver ki public (b) Receiver ki private (c) Sender ki private (d) Sender ki public
**Ans: (c).**

**Q7.** SHA-256 ka output size?
(a) 128 bit (b) 160 bit (c) 256 bit (d) 512 bit
**Ans: (c).**

**Q8.** Kaun sa hash algorithm broken maana jaata hai?
(a) SHA-256 (b) SHA-3 (c) MD5 (d) SHA-512
**Ans: (c).**

**Q9.** Digital signature kya provide NAHI karta?
(a) Integrity (b) Authentication (c) Non-repudiation (d) Confidentiality
**Ans: (d).**

**Q10.** Inline hokar malicious traffic block karne wala system?
(a) IDS (b) IPS (c) Sniffer (d) Honeypot
**Ans: (b).**

**Q11.** Connection state track karne wala firewall?
(a) Packet filter (b) Stateful (c) Hub (d) Repeater
**Ans: (b).**

**Q12.** IPsec ESP ka IP protocol number?
(a) 50 (b) 51 (c) 500 (d) 4500
**Ans: (a).** AH = 51.

**Q13.** IPsec tunnel mode kahan use hota hai?
(a) Host-to-host only (b) Site-to-site gateways (c) DNS (d) DHCP
**Ans: (b).**

**Q14.** ARP poisoning kaun sa attack hai?
(a) MITM/spoofing on LAN (b) SQLi (c) DDoS (d) Ransomware
**Ans: (a).**

**Q15.** SQL injection se bachne ka best tareeka?
(a) Longer passwords (b) Parameterized queries (c) HTTPS (d) Firewall
**Ans: (b).**

**Q16.** Smurf attack kya use karta hai?
(a) TCP SYN (b) ICMP broadcast + spoofed source (c) HTTP GET (d) DNS TXT
**Ans: (b).**

**Q17.** WEP kaun sa cipher use karta hai?
(a) AES (b) RC4 (c) 3DES (d) ChaCha20
**Ans: (b).**

**Q18.** WPA3 ka handshake?
(a) PSK (b) SAE (c) TKIP (d) CHAP
**Ans: (b).**

**Q19.** Diffie-Hellman ka main kaam?
(a) Digital signature (b) Key exchange (c) Hashing (d) Compression
**Ans: (b).**

**Q20.** Salt ka fayda?
(a) Hash ko reversible banana (b) Rainbow tables bekaar karna (c) Encryption tez karna (d) Key chhota karna
**Ans: (b).**

**Q21.** MFA ka example?
(a) Password + PIN (b) Password + OTP on phone (c) Do passwords (d) Username + email
**Ans: (b).** (Know + have; password + PIN dono "know" hain.)

**Q22.** Amplification factor 50, attacker 10 Mbps. Victim par traffic?
(a) 50 Mbps (b) 500 Mbps (c) 5 Gbps (d) 10 Mbps
**Ans: (b).**

---

## 15. Quick Revision Cheat-Sheet

- **CIA:** Confidentiality (encryption), Integrity (hash/signature), Availability (redundancy, DDoS defense). **AAA**, **non-repudiation**, MFA = know/have/are.
- **Symmetric** (AES, DES; fast; **n(n-1)/2 keys**) vs **Asymmetric** (RSA, ECC; slow; **2n keys**). **Hybrid** in TLS/SSH. **DH** = key exchange (MITM-prone, ECDHE = forward secrecy). **RSA:** n = pq, phi = (p-1)(q-1), e x d = 1 mod phi, c = m^e mod n, m = c^d mod n.
- **Hash:** one-way, fixed size, avalanche, collision-resistant. **MD5 128 / SHA-1 160 (broken)**, **SHA-256 256 (secure)**. Passwords: **salt + slow hash (bcrypt/Argon2)**. **HMAC** = hash + key.
- **Digital signature:** hash -> **sign with sender's PRIVATE** -> verify with sender's PUBLIC. Gives **authentication, integrity, non-repudiation** (no confidentiality). **Encrypt for Bob = Bob's PUBLIC.** **Certificate/CA/PKI**, CRL/OCSP.
- **Firewall:** stateless (packet filter) < **stateful** < application/proxy < **NGFW**; **WAF** for web; **DMZ**; default deny, ACL first-match. **IDS = detect/alert (passive)**, **IPS = detect/block (inline)**; signature vs anomaly.
- **VPN:** encrypted tunnel; remote-access vs site-to-site; **IPsec (AH 51, ESP 50, IKE UDP 500, tunnel vs transport)**, OpenVPN, WireGuard; PPTP obsolete.
- **Attacks:** sniffing (passive), **spoofing** (IP/MAC/ARP/DNS/email), **ARP poisoning** (fake ARP -> MITM; DAI), **DNS spoofing** (DNSSEC), **MITM** (evil twin, SSL strip), **DoS/DDoS** (volumetric, protocol (SYN flood), application (HTTP flood/Slowloris); amplification = response/request), **phishing** (spear, whaling, vishing, smishing), **SQLi** (parameterized queries), **XSS** (escape, CSP) vs **CSRF** (tokens, SameSite), brute force, replay, MAC flooding.
- **Wi-Fi:** **WEP (RC4, broken) < WPA (TKIP) < WPA2 (AES-CCMP; PSK/Enterprise; offline dict. attack) < WPA3 (SAE, forward secrecy, PMF, OWE).** Disable WPS, strong passphrase, update firmware.

---

> **Part 9 complete.** Next: **Part 10: Wireless, Mobile & Modern Networking** (Wi-Fi 802.11 standards, SSID, access point, Bluetooth, 2G-5G, Wi-Fi vs Ethernet, IoT networking, SDN, cloud networking (VPC, subnets, gateways), CDN/edge computing overview). Bolo **"next"**.
