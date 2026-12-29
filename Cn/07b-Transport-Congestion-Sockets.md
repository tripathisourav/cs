# Part 7B: Transport Layer II (Congestion Control, TCP States, SYN Flood, Sockets)

> Computer Networks for Placements | Hinglish notes | Part 7B of 18
> Is part mein: TCP congestion control (slow start, congestion avoidance, fast retransmit, fast recovery, ssthresh, Tahoe vs Reno, cwnd graph ka worked example), TCP states, SYN flood attack, window/throughput/efficiency numericals, aur **working socket programming** (Python aur C, TCP aur UDP).
> Pichhla part (7A): ports, UDP, TCP header, handshake, termination, flow control, RTO.

---

## 1. TCP Congestion Control

### 1.1 Ye kya hai?
**Congestion** = network (routers) par itna zyada traffic ki queues bhar jaati hain, delay badhta hai aur packets **drop** hote hain. **Congestion control** = TCP sender **khud apni sending rate adjust** karta hai taaki network overload na ho.

### 1.2 Real-life analogy
**Highway traffic:** Agar sab gaadiyan ek saath zor se ghus jaayein to **jam** lag jaata hai aur sabki speed gir jaati hai (**congestion collapse**). Samajhdaar driver **dheere-dheere speed badhata hai**, aur jam dikhte hi **speed kam** kar deta hai.

### 1.3 Kyun zaroori hai?
- Flow control sirf **receiver** ko bachata hai. Network ke beech ke routers ko kaun bachayega? **Congestion control.**
- Agar har sender aggressive ho aur loss par bhi retransmit karta rahe to **congestion collapse** hota hai (sab busy, par useful data kam).
- TCP **"fair share"** bhi dilata hai (AIMD se sab flows ko approx barabar bandwidth).

### 1.4 Kaise pata chalta hai ki congestion hai? (signals)
| Signal | Matlab |
|---|---|
| **Timeout (RTO)** | Serious congestion (ACK bilkul nahi aaya) |
| **3 duplicate ACKs** | Mild congestion (ek segment lost, par baaki aa rahe hain) |
| **ECN marks** | Router ne explicitly bataya (bina drop kiye) |
| **Delay badhna** | Newer algorithms (BBR, Vegas) |

### 1.5 Congestion Window (cwnd)
- Sender ek aur variable rakhta hai: **cwnd (congestion window)**, jo **network ki capacity ka estimate** hai.
- **Sender ka effective window = min(cwnd, rwnd)** (rwnd = receiver ka flow-control window).
- **In-flight (unacked) data <= min(cwnd, rwnd).**
- Units: aksar **MSS** mein (jaise cwnd = 8 MSS).
- **ssthresh (slow start threshold):** Wo cwnd value jahan slow start khatam hoke congestion avoidance shuru hota hai.

### 1.6 Phase 1: Slow Start
- **Shuru mein cwnd = 1 MSS** (textbook). (Modern OS mein **Initial Window = 10 MSS**, RFC 6928.)
- **Har ACK par cwnd += 1 MSS** -> **har RTT mein cwnd double** (**exponential growth**).
- Naam "slow" isliye ki **1 se shuru** hota hai, par growth tez hai.
- **Ruk jaata hai jab:** cwnd >= ssthresh (-> congestion avoidance), ya loss ho.

### 1.7 Phase 2: Congestion Avoidance (AIMD ka Additive Increase)
- cwnd >= ssthresh hone par **har RTT mein cwnd += 1 MSS** (**linear growth**). (Per ACK: `cwnd += MSS x MSS / cwnd`.)
- Dheere-dheere network ki limit dhundhta hai.

### 1.8 Congestion detect hone par (Loss event)

**Timeout (severe):**
```
ssthresh = max(cwnd / 2, 2 MSS)
cwnd = 1 MSS
-> Slow start dobara
```

**3 Duplicate ACKs (mild):** **Fast Retransmit** + (Reno mein) **Fast Recovery**.
- **Fast Retransmit:** 3 duplicate ACKs (same ACK number total 4 baar) aate hi **RTO ka wait kiye bina** lost segment **turant dobara bhejo.**
- **Tahoe:** `ssthresh = cwnd/2`, **cwnd = 1 MSS**, slow start (timeout jaisa treat karta hai).
- **Reno (Fast Recovery):** 
  1. `ssthresh = cwnd / 2`
  2. `cwnd = ssthresh + 3 MSS` (3 dup ACKs ne bataya ki 3 segments network se nikal chuke hain)
  3. Har aur dup ACK par `cwnd += 1 MSS`
  4. **Naya (new) ACK** aane par `cwnd = ssthresh` (deflate), **congestion avoidance** mein jao (slow start nahi!)

### 1.9 AIMD (Additive Increase, Multiplicative Decrease)
- **Increase:** linear (+1 MSS/RTT). **Decrease:** loss par **half (x 0.5).**
- Isse cwnd ka graph **sawtooth (aari ke daant)** jaisa banta hai.
- AIMD **fairness aur stability** deta hai (multiple flows ek fair share par converge karte hain).

```
cwnd
 ^
 |                     /|          /|          /|
 |                   /  |        /  |        /  |
 |      Slow       /    |      /    |      /    |     <- Congestion Avoidance: linear
 |      Start    /      |    /      |    /      |
 |            /  ssthresh    /      |  /        |
 |         /                         |/          |
 |      /                      (loss: cwnd half)
 |   /
 +--------------------------------------------------> time (RTT)
```

### 1.10 TCP versions (naam aur ek line)
| Version | Khaasiyat |
|---|---|
| **Tahoe** | Slow start + congestion avoidance + fast retransmit. Loss par cwnd = 1 |
| **Reno** | Tahoe + **Fast Recovery** (3 dup ACKs par cwnd = ssthresh) |
| **NewReno** | Reno + ek window mein **multiple losses** ko behtar handle |
| **CUBIC** | **Linux ka default**, high-BDP links ke liye cubic function se growth |
| **BBR** | Google, **bandwidth aur RTT estimate** karke (loss par based nahi) |

### 1.11 Summary table

| Event | ssthresh | cwnd | Aage |
|---|---|---|---|
| Connection start | (large/initial) | 1 MSS (ya IW10) | Slow start |
| cwnd < ssthresh | - | Double per RTT | Slow start |
| cwnd >= ssthresh | - | +1 MSS per RTT | Congestion avoidance |
| **Timeout** | cwnd/2 | **1 MSS** | Slow start |
| **3 dup ACKs (Tahoe)** | cwnd/2 | **1 MSS** | Slow start |
| **3 dup ACKs (Reno)** | cwnd/2 | **ssthresh** (recovery mein ssthresh + 3) | Congestion avoidance |

---

## 2. Worked Example: cwnd vs RTT (graph wala typical question)

**Assumptions (textbook model):** cwnd MSS mein, har RTT mein ek update, initial cwnd = **1**, initial ssthresh = **16**. Slow start mein double per RTT, avoidance mein +1 per RTT.

### 2.1 Reno

**Events:** Round 11 mein cwnd = 22 par **3 duplicate ACKs**. Round 15 mein cwnd = 14 par **timeout.**

| RTT round | cwnd (MSS) | Phase / Event |
|---|---|---|
| 1 | 1 | Slow start |
| 2 | 2 | Slow start |
| 3 | 4 | Slow start |
| 4 | 8 | Slow start |
| 5 | **16** | ssthresh (16) tak pahunche -> ab congestion avoidance |
| 6 | 17 | CA (+1) |
| 7 | 18 | CA |
| 8 | 19 | CA |
| 9 | 20 | CA |
| 10 | 21 | CA |
| 11 | 22 | CA, **yahan 3 dup ACKs** |
| (event) | | **Reno:** ssthresh = 22/2 = **11**, cwnd = 11 + 3 = 14 (recovery), phir new ACK par **cwnd = 11** |
| 12 | 11 | CA (recovery ke baad) |
| 13 | 12 | CA |
| 14 | 13 | CA |
| 15 | 14 | CA, **yahan timeout** |
| (event) | | ssthresh = 14/2 = **7**, **cwnd = 1** |
| 16 | 1 | Slow start |
| 17 | 2 | Slow start |
| 18 | 4 | Slow start |
| 19 | 7 | 8 ban-ta par ssthresh 7 se upar, isliye **7 tak cap** -> CA shuru |
| 20 | 8 | CA |
| 21 | 9 | CA |

### 2.2 Tahoe (same events: round 11 par 3 dup ACKs)
- 3 dup ACKs par: ssthresh = **11**, **cwnd = 1** (slow start).
- Rounds: 12 -> 1, 13 -> 2, 14 -> 4, 15 -> 8, 16 -> **11** (cap), 17 -> 12 (CA)...
- **Reno vs Tahoe:** Reno **cwnd = 11** se continue karta hai (kam dard), Tahoe **1** se shuru, isliye Reno zyada throughput deta hai.

> **Note:** Exam mein kabhi "after the n-th RTT" ya "cwnd kitna hoga" jaise questions aate hain. Har question mein **units, model (per-RTT), initial ssthresh** dekh lo. Kuch textbooks "transmission round" bolte hain.

---

## 3. TCP States

### 3.1 States ki list

| State | Kab | Kaun side |
|---|---|---|
| **CLOSED** | Koi connection nahi | Dono |
| **LISTEN** | Server **incoming SYN ka wait** kar raha hai | Server |
| **SYN_SENT** | Client ne **SYN bheja**, SYN-ACK ka wait | Client |
| **SYN_RECEIVED** (SYN_RCVD) | Server ko SYN mila, **SYN-ACK bheja**, final ACK ka wait | Server |
| **ESTABLISHED** | Connection khula, **data transfer** | Dono |
| **FIN_WAIT_1** | Is side ne **FIN bheja**, ACK ka wait | Active closer |
| **FIN_WAIT_2** | FIN ka ACK mil gaya, **dusre side ke FIN ka wait** | Active closer |
| **CLOSE_WAIT** | **FIN mila**, ACK de diya, ab **application ke close() ka wait** | Passive closer |
| **LAST_ACK** | Passive closer ne **apna FIN bheja**, aakhri ACK ka wait | Passive closer |
| **TIME_WAIT** | **2 MSL** wait (aakhri ACK ke baad) | Active closer |
| **CLOSING** | Dono ne **ek saath FIN bheje** (simultaneous close) | Rare |

### 3.2 State transition (simplified)

```
CLIENT (active open)                         SERVER (passive open)

 CLOSED                                       CLOSED
   |  send SYN                                  |  listen()
   v                                            v
 SYN_SENT                                     LISTEN
   |  recv SYN+ACK, send ACK                    |  recv SYN, send SYN+ACK
   v                                            v
 ESTABLISHED  <======= data =======>        SYN_RECEIVED
   |                                            |  recv ACK
   |                                            v
   |                                        ESTABLISHED
   |  close(): send FIN                         |
   v                                            |  recv FIN, send ACK
 FIN_WAIT_1                                     v
   |  recv ACK                              CLOSE_WAIT
   v                                            |  close(): send FIN
 FIN_WAIT_2                                     v
   |  recv FIN, send ACK                    LAST_ACK
   v                                            |  recv ACK
 TIME_WAIT  (2 x MSL)                           v
   |                                          CLOSED
   v
 CLOSED
```

### 3.3 Practical use (troubleshooting hints)
- **Bahut saare TIME_WAIT:** Normal hai (bahut short-lived connections).
- **Bahut saare CLOSE_WAIT:** **Application bug**, remote ne close kiya par local app ne `close()` nahi kiya (socket leak).
- **Bahut saare SYN_RECV:** **SYN flood** ka sanket ho sakta hai.
- `ss -tan` ya `netstat -an` se dekho.

---

## 4. SYN Flood Attack

### 4.1 Ye kya hai?
**SYN flood** ek **DoS (Denial of Service) attack** hai jisme attacker **bahut saare SYN packets** (aksar **spoofed (fake) source IPs** se) bhejta hai, aur **kabhi final ACK nahi bhejta.**

### 4.2 Kaise kaam karta hai?
1. Attacker lakhon **SYN** bhejta hai (fake source IPs).
2. Server har SYN ke liye **SYN-ACK** bhejta hai aur **half-open connection** (**SYN_RECEIVED** entry) **backlog queue** mein rakhta hai, timeout (jaise 60 s) tak.
3. Fake IPs se **ACK kabhi aata nahi** (ya wo IP kisi aur ka hota hai jo RST bhej deta hai/ignore).
4. **Backlog queue bhar jaati hai** -> **asli users ke SYN drop** -> server unreachable.

**Analogy:** Restaurant mein koi **fake table reservations** karta rahe aur aata na ho; saari tables "reserved" dikhne lagti hain, asli customers ko jagah nahi milti.

### 4.3 Numerical idea
Backlog = 128, attacker 1000 SYN/s, har half-open entry 60 s tak rehti hai. **Queue 128/1000 = 0.128 s mein bhar jaati hai.** Steady-state mein entries chahiye = rate x timeout = 1000 x 60 = **60,000** (queue sirf 128).

### 4.4 Defenses
| Defense | Idea |
|---|---|
| **SYN cookies** | Server **state store nahi karta**; SYN-ACK ke ISN mein hi connection info **encode** karta hai. Sahi ACK aane par hi connection banata hai |
| **Backlog badhana / timeout ghatana** | Resources zyada, half-open jaldi hata do |
| **Rate limiting / firewall / IPS** | Ek source se SYN rate limit |
| **SYN proxy / cloud DDoS protection** | Beech wala device handshake poora karke tab server ko forward karta hai |
| **Ingress filtering (anti-spoofing)** | Fake source IPs wale packets network edge pe drop |

> Part 9 (Network Security) mein aur attacks (DoS/DDoS, spoofing, hijacking) detail mein.

### 4.5 TCP se related aur attacks (naam bas)
**TCP RST attack** (fake RST se connection kaat dena), **TCP session hijacking** (sequence number guess karke), **port scanning** (SYN scan, nmap). **Random ISN** in sab ko mushkil banata hai.

---

## 5. Numericals (Solved)

### Numerical 1: Slow start + congestion avoidance (no loss)
**Q.** Initial cwnd = 1 MSS, ssthresh = 8 MSS, koi loss nahi. RTT round 1 se 8 tak cwnd?

**Solution:**
| Round | cwnd | Phase |
|---|---|---|
| 1 | 1 | Slow start |
| 2 | 2 | SS |
| 3 | 4 | SS |
| 4 | 8 | SS (ssthresh pahunchi) |
| 5 | 9 | CA |
| 6 | 10 | CA |
| 7 | 11 | CA |
| 8 | 12 | CA |

### Numerical 2: Timeout ke baad
**Q.** cwnd = 16 par timeout hua. Naya ssthresh, cwnd, aur agle 6 rounds ka cwnd?

**Solution:**
- ssthresh = 16 / 2 = **8**, cwnd = **1**
- Rounds: **1, 2, 4, 8, 9, 10** (8 par ssthresh pahunchi, uske baad +1 per RTT).

### Numerical 3: 3 dup ACKs (Tahoe vs Reno)
**Q.** cwnd = 16 par 3 duplicate ACKs. Tahoe aur Reno mein naya ssthresh aur cwnd?

**Solution:**
- **Tahoe:** ssthresh = **8**, cwnd = **1** (slow start: 1, 2, 4, 8, 9, ...)
- **Reno:** ssthresh = **8**, fast recovery mein cwnd = 8 + 3 = **11** (jab tak recovery), phir new ACK par **cwnd = 8**, congestion avoidance (8, 9, 10, ...)

### Numerical 4: Slow start mein kitne RTT
**Q.** (a) cwnd 1 se 64 MSS tak slow start mein kitne RTT? (b) 1000 segments bhejne mein kitne RTT (slow start, no loss, no ssthresh/rwnd limit)?

**Solution:**
- (a) Har RTT double: 1, 2, 4, 8, 16, 32, 64 -> **6 RTT** ke baad cwnd 64.
- (b) k RTT mein total segments bheje = 1 + 2 + 4 + ... + 2^(k-1) = **2^k - 1**. Need >= 1000 -> 2^10 - 1 = 1023 >= 1000 -> **k = 10 RTT.**

### Numerical 5: Average throughput (AIMD sawtooth)
**Q.** Loss par max window W = 20 MSS (MSS = 1460 bytes), RTT = 100 ms. Average throughput (cwnd W/2 se W ke beech oscillate karta hai)?

**Solution:**
- Average window = (W/2 + W)/2 = **0.75 W** = 0.75 x 20 = 15 MSS
- 15 x 1460 = 21,900 bytes = 175,200 bits
- Throughput = 175,200 / 0.1 = **1,752,000 bps ~ 1.75 Mbps**

### Numerical 6: Loss-rate based approx (Mathis formula, optional)
**Q.** MSS = 1460 B, RTT = 100 ms, loss probability p = 1% (0.01). Approx throughput?

**Solution:**
- Throughput ~ 1.22 x MSS / (RTT x sqrt(p)) 
- = 1.22 x (1460 x 8) / (0.1 x 0.1) = 1.22 x 11,680 / 0.01 = 14,249.6 / 0.01 = **~1,424,960 bps ~ 1.42 Mbps**
- (Ye approximation hai, exam mein tabhi aata hai jab diya ho.)

### Numerical 7: Window se link utilization
**Q.** Link 10 Mbps, RTT = 80 ms, segment size = 1250 bytes, window = 20 segments. Utilization aur throughput? 100% ke liye window?

**Solution:**
- Segment = 1250 x 8 = 10,000 bits -> **Tt = 10,000 / 10^7 = 1 ms**. RTT (= 2Tp) = 80 ms -> Tp = 40 ms, a = Tp/Tt = 40.
- Utilization = W x Tt / (Tt + RTT) = 20 x 1 / (1 + 80) = 20 / 81 = **0.2469 = 24.69%**
- Throughput = 0.2469 x 10 Mbps = **~2.47 Mbps**
- 100% ke liye W >= 1 + 2a = 1 + 80 = **81 segments** (= 81 x 1250 = **101,250 bytes**)

### Numerical 8: Total transfer time (slow start, simple model)
**Q.** 7 segments ka data, RTT = 100 ms, initial cwnd = 1, no loss, transmission time ignore. Connection setup se lekar sab data ka ACK milne tak kitna time?

**Solution:**
- Handshake: **1 RTT** (SYN, SYN-ACK; client 3rd ACK ke saath data bhejna shuru kar sakta hai).
- Data rounds: **1 segment, phir 2, phir 4** -> 1 + 2 + 4 = 7 segments, **3 RTT.**
- Total ~ 1 + 3 = **4 RTT = 400 ms** (last ACK tak).

### Numerical 9: SYN flood backlog
**Q.** Backlog = 256, attack = 500 SYN/s, half-open timeout = 30 s. Queue kitni der mein full aur steady-state requirement?

**Solution:**
- Queue full hone ka time = 256 / 500 = **0.512 s**
- Steady-state entries = 500 x 30 = **15,000** (queue 256 se bahut bada) -> legit clients ko jagah nahi.

### Numerical 10: Sequence number wrap (recap with congestion context)
**Q.** 10 Gbps link par 32-bit sequence space kitne seconds mein wrap hota hai?

**Solution:**
- 2^32 bytes = 34,359,738,368 bits. Time = 34,359,738,368 / 10^10 = **~3.44 s.** (Isliye modern TCP mein PAWS/timestamps.)

### Practice Problems (answers neeche)

1. Initial cwnd = 1, ssthresh = 16. Round 1 se 8 tak cwnd (no loss)?
2. cwnd = 20 par timeout. Naya ssthresh, cwnd?
3. cwnd = 24 par 3 dup ACKs: Tahoe aur Reno ke ssthresh/cwnd?
4. cwnd 1 se 128 tak slow start mein kitne RTT?
5. 255 segments bhejne mein slow start mein kitne RTT (no limits)?
6. Max window W = 40 MSS (MSS = 1000 bytes), RTT = 200 ms. Average throughput (0.75 W)?
7. Link 100 Mbps, RTT 40 ms. Window (bytes) 100% utilization ke liye?
8. Sender ka effective window kya hota hai agar cwnd = 30 MSS, rwnd = 20 MSS?
9. Backlog 64, attack 200 SYN/s. Queue kitni der mein full?
10. State batao: server ne SYN-ACK bheja, final ACK ka wait. Aur client ne FIN bheja, ACK ka wait.

**Answers:**
1. Rounds: **1, 2, 4, 8, 16, 17, 18, 19** (16 par ssthresh, uske baad +1)
2. ssthresh = **10**, cwnd = **1**
3. ssthresh = **12** dono mein. **Tahoe:** cwnd = **1**. **Reno:** recovery mein 12 + 3 = **15**, phir new ACK par **12**.
4. 1, 2, 4, ..., 128 = 2^7 -> **7 RTT**
5. 2^k - 1 >= 255 -> 2^8 - 1 = 255 -> **8 RTT**
6. Avg window = 0.75 x 40 = 30 MSS = 30,000 bytes = 240,000 bits; Throughput = 240,000 / 0.2 = **1,200,000 bps = 1.2 Mbps**
7. BDP = 10^8 x 0.04 = 4 x 10^6 bits = **500,000 bytes**
8. min(cwnd, rwnd) = **20 MSS**
9. 64 / 200 = **0.32 s**
10. **SYN_RECEIVED**; **FIN_WAIT_1**

---

## 6. Socket Programming

### 6.1 Ye kya hai?
**Socket** programming interface (API) hai jisse application **network par TCP/UDP se baat** karti hai. OS transport layer sambhalta hai (handshake, ACK, retransmit), hum bas sockets use karte hain.

### 6.2 Analogy
Socket = **telephone ka receiver.** Server **phone line chalu karke (bind/listen) call ka wait** karta hai (**accept**), client **number dial** (**connect**) karta hai.

### 6.3 Call sequence

```
TCP SERVER                          TCP CLIENT
socket()                            socket()
bind(ip, port)                         |
listen()                               |
accept()  <---- 3-way handshake ---->  connect()
recv()  <------------ data ----------  send()
send()  ------------- data --------->  recv()
close()                                close()

UDP SERVER                          UDP CLIENT
socket(SOCK_DGRAM)                  socket(SOCK_DGRAM)
bind(ip, port)                         |
recvfrom()  <-------- datagram ------  sendto()
sendto()    --------- datagram ----->  recvfrom()
close()                                close()
```
- **TCP:** `SOCK_STREAM`, **connect/accept** hota hai. **`accept()` har client ke liye naya socket** deta hai (listening socket alag rehta hai).
- **UDP:** `SOCK_DGRAM`, **connect/accept nahi**, har `sendto` mein address dena padta hai.
- **`recv()` TCP mein byte stream** deta hai: ek `send` ka data ek hi `recv` mein poora aaye, ye guarantee **nahi**. Isliye real apps mein length-prefix/delimiter chahiye.
- **`recv()` jab empty bytes (0) return kare** = dusre side ne connection close kiya (FIN).

### 6.4 Python: TCP Server

```python
# tcp_server.py
import socket

HOST = "0.0.0.0"     # sab network interfaces par sunega
PORT = 5000

with socket.socket(socket.AF_INET, socket.SOCK_STREAM) as srv:   # SOCK_STREAM = TCP
    srv.setsockopt(socket.SOL_SOCKET, socket.SO_REUSEADDR, 1)    # restart par "Address already in use" na aaye
    srv.bind((HOST, PORT))
    srv.listen(5)                          # backlog queue size
    print(f"TCP server listening on port {PORT}...")

    while True:
        conn, addr = srv.accept()          # blocks; handshake complete hone par naya socket + client ka address
        with conn:
            print("Connected by", addr)
            while True:
                data = conn.recv(1024)     # max 1024 bytes
                if not data:               # empty = client ne FIN bheja (connection closed)
                    break
                print("Received:", data.decode())
                conn.sendall(data.upper()) # reply: uppercase echo
```

### 6.5 Python: TCP Client

```python
# tcp_client.py
import socket

with socket.socket(socket.AF_INET, socket.SOCK_STREAM) as s:
    s.connect(("127.0.0.1", 5000))         # yahin 3-way handshake hota hai
    s.sendall(b"hello tcp")                # bytes bhejne padte hain (b"...")
    reply = s.recv(1024)
    print("Server says:", reply.decode())  # HELLO TCP
```
**Chalane ka tareeka:** Terminal 1: `python tcp_server.py`, Terminal 2: `python tcp_client.py`.

### 6.6 Python: Multi-client TCP server (threads)

```python
# tcp_threaded_server.py
import socket, threading

def handle(conn, addr):
    with conn:
        print("Client connected:", addr)
        while True:
            data = conn.recv(1024)
            if not data:
                break
            conn.sendall(data)              # echo
    print("Client disconnected:", addr)

with socket.socket(socket.AF_INET, socket.SOCK_STREAM) as srv:
    srv.setsockopt(socket.SOL_SOCKET, socket.SO_REUSEADDR, 1)
    srv.bind(("0.0.0.0", 5000))
    srv.listen()
    while True:
        conn, addr = srv.accept()
        threading.Thread(target=handle, args=(conn, addr), daemon=True).start()   # har client ke liye alag thread
```

### 6.7 Python: UDP Server aur Client

```python
# udp_server.py
import socket

with socket.socket(socket.AF_INET, socket.SOCK_DGRAM) as s:     # SOCK_DGRAM = UDP
    s.bind(("0.0.0.0", 6000))
    print("UDP server on port 6000...")
    while True:
        data, addr = s.recvfrom(1024)       # data + sender ka address (connection nahi hai!)
        print(addr, "->", data.decode())
        s.sendto(data.upper(), addr)        # us address par reply
```

```python
# udp_client.py
import socket

with socket.socket(socket.AF_INET, socket.SOCK_DGRAM) as s:
    s.settimeout(2)                         # UDP unreliable hai, reply na aaye to wait na kare
    s.sendto(b"hello udp", ("127.0.0.1", 6000))   # koi connect/handshake nahi
    try:
        data, _ = s.recvfrom(1024)
        print("Server says:", data.decode()) # HELLO UDP
    except socket.timeout:
        print("No reply (packet lost?)")
```

### 6.8 C: TCP Server (Linux/macOS)

```c
// tcp_server.c        compile: gcc tcp_server.c -o tcp_server
#include <stdio.h>
#include <string.h>
#include <unistd.h>
#include <arpa/inet.h>
#include <sys/socket.h>

int main() {
    int srv = socket(AF_INET, SOCK_STREAM, 0);            // TCP socket
    int opt = 1;
    setsockopt(srv, SOL_SOCKET, SO_REUSEADDR, &opt, sizeof(opt));

    struct sockaddr_in addr;
    memset(&addr, 0, sizeof(addr));
    addr.sin_family = AF_INET;
    addr.sin_addr.s_addr = INADDR_ANY;                    // sab interfaces
    addr.sin_port = htons(5000);                          // host byte order -> network byte order

    bind(srv, (struct sockaddr *)&addr, sizeof(addr));
    listen(srv, 5);
    printf("Listening on port 5000...\n");

    int conn = accept(srv, NULL, NULL);                   // handshake complete -> naya socket
    char buf[1024];
    ssize_t n = recv(conn, buf, sizeof(buf) - 1, 0);
    if (n > 0) {
        buf[n] = '\0';
        printf("Client: %s\n", buf);
        send(conn, "Hello from server", 17, 0);
    }
    close(conn);
    close(srv);
    return 0;
}
```

### 6.9 C: TCP Client

```c
// tcp_client.c        compile: gcc tcp_client.c -o tcp_client
#include <stdio.h>
#include <string.h>
#include <unistd.h>
#include <arpa/inet.h>
#include <sys/socket.h>

int main() {
    int s = socket(AF_INET, SOCK_STREAM, 0);

    struct sockaddr_in serv;
    memset(&serv, 0, sizeof(serv));
    serv.sin_family = AF_INET;
    serv.sin_port = htons(5000);
    inet_pton(AF_INET, "127.0.0.1", &serv.sin_addr);      // text IP -> binary

    if (connect(s, (struct sockaddr *)&serv, sizeof(serv)) < 0) {   // 3-way handshake
        perror("connect");
        return 1;
    }
    send(s, "Hello server", 12, 0);

    char buf[1024];
    ssize_t n = recv(s, buf, sizeof(buf) - 1, 0);
    if (n > 0) {
        buf[n] = '\0';
        printf("Server: %s\n", buf);
    }
    close(s);
    return 0;
}
```

### 6.10 C: UDP Server aur Client

```c
// udp_server.c
#include <stdio.h>
#include <string.h>
#include <unistd.h>
#include <arpa/inet.h>
#include <sys/socket.h>

int main() {
    int s = socket(AF_INET, SOCK_DGRAM, 0);               // UDP socket
    struct sockaddr_in me, cli;
    socklen_t len = sizeof(cli);
    memset(&me, 0, sizeof(me));
    me.sin_family = AF_INET;
    me.sin_addr.s_addr = INADDR_ANY;
    me.sin_port = htons(6000);
    bind(s, (struct sockaddr *)&me, sizeof(me));

    char buf[1024];
    ssize_t n = recvfrom(s, buf, sizeof(buf) - 1, 0, (struct sockaddr *)&cli, &len);
    if (n > 0) {
        buf[n] = '\0';
        printf("Got: %s\n", buf);
        sendto(s, "ACK", 3, 0, (struct sockaddr *)&cli, len);   // sender ko reply
    }
    close(s);
    return 0;
}
```

```c
// udp_client.c
#include <stdio.h>
#include <string.h>
#include <unistd.h>
#include <arpa/inet.h>
#include <sys/socket.h>

int main() {
    int s = socket(AF_INET, SOCK_DGRAM, 0);
    struct sockaddr_in srv;
    memset(&srv, 0, sizeof(srv));
    srv.sin_family = AF_INET;
    srv.sin_port = htons(6000);
    inet_pton(AF_INET, "127.0.0.1", &srv.sin_addr);

    sendto(s, "hi udp", 6, 0, (struct sockaddr *)&srv, sizeof(srv));   // koi connect nahi

    char buf[1024];
    ssize_t n = recvfrom(s, buf, sizeof(buf) - 1, 0, NULL, NULL);
    if (n > 0) {
        buf[n] = '\0';
        printf("Server: %s\n", buf);
    }
    close(s);
    return 0;
}
```
(Windows par C sockets ke liye Winsock (`winsock2.h`, `WSAStartup`) lagta hai. Code Linux/macOS/WSL ke liye hai.)

### 6.11 Code se kya samajhna hai (interview ke liye)
- **`SOCK_STREAM` vs `SOCK_DGRAM`** = TCP vs UDP.
- **`listen`/`accept` sirf TCP server** mein. **`connect`** = 3-way handshake trigger. 
- **`accept`** naya socket deta hai (per-client), isiliye server kai clients handle kar sakta hai (threads/`select`/async).
- **`htons`** = host to network short (**byte order: network = big-endian**).
- **UDP mein reliability nahi:** `recvfrom` mein timeout, aur loss handle karna app ki zimmedari.
- Port **well-known (<1024)** pe bind karne ke liye admin/root privileges chahiye.

---

## 7. Common Mistakes & Confusions

1. **Slow start "slow" matlab linear** sochna. Wo **exponential** hai (double per RTT).
2. **ssthresh = cwnd** bolna. Loss par **ssthresh = cwnd/2.**
3. **3 dup ACKs aur timeout ko same treat** karna (Reno mein dono alag hain: timeout -> cwnd = 1; 3 dup ACKs -> fast recovery, cwnd = ssthresh).
4. **Tahoe vs Reno** mix karna. **Fast recovery sirf Reno (aur uske baad)** mein.
5. **Effective window = cwnd** bolna. **min(cwnd, rwnd).**
6. **Flow control aur congestion control same** bolna.
7. **cwnd ko bytes aur MSS mein confuse karna.** Question ka unit dekho.
8. **AIMD = additive decrease** bolna. **Additive Increase, Multiplicative Decrease.**
9. **SYN flood = bahut saare data packets** sochna. Ye **half-open connections** bharne ka attack hai.
10. **SYN cookies mein server state store karta hai** bolna. **Nahi karta**, yahi to idea hai.
11. **`recv()` hamesha poora message deta hai** sochna (TCP byte stream).
12. **UDP server mein `listen`/`accept`** likhna. UDP mein ye nahi hote.
13. **CLOSE_WAIT ko normal wait** samajhna. Bahut zyada ho to **application bug.**
14. **Round 1 se pehle cwnd** gadbad: "cwnd = 1 round 1 mein hai" ya "round 0" ka convention question mein dekho.

---

## 8. Interview Corner

### Frequently Asked Questions

| # | Question | Kitna frequently? |
|---|---|---|
| 1 | TCP congestion control kaise kaam karta hai? | **Very frequent** |
| 2 | Slow start vs congestion avoidance | **Very frequent** |
| 3 | Fast retransmit aur fast recovery | **Very frequent** |
| 4 | Flow control vs congestion control | **Very frequent** |
| 5 | SYN flood attack aur defense | **Very frequent** |
| 6 | TCP states (important) | Frequent |
| 7 | AIMD kya hai? | Frequent |
| 8 | Tahoe vs Reno | Frequent |
| 9 | TIME_WAIT / CLOSE_WAIT | Frequent |
| 10 | Socket programming: TCP server steps | Frequent |
| 11 | TCP vs UDP sockets (code level) | Frequent |
| 12 | Congestion collapse kya hai? | Sometimes |
| 13 | CUBIC / BBR kya hain? | Sometimes |
| 14 | TCP reliability aur congestion ek saath kaise | Sometimes |

### Model Answers

**Q1. TCP congestion control?**
"TCP sender ek congestion window cwnd rakhta hai jo network ki capacity ka estimate hai, aur effective window min of cwnd aur rwnd hota hai. Shuru mein slow start hota hai jahan cwnd har RTT mein double hota hai, ssthresh tak. Uske baad congestion avoidance mein cwnd har RTT mein ek MSS badhta hai. Loss detect hone par ssthresh aadha ho jaata hai; timeout par cwnd 1 MSS ho jaata hai, aur 3 duplicate ACKs par fast retransmit aur fast recovery hota hai."

**Q2. Slow start vs congestion avoidance?**
"Slow start mein cwnd 1 MSS se shuru hoke exponentially badhta hai, yaani har ACK par 1 MSS, jisse har RTT mein double. Jab cwnd ssthresh tak pahunchta hai to congestion avoidance shuru hota hai jahan growth linear hota hai, har RTT mein 1 MSS."

**Q3. Fast retransmit aur fast recovery?**
"Jab sender ko 3 duplicate ACKs milte hain to wo timeout ka wait kiye bina lost segment turant dobara bhej deta hai, ye fast retransmit hai. Reno mein fast recovery hoti hai: ssthresh aadha, cwnd ssthresh plus 3, aur naya ACK aane par cwnd ssthresh set karke seedha congestion avoidance mein chala jaata hai, slow start mein nahi. Tahoe mein cwnd 1 ho jaata hai."

**Q4. Flow vs congestion control?**
"Flow control receiver ko overflow se bachata hai, receiver ke advertised window rwnd se. Congestion control network ke routers ko overload se bachata hai, sender ke cwnd se. Sender min of dono use karta hai."

**Q5. SYN flood?**
"Attacker bahut saare SYN packets bhejta hai, aksar spoofed IPs se, aur final ACK kabhi nahi bhejta. Server har SYN ke liye half-open connection backlog mein rakhta hai jab tak timeout na ho, queue bhar jaati hai aur legitimate clients ke connections reject ho jaate hain. Defense: SYN cookies jisme server state store nahi karta, backlog aur timeout tuning, rate limiting, firewall ya SYN proxy, aur ingress filtering."

**Q6. TCP states?**
"Client: CLOSED, SYN_SENT, ESTABLISHED, FIN_WAIT_1, FIN_WAIT_2, TIME_WAIT. Server: LISTEN, SYN_RECEIVED, ESTABLISHED, CLOSE_WAIT, LAST_ACK, CLOSED. Active close karne wala TIME_WAIT mein jaata hai, passive close karne wala CLOSE_WAIT se LAST_ACK mein."

**Q7. AIMD?**
"Additive Increase Multiplicative Decrease: cwnd har RTT mein linearly badhta hai aur loss par aadha ho jaata hai. Isse sawtooth pattern banta hai aur multiple flows network ka fair share paate hain."

**Q8. Tahoe vs Reno?**
"Dono slow start, congestion avoidance aur fast retransmit karte hain. Fark loss par hai: Tahoe 3 duplicate ACKs par bhi cwnd 1 kar deta hai aur slow start karta hai. Reno fast recovery use karta hai aur cwnd ko ssthresh par set karke congestion avoidance mein jaata hai, jisse throughput behtar rehta hai."

**Q9. TIME_WAIT / CLOSE_WAIT?**
"TIME_WAIT active closer ki state hai jo 2 MSL rukti hai, taaki aakhri ACK lost hone par FIN dobara handle ho sake aur purane segments mar jaayein. CLOSE_WAIT tab hoti hai jab remote ne FIN bhej diya aur local application ke close ka wait hai; bahut zyada CLOSE_WAIT ka matlab application socket close nahi kar rahi, yaani bug."

**Q10. TCP server ke steps?**
"socket banao, bind se IP aur port assign karo, listen se passive mode mein jao, accept se incoming connection lo jo har client ke liye naya socket deta hai, phir recv aur send se data exchange, aur aakhir mein close. Client socket banata hai aur connect se handshake karke send aur recv karta hai."

**Q11. TCP vs UDP sockets?**
"TCP mein SOCK_STREAM, connect aur accept hote hain, aur data byte stream hota hai. UDP mein SOCK_DGRAM, koi connect ya accept nahi, har sendto mein destination address dena padta hai, aur recvfrom sender ka address bhi deta hai. UDP mein reliability application ko khud handle karni padti hai."

**Q12. Congestion collapse?**
"Jab bahut zyada traffic ke kaaran packets drop hote hain aur senders retransmit karte rehte hain, to network busy rehta hai par useful data bahut kam pahunchta hai, throughput gir jaata hai. TCP ka congestion control isse rokne ke liye hai."

**Q13. CUBIC / BBR?**
"CUBIC Linux ka default congestion control hai jo cubic function se window badhata hai, high bandwidth-delay links ke liye behtar. BBR Google ka algorithm hai jo loss ke bajaye bandwidth aur RTT ke estimate par chalta hai."

**Q14. Reliability aur congestion ek saath?**
"Reliability ACK, sequence numbers aur retransmission se aati hai. Congestion control sender ki rate adjust karta hai, kyunki retransmission bina rate control ke network ko aur overload karegi. Dono milke TCP ko reliable aur network-friendly banate hain."

### Cross-question Traps

1. **"Timeout aur 3 dup ACKs mein cwnd kitna hota hai?"** Trap. **Sahi:** Timeout: cwnd = 1 (dono Tahoe/Reno). 3 dup ACKs: Tahoe cwnd = 1; Reno cwnd = ssthresh (fast recovery).
2. **"Slow start slow kyun kehte hain jab wo exponential hai?"** **Sahi:** Naam isliye ki cwnd 1 MSS se shuru hota hai (pehle ke TCP full window ek saath bhejte the), growth exponential hi hai.
3. **"Kya SYN cookies connection state rakhte hain?"** **Sahi:** Nahi, state final valid ACK aane ke baad hi banti hai.
4. **"Server ek port par hazaron clients kaise handle karta hai?"** **Sahi:** `accept()` har connection ke liye naya socket deta hai; connection 4-tuple se alag hai.
5. **"UDP socket par `connect()` call kar sakte hain?"** **Sahi:** Haan, UDP par connect() sirf default destination set karta hai (handshake nahi hota). Typical interview mein "UDP mein connect nahi hota" bol sakte ho par ye nuance bata do to plus.

---

## 9. MCQ Practice

**Q1.** Slow start mein cwnd kaise badhta hai?
(a) Linear (b) Exponential (c) Constant (d) Random
**Ans: (b).**

**Q2.** Congestion avoidance mein cwnd?
(a) Har RTT double (b) Har RTT +1 MSS (c) Half (d) Reset to 1
**Ans: (b).**

**Q3.** Timeout hone par cwnd?
(a) Half (b) Double (c) 1 MSS (d) Unchanged
**Ans: (c).**

**Q4.** cwnd = 20 par timeout. Naya ssthresh?
(a) 1 (b) 10 (c) 20 (d) 40
**Ans: (b).**

**Q5.** Fast retransmit kitne duplicate ACKs par trigger hota hai?
(a) 1 (b) 2 (c) 3 (d) 4
**Ans: (c).**

**Q6.** Fast recovery kis version mein introduce hua?
(a) Tahoe (b) Reno (c) Vegas (d) UDP
**Ans: (b).**

**Q7.** Sender ka effective window?
(a) cwnd (b) rwnd (c) min(cwnd, rwnd) (d) max(cwnd, rwnd)
**Ans: (c).**

**Q8.** AIMD ka matlab?
(a) Additive Increase Multiplicative Decrease (b) Additive Increase Multiplicative Delay (c) Adaptive Increase Max Decrease (d) Additive Inc. Max Delay
**Ans: (a).**

**Q9.** SYN flood kis state ko bharta hai?
(a) ESTABLISHED (b) SYN_RECEIVED (c) TIME_WAIT (d) CLOSE_WAIT
**Ans: (b).**

**Q10.** SYN cookies ka fayda?
(a) Zyada bandwidth (b) Half-open state store nahi karna padta (c) Encryption (d) Faster ACK
**Ans: (b).**

**Q11.** Bahut saare CLOSE_WAIT ka kya matlab?
(a) Normal (b) Application socket close nahi kar rahi (c) SYN flood (d) Network down
**Ans: (b).**

**Q12.** TCP server mein naya client socket kaun sa call deta hai?
(a) bind (b) listen (c) accept (d) connect
**Ans: (c).**

**Q13.** UDP socket ke liye type?
(a) SOCK_STREAM (b) SOCK_DGRAM (c) SOCK_RAW (d) SOCK_SEQ
**Ans: (b).**

**Q14.** cwnd 1 se slow start mein 32 MSS tak kitne RTT?
(a) 4 (b) 5 (c) 6 (d) 32
**Ans: (b).** 1, 2, 4, 8, 16, 32 -> 5 RTT.

**Q15.** ssthresh = 8, cwnd = 1 se no-loss: round 5 ka cwnd?
(a) 8 (b) 9 (c) 16 (d) 10
**Ans: (b).** 1, 2, 4, 8, 9.

**Q16.** Tahoe mein 3 dup ACKs par cwnd?
(a) ssthresh (b) 1 MSS (c) 2 x cwnd (d) Unchanged
**Ans: (b).**

**Q17.** `htons()` kya karta hai?
(a) Host to network short (b) Hash to string (c) HTTP to socket (d) Hex to short
**Ans: (a).**

**Q18.** Congestion control kisko protect karta hai?
(a) Receiver buffer (b) Network routers (c) DNS (d) Application
**Ans: (b).**

---

## 10. Quick Revision Cheat-Sheet

- **cwnd** (network ka estimate), **rwnd** (receiver); **effective window = min(cwnd, rwnd).**
- **Slow start:** cwnd = 1 MSS se, **double per RTT** (exponential) jab tak **ssthresh.** **Congestion avoidance:** **+1 MSS per RTT** (linear). **AIMD = sawtooth.**
- **Timeout:** `ssthresh = cwnd/2`, **cwnd = 1**, slow start. **3 dup ACKs:** fast retransmit; **Tahoe: cwnd = 1**; **Reno: fast recovery, cwnd = ssthresh (+3 during recovery)**, phir avoidance.
- **Slow start counting:** k RTT mein cwnd = 2^k, total segments = **2^k - 1.** **Avg AIMD throughput ~ 0.75 W / RTT.** **Utilization = W x Tt / (Tt + RTT)**, 100% ke liye W >= 1 + 2a.
- **States:** LISTEN, SYN_SENT, SYN_RCVD, ESTABLISHED, FIN_WAIT_1/2, CLOSE_WAIT, LAST_ACK, **TIME_WAIT (2 MSL)**, CLOSING. Bahut CLOSE_WAIT = app bug; bahut SYN_RECV = SYN flood.
- **SYN flood:** half-open queue bharna (spoofed SYNs). **Defense:** SYN cookies, backlog/timeout tuning, rate limit, firewall/SYN proxy, ingress filtering.
- **Sockets:** TCP server `socket -> bind -> listen -> accept -> recv/send -> close`; client `socket -> connect -> send/recv -> close`. UDP: `socket(SOCK_DGRAM) -> bind -> recvfrom/sendto`. `accept` = naya socket per client. `recv() == 0` = peer ne close kiya. TCP **byte stream**.
- **Versions:** Tahoe, Reno, NewReno, **CUBIC (Linux)**, **BBR (Google)**.

---

> **Part 7B complete.** Transport Layer ka poora hissa ho gaya. Next: **Part 8A: Application Layer I** (DNS: hierarchy, resolution, record types, caching, "type google.com" walkthrough; HTTP: request/response, methods, status codes, cookies/sessions, HTTP versions; HTTPS/TLS handshake). Bolo **"next"**.
