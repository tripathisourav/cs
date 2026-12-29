# 📘 Operating Systems — Section 6: Deadlocks (Part A)

> **Is part mein (Part A):**
> 6.1 Deadlock kya hai? System model
> 6.2 Deadlock ki **4 necessary conditions (Coffman)**
> 6.3 Resource Allocation Graph (RAG)
> 6.4 Deadlock handling: 4 strategies ka overview
> 6.5 Deadlock **Prevention** (har condition tod ke)
> 6.6 Deadlock **Avoidance** ka concept: safe / unsafe state
> 6.7 Deadlock **Detection** aur **Recovery**
> 6.8 Ostrich Algorithm
> 💻 Code: C (bank transfer deadlock aur 2 fixes), Java (deadlock detect), Python (wait-for graph)
>
> **Next part (Part B):** **Banker's Algorithm** (safety + resource-request) ke fully solved numericals, multi-instance detection algorithm, Deadlock vs Starvation vs Livelock

---

## 📑 Index

1. [6.1 Deadlock kya hai?](#61-deadlock-kya-hai)
2. [6.2 Coffman ki 4 conditions](#62-deadlock-ki-4-necessary-conditions-coffman)
3. [6.3 Resource Allocation Graph](#63-resource-allocation-graph-rag)
4. [6.4 Handling strategies overview](#64-deadlock-handling-4-strategies)
5. [6.5 Prevention](#65-deadlock-prevention)
6. [6.6 Avoidance concept](#66-deadlock-avoidance-safe-aur-unsafe-state)
7. [6.7 Detection aur Recovery](#67-deadlock-detection-aur-recovery)
8. [6.8 Ostrich Algorithm](#68-ostrich-algorithm)
9. [Numericals](#-numericals)
10. [Code](#-code-c-java-python)
11. [Interview Corner](#-interview-corner-part-a)
12. [MCQ Practice](#-mcq-practice-part-a)
13. [Quick Revision Cheat-sheet](#-quick-revision-cheat-sheet-part-a)

---

# 6.1 Deadlock kya hai?

## 1️⃣ Ye kya hai?

**Deadlock** = ye situation jahan **processes ka ek set** aisa hai ki **set ka har process, set ke hi kisi doosre process ke kisi event (jaise resource release karna) ka intezaar kar raha hai.** Koi bhi aage nahi badh sakta, **hamesha ke liye atak gaye**.

> 📝 **One-liner:** *"Deadlock mein do ya zyada processes ek-doosre ke resource ka wait karte hain, aur koi bhi apna resource chhodta nahi, to kisi ko aage badhne ka mauka nahi milta."*

**System model:**
- Resource types: R1, R2, … (CPU cycles, memory, files, printers, locks, semaphores).
- Har type ke kuch **instances** (jaise 2 printers).
- Process resource ka use **3 steps** mein karta hai: **Request → Use → Release.**
- Agar request turant na mile to process **wait** karta hai.

## 2️⃣ Real-life analogy: Chauraha ka gridlock 🚦

Chauraha par chaaron taraf se gaadiyan aa kar beech mein ghus gayi, aur har gaadi ko aage badhne ke liye **doosre ki jagah** chahiye. Koi pehle peeche nahi hat sakta. Sab atak gaye. Ya ek **sankari pul** (bridge) par do gaadiyan aamne-saamne aa gayi.

**Code mein example:**
- Thread T1 ne **lock A** liya, ab **lock B** maang raha hai.
- Thread T2 ne **lock B** liya, ab **lock A** maang raha hai.
- Dono ek-doosre ka wait kar rahe hain. Deadlock.

## 3️⃣ Kyun zaroori hai samajhna?

- Deadlock hone par processes **hang** ho jaate hain (CPU 0% use, par kaam nahi hota). Servers, databases, OS sab affect hote hain.
- Ye **non-deterministic** hota hai: kabhi hota hai, kabhi nahi (timing par depend). Isliye pakadna mushkil.
- Interview mein **Coffman conditions, prevention vs avoidance, Banker's algorithm** bahut poochhe jaate hain.

## 4️⃣ Kaise hota hai? (ek example flow)

```
 Time →
 T1:  lock(A) ──────────► lock(B)  ❌ (B, T2 ke paas hai, T1 WAIT)
 T2:  lock(B) ──────────► lock(A)  ❌ (A, T1 ke paas hai, T2 WAIT)

 T1 ke paas A, B maang raha hai.   T2 ke paas B, A maang raha hai.   ==> DEADLOCK
```

---

# 6.2 Deadlock ki 4 necessary conditions (Coffman)

Deadlock tabhi ho sakta hai jab **chaaron conditions ek saath** sach hon. **Ek bhi tod do to deadlock nahi hoga.**

| # | Condition | Matlab | Example |
|---|---|---|---|
| **1** | **Mutual Exclusion** | Resource **non-sharable** hai: ek time par **sirf ek process** use kar sakta hai | Printer, mutex lock, write access |
| **2** | **Hold and Wait** | Process **kuch resources pakde hue** hai aur **doosre resources ka wait** kar raha hai | T1 ke paas lock A hai, lock B maang raha hai |
| **3** | **No Preemption** | Resource **zabardasti nahi chheena** ja sakta. Sirf process khud kaam khatam karke chhodta hai | Lock leke baitha thread ko OS zabardasti nahi hata sakta |
| **4** | **Circular Wait** | Processes ka ek **chakra** (cycle): P0 → P1 → P2 → ... → Pn → P0, har process agle ke resource ka wait kar raha hai | T1 → T2 → T1 |

**Yaad rakhne ka tareeka:** **M**utual exclusion, **H**old and wait, **N**o preemption, **C**ircular wait → **"M-H-N-C"**.

> 📌 **Nuance:** Circular wait ke andar hold-and-wait pehle se hai (cycle mein har process kuch pakde hue hai aur doosra maang raha hai). Isliye conditions poori tarah independent nahi hain, par prevention ke liye alag-alag treat karte hain.
>
> ⚠️ Ye conditions **necessary** hain, **sufficient nahi**: chaaron hone par bhi deadlock ho **hi** ye zaroori nahi (multi-instance resources mein cycle ke baad bhi chhoot sakte hain, 6.3).

## ❌ Common mistakes & confusions (6.1, 6.2)

- **"Teen conditions kaafi hain"** ❌. **Chaaron** chahiye.
- **"No preemption ka matlab CPU preempt nahi hota"** ❌. Yahan **resources (locks, printer)** ke preemption ki baat hai, CPU scheduling ki nahi.
- **Deadlock aur starvation same hain** ❌. Starvation mein system aage badhta hai, sirf ek process ko mauka nahi milta. (Part B mein detail.)
- **Deadlock sirf OS mein hota hai** ❌. Databases (transactions), distributed systems aur kisi bhi multi-threaded code mein hota hai.

---

# 6.3 Resource Allocation Graph (RAG)

## 1️⃣ Ye kya hai?

**RAG** ek **directed graph** hai jo dikhata hai **kaun sa process kaun sa resource pakde hue hai aur kaun sa maang raha hai.** Isse deadlock samajhna aur detect karna aasan hota hai.

**Notation:**

| Cheez | Symbol |
|---|---|
| **Process** Pi | **Circle** ⭕ |
| **Resource type** Rj | **Rectangle** ▭, andar **dots (•)** = instances ki sankhya |
| **Request edge** | **Pi → Rj** ("Pi, Rj maang raha hai") |
| **Assignment edge** | **Rj → Pi** ("Rj ka ek instance Pi ke paas hai") |
| **Claim edge** (avoidance ke liye) | **Pi ⇢ Rj** (dashed): "Pi **future mein** Rj maang sakta hai" |

Request puri hone par request edge **assignment edge** mein badal jaata hai. Resource release hone par assignment edge hat jaata hai.

## 2️⃣ Rule (⭐⭐⭐)

| Graph mein | Matlab |
|---|---|
| **Koi cycle nahi** | **Deadlock nahi** ✅ |
| **Cycle hai, aur har resource ka sirf 1 instance** | **Deadlock pakka** ☠️ |
| **Cycle hai, par resources ke multiple instances** | **Deadlock ho bhi sakta hai, nahi bhi** (cycle **necessary hai, sufficient nahi**) |

## 3️⃣ Examples

### Example A: Cycle + single instance ⇒ DEADLOCK

Edges: **R1 → P1** (R1, P1 ke paas), **P1 → R2** (P1 ko R2 chahiye), **R2 → P2** (R2, P2 ke paas), **P2 → R1** (P2 ko R1 chahiye).

```
      P1  ──── requests ───►  [R2]
      ▲                         │
      │ assigned                │ assigned
      │                         ▼
     [R1] ◄─── requests ───    P2

   Cycle: P1 → R2 → P2 → R1 → P1      (har resource ka 1 hi instance)
```
**Deadlock:** P1 ko R2 chahiye jo P2 ke paas hai. P2 ko R1 chahiye jo P1 ke paas hai. Dono atke.

### Example B: Cycle hai, par DEADLOCK NAHI (multi-instance)

R1: **1 instance**, R2: **2 instances**. Edges: P1 → R1, R1 → P3, P3 → R2, R2 → P1, **R2 → P4**.

```
    P1 ──── requests ────► [R1 •]
    ▲                          │
    │ assigned                 │ assigned
    │                          ▼
  [R2 • •] ◄─── requests ──── P3
    │
    └─ assigned ──► P4     (P4 kisi ka wait nahi kar raha)

   Cycle: P1 → R1 → P3 → R2 → P1
```
**Phir bhi deadlock nahi**, kyunki R2 ka doosra instance **P4** ke paas hai aur P4 **kisi ka wait nahi kar raha**. P4 kaam khatam karke R2 chhodega, to P3 ko R2 mil jaayega. P3 khatam hoke R1 chhodega, to P1 ko R1 mil jaayega. Sab khatam. (Cycle tab bhi tha, par **toot sakta hai**.)

### Example C: Koi cycle nahi ⇒ No deadlock

P1 → R2 (P1 R2 maang raha hai), R2 → P2 (R2 P2 ke paas), P2 kuch nahi maang raha. Cycle nahi, P2 khatam hoke R2 dega, P1 aage badhega.

### Example D: Claim edges (avoidance ke liye, single instance)

Request grant tab karo jab **request edge ko assignment edge mein badalne se graph mein cycle na bane** (claim edges bhi count hote hain). Cycle banne wali request ko rok do, ye state **unsafe** hai. (Multi-instance ke liye Banker's algorithm, Part B.)

## ❌ Common mistakes & confusions (6.3)

- **"RAG mein cycle hai to hamesha deadlock"** ❌. Sirf **single-instance** resources mein. Multi-instance mein check karna padta hai ki koi aur process resource chhod sakta hai ya nahi.
- **Edge ki direction ulti** karna. **Pi → Rj = request**, **Rj → Pi = assignment**.
- **No cycle ⇒ deadlock-free** ✅ sahi hai (ye hamesha sach hai).

---

# 6.4 Deadlock handling: 4 strategies

| # | Strategy | Idea | Kab / Kaun use karta hai |
|---|---|---|---|
| **1** | **Prevention** | 4 conditions mein se **kam se kam ek ko hamesha tod do** (deadlock ban hi na sake) | Jab cost acceptable ho, real-time/critical systems |
| **2** | **Avoidance** | **Advance info** (max need) lekar **har request par check**: state safe rahegi ya nahi. Safe ho to hi grant | **Banker's algorithm** (theory aur chhote systems) |
| **3** | **Detection & Recovery** | Deadlock **hone do**, **detect** karo, phir **recover** karo | **Databases** (transaction ko victim banake abort), kuch systems |
| **4** | **Ignore (Ostrich)** | Problem ko **ignore** karo, maano deadlock bahut rare hai | **UNIX, Linux, Windows** (general-purpose OS) |

**Trade-off:** Prevention/avoidance **safe par costly** (resource utilization kam, advance info chahiye). Ignore **sasta par risky**.

---

# 6.5 Deadlock Prevention

**Idea:** Chaar Coffman conditions mein se **ek ko impossible** bana do.

| Condition | Kaise todein | Disadvantage |
|---|---|---|
| **1. Mutual Exclusion** | Resources ko **sharable** bana do (jaise read-only files). Printer jaise resource ke liye **spooling**: sirf spooler daemon printer use karta hai, baaki queue mein daalte hain | **Ye hamesha possible nahi**: kuch resources intrinsically non-sharable (printer, write-lock, mutex). Spooling bhi sirf kuch jagah |
| **2. Hold and Wait** | **(a)** Process **shuru mein saare resources ek saath** maange (all-or-nothing). **(b)** Process tabhi naya resource maange jab uske paas **kuch na ho** (pehle sab chhodo) | **Resource utilization kam** (resource pakda hai par use nahi ho raha). **Starvation** (popular resources har waqt kisi ke paas). **Pehle se pata hona** chahiye ki kitna lagega |
| **3. No Preemption** | Agar process ki request puri nahi ho sakti to wo **apne saare held resources chhod de** (implicitly preempt) aur baad mein sab ek saath dobara maange. Ya doosre waiting process se resource **chheen lo** | Sirf aise resources ke liye jinki **state save/restore** ho sake (CPU registers, memory). **Printer/lock** ke liye nahi. **Livelock/starvation** ka khatra |
| **4. Circular Wait** | **Resource types ko number do** (total ordering). Process ko **sirf badhte hue order mein** maangna hai (R1 ke baad R3, R2 nahi) | **Order tay karna** mushkil, **sab ko follow** karna zaroori, resources ka natural use order alag ho sakta hai |

**Circular wait kyun nahi ban sakta?** Maan lo cycle P0 → P1 → … → Pn → P0 hai, aur Pi ke paas Ri hai aur wo Ri+1 maang raha hai. Ordering rule se **F(R0) < F(R1) < … < F(Rn) < F(R0)**, jo **asambhav** hai. Isliye cycle nahi.

> 💻 **Code mein sabse practical:** **Lock ordering.** Agar do locks A aur B hain, **sab threads hamesha pehle A phir B** lein (ya **chhote id wale account ko pehle lock** karo). Linux kernel mein isi tarah locks ka order document hota hai.

---

# 6.6 Deadlock Avoidance: Safe aur Unsafe state

## 1️⃣ Ye kya hai?

**Avoidance** mein OS ko **pehle se pata hota hai** ki har process **maximum kitne resources** maang sakta hai. Har request par OS dekhta hai: **"Ye resource de diya to kya system safe state mein rahega?"** Safe nahi rahega to request **rok** deta hai (process wait karta hai).

## 2️⃣ Safe state ki definition (⭐⭐⭐)

**Safe state:** aisa state jisme **kam se kam ek safe sequence** maujood ho.

**Safe sequence <P1, P2, …, Pn>:** aisi ordering jisme **har Pi ki baaki zaroorat (max − allocated)** ko **abhi available resources + saare Pj (j < i) ke chhode hue resources** se poora kiya ja sakta hai.

Matlab: pehle P1 ko jo chahiye de do, wo khatam karke apne resources lauta dega; phir P2 ko, aur aise sab ek-ek karke poore ho jaayenge.

```
        ┌───────────────────────────────┐
        │        SAB STATES             │
        │   ┌──────────┐  ┌──────────┐  │
        │   │   SAFE   │  │  UNSAFE  │  │
        │   │(deadlock │  │ ┌──────┐ │  │
        │   │ nahi hoga)│ │ │DEAD- │ │  │
        │   └──────────┘  │ │LOCK  │ │  │
        │                 │ └──────┘ │  │
        │                 └──────────┘  │
        └───────────────────────────────┘

   SAFE      ⇒  deadlock NAHI hoga
   DEADLOCK  ⇒  UNSAFE hai
   UNSAFE    ⇒  deadlock HO SAKTA hai (pakka nahi!)
```

**Avoidance ka goal:** system ko **hamesha safe state mein** rakho. **Unsafe = deadlock nahi**, par **deadlock ka khatra**.

## 3️⃣ Classic example: 12 tape drives (Galvin)

Total **12** tape drives. Teen processes:

| Process | Max need | Abhi held (t0) | Aur chahiye (Need = Max − Held) |
|---|---|---|---|
| P0 | 10 | 5 | 5 |
| P1 | 4 | 2 | 2 |
| P2 | 9 | 2 | 7 |

**t0 par:** held = 5 + 2 + 2 = 9, **free = 12 − 9 = 3.**

**Safety check (Work = free = 3).** Rule: agar **Need ≤ Work**, to process ko uski baaki zaroorat de do, wo poora hoke apne **saare** resources lauta dega. Isliye **Work = Work + Allocation** (jo wo pehle se pakde tha; zaroorat wala hissa to Work se hi aaya aur wapas Work mein hi gaya).
1. **P1:** need 2 ≤ 3 ✅ ⇒ **Work = 3 + 2 = 5**
2. **P0:** need 5 ≤ 5 ✅ ⇒ **Work = 5 + 5 = 10**
3. **P2:** need 7 ≤ 10 ✅ ⇒ khatam.

**Safe sequence: <P1, P0, P2>** ⇒ **t0 SAFE** ✅

**t1 par:** P2 ek aur drive maangta hai aur use **de di jaati hai**. Ab P2 held = 3, **free = 2.**

**Safety check (Work = free = 2):**
1. **P1:** need 2 ≤ 2 ✅ ⇒ **Work = 2 + 2 (P1 ka Allocation) = 4**
2. **P0:** need 5 ≤ 4? ❌
3. **P2:** need 6 ≤ 4? ❌

Koi aur nahi chal sakta ⇒ **UNSAFE** ⚠️ (P0 aur P2 dono aur maangenge aur wait karenge: deadlock ka khatra.) **Isliye OS ko t1 par P2 ki request rok deni chahiye thi** (P2 ko wait karwana), taaki system safe rahe.

*(Maine ye dono states code se verify kiye: t0 ⇒ safe sequence `['P1', 'P0', 'P2']`, t1 ⇒ unsafe.)*

## 4️⃣ Avoidance algorithms

| Resources | Algorithm |
|---|---|
| **Single instance** har resource type | **RAG with claim edges** (6.3 Example D): request tabhi grant karo jab cycle na bane |
| **Multiple instances** | **Banker's Algorithm** (Part B mein full numericals) |

**Avoidance ki limitations:** Max need **pehle se pata** hona chahiye; processes ki sankhya fixed honi chahiye; **overhead** har request par; resources ka under-utilization.

---

# 6.7 Deadlock Detection aur Recovery

## 1️⃣ Detection

Agar prevention/avoidance nahi hai to OS **deadlock hone deta hai**, phir **detect** karta hai.

### (a) Single instance: Wait-for Graph (WFG)

RAG se **resource nodes hata do** aur **Pi → Pj** edge lagao agar **Pi, Pj ke paas wale resource ka wait kar raha hai.**

```
   RAG:   P1 ─► R2 ─► P2          WFG:   P1 ──► P2
          (P1 R2 maangta hai,              (P1, P2 ka wait kar raha hai)
           R2 P2 ke paas hai)
```
**WFG mein cycle = deadlock.** OS periodically graph mein **cycle detection** (DFS) chalata hai. Cost: **O(n²)** (n = processes).

### (b) Multiple instances

**Banker's jaisa detection algorithm** (Available, Allocation, Request matrices). Part B mein code ke saath.

### Detection kab chalayein?

- **Har request** par jo turant paas na ho (deadlock jaldi pakda jaata hai, par **costly**).
- **Har kuch minute mein**, ya jab **CPU utilization 40% se neeche** gir jaaye (kyunki deadlock ke processes CPU nahi chalate).
- Kam baar chalane par graph mein **kai cycles** ban jaate hain, aur ye **batana mushkil** ki **kisne deadlock "banaya".**

## 2️⃣ Recovery

### (a) Process termination

| Tareeka | Detail | Fayda/Nuksaan |
|---|---|---|
| **Saare deadlocked processes abort** | Sab ko maar do | **Pakka** deadlock khatam, par **bahut costly** (lambi computation ki barbaadi) |
| **Ek-ek karke abort** | Ek process maaro, phir detection dobara, jab tak cycle na tootein | Kam nuksaan, par **har baar detection** ka overhead |

**Victim kaise chunein?** Priority, **kitna time chala hai**, **kitne resources use kiye**, **kitne aur chahiye**, **kitne processes maarne padenge**, interactive hai ya batch.

### (b) Resource preemption

Deadlocked processes se **resources zabardasti chheen lo** aur doosre ko do. 3 issues:
1. **Victim selection:** kisse chheenein (cost minimize).
2. **Rollback:** victim ko **safe state tak wapas** bhejo (ya poora abort). Isi liye **checkpointing** chahiye.
3. **Starvation:** wahi process baar-baar victim na bane. **Victim banane ki count limit** (ya rollback ki cost mein count shaamil).

**Real example (Databases):** Do transactions ne ulte order mein rows lock kiye ⇒ DB engine **wait-for graph** se deadlock detect karta hai, **ek transaction ko victim banake rollback** karta hai aur error deta hai (MySQL InnoDB: *"Deadlock found when trying to get lock; try restarting transaction"*). Application ko transaction **dobara try** karna hota hai.

---

# 6.8 Ostrich Algorithm 🐦

**Idea:** *"Sar ret mein daba lo aur maan lo problem hai hi nahi."* Deadlock ko **ignore** karo.

**Kyun?**
- Deadlock **bahut rare** hota hai.
- Prevention/avoidance/detection ka **cost** (performance, complexity) **roz** dena padta hai, deadlock ka nuksaan **kabhi-kabhi**.
- Agar deadlock ho gaya to user **reboot ya process kill** kar leta hai.

**Kaun use karta hai:** **UNIX, Linux, Windows** (general-purpose OS), aur ye isliye theek hai kyunki **convenience > correctness** ka trade-off.
**Kaun nahi:** **Real-time, safety-critical, databases** (wahan detection + recovery hota hai).

> 💡 Phir bhi tools hote hain: Linux kernel mein debugging ke liye **lockdep** (lock ordering ki violations pakadta hai), Java mein **ThreadMXBean**, `jstack`.

---

# 🔢 Numericals

### ✏️ Solved Example 1: RAG se deadlock decide karo

| Graph | Cycle? | Instances | Result |
|---|---|---|---|
| **A:** R1→P1, P1→R2, R2→P2, P2→R1 | ✅ | Sab single | **DEADLOCK** (P1 ↔ P2) |
| **B:** P1→R1, R1→P3, P3→R2, R2→P1, R2→P4 | ✅ | R2 ke 2 instances, ek P4 ke paas (P4 free-running) | **Deadlock NAHI** (P4 chhodega) |
| **C:** P1→R2, R2→P2 | ❌ | Single | **No deadlock** |

### ✏️ Solved Example 2: Minimum resources deadlock-free ke liye (⭐ GATE favourite)

**Formula:** **n processes** hain, **ek hi type ke resource ki R units**, **process i ko max m_i units** chahiye. **Deadlock se bachne ki guarantee tab milti hai jab:**

```
        R  ≥  Σ (m_i − 1)  +  1         [saare processes ke liye]

   Agar sabka max same (m):   R ≥ n × (m − 1) + 1
```

**Kyun?** **Worst case:** har process ke paas **(m_i − 1)** units hain (ek kam, to wo khatam nahi ho sakta), aur sab aur maang rahe hain. Total held = Σ(m_i − 1). **Agar R isse ek bhi zyada hai** to kam se kam **1 unit free** hai, jisse **kisi ek process** ka kaam poora ho jaata hai aur wo sab units lauta deta hai, aur baaki aage badh jaate hain.

| Q | Hal | Answer |
|---|---|---|
| 3 processes, har ek ko max **2** units. Minimum R? | 3 × (2 − 1) + 1 = 3 + 1 | **4** |
| 4 processes, har ek max **3**. Minimum R? | 4 × (3 − 1) + 1 = 8 + 1 | **9** |
| R = **7**, har process max **3**. Max kitne processes deadlock-free? | n × 2 + 1 ≤ 7 ⇒ n ≤ 3 | **3** |
| P1 max **3**, P2 max **4**, P3 max **2**. Minimum R? | (3−1) + (4−1) + (2−1) + 1 = 2 + 3 + 1 + 1 | **7** |

*(Maine in sab ko brute-force se verify kiya: `R = 3` par 3 processes (max 2 each) mein deadlock possible, `R = 4` par nahi. `R = 8` par 4 processes (max 3) mein possible, `R = 9` par nahi. Aur P1/P2/P3 wale case mein `R = 6` par possible, `R = 7` par nahi.)*

### ✏️ Solved Example 3: Safe sequence (12 tape drives)

6.6 mein poora solve kiya hai: t0 par **safe, sequence <P1, P0, P2>**; t1 par (P2 ko +1 dene par) **unsafe.**

### ✏️ Solved Example 4: Safe state check

**Q.** Total **10** units. P0: max 7, held 3. P1: max 5, held 2. P2: max 4, held 2. Free = 10 − 7 = **3**. Safe hai?

| Process | Max | Held | Need |
|---|---|---|---|
| P0 | 7 | 3 | 4 |
| P1 | 5 | 2 | 3 |
| P2 | 4 | 2 | 2 |

**Work = 3:**
1. **P1:** need 3 ≤ 3 ✅ ⇒ Work = 3 + 2 = **5**
2. **P0:** need 4 ≤ 5 ✅ ⇒ Work = 5 + 3 = **8**
3. **P2:** need 2 ≤ 8 ✅

**Safe sequence <P1, P0, P2>** ⇒ **SAFE** ✅ *(Aur sequences bhi ho sakte hain, jaise <P2, P0, P1>.)*

### 📝 Practice Problems

1. **5 processes**, har ek ko max **3** units (ek hi resource type). **Minimum kitne units** chahiye taaki deadlock na ho?
2. **R = 10** units hain, har process ko max **4**. Zyada se zyada kitne processes ke liye deadlock-free guarantee?
3. P1 max **5**, P2 max **3**, P3 max **6** (ek resource type). Minimum R?
4. RAG: **P1 → R1, R1 → P2, P2 → R2, R2 → P1**, sab single instance. Deadlock hai?
5. RAG mein cycle **P1 → R1 → P2 → R2 → P1** hai. R1 aur R2 **dono ke 2 instances** hain, aur doosre instances **P3 aur P4** ke paas hain jo **kisi ka wait nahi kar rahe**. Deadlock?
6. Total **12** drives. P0: max 10, held 5. P1: max 4, held 2. P2: max 9, held 2. **Safe sequence** batao. Phir agar P2 ko 1 aur de dein to?
7. Total **10** units. P0: max 7 held 3, P1: max 5 held 2, P2: max 4 held 2. **Safe?** Sequence do.

### ✅ Answers

1. 5 × (3 − 1) + 1 = **11**
2. n × 3 + 1 ≤ 10 ⇒ n ≤ 3. **3 processes** (n = 3 par 10 ≤ 10 ✅, n = 4 par 13 > 10 ❌)
3. (5−1) + (3−1) + (6−1) + 1 = 4 + 2 + 5 + 1 = **12**
4. Cycle P1 → R1 → P2 → R2 → P1, single instances ⇒ **Haan, deadlock.**
5. **Nahi.** P3 aur P4 free-running hain, wo khatam hoke R1/R2 ke instances chhodenge. Phir P1/P2 ki request puri ho jaayegi aur cycle toot jaayega.
6. **Safe: <P1, P0, P2>.** P2 ko +1 dene par free = 2, sirf P1 chal sakta hai (Work = 4), P0 (need 5) aur P2 (need 6) nahi ⇒ **UNSAFE.**
7. **Safe**, e.g., **<P1, P0, P2>** (ya <P2, P0, P1>).

---

# 💻 Code (C, Java, Python)

## 1️⃣ C: Bank transfer deadlock aur do fixes

```c
/* bank.c -- Deadlock demo: do accounts ke beech transfer (opposite directions)
   Compile: gcc bank.c -o bank -pthread
   Run    : ./bank deadlock   (galat: deadlock ho jayega)
            ./bank ordered    (fix 1: lock ordering -> circular wait nahi)
            ./bank trylock    (fix 2: trylock + wapas chhodna -> hold-and-wait nahi)     */
#include <stdio.h>
#include <stdlib.h>
#include <string.h>
#include <pthread.h>
#include <unistd.h>

typedef struct { int id; long balance; pthread_mutex_t lock; } Account;
Account acc[2];
int mode = 0;                                    /* 0 deadlock, 1 ordered, 2 trylock */

void transfer(Account *from, Account *to, long amount, unsigned *seed) {
    if (mode == 0) {                             /* HAR koi pehle apna 'from' lock leta hai */
        pthread_mutex_lock(&from->lock);
        usleep(1000);                            /* beech mein thoda time: doosra thread bhi apna pehla lock le le */
        pthread_mutex_lock(&to->lock);
    } else if (mode == 1) {                      /* hamesha CHHOTE id wala account pehle lock */
        Account *first  = from->id < to->id ? from : to;
        Account *second = from->id < to->id ? to : from;
        pthread_mutex_lock(&first->lock);
        usleep(1000);
        pthread_mutex_lock(&second->lock);
    } else {                                     /* trylock: dono nahi mile to jo liya wo chhod do */
        while (1) {
            pthread_mutex_lock(&from->lock);
            usleep(1000);
            if (pthread_mutex_trylock(&to->lock) == 0) break;      /* dono mil gaye */
            pthread_mutex_unlock(&from->lock);                     /* nahi mila: apna lock wapas (hold-and-wait toota) */
            usleep(1000 + rand_r(seed) % 3000);                    /* random backoff (livelock se bachne ke liye) */
        }
    }
    from->balance -= amount;                     /* CRITICAL SECTION */
    to->balance   += amount;
    pthread_mutex_unlock(&to->lock);
    pthread_mutex_unlock(&from->lock);
}

void *t1(void *a) { unsigned s = 1; for (int i = 0; i < 50; i++) transfer(&acc[0], &acc[1], 10, &s); return NULL; }
void *t2(void *a) { unsigned s = 2; for (int i = 0; i < 50; i++) transfer(&acc[1], &acc[0],  5, &s); return NULL; }

int main(int argc, char **argv) {
    if (argc > 1 && strcmp(argv[1], "ordered") == 0) mode = 1;
    if (argc > 1 && strcmp(argv[1], "trylock") == 0) mode = 2;
    for (int i = 0; i < 2; i++) { acc[i].id = i; acc[i].balance = 1000; pthread_mutex_init(&acc[i].lock, NULL); }

    pthread_t a, b;
    pthread_create(&a, NULL, t1, NULL);          /* A -> B  (50 baar x 10) */
    pthread_create(&b, NULL, t2, NULL);          /* B -> A  (50 baar x 5)  */
    pthread_join(a, NULL); pthread_join(b, NULL);

    printf("Mode %-8s: A = %ld, B = %ld, total = %ld\n", mode == 0 ? "deadlock" : mode == 1 ? "ordered" : "trylock",
           acc[0].balance, acc[1].balance, acc[0].balance + acc[1].balance);
    return 0;
}
```

**Results (maine teeno modes test kiye):**

| Mode | Result |
|---|---|
| **`./bank deadlock`** | **Kuch print nahi hua, 5 sec baad `timeout` ne maar diya (exit code 124).** DEADLOCK ☠️ |
| **`./bank ordered`** (3 baar) | `Mode ordered : A = 750, B = 1250, total = 2000` ✅ |
| **`./bank trylock`** (3 baar) | `Mode trylock : A = 750, B = 1250, total = 2000` ✅ |

**Hisaab:** A se 50 × 10 = 500 gaye, B se A ko 50 × 5 = 250 aaye ⇒ A = 1000 − 500 + 250 = **750**, B = **1250**, total **2000** (paisa kahin kho nahi gaya ✅).

**Kaun si condition tooti?**
- **`ordered`:** dono threads **pehle chhote id wala account** lock karte hain ⇒ **circular wait impossible**.
- **`trylock`:** doosra lock na mile to **pehla chhod dete hain** ⇒ **hold-and-wait toot gaya**. (Random **backoff** zaroori hai, nahi to dono baar-baar ek saath try karke **livelock** mein phans sakte hain, Part B.)

**Hung process `ps` mein kaisa dikhta hai?** (deadlock mode ko background mein chalake test kiya)
```
  PID STAT %CPU NLWP CMD
  419 Sl    0.0    3 ./bank deadlock
```
**STAT `Sl` (sleeping, multi-threaded), `%CPU = 0.0`.** Deadlock ki pehchaan: **program ruka hai aur CPU use nahi ho raha.** (Infinite loop hota to **~100% CPU** dikhta.)

**Real debugging commands (Linux):**

| Command | Kya batata hai |
|---|---|
| `ps -o pid,stat,pcpu,nlwp,cmd -p <pid>` | Sleeping + 0% CPU = shak (atka hua) |
| `strace -p <pid>` | Threads `futex(..., FUTEX_WAIT, ...)` par atke dikhte hain |
| `gdb -p <pid>` ⇒ `thread apply all bt` | **Har thread ka stack**, kaun kis lock par atka |
| `jstack <pid>` (Java) | **"Found one Java-level deadlock"** ki report |
| `lslocks` | System ke saare file locks |

## 2️⃣ Java: Deadlock banana aur detect karna

```java
// DeadlockDemo.java -- Java mein deadlock banana aur ThreadMXBean se detect karna
// Run: java DeadlockDemo.java          (deadlock banega aur detect hoga)
//      java DeadlockDemo.java fixed    (dono threads same order mein lock lete hain)
import java.lang.management.ManagementFactory;
import java.lang.management.ThreadInfo;
import java.lang.management.ThreadMXBean;

public class DeadlockDemo {
    static final Object lockA = new Object();
    static final Object lockB = new Object();

    static void pause(long ms) { try { Thread.sleep(ms); } catch (InterruptedException e) {} }

    public static void main(String[] args) throws Exception {
        boolean fixed = args.length > 0 && args[0].equals("fixed");

        Thread t1 = new Thread(() -> {                    // T1: pehle A phir B
            synchronized (lockA) {
                pause(200);
                synchronized (lockB) { System.out.println("T1: dono locks mil gaye, kaam khatam"); }
            }
        }, "T1");

        Thread t2 = new Thread(() -> {
            Object first  = fixed ? lockA : lockB;        // fixed: T2 bhi pehle A phir B (lock ordering)
            Object second = fixed ? lockB : lockA;        // deadlock: T2 pehle B phir A
            synchronized (first) {
                pause(200);
                synchronized (second) { System.out.println("T2: dono locks mil gaye, kaam khatam"); }
            }
        }, "T2");

        t1.setDaemon(true); t2.setDaemon(true);           // taaki deadlock mein bhi program band ho sake
        t1.start(); t2.start();
        pause(1500);                                       // threads ko apna kaam karne do

        ThreadMXBean mx = ManagementFactory.getThreadMXBean();
        long[] ids = mx.findDeadlockedThreads();           // JVM khud cycle dhoondhta hai
        if (ids == null) {
            System.out.println("Koi deadlock nahi mila.");
        } else {
            System.out.println("DEADLOCK mila! Threads: " + ids.length);
            for (ThreadInfo ti : mx.getThreadInfo(ids))
                System.out.println("  " + ti.getThreadName() + " ruka hai lock " + ti.getLockName()
                                   + " ke liye, jo " + ti.getLockOwnerName() + " ke paas hai");
        }
    }
}
```

**Output (Java 21 par test kiya hua; `@xxxx` object ka hash hai, har run mein alag):**

```
$ java DeadlockDemo.java
DEADLOCK mila! Threads: 2
  T1 ruka hai lock java.lang.Object@xxxx ke liye, jo T2 ke paas hai
  T2 ruka hai lock java.lang.Object@xxxx ke liye, jo T1 ke paas hai

$ java DeadlockDemo.java fixed
T2: dono locks mil gaye, kaam khatam
T1: dono locks mil gaye, kaam khatam
Koi deadlock nahi mila.
```
(`fixed` mein T1/T2 ke print ka order badal sakta hai. Zaroori baat: dono khatam hue.)

**Samajh:** `findDeadlockedThreads()` JVM ke andar **wait-for graph mein cycle** dhoondhta hai (6.7 detection). Ye **cycle T1 → T2 → T1** hi hai.

## 3️⃣ Python: RAG se Wait-For Graph aur cycle detection (DFS)

```python
# wfg.py -- Resource Allocation Graph (single-instance resources) se Wait-For Graph banao aur deadlock (cycle) dhoondho
def find_cycle(graph):
    """graph: dict  P -> [P', ...]   ("P, P' ka wait kar raha hai"). Cycle mile to list, warna None"""
    WHITE, GREY, BLACK = 0, 1, 2
    color = {n: WHITE for n in graph}
    path = []

    def dfs(u):
        color[u] = GREY; path.append(u)
        for v in graph.get(u, []):
            if color.get(v, WHITE) == GREY:                 # GREY mila = back edge = CYCLE
                return path[path.index(v):] + [v]
            if color.get(v, WHITE) == WHITE:
                cyc = dfs(v)
                if cyc: return cyc
        path.pop(); color[u] = BLACK
        return None

    for n in list(graph):
        if color[n] == WHITE:
            cyc = dfs(n)
            if cyc: return cyc
    return None

def rag_to_wfg(request_edges, assign_edges):
    """request_edges: [(P, R)]  -> process P resource R maangta hai   (P -> R)
       assign_edges : [(R, P)]  -> resource R process P ke paas hai   (R -> P)"""
    holder = {r: p for r, p in assign_edges}
    wfg = {p: [] for _, p in assign_edges}
    for p, r in request_edges:
        wfg.setdefault(p, [])
        if r in holder and holder[r] != p:
            wfg[p].append(holder[r])                          # P ko us process ka wait hai jiske paas R hai
    return wfg

tests = {
  "Example A (2 processes)":
      ([("P1","R2"), ("P2","R1")], [("R1","P1"), ("R2","P2")]),
  "Example B (3 processes circular)":
      ([("P1","R2"), ("P2","R3"), ("P3","R1")], [("R1","P1"), ("R2","P2"), ("R3","P3")]),
  "Example C (chain, no cycle)":
      ([("P1","R2")], [("R1","P1"), ("R2","P2")]),
}
for name, (req, asg) in tests.items():
    g = rag_to_wfg(req, asg)
    cyc = find_cycle(g)
    print(f"{name}: wait-for graph = {g}")
    print("   =>", ("DEADLOCK, cycle: " + " -> ".join(cyc)) if cyc else "Deadlock nahi (cycle nahi)")
```

**Output (test kiya hua):**
```
Example A (2 processes): wait-for graph = {'P1': ['P2'], 'P2': ['P1']}
   => DEADLOCK, cycle: P1 -> P2 -> P1
Example B (3 processes circular): wait-for graph = {'P1': ['P2'], 'P2': ['P3'], 'P3': ['P1']}
   => DEADLOCK, cycle: P1 -> P2 -> P3 -> P1
Example C (chain, no cycle): wait-for graph = {'P1': ['P2'], 'P2': []}
   => Deadlock nahi (cycle nahi)
```
Note: Ye code **single-instance** resources ke liye hai. Multi-instance ke liye Part B ka detection algorithm.

---

# 🎤 Interview Corner (Part A)

🔥 = very frequently asked   ⭐ = sometimes asked

**Q1 🔥 Deadlock kya hai? Ek example do.**
> "Deadlock mein processes ka ek set aisa hota hai jisme har process kisi doosre process ke resource chhodne ka wait kar raha hai, aur koi aage nahi badh paata. Jaise thread T1 ke paas lock A hai aur wo lock B maang raha hai, jabki T2 ke paas lock B hai aur wo lock A maang raha hai."

**Q2 🔥 Deadlock ki 4 necessary conditions batao.**
> "Mutual exclusion, hold and wait, no preemption, aur circular wait. Deadlock tabhi hota hai jab chaaron ek saath sach hon, ek bhi tod do to deadlock nahi hota."

**Q3 🔥 Deadlock prevent kaise karte hain?**
> "Chaar conditions mein se kisi ek ko tod kar. Hold and wait todne ke liye saare resources ek saath maangte hain. No preemption todne ke liye request fail hone par held resources chhod dete hain. Circular wait todne ke liye resources ko number dekar hamesha badhte order mein maangte hain. Mutual exclusion aksar nahi todi ja sakti kyunki kuch resources non-sharable hote hain."

**Q4 🔥 Resource Allocation Graph kya hai? Cycle ka kya matlab hai?**
> "RAG ek directed graph hai jisme process se resource ki edge request hai aur resource se process ki edge assignment hai. Agar cycle nahi hai to deadlock nahi. Agar cycle hai aur har resource ka ek hi instance hai to deadlock pakka hai. Multiple instances mein cycle ke baad bhi deadlock ho bhi sakta hai aur nahi bhi."

**Q5 🔥 Deadlock handle karne ke tareeke?**
> "Chaar tareeke: prevention, avoidance, detection aur recovery, aur ignore karna, jise ostrich algorithm kehte hain. Prevention aur avoidance deadlock hone se rokte hain, detection mein hone dete hain aur baad mein recover karte hain, aur general-purpose OS jaise Linux aur Windows aksar ignore karte hain."

**Q6 🔥 Safe state aur unsafe state kya hain? Kya unsafe state ka matlab deadlock hai?**
> "Safe state wo hai jisme ek safe sequence maujood ho, yaani processes ko ek order mein chalaya ja sakta hai taaki sab apna maximum le kar khatam ho jayein. Safe state mein deadlock nahi hota. Unsafe state mein deadlock ho sakta hai, par pakka nahi hota. Deadlock hamesha unsafe state hai, par unsafe state hamesha deadlock nahi hai."

**Q7 🔥 Prevention aur avoidance mein kya fark hai?**
> "Prevention structurally ek Coffman condition ko impossible bana deta hai, bina advance information ke. Avoidance mein maximum need pehle se pata hona chahiye aur OS har request par dekhta hai ki state safe rahegi ya nahi, jaise Banker's algorithm. Avoidance zyada flexible hai par overhead aur advance info chahiye."

**Q8 ⭐ Deadlock detect kaise karte hain?**
> "Single instance resources ke liye wait-for graph banate hain aur usme cycle dhoondhte hain. Multiple instances ke liye Banker's jaisa detection algorithm chalate hain. Isse periodically ya jab CPU utilization gir jaye tab chalate hain."

**Q9 ⭐ Deadlock se recover kaise karte hain?**
> "Process termination, yaani saare deadlocked processes ya ek-ek karke abort karna, ya resource preemption, jisme victim chunkar uske resources chheenkar rollback karte hain. Dhyan rakhna padta hai ki wahi process baar-baar victim na bane, warna starvation hoga."

**Q10 ⭐ Ostrich algorithm kya hai aur kyun use hota hai?**
> "Isme deadlock ko ignore kar dete hain, maan ke ki wo bahut rare hai. Prevention ya detection ka cost har waqt dena padta hai jabki deadlock kabhi-kabhi hota hai. UNIX, Linux aur Windows yehi karte hain, aur zarurat par user reboot ya process kill kar deta hai."

**Q11 🔥 Code mein deadlock se kaise bachte hain?**
> "Sabse practical tareeka lock ordering hai: sab threads locks ko hamesha ek hi fixed order mein lete hain. Doosra tareeka trylock hai: doosra lock na mile to pehla chhodkar dobara try karte hain, aur ek hi baar mein saare locks lena. Timeouts bhi use hote hain."

**Q12 ⭐ n processes ko max m units chahiye, deadlock se bachne ke liye minimum kitne resources?**
> "n times m minus 1, plus 1. Worst case mein har process ke paas m minus 1 units hote hain aur sab aur maang rahe hain, to ek extra unit hone par kam se kam ek process poora ho jaata hai."

### 🪤 Cross-question traps

**Trap 1:** *"RAG mein cycle hai, to deadlock hai na?"*
→ **Sirf tab jab har resource ka ek hi instance ho.** Multi-instance mein cycle ke bawajood koi aur process resource chhod sakta hai (Example B).

**Trap 2:** *"Unsafe state matlab deadlock?"*
→ **Nahi.** Unsafe state mein deadlock **ho sakta hai**, par zaroori nahi. Avoidance conservative hai: wo unsafe state tak jaata hi nahi.

**Trap 3:** *"Mutual exclusion tod do to deadlock khatam?"*
→ Theory mein haan, par **practically aksar impossible** (printer, write lock). Isliye prevention mein baaki teen conditions par zyada focus hota hai.

**Trap 4:** *"Circular wait ho to hold-and-wait apne aap hoga na?"*
→ **Haan**, cycle mein har process kuch pakde hue hai aur doosra maang raha hai. Isiliye conditions poori tarah independent nahi hain.

**Trap 5:** *"Deadlock aur infinite loop mein kaise fark karoge?"*
→ **CPU usage dekhkar.** Deadlock mein process sleeping/blocked hota hai, **CPU ~0%**. Infinite loop mein **CPU ~100%**. Phir `jstack`/`gdb` se threads ka stack dekho.

---

# 📝 MCQ Practice (Part A)

**Q1.** Niche mein se kaun sa Coffman condition **nahi** hai?
(A) Mutual exclusion  (B) Hold and wait  (C) Circular wait  (D) Preemption
**Ans: (D)**: Sahi condition "**No** preemption" hai.

**Q2.** Resources ko number dekar badhte order mein maangna kis condition ko todta hai?
(A) Mutual exclusion  (B) Hold and wait  (C) No preemption  (D) Circular wait
**Ans: (D)**

**Q3.** Process shuru mein saare resources ek saath maange. Ye kaun si condition todta hai?
(A) Mutual exclusion  (B) Hold and wait  (C) Circular wait  (D) No preemption
**Ans: (B)**

**Q4.** RAG mein har resource ka ek hi instance hai aur graph mein cycle hai. Iska matlab?
(A) Deadlock nahi  (B) Deadlock ho sakta hai  (C) Deadlock pakka hai  (D) Starvation
**Ans: (C)**

**Q5.** RAG mein cycle hai par resources ke multiple instances hain. Deadlock?
(A) Pakka hai  (B) Ho bhi sakta hai aur nahi bhi  (C) Kabhi nahi  (D) Sirf unsafe state
**Ans: (B)**

**Q6.** Ostrich algorithm ka matlab?
(A) Deadlock ko ignore karna  (B) Deadlock prevent karna  (C) Deadlock detect karna  (D) Deadlock avoid karna
**Ans: (A)**

**Q7.** Safe state ka matlab?
(A) Koi process wait nahi karta  (B) Ek safe sequence maujood hai  (C) Sab resources free hain  (D) Deadlock ho chuka hai
**Ans: (B)**

**Q8.** Unsafe state ke baare mein sahi kya hai?
(A) Deadlock pakka hota hai  (B) Deadlock ho sakta hai  (C) Kabhi deadlock nahi hota  (D) Starvation hota hai
**Ans: (B)**

**Q9.** Deadlock avoidance ke liye OS ko kya pata hona chahiye?
(A) Process ka naam  (B) Har process ka maximum resource need  (C) CPU speed  (D) Memory size
**Ans: (B)**

**Q10.** 3 processes, har ek ko max 2 units (ek hi type). Deadlock-free ke liye minimum kitne units?
(A) 3  (B) 4  (C) 5  (D) 6
**Ans: (B)**: 3 × (2 − 1) + 1 = 4.

**Q11.** Wait-for graph kab use hota hai?
(A) Multi-instance resources ke liye  (B) Single-instance resources mein deadlock detect karne ke liye  (C) Scheduling ke liye  (D) Memory allocation ke liye
**Ans: (B)**

**Q12.** Deadlock recovery ka kaun sa tareeka **nahi** hai?
(A) Process termination  (B) Resource preemption  (C) Rollback  (D) Spooling
**Ans: (D)**: Spooling mutual exclusion todne ka prevention technique hai.

**Q13.** Ek hung program ka CPU usage ~0% aur state `S` (sleeping) hai, aur do locks use ho rahe hain. Sabse zyada sambhavna?
(A) Infinite loop  (B) Deadlock  (C) Zombie  (D) CPU-bound kaam
**Ans: (B)**

---

# ⚡ Quick Revision Cheat-sheet (Part A)

- **Deadlock** = processes ka set, har ek doosre ke event ka wait karta hai, koi aage nahi badhta.
- **4 Coffman conditions (sab ek saath):** **Mutual Exclusion**, **Hold & Wait**, **No Preemption**, **Circular Wait**. Ek tod do ⇒ deadlock nahi.
- **RAG:** Pi → Rj = **request**, Rj → Pi = **assignment**. **No cycle ⇒ no deadlock.** **Cycle + single instance ⇒ deadlock.** **Cycle + multi-instance ⇒ maybe.**
- **4 strategies:** **Prevention** (condition tod), **Avoidance** (safe state, Banker's), **Detection & Recovery**, **Ostrich** (ignore, Linux/Windows/UNIX).
- **Prevention:** HW ⇒ sab ek saath maango / pehle sab chhodo. NP ⇒ blocked ho to held chhodo. **CW ⇒ resource ordering (lock ordering).** ME ⇒ sharable/spooling (aksar nahi ho sakta).
- **Safe state** = safe sequence maujood. **Deadlock ⊂ Unsafe.** Unsafe ≠ deadlock. 12 tape drives: t0 safe <P1, P0, P2>, +1 to P2 ⇒ unsafe.
- **Detection:** single-instance ⇒ **wait-for graph cycle**. Multi-instance ⇒ Banker's jaisa algorithm. **Recovery:** process termination (sab / ek-ek), resource preemption (victim, rollback, starvation).
- **Min resources (single type):** **R ≥ Σ(mᵢ − 1) + 1**, same max ho to **n(m−1) + 1**. (3 processes, max 2 ⇒ 4.)
- **Code mein:** hamesha **fixed lock order** ya **trylock + release**. Hung program: **CPU 0%, state S**. `jstack`, `gdb`, `strace -p`.

---

## ➡️ Next: Section 6, Part B

**Banker's Algorithm: data structures (Available, Max, Allocation, Need), Safety algorithm, Resource-Request algorithm, fully solved numericals (safe/unsafe, request grant ya nahi), multiple-instance Deadlock Detection algorithm ke numericals, Deadlock vs Starvation vs Livelock (aur ek livelock demo), aur Python simulator.**

Ready ho to **"next"** bolo. 🚀
