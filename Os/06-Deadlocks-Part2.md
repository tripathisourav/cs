# 📘 Operating Systems — Section 6: Deadlocks (Part B)

> **Part A (ho chuka):** Deadlock, Coffman conditions, RAG, prevention, avoidance concept (safe/unsafe), detection (wait-for graph), recovery, ostrich
>
> **Is part mein (Part B):**
> 6.9 **Banker's Algorithm**: data structures, Safety algorithm, Resource-Request algorithm, fully solved numericals
> 6.10 **Deadlock Detection** (multiple instances) ke numericals
> 6.11 **Deadlock vs Starvation vs Livelock** (aur ek livelock demo)
> 💻 Python simulator (Banker's + detection), C livelock demo
> 📝 Practice set (answers ke saath)
>
> **Next section:** Section 7: Inter-Process Communication (IPC)

---

## 📑 Index

1. [6.9 Banker's Algorithm](#69-bankers-algorithm)
2. [6.10 Deadlock Detection (multi-instance)](#610-deadlock-detection-multiple-instances)
3. [6.11 Deadlock vs Starvation vs Livelock](#611-deadlock-vs-starvation-vs-livelock)
4. [Python Simulator](#-python-simulator-bankers--detection)
5. [Practice Set](#-practice-set-answers-ke-saath)
6. [Interview Corner](#-interview-corner-part-b)
7. [MCQ Practice](#-mcq-practice-part-b)
8. [Quick Revision Cheat-sheet](#-quick-revision-cheat-sheet-part-b)

---

# 6.9 Banker's Algorithm

## 1️⃣ Ye kya hai?

**Banker's Algorithm** (Dijkstra) ek **deadlock avoidance** algorithm hai jo **multiple instances** wale resources ke liye kaam karta hai. (RAG wala claim-edge algorithm sirf single-instance ke liye tha.)

**Naam kyun?** Bank apne customers ko **credit limit (max)** deta hai. Bank tab hi naya loan deta hai jab uske baad bhi **kisi na kisi order mein sabhi customers ki zaroorat poori ho sake**, taaki bank kabhi aisi halat mein na phanse ki cash khatam ho aur koi customer apna kaam poora na kar paye.

## 2️⃣ Analogy: Bank ka loan officer 🏦

Bank ke paas **₹100 cr** hai. 3 customers ki limit: A ₹70 cr, B ₹40 cr, C ₹60 cr. Abhi diye: A ko ₹30, B ko ₹20, C ko ₹20. **Bacha: ₹30 cr.**
- Agar B ko **₹20 cr aur** chahiye (40 − 20), bank ke paas ₹30 hai ⇒ de sakta hai. B kaam khatam karke **poora ₹40 lauta dega**. Ab bank ke paas ₹50, to A ya C ko bhi poora kiya ja sakta hai.
- Bank loan **us order mein** deta hai jisme sab ka kaam poora ho sake. Agar koi request aisi ho ki **koi bhi customer poora nahi ho sakta**, to bank **mana kar deta hai**, chahe cash abhi available ho.

## 3️⃣ Kyun zaroori hai?

Multi-instance resources (jaise 10 printers, 3 types ke resources) mein **cycle hone par bhi deadlock ho ya na ho**. Banker's **har request par** dekhta hai ki system **safe state** mein rahega ya nahi, aur request grant tabhi karta hai jab safe rahe.

## 4️⃣ Kaise kaam karta hai?

### Data structures (n = processes ki sankhya, m = resource types ki sankhya)

| Structure | Size | Matlab |
|---|---|---|
| **Available** | vector[m] | Har resource type ke **free instances** abhi |
| **Max** | matrix[n][m] | Process i **zyada se zyada kitne** instances maang sakta hai (advance mein pata) |
| **Allocation** | matrix[n][m] | Process i ke paas **abhi kitne** hain |
| **Need** | matrix[n][m] | Process i ko **aur kitne chahiye** |

```
        Need[i][j]  =  Max[i][j]  −  Allocation[i][j]
```

**Vector comparison:** `X ≤ Y` ka matlab **har position par** X[j] ≤ Y[j]. Jaise (1,2,2) ≤ (3,3,2) ✅ par (7,4,3) ≤ (5,3,2) ❌.

### 🔍 A) Safety Algorithm (state safe hai ya nahi?)

1. **Work = Available**, **Finish[i] = false** (sab ke liye).
2. Aisa **i** dhoondho jisme **Finish[i] == false** aur **Need[i] ≤ Work**. **Nahi mila to step 4.**
3. **Work = Work + Allocation[i]**, **Finish[i] = true**. Wapas step 2.
4. Agar **saare Finish[i] == true** ⇒ **SAFE** (safe sequence = jis order mein process pick hue). Warna **UNSAFE**.

**Step 3 mein `Work + Allocation[i]` kyun?** Pi ko apni Need Work se mil gayi, wo poora hoke **apna poora max** lauta dega: (Allocation + Need). Need Work se hi aayi thi, to Work ko **sirf Allocation[i]** ka net faayda hota hai.

*Complexity:* **O(m × n²)**.

### 📝 B) Resource-Request Algorithm (request grant karein ya nahi?)

Process **Pi** ne **Request_i** maangi:

1. **Request_i ≤ Need_i?** Nahi ⇒ **ERROR** (process apni max claim se zyada maang raha hai). Haan ⇒ step 2.
2. **Request_i ≤ Available?** Nahi ⇒ **Pi WAIT** karega (resources abhi hain hi nahi). Haan ⇒ step 3.
3. **Pretend** karo ki de diya:
   ```
   Available  = Available − Request_i
   Allocation_i = Allocation_i + Request_i
   Need_i       = Need_i − Request_i
   ```
   Ab **Safety algorithm** chalao.
   - **Safe** ⇒ request **GRANT** (naya state rakho).
   - **Unsafe** ⇒ **purana state wapas**, Pi **WAIT** karta hai (chahe resources abhi available ho).

---

### ✏️ Solved Example 1: Safety algorithm (classic Galvin snapshot)

**5 processes** P0–P4, **3 resource types**: A (10 instances), B (5), C (7). Snapshot at T0:

| Process | Allocation (A B C) | Max (A B C) |
|---|---|---|
| P0 | 0 1 0 | 7 5 3 |
| P1 | 2 0 0 | 3 2 2 |
| P2 | 3 0 2 | 9 0 2 |
| P3 | 2 1 1 | 2 2 2 |
| P4 | 0 0 2 | 4 3 3 |

**Available = (3, 3, 2).** (Check: Allocation ka column-sum A = 7, B = 2, C = 5. Total: A = 7 + 3 = 10 ✅, B = 2 + 3 = 5 ✅, C = 5 + 2 = 7 ✅.)

**Step 1: Need = Max − Allocation**

| Process | Need (A B C) |
|---|---|
| P0 | 7−0, 5−1, 3−0 = **7 4 3** |
| P1 | 3−2, 2−0, 2−0 = **1 2 2** |
| P2 | 9−3, 0−0, 2−2 = **6 0 0** |
| P3 | 2−2, 2−1, 2−1 = **0 1 1** |
| P4 | 4−0, 3−0, 3−2 = **4 3 1** |

**Step 2: Safety algorithm (Work = (3,3,2))** (har baar P0 se scan karte hain, jo pehla milega wo pick):

| Round | Scan | Chuna gaya | Need ≤ Work? | Work (naya) = Work + Allocation |
|---|---|---|---|---|
| 1 | P0 (7,4,3) ≰ (3,3,2) ❌ → P1 | **P1** | (1,2,2) ≤ (3,3,2) ✅ | (3,3,2) + (2,0,0) = **(5,3,2)** |
| 2 | P0 ❌ (7>5), P2 (6,0,0) ❌ (6>5) → P3 | **P3** | (0,1,1) ≤ (5,3,2) ✅ | (5,3,2) + (2,1,1) = **(7,4,3)** |
| 3 | P0 (7,4,3) ≤ (7,4,3) ✅ | **P0** | ✅ | (7,4,3) + (0,1,0) = **(7,5,3)** |
| 4 | P2 (6,0,0) ≤ (7,5,3) ✅ | **P2** | ✅ | (7,5,3) + (3,0,2) = **(10,5,5)** |
| 5 | P4 (4,3,1) ≤ (10,5,5) ✅ | **P4** | ✅ | (10,5,5) + (0,0,2) = **(10,5,7)** |

Saare Finish = true ⇒ **SAFE ✅ Safe sequence: <P1, P3, P0, P2, P4>**
Check: final Work = **(10, 5, 7) = total resources** ✅ (sab wapas aa gaye).

> 💡 **Safe sequence unique nahi hota.** **<P1, P3, P4, P2, P0>** bhi valid hai (code se verify kiya). Exam mein "ek safe sequence do" ya "kya safe hai" poochte hain, to **koi bhi valid sequence** theek hai.

---

### ✏️ Solved Example 2: Request grant hogi? P1 ne (1, 0, 2) maanga

**Pichle example ki state se.** Request₁ = **(1, 0, 2)**.

1. **Request ≤ Need?** (1,0,2) ≤ (1,2,2) ✅
2. **Request ≤ Available?** (1,0,2) ≤ (3,3,2) ✅
3. **Pretend allocation:**
   - Available = (3,3,2) − (1,0,2) = **(2,3,0)**
   - Allocation P1 = (2,0,0) + (1,0,2) = **(3,0,2)**
   - Need P1 = (1,2,2) − (1,0,2) = **(0,2,0)**

   **Safety (Work = (2,3,0)):**

   | Round | Chuna gaya | Need ≤ Work | Work (naya) |
   |---|---|---|---|
   | 1 | **P1** (pehle P0 dekha: Need (7,4,3) bahut badi ❌) | (0,2,0) ≤ (2,3,0) ✅ | (2,3,0) + (3,0,2) = **(5,3,2)** |
   | 2 | **P3** | (0,1,1) ≤ (5,3,2) ✅ (P2 ❌ 6>5) | (5,3,2) + (2,1,1) = **(7,4,3)** |
   | 3 | **P0** | (7,4,3) ≤ (7,4,3) ✅ | (7,4,3) + (0,1,0) = **(7,5,3)** |
   | 4 | **P2** | (6,0,0) ≤ (7,5,3) ✅ | **(10,5,5)** |
   | 5 | **P4** | (4,3,1) ≤ (10,5,5) ✅ | **(10,5,7)** |

   Safe sequence **<P1, P3, P0, P2, P4>** ⇒ **SAFE** ⇒ **Request GRANT ✅**

**Ab nayi state:** Available = **(2,3,0)**, Allocation P1 = **(3,0,2)**, Need P1 = **(0,2,0)**.

---

### ✏️ Solved Example 3: P4 ne (3, 3, 0) maanga (upar wali nayi state mein)

Need P4 = (4,3,1). Available = (2,3,0).
1. Request ≤ Need? (3,3,0) ≤ (4,3,1) ✅
2. **Request ≤ Available?** (3,3,0) ≤ (2,3,0)? **3 > 2 ❌**

⇒ **Resources abhi hain hi nahi, P4 WAIT karega.** *(Safety algorithm chalane ki zaroorat bhi nahi.)*

### ✏️ Solved Example 4: P0 ne (0, 2, 0) maanga (⭐ resources available par phir bhi DENY)

Same state: Available = (2,3,0). Need P0 = (7,4,3).
1. Request ≤ Need? (0,2,0) ≤ (7,4,3) ✅
2. Request ≤ Available? (0,2,0) ≤ (2,3,0) ✅
3. **Pretend:**
   - Available = (2,3,0) − (0,2,0) = **(2,1,0)**
   - Allocation P0 = (0,1,0) + (0,2,0) = (0,3,0)
   - Need P0 = (7,4,3) − (0,2,0) = **(7,2,3)**

   **Naye Needs:** P0 (7,2,3), P1 (0,2,0), P2 (6,0,0), P3 (0,1,1), P4 (4,3,1).
   **Safety (Work = (2,1,0)):**
   - P0 (7,2,3) ≤ (2,1,0)? ❌
   - P1 (0,2,0) ≤ (2,1,0)? B: 2 > 1 ❌
   - P2 (6,0,0)? A: 6 > 2 ❌
   - P3 (0,1,1)? C: 1 > 0 ❌
   - P4 (4,3,1)? ❌

   **Koi bhi process aage nahi badh sakta ⇒ UNSAFE ⇒ Request DENY ❌.** P0 **WAIT** karega, aur state purani wapas.

👉 **Seekh:** Resources available hone par bhi request mana ho sakti hai, agar de dene se **system unsafe** ho jaaye.

---

### ✏️ Solved Example 5: Ek hi resource type (10 units)

**Q.** Total **10 units**. P1: Max 9, Allocated 3. P2: Max 4, Allocated 2. P3: Max 7, Allocated 2. Available = 10 − 7 = **3**.

| Process | Max | Alloc | Need |
|---|---|---|---|
| P1 | 9 | 3 | 6 |
| P2 | 4 | 2 | 2 |
| P3 | 7 | 2 | 5 |

**(a) Safe hai?** Work = 3:
- **P2:** need 2 ≤ 3 ✅ ⇒ Work = 3 + 2 = **5**
- **P3:** need 5 ≤ 5 ✅ ⇒ Work = 5 + 2 = **7**
- **P1:** need 6 ≤ 7 ✅ ⇒ Work = 7 + 3 = **10**
**Safe sequence <P2, P3, P1> ⇒ SAFE ✅**

**(b) P3 ne 1 aur unit maanga. Grant?**
Request 1 ≤ Need 5 ✅, ≤ Available 3 ✅. Pretend: Available = 2, P3 Alloc = 3, Need = 4. **Safety (Work = 2):** P1 (6 > 2 ❌), **P2 (2 ≤ 2 ✅)** ⇒ Work = 2 + 2 = 4. **P3 (4 ≤ 4 ✅)** ⇒ Work = 4 + 3 = 7. **P1 (6 ≤ 7 ✅)**. **SAFE ⇒ GRANT ✅**

**(c) Uski jagah P1 ne 1 aur unit maanga. Grant?**
Request 1 ≤ Need 6 ✅, ≤ Available 3 ✅. Pretend: Available = 2, P1 Alloc = 4, Need = 5. **Safety (Work = 2):** P1 (5 > 2 ❌), **P2 (2 ≤ 2 ✅)** ⇒ Work = 4. **P3 (5 > 4 ❌)**, **P1 (5 > 4 ❌).** Atak gaye ⇒ **UNSAFE ⇒ DENY ❌.**

### ✏️ Solved Example 6: Minimum Available kitna chahiye safe rehne ke liye?

**Q.** Ek resource type. P0: Max 5, Alloc 2. P1: Max 6, Alloc 3. P2: Max 4, Alloc 1. **Minimum Available** kitna ho ki state safe ho?

Need: P0 = 3, P1 = 3, P2 = 3.
- **Available = 2:** kisi ki Need (3) ≤ 2 nahi ⇒ koi shuru hi nahi ho sakta ⇒ **UNSAFE**.
- **Available = 3:** P0 (3 ≤ 3 ✅) ⇒ Work = 3 + 2 = 5. P1 (3 ≤ 5 ✅) ⇒ Work = 8. P2 ✅. **SAFE** ✅

**Minimum Available = 3** *(code se 0 se 5 tak sab values check ki: 0, 1, 2 unsafe, 3 se safe).* Shortcut: **kam se kam ek process ki Need poori honi chahiye**, yaani Available ≥ min(Need) (aur phir chain aage chalni chahiye).

---

### Banker's Algorithm ki limitations (⭐ interview)

| Limitation | Kyun |
|---|---|
| Har process ka **Max advance mein pata** hona chahiye | Real programs ko pehle se pata nahi hota |
| **Processes ki sankhya fixed** honi chahiye | Naye processes aate-jaate rehte hain |
| **Resources ki sankhya fixed** honi chahiye | Devices fail ya add ho sakte hain |
| Processes ko resources **finite time mein return** karne chahiye | Koi hold karke baith jaye to analysis galat |
| **Overhead:** har request par **O(m × n²)** | Slow |
| Under-utilization (safe rakhne ke liye requests rok di jaati hain) | Efficiency ghat-ti hai |

⇒ Isliye **real OS (Linux/Windows) Banker's use nahi karte**, ye mostly **theory aur chhote controlled systems** ke liye hai.

## ❌ Common mistakes & confusions (6.9)

- **Need = Max + Allocation** ❌. **Need = Max − Allocation.**
- **Safe sequence ko actual execution order samajhna** ❌. Wo sirf **proof** hai ki ek valid order **exist** karta hai.
- **Request ≤ Available hai to grant** ❌. **Safety check ke baad hi.**
- **Safety algorithm mein `Work + Need`** ❌. **Work + Allocation.**
- Request ki **pehli check Need se hoti hai** (Request ≤ Need), phir Available se.
- Banker's **deadlock avoid** karta hai, **detect nahi.**

---

# 6.10 Deadlock Detection (multiple instances)

## 1️⃣ Ye kya hai?

Agar **avoidance/prevention nahi** hai (jaise Linux), to OS deadlock hone deta hai aur kabhi-kabhi **detect** karta hai. **Multi-instance** resources ke liye **Banker's jaisa algorithm**.

## 2️⃣ Safety algorithm se fark

| | **Safety algorithm (avoidance)** | **Detection algorithm** |
|---|---|---|
| Kya use karta hai | **Need** (= Max − Allocation, **future ka worst-case**) | **Request** (abhi ki **actual pending request**) |
| Soch | **Pessimistic**: process apna poora max maangega | **Optimistic**: process jo abhi maang raha hai bas wahi chahiye, mil jaaye to khatam |
| Max pata hona chahiye? | ✅ Haan | ❌ Nahi |
| Result | State safe/unsafe | Kaun se processes **deadlocked** hain |

## 3️⃣ Data structures

- **Available[m]**, **Allocation[n][m]** (same)
- **Request[n][m]:** Request[i][j] = k ⇒ Pi ko abhi Rj ke **k aur** instances chahiye.

## 4️⃣ Algorithm

1. **Work = Available.** Har i ke liye: **Finish[i] = (Allocation[i] == 0) ? true : false.** (Jiske paas kuch nahi, wo kisi ko block nahi kar raha.)
2. Aisa i dhoondho jisme **Finish[i] == false** aur **Request[i] ≤ Work**. Nahi mila to step 4.
3. **Work = Work + Allocation[i]**, **Finish[i] = true**. Step 2.
4. **Jinka Finish[i] == false hai wo deadlocked hain.**

**Optimistic assumption:** agar Request[i] ≤ Work, to maan lo Pi abhi khatam ho jaayega aur sab lauta dega. Agar baad mein wo aur maangta hai, to **agle detection run** mein pakda jaayega.

### ✏️ Solved Example 7 (classic Galvin)

**5 processes**, resources **A (7), B (2), C (6)**.

| Process | Allocation (A B C) | Request (A B C) |
|---|---|---|
| P0 | 0 1 0 | 0 0 0 |
| P1 | 2 0 0 | 2 0 2 |
| P2 | 3 0 3 | 0 0 0 |
| P3 | 2 1 1 | 1 0 0 |
| P4 | 0 0 2 | 0 0 2 |

**Available = (0, 0, 0).** (Check: Allocation sum A = 7, B = 2, C = 6 ✅ = total.)

**Case 1: Detection (Work = (0,0,0))**

| Round | Chuna gaya | Request ≤ Work | Work (naya) = Work + Allocation |
|---|---|---|---|
| 1 | **P0** | (0,0,0) ≤ (0,0,0) ✅ | (0,0,0) + (0,1,0) = **(0,1,0)** |
| 2 | **P2** (P1 (2,0,2) ❌) | (0,0,0) ✅ | (0,1,0) + (3,0,3) = **(3,1,3)** |
| 3 | **P1** | (2,0,2) ≤ (3,1,3) ✅ | (3,1,3) + (2,0,0) = **(5,1,3)** |
| 4 | **P3** | (1,0,0) ≤ (5,1,3) ✅ | (5,1,3) + (2,1,1) = **(7,2,4)** |
| 5 | **P4** | (0,0,2) ≤ (7,2,4) ✅ | (7,2,4) + (0,0,2) = **(7,2,6)** |

Saare Finish ⇒ **Deadlock NAHI** ✅ (sequence <P0, P2, P1, P3, P4>; <P0, P2, P3, P1, P4> bhi valid).

**Case 2: P2 ab C ka ek aur instance maangta hai: Request₂ = (0, 0, 1)**

Work = (0,0,0):
- **P0:** (0,0,0) ≤ (0,0,0) ✅ ⇒ Work = (0,1,0).
- **P1:** (2,0,2) ≤ (0,1,0)? ❌
- **P2:** (0,0,1) ≤ (0,1,0)? C: 1 > 0 ❌
- **P3:** (1,0,0) ≤ (0,1,0)? ❌
- **P4:** (0,0,2) ≤ (0,1,0)? ❌

Koi aage nahi badh sakta ⇒ **P1, P2, P3, P4 DEADLOCKED** ☠️ (P0 khatam ho sakta hai par uske paas bahut kam resource hai jo kisi ke kaam ka nahi.)

*(Dono cases code se verify kiye.)*

### Detection kab chalayein? (recap)
Har request par (costly, par jaldi pakad), ya har kuch minute, ya **CPU utilization 40% se neeche** gir jaane par. Recovery: process termination ya resource preemption (Part A, 6.7).

## ❌ Common mistakes & confusions (6.10)

- **Detection mein Need use karna** ❌. **Request** use hota hai.
- **Finish[i] = true un processes ko** jinke paas **Allocation = 0** hai (wo deadlock mein nahi ho sakte).
- Detection algorithm **deadlock prevent nahi karta**, sirf pakadta hai.

---

# 6.11 Deadlock vs Starvation vs Livelock

## 1️⃣ Teeno kya hain?

| | **Deadlock** ☠️ | **Livelock** 🔄 | **Starvation** 🥱 |
|---|---|---|---|
| **Kya hai** | Processes ka set **ek-doosre ka wait karta atka** rehta hai | Processes **lagataar active** hain, ek-doosre ke response mein **state badalte** rehte hain, par **kaam aage nahi badhta** | Ek process ko **lambe samay tak resource/CPU nahi milta**, jabki **baaki aage badh rahe hain** |
| **Process ki state** | **Blocked** (waiting) | **Running** (CPU use ho raha hai) | Ready/waiting (ya to nahi chalta) |
| **Progress** | Set ka **koi nahi** badhta | Set ka **koi nahi** badhta | **Sirf victim** nahi badhta |
| **CPU use** | **~0%** | **Zyada** (busy) | Normal |
| **Kaun affect** | Processes ka group | Processes ka group | Ek ya kuch processes |
| **Wajah** | Circular wait + 3 aur Coffman conditions | Processes ek-doosre ko **react** karte hain (retry/hat jaana) | **Unfair policy:** priority, SJF, readers preference |
| **Khud theek ho sakta?** | **Kabhi nahi** | Kabhi-kabhi (randomness se) | Kabhi (agar competition khatam ho) |
| **Fix** | Prevention/avoidance/detection+recovery | **Random backoff**, retry limit, ordering | **Aging**, fair queue (FIFO) |

## 2️⃣ Analogy 🚶

- **Deadlock:** do log ek dar-waaze par **dono ek-doosre ke peeche** ruk gaye, koi nahi hilta (khade hain).
- **Livelock:** do log **sankri gali** mein aamne-saamne. Ek **baayein hata**, doosra bhi **baayein hata**. Phir ek daayein, doosra bhi daayein. **Dono lagataar hil rahe hain**, par **koi aage nahi badh paa raha** 😅.
- **Starvation:** bank mein ek **aam customer** ki line mein baar-baar **VIP aate rehte hain** aur uska number kabhi nahi aata. Bank chal raha hai, par **us ek ka kaam nahi hota**.

**Real examples:**
- **Livelock:** do threads `trylock` se doosra lock lete hain, na milne par apna lock chhodte hain aur turant dobara try karte hain, dono hamesha ek jaisi timing par. **Network collision:** do computers ek saath data bhejte hain, collision, phir dono ek saath retry (**isliye Ethernet random exponential backoff use karta hai**).
- **Starvation:** priority scheduling (low priority process), SJF (lambe job), readers-writers (readers preference mein writer).

## 3️⃣ Code: Livelock demo (C)

```c
/* livelock.c -- Livelock demo: do threads "pehle aap" karte rehte hain, kaam kisi ka nahi hota
   Compile: gcc livelock.c -o livelock -pthread
   Run    : ./livelock lockstep    (livelock: dono hamesha ek saath try karte aur peeche hatte hain)
            ./livelock backoff     (fix: random wait -> lockstep toot jaata hai)                  */
#include <stdio.h>
#include <stdlib.h>
#include <string.h>
#include <pthread.h>
#include <unistd.h>

#define MAX_ROUNDS 100000
#define FORCED 3         /* backoff mode mein pehle 3 rounds mein collision zabardasti karwate hain */

pthread_mutex_t m[2] = { PTHREAD_MUTEX_INITIALIZER, PTHREAD_MUTEX_INITIALIZER };
pthread_barrier_t bar;
int backoff = 0;
long rounds[2];          /* har thread ne kitni baar try kiya */
int  done[2];            /* 1 = kaam mil gaya (dono locks mile) */

void *worker(void *arg) {
    int me = *(int *)arg, other = 1 - me;
    unsigned seed = me + 1;
    for (int r = 1; r <= MAX_ROUNDS; r++) {
        int sync = !backoff || r <= FORCED;                 /* demo: lockstep (barrier) kab tak */
        rounds[me] = r;
        pthread_mutex_lock(&m[me]);                         /* 1. apna lock lo */
        if (sync) pthread_barrier_wait(&bar);               /*    (demo: dono ek saath apna lock le chuke) */
        int got = pthread_mutex_trylock(&m[other]);         /* 2. doosra lock try karo ("pehle aap" check) */
        if (sync) pthread_barrier_wait(&bar);               /*    (demo: dono ne try kar liya) */
        if (got == 0) {                                     /* dono locks mil gaye: KAAM HUA */
            done[me] = 1;
            pthread_mutex_unlock(&m[other]); pthread_mutex_unlock(&m[me]);
            return NULL;
        }
        pthread_mutex_unlock(&m[me]);                       /* 3. "aap pehle jaiye": apna bhi chhod diya */
        if (sync) pthread_barrier_wait(&bar);               /*    (demo: dono ne chhod diya, ab phir wahi) */
        if (backoff) usleep(rand_r(&seed) % 2000);          /* FIX: random wait, dono alag-alag time par try karenge */
    }
    return NULL;                                            /* MAX_ROUNDS tak koi progress nahi */
}

int main(int argc, char **argv) {
    if (argc > 1 && strcmp(argv[1], "backoff") == 0) backoff = 1;
    pthread_barrier_init(&bar, NULL, 2);
    pthread_t t[2]; int id[2] = {0, 1};
    for (int i = 0; i < 2; i++) pthread_create(&t[i], NULL, worker, &id[i]);
    for (int i = 0; i < 2; i++) pthread_join(t[i], NULL);

    printf("Mode: %s\n", backoff ? "backoff (random wait)" : "lockstep (barrier se dono ek saath)");
    printf("Thread 0: %ld rounds try kiye, kaam hua = %d\n", rounds[0], done[0]);
    printf("Thread 1: %ld rounds try kiye, kaam hua = %d\n", rounds[1], done[1]);
    return 0;
}
```

**Output (test kiya hua):**

```
$ ./livelock lockstep
Mode: lockstep (barrier se dono ek saath)
Thread 0: 100000 rounds try kiye, kaam hua = 0
Thread 1: 100000 rounds try kiye, kaam hua = 0

$ ./livelock backoff          (5 baar chalaya, har baar same)
Mode: backoff (random wait)
Thread 0: 4 rounds try kiye, kaam hua = 1
Thread 1: 4 rounds try kiye, kaam hua = 1
```

**Samajh:**
- **`lockstep` (LIVELOCK):** dono threads ne **1,00,000 baar** try kiya, **har baar** apna lock liya, doosra try kiya (fail, kyunki doosre ke paas hai), aur **apna bhi chhod diya**. **Chal rahe hain, par kaam 0.** (Ye **deadlock nahi** hai: koi blocked nahi, dono lagataar chal rahe hain.)
- **`backoff` (FIX):** pehle 3 rounds mein humne zabardasti collision karwaya, uske baad **random wait** lagaya. Dono **alag-alag time** par try karte hain, to **round 4 mein dono ka kaam ho gaya.**

> 📝 **Honest note:** Ye demo **barriers** se lockstep **banata** hai taaki livelock **pakka** dikhe (real code mein ye timing se hota hai aur pakadna mushkil hai). Backoff mode ka "4 rounds" mere **1-core** test machine ka natija hai, multi-core par round zyada ho sakte hain, par random wait se **kuch hi rounds mein** kaam hota hai.

## 4️⃣ Teeno ka relation (⭐ interview)

- **Starvation** akele process ki problem hai, **deadlock/livelock** group ki.
- **Deadlock-free ≠ starvation-free** (Section 5.11).
- **Deadlock** mein process **blocked**, **livelock** mein **running**. CPU usage se alag pehchan sakte ho (deadlock ~0%, livelock high).
- **Trylock + release** hold-and-wait tod ke deadlock rokta hai, par **backoff ke bina livelock** ban sakta hai (Part A ka `trylock` fix isiliye random backoff use karta hai).

---

# 💻 Python Simulator: Banker's + Detection

```python
# banker.py -- Banker's Algorithm (safety + resource-request) aur multi-instance Deadlock Detection
# Run: python3 banker.py

def vec_le(a, b):  return all(x <= y for x, y in zip(a, b))
def vec_add(a, b): return [x + y for x, y in zip(a, b)]
def vec_sub(a, b): return [x - y for x, y in zip(a, b)]

def need_matrix(max_, alloc):
    return [vec_sub(m, a) for m, a in zip(max_, alloc)]

def is_safe(available, max_, alloc, verbose=False, names=None):
    """Safety algorithm. return (safe?, safe_sequence)"""
    n = len(alloc); names = names or [f"P{i}" for i in range(n)]
    need = need_matrix(max_, alloc)
    work = list(available); finish = [False] * n; seq = []
    while True:
        for i in range(n):                                   # i = 0.. se scan (hamesha pehla milne wala process)
            if not finish[i] and vec_le(need[i], work):
                if verbose: print(f"  {names[i]}: Need {need[i]} <= Work {work}  -> Work = {work} + Alloc {alloc[i]} = {vec_add(work, alloc[i])}")
                work = vec_add(work, alloc[i]); finish[i] = True; seq.append(names[i]); break
        else:
            break
    return all(finish), seq

def request_resources(i, request, available, max_, alloc):
    """Resource-request algorithm. return (decision, detail)"""
    need = need_matrix(max_, alloc)
    if not vec_le(request, need[i]):       return "ERROR", "request apne Need se zyada hai"
    if not vec_le(request, available):     return "WAIT", "resources abhi available nahi"
    new_avail = vec_sub(available, request)                  # pretend allocation
    new_alloc = [row[:] for row in alloc]; new_alloc[i] = vec_add(alloc[i], request)
    safe, seq = is_safe(new_avail, max_, new_alloc)
    return ("GRANT", seq) if safe else ("DENY (unsafe)", seq)

def detect_deadlock(available, alloc, request, names=None):
    """Multi-instance detection. Request = abhi ki pending requests. return deadlocked processes ki list"""
    n = len(alloc); names = names or [f"P{i}" for i in range(n)]
    work = list(available)
    finish = [all(x == 0 for x in alloc[i]) for i in range(n)]   # jiske paas kuch nahi wo deadlock mein nahi
    order = []
    while True:
        for i in range(n):
            if not finish[i] and vec_le(request[i], work):
                work = vec_add(work, alloc[i]); finish[i] = True; order.append(names[i]); break
        else:
            break
    return [names[i] for i in range(n) if not finish[i]], order

if __name__ == "__main__":
    # --- Galvin snapshot: 5 processes, A=10, B=5, C=7 ---
    alloc = [[0,1,0],[2,0,0],[3,0,2],[2,1,1],[0,0,2]]
    max_  = [[7,5,3],[3,2,2],[9,0,2],[2,2,2],[4,3,3]]
    avail = [3,3,2]
    print("Need:", need_matrix(max_, alloc))
    print("Safety check (trace):")
    print(is_safe(avail, max_, alloc, verbose=True))
    print("Request P1 (1,0,2):", request_resources(1, [1,0,2], avail, max_, alloc))
    a2 = vec_sub(avail, [1,0,2]); al2 = [r[:] for r in alloc]; al2[1] = vec_add(al2[1], [1,0,2])
    print("Request P4 (3,3,0):", request_resources(4, [3,3,0], a2, max_, al2))
    print("Request P0 (0,2,0):", request_resources(0, [0,2,0], a2, max_, al2))

    # --- Detection (Galvin): A=7, B=2, C=6 ---
    al = [[0,1,0],[2,0,0],[3,0,3],[2,1,1],[0,0,2]]
    rq = [[0,0,0],[2,0,2],[0,0,0],[1,0,0],[0,0,2]]
    print("\nDetection case 1:", detect_deadlock([0,0,0], al, rq))
    rq2 = [r[:] for r in rq]; rq2[2] = [0,0,1]
    print("Detection case 2 (P2 requests extra C):", detect_deadlock([0,0,0], al, rq2))
```

**Output (test kiya hua):**

```
Need: [[7, 4, 3], [1, 2, 2], [6, 0, 0], [0, 1, 1], [4, 3, 1]]
Safety check (trace):
  P1: Need [1, 2, 2] <= Work [3, 3, 2]  -> Work = [3, 3, 2] + Alloc [2, 0, 0] = [5, 3, 2]
  P3: Need [0, 1, 1] <= Work [5, 3, 2]  -> Work = [5, 3, 2] + Alloc [2, 1, 1] = [7, 4, 3]
  P0: Need [7, 4, 3] <= Work [7, 4, 3]  -> Work = [7, 4, 3] + Alloc [0, 1, 0] = [7, 5, 3]
  P2: Need [6, 0, 0] <= Work [7, 5, 3]  -> Work = [7, 5, 3] + Alloc [3, 0, 2] = [10, 5, 5]
  P4: Need [4, 3, 1] <= Work [10, 5, 5]  -> Work = [10, 5, 5] + Alloc [0, 0, 2] = [10, 5, 7]
(True, ['P1', 'P3', 'P0', 'P2', 'P4'])
Request P1 (1,0,2): ('GRANT', ['P1', 'P3', 'P0', 'P2', 'P4'])
Request P4 (3,3,0): ('WAIT', 'resources abhi available nahi')
Request P0 (0,2,0): ('DENY (unsafe)', [])

Detection case 1: ([], ['P0', 'P2', 'P1', 'P3', 'P4'])
Detection case 2 (P2 requests extra C): (['P1', 'P2', 'P3', 'P4'], ['P0'])
```

Ye bilkul hamare haath se nikale **Solved Examples 1, 2, 3, 4, 7** se match karta hai ✅. Apna data daalke try karo, aur practice problems ke answers bhi isi se verify kar sakte ho.

---

# 📝 Practice Set (answers ke saath)

### Dataset X (Banker's)

**4 processes** P0–P3, **3 resource types** A, B, C. **Total: A = 6, B = 8, C = 6.**

| Process | Allocation (A B C) | Max (A B C) |
|---|---|---|
| P0 | 1 2 1 | 2 3 1 |
| P1 | 0 2 1 | 1 6 4 |
| P2 | 1 1 2 | 2 5 6 |
| P3 | 0 2 0 | 3 4 1 |

**Available = (4, 1, 2).** *(Check: Allocation sum = (2, 7, 4); total (6, 8, 6) − sum = (4, 1, 2) ✅)*

1. **Need matrix** nikalo. State **safe** hai? Ek safe sequence do.
2. **P0** ne **(0, 1, 0)** maanga. Grant?
3. **P1** ne **(0, 1, 0)** maanga. Grant?
4. **P3** ne **(4, 0, 0)** maanga. Kya hoga?
5. **P3** ne **(3, 0, 0)** maanga. Grant?

### Dataset Y (Detection)

**5 processes**, **Available = (1, 1, 1)**.

| Process | Allocation (A B C) | Request (A B C) |
|---|---|---|
| P0 | 2 2 0 | 0 1 1 |
| P1 | 2 0 0 | 0 1 0 |
| P2 | 1 1 2 | 0 0 2 |
| P3 | 1 0 0 | 1 1 2 |
| P4 | 2 0 0 | 0 1 1 |

6. **Deadlock** hai? Agar haan, to kaun se processes deadlocked?

### Single resource

7. Ek resource type. P0: Max 4, Alloc 1. P1: Max 5, Alloc 2. P2: Max 6, Alloc 4. **Minimum Available** kitna ho ki state safe ho?

### Concept

8. Banker's algorithm real OS mein kyun use nahi hota? Do reasons.

---

### ✅ Answers

**1. Need = Max − Allocation:**

| Process | Need |
|---|---|
| P0 | (2−1, 3−2, 1−1) = **(1, 1, 0)** |
| P1 | (1−0, 6−2, 4−1) = **(1, 4, 3)** |
| P2 | (2−1, 5−1, 6−2) = **(1, 4, 4)** |
| P3 | (3−0, 4−2, 1−0) = **(3, 2, 1)** |

**Safety (Work = (4,1,2)):**
- **P0:** (1,1,0) ≤ (4,1,2) ✅ ⇒ Work = (4,1,2) + (1,2,1) = **(5,3,3)**
- P1 (1,4,3)? B: 4 > 3 ❌. P2 (1,4,4)? ❌. **P3:** (3,2,1) ≤ (5,3,3) ✅ ⇒ Work = (5,3,3) + (0,2,0) = **(5,5,3)**
- **P1:** (1,4,3) ≤ (5,5,3) ✅ ⇒ Work = (5,5,3) + (0,2,1) = **(5,7,4)**
- **P2:** (1,4,4) ≤ (5,7,4) ✅ ⇒ Work = (5,7,4) + (1,1,2) = **(6,8,6)** = total ✅

**SAFE. Safe sequence: <P0, P3, P1, P2>.**

**2. P0 requests (0,1,0):** ≤ Need (1,1,0) ✅, ≤ Available (4,1,2) ✅. Pretend: Available = (4,0,2); P0 Alloc = (1,3,1); Need = (1,0,0). Safety (Work = (4,0,2)): **P0** (1,0,0) ≤ ✅ ⇒ Work = (5,3,3). P3 (3,2,1) ✅ ⇒ (5,5,3). P1 ✅ ⇒ (5,7,4). P2 ✅. **SAFE ⇒ GRANT ✅** (sequence <P0, P3, P1, P2>).

**3. P1 requests (0,1,0):** ≤ Need (1,4,3) ✅, ≤ Available (4,1,2) ✅. Pretend: Available = **(4,0,2)**; P1 Alloc = (0,3,1); Need P1 = (1,3,3). Safety (Work = (4,0,2)): P0 (1,1,0)? B: 1 > 0 ❌. P1 (1,3,3)? ❌. P2 (1,4,4)? ❌. P3 (3,2,1)? B: 2 > 0 ❌. **Koi nahi ⇒ UNSAFE ⇒ DENY ❌.** (Resources available the, phir bhi mana.)

**4. P3 requests (4,0,0):** Need P3 = (3,2,1). **(4,0,0) ≤ (3,2,1)? 4 > 3 ❌ ⇒ ERROR**, process ne apni max claim se zyada maanga.

**5. P3 requests (3,0,0):** ≤ Need (3,2,1) ✅, ≤ Available (4,1,2) ✅. Pretend: Available = (1,1,2); P3 Alloc = (3,2,0); Need P3 = (0,2,1). Safety (Work = (1,1,2)): **P0** (1,1,0) ≤ ✅ ⇒ Work = (1,1,2) + (1,2,1) = (2,3,3). P1 (1,4,3)? ❌. P2 ❌. **P3** (0,2,1) ≤ (2,3,3) ✅ ⇒ Work = (2,3,3) + (3,2,0) = (5,5,3). **P1** (1,4,3) ✅ ⇒ (5,7,4). **P2** (1,4,4) ✅. **SAFE ⇒ GRANT ✅.**

**6. Detection (Dataset Y):** Work = (1,1,1).
- **P0:** Request (0,1,1) ≤ (1,1,1) ✅ ⇒ Work = (1,1,1) + (2,2,0) = **(3,3,1)**
- **P1:** (0,1,0) ≤ (3,3,1) ✅ ⇒ Work = (3,3,1) + (2,0,0) = **(5,3,1)**
- **P2:** (0,0,2) ≤ (5,3,1)? C: 2 > 1 ❌. **P3:** (1,1,2)? C: 2 > 1 ❌.
- **P4:** (0,1,1) ≤ (5,3,1) ✅ ⇒ Work = (5,3,1) + (2,0,0) = **(7,3,1)**
- Ab P2 (0,0,2) aur P3 (1,1,2): dono ko C ke **2** instances chahiye, Work mein C = 1.

**Deadlocked: P2 aur P3** ☠️ (dono C ke liye atke hain, aur C ka sirf 1 instance free hai).

**7. Minimum Available (single resource):** Need: P0 = 3, P1 = 3, P2 = 2.
- Available = 1: kisi ki Need (≥ 2) ≤ 1 nahi ⇒ unsafe.
- **Available = 2:** P2 (need 2 ≤ 2 ✅) ⇒ Work = 2 + 4 = 6. P0 (3 ≤ 6 ✅) ⇒ 7. P1 ✅. **SAFE.**
**Minimum Available = 2.**

**8. Banker's real OS mein kyun nahi?** (i) **Max demand advance mein pata** nahi hota. (ii) **Processes aur resources ki sankhya fixed nahi** hoti. (iii) Har request par **O(m × n²)** overhead. (iv) Utilization kam. (Koi bhi do.)

---

# 🎤 Interview Corner (Part B)

🔥 = very frequently asked   ⭐ = sometimes asked

**Q1 🔥 Banker's Algorithm kya hai aur kyun use hota hai?**
> "Banker's algorithm ek deadlock avoidance algorithm hai multiple-instance resources ke liye. Har request par OS dekhta hai ki request dene ke baad system safe state mein rahega ya nahi, aur sirf tab grant karta hai. Safe state ka matlab hai ki kam se kam ek safe sequence maujood hai jisme sab processes ka kaam poora ho sakta hai."

**Q2 🔥 Banker's algorithm ke data structures batao.**
> "Available vector jo free instances batata hai. Max matrix, har process ki maximum demand. Allocation matrix, abhi kya pakda hua hai. Aur Need matrix, jo Max minus Allocation hota hai."

**Q3 🔥 Safety algorithm ke steps?**
> "Work ko Available se aur Finish ko false se initialize karte hain. Phir aisa process dhoondhte hain jiska Finish false ho aur Need Work se chhota ya barabar ho. Mil jaye to Work mein uska Allocation jod dete hain aur Finish true kar dete hain. Jab tak aisa process milta rahe tab tak repeat. Agar sab Finish true ho gaye to state safe hai, warna unsafe."

**Q4 🔥 Resource-request algorithm explain karo.**
> "Pehle dekhte hain Request Need se chhoti hai ya nahi, warna error. Phir dekhte hain Request Available se chhoti hai ya nahi, warna process wait karta hai. Phir pretend karte hain ki resources de diye, Available, Allocation aur Need update karte hain, aur safety algorithm chalate hain. Safe ho to grant, warna purani state wapas aur process wait."

**Q5 🔥 Request Available se kam ho phir bhi deny kyun ho sakti hai?**
> "Kyunki grant karne ke baad system unsafe state mein chala jaata, jisme koi bhi process apni zaroorat poori nahi kar paata. Banker's algorithm sirf availability nahi, safe state dekhta hai."

**Q6 🔥 Banker's algorithm ki limitations?**
> "Har process ki maximum demand advance mein pata honi chahiye, processes aur resources ki sankhya fixed honi chahiye, har request par m times n squared ka overhead hai, aur resource utilization kam ho jaata hai. Isliye real operating systems ise use nahi karte."

**Q7 🔥 Deadlock, starvation aur livelock mein fark?**
> "Deadlock mein processes ek-doosre ka wait karte hue blocked rehte hain, koi progress nahi aur CPU use nahi hota. Livelock mein processes active rehte hain aur state badalte hain par koi progress nahi, jaise dono baar-baar ek-doosre ke liye hat jaate hain. Starvation mein sirf ek process ko resource nahi milta jabki baaki aage badhte hain, jaise priority scheduling mein low priority process."

**Q8 ⭐ Detection algorithm aur safety algorithm mein fark?**
> "Safety algorithm Need use karta hai, yaani worst-case future demand, aur avoidance ke liye hai. Detection algorithm abhi ki pending Request use karta hai, optimistic hai aur batata hai ki kaun se processes deadlocked hain."

**Q9 ⭐ Safe state mein deadlock ho sakta hai kya?**
> "Nahi, agar processes apni declared maximum se zyada nahi maangte aur resources finite time mein lauta dete hain, to safe state mein deadlock nahi hota. Unsafe state mein deadlock ho sakta hai, pakka nahi."

**Q10 ⭐ Livelock kaise theek karte hain?**
> "Random backoff se, jisme har process retry se pehle random time wait karta hai taaki unki timing alag ho jaye. Retry ki limit, ya lock ordering se bhi. Ethernet mein collision ke baad exponential backoff isi liye use hota hai."

**Q11 ⭐ Deadlock detect karne ke baad kya karte hain?**
> "Recovery: ya to deadlocked processes ko abort karte hain, saare ya ek-ek karke, ya resource preemption karte hain jisme victim chunke uske resources chheen lete hain aur rollback karte hain. Dhyan rakhte hain ki wahi process baar-baar victim na bane."

**Q12 ⭐ Banker's algorithm ka time complexity?**
> "Safety algorithm ka O of m times n squared, jahan m resource types aur n processes hain."

### 🪤 Cross-question traps

**Trap 1:** *"Banker's algorithm deadlock detect karta hai na?"*
→ **Nahi, avoid karta hai.** Detection ke liye alag algorithm hai jo Request matrix use karta hai.

**Trap 2:** *"Safe sequence wahi order hai jisme processes actually chalenge?"*
→ **Nahi.** Wo sirf proof hai ki ek valid order **exist** karta hai. Actual execution kisi bhi order mein ho sakta hai, jab tak state safe rahe.

**Trap 3:** *"Need = Max + Allocation hota hai?"*
→ **Nahi.** **Need = Max − Allocation.**

**Trap 4:** *"Detection algorithm mein Max matrix chahiye?"*
→ **Nahi.** Detection mein **Request** (current pending) use hota hai, Max ki zaroorat nahi.

**Trap 5:** *"Livelock aur deadlock same hain, dono mein koi progress nahi?"*
→ **Alag.** Deadlock mein processes **blocked** (CPU ~0%), livelock mein **running** (busy, CPU zyada) par kaam nahi hota.

---

# 📝 MCQ Practice (Part B)

**Q1.** Banker's algorithm kis liye use hota hai?
(A) Deadlock prevention  (B) Deadlock avoidance  (C) Deadlock detection  (D) Deadlock recovery
**Ans: (B)**

**Q2.** Banker's algorithm mein Need matrix kaise nikalte hain?
(A) Max + Allocation  (B) Max − Allocation  (C) Allocation − Max  (D) Available − Max
**Ans: (B)**

**Q3.** Safety algorithm mein process Pi ko chunne ki shart?
(A) Finish[i] == true aur Need[i] > Work  (B) Finish[i] == false aur Need[i] ≤ Work  (C) Finish[i] == false aur Allocation[i] ≤ Work  (D) Finish[i] == true aur Need[i] ≤ Work
**Ans: (B)**

**Q4.** Safety algorithm mein Pi ko chunne ke baad Work mein kya jodte hain?
(A) Need[i]  (B) Max[i]  (C) Allocation[i]  (D) Request[i]
**Ans: (C)**

**Q5.** Resource-request algorithm mein agar Request > Need ho to?
(A) Process wait karta hai  (B) Error (max claim exceed)  (C) Request grant  (D) Process terminate hota hai bina warning ke
**Ans: (B)**

**Q6.** Request ≤ Need par Request > Available ho to?
(A) Error  (B) Process wait karta hai  (C) Grant  (D) Deadlock hai
**Ans: (B)**

**Q7.** Pretend allocation ke baad state unsafe nikli. Kya karte hain?
(A) Phir bhi grant  (B) State purani wapas, process wait karta hai  (C) Process kill  (D) Resources zabardasti chheenna
**Ans: (B)**

**Q8.** Galvin snapshot (Allocation P0 = 0 1 0, Max P0 = 7 5 3) mein P0 ki Need?
(A) 7 4 3  (B) 7 6 3  (C) 0 1 0  (D) 7 5 3
**Ans: (A)**: (7−0, 5−1, 3−0).

**Q9.** Deadlock detection (multiple instances) algorithm kis matrix ka use karta hai jo safety algorithm mein nahi hota?
(A) Need  (B) Max  (C) Request  (D) Available
**Ans: (C)**

**Q10.** Ek resource type. Total 10. P1: Max 9, Alloc 3. P2: Max 4, Alloc 2. P3: Max 7, Alloc 2. Available 3. State?
(A) Unsafe  (B) Safe, sequence <P2, P3, P1>  (C) Deadlocked  (D) Data kam hai
**Ans: (B)**: Need 6, 2, 5. P2 (2 ≤ 3) ⇒ Work 5. P3 (5 ≤ 5) ⇒ 7. P1 (6 ≤ 7) ✅.

**Q11.** Livelock ke baare mein sahi kaun sa hai?
(A) Processes blocked rehte hain  (B) Processes active hain par progress nahi  (C) Ek hi process ko resource nahi milta  (D) CPU usage 0% hota hai
**Ans: (B)**

**Q12.** Starvation ka standard solution?
(A) Aging  (B) Deadlock prevention  (C) Banker's algorithm  (D) Livelock backoff
**Ans: (A)**

**Q13.** Banker's algorithm ki requirement **nahi** hai:
(A) Max demand advance mein pata ho  (B) Processes ki sankhya fixed ho  (C) Har resource ka sirf ek instance ho  (D) Processes resources finite time mein lauta dein
**Ans: (C)**: Banker's to multiple-instance resources ke liye hi hai.

**Q14.** Dataset X (practice): P1 ne (0,1,0) maanga. Kya hoga?
(A) Grant  (B) Deny (unsafe)  (C) Error  (D) Wait (resources nahi)
**Ans: (B)**: Available (4,1,2) mein B hai, par grant karne ke baad Available (4,0,2) mein koi process aage nahi badh sakta ⇒ unsafe.

---

# ⚡ Quick Revision Cheat-sheet (Part B)

- **Banker's = deadlock avoidance**, multi-instance. **Data:** `Available[m]`, `Max[n][m]`, `Allocation[n][m]`, **`Need = Max − Allocation`**. Complexity **O(m·n²)**.
- **Safety algorithm:** `Work = Available`, `Finish = false`. Pick `i` with **Finish false & Need[i] ≤ Work** → **`Work += Allocation[i]`**, Finish true. Sab true ⇒ **SAFE** (sequence).
- **Request algorithm:** (1) **Request ≤ Need** else ERROR, (2) **Request ≤ Available** else WAIT, (3) **pretend allocate** + safety ⇒ **safe: GRANT**, **unsafe: DENY** (state wapas, WAIT).
- **Resources available hone par bhi request deny ho sakti hai** (unsafe ho jaaye to).
- **Limitations:** Max advance mein, fixed processes/resources, overhead, under-utilization ⇒ real OS mein nahi.
- **Detection (multi-instance):** `Work = Available`, `Finish[i] = (Allocation[i] == 0)`, pick **Request[i] ≤ Work**, `Work += Allocation[i]`. **Finish false = deadlocked.** Uses **Request** (not Need), **optimistic**.
- **Numericals yaad:** Galvin snapshot safe <P1, P3, P0, P2, P4>. P1 (1,0,2) **grant**. P4 (3,3,0) **wait**. P0 (0,2,0) **deny**. Detection: normal **no deadlock**, P2 requests (0,0,1) ⇒ **P1, P2, P3, P4 deadlocked**.
- **Deadlock** (blocked, CPU ~0, group) vs **Livelock** (active, no progress, group, fix: random backoff) vs **Starvation** (ek process, baaki chal rahe, fix: aging).

---

## ✅ Section 6 (Deadlocks) complete!

**Aapne ye cover kiya:** deadlock, Coffman conditions, RAG, prevention, avoidance (safe/unsafe), Banker's algorithm (safety + request) ke solved numericals, detection (single aur multi-instance), recovery, ostrich, deadlock vs starvation vs livelock, aur code (C, Java, Python).

## ➡️ Next: Section 7: Inter-Process Communication (IPC)

**Shared memory vs message passing, pipes (unnamed/named FIFO), message queues, sockets, signals, aur small C examples (`pipe`, `fork`, `mkfifo`, `shmget`/`mmap`, message queues, signals) with output.**

Ready ho to **"next"** bolo. 🚀
