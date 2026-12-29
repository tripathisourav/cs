# 📘 Operating Systems — Section 1: Introduction to OS (Part A)

> **Is part mein (Part A):**
> 1.1 Operating System kya hai? (goals, functions)
> 1.2 Types of OS (Batch, Multiprogramming, Multitasking, Time-sharing, Real-time, Distributed, Embedded)
> 1.3 Kernel vs OS, User mode vs Kernel mode
>
> **Next part (Part B):** System calls, Interrupts & Traps, Monolithic vs Microkernel vs Layered, Booting process, Shell, BIOS/UEFI

---

## 📑 Index

1. [1.1 Operating System kya hai?](#11-operating-system-os-kya-hai)
2. [1.2 Types of Operating Systems](#12-types-of-operating-systems)
3. [1.3 Kernel vs OS aur User Mode vs Kernel Mode](#13-kernel-vs-os-aur-user-mode-vs-kernel-mode)
4. [Interview Corner](#-interview-corner-part-a)
5. [MCQ Practice](#-mcq-practice-part-a)
6. [Quick Revision Cheat-sheet](#-quick-revision-cheat-sheet-part-a)

---

# 1.1 Operating System (OS) kya hai?

## 1️⃣ Ye kya hai?

**Operating System (OS)** ek **system software** hai jo computer **hardware** aur **user/application programs** ke beech **middleman** ka kaam karta hai.

- Ye CPU, memory (RAM), disk, keyboard, mouse, printer jaise saare **resources ko manage** karta hai.
- Ye programs ko **chalata aur control** karta hai.
- Ye user ko ek **easy interface** deta hai (GUI ya command line).

> 📝 **Exam ke liye one-liner:** *"OS ek system software hai jo hardware resources ko manage karta hai aur users/applications ko hardware use karne ke liye convenient aur efficient environment provide karta hai."*

**System software vs Application software (quick clarity):**

| | System Software | Application Software |
|---|---|---|
| Kaam | Computer ko chalane aur manage karne ka | User ka specific kaam karna |
| Example | OS, compiler, linker, device drivers | Chrome, MS Word, VS Code, WhatsApp |
| Hardware se kitna close | Bahut close | Door (OS ke through baat karta hai) |

---

## 2️⃣ Real-life analogy: Restaurant ka Manager 🍽️

| Restaurant mein | Computer mein |
|---|---|
| Customers (log jo khana order karte hain) | **Users** |
| Customers ke orders | **Application programs** (Chrome, VS Code...) |
| Kitchen (chef, gas, fridge, bartan) | **Hardware** (CPU, RAM, Disk, I/O devices) |
| **Restaurant Manager** | **Operating System** |

Manager kya karta hai?

- Orders ko sahi sequence mein kitchen bhejta hai → **scheduling**
- Ek table ka order doosre se mix na ho → **protection**
- Chef khaali na baithe, kaam chalta rahe → **CPU utilization**
- Gas, fridge sab ko fairly mile → **resource allocation**
- Customer seedha kitchen mein ghus ke kuch na kare → **security / user-kernel separation**
- Customer ko menu card deta hai, kitchen ke andar ki complexity nahi dikhata → **abstraction / user interface**

---

## 3️⃣ Kyun zaroori hai? (OS na ho to kya hoga?)

Socho bina OS ke computer (isse **bare machine** kehte hain):

1. Har programmer ko **hardware ki detail khud handle** karni padegi: disk ka konsa sector, keyboard ka konsa port. Ek simple "file save" ke liye hazaaron lines likhni padengi.
2. Ek time par **sirf ek program** chal payega, aur I/O ke time CPU khaali baitha rahega.
3. Ek program doosre ki **memory overwrite** kar sakta hai (koi protection nahi).
4. Do programs ek saath printer ko data bhejein to **output mix** ho jayega.
5. Naya hardware aaya to **har program dobara likhna** padega.

**OS ye sab ek baar solve karta hai.** Iska main hathiyaar hai **Abstraction**:

| Real hardware (messy) | OS ka abstraction (simple) |
|---|---|
| Disk ke blocks aur sectors | **File** |
| CPU ka time | **Process / Thread** |
| RAM ke physical addresses | **Virtual memory / Address space** |
| Network card ke packets | **Socket** |

> 💡 Interview mein ye line bolo: *"OS hardware ki complexity ko hide karke ek simple, uniform interface deta hai. Isko abstraction kehte hain."*

---

## 4️⃣ Kaise kaam karta hai?

### (a) Computer system ki layers

```
 +------------------------------------------------------+
 |  USERS     (student, developer, admin ...)           |
 +------------------------------------------------------+
 |  APPLICATION PROGRAMS  (Chrome, VS Code, Word ...)   |
 +------------------------------------------------------+
 |  OPERATING SYSTEM                                    |
 |  [ Shell / GUI | System programs | KERNEL ]          |
 +------------------------------------------------------+
 |  HARDWARE  (CPU, RAM, Disk, Keyboard, Printer ...)   |
 +------------------------------------------------------+
```

Rule: **Application kabhi seedha hardware ko nahi chhoota. Hamesha OS ke through jaata hai.**

### (b) Example: Notepad mein "Save" dabaya, andar kya hota hai?

```
 Notepad (user program)
     |  1. "file save karni hai" -> library function call (e.g. fwrite)
     v
 System Call  (OS ka darwaza)
     |  2. CPU user mode -> kernel mode mein jaata hai
     v
 KERNEL
     |  3. Permission check: kya is user ko ye folder likhne ki permission hai?
     |  4. File system: kaunse disk blocks free hain? Data kahan likhna hai?
     |  5. Disk driver ko command bhejta hai
     v
 Disk Controller -> Disk (data physically likha jaata hai)
     |  6. Kaam khatam -> kernel result return karta hai
     v
 Kernel mode -> user mode, Notepad ko "Saved!" mil jaata hai
```

(System calls aur mode switch ka detail Part B aur 1.3 mein aayega.)

### (c) OS ke do views (textbook concept)

| View | OS kaisa dikhta hai | Matlab |
|---|---|---|
| **User view** | Ease of use, convenience | PC user ko GUI, fast response, easy apps chahiye |
| **System view** | **Resource allocator** + **Control program** | Computer ke liye OS hi resource manager hai |

- **Resource allocator:** CPU time, memory, storage, I/O devices ke conflicting requests ko fairly aur efficiently resolve karta hai.
- **Control program:** User programs ko control karta hai taaki errors ya galat use na ho.

> 📌 **Textbook nuance (Galvin):** OS ki koi ek universally accepted definition nahi hai. Ek commonly used practical definition: *"Wo ek program jo computer par hamesha chalta rehta hai"* aur wo **kernel** hai. Baaki sab system programs ya application programs hain.

---

## 5️⃣ Goals of OS

| Goal | Matlab |
|---|---|
| **Convenience** | System use karna aasan ho (GUI, commands, APIs) |
| **Efficiency** | Hardware (CPU, memory, I/O) ka best use, kuch waste na ho |
| **Ability to evolve** | Naye hardware, naye features, bug fixes bina poora system tode add ho sakein |
| **Protection & Security** | Ek user/program doosre ko nuksaan na pahunchaye |
| **Fairness** | Sab processes ko resources ka fair share mile |

> ⚠️ **Goals kabhi-kabhi conflict karte hain.** Convenience (fancy GUI) efficiency ko kam kar sakti hai.
> PC / mobile OS mein **convenience** priority hai. Mainframe/server mein **efficiency**. Embedded/RTOS mein **predictability**.
>
> 📌 Textbook difference: Silberschatz (Galvin) mainly **convenience + efficiency** bolta hai. Stallings **convenience, efficiency, ability to evolve** bolta hai. Exam mein jo question mein diya ho, usse match karo.

---

## 6️⃣ Functions of OS

| # | Function | Kya karta hai | Detail kahan |
|---|---|---|---|
| 1 | **Process management** | Process create/terminate, scheduling, synchronization, deadlock handling | Sections 2 to 7 |
| 2 | **Memory management** | Kisko kitni memory, kahan, track karna, allocate/deallocate; virtual memory | Sections 8, 9 |
| 3 | **File management** | Files/directories create, delete, read, write, permissions | Section 10 |
| 4 | **Device (I/O) management** | Device drivers, buffering, caching, spooling | Section 11 |
| 5 | **Secondary storage management** | Disk space allocation, disk scheduling | Section 11 |
| 6 | **Protection & Security** | Access control, authentication, user isolation | Section 12 |
| 7 | **Networking** | Machines ke beech communication (TCP/IP stack, sockets) | Section 7, 14 |
| 8 | **User interface** | CLI (shell) aur GUI | Part B, Section 13 |
| 9 | **Error detection & handling** | Hardware/software errors detect karke sahi action | Throughout |
| 10 | **Resource allocation & accounting** | Kisne kitna CPU/memory use kiya, billing/statistics | Throughout |

## 7️⃣ Examples of OS

| Category | Examples |
|---|---|
| Desktop | Windows, macOS, Linux (Ubuntu, Fedora) |
| Mobile | Android, iOS |
| Server | Linux (RHEL, Ubuntu Server), Windows Server |
| Embedded / RTOS | FreeRTOS, VxWorks, QNX |

## ❌ Common mistakes & confusions (1.1)

- **"OS = GUI"** ❌. GUI sirf ek part hai (user interface). Linux server par sirf command line hoti hai, phir bhi OS hai.
- **"Windows aur MS Office dono OS hain"** ❌. Office ek application software hai.
- **"OS hardware hai"** ❌. OS software hai jo hardware ko manage karta hai.
- **"Linux ek OS hai"**: casually sahi hai, technically **Linux ek kernel** hai. Ubuntu/Fedora complete OS (distribution) hain. (1.3 mein detail.)
- OS aur compiler ko mix karna: compiler ek **system software** hai (language translator), lekin OS ka core function nahi.

---

# 1.2 Types of Operating Systems

## 1️⃣ Ye kya hai?

OS ke types alag-alag **tareeke** hain jisse OS jobs ko execute karta hai, users se interact karta hai, aur resources share karta hai. Ye types **historically evolve** hue, har naya type pichle type ki kisi problem ko solve karne ke liye aaya.

## 2️⃣ Evolution ek nazar mein (approximate timeline)

```
 Bare machine (no OS)
        |   problem: har job ke liye manual setup, bahut time waste
        v
 BATCH OS                     (1950s-60s)  -> similar jobs ko group karo
        |   problem: I/O ke time CPU idle
        v
 MULTIPROGRAMMING             (1960s)      -> memory mein many jobs, CPU idle nahi
        |   problem: user interaction nahi, response slow
        v
 TIME-SHARING / MULTITASKING  (1960s-70s)  -> CPU ko chhote time slices mein baanto
        |
        v
 PC, REAL-TIME, DISTRIBUTED, EMBEDDED, MOBILE   (1980s onwards)
```

## 3️⃣ Analogy (har type ke liye)

| Type | Analogy |
|---|---|
| **Batch** | **Dhobi**: kapde jama karta hai, ek saath machine mein dhota hai. Beech mein aap kuch nahi kar sakte |
| **Multiprogramming** | **Cook jo daal ubalne rakh ke sabzi kaatne lagta hai**: ek kaam wait kare to doosra kar lo, khaali mat baitho |
| **Multitasking / Time-sharing** | **Teacher jo har student ko 2 minute doubt batati hai**: sabko lagta hai teacher sirf mere liye hai |
| **Real-time** | **Car ka airbag**: exact time par khulna zaroori hai, thoda late bhi bekaar |
| **Distributed** | **5 doston ke laptops milke ek hi project par kaam karein**, lekin user ko ek single system dikhe |
| **Embedded** | **Washing machine / microwave ka chhota dedicated dimaag**: sirf ek hi kaam |

---

## 4️⃣ Types in detail

### 🔹 A) Batch Operating System

**Ye kya hai?** Similar jobs ko **batch** mein group karke bina user interaction ke ek ke baad ek execute kiya jaata hai.

**Kaise kaam karta hai?**

```
 Users -> jobs (punch cards/tape) -> Operator similar jobs ka BATCH banata hai
                                           |
                                           v
                          [ Batch queue: Job1, Job2, Job3 ... ]
                                           |
                           Resident Monitor ek ek job load karta hai
                                           v
                                   CPU executes Job1 -> Job2 -> Job3
                                           |
                                           v
                                    Output (printer) -> user baad mein collect karta hai
```

- Memory mein **ek time par ek hi job** hoti hai.
- Job I/O kare to **CPU idle** (kyunki I/O devices bahut slow the).
- Similar jobs (jaise sab FORTRAN jobs) ek saath group isliye hote the taaki compiler baar baar load na karna pade.

| ✅ Fayde | ❌ Nuksaan |
|---|---|
| Large repetitive jobs ke liye acha | **Koi interaction nahi**, debugging mushkil |
| Manual setup time bachta hai | **CPU idle** jab job I/O karta hai |
| Multiple users ke jobs share ho jaate hain | **Turnaround time lamba** (result ghanton baad) |
| | Ek long job baaki ko rok sakta hai |

**Examples:** Payroll processing, bank statement generation, billing, early IBM mainframes. Aaj bhi **batch processing** concept use hota hai (nightly jobs, cron jobs).

---

### 🔹 B) Multiprogramming Operating System

**Ye kya hai?** Memory mein **ek saath multiple jobs/programs** rakhe jaate hain. Jab ek job I/O ke liye wait kare, OS **CPU doosre job ko de deta hai**. Goal: **CPU utilization maximize karna.**

**Kaise kaam karta hai?**

```
 RAM:
 +----------+
 |    OS    |
 +----------+
 |  Job 1   |  <- CPU par chal raha hai
 +----------+
 |  Job 2   |  <- I/O ka wait
 +----------+
 |  Job 3   |  <- ready
 +----------+
 |  Job 4   |  <- ready
 +----------+

 Job 1 I/O maange -> OS CPU Job 3 ko de deta hai (CPU khaali nahi baitha).
```

- **Degree of multiprogramming** = memory mein kitne processes hain.
- Classic multiprogramming mein CPU tab switch hota hai jab running job **I/O ke liye block ho ya khatam ho jaye** (time slice nahi hota).
- OS ko chahiye: **job scheduling, CPU scheduling, memory management, protection**.

| ✅ Fayde | ❌ Nuksaan |
|---|---|
| **High CPU utilization** | Complex OS (memory mgmt + scheduling) |
| Zyada throughput | **Interactive nahi**, response time guaranteed nahi |
| I/O devices bhi busy rehte hain | CPU-bound job CPU hog kar sakta hai |
| | Memory protection zaroori |

**Examples:** Early mainframe OS (jaise IBM OS/360). Aaj ke saare modern OS multiprogrammed hain.

---

### 🔹 C) Multitasking Operating System

**Ye kya hai?** Multiprogramming + **time slicing**. CPU ek process ko sirf ek chhota **time quantum** deta hai, phir doosre ko. Switching itni fast hoti hai ki lagta hai sab programs **ek saath** chal rahe hain.

**2 kinds (kabhi-kabhi poocha jaata hai):**

| Type | Kaise | Problem | Example |
|---|---|---|---|
| **Preemptive multitasking** | OS **zabardasti** CPU le leta hai (quantum khatam / higher priority aaya) | Overhead of context switch | Windows 95+, Linux, macOS X, Android |
| **Cooperative multitasking** | Process **khud** CPU chhodta hai (yield) | Ek hung app poora system freeze kar sakta hai | Windows 3.x, classic Mac OS |

---

### 🔹 D) Time-Sharing Operating System

**Ye kya hai?** Multitasking ka wo form jo **interactive, multi-user** systems ke liye hai. Har user/process ko CPU ka **chhota time slice (time quantum, typically 10 to 100 ms)** milta hai. Goal: **fast response time**.

**Kaise kaam karta hai?**

```
 Time ->  | U1 | U2 | U3 | U1 | U2 | U3 | U1 | ...
          (har slice ke baad context switch)

 Teen users, ek CPU. Har user ko lagta hai machine sirf uska hai.
```

- **Round Robin** jaisa preemptive scheduling use hota hai (Section 4).
- Zaroorat: virtual memory, protection, synchronization, file system.

| ✅ Fayde | ❌ Nuksaan |
|---|---|
| **Quick response time** | Context switch ka **overhead** |
| Multiple users ek saath | Security/protection ki zyada zaroorat |
| CPU idle time kam | Users zyada ho gaye to **system slow** |
| Resources ka fair share | Reliability / data communication issues |

**Examples:** UNIX, Multics, Linux, Windows (har modern general-purpose OS).

> 📌 **Textbook difference:** Galvin multitasking aur time-sharing ko lagbhag **same** treat karta hai. Kuch books "time-sharing" ko multi-user systems ke liye aur "multitasking" ko single-user ke multiple tasks ke liye bolti hain. Exam mein question ka context dekho.

---

### 🔹 E) Real-Time Operating System (RTOS)

**Ye kya hai?** Aisa OS jahan **correctness sirf logical result par nahi, balki time par bhi depend karti hai**. Task ko **deadline ke andar** complete hona zaroori hai.

> ⚠️ **Real-time ka matlab "fast" nahi hota, matlab "predictable" hota hai.**

| | **Hard Real-Time** | **Soft Real-Time** |
|---|---|---|
| Deadline miss hone par | **Catastrophic failure** (jaan/maal ka nuksaan) | Quality kharab, par system chalta rehta hai |
| Deadline | Strict, guaranteed | Flexible, best-effort |
| Example | Pacemaker, airbag, ABS brakes, flight control, nuclear plant control, missile guidance | Video streaming, online gaming, VoIP, multimedia |
| Secondary storage / virtual memory | Kam ya nahi (predictability ke liye) | Use ho sakta hai |

*(Firm real-time bhi hota hai: deadline ke baad result bekaar hai, par catastrophe nahi hota. Rarely poocha jaata hai.)*

**Key features:** deterministic behaviour, **priority-based preemptive scheduling**, bahut kam interrupt latency, chhota kernel.

**Examples:** VxWorks, FreeRTOS, QNX, RTLinux.

---

### 🔹 F) Distributed Operating System

**Ye kya hai?** Multiple **independent computers (nodes)** network se connected hote hain, aur OS unhe user ko **ek single system** ki tarah dikhata hai (**transparency**).

**Kaise kaam karta hai?**

```
   [Node 1] --\                /-- [Node 4]
   [Node 2] ---+-- NETWORK ---+--- [Node 5]
   [Node 3] --/                \-- [Node 6]

   User ko dikhta hai: "ek hi powerful computer"
   Andar: task alag-alag nodes par baant diya jaata hai (load sharing)
```

| ✅ Fayde | ❌ Nuksaan |
|---|---|
| Resource sharing | Design aur software **complex** |
| **Speedup** (parallel kaam) | Network fail to problem |
| **Reliability** (ek node fail ho to doosre chalte hain) | Security issues zyada |
| Scalability (naye nodes add karo) | Synchronization / consistency mushkil |

**Examples:** Amoeba, LOCUS (research/historical). Modern clusters aur cloud systems mein ye ideas use hote hain.

**Distributed OS vs Network OS (frequently asked):**

| | **Distributed OS** | **Network OS** |
|---|---|---|
| Users ko dikhta hai | **Ek single system** (transparent) | **Alag-alag machines** (user ko pata hota hai) |
| Resource sharing | Automatic, OS decide karta hai | User explicitly kare (jaise remote login, file transfer) |
| Coupling | Tightly coupled | Loosely coupled |
| Kaun control karta hai | Ek global OS | Har machine ka apna OS |
| Example | Amoeba, LOCUS | Windows Server, UNIX/Linux with NFS |

---

### 🔹 G) Embedded Operating System

**Ye kya hai?** **Dedicated-function devices** ke andar chalne wala chhota OS. Limited CPU, memory aur power. Aksar RTOS hota hai, aur usually koi full user interface nahi.

**Examples of devices:** washing machine, microwave, ATM, smart TV, router, car ECU, smart watch.
**Examples of OS:** FreeRTOS, VxWorks, QNX, Embedded Linux, TinyOS.

> Bonus: **Mobile OS** (Android, iOS) bhi ek tarah ka specialized OS hai: touch UI, battery management, sensors.

---

## 5️⃣ Comparison tables (bahut important ⭐)

### Table 1: Multiprogramming vs Multitasking vs Multiprocessing vs Multithreading

| | **Multiprogramming** | **Multitasking** | **Multiprocessing** | **Multithreading** |
|---|---|---|---|---|
| Kya hai | Memory mein **many programs**, CPU switch hota hai jab program I/O par wait kare | Many tasks **time slices** ke through ek saath chalte dikhte hain | **Multiple CPUs/cores** se true parallel execution | **Ek process ke andar** multiple threads |
| CPU count | 1 | 1 ya zyada | **2 ya zyada** | 1 ya zyada |
| Switch kab hota hai | I/O wait / termination | Time quantum khatam / I/O / priority | N/A (alag CPUs par parallel) | Thread block / quantum |
| Main goal | **CPU utilization** | **Responsiveness** | **Throughput, speed, reliability** | Responsiveness, resource sharing |
| Detail | Yahin | Yahin | Section 3 (concurrency vs parallelism) | Section 3 |

> 📌 Multiprocessing ke 2 types: **SMP** (Symmetric: sab CPUs equal, ek hi OS copy sabko manage karta hai) aur **AMP** (Asymmetric: master CPU baaki CPUs ko kaam deta hai).

### Table 2: Batch vs Multiprogramming vs Time-sharing

| | **Batch** | **Multiprogramming** | **Time-sharing** |
|---|---|---|---|
| Jobs memory mein | 1 time par 1 | Many | Many |
| User interaction | ❌ Nahi | ❌ Limited/Nahi | ✅ Haan |
| CPU switch kab | Job khatam hone par | I/O wait par | **Time quantum** khatam hone par |
| Main goal | Jobs ka throughput, setup time kam | **CPU utilization** | **Response time** kam |
| CPU idle | Bahut | Kam | Bahut kam |
| Example | Payroll, billing | Early mainframes | UNIX, Linux, Windows |

### Table 3: Hard vs Soft real-time → (upar diya hai, 1.2-E)

### Table 4: Distributed OS vs Network OS → (upar diya hai, 1.2-F)

### Table 5: Sab types ek nazar mein

| Type | Key idea | Main goal | Example |
|---|---|---|---|
| Batch | Jobs group karo, no interaction | Throughput | Payroll |
| Multiprogramming | Many jobs memory mein | CPU utilization | Early mainframes |
| Multitasking | Time slices + preemption | Responsiveness | Windows, Linux |
| Time-sharing | Multi-user interactive | Response time | UNIX |
| Real-time | Deadline guarantee | Predictability | VxWorks, FreeRTOS |
| Distributed | Many nodes, ek system jaisa | Sharing, speed, reliability | Amoeba, LOCUS |
| Embedded | Dedicated tiny OS | Low resource, reliability | Washing machine firmware |

---

## 6️⃣ Numericals: CPU Utilization & Multiprogramming

### 📐 Formula

Maan lo har process apne time ka fraction **p** I/O ke wait mein bitata hai, aur memory mein **n** processes hain (degree of multiprogramming). Agar processes **independent** hain, to saare n ke ek saath I/O wait mein hone ki probability = **pⁿ**.

```
        CPU Utilization = 1 - pⁿ
```

(Ye ek probabilistic model hai, Tanenbaum ka. Assumption: processes independent hain aur sabka p same hai.)

---

### ✏️ Solved Example 1

**Q.** Ek system mein har process 40% time I/O ka wait karta hai. Memory mein 3 processes hain. CPU utilization kitna hoga?

**Solution:**
- p = 40% = 0.4, n = 3
- Utilization = 1 − pⁿ = 1 − (0.4)³
- (0.4)³ = 0.4 × 0.4 × 0.4 = 0.064
- Utilization = 1 − 0.064 = **0.936 = 93.6%** ✅

---

### ✏️ Solved Example 2

**Q.** Har process 70% time I/O mein bitata hai. Kam se kam kitne processes memory mein hone chahiye taaki CPU utilization **kam se kam 90%** ho?

**Solution:**
- p = 0.7. Chahiye: 1 − (0.7)ⁿ ≥ 0.9
- ⇒ (0.7)ⁿ ≤ 0.1
- Try karo:
  - n = 5 → 0.7⁵ = 0.16807 → util = 83.19% ❌
  - n = 6 → 0.7⁶ = 0.117649 → util = 88.24% ❌ (90% se kam)
  - n = 7 → 0.7⁷ = 0.0823543 → util = **91.76%** ✅
- Log se check: n ≥ log(0.1)/log(0.7) = (−2.3026)/(−0.3567) ≈ 6.46, to **n = 7**.

**Answer: 7 processes** ✅

---

### ✏️ Solved Example 3: Uniprogramming vs Multiprogramming timeline

**Q.** Do jobs A aur B hain. Dono ka pattern same: **2 sec CPU → 3 sec I/O → 2 sec CPU**. A aur B ke I/O alag devices par hain (overlap ho sakta hai). Dono jobs ka total completion time aur CPU utilization compare karo: (i) ek time par ek job (uniprogramming/batch), (ii) multiprogramming.

**(i) Uniprogramming:** A pura khatam, phir B shuru.

```
Second :  1  2  3  4  5  6  7  8  9 10 11 12 13 14
CPU    :  A  A  -  -  -  A  A  B  B  -  -  -  B  B
I/O    :  -  -  A  A  A  -  -  -  -  B  B  B  -  -
```
- Total time = **14 sec**
- CPU busy = 4 (A) + 4 (B) = 8 sec
- CPU utilization = 8 / 14 = **57.14%**

**(ii) Multiprogramming:** A ke I/O mein jaate hi CPU B ko mil jaata hai.

```
Second  :  1  2  3  4  5  6  7  8  9
CPU     :  A  A  B  B  -  A  A  B  B
I/O (A) :  -  -  A  A  A  -  -  -  -
I/O (B) :  -  -  -  -  B  B  B  -  -
```
- A: CPU sec 1-2, I/O sec 3-5, CPU sec 6-7 → A **7 sec** par khatam
- B: CPU sec 3-4, I/O sec 5-7, CPU sec 8-9 → B **9 sec** par khatam
- Total time = **9 sec**
- CPU busy = 8 sec, CPU utilization = 8 / 9 = **88.89%**
- Throughput: 2 jobs / 9 sec = **0.222 jobs/sec** (pehle 2/14 = 0.143 jobs/sec)

**Conclusion:** Multiprogramming se same kaam **14 sec ki jagah 9 sec** mein hua aur utilization 57.14% se 88.89% ho gaya. ✅

---

### 📝 Practice Problems (answers neeche)

1. p = 0.5 (50% I/O wait), n = 4. CPU utilization?
2. p = 0.9, kam se kam kitne processes chahiye taaki utilization **≥ 65%** ho?
3. p = 0.2, n = 5. CPU utilization?
4. n = 3 processes se CPU utilization 87.5% mil raha hai. Har process ka I/O wait fraction p kya hai?
5. p = 0.6. Sirf 1 process ho to utilization kitna? 2 processes se kitna? Kitna improvement hua?

**Answers:**

1. 1 − 0.5⁴ = 1 − 0.0625 = **0.9375 = 93.75%**
2. 1 − 0.9ⁿ ≥ 0.65 ⇒ 0.9ⁿ ≤ 0.35. n = 9 → 0.9⁹ = 0.38742 (util 61.26% ❌). n = 10 → 0.9¹⁰ = 0.34868 (util 65.13% ✅). **n = 10**
3. 1 − 0.2⁵ = 1 − 0.00032 = **0.99968 = 99.968%**
4. 1 − p³ = 0.875 ⇒ p³ = 0.125 ⇒ **p = 0.5 (50%)**
5. n = 1: 1 − 0.6 = **40%**. n = 2: 1 − 0.36 = **64%**. Improvement = 24 percentage points (relative 64/40 = 1.6, yaani 60% zyada).

---

## 7️⃣ Code: CPU utilization simulation (Python)

```python
# cpu_util.py -- CPU utilization = 1 - p^n
def cpu_utilization(p, n):
    """p = fraction of time a process waits for I/O (0 to 1)
       n = degree of multiprogramming (number of processes in memory)"""
    return 1 - p ** n

p = 0.8   # har process 80% time I/O wait mein
print("p = 0.8 (80% I/O wait)")
print("n  | CPU utilization")
print("---|----------------")
for n in range(1, 11):
    print(f"{n:<2} | {cpu_utilization(p, n) * 100:5.1f}%")
```

**Output:**

```
p = 0.8 (80% I/O wait)
n  | CPU utilization
---|----------------
1  |  20.0%
2  |  36.0%
3  |  48.8%
4  |  59.0%
5  |  67.2%
6  |  73.8%
7  |  79.0%
8  |  83.2%
9  |  86.6%
10 |  89.3%
```

👉 **Observation:** Processes badhane se utilization badhta hai, lekin **diminishing returns** (har naye process se fayda kam hota jaata hai). Aur zyada processes → memory pressure → **thrashing** (Section 9).

## 8️⃣ Linux commands (OS ki jaankari dekhne ke liye)

| Command | Kya batata hai |
|---|---|
| `uname -a` | Kernel name, hostname, kernel version, architecture |
| `uname -r` | Sirf kernel release version |
| `cat /etc/os-release` | Distro ka naam aur version (Ubuntu 22.04 etc.) |
| `uptime` | System kab se chal raha hai, load average |
| `nproc` | CPU cores ki sankhya |
| `lsmod` | Loaded kernel modules (drivers) |

```bash
$ uname -r
6.5.0-35-generic          # example output, aapke system par alag hoga
$ nproc
8                         # example output
```

## ❌ Common mistakes & confusions (1.2)

- **Multiprogramming ≠ Multitasking.** Multiprogramming ka goal CPU utilization (switch I/O par), multitasking ka goal responsiveness (switch time slice par).
- **Multiprocessing ≠ Multiprogramming.** Multiprocessing mein **hardware** mein multiple CPUs hain, multiprogramming mein 1 CPU bhi chalega.
- **"Real-time = fast"** ❌. Real-time = **predictable, deadline-guaranteed.**
- **Hard vs soft real-time ka fark deadline miss ke nateeje se hota hai**, speed se nahi.
- **Distributed vs Network OS:** distributed mein user ko single system dikhta hai, network OS mein user ko machines ka pata hota hai.
- **Time-sharing = Multitasking?** Books mein alag-alag treat hota hai, upar nuance dekho.

---

# 1.3 Kernel vs OS aur User Mode vs Kernel Mode

## 1️⃣ Ye kya hai?

- **Kernel** = OS ka **core part**. Ye **hamesha memory mein rehta hai**, **privileged mode** mein chalta hai, hardware ko directly control karta hai aur applications ko services deta hai.
- **Operating System** = Kernel + **system programs / utilities** (shell, GUI, libraries, file manager, device drivers, system tools...).
- **User mode / Kernel mode** = CPU ke **do operating modes**. Kernel mode mein **sab kuch** allowed hai, user mode mein **restricted**. Isko **dual-mode operation** kehte hain.

## 2️⃣ Real-life analogy: Bank 🏦

| Bank | Computer |
|---|---|
| **Lobby**, jahan customers rehte hain | **User mode** (restricted) |
| **Vault + staff-only area** | **Kernel mode** (full power) |
| Customer withdrawal slip bharta hai | **System call** (request) |
| Cashier slip lekar vault se paisa nikalta hai | **Kernel** kaam karta hai |
| Poora bank (lobby + counters + vault + security + ATM) | **Operating System** |
| Sirf vault aur manager ka system | **Kernel** |

Customer seedha vault mein nahi ja sakta. Wo **request** karta hai, aur **authorised staff** uska kaam karta hai.

## 3️⃣ Kyun zaroori hai? (Mode separation kyun?)

Agar saare programs full power ke saath chalein to:

- Koi buggy program `halt` instruction chala ke **poori machine band** kar de.
- Koi program **doosre process ya OS ki memory** overwrite kar de.
- Koi program **interrupts disable** karke CPU par hamesha ke liye kabza kar le.
- Koi malware **seedha disk/I/O devices** access kare.

**Solution:** Hardware level par **2 modes**. Dangerous instructions sirf kernel mode mein chalte hain. Isse **ek program ki galti poore system ko nahi giraati**.

## 4️⃣ Kaise kaam karta hai?

### (a) Mode bit

CPU mein ek **mode bit** hota hai.

| Mode | Mode bit (Silberschatz/Galvin) | x86 privilege ring |
|---|---|---|
| **Kernel mode** (supervisor / monitor / privileged) | **0** | **Ring 0** |
| **User mode** | **1** | **Ring 3** |

> 📌 Textbooks mein bit ka value alag ho sakta hai (kuch books mein 1 = kernel). Concept same hai. Intel ke rings 1 aur 2 practically almost use nahi hote.

### (b) Privileged vs Non-privileged instructions

| **Privileged** (sirf kernel mode mein) | **Non-privileged** (user mode mein bhi) |
|---|---|
| I/O instructions (device access) | Arithmetic (ADD, SUB, MUL) |
| **Halt** instruction | Data move (MOV, LOAD, STORE normal memory) |
| **Disable / enable interrupts** | Jump / branch / function call |
| **Set timer** value | **Read the clock** |
| Mode bit modify karna | **Trap / system call instruction** (issue karna) |
| Memory protection registers (base/limit) change karna | Normal comparisons, logic |
| Clear memory, device-status table modify karna | |

### (c) Mode switching: kab kab hota hai?

```
                   system call (trap)
                   interrupt (timer, I/O)
                   exception (divide by 0, page fault)
   USER MODE  ───────────────────────────────►  KERNEL MODE
   (mode bit=1)                                  (mode bit=0)
              ◄───────────────────────────────
                 "return from trap/interrupt"
                 (kernel kaam khatam karke wapas)
```

- **User → Kernel:** system call, interrupt, ya exception/trap par **hardware automatically** mode bit 0 kar deta hai.
- **Kernel → User:** kernel apna kaam khatam karke special **return instruction** chalata hai, mode bit wapas 1.
- Computer **boot** hota hai to **kernel mode** mein. OS user programs shuru karne se pehle mode user mode kar deta hai.

### (d) Agar user program privileged instruction chalaye to?

CPU **hardware trap (exception)** generate karta hai → control kernel ke paas jaata hai → kernel usually **program ko terminate** kar deta hai (Linux par "Segmentation fault" ya "Illegal instruction").

### (e) Protection ke 3 hardware pillars (preview)

1. **Dual-mode operation** (yahan padha)
2. **Memory protection** (base/limit registers: Section 8)
3. **Timer**: ek timer interrupt ensure karta hai ki koi program infinite loop mein CPU hamesha ke liye na rok sake. Timer expire → interrupt → kernel control wapas le leta hai.

### (f) Kernel ke kaam

Process management (scheduling), memory management, device management (drivers), file system, IPC, system call interface.

Kernel ke examples: **Linux kernel**, **Windows NT kernel**, **XNU** (macOS/iOS). Kernel ke **types** (monolithic, microkernel, hybrid): Part B mein.

### (g) User space vs Kernel space

Virtual address space ka ek hissa **kernel space** (sirf kernel mode mein accessible, kernel code + data) aur baaki **user space** (user program ka code, data, heap, stack) hota hai. User mode program kernel space access kare to **trap**.

## 5️⃣ Comparison tables

### Kernel vs Operating System

| | **Kernel** | **Operating System** |
|---|---|---|
| Kya hai | OS ka **core** | **Kernel + system programs** + libraries + UI |
| Mode | Kernel mode (privileged) | Kernel + user-mode parts dono |
| Memory mein | Hamesha loaded | Kuch parts (utilities, GUI) zaroorat par load |
| Kaam | Hardware control, process/memory/device mgmt | Poora environment: UI, utilities, services |
| Example | Linux kernel | Ubuntu, Windows 11, Android |
| Analogy | Car ka **engine** | **Poori car** (engine + dashboard + steering) |

### User Mode vs Kernel Mode

| | **User Mode** | **Kernel Mode** |
|---|---|---|
| Privilege | Restricted | Full access |
| Mode bit | 1 | 0 |
| x86 ring | Ring 3 | Ring 0 |
| Hardware/memory access | Direct nahi (system call se) | Direct |
| Privileged instructions | ❌ Not allowed | ✅ Allowed |
| Crash ka asar | **Sirf wo process** crash | **Poora system crash** (Blue Screen / Kernel Panic) |
| Kaun chalta hai | Applications (Chrome, user programs) | Kernel, device drivers |
| Entry | Default | System call / interrupt / exception se |

### Mode switch vs Context switch (trap question ⚠️)

| | **Mode switch** | **Context switch** |
|---|---|---|
| Kya | CPU ka user ↔ kernel mode badalna | **Ek process se doosre process** par CPU dena |
| Process badalta hai? | ❌ Nahi (wahi process chalta rehta hai) | ✅ Haan |
| Cost | Kam | Zyada (PCB save/restore, cache effects) |
| Example | System call | Time quantum khatam hone par |

(Context switch ka detail Section 2 mein.)

## 6️⃣ Code: User mode mein privileged instruction

```c
/* priv_demo.c -- user mode mein privileged instruction chalane ki koshish
   (x86 / x86-64 Linux par chalega)
   Compile: gcc priv_demo.c -o priv_demo
   Run    : ./priv_demo                                                  */
#include <stdio.h>

int main(void) {
    printf("Step 1: Normal instructions user mode mein chalte hain - OK\n");
    fflush(stdout);                 /* output pehle hi screen par aa jaye */

    printf("Step 2: Ab privileged instruction 'hlt' try karte hain...\n");
    fflush(stdout);

    __asm__ volatile ("hlt");       /* CPU halt - sirf kernel mode mein allowed */

    printf("Step 3: Ye line kabhi print nahi hogi\n");
    return 0;
}
```

**Output (x86-64 Linux par test kiya hua):**

```
Step 1: Normal instructions user mode mein chalte hain - OK
Step 2: Ab privileged instruction 'hlt' try karte hain...
Segmentation fault (core dumped)
```

(Exit code 139 = 128 + 11, yaani **SIGSEGV** signal se kill hua. Exact message shell ke hisaab se thoda alag ho sakta hai.)

**Kyun?** CPU ne user mode mein `hlt` dekha → **General Protection Fault** (hardware exception) → kernel ne process ko SIGSEGV bhej diya. Poori machine band nahi hui, sirf ye program mara. **Yahi mode separation ka fayda hai.**

## 7️⃣ Linux commands (kernel/user related)

| Command | Kya karta hai |
|---|---|
| `uname -r` | Kernel version |
| `cat /proc/version` | Kernel version aur build info |
| `lsmod` | Loaded kernel modules |
| `dmesg \| tail` | Kernel ke recent messages (boot, drivers, errors) |
| `whoami`, `id` | Current user aur uska UID |

## ❌ Common mistakes & confusions (1.3)

- **"Kernel = OS"** ❌. Kernel OS ka core hai, OS usse bada hai.
- **"Linux ek OS hai"** → technically **Linux = kernel** (Linus Torvalds, 1991). **Ubuntu/Fedora/Debian = distribution** (kernel + GNU tools + shell + package manager + desktop). Android bhi modified Linux kernel use karta hai.
- **"Root user = kernel mode"** ❌. **Root** ek **user-level privilege** hai (UID 0, file/system permissions ke liye). Root ka process bhi **user mode** mein chalta hai. Kernel mode CPU ki **hardware state** hai.
- **"Kernel mode mein program fast chalta hai"** ❌. Mode se speed nahi badalti, sirf **privilege** badalta hai.
- **Mode switch ≠ Context switch.**
- "User program hardware access nahi kar sakta to file kaise save hoti hai?" → **System call** se. Kernel uski taraf se kaam karta hai.

---

# 🎤 Interview Corner (Part A)

🔥 = very frequently asked   ⭐ = sometimes asked

**Q1 🔥 OS kya hai aur kyun zaroori hai?**
> "OS ek system software hai jo hardware aur user ke beech interface ka kaam karta hai. Ye CPU, memory, storage aur I/O devices jaise resources manage karta hai, programs ko execute karta hai, aur protection aur abstraction deta hai. Iske bina har program ko hardware khud handle karna padta, aur ek program doosre ko nuksaan pahuncha sakta."

**Q2 🔥 OS ke main functions kya hain?**
> "Process management, memory management, file management, device management, secondary storage management, protection aur security, networking, user interface, aur error handling. Saath mein resource allocation aur accounting."

**Q3 🔥 OS ke types batao examples ke saath.**
> "Batch (payroll), multiprogramming (early mainframes), multitasking/time-sharing (Windows, Linux, UNIX), real-time (VxWorks, FreeRTOS: hard aur soft), distributed (Amoeba, LOCUS), aur embedded (FreeRTOS, embedded Linux). Mobile OS jaise Android aur iOS bhi common hain."

**Q4 🔥 Multiprogramming, multitasking, multiprocessing aur multithreading mein fark?**
> "Multiprogramming: memory mein kai programs, CPU I/O wait par switch hota hai, goal CPU utilization. Multitasking: time slices se kai tasks ek saath chalte dikhte hain, goal responsiveness. Multiprocessing: kai CPUs/cores, true parallel execution. Multithreading: ek process ke andar kai threads."

**Q5 🔥 Kernel aur OS mein kya fark hai?**
> "Kernel OS ka core hai jo hamesha memory mein rehta hai aur hardware ko privileged mode mein control karta hai. OS mein kernel ke saath system programs, shell, GUI, libraries aur utilities bhi aate hain. Car ka example: kernel engine hai, OS poori car."

**Q6 🔥 User mode aur Kernel mode kya hain? Switching kaise hoti hai? Kyun zaroori?**
> "CPU ke do modes hain, mode bit se control hote hain. Kernel mode mein privileged instructions allowed hain, user mode mein nahi. User program ko kernel service chahiye to system call karta hai, jo trap ke through hardware ko kernel mode mein daal deta hai. Kaam ke baad return instruction se wapas user mode. Ye isliye zaroori hai taaki ek buggy ya malicious program poore system ko na gira sake."

**Q7 ⭐ Privileged instructions kya hote hain? Examples?**
> "Wo instructions jo sirf kernel mode mein chal sakte hain kyunki system ke liye dangerous hain. Jaise I/O instructions, halt, interrupts enable/disable karna, timer set karna, mode bit change karna aur memory protection registers badalna. Clock *read* karna privileged nahi, par clock *set* karna privileged hai."

**Q8 ⭐ Hard real-time aur soft real-time mein fark?**
> "Hard real-time mein deadline miss hona catastrophic hai, jaise pacemaker ya airbag. Soft real-time mein deadline miss hone se sirf quality girti hai, jaise video streaming ya online gaming. Real-time ka matlab fast nahi, predictable hota hai."

**Q9 ⭐ Time-sharing aur multiprogramming mein fark?**
> "Multiprogramming ka goal CPU utilization hai aur switch tab hota hai jab job I/O par block ho. Time-sharing multiprogramming ka extension hai jisme time quantum se CPU forcefully switch hota hai, goal response time kam karna hai aur system interactive hota hai."

**Q10 ⭐ Distributed OS aur Network OS mein fark?**
> "Distributed OS mein kai machines user ko ek single system ki tarah dikhti hain, resource sharing transparent hoti hai. Network OS mein user ko pata hota hai ki alag machines hain, aur wo explicitly remote login ya file transfer jaise tools use karta hai."

**Q11 ⭐ Linux OS hai ya kernel? Android kya hai?**
> "Strictly Linux sirf kernel hai. Ubuntu ya Fedora jaise distributions kernel ke saath GNU tools, shell aur desktop milake complete OS banate hain. Android ek mobile OS hai jo modified Linux kernel par bana hai, uske upar apna runtime aur framework hai."

**Q12 ⭐ User program privileged instruction chalaye to kya hoga?**
> "Hardware exception generate hota hai, control kernel ke paas jaata hai, aur kernel usually us process ko terminate kar deta hai (Linux par segmentation fault). Baaki system safe rehta hai."

### 🪤 Cross-question traps

**Trap 1:** *"Agar user program I/O instruction nahi chala sakta, to file kaise save hoti hai?"*
→ **System call** ke through. Program kernel se request karta hai, kernel kernel mode mein I/O karke result wapas deta hai.

**Trap 2:** *"Root user kernel mode mein chalta hai na?"*
→ **Nahi.** Root ek user-level privilege hai (UID 0). Uska process bhi user mode mein chalta hai. Kernel mode CPU ki hardware state hai, user account ka concept nahi.

**Trap 3:** *"Real-time OS fastest OS hota hai?"*
→ **Nahi.** Real-time OS predictable aur deterministic hota hai, deadline guarantee karta hai. Throughput mein general-purpose OS se kam bhi ho sakta hai.

---

# 📝 MCQ Practice (Part A)

**Q1.** Niche mein se kaun sa OS ka function **nahi** hai?
(A) Memory management  (B) Process scheduling  (C) Source code ko executable mein compile karna  (D) File management
**Ans: (C)** Compiler ek alag system software (language translator) hai, OS ka core function nahi.

**Q2.** Bina user interaction ke payroll jaise bade, repetitive jobs ke liye kaun sa OS best hai?
(A) Batch  (B) Time-sharing  (C) Real-time  (D) Distributed
**Ans: (A)** Batch OS similar jobs group karke bina interaction chalata hai.

**Q3.** Multiprogramming ka primary objective kya hai?
(A) Response time kam karna  (B) CPU utilization maximize karna  (C) Memory kam use karna  (D) Security badhana
**Ans: (B)** I/O wait ke time CPU doosre job ko dekar idle time kam karte hain.

**Q4.** Time-sharing system ka primary objective kya hai?
(A) Throughput maximize  (B) Deadline guarantee  (C) Response time minimize  (D) Memory save karna
**Ans: (C)** Time quantum se har user ko quick response milta hai.

**Q5.** Niche mein se kaun sa instruction privileged hona **zaroori nahi** hai?
(A) Timer set karna  (B) Clock read karna  (C) Memory clear karna  (D) Interrupts band karna
**Ans: (B)** Clock *read* karna harmless hai. Baaki teen system control badalte hain.

**Q6.** System call hone par CPU kis mode se kis mode mein jaata hai?
(A) Kernel → User  (B) User → Kernel  (C) Kernel → Kernel  (D) Koi change nahi
**Ans: (B)** System call ek trap hai jo CPU ko kernel mode mein le jaata hai.

**Q7.** Pacemaker ya car airbag control ke liye kaun sa OS type chahiye?
(A) Batch  (B) Soft real-time  (C) Hard real-time  (D) Time-sharing
**Ans: (C)** Deadline miss ka matlab jaan ka khatra, isliye hard real-time.

**Q8.** Niche mein se kaun sa statement **galat** hai?
(A) Kernel mode mein privileged instructions chal sakte hain  (B) User mode program seedha I/O device ko access kar sakta hai  (C) Kernel OS ka core hai  (D) Mode bit se current mode pata chalta hai
**Ans: (B)** User mode program direct I/O nahi kar sakta, system call chahiye.

**Q9.** Har process 50% time I/O wait karta hai aur 3 processes memory mein hain. CPU utilization?
(A) 50%  (B) 75%  (C) 87.5%  (D) 93.75%
**Ans: (C)** 1 − 0.5³ = 1 − 0.125 = 0.875 = 87.5%.

**Q10.** Strictly speaking, Linux kya hai?
(A) Complete OS with GUI  (B) Kernel  (C) Shell  (D) Compiler
**Ans: (B)** Linux ek kernel hai. Ubuntu jaise distributions complete OS hain.

---

# ⚡ Quick Revision Cheat-sheet (Part A)

- **OS** = system software jo hardware ko manage karta hai, **abstraction** deta hai, **resource allocator + control program** hai. Goals: **convenience, efficiency, ability to evolve** (+ protection, fairness).
- **Functions:** process, memory, file, device, secondary storage mgmt, protection/security, networking, UI, error handling.
- **Types:** Batch (no interaction) → Multiprogramming (**CPU utilization**) → Time-sharing/Multitasking (**response time**, time quantum) → Real-time (**deadline**, hard vs soft) → Distributed (many nodes, **single system view**) → Embedded (dedicated, tiny).
- **Multiprogramming vs Multitasking vs Multiprocessing vs Multithreading:** I/O-wait switch / time-slice switch / multiple CPUs / multiple threads in one process.
- **CPU Utilization = 1 − pⁿ** (p = I/O wait fraction, n = degree of multiprogramming).
- **Kernel** = OS ka core (hamesha memory mein, privileged). **OS** = kernel + system programs + UI. **Linux = kernel**, Ubuntu = distribution.
- **Dual-mode:** mode bit **0 = kernel, 1 = user** (Galvin). **Ring 0 / Ring 3** (x86). **User → Kernel:** system call / interrupt / exception. **Kernel → User:** return from trap.
- **Privileged instructions:** I/O, halt, interrupt enable/disable, set timer, change mode bit, memory protection registers. **Read clock = non-privileged.**
- **Root user ≠ kernel mode.** **Mode switch ≠ Context switch.**

---

## ➡️ Next: Section 1, Part B

**System calls (types, how they work), Interrupts & Traps, Monolithic vs Microkernel vs Layered (aur hybrid), Booting process, Shell, BIOS/UEFI**

Ready ho to **"next"** bolo. 🚀
