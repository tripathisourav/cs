# 📘 Operating Systems — Section 4: CPU Scheduling (Part B)

> **Part A (ho chuka):** Basics, formulas (TAT/WT/RT), FCFS, SJF, SRTF, convoy effect
>
> **Is part mein (Part B):**
> 4.6 Priority Scheduling, Starvation aur **Aging**, Priority Inversion
> 4.7 Round Robin (time quantum ka effect)
> 4.8 Multilevel Queue (MLQ)
> 4.9 Multilevel Feedback Queue (MLFQ)
> 4.10 Sab algorithms ka comparison, real OS scheduling, Python simulator, Linux commands
> 📝 Mixed practice set (answers ke saath)
>
> **Next section:** Section 5: Process Synchronization (Part A)

---

## 📑 Index

1. [4.6 Priority Scheduling](#46-priority-scheduling)
2. [4.7 Round Robin](#47-round-robin-rr)
3. [4.8 Multilevel Queue](#48-multilevel-queue-mlq-scheduling)
4. [4.9 Multilevel Feedback Queue](#49-multilevel-feedback-queue-mlfq)
5. [4.10 Comparison, Simulator, Linux commands](#410-sab-algorithms-ka-comparison)
6. [Mixed Practice Set](#-mixed-practice-set-answers-ke-saath)
7. [Interview Corner](#-interview-corner-part-b)
8. [MCQ Practice](#-mcq-practice-part-b)
9. [Quick Revision Cheat-sheet](#-quick-revision-cheat-sheet-part-b)

---

# 4.6 Priority Scheduling

## 1️⃣ Ye kya hai?

Har process ko ek **priority number** milta hai. CPU **sabse high priority** wale process ko diya jaata hai. Same priority ho to **FCFS** se tie-break.

> ⚠️ **Convention (bahut zaroori):** Aksar numericals mein **chhota number = high priority** (1 sabse high). Kuch books/questions ulta bhi dete hain. **Hamesha question ka statement padho.** Agar na bataya ho to "chhota number = high priority" maano aur apni assumption likh do.

**Do versions:**

| | **Non-preemptive** | **Preemptive** |
|---|---|---|
| Matlab | Process CPU le le to **burst khatam hone tak** chalta hai. Naya high-priority process **ready queue ke head** par jaata hai, par wait karta hai | Naya process aaye aur uski priority **running process se zyada** ho to running ko **turant preempt** kar diya jaata hai |

**Priority kaise tay hoti hai?**
- **Internal:** OS khud measure karke deta hai (time limits, memory requirement, open files ki sankhya, **I/O burst : CPU burst ratio**).
- **External:** OS ke bahar ke criteria (process ki importance, user ka department, funding).

> 💡 **SJF ek special case hai:** SJF = Priority scheduling jahan **priority = predicted next burst** (chhota burst = high priority).

## 2️⃣ Analogy: Hospital ki emergency (triage) 🚑

Heart attack ka patient **line todke pehle** dekha jaata hai, jabki zukaam wala wait karta hai. Agar naya serious patient aa jaye to doctor **chal rahe kam serious check-up ko beech mein rok** sakte hain (preemptive).

## 3️⃣ Kyun zaroori hai?

Sab processes barabar important nahi hote. System processes, real-time tasks aur interactive processes ko **pehle** chalna chahiye. Priority se OS "importance" ke hisaab se CPU baantta hai.

## 4️⃣ Kaise kaam karta hai?

1. Ready queue mein **sabse high priority** wala chuno.
2. Preemptive hai to: **naya process aate hi** (ya priority badalne par) running ki priority se compare karo.
3. **Tie** ho to FCFS.

| ✅ Fayde | ❌ Nuksaan |
|---|---|
| Important processes ko pehle CPU | **Starvation** (low priority ko CPU kabhi nahi mile) |
| Flexible (real-time systems ke liye zaroori) | **Priority inversion** problem |
| | Priority tay karna mushkil |

### 🔴 Starvation aur 🟢 Aging

**Starvation (indefinite blocking):** Low-priority process ready hai, par high-priority processes lagataar aate rahte hain, to use CPU kabhi nahi milta. *(Textbook anecdote: kehte hain 1973 mein MIT ka IBM 7094 band kiya gaya to 1967 ka submit kiya hua ek low-priority process mila jo kabhi chala hi nahi tha.)*

**Aging (solution):** Jo process **bahut der se wait** kar raha hai, uski **priority dheere-dheere badhate** jao. Aakhir mein wo itna high ho jaata hai ki CPU mil jaata hai.

**🔢 Aging numericals:**
- Priority range **127 (low) se 0 (high)**. Har **15 minute** mein waiting process ki priority 1 se badhao. Sabse low (127) wale ko 0 tak pahunchne mein: 127 × 15 = 1905 minutes = **31.75 ghante ≈ 32 ghante** ✅
- Process ki priority **60** hai (chhota = high). Har **5 minute** mein number 1 ghatao. 0 tak: 60 × 5 = 300 minutes = **5 ghante** ✅

### 🔄 Priority Inversion (⭐ sometimes asked)

Scenario: **Low (L)** priority process ne ek **lock** le rakha hai. **High (H)** ko wahi lock chahiye, to H **wait** karta hai. Ab ek **Medium (M)** process aata hai, jo L se high hai, to L ko preempt karke chalta hai. Natija: **H, M ke peeche wait kar raha hai**, jabki H ki priority M se zyada hai. Isko **priority inversion** kehte hain.

**Solution: Priority Inheritance.** L ko **temporarily H ki priority** de do jab tak wo lock chhod na de, taaki M use preempt na kar sake. *(Ye bug Mars Pathfinder (1997) mission mein bhi aaya tha.)*

### ✏️ Solved Example 1 (classic): Non-preemptive Priority, sab AT = 0

**Q.** (chhota number = high priority)

| Process | BT | Priority |
|---|---|---|
| P1 | 10 | 3 |
| P2 | 1 | 1 |
| P3 | 2 | 4 |
| P4 | 1 | 5 |
| P5 | 5 | 2 |

**Priority order (high se low):** P2 (1) → P5 (2) → P1 (3) → P3 (4) → P4 (5)

```
 |P2|   P5    |       P1        | P3 |P4|
 0  1         6                16   18  19
```

| Process | AT | BT | PR | CT | TAT = CT − AT | WT = TAT − BT | RT |
|---|---|---|---|---|---|---|---|
| P1 | 0 | 10 | 3 | 16 | 16 | 16 − 10 = **6** | 6 |
| P2 | 0 | 1 | 1 | 1 | 1 | 1 − 1 = **0** | 0 |
| P3 | 0 | 2 | 4 | 18 | 18 | 18 − 2 = **16** | 16 |
| P4 | 0 | 1 | 5 | 19 | 19 | 19 − 1 = **18** | 18 |
| P5 | 0 | 5 | 2 | 6 | 6 | 6 − 5 = **1** | 1 |

- **Avg WT** = (6 + 0 + 16 + 18 + 1) / 5 = 41 / 5 = **8.2**
- **Avg TAT** = (16 + 1 + 18 + 19 + 6) / 5 = 60 / 5 = **12**
- Check: ΣBT = 10 + 1 + 2 + 1 + 5 = 19 = total time ✅

### ✏️ Solved Example 2: Priority with arrival times (NP aur P dono)

**Q.** (chhota number = high priority)

| Process | AT | BT | Priority |
|---|---|---|---|
| P1 | 0 | 5 | 3 |
| P2 | 1 | 4 | 1 |
| P3 | 2 | 2 | 4 |
| P4 | 3 | 3 | 2 |

#### (a) Non-preemptive

| Time | Ready (priority) | Chuna |
|---|---|---|
| 0 | P1 | **P1**, 0 se 5 (poora) |
| 5 | P2 (1), P3 (4), P4 (2) | **P2** (priority 1), 5 se 9 |
| 9 | P3 (4), P4 (2) | **P4** (2), 9 se 12 |
| 12 | P3 (4) | **P3**, 12 se 14 |

```
 |    P1    |   P2   |   P4   |  P3  |
 0          5        9        12     14
```

| Process | AT | BT | CT | TAT | WT | RT |
|---|---|---|---|---|---|---|
| P1 | 0 | 5 | 5 | 5 | 0 | 0 |
| P2 | 1 | 4 | 9 | 8 | 4 | 4 |
| P3 | 2 | 2 | 14 | 12 | 10 | 10 |
| P4 | 3 | 3 | 12 | 9 | 6 | 6 |

**Avg TAT** = (5 + 8 + 12 + 9) / 4 = 34 / 4 = **8.5**, **Avg WT** = (0 + 4 + 10 + 6) / 4 = 20 / 4 = **5.0**, Avg RT = 5.0

#### (b) Preemptive

| Time | Event | Decision |
|---|---|---|
| 0 | P1 (pr 3) chalta hai | P1 |
| 1 | P2 (pr **1**) aaya, 1 < 3 (high) | **P1 preempt**, P2 chalta hai (remaining P1 = 4) |
| 2 | P3 (pr 4) aaya, P2 se low | P2 chalta rahe |
| 3 | P4 (pr 2) aaya, P2 (1) se low | P2 chalta rahe |
| 5 | P2 khatam. Ready: P1 (3), P3 (4), P4 (2) | **P4** (priority 2), 5 se 8 |
| 8 | P4 khatam. Ready: P1 (3), P3 (4) | **P1** (remaining 4), 8 se 12 |
| 12 | P1 khatam | **P3**, 12 se 14 |

```
 |P1|    P2    |    P4    |     P1      |  P3  |
 0  1          5          8             12     14
```

| Process | AT | BT | CT | TAT | WT | RT |
|---|---|---|---|---|---|---|
| P1 | 0 | 5 | 12 | 12 | 12 − 5 = **7** | 0 |
| P2 | 1 | 4 | 5 | 4 | 4 − 4 = **0** | 1 − 1 = **0** |
| P3 | 2 | 2 | 14 | 12 | 12 − 2 = **10** | 12 − 2 = **10** |
| P4 | 3 | 3 | 8 | 5 | 5 − 3 = **2** | 5 − 3 = **2** |

**Avg TAT** = (12 + 4 + 12 + 5) / 4 = 33 / 4 = **8.25**
**Avg WT** = (7 + 0 + 10 + 2) / 4 = 19 / 4 = **4.75**
**Avg RT** = (0 + 0 + 10 + 2) / 4 = **3.0**
Check: ΣBT = 5 + 4 + 2 + 3 = 14 = total time ✅

> 👉 Preemptive mein **P2 (high priority)** ka WT = 0 ho gaya (non-preemptive mein 4 tha). Par **P3 (lowest priority)** dono mein sabse zyada wait karta hai, ye starvation ka hint hai.

### Priority: Non-preemptive vs Preemptive

| | **Non-preemptive** | **Preemptive** |
|---|---|---|
| High-priority naya process | Wait karta hai (current burst khatam hone tak) | **Turant CPU** leta hai |
| Response time (high priority ke liye) | Kharab ho sakta hai | **Achha** |
| Context switches | Kam | Zyada |
| Starvation | Ho sakta hai | Ho sakta hai |

## ❌ Common mistakes & confusions (4.6)

- **Priority number ka matlab ulta samajhna** (1 = high ya low?). Question ki convention dekho.
- **Linux mein confusion:** `nice` value jitni **kam** (−20) utni **high priority**; `top` ka PR bhi chhota = high. (Details 4.10 mein.)
- **Starvation = Deadlock** ❌. Starvation mein system aage badh raha hota hai, bas ek process ko mauka nahi milta. Deadlock mein processes ek-doosre ka wait karte atke hote hain (Section 6).
- Priority scheduling mein **aging** na ho to starvation ka risk.
- Preemptive priority mein **equal** priority par preempt nahi karte (FCFS).

---

# 4.7 Round Robin (RR)

## 1️⃣ Ye kya hai?

**Round Robin** = **FCFS + preemption by time quantum**. Har process ko CPU **ek fixed time quantum (q)** ke liye milta hai. Agar wo q mein khatam nahi hua to **preempt** hokar **ready queue ke aakhir mein** chala jaata hai. Ready queue **circular FIFO** hoti hai. **Time-sharing systems** ke liye design kiya gaya hai.

## 2️⃣ Analogy: Gaming console 🎮

5 dost ek hi console par khel rahe hain. Rule: **har kisi ko 5 minute**, phir controller agle ko. Jo khatam nahi kar paya wo line ke peeche. Sabko jaldi-jaldi baari milti hai, koi bahut der baitha nahi rehta.

## 3️⃣ Kyun zaroori hai?

- **Fair:** sabko barabar CPU share.
- **Achha response time:** koi process ko lamba wait nahi (interactive systems).
- **Starvation nahi.**

## 4️⃣ Kaise kaam karta hai?

1. Ready queue FIFO. Head se process uthao.
2. Use **min(q, remaining time)** tak chalao.
3. Agar **khatam** to exit. Agar **nahi** to **queue ke tail** par daalo.
4. Repeat.

**Queue ordering convention** (agar question na bataye): agar **naya process** aur **preempt hua process** ek hi time par queue mein aayein, to **naya process pehle** queue mein jaata hai, preempt hua process uske peeche. (Aur aksar books yehi maanti hain.)

### Time Quantum ka asar (⭐⭐)

| q | Kya hota hai |
|---|---|
| **q bahut bada (q → ∞)** | RR = **FCFS** ban jaata hai. Response time kharab |
| **q bahut chhota** | Behtareen response, par **context switch overhead bahut zyada** (CPU ka kaafi time switch mein). Concept: "processor sharing" |
| **Sahi q** | **q ≫ context switch time**. Rule of thumb: kam se kam **~80% CPU bursts q se chhote** hon. Typical q = **10 se 100 ms** |

**Context switch overhead:** Efficiency = **q / (q + s)** (s = context switch time) (Section 2.5 ka formula).

**Ek process ke liye context switches:** Agar 1 process ka BT = 10 aur kuch aur nahi:
- q = 12 ⇒ **0** switches (ek hi baar mein khatam)
- q = 6 ⇒ **1** switch
- q = 1 ⇒ **9** switches
- General: slices = ⌈BT / q⌉, switches = ⌈BT / q⌉ − 1

**Maximum waiting bound:** n processes hain aur quantum q, to koi process **(n − 1) × q** time se zyada CPU ke liye wait nahi karta (agle turn tak).

| ✅ Fayde | ❌ Nuksaan |
|---|---|
| Fair, **starvation-free** | Avg waiting time aksar **zyada** (SJF se) |
| **Achha response time** | **q ka selection** sensitive hai |
| Time-sharing ke liye perfect | **Context switch overhead** |
| Simple | Avg turnaround time q par depend, aksar zyada |

### ✏️ Solved Example 1 (classic): RR, sab AT = 0, q = 4

**Q.** P1 (BT=24), P2 (BT=3), P3 (BT=3). q = 4.

**Trace:**

| Time | Chalta hai | Kya hua | Queue (baad mein) |
|---|---|---|---|
| 0–4 | P1 | 4 chala, remaining 20 | P2, P3, P1 |
| 4–7 | P2 | 3 < 4, **khatam** (CT = 7) | P3, P1 |
| 7–10 | P3 | 3 < 4, **khatam** (CT = 10) | P1 |
| 10–14 | P1 | remaining 16 | P1 |
| 14–18 | P1 | remaining 12 | P1 |
| 18–22 | P1 | remaining 8 | P1 |
| 22–26 | P1 | remaining 4 | P1 |
| 26–30 | P1 | **khatam** (CT = 30) | |

```
 | P1 | P2 | P3 | P1 | P1 | P1 | P1 | P1 |
 0    4    7    10   14   18   22   26   30
```
*(10 ke baad queue mein sirf P1 bacha hai, to wo lagataar chalta hai.)*

| Process | AT | BT | CT | TAT | WT = TAT − BT | RT |
|---|---|---|---|---|---|---|
| P1 | 0 | 24 | 30 | 30 | 30 − 24 = **6** | 0 |
| P2 | 0 | 3 | 7 | 7 | 7 − 3 = **4** | 4 |
| P3 | 0 | 3 | 10 | 10 | 10 − 3 = **7** | 7 |

- **Avg WT** = (6 + 4 + 7) / 3 = 17 / 3 = **5.67**
- **Avg TAT** = (30 + 7 + 10) / 3 = 47 / 3 = **15.67**
- **Avg RT** = (0 + 4 + 7) / 3 = 11 / 3 = **3.67**

*(Part A ka FCFS: avg WT = 17. RR ne **5.67** kar diya, kyunki chhote jobs ko jaldi mauka mila.)*

### ✏️ Solved Example 2: RR with arrival times, q = 2

**Q.** P1 (AT=0, BT=5), P2 (AT=1, BT=3), P3 (AT=2, BT=1), P4 (AT=3, BT=2). q = 2.

**Step-by-step trace:**

| Time | Chalta hai | Kya hua | Naye arrivals | Queue (baad mein) |
|---|---|---|---|---|
| 0–2 | P1 | remaining 3 | P2 (t=1), P3 (t=2) pehle queue mein, phir P1 | **P2, P3, P1** |
| 2–4 | P2 | remaining 1 | P4 (t=3) aaya, queue mein, phir P2 | **P3, P1, P4, P2** |
| 4–5 | P3 | BT=1, **khatam** (CT = 5) | | P1, P4, P2 |
| 5–7 | P1 | remaining 1 | | P4, P2, P1 |
| 7–9 | P4 | BT=2, **khatam** (CT = 9) | | P2, P1 |
| 9–10 | P2 | remaining 1, **khatam** (CT = 10) | | P1 |
| 10–11 | P1 | **khatam** (CT = 11) | | |

```
 | P1 | P2 | P3 | P1 | P4 | P2 | P1 |
 0    2    4    5    7    9    10   11
```

| Process | AT | BT | CT | TAT = CT − AT | WT = TAT − BT | RT = first CPU − AT |
|---|---|---|---|---|---|---|
| P1 | 0 | 5 | 11 | 11 | 11 − 5 = **6** | 0 − 0 = **0** |
| P2 | 1 | 3 | 10 | 9 | 9 − 3 = **6** | 2 − 1 = **1** |
| P3 | 2 | 1 | 5 | 3 | 3 − 1 = **2** | 4 − 2 = **2** |
| P4 | 3 | 2 | 9 | 6 | 6 − 2 = **4** | 7 − 3 = **4** |

- **Avg TAT** = (11 + 9 + 3 + 6) / 4 = 29 / 4 = **7.25**
- **Avg WT** = (6 + 6 + 2 + 4) / 4 = 18 / 4 = **4.5**
- **Avg RT** = (0 + 1 + 2 + 4) / 4 = 7 / 4 = **1.75**
- Check: ΣBT = 5 + 3 + 1 + 2 = 11 = total time ✅

> ⚠️ **Convention jahan galti hoti hai:** time 2 par P3 (naya) aur P1 (preempted) dono ek saath queue mein aaye. Humne **P3 pehle** rakha, phir P1. Agar aap ulta rakhoge to Gantt badal jaayega. Isliye apni convention likh dena.

### ✏️ Solved Example 3: Quantum ka asar (bahut interesting)

**Q.** 4 processes, sab AT = 0, BT = **6, 3, 1, 7**. Alag-alag q ke liye average turnaround time kya hoga?

*(Table maine simulator se nikala. **q = 1 ka haath se check:** slices ka order P1, P2, P3, P4, P1, P2, P4, P1, P2, P4, P1, P4, P1, P4, P1, P4, P4. Isse CT = P1: 15, P2: 9, P3: 3, P4: 17. TAT = 15 + 9 + 3 + 17 = 44, to avg TAT = 44 / 4 = **11.0** ✅ aur WT = (15−6) + (9−3) + (3−1) + (17−7) = 27, to avg WT = **6.75** ✅)*

| q | Avg TAT | Avg WT | Avg RT |
|---|---|---|---|
| 1 | 11.00 | 6.75 | **1.50** |
| 2 | 11.50 | 7.25 | 2.75 |
| 3 | **10.75** | 6.50 | 4.00 |
| 4 | 11.50 | 7.25 | 4.75 |
| 5 | 12.25 | 8.00 | 5.50 |
| 6 | 10.50 | 6.25 | 6.25 |
| 7 | 10.50 | 6.25 | 6.25 |
| 8 | 10.50 | 6.25 | 6.25 |

**Observations:**
1. **q ≥ 7 par** (sabse bade BT ke barabar ya zyada) RR **FCFS jaisa** ho jaata hai: avg TAT = (6 + 9 + 10 + 17) / 4 = 42 / 4 = 10.5 ✅
2. **Response time (RT)** q **chhota** hone par **behtar** (1.50 → 6.25).
3. Avg TAT q ke saath **monotonic nahi**: kabhi badhta hai kabhi ghat-ta hai. Jab **zyada processes ek quantum mein khatam** hote hain tab TAT improve hota hai (isi liye "80% bursts q se chhote" ka rule).

### ✏️ Solved Example 4: RR ke bounds aur overhead

**(a)** 5 processes, q = 20 ms. Ek process agle turn ke liye **maximum** kitna wait karega?
→ (n − 1) × q = 4 × 20 = **80 ms** ✅

**(b)** q = 10 ms, context switch s = 2 ms. CPU efficiency aur overhead?
→ Efficiency = 10 / (10 + 2) = 10 / 12 = **83.33%**, overhead = **16.67%** ✅

## ❌ Common mistakes & confusions (4.7)

- **"RR mein avg waiting time sabse kam hota hai"** ❌. Aksar SJF/SRTF se zyada. RR ka fayda **response time** aur fairness hai.
- **"q jitna chhota utna achha"** ❌. Bahut chhota q = zyada context switch = CPU ka waqt waste.
- **RR mein naye process aur preempted process ka queue order** galat karna (convention!).
- **Process ka burst q se chhota ho** to wo **pura q nahi leta**, jaldi khatam hoke CPU chhod deta hai (scheduler turant agla process chun leta hai).
- **RR hamesha preemptive** hai (time quantum ki wajah se).

---

# 4.8 Multilevel Queue (MLQ) Scheduling

## 1️⃣ Ye kya hai?

Alag-alag **types ke processes** ke liye **alag-alag queues**. Process ko ek queue mein **permanently assign** kiya jaata hai (type ke hisaab se). **Har queue ka apna scheduling algorithm** hota hai.

## 2️⃣ Analogy: Airport ke alag counters ✈️

First-class counter, business counter, economy counter, har ek ki apni line aur apne rules. Economy wala yaatri first-class line mein nahi ja sakta.

## 3️⃣ Kyun zaroori hai?

Foreground (interactive) processes ko **fast response** chahiye (RR), background (batch) ko **throughput** chahiye (FCFS). Dono ko alag treat karna behtar hai.

## 4️⃣ Kaise kaam karta hai?

```
 Highest priority
   +------------------------------+
   | System processes       (RR)  |
   +------------------------------+
   | Interactive processes  (RR)  |
   +------------------------------+
   | Batch processes      (FCFS)  |
   +------------------------------+
   | Student processes    (FCFS)  |
   +------------------------------+
 Lowest priority         ---> CPU
```

**Queues ke beech scheduling (inter-queue):** 2 tareeke:

| Tareeka | Kaise | Problem |
|---|---|---|
| **Fixed-priority preemptive** | Upar wali queue **puri khaali** ho tab neeche wali ko CPU. Upar naya process aaye to neeche wala preempt | Neeche wali queues ka **starvation** |
| **Time slice between queues** | Har queue ko CPU time ka hissa. Jaise **80%** foreground (RR), **20%** background (FCFS) | Fair, starvation nahi |

| ✅ Fayde | ❌ Nuksaan |
|---|---|
| Alag type ke liye alag policy | Process **queue badal nahi sakta** (inflexible) |
| Low scheduling overhead | **Starvation** (fixed priority mein) |

---

# 4.9 Multilevel Feedback Queue (MLFQ)

## 1️⃣ Ye kya hai?

MLQ ka improved version jisme **process queues ke beech move kar sakta hai** (feedback). Process ke **CPU burst ke behaviour** ke hisaab se queue badalti hai. Ye **sabse general aur flexible** scheduling algorithm hai (par sabse **complex** bhi).

## 2️⃣ Analogy: School mein "section change" 🏫

Naya student A-section (tez padhai) mein jaata hai. Jo bahut zyada samay lega use B-section, phir C-section mein bhej dete hain. Jo bahut der se C mein pada hai use mehnat dekhkar wapas upar bhi utha dete hain.

## 3️⃣ Kyun zaroori hai?

Humein pata nahi process I/O-bound hai ya CPU-bound. MLFQ **khud sikh leta hai** (behaviour dekhkar) aur **I/O-bound / interactive processes ko high priority** deta hai (SJF jaisa fayda, bina burst predict kiye).

## 4️⃣ Kaise kaam karta hai? (Galvin ka example)

Teen queues:
- **Q0:** RR, **q = 8** ms (sabse high priority)
- **Q1:** RR, **q = 16** ms
- **Q2:** **FCFS** (sabse low priority)

```
   Naya process
        |
        v
   +-----------+   8 ms mein khatam nahi hua   +-----------+   16 ms mein nahi    +-----------+
   |  Q0 (RR   | ----------------------------> |  Q1 (RR   | -------------------> |  Q2       |
   |  q = 8)   |                               |  q = 16)  |                      |  (FCFS)   |
   +-----------+                               +-----------+                      +-----------+
   Q0 khaali ho tabhi Q1 ko CPU, Q1 khaali ho tabhi Q2 ko CPU.
   Q1 ya Q2 chal rahi ho aur Q0 mein naya process aaye to wo PREEMPT hota hai.
```

**Rules:**
1. Naya process **Q0** mein jaata hai.
2. Q0 mein 8 ms mein khatam na ho to **demote** hokar **Q1**; Q1 mein 16 ms mein nahi to **Q2**.
3. Jo process **CPU chhod ke I/O** par chala jaata hai (quantum poora use nahi kiya) wo **usi ya upar wali queue** mein wapas aata hai (interactive ko reward).
4. **Aging:** bahut der se neeche wait kar raha process **upar promote** hota hai (starvation rokne ke liye).

**MLFQ ke design parameters:**
1. Queues ki sankhya
2. Har queue ka scheduling algorithm
3. Process ko **upgrade** karne ka method
4. Process ko **demote** karne ka method
5. **Naya process kis queue** mein jayega

### ✏️ Solved Example (MLFQ)

**Q.** Q0: RR (q = 8), Q1: RR (q = 16), Q2: FCFS. Processes, sab **AT = 0**, Q0 mein order P1, P2, P3: **P1 BT = 5, P2 BT = 20, P3 BT = 50**. (Koi I/O nahi, koi naya arrival nahi.) Gantt, CT, WT?

**Trace:**

| Time | Queue | Process | Kya hua |
|---|---|---|---|
| 0–5 | Q0 | P1 | BT 5 < 8, **khatam** (CT = 5) |
| 5–13 | Q0 | P2 | 8 chala, remaining 12 ⇒ **Q1** mein |
| 13–21 | Q0 | P3 | 8 chala, remaining 42 ⇒ **Q1** mein |
| 21–33 | Q1 | P2 | remaining 12 < 16, **khatam** (CT = 33) |
| 33–49 | Q1 | P3 | 16 chala, remaining 26 ⇒ **Q2** mein |
| 49–75 | Q2 | P3 | FCFS, **khatam** (CT = 75) |

```
 | P1  |   P2   |   P3   |     P2      |      P3      |           P3            |
 0     5        13       21            33             49                        75
       (Q0)     (Q0)     (Q0)          (Q1)           (Q1)                      (Q2)
```

| Process | AT | BT | CT | TAT | WT = TAT − BT |
|---|---|---|---|---|---|
| P1 | 0 | 5 | 5 | 5 | **0** |
| P2 | 0 | 20 | 33 | 33 | 33 − 20 = **13** |
| P3 | 0 | 50 | 75 | 75 | 75 − 50 = **25** |

- **Avg TAT** = (5 + 33 + 75) / 3 = 113 / 3 = **37.67**
- **Avg WT** = (0 + 13 + 25) / 3 = 38 / 3 = **12.67**
- Check: ΣBT = 5 + 20 + 50 = 75 = total time ✅

👉 Chhota job (P1) **bahut jaldi** nikal gaya (Q0 mein). Lamba job (P3) neeche queue mein dhakela gaya.

### MLQ vs MLFQ (⭐)

| | **MLQ** | **MLFQ** |
|---|---|---|
| Queue assignment | **Permanent** (process type par) | **Dynamic**: behaviour ke hisaab se badalti hai |
| Process queue badal sakta hai? | ❌ Nahi | ✅ Haan (demote/promote) |
| Flexibility | Kam | **Bahut zyada** |
| Starvation | Ho sakta hai (fixed priority mein) | **Aging** se roka ja sakta hai |
| Complexity | Kam | **Zyada** (parameters tune karne padte hain) |
| Burst ka knowledge | Nahi chahiye | Nahi chahiye (behaviour se seekhta hai) |
| Favours | Process type | **Interactive / I/O-bound** |

## ❌ Common mistakes & confusions (4.8, 4.9)

- **MLQ aur MLFQ same** ❌. MLQ mein process queue **fixed** hoti hai, MLFQ mein **move** karti hai.
- **MLFQ mein neeche wali queue ko CPU tab milta hai jab upar wali khaali ho.**
- **Aging MLFQ mein promote karne ke liye hota hai.** Demotion CPU zyada use karne par hota hai.
- Neeche wali queues ke liye aksar **bade q ya FCFS** hota hai (kam context switch, throughput achha).

---

# 4.10 Sab algorithms ka comparison

## 1️⃣ Ek hi data par sab algorithms (maine simulator se verify kiya)

**Data:** P1 (AT=0, BT=8, Pr=3), P2 (AT=1, BT=4, Pr=1), P3 (AT=2, BT=9, Pr=4), P4 (AT=3, BT=5, Pr=2). *(Part A wala Galvin data, ab priority ke saath.)*

| Algorithm | Avg TAT | Avg WT | Avg RT |
|---|---|---|---|
| FCFS | 15.25 | 8.75 | 8.75 |
| SJF (non-preemptive) | 14.25 | 7.75 | 7.75 |
| SRTF (preemptive) | **13.00** | **6.50** | 4.25 |
| Priority (non-preemptive) | 14.25 | 7.75 | 7.75 |
| Priority (preemptive) | **13.00** | **6.50** | 4.25 |
| Round Robin (q = 4) | 18.25 | 11.75 | 4.50 |
| Round Robin (q = 2) | 19.25 | 12.75 | **2.00** ✅ best RT |

**Observations:**
1. **SRTF** (aur is data mein preemptive priority) ka **avg WT sabse kam (6.5)**.
2. **Round Robin** ka avg WT/TAT zyada, **par response time sabse achha** (q = 2 par 2.00).
3. Is data mein **priority order (P2 > P4 > P1 > P3) wahi hai jo burst order (4 < 5 < 8 < 9)** hai, isliye Priority ka result SJF/SRTF ke **barabar** aaya. Ye coincidence hai, par ye bhi dikhata hai ki **SJF = Priority jahan priority = burst length**.
4. **Chhota q** response time behtar karta hai, par TAT/WT badhata hai.

**RR (q = 4) ka Gantt (is data ke liye):**
```
 | P1 | P2 | P3 | P4 | P1 | P3 | P4 | P3 |
 0    4    8    12   16   20   24   25   26
```

## 2️⃣ Summary table (⭐⭐ interview/MCQ)

| Algorithm | Preemptive? | Starvation? | Avg WT | Response time | Special |
|---|---|---|---|---|---|
| **FCFS** | ❌ | ❌ | Zyada | Kharab | Convoy effect, simplest |
| **SJF** | ❌ | ✅ | **Min** (simultaneous arrival) | Medium | Burst predict karna padta hai |
| **SRTF** | ✅ | ✅ | **Min** (overall) | Achha | Zyada context switch |
| **Priority** | Dono | ✅ | Priority par depend | Achha (high priority ke liye) | **Aging** zaroori |
| **Round Robin** | ✅ | ❌ | Zyada | **Best** | Time quantum sensitive |
| **MLQ** | Aksar ✅ | ✅ (fixed prio) | Mixed | Mixed | Fixed queues |
| **MLFQ** | ✅ | Aging se ❌ | Achha | **Achha** | Sabse flexible, complex |

## 3️⃣ Kaun sa algorithm kab?

| Situation | Suitable |
|---|---|
| Simple batch system | FCFS ya SJF |
| Interactive / time-sharing | **Round Robin**, MLFQ |
| Real-time tasks | **Priority (preemptive)** |
| General-purpose OS | **MLFQ jaise multi-level** |
| Chhote jobs ko jaldi (burst pata ho) | SJF/SRTF |

## 4️⃣ Real OS mein scheduling (brief)

| OS | Approach (high level) |
|---|---|
| **Linux** | Normal processes ke liye "fair share" type scheduler (bahut saal **CFS**, naye kernels (6.6+) mein **EEVDF**), `nice` values se weight. Alag real-time policies: `SCHED_FIFO`, `SCHED_RR` |
| **Windows** | **Priority-based, preemptive**, 32 priority levels. Same priority wale processes mein **round robin** |
| **Android/iOS** | Linux/XNU based schedulers, battery aur foreground app ko priority |

*(Bonus, rarely asked: **HRRN (Highest Response Ratio Next)**: non-preemptive, ratio = (Waiting time + Burst) / Burst, jis ka sabse zyada woh pehle. Isse long jobs starve nahi hote.)*

## 5️⃣ Python simulator (Priority + Round Robin)

*(Part A ke `sched_sim.py` ke saath ye `sched_sim2.py` rakho.)*

```python
# sched_sim2.py -- Priority (preemptive / non-preemptive) aur Round Robin simulator
# Run: python3 sched_sim2.py
from collections import deque

def report(title, procs, gantt, completion, first, prio=None):
    print(f"\n=== {title} ===")
    print("Gantt :", " ".join(f"{p}[{s}-{e}]" for p, s, e in gantt))
    hdr = "Proc  AT  BT" + ("  PR" if prio else "") + "  CT  TAT  WT  RT"
    print(hdr)
    tat_s = wt_s = rt_s = 0
    for p, a, b, *_ in procs:
        ct = completion[p]; tat = ct - a; wt = tat - b; rt = first[p] - a
        tat_s += tat; wt_s += wt; rt_s += rt
        pr = f"  {prio[p]:>2}" if prio else ""
        print(f"{p:<5} {a:>2}  {b:>2}{pr}  {ct:>2}  {tat:>3}  {wt:>2}  {rt:>2}")
    n = len(procs)
    print(f"Avg TAT = {tat_s/n:.2f} | Avg WT = {wt_s/n:.2f} | Avg RT = {rt_s/n:.2f}")
    return tat_s / n, wt_s / n, rt_s / n

def add(gantt, p, s, e):                       # same process lagataar ho to segment jod do
    if gantt and gantt[-1][0] == p and gantt[-1][2] == s:
        gantt[-1] = (p, gantt[-1][1], e)
    else:
        gantt.append((p, s, e))

def priority(procs, preemptive, title="Priority"):
    """procs: (name, arrival, burst, priority). CHHOTA number = HIGH priority"""
    arrival = {p: a for p, a, b, pr in procs}
    remaining = {p: b for p, a, b, pr in procs}
    prio = {p: pr for p, a, b, pr in procs}
    first, done, gantt, t = {}, {}, [], 0
    while len(done) < len(procs):
        ready = [p for p in remaining if remaining[p] > 0 and arrival[p] <= t]
        if not ready:
            nxt = min(arrival[p] for p in remaining if remaining[p] > 0)
            gantt.append(("idle", t, nxt)); t = nxt; continue
        p = min(ready, key=lambda x: (prio[x], arrival[x], x))   # tie -> FCFS
        first.setdefault(p, t)
        if preemptive:                                           # agle arrival par dobara decide
            fut = [arrival[q] for q in remaining if arrival[q] > t]
            run = min(remaining[p], min(fut) - t) if fut else remaining[p]
        else:
            run = remaining[p]
        add(gantt, p, t, t + run); t += run; remaining[p] -= run
        if remaining[p] == 0: done[p] = t
    mode = "Preemptive" if preemptive else "Non-preemptive"
    return report(f"{title} ({mode})", procs, gantt, done, first, prio)

def round_robin(procs, q, title="Round Robin"):
    """procs: (name, arrival, burst). q = time quantum"""
    order = sorted(procs, key=lambda x: (x[1], x[0]))
    remaining = {p: b for p, a, b in procs}
    first, done, gantt, t, i, queue = {}, {}, [], 0, 0, deque()

    def admit():                                  # jo aa chuke hain unhe queue mein daalo
        nonlocal i
        while i < len(order) and order[i][1] <= t:
            queue.append(order[i][0]); i += 1

    while len(done) < len(procs):
        admit()
        if not queue:                             # CPU idle
            nxt = order[i][1]; gantt.append(("idle", t, nxt)); t = nxt; continue
        p = queue.popleft()
        first.setdefault(p, t)
        run = min(q, remaining[p])
        add(gantt, p, t, t + run); t += run; remaining[p] -= run
        admit()                                   # naye arrivals PEHLE queue mein
        if remaining[p] > 0: queue.append(p)      # preempted process PEECHE
        else: done[p] = t
    return report(f"{title} (q = {q})", procs, gantt, done, first)

if __name__ == "__main__":
    D = [("P1",0,5,3),("P2",1,4,1),("P3",2,2,4),("P4",3,3,2)]
    priority(D, True, "Priority Data D")
    R = [("P1",0,5),("P2",1,3),("P3",2,1),("P4",3,2)]
    round_robin(R, 2, "RR Data R")
```

**Output (test kiya hua):**

```
=== Priority Data D (Preemptive) ===
Gantt : P1[0-1] P2[1-5] P4[5-8] P1[8-12] P3[12-14]
Proc  AT  BT  PR  CT  TAT  WT  RT
P1     0   5   3  12   12   7   0
P2     1   4   1   5    4   0   0
P3     2   2   4  14   12  10  10
P4     3   3   2   8    5   2   2
Avg TAT = 8.25 | Avg WT = 4.75 | Avg RT = 3.00

=== RR Data R (q = 2) ===
Gantt : P1[0-2] P2[2-4] P3[4-5] P1[5-7] P4[7-9] P2[9-10] P1[10-11]
Proc  AT  BT  CT  TAT  WT  RT
P1     0   5  11   11   6   0
P2     1   3  10    9   6   1
P3     2   1   5    3   2   2
P4     3   2   9    6   4   4
Avg TAT = 7.25 | Avg WT = 4.50 | Avg RT = 1.75
```

Ye bilkul hamare haath se nikale 4.6 Example 2(b) aur 4.7 Example 2 se match karta hai ✅.

## 6️⃣ Linux commands (scheduling/priority)

| Command | Kya karta hai |
|---|---|
| `nice -n 10 ./prog` | Program ko **nice value 10** ke saath chalao (priority **kam**) |
| `renice -n 5 -p <pid>` | Chalte process ki nice value badlo |
| `ps -o pid,ni,pri,comm` | NI (nice) aur PRI (priority) dikhao |
| `top` | **PR** aur **NI** columns |
| `chrt -p <pid>` | Process ki scheduling **policy** dekho (SCHED_OTHER, SCHED_FIFO, SCHED_RR) |
| `taskset -p <pid>` | Process kis CPU cores par chal sakta hai (CPU affinity) |

**Nice value:** range **−20 (sabse high priority) se +19 (sabse low)**. Default **0**. Normal user sirf nice value **badha** (priority ghata) sakta hai, **ghatane ke liye root** chahiye. **Chhota nice = high priority.**

```bash
$ nice -n 5 sh -c 'ps -o pid,ni,pri,comm -p $$'     # test kiya hua
  PID  NI PRI COMMAND
  400   5  14 sh

$ sh -c 'ps -o pid,ni,pri,comm -p $$'               # normal
  PID  NI PRI COMMAND
  402   0  19 sh
```
Dhyan do: `ps` ke **PRI** column mein **bada number = high priority** hota hai (nice badhne par PRI ghat gaya, 19 → 14). `top` ke **PR** mein **chhota number = high priority** hota hai. Isliye numbers dekhkar confuse mat ho, hamesha **NI** (nice) ko reference rakho: **chhota nice = zyada priority**.

```bash
$ chrt -p $$
pid 389's current scheduling policy: SCHED_OTHER
pid 389's current scheduling priority: 0
```
(`SCHED_OTHER` = Linux ki normal time-sharing policy.)

---

# 📝 Mixed Practice Set (answers ke saath)

**Q1. (Priority, non-preemptive)** chhota number = high priority:

| Process | AT | BT | Priority |
|---|---|---|---|
| P1 | 0 | 4 | 2 |
| P2 | 1 | 3 | 1 |
| P3 | 2 | 1 | 4 |
| P4 | 3 | 2 | 3 |

Gantt, avg TAT, avg WT nikalo.

**Q2. (Priority, preemptive)** Wahi data. Gantt, avg TAT, avg WT, avg RT.

**Q3. (Round Robin)** q = 3. P1 (AT=0, BT=7), P2 (AT=2, BT=4), P3 (AT=3, BT=2), P4 (AT=4, BT=3). Gantt, avg TAT, avg WT, avg RT. *(Convention: naya process pehle queue mein.)*

**Q4. (RR bound)** 8 processes, q = 25 ms. Koi bhi process agle turn ke liye maximum kitna wait karega?

**Q5. (RR overhead)** q = 20 ms, context switch = 5 ms. CPU efficiency aur overhead?

**Q6. (MLFQ)** Q0: RR q = 4, Q1: RR q = 8, Q2: FCFS. Sab AT = 0, Q0 order P1, P2, P3. BT: P1 = 3, P2 = 10, P3 = 30. Gantt aur avg WT, avg TAT.

**Q7. (Aging)** Process ki priority number 60 hai (chhota = high). Har 5 minute mein number 1 kam hota hai. Kitne time mein sabse high priority (0) tak pahunchega?

**Q8. (Concept)** Aap 80% foreground interactive aur 20% batch jobs wale server ke liye kaunsa scheduling approach chunoge aur kyun?

### ✅ Answers

**A1. Non-preemptive Priority:**

| Time | Ready (priority) | Chuna |
|---|---|---|
| 0 | P1 | P1, 0–4 |
| 4 | P2 (1), P3 (4), P4 (3) | **P2**, 4–7 |
| 7 | P3 (4), P4 (3) | **P4**, 7–9 |
| 9 | P3 (4) | **P3**, 9–10 |

```
 |     P1     |   P2   |  P4  |P3|
 0            4        7      9  10
```
CT: P1 = 4, P2 = 7, P3 = 10, P4 = 9.
TAT: 4, 6, 8, 6 ⇒ **Avg TAT = 24 / 4 = 6.0**
WT: P1 = 0, P2 = 6 − 3 = 3, P3 = 8 − 1 = 7, P4 = 6 − 2 = 4 ⇒ **Avg WT = 14 / 4 = 3.5**

**A2. Preemptive Priority:**
- t = 0: P1 chalta hai.
- t = 1: P2 (pr 1) aaya, P1 (pr 2) se high ⇒ **P1 preempt**, P2 1–4.
- t = 2: P3 (4), t = 3: P4 (3) aaye, dono P2 se low.
- t = 4: P2 khatam. Ready: P1 (2, remaining 3), P3 (4), P4 (3) ⇒ **P1** 4–7.
- t = 7: P4 (3) vs P3 (4) ⇒ **P4** 7–9, phir **P3** 9–10.
```
 |P1|     P2     |     P1     |  P4  |P3|
 0  1            4            7      9  10
```
CT: P1 = 7, P2 = 4, P3 = 10, P4 = 9.
TAT: 7, 3, 8, 6 ⇒ **Avg TAT = 24 / 4 = 6.0**
WT: P1 = 7 − 4 = 3, P2 = 3 − 3 = 0, P3 = 8 − 1 = 7, P4 = 6 − 2 = 4 ⇒ **Avg WT = 14 / 4 = 3.5**
RT: P1 = 0, P2 = 1 − 1 = 0, P3 = 9 − 2 = 7, P4 = 7 − 3 = 4 ⇒ **Avg RT = 11 / 4 = 2.75**
*(Is data mein avg WT dono mein barabar aaya, par avg RT preemptive mein behtar (2.75 vs 3.5).)*

**A3. Round Robin q = 3:**

| Time | Chalta hai | Kya hua | Queue (baad mein) |
|---|---|---|---|
| 0–3 | P1 | remaining 4. Arrivals: P2 (t=2), P3 (t=3) pehle | P2, P3, P1 |
| 3–6 | P2 | remaining 1. Arrival: P4 (t=4) pehle | P3, P1, P4, P2 |
| 6–8 | P3 | BT = 2, **khatam** (CT = 8) | P1, P4, P2 |
| 8–11 | P1 | remaining 1 | P4, P2, P1 |
| 11–14 | P4 | BT = 3, **khatam** (CT = 14) | P2, P1 |
| 14–15 | P2 | **khatam** (CT = 15) | P1 |
| 15–16 | P1 | **khatam** (CT = 16) | |

```
 | P1 | P2 | P3 | P1 | P4 | P2 | P1 |
 0    3    6    8    11   14   15   16
```
TAT = CT − AT: P1 = 16, P2 = 13, P3 = 5, P4 = 10 ⇒ **Avg TAT = 44 / 4 = 11.0**
WT = TAT − BT: P1 = 9, P2 = 9, P3 = 3, P4 = 7 ⇒ **Avg WT = 28 / 4 = 7.0**
RT: P1 = 0, P2 = 3 − 2 = 1, P3 = 6 − 3 = 3, P4 = 11 − 4 = 7 ⇒ **Avg RT = 11 / 4 = 2.75**

**A4.** (n − 1) × q = 7 × 25 = **175 ms**

**A5.** Efficiency = 20 / (20 + 5) = 20 / 25 = **80%**, overhead = **20%**

**A6. MLFQ:**

| Time | Queue | Process | Kya hua |
|---|---|---|---|
| 0–3 | Q0 | P1 | BT 3 < 4, **khatam** (CT = 3) |
| 3–7 | Q0 | P2 | 4 chala, remaining 6 ⇒ **Q1** |
| 7–11 | Q0 | P3 | 4 chala, remaining 26 ⇒ **Q1** |
| 11–17 | Q1 | P2 | remaining 6 < 8, **khatam** (CT = 17) |
| 17–25 | Q1 | P3 | 8 chala, remaining 18 ⇒ **Q2** |
| 25–43 | Q2 | P3 | FCFS, **khatam** (CT = 43) |

CT: P1 = 3, P2 = 17, P3 = 43 (sab AT = 0, to TAT = CT).
**Avg TAT** = (3 + 17 + 43) / 3 = 63 / 3 = **21**
WT: P1 = 0, P2 = 17 − 10 = 7, P3 = 43 − 30 = 13 ⇒ **Avg WT = 20 / 3 = 6.67**
Check: ΣBT = 3 + 10 + 30 = 43 ✅

**A7.** 60 × 5 = 300 minutes = **5 ghante**

**A8.** **MLQ ya MLFQ.** Foreground interactive jobs ko RR wali high-priority queue (fast response), batch ko FCFS wali low-priority queue. Queues ke beech **80% / 20% time slice** rakho taaki batch starve na ho. MLFQ better hai kyunki process ka behaviour dekhkar khud queue badal deta hai.

---

# 🎤 Interview Corner (Part B)

🔥 = very frequently asked   ⭐ = sometimes asked

**Q1 🔥 Priority scheduling kya hai? Preemptive aur non-preemptive mein fark?**
> "Priority scheduling mein har process ki priority hoti hai aur CPU sabse high priority ko milta hai, tie ho to FCFS. Non-preemptive mein chalta process apna burst poora karta hai. Preemptive mein naya high priority process aate hi running ko preempt kar deta hai."

**Q2 🔥 Starvation kya hai aur aging se kaise rokte hain?**
> "Starvation mein low priority process ko CPU kabhi nahi milta kyunki high priority processes aate rehte hain. Aging mein jo process lambe time se wait kar raha hai uski priority dheere dheere badhate hain, taaki aakhir mein use CPU mil jaye."

**Q3 ⭐ Priority inversion kya hai?**
> "Jab high priority process ko ek aisa lock chahiye jo low priority process ke paas hai, aur beech mein medium priority process low ko preempt kar leta hai, to high priority process indirectly medium ke peeche atak jaata hai. Priority inheritance se ise solve karte hain, jisme low process ko temporarily high ki priority de dete hain."

**Q4 🔥 Round Robin kya hai? Time quantum ka kya asar hota hai?**
> "Round Robin mein har process ko ek fixed time quantum milta hai, aur khatam na hone par wo queue ke aakhir mein jaata hai. Quantum bahut bada ho to RR FCFS ban jaata hai, bahut chhota ho to context switch overhead bahut badh jaata hai. Quantum itna ho ki zyadatar CPU bursts usme khatam ho jayein."

**Q5 🔥 RR mein starvation hota hai?**
> "Nahi, kyunki har process ko baari-baari CPU milta hai. n processes hon to koi process agle turn ke liye maximum n minus 1 times q wait karta hai."

**Q6 🔥 Round Robin aur FCFS mein kya fark hai?**
> "FCFS non-preemptive hai aur process poora burst chalata hai. RR preemptive hai aur time quantum ke baad process ko hata deta hai. RR ka response time behtar hota hai, aur q infinity ho to RR FCFS ban jaata hai."

**Q7 🔥 Multilevel Queue aur Multilevel Feedback Queue mein fark?**
> "MLQ mein process ko type ke hisaab se ek queue mein permanently daala jaata hai, har queue ka apna algorithm hota hai. MLFQ mein process queues ke beech move kar sakta hai, CPU zyada use karne par neeche aur lambe wait par aging se upar. MLFQ zyada flexible hai."

**Q8 🔥 MLFQ interactive processes ko kaise favour karta hai aur starvation kaise rokta hai?**
> "Naye aur chhote CPU burst wale processes high priority queue mein rehte hain aur jaldi nikal jaate hain, jabki CPU-bound processes demote hokar neeche chale jaate hain. Neeche wale processes ko aging se promote karke starvation roka jaata hai."

**Q9 ⭐ Kaun sa algorithm best waiting time deta hai? Kaun sa best response time?**
> "Average waiting time ke liye SRTF, yaani preemptive SJF, optimal hai. Response time ke liye Round Robin, ya chhote quantum wala RR, sabse achha hota hai."

**Q10 ⭐ SJF aur priority scheduling mein kya relation hai?**
> "SJF priority scheduling ka special case hai jahan priority next CPU burst ke inverse se tay hoti hai, yaani chhota burst high priority."

**Q11 ⭐ Linux aur Windows mein scheduling kaise hota hai?**
> "Linux general processes ke liye fair-share type scheduler use karta hai, jisme nice value se weight milta hai, aur real-time ke liye FIFO aur RR policies hain. Windows priority-based preemptive scheduler hai jisme 32 priority levels hain aur same priority wale processes round robin se chalte hain."

**Q12 🔥 Time-sharing system ke liye kaun sa algorithm best hai aur kyun?**
> "Round Robin ya MLFQ, kyunki ye preemptive hain, sabko fair CPU dete hain aur response time achha rakhte hain. Batch ke liye FCFS ya SJF theek hain."

### 🪤 Cross-question traps

**Trap 1:** *"RR mein quantum jitna chhota utna response time achha, to q = 1 ms hi rakh do?"*
→ **Nahi.** Context switch overhead bahut badh jaata hai. Efficiency = q / (q + s). Agar s = 2 ms aur q = 1 ms to efficiency sirf 33%.

**Trap 2:** *"Priority 1 high hota hai ya low?"*
→ **Depend karta hai.** Aksar numericals mein 1 = highest, par Linux `nice` mein −20 highest. Hamesha question ya system ki convention dekho aur apni assumption likho.

**Trap 3:** *"RR ka average waiting time SJF se kam hota hai na kyunki fair hai?"*
→ **Nahi.** SJF/SRTF avg WT minimum dete hain. RR fairness aur response time ke liye hai, aur uska avg WT aksar zyada hota hai.

**Trap 4:** *"Starvation aur deadlock same hain?"*
→ **Nahi.** Starvation mein system chal raha hota hai par ek process ko mauka nahi milta (aging se theek). Deadlock mein processes circular wait mein atak jaate hain (Section 6).

**Trap 5:** *"Preemptive priority mein barabar priority wale naye process par preempt hoga?"*
→ **Nahi.** Sirf strictly high priority par preempt hota hai. Barabar par running chalta rehta hai (FCFS tie-break).

---

# 📝 MCQ Practice (Part B)

**Q1.** Priority scheduling mein starvation ko rokne ka tareeka?
(A) Time quantum badhana  (B) Aging  (C) FCFS use karna  (D) Context switch kam karna
**Ans: (B)**

**Q2.** Round Robin mein time quantum bahut bada ho jaaye to RR kis jaisa ho jaata hai?
(A) SJF  (B) SRTF  (C) FCFS  (D) Priority
**Ans: (C)**

**Q3.** Round Robin mein quantum bahut chhota ho to sabse bada problem kya hai?
(A) Starvation  (B) Convoy effect  (C) Zyada context switch overhead  (D) Deadlock
**Ans: (C)**

**Q4.** Round Robin kis type ke systems ke liye design kiya gaya hai?
(A) Batch  (B) Real-time hard  (C) Time-sharing  (D) Embedded
**Ans: (C)**

**Q5.** MLQ aur MLFQ mein main fark kya hai?
(A) MLQ mein queues nahi hoti  (B) MLFQ mein process queues ke beech move kar sakta hai  (C) MLQ preemptive nahi hota  (D) MLFQ mein sirf FCFS hota hai
**Ans: (B)**

**Q6.** MLFQ mein jo process apna poora time quantum use kar leta hai, wo kahan jaata hai?
(A) Upar wali queue  (B) Wahi queue  (C) Neeche (low priority) wali queue  (D) Terminate hota hai
**Ans: (C)**: CPU-bound maana jaata hai, to demote.

**Q7.** Priority inversion ka solution kya hai?
(A) Priority inheritance  (B) Aging  (C) Time slicing  (D) Swapping
**Ans: (A)**

**Q8.** n processes hain aur RR quantum q hai. Koi process agle turn ke liye maximum kitna wait karega?
(A) n × q  (B) (n − 1) × q  (C) q / n  (D) q
**Ans: (B)**

**Q9.** Galvin ka priority example: P1 (BT=10, pr 3), P2 (1, pr 1), P3 (2, pr 4), P4 (1, pr 5), P5 (5, pr 2), sab AT = 0, chhota number = high priority, non-preemptive. Avg WT?
(A) 6.0  (B) 7.5  (C) 8.2  (D) 9.0
**Ans: (C)**: Order P2, P5, P1, P3, P4 ⇒ WT = 0, 1, 6, 16, 18 ⇒ 41 / 5 = 8.2.

**Q10.** P1 (24), P2 (3), P3 (3), sab AT = 0, RR q = 4. Avg WT?
(A) 17  (B) 3  (C) 5.67  (D) 10
**Ans: (C)**: WT = 6, 4, 7 ⇒ 17 / 3 = 5.67.

**Q11.** Context switch time 2 ms, quantum 10 ms. CPU efficiency?
(A) 80%  (B) 83.3%  (C) 90%  (D) 20%
**Ans: (B)**: 10 / 12 = 0.8333.

**Q12.** Kaun sa algorithm starvation-free hai?
(A) SJF  (B) Priority (bina aging)  (C) Round Robin  (D) SRTF
**Ans: (C)**: RR mein har process ko baari milti hai.

---

# ⚡ Quick Revision Cheat-sheet (Part B)

- **Priority:** CPU high priority ko. **Chhota number = high** (aksar, question padho). NP ya Preemptive. Tie → FCFS. **Problem: starvation → Aging** (waiting process ki priority badhao). **Priority inversion → priority inheritance.** SJF = priority jahan priority = burst.
- **Round Robin:** FCFS + **time quantum q**, preemptive, circular queue, **starvation-free**, best response time, avg WT zyada. **q → ∞ = FCFS**, q bahut chhota = overhead. **Efficiency = q / (q + s)**. **Max wait = (n − 1) × q**. Slices = ⌈BT/q⌉. Naya arrival pehle queue mein (convention).
- **MLQ:** process **permanent** queue mein, har queue ka apna algorithm, inter-queue: fixed priority ya time slice (80/20). **MLFQ:** process **queues ke beech move** karta hai (CPU zyada = demote, aging = promote). Interactive favoured, sabse flexible aur complex.
- **Same data results:** FCFS WT 8.75 · SJF 7.75 · **SRTF 6.5 (min)** · RR (q=4) 11.75 · RR (q=2) 12.75 (par **RT = 2.0 best**).
- **Best avg WT:** SRTF. **Best RT:** RR (chhota q). **Starvation:** SJF, SRTF, Priority, MLQ (fixed). **No starvation:** FCFS, RR.
- **Linux:** `nice` −20 (high) se +19 (low), default 0. `nice -n`, `renice`, `chrt -p`.
- **Numerical tips:** Gantt pehle. Preemptive mein **RT = first CPU − AT**, **WT = TAT − BT**. Aakhir mein **ΣBT = total time** se check. RR mein **convention likho**.

---

## ✅ Section 4 (CPU Scheduling) complete!

**Aapne ye cover kiya:** scheduling basics aur formulas, FCFS, SJF, SRTF, Priority (aging), Round Robin, MLQ, MLFQ, comparison, sab ke solved Gantt numericals, simulators aur practice sets.

## ➡️ Next: Section 5: Process Synchronization (Part A)

**Race condition, critical section problem aur uski 3 requirements (mutual exclusion, progress, bounded waiting), Peterson's solution, hardware support (test-and-set, compare-and-swap), mutex locks, spinlocks, busy waiting, semaphores (binary/counting), monitors. Saath mein C code (pthreads) aur numericals.**

Ready ho to **"next"** bolo. 🚀
