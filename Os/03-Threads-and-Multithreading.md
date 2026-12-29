# 📘 Operating Systems — Section 3: Threads & Multithreading

> **Is section mein:**
> 3.1 Thread kya hai? Thread vs Process
> 3.2 Benefits aur Issues of multithreading
> 3.3 User-level vs Kernel-level threads
> 3.4 Multithreading models (Many-to-One, One-to-One, Many-to-Many)
> 3.5 Thread lifecycle
> 3.6 Thread pools
> 3.7 Concurrency vs Parallelism, multicore, Amdahl's Law
> 💻 Code: C (pthreads), Python, Java
>
> **Next section:** Section 4: CPU Scheduling (Part A)

---

## 📑 Index

1. [3.1 Thread vs Process](#31-thread-kya-hai-thread-vs-process)
2. [3.2 Benefits aur Issues](#32-benefits-aur-issues-of-multithreading)
3. [3.3 User-level vs Kernel-level threads](#33-user-level-vs-kernel-level-threads)
4. [3.4 Multithreading models](#34-multithreading-models)
5. [3.5 Thread lifecycle](#35-thread-lifecycle)
6. [3.6 Thread pools](#36-thread-pools)
7. [3.7 Concurrency vs Parallelism, Amdahl's Law](#37-concurrency-vs-parallelism-multicore-aur-amdahls-law)
8. [Code: C, Python, Java](#-code-c-pthreads-python-java)
9. [Interview Corner](#-interview-corner)
10. [MCQ Practice](#-mcq-practice)
11. [Quick Revision Cheat-sheet](#-quick-revision-cheat-sheet)

---

# 3.1 Thread kya hai? Thread vs Process

## 1️⃣ Ye kya hai?

**Thread** CPU utilization ki **sabse chhoti unit** hai: ek process ke andar **execution ka ek alag raasta (flow of control)**. Isse **lightweight process (LWP)** bhi kehte hain.

- Ek **process ke andar kai threads** ho sakte hain.
- Same process ke threads **code, data, heap, open files share** karte hain.
- Har thread ke paas apna **Thread ID, Program Counter, Registers aur Stack** hota hai.
- Jab tak aapne alag se thread nahi banaye, har process mein **1 thread** hota hai (traditional "heavyweight" process).

> 📝 **One-liner:** *"Thread = process ke andar chalne wali lightweight execution unit, jo process ke resources share karti hai par apna stack aur registers rakhti hai."*

## 2️⃣ Real-life analogy: Restaurant ka kitchen 🍳

| Restaurant | Computer |
|---|---|
| **Restaurant (building + kitchen)** | **Process** |
| Fridge, gas, bartan, ingredients (sab chefs ke liye common) | **Shared resources**: code, data, heap, open files |
| **Kai chefs** ek hi kitchen mein kaam kar rahe hain | **Multiple threads** |
| Har chef ka **apna cutting board aur kaunsa step chal raha hai** | Har thread ka **apna stack, registers, PC** |

Naya chef lana (thread banana) sasta hai. **Naya restaurant kholna** (naya process) mehnga: naya kitchen, naya saman.

## 3️⃣ Kyun zaroori hai?

Ek process mein agar **ek hi flow** ho to:
- Ek kaam atka (jaise file read) to **poora program freeze**.
- Multicore CPU ke baaki cores **bekaar**.

Threads se:
- **Word processor:** ek thread typing sambhale, doosra spell-check, teesra auto-save. UI freeze nahi hoti.
- **Web server:** har client request ke liye ek thread (process banane se bahut sasta).
- **Browser:** page load, rendering, JavaScript, downloads alag threads par.

## 4️⃣ Kaise kaam karta hai?

### Single-threaded vs Multi-threaded process

```
 SINGLE-THREADED PROCESS                MULTI-THREADED PROCESS
 +--------------------------+           +---------------------------------------+
 | code | data | files      |           | code | data | files   (SHARED by all)  |
 +--------------------------+           +---------------------------------------+
 | registers | stack        |           | registers | registers | registers     |
 |   (1 thread)             |           | stack     | stack     | stack         |
 +--------------------------+           |  Thread 1 |  Thread 2 |  Thread 3     |
                                        +---------------------------------------+
```

### Kya share hota hai, kya private? (⭐ most asked)

| **Shared** (process-wide) | **Private** (har thread ka apna) |
|---|---|
| **Code (Text) section** | **Thread ID (TID)** |
| **Data section** (globals/statics) | **Program Counter (PC)** |
| **Heap** | **CPU Registers** |
| **Open files / file descriptors** | **Stack** (locals, function calls) |
| Signal handlers, process-wide info | **Thread state**, priority (TCB) |
| Address space, PID | Thread-local storage (TLS), errno |

Har thread ka apna **TCB (Thread Control Block)** hota hai (TID, state, PC, registers, stack pointer, pointer to process ka PCB).

### Comparison: Process vs Thread (⭐⭐ sabse zyada poochha jaata hai)

| | **Process** | **Thread** |
|---|---|---|
| Definition | Program in execution | Process ke andar execution unit |
| Weight | **Heavyweight** | **Lightweight** |
| Address space | **Alag** (isolated) | **Shared** (same process ke threads) |
| Creation time | **Zyada** (PCB, memory, tables) | **Kam** |
| Context switch | **Slow** (address space switch, TLB flush) | **Fast** (same address space) |
| Communication | **IPC** chahiye (pipes, sockets, shared memory) | **Seedha shared memory** (global variables) |
| Isolation | **Strong**: ek crash doosre ko affect nahi karta | **Weak**: ek thread crash/bug **poore process** ko gira sakta hai |
| Resources | Apne resources (memory, files) | Process ke resources share |
| Control block | **PCB** | **TCB** |
| Dependency | Independent | Dependent (ek process ke andar) |
| Blocking | Ek process block ho to doosre chalte hain | Ek thread block ho to **baaki threads chal sakte hain** (kernel threads mein) |
| Example | Chrome ke alag renderer processes | Ek process ke andar UI thread + worker threads |

> 📌 **Linux ki khaas baat:** Linux mein process aur thread dono **"task"** hain, aur dono `clone()` system call se bante hain. `fork()` = clone **bina sharing ke**. `pthread_create()` = clone **memory/files share karne ke flags ke saath**. Isliye Linux ke threads ko bhi **alag TID** milta hai, par **PID same** hota hai (code ka output dekho).

## ❌ Common mistakes & confusions (3.1)

- **"Threads ka stack bhi shared hota hai"** ❌. Har thread ka **apna stack**. Heap shared hai.
- **"Thread = process"** ❌. Thread process ka hissa hai.
- **"Process ke threads independent hain"** ❌. Ek thread ka bug poore process (aur saare threads) ko gira sakta hai.
- **"Threads mein IPC chahiye"** ❌. Memory shared hai, to seedha global variables use kar sakte hain (par synchronization zaroori, Section 5).

---

# 3.2 Benefits aur Issues of multithreading

## Benefits (4 classic)

| Benefit | Matlab |
|---|---|
| **Responsiveness** | Ek thread block ho to program interactive rehta hai (UI freeze nahi) |
| **Resource sharing** | Memory aur resources by default shared, IPC ki zaroorat nahi |
| **Economy** | Thread banana aur switch karna process se **sasta** |
| **Scalability / multicore use** | Threads alag cores par **parallel** chal sakte hain |

## Issues (challenges)

| Issue | Kya problem hai |
|---|---|
| **Race condition / synchronization** | Shared data par saath-saath likhne se galat result (Section 5) |
| **Deadlock** | Threads ek-doosre ke locks ka wait karte reh jaate hain (Section 6) |
| **Ek thread crash = poora process crash** | Shared address space ki wajah se |
| **Debugging mushkil** | Bugs non-deterministic hote hain (kabhi aate hain, kabhi nahi) |
| **`fork()` / `exec()` semantics** | POSIX mein `fork()` sirf **calling thread** ko child mein copy karta hai. `exec()` **poore process** (saare threads) ko replace kar deta hai |
| **Signal handling** | Process-level signal **kis thread** ko mile? |
| **Thread cancellation** | Kisi thread ko beech mein rokna: **asynchronous** (turant) ya **deferred** (safe point par) |
| **Thread-local storage (TLS)** | Aisa data jo har thread ka apna ho |

---

# 3.3 User-level vs Kernel-level threads

## 1️⃣ Ye kya hai?

Question: thread **kaun manage karta hai**, user-space library ya kernel?

- **User-Level Threads (ULT):** **User-space thread library** manage karti hai (create, schedule, switch). **Kernel ko inka pata hi nahi**, wo sirf ek process dekhta hai.
- **Kernel-Level Threads (KLT):** **Kernel khud** threads ko jaanta aur schedule karta hai.

## 2️⃣ Analogy 🏢

- **ULT:** Ek manager (library) apne team ke andar hi kaam baant raha hai, **building ke security guard (kernel) ko pata nahi** ki andar kitne log kaam kar rahe hain. Guard ko sirf "ek company" dikhti hai.
- **KLT:** Guard har employee ko **individually jaanta** hai aur khud decide karta hai kaun kab kaam karega.

## 3️⃣ Kaise kaam karta hai?

```
 USER-LEVEL THREADS                         KERNEL-LEVEL THREADS

 +-------------------------+                +-------------------------+
 | Process                 |                | Process                 |
 |  [T1] [T2] [T3]         |                |  [T1] [T2] [T3]         |
 |  Thread Library         |                +------|-----|-----|------+
 |  (scheduler yahin)      |                       |     |     |
 +------------|------------+               +-------v-----v-----v------+
              |                            |  KERNEL: har thread ka   |
 +------------v------------+               |  schedule/ TCB           |
 | KERNEL: sirf ek PROCESS |               +--------------------------+
 | dekhta hai              |
 +-------------------------+
```

### Comparison table (⭐)

| | **User-Level Thread (ULT)** | **Kernel-Level Thread (KLT)** |
|---|---|---|
| Kaun manage karta hai | **User-space library** | **Kernel (OS)** |
| Kernel ko pata? | ❌ Nahi | ✅ Haan |
| Creation / switching | **Bahut fast** (system call nahi) | **Slower** (system call / kernel involvement) |
| Context switch | Kernel ki zaroorat nahi, **mode switch nahi** | Kernel mode mein jaana padta hai |
| **Ek thread blocking system call kare** | ❌ **Poora process block** ho jaata hai | ✅ **Sirf wahi thread** block, baaki chalte hain |
| **Multicore parallelism** | ❌ Nahi (kernel ek hi CPU par schedule karta hai) | ✅ Haan |
| Scheduling | Library ka apna algorithm | Kernel ka scheduler |
| Portability | Kisi bhi OS par (library par depend) | OS-specific |
| Overhead | Kam | Zyada (TCB kernel mein, memory) |
| Examples | Purane Java green threads, GNU Portable Threads | **Windows, Linux, macOS, Solaris** threads |

**Hybrid:** kuch systems dono mix karte hain (Many-to-Many model, 3.4). Modern runtimes jaise **Go (goroutines)** aur **Java 21 ke virtual threads** bahut saare lightweight user-managed threads ko kuch hi kernel threads par chalate hain.

## ❌ Common mistakes & confusions (3.3)

- **"User-level thread zyada achhe hain kyunki fast hain"** ❌. Ek blocking call poora process rok deta hai aur multicore use nahi hota.
- **"Kernel threads multicore par chal sakte hain, user threads bhi"** ❌ (pure ULT nahi chal sakte).
- Thread library (pthreads, Java threads, Win32 threads) **API** hai. Wo ULT ya KLT dono par implement ho sakti hai.

---

# 3.4 Multithreading models

## 1️⃣ Ye kya hai?

Jab user threads aur kernel threads dono hote hain, to **user threads ka kernel threads se kya mapping** hoga? Teen classic models:

## 2️⃣ Models in detail

### 🔹 A) Many-to-One

**Bahut saare user threads → ek kernel thread.**

```
   U1   U2   U3   U4
     \   \   /   /
       \  \ /  /
         [ K1 ]         (ek hi kernel thread)
```

| ✅ Fayde | ❌ Nuksaan |
|---|---|
| Thread management user space mein, **efficient** | Ek thread blocking call kare to **poora process block** |
| Kernel support ki zaroorat nahi | **Multicore par parallel nahi** (ek hi kernel thread) |

**Examples:** Solaris Green Threads, GNU Portable Threads. *(Aaj bahut kam use hota hai.)*

### 🔹 B) One-to-One

**Har user thread ke liye ek alag kernel thread.**

```
   U1   U2   U3   U4
   |    |    |    |
  K1   K2   K3   K4
```

| ✅ Fayde | ❌ Nuksaan |
|---|---|
| **Zyada concurrency**: ek block ho to doosre chalte hain | Har user thread ke liye kernel thread banana, **overhead** |
| **Multicore par true parallelism** | **Threads ki sankhya par limit** (kernel resources) |

**Examples:** **Linux, Windows**, Solaris 9+. *(Aaj ka sabse common model.)*

### 🔹 C) Many-to-Many

**Bahut saare user threads → utne ya kam kernel threads (multiplexing).**

```
   U1   U2   U3   U4   U5
    \    |   /    |    /
     [ K1 ]       [ K2 ]        (kam kernel threads)
```

| ✅ Fayde | ❌ Nuksaan |
|---|---|
| Jitne chahe user threads bana sakte ho | **Implement karna complex** |
| Kernel thread block ho to doosre user threads kisi aur kernel thread par chal sakte hain | |
| Multicore par parallelism | |

**Examples:** Solaris (version 9 se pehle), Windows ThreadFiber package.

### 🔹 D) Two-Level Model

**Many-to-Many ka variation**, jisme ek user thread ko **ek kernel thread se bind** bhi kar sakte hain. Examples: IRIX, HP-UX, Tru64 UNIX. *(Rarely asked.)*

### Comparison (⭐)

| Model | Mapping | Parallelism (multicore) | Blocking call ka asar | Complexity |
|---|---|---|---|---|
| **Many-to-One** | N user → 1 kernel | ❌ Nahi | Poora process block | Kam |
| **One-to-One** | 1 user → 1 kernel | ✅ Haan | Sirf wo thread | Medium |
| **Many-to-Many** | M user → N kernel (M ≥ N) | ✅ Haan | Doosre threads chalte hain | **Zyada** |

> 💡 Mnemonic: **"Many-to-One mein sab ek ke bharose"**, to ek rukta hai sab rukte hain.

## ❌ Common mistakes & confusions (3.4)

- **"One-to-one ka matlab ek process = ek thread"** ❌. Matlab **ek user thread = ek kernel thread**.
- **Linux/Windows many-to-many nahi, one-to-one** use karte hain.
- Many-to-One par multicore ka fayda nahi, chahe 100 user threads hon.

---

# 3.5 Thread lifecycle

## 1️⃣ Ye kya hai?

Thread bhi process ki tarah **states** se guzarta hai.

| State | Matlab |
|---|---|
| **New** | Thread object ban gaya, abhi shuru nahi hua |
| **Runnable (Ready)** | Chalne ke liye taiyaar, **CPU ka intezaar** |
| **Running** | CPU par execute ho raha hai |
| **Blocked / Waiting** | Kisi cheez ka wait: I/O, lock, `sleep()`, `join()`, event |
| **Terminated (Dead)** | Execution poora hua ya thread khatam |

## 2️⃣ State diagram

```
             start()                scheduler dispatch
  [ NEW ] -------------> [ RUNNABLE ] -------------------> [ RUNNING ] --- run() finish ---> [ TERMINATED ]
                            ^    ^                              |   |
                            |    +---- time slice over / yield--+   |
                            |                                       | sleep() / wait() / join()
                            |                                       | I/O / lock ka wait
                            +------ event aaya / sleep khatam ---- [ BLOCKED / WAITING ]
                                    / lock mila / I/O complete
```

### Java ke 6 thread states (⭐ Java interview mein)

| Java state | Kab |
|---|---|
| **NEW** | `new Thread(...)` ke baad, `start()` se pehle |
| **RUNNABLE** | `start()` ke baad. **Ready aur Running dono isme** aate hain |
| **BLOCKED** | `synchronized` block ka **monitor lock** milne ka wait |
| **WAITING** | Bina timeout wait: `wait()`, `join()` |
| **TIMED_WAITING** | Timeout ke saath wait: `sleep(ms)`, `wait(ms)`, `join(ms)` |
| **TERMINATED** | `run()` complete ho gaya |

---

# 3.6 Thread pools

## 1️⃣ Ye kya hai?

**Thread pool** = **pehle se bane hue fixed number ke worker threads** ka collection. Naya kaam (task) **queue** mein daalte hain. Koi free worker task utha leta hai, kaam karta hai, aur phir wapas pool mein aake agla task leta hai.

## 2️⃣ Analogy: Restaurant ke waiters 🧑‍🍳

Har naye customer ke liye **naya waiter hire karna** (thread banana) aur kaam ke baad nikal dena bahut costly hai. Isse behtar: **5 waiters pehle se rakho**, customers (tasks) lineup mein, jo waiter free ho wo agla customer sambhal le.

## 3️⃣ Kyun zaroori hai?

Web server mein **har request par naya thread** banaya to:
1. **Thread banane ka time** har request par waste hota hai.
2. **Unlimited threads** ban gaye to **CPU aur memory khatam** (server crash ya DoS).
3. Thread pool se: **fast response** (thread pehle se ready), **threads ki limit control**, **reuse**.

## 4️⃣ Kaise kaam karta hai?

```
  Naye TASKS  --->  [ TASK QUEUE ]  --->  +----------+
  (requests)        T6 T5 T4 T3          | Worker 1 |  ---> kaam ho gaya, wapas queue se naya task
                                         | Worker 2 |
                                         | Worker 3 |   (fixed pool size = 3)
                                         +----------+
  Agar saare workers busy hain to task queue mein WAIT karta hai.
```

**Pool size kitna rakhein?** (rule of thumb)

| Kaam ka type | Threads |
|---|---|
| **CPU-bound** | Lagbhag **number of cores** (ya cores + 1) |
| **I/O-bound** | Zyada: `cores × (1 + W/C)`, jahan **W = wait time**, **C = compute time** |

### 🔢 Solved Example (Pool sizing)

**Q.** 8 cores wali machine hai. Har task mein 80 ms I/O wait aur 20 ms computation hai. Pool kitna bada rakhein?

- W/C = 80 / 20 = 4
- Threads = 8 × (1 + 4) = **40 threads** ✅

(Ye ek **heuristic** hai, exact rule nahi. Real systems mein measure karke tune karte hain.)

**Java thread pool types (bonus):** `newFixedThreadPool(n)`, `newCachedThreadPool()` (zaroorat par threads), `newSingleThreadExecutor()`, `newScheduledThreadPool(n)` (timed/periodic tasks).

---

# 3.7 Concurrency vs Parallelism, Multicore aur Amdahl's Law

## 1️⃣ Concurrency vs Parallelism (⭐⭐ bahut poochha jaata hai)

| | **Concurrency** | **Parallelism** |
|---|---|---|
| Matlab | **Kai tasks aage badh rahe hain** (interleaved), zaroori nahi ek hi instant par chal rahe hon | Kai tasks **bilkul ek hi time par** physically chal rahe hain |
| CPU chahiye | **1 core bhi kaafi** (time slicing) | **Kam se kam 2 cores / processing units** |
| Focus | Task ko **handle/structure** karna | **Speed / throughput** badhana |
| Analogy | **Ek chef 2 dishes** ke beech switch karta hai | **Do chefs** alag-alag dish ek saath banate hain |
| Example | Single-core par browser tabs | 8-core par video encoding |

> Concurrency ke bina parallelism nahi hoti, par **concurrency bina parallelism ke bhi ho sakti hai** (single core).
> Is section ke C-demo mein humne 3 threads chalaye, par meri testing machine mein sirf **1 core** tha. Phir bhi threads **concurrently** chale (parallel nahi). Multi-core par wahi threads **parallel** bhi chalte.

## 2️⃣ Multicore programming ki challenges

1. **Tasks dividing:** kaam ko independent hisson mein todna.
2. **Balance:** sab cores ko barabar kaam.
3. **Data splitting:** data ko alag-alag cores ke liye baantna.
4. **Data dependency:** ek task ko doosre ka output chahiye to sync.
5. **Testing aur debugging** mushkil.

**Do tarah ki parallelism:**
- **Data parallelism:** **same operation**, data ke alag hisso par (jaise array ke alag halves ka sum).
- **Task parallelism:** **alag operations** alag cores par.

## 3️⃣ Amdahl's Law 📐 (⭐ numerical favourite)

Kisi program ka **kuch hissa serial** (parallel nahi ho sakta) hota hai. Wo **speedup ki limit** tay kar deta hai.

```
        Speedup  ≤   1 / ( S  +  (1 − S) / N )

   S = serial fraction (parallel nahi hone wala hissa, 0 se 1)
   N = processing cores ki sankhya
   (1 − S) = parallel hone wala hissa

   Jab N → ∞ :   Max Speedup = 1 / S
```

### ✏️ Solved Example 1

**Q.** Ek application **75% parallel** aur **25% serial** hai. 2 cores aur phir 4 cores par speedup?

- S = 0.25
- **N = 2:** 1 / (0.25 + 0.75/2) = 1 / (0.25 + 0.375) = 1 / 0.625 = **1.6**
- **N = 4:** 1 / (0.25 + 0.75/4) = 1 / (0.25 + 0.1875) = 1 / 0.4375 = **2.2857 ≈ 2.29**
- **N → ∞:** 1 / 0.25 = **4** (kabhi 4x se zyada nahi, chahe kitne bhi cores) ✅

### ✏️ Solved Example 2

**Q.** Kisi program ka 10% hissa serial hai. Maximum speedup kitna mil sakta hai?

- S = 0.1 ⇒ Max = 1 / 0.1 = **10x** ✅

### ✏️ Solved Example 3 (reverse)

**Q.** 8 cores par **4x speedup** chahiye. Program ka kitna % parallel hona chahiye?

- 4 = 1 / (S + (1 − S)/8) ⇒ S + (1 − S)/8 = 1/4
- Dono taraf 8 se multiply: 8S + (1 − S) = 2 ⇒ 7S + 1 = 2 ⇒ **S = 1/7 ≈ 0.1429**
- Parallel hissa = 1 − 1/7 = 6/7 ≈ **85.7%** ✅

👉 **Insight:** Cores badhane se fayda **diminishing** hota hai. Serial hissa kam karna zyada important hai.

### 📝 Practice Problems

1. S = 0.5 (50% serial), N = 4. Speedup?
2. S = 0.2, N = 5. Speedup?
3. S = 0.05 ho to maximum possible speedup?
4. 60% parallel program (S = 0.4), infinite cores. Max speedup?
5. 90% parallel program, 8 cores. Speedup?
6. (Pool sizing) 4 cores, har task mein W/C = 9. Pool size?

**Answers:**

1. 1 / (0.5 + 0.5/4) = 1 / (0.5 + 0.125) = 1 / 0.625 = **1.6**
2. 1 / (0.2 + 0.8/5) = 1 / (0.2 + 0.16) = 1 / 0.36 = **2.78**
3. 1 / 0.05 = **20**
4. 1 / 0.4 = **2.5**
5. S = 0.1: 1 / (0.1 + 0.9/8) = 1 / (0.1 + 0.1125) = 1 / 0.2125 = **4.71**
6. 4 × (1 + 9) = **40 threads**

> 📌 **Note:** Amdahl ka law **ideal case** maanta hai (thread overhead, synchronization cost ignore). Real speedup usually isse kam hota hai.

---

# 💻 Code: C (pthreads), Python, Java

## 1️⃣ C (POSIX threads): shared data vs private stack

```c
/* thr_basic.c -- pthreads: shared data vs private stack
   Compile: gcc thr_basic.c -o thr_basic -pthread                    */
#define _GNU_SOURCE
#include <stdio.h>
#include <pthread.h>
#include <unistd.h>
#include <sys/syscall.h>

int shared = 0;                       /* global: SAB threads ke liye ek hi copy (Data section) */

void *worker(void *arg) {
    int id    = *(int *)arg;
    int local = id * 10;              /* local: har thread ke APNE stack par */
    shared += 1;                      /* (yahan race ho sakti hai, abhi demo ke liye theek) */
    printf("Thread %d: PID=%d, TID=%ld, &local=%p, local=%d\n",
           id, getpid(), (long)syscall(SYS_gettid), (void *)&local, local);
    return NULL;
}

int main(void) {
    pthread_t t[3];
    int ids[3] = {1, 2, 3};

    printf("main : PID=%d, TID=%ld\n", getpid(), (long)syscall(SYS_gettid));
    for (int i = 0; i < 3; i++)
        pthread_create(&t[i], NULL, worker, &ids[i]);   /* thread banao */
    for (int i = 0; i < 3; i++)
        pthread_join(t[i], NULL);                       /* thread ke khatam hone ka wait */

    printf("main : shared = %d (teeno threads ne ek hi variable badla)\n", shared);
    return 0;
}
```

**Output (x86-64 Linux par test kiya hua; PID/TID/addresses har run mein alag, aur threads ka print order badal sakta hai):**

```
main : PID=430, TID=430
Thread 1: PID=430, TID=431, &local=0x7f2d75ffeea0, local=10
Thread 2: PID=430, TID=432, &local=0x7f2d757fdea0, local=20
Thread 3: PID=430, TID=433, &local=0x7f2d74ffcea0, local=30
main : shared = 3 (teeno threads ne ek hi variable badla)
```

**Observations:**
1. **PID same (430)** hai, sab threads ek hi process ke hain. **TID alag** (431, 432, 433). Main thread ka TID = PID.
2. Har thread ke `&local` **alag addresses** hain ⇒ **har thread ka apna stack**.
3. `shared` global ek hi hai ⇒ teeno ne usse badla (`0 → 3`).

**pthreads ke main functions:**

| Function | Kaam |
|---|---|
| `pthread_create(&tid, attr, func, arg)` | Naya thread banao (success par 0 return) |
| `pthread_join(tid, &ret)` | Thread ke khatam hone ka wait |
| `pthread_exit(ret)` | Current thread khatam karo |
| `pthread_self()` | Current thread ka ID |
| `pthread_mutex_lock/unlock(&m)` | Mutex lock/unlock (Section 5) |

## 2️⃣ C: Race condition ka live demo (lock ke bina vs mutex ke saath)

*(Ye Section 5 (Synchronization) ka preview hai. Dekho kyun locks zaroori hain.)*

```c
/* race.c -- race condition (lock ke bina) vs mutex (lock ke saath)
   Compile: gcc race.c -o race -pthread                              */
#include <stdio.h>
#include <pthread.h>

#define N 10000000

long counter_unsafe = 0;
long counter_safe   = 0;
pthread_mutex_t lock = PTHREAD_MUTEX_INITIALIZER;

void *unsafe_inc(void *arg) {
    for (int i = 0; i < N; i++)
        counter_unsafe++;                 /* read -> add -> write: 3 steps, beech mein switch ho sakta hai */
    return NULL;
}

void *safe_inc(void *arg) {
    for (int i = 0; i < N; i++) {
        pthread_mutex_lock(&lock);        /* critical section shuru */
        counter_safe++;
        pthread_mutex_unlock(&lock);      /* critical section khatam */
    }
    return NULL;
}

int main(void) {
    pthread_t a, b;

    pthread_create(&a, NULL, unsafe_inc, NULL);
    pthread_create(&b, NULL, unsafe_inc, NULL);
    pthread_join(a, NULL); pthread_join(b, NULL);
    printf("Bina lock : expected %d, mila %ld\n", 2 * N, counter_unsafe);

    pthread_create(&a, NULL, safe_inc, NULL);
    pthread_create(&b, NULL, safe_inc, NULL);
    pthread_join(a, NULL); pthread_join(b, NULL);
    printf("Mutex ke saath: expected %d, mila %ld\n", 2 * N, counter_safe);
    return 0;
}
```

**Output (compile `gcc -O0`; maine 4 baar chalaya, "Bina lock" ka result har baar alag aur 20000000 se kam aaya):**

```
Bina lock : expected 20000000, mila 14940887      (doosre runs: 16052614, 13928602, 11865681)
Mutex ke saath: expected 20000000, mila 20000000  (har run mein sahi)
```

**Kyun galat aaya?** `counter++` ek step nahi, 3 steps hai: **load → add → store**. Do threads ne ek hi purani value load ki, dono ne +1 kiya, dono ne wahi value store ki ⇒ **ek increment kho gaya (lost update)**. Mutex se ek time par sirf ek thread ye 3 steps chalata hai.

> ⚠️ **Dhyan:** Race ka result **non-deterministic** hota hai. Kabhi-kabhi (kam iterations par) sahi bhi aa sakta hai, par bug phir bhi hai. Meri testing machine mein **sirf 1 core** tha, phir bhi race hui, kyunki OS thread ko beech mein preempt kar deta hai. **Race ke liye multicore zaroori nahi.**

## 3️⃣ Python: threading aur ThreadPoolExecutor

```python
# thr_py.py -- Python threads: I/O-bound kaam mein fayda, aur ThreadPoolExecutor
import threading, time
from concurrent.futures import ThreadPoolExecutor

def io_task(n):
    time.sleep(1)                       # I/O ka wait (jaise network/disk)
    return n * n

# 1) Sequential: 4 tasks ek ke baad ek
start = time.time()
seq = [io_task(i) for i in range(4)]
print(f"Sequential : {seq}  time = {time.time() - start:.1f} sec")

# 2) 4 threads, har ek apna task
start = time.time()
results = [None] * 4
def run(i):
    results[i] = io_task(i)
threads = [threading.Thread(target=run, args=(i,)) for i in range(4)]
for t in threads: t.start()             # sab threads shuru
for t in threads: t.join()              # sab ka wait
print(f"4 threads  : {results}  time = {time.time() - start:.1f} sec")

# 3) Thread pool: 3 workers, 6 tasks
start = time.time()
with ThreadPoolExecutor(max_workers=3) as pool:
    out = list(pool.map(io_task, range(6)))      # 6 tasks, sirf 3 threads reuse
print(f"Pool (3 workers, 6 tasks): {out}  time = {time.time() - start:.1f} sec")
```

**Output (Python 3.12 par test kiya hua):**

```
Sequential : [0, 1, 4, 9]  time = 4.0 sec
4 threads  : [0, 1, 4, 9]  time = 1.0 sec
Pool (3 workers, 6 tasks): [0, 1, 4, 9, 16, 25]  time = 2.0 sec
```

**Samajh:**
- 4 tasks × 1 sec: sequential = **4 sec**, 4 threads = **1 sec** (wait ek saath overlap hua).
- Pool mein **3 workers, 6 tasks**: 2 rounds × 1 sec = **2 sec** (workers reuse hue).

> ⚠️ **Python GIL (Global Interpreter Lock):** Standard CPython mein ek time par **sirf ek thread Python bytecode chalata hai**. Isliye **CPU-bound** kaam (heavy computation) mein threads se speedup **nahi** milta. Uske liye **`multiprocessing`** use karo. **I/O-bound** kaam (network, disk, sleep) mein threads bahut kaam aate hain. (Python 3.13+ mein experimental "free-threaded" build bhi hai.)

## 4️⃣ Java: Thread, join aur thread pool

```java
// ThreadDemo.java -- Thread, Runnable, join aur thread pool (ExecutorService)
// Compile: javac ThreadDemo.java     Run: java ThreadDemo
// (Java 11+ mein seedha bhi chal sakta hai: java ThreadDemo.java)
import java.util.ArrayList;
import java.util.List;
import java.util.concurrent.*;

public class ThreadDemo {
    public static void main(String[] args) throws Exception {

        // 1) Thread + Runnable (lambda) + join
        Thread t1 = new Thread(() ->
            System.out.println("t1 chal raha hai: " + Thread.currentThread().getName()));
        t1.setName("worker-A");
        System.out.println("t1 state (start se pehle): " + t1.getState());   // NEW
        t1.start();                                                         // NEW -> RUNNABLE
        t1.join();                                                          // main ruk ke wait karta hai
        System.out.println("t1 state (khatam ke baad): " + t1.getState());   // TERMINATED

        // 2) Thread pool: 2 workers, 5 tasks
        ExecutorService pool = Executors.newFixedThreadPool(2);
        List<Future<Integer>> futures = new ArrayList<>();
        for (int i = 0; i < 5; i++) {
            final int n = i;
            futures.add(pool.submit(() -> n * n));     // task queue mein gaya
        }
        int sum = 0;
        for (Future<Integer> f : futures) sum += f.get();   // result ka wait
        System.out.println("0^2 + 1^2 + 2^2 + 3^2 + 4^2 = " + sum);
        pool.shutdown();                               // pool band
    }
}
```

**Output (Java 21 par `java ThreadDemo.java` se test kiya hua):**

```
t1 state (start se pehle): NEW
t1 chal raha hai: worker-A
t1 state (khatam ke baad): TERMINATED
0^2 + 1^2 + 2^2 + 3^2 + 4^2 = 30
```

**Java mein thread banane ke 2 main tareeke:** (1) `Thread` class extend karke `run()` override, (2) **`Runnable`** implement karke `new Thread(runnable)` (ye better hai, kyunki Java mein multiple inheritance nahi). `start()` naya thread banata hai, **`run()` ko seedha call karne se naya thread nahi banta**, wo normal method call hai ⚠️.

## 5️⃣ Linux commands (threads dekhne ke liye)

| Command | Kya dikhata hai |
|---|---|
| `ps -T -p <pid>` | Us process ke **saare threads** (SPID column = thread ID) |
| `ps -eLf` | Saare threads, **LWP** (thread ID) aur **NLWP** (threads ki sankhya) ke saath |
| `top -H` | Process ki jagah **threads** dikhata hai |
| `grep Threads /proc/<pid>/status` | Us process ke threads ki sankhya |
| `nproc` | CPU cores ki sankhya |
| `lscpu` | CPU ki detail (cores, threads per core) |

```bash
$ ps -T -p 2345
  PID  SPID TTY          TIME CMD
 2345  2345 ?        00:00:01 myserver
 2345  2346 ?        00:00:00 myserver
 2345  2347 ?        00:00:00 myserver      # (typical output; PID same, SPID alag)
```

---

# 🎤 Interview Corner

🔥 = very frequently asked   ⭐ = sometimes asked

**Q1 🔥 Thread kya hai aur kyun use karte hain?**
> "Thread process ke andar execution ki lightweight unit hai. Same process ke threads code, data, heap aur open files share karte hain, par apna stack, registers aur program counter rakhte hain. Hum responsiveness badhane, resource sharing, kam overhead aur multicore ka fayda uthane ke liye threads use karte hain."

**Q2 🔥 Process aur thread mein fark batao.**
> "Process heavyweight hai, uska alag address space hota hai, creation aur context switch costly hote hain, aur communication ke liye IPC chahiye. Thread lightweight hai, address space share karta hai, creation aur switch sasta hai aur seedha shared memory se baat karta hai. Process isolated hote hain, jabki ek thread ka crash poore process ko gira sakta hai."

**Q3 🔥 Threads kya share karte hain aur kya private rakhte hain?**
> "Share karte hain code, data section, heap aur open files. Private hota hai thread ID, program counter, registers aur stack."

**Q4 🔥 User-level aur kernel-level threads mein fark?**
> "User-level threads user-space library manage karti hai, kernel ko unka pata nahi, isliye ye fast hote hain, par ek thread blocking call kare to poora process block hota hai aur multicore use nahi hota. Kernel-level threads kernel manage karta hai, thode slow hain par ek block hone se doosre nahi rukte aur multicore par parallel chalte hain."

**Q5 🔥 Multithreading models batao.**
> "Many-to-one mein kai user threads ek kernel thread par map hote hain, efficient par blocking aur no parallelism. One-to-one mein har user thread ka ek kernel thread hota hai, zyada concurrency par overhead, Linux aur Windows yehi use karte hain. Many-to-many mein kai user threads kam ya barabar kernel threads par multiplex hote hain, flexible par complex."

**Q6 ⭐ Multithreading ke benefits aur challenges?**
> "Benefits: responsiveness, resource sharing, economy aur scalability. Challenges: race conditions aur synchronization, deadlocks, debugging, aur ek thread ke bug se poore process ka crash. Saath mein fork/exec semantics, signal handling aur thread cancellation jaise issues."

**Q7 🔥 Thread pool kya hai aur kyun use karte hain?**
> "Thread pool pehle se bane hue worker threads ka set hai jo task queue se kaam uthate hain. Isse har request par thread banane ka overhead bachta hai, threads ki sankhya control mein rehti hai taaki system overload na ho, aur response fast milta hai."

**Q8 🔥 Concurrency aur parallelism mein fark?**
> "Concurrency mein kai tasks aage badhte hain, interleaved tareeke se, ek core par bhi ho sakta hai. Parallelism mein kai tasks bilkul ek hi time par alag cores par chalte hain. Concurrency structure ke baare mein hai, parallelism speed ke baare mein."

**Q9 ⭐ Thread lifecycle samjhao.**
> "New, Runnable, Running, Blocked ya Waiting, aur Terminated. start() se New se Runnable, scheduler ke chunne par Running. sleep, wait ya I/O par Waiting, event aane par wapas Runnable, aur run() khatam hone par Terminated."

**Q10 ⭐ Thread context switch process se sasta kyun hai?**
> "Kyunki same process ke threads ka address space same hota hai, isliye memory map ya page table badalna aur TLB flush nahi karna padta. Sirf registers, program counter aur stack pointer badalna hota hai."

**Q11 ⭐ Kya single-core system par multithreading useful hai?**
> "Haan. Ek thread I/O ke liye block ho to CPU doosre thread ko mil jaata hai, aur UI responsive rehti hai. Par CPU-bound kaam mein single core par speedup nahi milta."

**Q12 ⭐ Amdahl's Law kya hai?**
> "Ye batata hai ki parallel karne se speedup ki upper limit program ke serial hisse se tay hoti hai. Speedup kam ya barabar 1 divided by S plus 1 minus S by N hota hai, jahan S serial fraction aur N cores hain. Cores badhane par fayda diminishing hota hai."

**Q13 ⭐ Python mein threads se CPU-bound kaam fast kyun nahi hota?**
> "CPython mein GIL hota hai jo ek time par sirf ek thread ko Python bytecode chalane deta hai. CPU-bound kaam ke liye multiprocessing use karte hain, aur I/O-bound ke liye threads theek hain."

### 🪤 Cross-question traps

**Trap 1:** *"Agar ek thread mein segmentation fault aaye to kya sirf wahi thread marega?"*
→ **Nahi, poora process** marega, kyunki saare threads ek hi address space share karte hain.

**Trap 2:** *"Kya threads ka stack bhi share hota hai?"*
→ **Nahi.** Har thread ka apna stack hota hai. Heap, data aur code share hote hain.

**Trap 3:** *"Zyada threads banao, program utna fast chalega na?"*
→ **Nahi.** CPU-bound kaam mein cores se zyada threads sirf context-switch overhead badhate hain. Amdahl's law bhi limit lagata hai, aur zyada threads ka matlab zyada synchronization aur memory bhi.

**Trap 4:** *"Multithreading aur parallelism same hain?"*
→ **Nahi.** Single core par multithreading concurrency deta hai, parallelism nahi.

**Trap 5:** *"Java mein `t.run()` aur `t.start()` mein kya fark?"*
→ `start()` **naya thread banata hai** aur us thread mein `run()` chalata hai. `run()` seedha call karne par wo **current thread mein normal method call** ki tarah chalta hai.

---

# 📝 MCQ Practice

**Q1.** Same process ke threads ke beech niche mein se kaun sa **share nahi** hota?
(A) Code section  (B) Heap  (C) Stack  (D) Open files
**Ans: (C)**: Har thread ka apna stack hota hai.

**Q2.** Thread ko aksar kya kehte hain?
(A) Heavyweight process  (B) Lightweight process  (C) Daemon  (D) Zombie
**Ans: (B)**

**Q3.** Many-to-one model mein ek user thread blocking system call kare to?
(A) Sirf wahi thread block hota hai  (B) Poora process block ho jaata hai  (C) Kuch nahi hota  (D) Process terminate ho jaata hai
**Ans: (B)**: Sab user threads ek hi kernel thread par hain.

**Q4.** Kaun sa model multicore par true parallelism deta hai aur Linux/Windows use karte hain?
(A) Many-to-one  (B) One-to-one  (C) Green threads  (D) Cooperative
**Ans: (B)**

**Q5.** Same process ke do threads ke beech context switch process switch se fast kyun hota hai?
(A) Threads ke paas registers nahi hote  (B) Address space nahi badalna padta  (C) Threads kernel mein nahi chalte  (D) Threads ka PCB nahi hota
**Ans: (B)**: Same address space ki wajah se page table/TLB switch nahi hota.

**Q6.** User-level threads kaun manage karta hai?
(A) Kernel scheduler  (B) Hardware  (C) User-space thread library  (D) Dispatcher
**Ans: (C)**: Kernel ko unka pata hi nahi hota.

**Q7.** Thread pool ka main fayda kya hai?
(A) Threads ko process mein badalna  (B) Har request par thread banane ka overhead bachana aur threads ki sankhya control karna  (C) Memory ko bada karna  (D) Context switch hatana
**Ans: (B)**

**Q8.** Ek program 50% serial hai. Infinite cores par maximum speedup kitna?
(A) 1  (B) 2  (C) 4  (D) Infinite
**Ans: (B)**: 1 / S = 1 / 0.5 = 2.

**Q9.** Ek program 25% serial hai. 2 cores par Amdahl ke hisaab se speedup?
(A) 1.33  (B) 1.6  (C) 2  (D) 4
**Ans: (B)**: 1 / (0.25 + 0.75/2) = 1 / 0.625 = 1.6.

**Q10.** Kaun sa statement sahi hai?
(A) Concurrency ke liye multiple cores zaroori hain  (B) Parallelism ke liye multiple processing units chahiye  (C) Concurrency aur parallelism same hain  (D) Parallelism single core par bhi ho sakta hai
**Ans: (B)**

**Q11.** Java mein `new Thread(...)` ke baad aur `start()` se pehle thread ki state kya hoti hai?
(A) RUNNABLE  (B) NEW  (C) WAITING  (D) BLOCKED
**Ans: (B)**

**Q12.** Java mein thread `sleep(1000)` kare to uski state kya hogi?
(A) BLOCKED  (B) WAITING  (C) TIMED_WAITING  (D) TERMINATED
**Ans: (C)**: Timeout ke saath wait hai.

**Q13.** Kaun sa issue multithreading ka **disadvantage** hai?
(A) Responsiveness  (B) Resource sharing  (C) Race condition aur synchronization problems  (D) Economy
**Ans: (C)**: Baaki teen benefits hain.

---

# ⚡ Quick Revision Cheat-sheet

- **Thread** = process ke andar lightweight execution unit. **Shared:** code, data, heap, open files. **Private:** TID, PC, registers, **stack**. Control block: **TCB**.
- **Process vs Thread:** process = isolated, heavy, slow switch, IPC chahiye. Thread = shared address space, light, fast switch, seedha shared memory, **par ek thread crash = process crash**.
- **ULT** (library manage, fast, **ek block = sab block**, no multicore) vs **KLT** (kernel manage, slower, **sirf wahi block**, multicore parallel).
- **Models:** **Many-to-One** (efficient, blocking problem, no parallelism) · **One-to-One** (Linux/Windows, parallel, overhead) · **Many-to-Many** (flexible, complex).
- **Benefits:** responsiveness, resource sharing, economy, scalability. **Issues:** race conditions, deadlock, debugging, fork/exec/signal/cancellation semantics.
- **Thread states:** New → Runnable → Running → Blocked/Waiting → Terminated. Java: NEW, RUNNABLE, BLOCKED, WAITING, TIMED_WAITING, TERMINATED.
- **Thread pool:** fixed workers + task queue. Fayda: no creation overhead, controlled threads. Size: CPU-bound ≈ cores, I/O-bound ≈ **cores × (1 + W/C)**.
- **Concurrency** (interleaved, 1 core bhi chalega) vs **Parallelism** (simultaneous, multiple cores).
- **Amdahl:** Speedup = **1 / (S + (1−S)/N)**, max = **1/S**.
- **Python:** GIL ⇒ threads I/O-bound ke liye, CPU-bound ke liye `multiprocessing`. **Java:** `start()` thread banata hai, `run()` nahi.

---

## ✅ Section 3 (Threads & Multithreading) complete!

## ➡️ Next: Section 4: CPU Scheduling (Part A)

**Scheduling criteria (CPU utilization, throughput, turnaround, waiting, response time), CPU burst vs I/O burst, preemptive vs non-preemptive, scheduling formulas (AT, BT, CT, TAT, WT, RT), FCFS, SJF (non-preemptive), SRTF (preemptive SJF), convoy effect. Fully solved numericals with Gantt charts.**

Ready ho to **"next"** bolo. 🚀
