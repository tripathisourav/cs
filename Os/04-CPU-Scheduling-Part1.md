# 📘 Operating Systems — Section 4: CPU Scheduling (Part A)

> **Is part mein (Part A):**
> 4.1 CPU Scheduling basics: burst cycle, preemptive vs non-preemptive, criteria, **formulas (AT, BT, CT, TAT, WT, RT)**
> 4.2 FCFS aur Convoy Effect
> 4.3 SJF (Non-preemptive) aur burst prediction
> 4.4 SRTF (Preemptive SJF)
> 4.5 Comparison, Python simulator, practice problems
>
> **Next part (Part B):** Priority Scheduling (aging), Round Robin, Multilevel Queue, Multilevel Feedback Queue, starvation, full practice set

---

## 📑 Index

1. [4.1 CPU Scheduling basics](#41-cpu-scheduling-basics)
2. [4.2 FCFS](#42-fcfs-first-come-first-served)
3. [4.3 SJF (Non-preemptive)](#43-sjf-shortest-job-first-non-preemptive)
4. [4.4 SRTF (Preemptive SJF)](#44-srtf-shortest-remaining-time-first)
5. [4.5 Comparison aur Python Simulator](#45-comparison-aur-python-simulator)
6. [Practice Problems](#-practice-problems-answers-ke-saath)
7. [Interview Corner](#-interview-corner-part-a)
8. [MCQ Practice](#-mcq-practice-part-a)
9. [Quick Revision Cheat-sheet](#-quick-revision-cheat-sheet-part-a)

---

# 4.1 CPU Scheduling basics

## 1️⃣ Ye kya hai?

**CPU scheduling** = Ready queue mein jitne processes CPU ka wait kar rahe hain, unme se **kise CPU diya jaye** ye decide karna. Ye kaam **short-term scheduler (CPU scheduler)** karta hai (Section 2.6), aur decide hone ke baad **dispatcher** CPU de deta hai.

Rule ko **scheduling algorithm / policy** kehte hain. Alag algorithms alag goals optimize karte hain.

## 2️⃣ Real-life analogy: Railway ticket counter 🎫

Ek hi counter (**CPU**), bahut saare log line mein (**processes**). Rules decide karte hain kaun pehle:

- **Jo pehle aaya wo pehle** → FCFS
- **Jiska kaam sabse chhota (jaise sirf form submit)** pehle → SJF
- **Senior citizen / VIP** pehle → Priority
- **Har kisi ko 2 minute, phir line ke peeche** → Round Robin

Har rule ke fayde aur nuksaan hain. Koi ek "best" nahi.

## 3️⃣ Kyun zaroori hai?

- CPU ko **idle** nahi rehne dena (utilization).
- **Zyada kaam** jaldi nipatana (throughput).
- Users ko **kam wait** karwana (waiting aur response time).
- Sab processes ke saath **fair** rehna (starvation na ho).

## 4️⃣ Kaise kaam karta hai?

### (a) CPU Burst aur I/O Burst cycle

Process ka execution **CPU burst aur I/O burst ke cycle** mein hota hai:

```
 CPU burst -> I/O burst -> CPU burst -> I/O burst -> ... -> CPU burst -> exit
 (compute)    (wait)       (compute)    (wait)
```

- **CPU burst** = ek baar mein lagataar CPU par chalne ka time.
- **I/O burst** = I/O ka wait.
- Experiments dikhate hain: **chhote CPU bursts bahut zyada** aur **lambe bursts bahut kam** hote hain.
  - **I/O-bound process:** chhote aur kai CPU bursts.
  - **CPU-bound process:** lambe aur kam CPU bursts.
- Numericals mein aksar **sirf CPU burst time** diya jaata hai (I/O ignore).

### (b) Scheduling decision kab hota hai? (4 circumstances ⭐)

| # | Transition | Choice? | Type |
|---|---|---|---|
| 1 | **Running → Waiting** (I/O request) | Scheduler ko naya process chunna **padega** | Non-preemptive |
| 2 | **Running → Ready** (interrupt, time-slice over) | Choice hai (preempt kiya) | **Preemptive** |
| 3 | **Waiting → Ready** (I/O complete) | Choice hai (naya process higher priority ho sakta hai) | **Preemptive** |
| 4 | **Terminates** | Naya process chunna **padega** | Non-preemptive |

Agar scheduling sirf **1 aur 4** par hoti hai to **non-preemptive (cooperative)**. Agar **2 ya 3** par bhi hoti hai to **preemptive**.

### (c) Preemptive vs Non-preemptive (⭐⭐)

| | **Non-preemptive** | **Preemptive** |
|---|---|---|
| Matlab | Process ko CPU mil gaya to wo **khud chhodega** (burst khatam ya I/O) | OS **beech mein CPU chheen** sakta hai |
| CPU kab chhinta hai | Kabhi nahi, jab tak process khud na chhode | Higher-priority/shorter process aaye ya time slice khatam |
| Context switch | Kam | **Zyada** (overhead) |
| Response time | Kharab ho sakta hai | Behtar |
| Starvation | Ho sakta hai | Ho sakta hai (long jobs) |
| Shared data issue | Kam | **Race conditions** (Section 5) |
| Examples | **FCFS**, **SJF**, non-preemptive Priority | **SRTF**, **Round Robin**, preemptive Priority |
| Suited for | Batch systems | Interactive/time-sharing systems |

### (d) Scheduling criteria (⭐)

| Criterion | Matlab | Goal |
|---|---|---|
| **CPU utilization** | CPU kitna % time busy | **Maximize** |
| **Throughput** | Per unit time kitne processes complete hue | **Maximize** |
| **Turnaround time (TAT)** | Submit se complete tak ka total time | **Minimize** |
| **Waiting time (WT)** | Ready queue mein kitna wait kiya | **Minimize** |
| **Response time (RT)** | Submit se **pehli baar CPU milne** tak | **Minimize** |

### (e) 📐 Terms aur Formulas (sabse zaroori ⭐⭐⭐)

| Term | Full form | Matlab |
|---|---|---|
| **AT** | Arrival Time | Process ready queue mein kab aaya |
| **BT** | Burst Time | Kitna CPU time chahiye |
| **CT** | Completion Time | Process kab khatam hua |
| **TAT** | Turnaround Time | Aane se khatam hone tak ka total time |
| **WT** | Waiting Time | Ready queue mein kitna wait kiya |
| **RT** | Response Time | Pehli baar CPU milne tak ka wait |

```
   TAT = CT − AT
   WT  = TAT − BT           (jab I/O nahi hai)
   RT  = (pehli baar CPU milne ka time) − AT

   Average X = (saare processes ke X ka sum) / n

   CPU utilization = (CPU busy time / total time) × 100
   Throughput      = completed processes / total time
```

**Yaad rakhne ke tips:**
- **Non-preemptive** (bina I/O) mein **RT = WT**, kyunki process ek baar CPU lekar poora chalta hai.
- **Preemptive** mein **RT ≤ WT** (RT sirf pehle CPU tak ka wait hai, WT total ready-queue time hai).
- TAT hamesha **≥ BT**. WT hamesha **≥ 0**.
- Agar CPU idle gap ho (koi process abhi aaya nahi) to Gantt chart mein **idle** dikhao.

### (f) Gantt Chart

Time ke saath **kaun sa process CPU par tha** dikhane wala bar diagram.

```
 |  P1  |  P2  |  P3  |
 0      4      7      9
```

### (g) Numerical solve karne ka standard template ✍️

1. Processes ko **AT ke order** mein likho.
2. **Gantt chart** banao (har decision point par ready queue dekho).
3. Har process ka **CT** Gantt se lo.
4. **TAT = CT − AT**, **WT = TAT − BT**, **RT = first CPU time − AT**.
5. Averages nikalo. Last mein **recheck**: ΣBT = total busy time?

**Tie-breaking conventions** (question mein na bataya ho to):
- Same AT ho to **chhota process number (P1 pehle)**.
- SJF/SRTF mein burst/remaining barabar ho to **jo pehle aaya wo pehle**; phir lower PID.
- SRTF mein agar naye process ka burst **barabar** hai to **preempt nahi** karte (running chalta rahe).

## ❌ Common mistakes & confusions (4.1)

- **WT aur RT ko same samajhna.** Sirf non-preemptive (bina I/O) mein same hote hain.
- **TAT = CT** likhna: jab AT = 0 ho tabhi barabar hai. Warna **TAT = CT − AT**.
- Gantt mein **idle time chhod dena** aur CPU utilization 100% maan lena.
- Preemptive algorithms mein **RT** ke liye **pehli baar** CPU milne ka time lena hai, last wala nahi.
- Throughput = processes / **total time** (sirf busy nahi).

---

# 4.2 FCFS (First Come First Served)

## 1️⃣ Ye kya hai?

**FCFS**: jo process **pehle aaya** (ready queue mein pehle pahuncha) use CPU **pehle** milta hai. Ready queue ek **FIFO queue** hai. **Non-preemptive** hai.

## 2️⃣ Analogy: Chai ki tapri par line ☕

Jo pehle line mein laga uska chai pehle. Kisi ka order chhota ho ya bada, line nahi todi jaati. Agar aage wale ne **20 logon ka order** de diya to peeche wale **ek chai** wale ko bhi intezaar karna padega.

## 3️⃣ Kyun zaroori hai?

Sabse **simple** algorithm: implement karna aasan, **fair (arrival ke hisaab se)**, **starvation nahi**.

## 4️⃣ Kaise kaam karta hai?

1. Process ready queue ke **end mein** judte hain.
2. CPU **head** wale process ko milta hai.
3. Wo **poora burst chalta hai** (jab tak khatam ya I/O).
4. Agla process head par aata hai.

| ✅ Fayde | ❌ Nuksaan |
|---|---|
| Bahut simple, FIFO queue | **Average waiting time zyada** ho sakta hai |
| **Starvation nahi** | **Convoy effect** (neeche) |
| Fair (arrival order) | **Time-sharing ke liye bekaar** (CPU hog) |
| Non-preemptive, kam overhead | Process ka order result badal deta hai |

### ✏️ Solved Example 1 (classic): Order ka asar

**Q.** P1 (BT=24), P2 (BT=3), P3 (BT=3), teeno **AT = 0**. Order **P1, P2, P3** aaya. FCFS ke hisaab se average WT aur TAT?

**Gantt:**
```
 |        P1        | P2 | P3 |
 0                  24   27   30
```

| Process | AT | BT | CT | TAT = CT−AT | WT = TAT−BT | RT |
|---|---|---|---|---|---|---|
| P1 | 0 | 24 | 24 | 24 − 0 = 24 | 24 − 24 = **0** | 0 |
| P2 | 0 | 3 | 27 | 27 − 0 = 27 | 27 − 3 = **24** | 24 |
| P3 | 0 | 3 | 30 | 30 − 0 = 30 | 30 − 3 = **27** | 27 |

- **Avg TAT** = (24 + 27 + 30) / 3 = 81 / 3 = **27**
- **Avg WT** = (0 + 24 + 27) / 3 = 51 / 3 = **17**
- Avg RT = 17 (non-preemptive, to WT ke barabar)

**Ab order badal do: P2, P3, P1 aaye:**

```
 | P2 | P3 |        P1        |
 0    3    6                  30
```
- WT: P2 = 0, P3 = 3, P1 = 6 ⇒ **Avg WT = (0 + 3 + 6) / 3 = 3**
- TAT: P2 = 3, P3 = 6, P1 = 30 ⇒ **Avg TAT = 39 / 3 = 13**

👉 Wahi processes, par **order badalne se avg WT 17 se 3** ho gaya. Ye FCFS ki kamzori hai.

### ✏️ Solved Example 2: Different arrival times

**Q.** P1 (AT=0, BT=5), P2 (AT=1, BT=3), P3 (AT=2, BT=8), P4 (AT=3, BT=6). FCFS.

**Step 1: Gantt** (arrival order P1, P2, P3, P4, aur CPU kabhi idle nahi hua kyunki har process ke aane se pehle pichla chal raha tha):
```
 |   P1    |  P2  |      P3       |     P4     |
 0         5      8               16           22
```

**Step 2: Table**

| Process | AT | BT | CT | TAT = CT − AT | WT = TAT − BT | RT = start − AT |
|---|---|---|---|---|---|---|
| P1 | 0 | 5 | 5 | 5 − 0 = 5 | 5 − 5 = 0 | 0 − 0 = 0 |
| P2 | 1 | 3 | 8 | 8 − 1 = 7 | 7 − 3 = 4 | 5 − 1 = 4 |
| P3 | 2 | 8 | 16 | 16 − 2 = 14 | 14 − 8 = 6 | 8 − 2 = 6 |
| P4 | 3 | 6 | 22 | 22 − 3 = 19 | 19 − 6 = 13 | 16 − 3 = 13 |

- **Avg TAT** = (5 + 7 + 14 + 19) / 4 = 45 / 4 = **11.25**
- **Avg WT** = (0 + 4 + 6 + 13) / 4 = 23 / 4 = **5.75**
- **Avg RT** = (0 + 4 + 6 + 13) / 4 = **5.75** (non-preemptive)
- Check: ΣBT = 5 + 3 + 8 + 6 = 22 = total time ✅

### ✏️ Solved Example 3: CPU idle gap

**Q.** P1 (AT=0, BT=2), P2 (AT=5, BT=3), P3 (AT=6, BT=1). FCFS. CPU utilization aur throughput bhi nikalo.

**Gantt:** P1 khatam hua time 2 par, par P2 abhi aaya nahi (time 5 par aayega). CPU **idle**.
```
 | P1 |  idle  |   P2   | P3 |
 0    2        5        8    9
```

| Process | AT | BT | CT | TAT | WT | RT |
|---|---|---|---|---|---|---|
| P1 | 0 | 2 | 2 | 2 | 0 | 0 |
| P2 | 5 | 3 | 8 | 8 − 5 = 3 | 3 − 3 = 0 | 5 − 5 = 0 |
| P3 | 6 | 1 | 9 | 9 − 6 = 3 | 3 − 1 = 2 | 8 − 6 = 2 |

- Avg TAT = (2 + 3 + 3) / 3 = 8 / 3 = **2.67**
- Avg WT = (0 + 0 + 2) / 3 = **0.67**
- **CPU utilization** = busy / total = (2 + 3 + 1) / 9 = 6 / 9 = **66.67%**
- **Throughput** = 3 / 9 = **0.333 processes/unit time** ✅

## 5️⃣ Convoy Effect 🚛 (⭐⭐)

**Convoy effect** = ek **lamba CPU-bound process** CPU pakad leta hai aur **chhote I/O-bound processes** uske peeche lambi line mein wait karte rehte hain, jaise highway par ek dheema truck aur peeche saari gaadiyan.

```
 CPU-bound P1 CPU par (bahut der) ......
 Peeche line:  P2  P3  P4  P5   (chhote I/O-bound, sirf thoda CPU chahiye)
 Isse I/O devices bhi IDLE rehte hain (kyunki I/O-bound processes CPU ke bina I/O request hi nahi kar paate)
 => CPU aur I/O devices dono ka utilization kam
```

### ✏️ Numerical (convoy ka asar)

**Q.** P1 (BT=100), P2, P3, P4, P5 (har ek BT=2), sab **AT=0**. FCFS (order P1 se P5). Avg WT? Agar chhote jobs pehle chalte to?

**FCFS Gantt:**
```
 |        P1 (100)        | P2 | P3 | P4 | P5 |
 0                        100  102  104  106  108
```
WT: P1 = 0, P2 = 100, P3 = 102, P4 = 104, P5 = 106
**Avg WT** = (0 + 100 + 102 + 104 + 106) / 5 = 412 / 5 = **82.4** 😱

**Agar shortest pehle (SJF):**
```
 | P2 | P3 | P4 | P5 |        P1 (100)        |
 0    2    4    6    8                        108
```
WT: P2 = 0, P3 = 2, P4 = 4, P5 = 6, P1 = 8 ⇒ Avg WT = (0 + 2 + 4 + 6 + 8) / 5 = 20 / 5 = **4.0** ✅

👉 Ek lambe job ki wajah se avg WT **82.4** vs **4.0**. Ye convoy effect hai. (Total kaam 108 dono mein same, bas order alag.)

## ❌ Common mistakes & confusions (4.2)

- **"FCFS mein starvation hota hai"** ❌. Nahi hota, har process ki baari aati hai.
- **"FCFS mein avg waiting time hamesha kam hota hai"** ❌. Order par depend karta hai, aksar zyada hota hai.
- FCFS **non-preemptive** hai.
- Convoy effect sirf **FCFS** (non-preemptive, long job) ki problem hai, SJF/RR mein nahi.

---

# 4.3 SJF (Shortest Job First): Non-preemptive

## 1️⃣ Ye kya hai?

**SJF**: Ready queue mein jis process ka **next CPU burst sabse chhota** ho use CPU diya jaata hai. Jab process CPU le leta hai to **poora burst chalta hai** (non-preemptive). Agar do ka burst barabar ho to **FCFS** se tie-break.

> 📌 "Job" ka matlab yahan **next CPU burst**, poora program nahi.

## 2️⃣ Analogy: "10 items or less" wali counter ya photocopy shop 🖨️

Photocopy wale bhaiya ke paas kuch log hain: kisi ko 2 pages, kisi ko 500 pages. Agar wo **chhote kaam pehle** nipta de, to zyada log jaldi nikal jaate hain aur **average wait kam** ho jaata hai.

## 3️⃣ Kyun zaroori hai? (Optimal kyun hai?)

**SJF average waiting time ko minimize karta hai** (jab saare processes saath mein available hon).

**Intuition (2 jobs, lambai a < b):**
- Order (a, b): b ko a ka wait = **a**. Total waiting = 0 + a = **a**
- Order (b, a): a ko b ka wait = **b**. Total waiting = 0 + b = **b**
- a < b, isliye **chhota pehle** karne se total waiting kam. Ye argument kisi bhi adjacent pair par lagta hai.

Kyunki **TAT = WT + BT** aur ΣBT fixed hai, **avg TAT bhi minimum** hota hai.

## 4️⃣ Kaise kaam karta hai?

1. Jab CPU free ho, **ready queue** (jo AT ≤ current time) dekho.
2. **Sabse chhota BT** wala chuno (tie ho to pehle aaya).
3. Use **poora chalao**.
4. Repeat.

| ✅ Fayde | ❌ Nuksaan |
|---|---|
| **Minimum average waiting time** (simultaneous arrival mein provably optimal) | **Next burst ka pata nahi** hota, sirf predict kar sakte hain |
| Throughput achha | **Starvation**: lambe jobs ko CPU shayad kabhi na mile (chhote aate rahein) |
| Convoy effect nahi | Interactive systems ke liye nahi (non-preemptive) |

### ✏️ Solved Example 1 (classic): sab AT = 0

**Q.** P1 (BT=6), P2 (BT=8), P3 (BT=7), P4 (BT=3), sab **AT=0**. SJF. Avg WT? FCFS se compare karo.

**SJF order:** BT ke hisaab se P4 (3) → P1 (6) → P3 (7) → P2 (8)

```
 | P4 |   P1   |    P3    |     P2     |
 0    3        9          16           24
```

| Process | AT | BT | CT | TAT | WT = TAT − BT |
|---|---|---|---|---|---|
| P1 | 0 | 6 | 9 | 9 | 9 − 6 = **3** |
| P2 | 0 | 8 | 24 | 24 | 24 − 8 = **16** |
| P3 | 0 | 7 | 16 | 16 | 16 − 7 = **9** |
| P4 | 0 | 3 | 3 | 3 | 3 − 3 = **0** |

- **Avg WT** = (3 + 16 + 9 + 0) / 4 = 28 / 4 = **7**
- **Avg TAT** = (9 + 24 + 16 + 3) / 4 = 52 / 4 = **13**

**FCFS (order P1, P2, P3, P4) ke saath compare:**
```
 |   P1   |     P2     |    P3    | P4 |
 0        6            14         21   24
```
WT: P1 = 0, P2 = 6, P3 = 14, P4 = 21 ⇒ Avg WT = 41 / 4 = **10.25** (SJF = **7**, behtar ✅)

### ✏️ Solved Example 2: Different arrival times (non-preemptive)

**Q.** P1 (AT=0, BT=5), P2 (AT=1, BT=3), P3 (AT=2, BT=8), P4 (AT=3, BT=6). Non-preemptive SJF. *(Same data jo FCFS Example 2 mein tha, taaki compare kar sako.)*

**Step-by-step (har decision point par ready queue dekho):**

| Time | Kya hua | Ready queue (BT) | Chuna |
|---|---|---|---|
| 0 | Sirf P1 aaya | P1(5) | **P1**, 0 se 5 tak poora chalega |
| 5 | P1 khatam. Ab tak P2, P3, P4 aa chuke | P2(3), P3(8), P4(6) | **P2** (sabse chhota), 5 se 8 |
| 8 | P2 khatam | P3(8), P4(6) | **P4** (6 < 8), 8 se 14 |
| 14 | P4 khatam | P3(8) | **P3**, 14 se 22 |

**Gantt:**
```
 |   P1    |  P2  |     P4     |       P3        |
 0         5      8            14                22
```

| Process | AT | BT | CT | TAT = CT − AT | WT = TAT − BT | RT = start − AT |
|---|---|---|---|---|---|---|
| P1 | 0 | 5 | 5 | 5 | 0 | 0 |
| P2 | 1 | 3 | 8 | 7 | 4 | 5 − 1 = 4 |
| P3 | 2 | 8 | 22 | 20 | 12 | 14 − 2 = 12 |
| P4 | 3 | 6 | 14 | 11 | 5 | 8 − 3 = 5 |

- **Avg TAT** = (5 + 7 + 20 + 11) / 4 = 43 / 4 = **10.75**
- **Avg WT** = (0 + 4 + 12 + 5) / 4 = 21 / 4 = **5.25**
- Check: FCFS ka avg WT tha **5.75**, SJF ka **5.25** ✅ (behtar). ΣBT = 22 = total time ✅

> ⚠️ **Dhyan:** P1 ko shuru mein sirf wahi available tha, to wo chal gaya. SJF non-preemptive mein jab tak P1 chalta hai, chhoti jobs wait karti hain.

### 🔮 SJF ki asli problem: Next CPU burst kaise pata chale?

OS ko **actual next burst** nahi pata. Isliye **pichle bursts se predict** karte hain, **exponential averaging** se:

```
   τ(n+1) = α · t(n) + (1 − α) · τ(n)

   t(n)   = n-th CPU burst ka ACTUAL (asli) length
   τ(n)   = n-th burst ka PREDICTED value (pichli prediction)
   τ(n+1) = AGLE burst ki prediction
   α      = weight, 0 ≤ α ≤ 1   (aksar α = 1/2)
```

- **α = 0** ⇒ τ(n+1) = τ(n): recent actual burst ko ignore karo (prediction badalti hi nahi).
- **α = 1** ⇒ τ(n+1) = t(n): sirf **last actual burst** maano.
- **α = 1/2** ⇒ recent aur past history ka **barabar weight**.

### ✏️ Solved Example 3: Exponential averaging

**Q.** α = 0.5, τ0 = 10. Actual bursts: t0 = 6, t1 = 4, t2 = 6, t3 = 4, t4 = 13, t5 = 13, t6 = 13. Predictions nikalo.

- τ1 = 0.5 × 6 + 0.5 × 10 = 3 + 5 = **8**
- τ2 = 0.5 × 4 + 0.5 × 8 = 2 + 4 = **6**
- τ3 = 0.5 × 6 + 0.5 × 6 = 3 + 3 = **6**
- τ4 = 0.5 × 4 + 0.5 × 6 = 2 + 3 = **5**
- τ5 = 0.5 × 13 + 0.5 × 5 = 6.5 + 2.5 = **9**
- τ6 = 0.5 × 13 + 0.5 × 9 = 6.5 + 4.5 = **11**
- τ7 = 0.5 × 13 + 0.5 × 11 = 6.5 + 5.5 = **12**

Sequence: 10, 8, 6, 6, 5, 9, 11, 12. Jaise-jaise actual burst 13 aata raha, prediction 13 ke paas **converge** karti gayi ✅

## ❌ Common mistakes & confusions (4.3)

- **"SJF practical mein use hota hai"** ❌. Burst ka exact pata nahi hota, isliye pure SJF sirf theory/batch mein ya prediction ke saath.
- **"SJF hamesha optimal hai"**: avg waiting time ke liye **optimal tab hai jab saare processes saath available hon** (ya preemptive SRTF ke saath). Different arrivals mein non-preemptive SJF bhi optimal nahi hota.
- **"SJF mein starvation nahi hota"** ❌. Hota hai. Lambe jobs ko chance nahi milta agar chhote aate rahein. (Solution: **aging**, Part B.)
- Burst **barabar** ho to FCFS se tie-break karo.

---

# 4.4 SRTF (Shortest Remaining Time First)

## 1️⃣ Ye kya hai?

**SRTF** = **SJF ka preemptive version**. Jab bhi koi **naya process aata hai**, uske burst ko **running process ke bachey hue time (remaining time)** se compare karte hain. Agar naye ka burst **chhota** ho to running process ko **preempt** karke naye ko CPU de dete hain.

Decision lete hain: **har naye process ke aane par** aur **process complete hone par**.

## 2️⃣ Analogy: Doctor ka clinic 🩺

Doctor ek lambe check-up mein hai. Ek naya patient aata hai jisse sirf **1 minute ka kaam** (injection) hai. Doctor lambe patient ko rok ke pehle injection de deta hai, phir wapas aata hai. Ye total waiting time ko kam karta hai.

## 3️⃣ Kyun zaroori hai?

SRTF **minimum average waiting time** deta hai (preemptive algorithms mein **optimal**), aur chhote jobs ko **bahut jaldi** CPU milta hai. Isliye **response time** bhi achha.

## 4️⃣ Kaise kaam karta hai?

1. **Har time** (naye arrival ya completion par) ready queue mein sabka **remaining time** dekho.
2. **Sabse kam remaining** wale ko CPU do.
3. Naya process aaye aur uska burst **running ke remaining se kam** ho to **preempt**.
4. **Barabar** ho to preempt **nahi** (running chalta rahe, extra context switch bachta hai).

| ✅ Fayde | ❌ Nuksaan |
|---|---|
| **Optimal avg waiting time** | **Starvation** (lambe jobs) |
| Chhote jobs jaldi, **achha response** | **Burst predict** karna padta hai |
| | **Zyada context switches** (overhead) |
| | Remaining time ka **hisaab rakhna** padta hai |

### ✏️ Solved Example 1 (classic): SRTF

**Q.** P1 (AT=0, BT=8), P2 (AT=1, BT=4), P3 (AT=2, BT=9), P4 (AT=3, BT=5). SRTF.

**Step-by-step event table:**

| Time | Event | Remaining times | Decision |
|---|---|---|---|
| 0 | P1 aaya | P1=8 | P1 chalta hai |
| 1 | P2 aaya (BT=4). P1 remaining = 7 | P1=7, P2=4 | **4 < 7** ⇒ **P1 preempt**, P2 chalta hai |
| 2 | P3 aaya (BT=9). P2 remaining = 3 | P1=7, P2=3, P3=9 | P2 (3) sabse kam, **chalta rahe** |
| 3 | P4 aaya (BT=5). P2 remaining = 2 | P1=7, P2=2, P3=9, P4=5 | P2 (2) sabse kam, chalta rahe |
| 5 | **P2 khatam** | P1=7, P3=9, P4=5 | **P4** (5) sabse kam, chalta hai |
| 10 | **P4 khatam** | P1=7, P3=9 | **P1** (7), chalta hai |
| 17 | **P1 khatam** | P3=9 | **P3**, chalta hai |
| 26 | **P3 khatam** | | |

**Gantt:**
```
 | P1 |   P2   |     P4      |       P1        |         P3          |
 0    1        5             10                17                    26
```

| Process | AT | BT | CT | TAT = CT − AT | WT = TAT − BT | RT = first CPU − AT |
|---|---|---|---|---|---|---|
| P1 | 0 | 8 | 17 | 17 − 0 = 17 | 17 − 8 = **9** | 0 − 0 = **0** |
| P2 | 1 | 4 | 5 | 5 − 1 = 4 | 4 − 4 = **0** | 1 − 1 = **0** |
| P3 | 2 | 9 | 26 | 26 − 2 = 24 | 24 − 9 = **15** | 17 − 2 = **15** |
| P4 | 3 | 5 | 10 | 10 − 3 = 7 | 7 − 5 = **2** | 5 − 3 = **2** |

- **Avg TAT** = (17 + 4 + 24 + 7) / 4 = 52 / 4 = **13**
- **Avg WT** = (9 + 0 + 15 + 2) / 4 = 26 / 4 = **6.5**
- **Avg RT** = (0 + 0 + 15 + 2) / 4 = 17 / 4 = **4.25**
- Check: ΣBT = 8 + 4 + 9 + 5 = 26 = total time ✅

**Isi data par 3 algorithms ka comparison (sab maine simulate karke verify kiye):**

| Algorithm | Avg WT | Avg TAT |
|---|---|---|
| FCFS | **8.75** | 15.25 |
| SJF (non-preemptive) | **7.75** | 14.25 |
| **SRTF (preemptive)** | **6.5** ✅ best | 13.00 |

*(FCFS: P1 0–8, P2 8–12, P3 12–21, P4 21–26, to WT = 0, 7, 10, 18. SJF: P1 0–8, P2 8–12, P4 12–17, P3 17–26, to WT = 0, 7, 15, 9.)*

### ✏️ Solved Example 2: Multiple preemptions

**Q.** P1 (AT=0, BT=7), P2 (AT=2, BT=4), P3 (AT=4, BT=1), P4 (AT=5, BT=4). SRTF.

| Time | Event | Remaining | Decision |
|---|---|---|---|
| 0 | P1 chalta hai | P1=7 | P1 |
| 2 | P2 aaya (4). P1 remaining = 5 | P1=5, P2=4 | **4 < 5** ⇒ P1 preempt, **P2** |
| 4 | P3 aaya (1). P2 remaining = 2 | P1=5, P2=2, P3=1 | **1 < 2** ⇒ P2 preempt, **P3** |
| 5 | **P3 khatam**. P4 aaya (4) | P1=5, P2=2, P4=4 | **P2** (2) sabse kam |
| 7 | **P2 khatam** | P1=5, P4=4 | **P4** (4 < 5) |
| 11 | **P4 khatam** | P1=5 | **P1** |
| 16 | **P1 khatam** | | |

**Gantt:**
```
 |  P1  |  P2  | P3 |  P2  |     P4     |      P1       |
 0      2      4    5      7            11              16
```

| Process | AT | BT | CT | TAT | WT | RT |
|---|---|---|---|---|---|---|
| P1 | 0 | 7 | 16 | 16 | 16 − 7 = **9** | 0 |
| P2 | 2 | 4 | 7 | 5 | 5 − 4 = **1** | 2 − 2 = **0** |
| P3 | 4 | 1 | 5 | 1 | 1 − 1 = **0** | 4 − 4 = **0** |
| P4 | 5 | 4 | 11 | 6 | 6 − 4 = **2** | 7 − 5 = **2** |

- **Avg TAT** = (16 + 5 + 1 + 6) / 4 = 28 / 4 = **7**
- **Avg WT** = (9 + 1 + 0 + 2) / 4 = 12 / 4 = **3**
- **Avg RT** = (0 + 0 + 0 + 2) / 4 = **0.5**
- Check: ΣBT = 7 + 4 + 1 + 4 = 16 = total time ✅

> 💡 Dekho: **P2 ko do baar CPU mila** (2 se 4, phir 5 se 7). Iska WT = (4 − 2) + (5 − 4) wait ke total = 1 ✅ (preemptive mein WT = total ready-queue time, aur formula se: TAT − BT = 5 − 4 = 1).

## ❌ Common mistakes & confusions (4.4)

- **SRTF mein process ka poora BT compare karna.** Compare **remaining time** karo.
- **Barabar remaining par preempt kar dena** ❌ (convention: preempt nahi).
- **Response time = completion − arrival** ❌. RT = **pehli baar** CPU milne tak.
- **SRTF aur SJF same** ❌. SJF non-preemptive hai, SRTF preemptive.
- **WT = CT − AT − BT** hi use karo, preemptive mein bhi sahi hai (jab I/O nahi). Gantt se "total gaps" jodna error-prone hai.

---

# 4.5 Comparison aur Python Simulator

## Comparison table (⭐)

| | **FCFS** | **SJF (non-preemptive)** | **SRTF (preemptive)** |
|---|---|---|---|
| Selection | Jo pehle aaya | Sabse chhota **next burst** | Sabse kam **remaining time** |
| Preemptive? | ❌ | ❌ | ✅ |
| Avg waiting time | Aksar zyada | **Kam** (simultaneous arrival mein optimal) | **Sabse kam** (optimal) |
| Starvation | ❌ Nahi | ✅ Lambe jobs ka | ✅ Lambe jobs ka |
| Convoy effect | ✅ Haan | ❌ Nahi (kam) | ❌ Nahi |
| Burst ka knowledge | Nahi chahiye | **Chahiye (predict)** | **Chahiye (predict)** |
| Context switches | Kam | Kam | **Zyada** |
| Implementation | Sabse simple (FIFO) | Medium | Complex |
| Response time | Kharab | Medium | **Achha** (chhote jobs ke liye) |
| Best for | Simple batch | Batch (predictable) | Jab chhote jobs ko tez response chahiye |

## 💻 Python simulator (FCFS, SJF, SRTF)

*(Part B mein isme Priority aur Round Robin bhi judenge. Is code se aap apne numericals verify kar sakte ho.)*

```python
# sched_sim.py -- FCFS, SJF (non-preemptive) aur SRTF (preemptive SJF) simulator
# Run: python3 sched_sim.py

def simulate(procs, policy):
    """procs  : list of (name, arrival_time, burst_time)
       policy : 'FCFS' | 'SJF' | 'SRTF'
       return : (gantt, metrics)   gantt = [(name, start, end), ...]"""
    arrival   = {p: a for p, a, b in procs}
    burst     = {p: b for p, a, b in procs}
    remaining = dict(burst)
    first, completion = {}, {}
    time, gantt = 0, []

    def pick(ready):                       # tie-break: chhota key, phir pehle aaya, phir naam
        if policy == "FCFS": key = lambda p: (arrival[p], p)
        elif policy == "SJF": key = lambda p: (burst[p], arrival[p], p)
        else:                 key = lambda p: (remaining[p], arrival[p], p)
        return min(ready, key=key)

    while len(completion) < len(procs):
        ready = [p for p in remaining if remaining[p] > 0 and arrival[p] <= time]
        if not ready:                      # CPU idle: agle arrival tak
            nxt = min(arrival[p] for p in remaining if remaining[p] > 0)
            gantt.append(("idle", time, nxt)); time = nxt
            continue
        p = pick(ready)
        first.setdefault(p, time)
        if policy == "SRTF":               # agle arrival tak chalao, tab dobara decide
            future = [arrival[q] for q in remaining if arrival[q] > time]
            run = min(remaining[p], (min(future) - time) if future else remaining[p])
        else:
            run = remaining[p]             # non-preemptive: poora burst
        if gantt and gantt[-1][0] == p and gantt[-1][2] == time:
            gantt[-1] = (p, gantt[-1][1], time + run)      # same process aage badha
        else:
            gantt.append((p, time, time + run))
        time += run
        remaining[p] -= run
        if remaining[p] == 0:
            completion[p] = time

    rows = {}
    for p, a, b in procs:
        ct  = completion[p]
        tat = ct - a
        rows[p] = dict(AT=a, BT=b, CT=ct, TAT=tat, WT=tat - b, RT=first[p] - a)
    return gantt, rows

def show(title, procs, policy):
    gantt, rows = simulate(procs, policy)
    print(f"\n=== {title} ({policy}) ===")
    print("Gantt :", " ".join(f"{p}[{s}-{e}]" for p, s, e in gantt))
    print("Proc  AT  BT  CT  TAT  WT  RT")
    for p in rows:
        r = rows[p]
        print(f"{p:<5} {r['AT']:>2}  {r['BT']:>2}  {r['CT']:>2}  {r['TAT']:>3}  {r['WT']:>2}  {r['RT']:>2}")
    n = len(rows)
    avg = lambda k: sum(r[k] for r in rows.values()) / n
    total = max(e for _, _, e in gantt)
    busy  = sum(e - s for p, s, e in gantt if p != "idle")
    print(f"Avg TAT = {avg('TAT'):.2f} | Avg WT = {avg('WT'):.2f} | Avg RT = {avg('RT'):.2f}")
    print(f"CPU utilization = {busy}/{total} = {100*busy/total:.2f}% | Throughput = {n}/{total} = {n/total:.3f} proc/unit")
    return rows

if __name__ == "__main__":
    show("SRTF Example 2", [("P1",0,7),("P2",2,4),("P3",4,1),("P4",5,4)], "SRTF")
```

**Output (test kiya hua):**

```
=== SRTF Example 2 (SRTF) ===
Gantt : P1[0-2] P2[2-4] P3[4-5] P2[5-7] P4[7-11] P1[11-16]
Proc  AT  BT  CT  TAT  WT  RT
P1     0   7  16   16   9   0
P2     2   4   7    5   1   0
P3     4   1   5    1   0   0
P4     5   4  11    6   2   2
Avg TAT = 7.00 | Avg WT = 3.00 | Avg RT = 0.50
CPU utilization = 16/16 = 100.00% | Throughput = 4/16 = 0.250 proc/unit
```

Ye bilkul hamare haath se nikale **SRTF Example 2** se match karta hai ✅ (Gantt, WT = 9, 1, 0, 2, avg 3). Isi simulator se Example 1 se 3 aur sab practice problems (neeche) verify kiye gaye hain. Apna data daalke try karo: `show("Mera test", [("P1",0,5),("P2",1,3)], "SJF")`.

---

# 📝 Practice Problems (answers ke saath)

**Data A:** P1 (AT=0, BT=6), P2 (AT=1, BT=3), P3 (AT=2, BT=1), P4 (AT=3, BT=4)

1. **FCFS** par Data A: Gantt, avg TAT aur avg WT.
2. **SJF (non-preemptive)** par Data A: Gantt, avg TAT aur avg WT.
3. **SRTF** par Data A: Gantt, avg TAT, avg WT aur avg RT.
4. FCFS: P1 (AT=0, BT=3), P2 (AT=7, BT=2), P3 (AT=8, BT=4). Gantt, CPU utilization, throughput aur avg TAT.
5. Exponential averaging: α = 0.5, τ0 = 20, actual bursts t0 = 10, t1 = 12, t2 = 15. τ3 kya hoga?
6. P1 (AT=0, BT=50), P2, P3, P4 (teeno AT=1, BT=5). **FCFS** aur **SRTF** ka avg WT compare karo. *(Tie mein order P2, P3, P4.)*

### ✅ Answers

**1. FCFS (Data A):**
```
 |     P1      |  P2  |P3|    P4    |
 0             6      9  10         14
```
CT: P1 = 6, P2 = 9, P3 = 10, P4 = 14.
TAT: 6, 8, 8, 11 ⇒ **Avg TAT = 33 / 4 = 8.25**
WT: 0, 5, 7, 7 ⇒ **Avg WT = 19 / 4 = 4.75**

**2. SJF (Data A):** time 0 par sirf P1. P1 0–6. Time 6 par ready: P2(3), P3(1), P4(4) ⇒ P3 pehle (6–7), phir P2 (7–10), phir P4 (10–14).
```
 |     P1      |P3|  P2  |    P4    |
 0             6  7      10         14
```
CT: P1 = 6, P3 = 7, P2 = 10, P4 = 14.
TAT: P1 = 6, P2 = 9, P3 = 5, P4 = 11 ⇒ **Avg TAT = 31 / 4 = 7.75**
WT: P1 = 0, P2 = 6, P3 = 4, P4 = 7 ⇒ **Avg WT = 17 / 4 = 4.25**

**3. SRTF (Data A):**

| Time | Event | Decision |
|---|---|---|
| 0 | P1 (6) | P1 chalta hai |
| 1 | P2 (3) aaya, P1 remaining = 5 | 3 < 5 ⇒ **P2** |
| 2 | P3 (1) aaya, P2 remaining = 2 | 1 < 2 ⇒ **P3** |
| 3 | P3 khatam. P4 (4) aaya. P1 rem = 5, P2 rem = 2 | **P2** (2) |
| 5 | P2 khatam. P1 rem = 5, P4 = 4 | **P4** (4 < 5) |
| 9 | P4 khatam | **P1** (5) |
| 14 | P1 khatam | |

```
 |P1|P2|P3|  P2  |    P4    |      P1       |
 0  1  2  3      5          9               14
```
CT: P1 = 14, P2 = 5, P3 = 3, P4 = 9.
TAT: 14, 4, 1, 6 ⇒ **Avg TAT = 25 / 4 = 6.25**
WT: P1 = 14 − 6 = 8, P2 = 4 − 3 = 1, P3 = 1 − 1 = 0, P4 = 6 − 4 = 2 ⇒ **Avg WT = 11 / 4 = 2.75**
RT: P1 = 0, P2 = 1 − 1 = 0, P3 = 2 − 2 = 0, P4 = 5 − 3 = 2 ⇒ **Avg RT = 2 / 4 = 0.5**

*(Comparison: avg WT FCFS 4.75 → SJF 4.25 → SRTF 2.75 ✅)*

**4. FCFS with idle:**
```
 |   P1   |   idle   | P2 |    P3    |
 0        3          7    9          13
```
CT: P1 = 3, P2 = 9, P3 = 13.
TAT: 3, 2, 5 ⇒ **Avg TAT = 10 / 3 = 3.33**
CPU utilization = busy / total = (3 + 2 + 4) / 13 = 9 / 13 = **69.23%**
Throughput = 3 / 13 = **0.231 processes/unit**

**5. Exponential averaging:**
τ1 = 0.5 × 10 + 0.5 × 20 = 15
τ2 = 0.5 × 12 + 0.5 × 15 = 13.5
τ3 = 0.5 × 15 + 0.5 × 13.5 = **14.25**

**6. Convoy effect:**
**FCFS:** P1 0–50, P2 50–55, P3 55–60, P4 60–65.
WT: P1 = 0, P2 = 50 − 1 = 49, P3 = 55 − 1 = 54, P4 = 60 − 1 = 59 ⇒ **Avg WT = 162 / 4 = 40.5**
**SRTF:** P1 0–1 (remaining 49). Time 1 par P2, P3, P4 (5 each) aaye, 5 < 49 ⇒ P1 preempt. P2 1–6, P3 6–11, P4 11–16, phir P1 16–65.
WT: P2 = 0, P3 = 5, P4 = 10, P1 = 16 − 1 = 15 (P1 ka total wait: 1 se 16 tak) ⇒ **Avg WT = 30 / 4 = 7.5**
*(Checks: FCFS ka WT = TAT − BT: P2 = 54 − 5 = 49 ✅. SRTF: P1 CT = 65, TAT = 65, WT = 65 − 50 = 15 ✅)*
👉 **40.5 vs 7.5**: SRTF ne convoy effect khatam kar diya.

---

# 🎤 Interview Corner (Part A)

🔥 = very frequently asked   ⭐ = sometimes asked

**Q1 🔥 CPU scheduling kya hai aur kyun zaroori hai?**
> "CPU scheduling ready queue ke processes mein se decide karta hai ki CPU kise milega. Isse CPU utilization aur throughput badhta hai, aur waiting, turnaround aur response time kam hote hain. Ye short-term scheduler karta hai aur dispatcher CPU deta hai."

**Q2 🔥 Scheduling criteria kya hain?**
> "CPU utilization aur throughput maximize karne hain, aur turnaround time, waiting time aur response time minimize karne hain."

**Q3 🔥 Preemptive aur non-preemptive scheduling mein fark?**
> "Non-preemptive mein process CPU lene ke baad khud chhodta hai, jaise FCFS ya SJF. Preemptive mein OS beech mein CPU chheen sakta hai, jaise SRTF ya Round Robin. Preemptive mein response behtar hota hai par context switch overhead aur race conditions ka risk badhta hai."

**Q4 🔥 Turnaround, waiting aur response time ki formula batao. Waiting aur response time mein kya fark hai?**
> "TAT equals completion minus arrival. Waiting time equals TAT minus burst time. Response time equals pehli baar CPU milne ka time minus arrival. Response time sirf pehle CPU tak ka wait hai, waiting time ready queue ka poora wait. Non-preemptive mein dono barabar hote hain, preemptive mein response time chhota ya barabar hota hai."

**Q5 🔥 FCFS ke fayde, nuksaan aur convoy effect?**
> "FCFS simple hai aur starvation-free hai. Par average waiting time zyada ho sakta hai. Convoy effect mein ek lamba CPU-bound process CPU pakad leta hai aur chhote I/O-bound processes uske peeche wait karte hain, jisse CPU aur I/O devices dono ka utilization girta hai."

**Q6 🔥 SJF optimal kyun hai? Iski problem kya hai?**
> "SJF chhote jobs pehle chalata hai, isliye average waiting time minimum hota hai jab saare processes saath available hon. Problem ye hai ki next CPU burst pehle se pata nahi hota, use exponential averaging se predict karna padta hai, aur lambe jobs ka starvation ho sakta hai."

**Q7 🔥 SJF aur SRTF mein fark?**
> "SJF non-preemptive hai: process CPU lene ke baad poora burst chalata hai. SRTF preemptive hai: naya process aaye aur uska burst running process ke remaining time se chhota ho to running process preempt ho jaata hai. SRTF mein average waiting time aur kam hota hai par context switches zyada hote hain."

**Q8 ⭐ Next CPU burst ka prediction kaise karte hain?**
> "Exponential averaging se: next prediction equals alpha times last actual burst plus 1 minus alpha times last prediction. Alpha half rakhte hain to recent aur past barabar weight paate hain."

**Q9 ⭐ SJF mein starvation kyun hota hai aur kaise rokte hain?**
> "Agar chhote jobs lagataar aate rahein to lamba job kabhi nahi chalega. Iska solution aging hai: jo process lambe time se wait kar raha hai uski priority dheere dheere badhate hain."

**Q10 ⭐ CPU burst aur I/O burst kya hote hain?**
> "Process CPU burst aur I/O burst ke cycle mein chalta hai. CPU burst lagataar computation ka time hai, I/O burst I/O ke wait ka time. I/O-bound processes ke chhote aur kai CPU bursts hote hain, CPU-bound ke lambe aur kam."

**Q11 ⭐ Scheduling decisions kab liye jaate hain?**
> "Chaar situations mein: process running se waiting mein jaaye, running se ready mein (interrupt), waiting se ready mein (I/O complete), aur jab process terminate ho. Pehli aur aakhri mein scheduling forced hai, isliye non-preemptive. Baaki do mein choice hai, to preemptive."

**Q12 ⭐ Batch aur interactive systems ke liye kaun sa algorithm suitable hai?**
> "Batch systems mein FCFS ya SJF theek hain kyunki interaction nahi hai. Interactive ya time-sharing systems mein preemptive algorithms jaise Round Robin ya SRTF aur multilevel queues chahiye taaki response time achha rahe."

### 🪤 Cross-question traps

**Trap 1:** *"SJF optimal hai to har OS use kyun nahi karta?"*
→ Kyunki **next burst ka pata nahi** hota (sirf predict kar sakte hain), aur **starvation** ka khatra hai.

**Trap 2:** *"SJF average waiting time minimize karta hai. Kya average turnaround time bhi?"*
→ **Haan**, kyunki TAT = WT + BT aur saare BT ka sum fixed hai. Par **response time** ke liye SJF ki guarantee nahi.

**Trap 3:** *"Kya FCFS preemptive ho sakta hai?"*
→ **Nahi**, FCFS by definition non-preemptive hai. Agar time slice daalo to wo Round Robin ban jaata hai.

**Trap 4:** *"SJF mein arrival times alag hon to bhi optimal hota hai?"*
→ **Nahi hamesha.** Non-preemptive SJF tab optimal hai jab saare processes ek saath available hon. Alag arrivals mein preemptive SRTF optimal hai.

---

# 📝 MCQ Practice (Part A)

**Q1.** Niche mein se kaun sa scheduling algorithm by nature non-preemptive hai?
(A) SRTF  (B) Round Robin  (C) FCFS  (D) Preemptive Priority
**Ans: (C)**

**Q2.** Convoy effect kis algorithm mein hota hai?
(A) SRTF  (B) FCFS  (C) Round Robin  (D) MLFQ
**Ans: (B)**: Lamba CPU-bound process peeche ke chhote processes ko rok deta hai.

**Q3.** Waiting time ka formula kya hai (I/O nahi)?
(A) CT − AT  (B) TAT − BT  (C) CT − BT  (D) BT − AT
**Ans: (B)**

**Q4.** Turnaround time kya hota hai?
(A) Pehli baar CPU milne tak ka time  (B) Completion time minus arrival time  (C) Sirf CPU par bitaya time  (D) Ready queue mein wait
**Ans: (B)**

**Q5.** Kaun sa algorithm average waiting time minimize karta hai (preemptive algorithms mein)?
(A) FCFS  (B) SJF  (C) SRTF  (D) Round Robin
**Ans: (C)**: SRTF preemptive hai aur optimal hai.

**Q6.** SJF/SRTF mein kaun si problem ho sakti hai?
(A) Convoy effect  (B) Starvation of long processes  (C) Deadlock  (D) Priority inversion
**Ans: (B)**

**Q7.** Processes P1 (BT=24), P2 (BT=3), P3 (BT=3), sab AT=0, FCFS order P1, P2, P3. Average waiting time?
(A) 3  (B) 13  (C) 17  (D) 27
**Ans: (C)**: WT = 0, 24, 27 ⇒ 51 / 3 = 17.

**Q8.** Upar wale hi processes ko SJF se chalao to average waiting time?
(A) 3  (B) 13  (C) 17  (D) 27
**Ans: (A)**: Order P2, P3, P1 ⇒ WT = 0, 3, 6 ⇒ 9 / 3 = 3.

**Q9.** Response time kya hota hai?
(A) Completion minus arrival  (B) Pehli baar CPU milne ka time minus arrival  (C) Total waiting time  (D) Burst time
**Ans: (B)**

**Q10.** Exponential averaging mein α = 1 ho to next prediction?
(A) Pichli prediction ke barabar  (B) Last actual burst ke barabar  (C) 0  (D) Average of all bursts
**Ans: (B)**: τ(n+1) = 1 × t(n) + 0 × τ(n) = t(n).

**Q11.** P1 (AT=0, BT=5), P2 (AT=2, BT=3). SRTF mein P1 ka kya hoga time 2 par?
(A) P1 chalta rahega  (B) P1 preempt hoga, kyunki P2 (3) < P1 ka remaining (3)  (C) P1 preempt nahi hoga, kyunki remaining barabar hai (3 = 3)  (D) P2 reject hoga
**Ans: (C)**: Time 2 par P1 ka remaining = 3, P2 ka BT = 3. Barabar hai, convention ke hisaab se preempt nahi.

**Q12.** CPU: P1 (AT=0, BT=2), P2 (AT=5, BT=3). FCFS mein CPU utilization?
(A) 100%  (B) 62.5%  (C) 71.4%  (D) 50%
**Ans: (B)**: P1 0–2, idle 2–5, P2 5–8. Busy = 5, total = 8 ⇒ 5 / 8 = 62.5%.

---

# ⚡ Quick Revision Cheat-sheet (Part A)

- **Formulas:** **TAT = CT − AT**, **WT = TAT − BT**, **RT = first CPU − AT**. CPU util = busy/total × 100. Throughput = processes/total time. Non-preemptive: RT = WT. Idle gap Gantt mein dikhao.
- **Criteria:** Maximize CPU utilization, throughput. Minimize TAT, WT, RT.
- **Preemptive** (SRTF, RR, preemptive priority) vs **Non-preemptive** (FCFS, SJF, non-preemptive priority). Decisions 1 (Running → Waiting) aur 4 (terminate) forced.
- **FCFS:** FIFO, non-preemptive, simple, no starvation, **convoy effect**, avg WT aksar zyada. Classic: (24, 3, 3) ⇒ avg WT **17**, order (3, 3, 24) ⇒ **3**.
- **SJF:** chhota next burst pehle, non-preemptive, **min avg WT** (simultaneous arrival), problem: burst predict + **starvation**. Prediction: **τ(n+1) = α·t(n) + (1−α)·τ(n)**.
- **SRTF:** preemptive SJF, **remaining time** compare, naya process ka burst **strictly kam** ho to preempt, **optimal avg WT**, zyada context switches, starvation.
- **Classic data (P1:0/8, P2:1/4, P3:2/9, P4:3/5):** avg WT FCFS **8.75**, SJF **7.75**, SRTF **6.5**.
- **Numerical tips:** Gantt pehle, CT Gantt se, phir TAT/WT/RT, aakhir mein **ΣBT = total busy time** se check karo.

---

## ➡️ Next: Section 4, Part B

**Priority Scheduling (preemptive + non-preemptive, aging), Round Robin (time quantum effect), Multilevel Queue, Multilevel Feedback Queue, starvation, solved numericals with Gantt charts, aur ek bada mixed practice set. Simulator mein Priority aur RR bhi judenge.**

Ready ho to **"next"** bolo. 🚀
