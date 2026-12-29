# 📘 Operating Systems — Section 2: Process Management (Part A)

> **Is part mein (Part A):**
> 2.1 Program vs Process
> 2.2 Process ka Memory Layout (Text, Data, BSS, Heap, Stack)
> 2.3 Process States aur State Diagram
> 2.4 PCB (Process Control Block)
> 2.5 Context Switching
> 2.6 Schedulers (Long / Short / Medium-term) aur Dispatcher
>
> **Next part (Part B):** Process creation (`fork`, `exec`, `wait`), zombie aur orphan processes, process termination, C code

---

## 📑 Index

1. [2.1 Program vs Process](#21-program-vs-process)
2. [2.2 Process ka Memory Layout](#22-process-ka-memory-layout)
3. [2.3 Process States](#23-process-states-aur-state-diagram)
4. [2.4 PCB](#24-pcb-process-control-block)
5. [2.5 Context Switching](#25-context-switching)
6. [2.6 Schedulers aur Dispatcher](#26-schedulers-aur-dispatcher)
7. [Interview Corner](#-interview-corner-part-a)
8. [MCQ Practice](#-mcq-practice-part-a)
9. [Quick Revision Cheat-sheet](#-quick-revision-cheat-sheet-part-a)

---

# 2.1 Program vs Process

## 1️⃣ Ye kya hai?

- **Program:** disk par pada **executable file**, yaani instructions ka collection. Ye **passive entity** hai (khud kuch nahi karta).
- **Process:** **program in execution**, yaani jab program memory mein load hoke chalna shuru karta hai. Ye **active entity** hai. Process ke paas hota hai: **Program Counter (PC)**, CPU registers, memory (code, data, heap, stack), open files, aur ek **state**.

> 📝 **One-liner:** *"Program = passive (disk par file). Process = active (memory mein execution mein)."*

Ek hi program ke **multiple processes** ho sakte hain. Jaise Chrome ke 3 windows kholne par 3 alag processes (har ek ka apna PC, apni memory, apna PID), jabki program (chrome.exe) ek hi hai.

## 2️⃣ Real-life analogy: Recipe aur Cooking 👨‍🍳

| Kitchen | Computer |
|---|---|
| **Recipe book mein likhi biryani ki recipe** (shelf par pari hai) | **Program** (disk par file) |
| **Chef actual mein biryani bana raha hai**, ingredients, gas, timing, abhi 3rd step par hai | **Process** (PC, registers, memory, state) |
| Do chef alag kitchens mein **wahi recipe** bana rahe hain | Ek program ke **do processes** |

Recipe kabhi "cook" nahi hoti. Cooking ek **activity** hai jiski **current state** (kaunsa step chal raha hai) hoti hai. Process bhi wahi hai.

## 3️⃣ Kyun zaroori hai? (Process ka concept kyun?)

OS ko **ek unit** chahiye jisse wo:

- CPU time **schedule** kar sake,
- memory aur resources **allocate** kar sake,
- ek program ko doosre se **isolate/protect** kar sake,
- program ki **current progress track** kar sake (taaki rok ke wapas chalu kar sake).

Sirf "program" (static file) se ye sab possible nahi. Isliye OS ki nazar mein **process = unit of work / unit of resource ownership**.

## 4️⃣ Comparison: Program vs Process (⭐ frequently asked)

| | **Program** | **Process** |
|---|---|---|
| Nature | **Passive** (file) | **Active** (execution) |
| Kahan rehta hai | **Secondary storage** (disk) | **Main memory (RAM)** + CPU |
| Lifetime | Jab tak delete na karo | Execution shuru se khatam tak |
| Resources | Koi nahi (sirf disk space) | CPU, memory, files, I/O devices |
| Example | `chrome.exe`, `a.out` | Chrome ka running instance |
| Count | Ek | Ek program ke **kai** processes |
| Identity | File name | **PID** + PCB |

> 📌 **Terminology:** Batch systems "job" bolte hain, time-sharing "task/process". Galvin ki book mein job aur process lagbhag interchangeably use hote hain.

## ❌ Common mistakes & confusions (2.1)

- **"Program aur process same hain"** ❌. Program file hai, process uska chalta hua instance.
- **"Ek program = ek process"** ❌. Ek program ke kai processes ho sakte hain.
- Process sirf **code** nahi hota: code + data + stack + heap + CPU state (PC, registers) + resources.

---

# 2.2 Process ka Memory Layout

## 1️⃣ Ye kya hai?

Jab program process ban ke memory mein load hota hai to uska memory space **kuch sections (segments)** mein baanta hota hai: **Text, Data, BSS, Heap, Stack**. (Yahan abhi hum **virtual address space** ki baat kar rahe hain, jo process ko apni private, continuous memory ki tarah dikhta hai. Detail Section 8-9 mein.)

## 2️⃣ Analogy: Ek ghar ke kamre 🏠

| Section | Kamra | Kyun |
|---|---|---|
| **Text** | **Instruction manual (almari mein locked)** | Sirf padh sakte ho, badal nahi sakte |
| **Data / BSS** | **Fixed shelves** (global saman) | Size pehle se fix |
| **Heap** | **Extra storage room** jo zaroorat par bada/chhota karte ho | Dynamic |
| **Stack** | **Plates ka stack**: upar rakho, upar se uthao (LIFO) | Function calls |

## 3️⃣ Kyun zaroori hai?

Alag-alag kism ke data ke alag needs hote hain: code read-only (protection + sharing), globals fixed size, dynamic memory ko growth chahiye, function calls ko LIFO structure. Isliye OS aur compiler memory ko sections mein baantte hain.

## 4️⃣ Kaise kaam karta hai? (Layout)

```
 HIGH ADDRESS
 +--------------------------------+
 |  KERNEL SPACE                  |  <- user process yahan nahi ja sakta
 +--------------------------------+
 |  STACK            (grows ↓)    |  function calls, locals, return addresses
 |        |                       |
 |        v                       |
 |      (free space)              |
 |        ^                       |
 |        |                       |
 |  Memory-mapped region          |  shared libraries (libc.so), mmap
 |  HEAP             (grows ↑)    |  malloc(), new
 +--------------------------------+
 |  BSS   (uninitialized globals) |  zero se initialize
 |  DATA  (initialized globals)   |
 +--------------------------------+
 |  TEXT  (program code)          |  read-only
 +--------------------------------+
 LOW ADDRESS
```

*(Ye typical Linux picture hai. Exact placement OS aur architecture par depend karti hai.)*

### Sections ka detail

| Section | Kya store hota hai | Size | Notes |
|---|---|---|---|
| **Text (Code)** | Program ke machine instructions (aur read-only constants jaise string literals) | Fixed | **Read-only**. Ek hi program ke multiple processes text **share** kar sakte hain (memory bachti hai) |
| **Data** | **Initialized** global aur static variables | Fixed | Read-write |
| **BSS** | **Uninitialized** global aur static variables (OS inhe **zero** kar deta hai) | Fixed | Disk file mein sirf size likhi hoti hai, data nahi (file chhoti rehti hai) |
| **Heap** | **Dynamically allocated** memory (`malloc`, `calloc`, `new`) | Runtime par badhta/ghatta hai | **Upar** (high address ki taraf) badhta hai. Programmer khud `free` karta hai |
| **Stack** | Function ke **parameters, local variables, return address, saved registers** | Runtime par badhta/ghatta hai | **Neeche** (low address ki taraf) badhta hai. Automatic |

> 📌 **Textbook difference:** Galvin ke diagram mein 4 sections (text, data, heap, stack) hote hain, **BSS data ke andar** gina jaata hai. Linux/practical books mein **data aur BSS alag** dikhate hain. Exam mein question ke hisaab se chalo, agar 5 sections poochhe to BSS alag likho.

### Kaunsa variable kahan jaata hai? (⭐ interview + MCQ)

```c
int  g_init = 42;        // DATA   (initialized global)
int  g_uninit;           // BSS    (uninitialized global)
static int s = 5;        // DATA   (initialized static)
const char *p = "hello"; // pointer p -> DATA; string "hello" -> TEXT/read-only area

void func(int a) {       // function ka code -> TEXT
    int local = 1;       // STACK  (a bhi stack par)
    int *h = malloc(4);  // h (pointer) -> STACK;  malloc ki hui 4 bytes -> HEAP
}
```

### Stack frame (ek function call ka stack par block)

```
 Higher address
 +------------------------+
 | function arguments     |
 | return address         |  <- call hone par push, return par pop
 | saved registers        |
 | local variables        |
 +------------------------+
 Lower address  (stack pointer yahan)
```

Har function call ke liye ek **naya stack frame** push hota hai, return par pop hota hai (LIFO).

### Stack vs Heap (⭐)

| | **Stack** | **Heap** |
|---|---|---|
| Kaun manage karta hai | **Compiler/CPU automatically** | **Programmer** (`malloc`/`free`) |
| Kya store hota hai | Locals, params, return addresses | Dynamic objects/arrays |
| Speed | **Fast** | Slower (allocation search) |
| Size | Chhota (Linux default ~8 MB, `ulimit -s`) | Bada (RAM/virtual memory tak) |
| Growth | High → **low** address | Low → **high** address |
| Lifetime | Function return par khatam | Jab tak `free` na ho |
| Typical error | **Stack overflow** (infinite recursion) | **Memory leak**, dangling pointer |

## 5️⃣ Code: Memory sections ke addresses dekhna (C)

```c
/* memlayout.c -- process ke memory sections ke addresses dekhna
   Compile: gcc memlayout.c -o memlayout
   Run    : ./memlayout                                           */
#include <stdio.h>
#include <stdlib.h>

int        g_init   = 42;   /* initialized global      -> DATA   */
int        g_uninit;        /* uninitialized global    -> BSS    */
const int  g_const  = 7;    /* read-only constant      -> RODATA (text ke saath) */
static int s_init   = 5;    /* initialized static      -> DATA   */

void recurse(int depth) {
    int x = depth;                                   /* har call ka apna stack frame */
    printf("   depth %d: &x = %p\n", depth, (void *)&x);
    if (depth < 3) recurse(depth + 1);
}

int main(void) {
    int  local = 1;                    /* local variable -> STACK */
    int *heap  = malloc(sizeof(int));  /* malloc          -> HEAP  */

    printf("Text   (main function)    : %p\n", (void *)main);
    printf("Rodata (g_const)          : %p\n", (void *)&g_const);
    printf("Data   (g_init)           : %p\n", (void *)&g_init);
    printf("Data   (s_init, static)   : %p\n", (void *)&s_init);
    printf("BSS    (g_uninit)         : %p\n", (void *)&g_uninit);
    printf("Heap   (malloc)           : %p\n", (void *)heap);
    printf("Stack  (local variable)   : %p\n", (void *)&local);

    printf("\nStack frames (recursion):\n");
    recurse(1);

    free(heap);
    return 0;
}
```

**Output (x86-64 Linux par test kiya hua; exact addresses har run mein alag honge, kyunki OS ASLR se addresses randomize karta hai):**

```
Text   (main function)    : 0x55892a413234
Rodata (g_const)          : 0x55892a414008
Data   (g_init)           : 0x55892a416010
Data   (s_init, static)   : 0x55892a416014
BSS    (g_uninit)         : 0x55892a41601c
Heap   (malloc)           : 0x55893d59a2a0
Stack  (local variable)   : 0x7ffef29b97fc

Stack frames (recursion):
   depth 1: &x = 0x7ffef29b97d4
   depth 2: &x = 0x7ffef29b97a4
   depth 3: &x = 0x7ffef29b9774
```

**Observations:**

1. **Order:** Text < Rodata < Data < BSS < Heap < Stack (low address se high address). Stack sabse upar (`0x7ffe...`).
2. **Stack neeche ki taraf badhta hai:** depth 1 → 2 → 3 par address **ghat raha hai** (`...97d4` → `...97a4` → `...9774`).
3. Har recursive call ne **0x30 = 48 bytes** ka naya frame liya (97d4 − 97a4 = 0x30).

**`size` command se sections ki size:**

```bash
$ size memlayout
   text	   data	    bss	    dec	    hex	filename
   2472	    640	      8	   3120	    c30	memlayout
```

**Mini numerical:** `dec` = text + data + bss = 2472 + 640 + 8 = **3120 bytes** ✅ (hex c30 = 12×256 + 3×16 + 0 = 3120 ✅). Ye program ki **static size** hai. Heap aur stack runtime par aur badhenge.

**Linux commands:**

| Command | Kya dikhata hai |
|---|---|
| `size <binary>` | Text / data / bss ki size |
| `cat /proc/<pid>/maps` | Us process ke memory regions (code, heap, stack, libraries) |
| `ulimit -s` | Stack size limit (KB mein) |

## ❌ Common mistakes & confusions (2.2)

- **"Heap aur stack same hain"** ❌. Stack automatic aur LIFO, heap manual aur dynamic.
- **"Local variable heap par hota hai"** ❌. Local variable stack par hota hai. Sirf `malloc` wali memory heap par hoti hai (pointer khud stack par).
- **Uninitialized global BSS mein aur initialized Data mein** jaata hai, dono alag sections hain.
- **Text section read-only hai.** Isse likhne ki koshish karne par segmentation fault aata hai.
- Heap upar (increasing address) aur stack neeche (decreasing address) badhta hai. Dono ek-doosre ki taraf badhte hain.

---

# 2.3 Process States aur State Diagram

## 1️⃣ Ye kya hai?

Process apni zindagi mein alag-alag **states** se guzarta hai. **State** batati hai ki process abhi kya kar raha hai ya kis cheez ka wait kar raha hai. Ek single CPU par **ek time par ek hi process Running** hota hai, baaki Ready ya Waiting.

## 2️⃣ Analogy: Doctor ka clinic 🏥

| Clinic | Process state |
|---|---|
| Registration form bhar rahe ho | **New** |
| Waiting room mein baithe ho, number ka intezaar | **Ready** |
| Doctor ke cabin mein check-up ho raha hai | **Running** |
| Doctor ne bola: "blood test karwa ke aao" (result ka wait) | **Waiting (Blocked)** |
| Test ho gaya, wapas waiting room mein baithe (cabin turant nahi milta) | **Ready** (Waiting → Ready) |
| Treatment khatam, discharge | **Terminated** |

## 3️⃣ Kyun zaroori hai?

OS ko pata hona chahiye **kaun CPU maang raha hai** (Ready), **kaun I/O ka wait kar raha hai** (Waiting, CPU dena bekaar hai), aur **kaun chal raha hai** (Running). Isse hi **scheduling** aur **CPU utilization** possible hota hai.

## 4️⃣ Kaise kaam karta hai? (5-State Model)

| State | Matlab |
|---|---|
| **New** | Process create ho raha hai (PCB ban raha hai), abhi memory mein admit nahi hua |
| **Ready** | Memory mein hai, **CPU ka intezaar** kar raha hai (sirf CPU chahiye) |
| **Running** | **CPU par instructions execute** ho rahe hain |
| **Waiting / Blocked** | Kisi **event ka wait**: I/O complete hona, signal, resource milna |
| **Terminated (Exit)** | Execution khatam, resources free ho rahe hain |

### State Diagram

```
            admitted                scheduler dispatch
 [ NEW ] ------------> [ READY ] --------------------> [ RUNNING ] ---- exit ---> [ TERMINATED ]
                         ^   ^                              |   |
                         |   +-- interrupt (time quantum ---+   |
                         |       over / preempted)               | I/O or event wait
                         |                                       v
                         +------ I/O or event completion ---- [ WAITING ]
```

### Transitions (6)

| Transition | Kab hota hai | Kaun karta hai |
|---|---|---|
| **New → Ready** | Process admit hua | Long-term scheduler |
| **Ready → Running** | CPU mila | Short-term scheduler + dispatcher |
| **Running → Ready** | **Time quantum khatam** ya **higher-priority process** aaya (preemption) | Timer interrupt / scheduler |
| **Running → Waiting** | Process ne I/O ya event maanga (jaise `read()`) | Process khud (system call) |
| **Waiting → Ready** | I/O ya event **complete** hua | Interrupt (device) |
| **Running → Terminated** | Process ne `exit()` kiya ya kill hua | Process / OS |

### 🚫 Jo transitions possible NAHI hain (⭐ MCQ favourite)

- **Waiting → Running** ❌. I/O khatam hone par process **pehle Ready** mein jaata hai, phir scheduler decide karta hai ki CPU kab mile.
- **Ready → Waiting** ❌. Wait karne ke liye pehle **Running** hona padega (I/O ka request chalte process hi karta hai).
- **New → Running** ❌, **Ready → Terminated** (normally) ❌.

### Queues (kaun si state kis queue mein)

| Queue | Kaun hai |
|---|---|
| **Job queue** | Saare processes jo system mein hain |
| **Ready queue** | Memory mein ready, CPU ka wait kar rahe processes |
| **Device / Wait queues** | Har I/O device ki alag queue, jisme us device ka wait karne wale processes hain |

Ye queues **PCBs ki linked lists** hoti hain.

### Extended model: Suspended states (7-State Model)

Jab memory kam padti hai to OS kuch processes ko **disk par swap out** (suspend) kar deta hai. Isse do extra states aate hain:

| State | Matlab |
|---|---|
| **Ready Suspended** | Ready tha, par memory se swap out hua, disk par hai |
| **Waiting (Blocked) Suspended** | Waiting tha, disk par swap out hua |

Swap out/in **medium-term scheduler** karta hai (2.6 mein).

### Linux mein process states (`ps` ka STAT column)

| Code | Matlab |
|---|---|
| **R** | Running ya Runnable (Ready) |
| **S** | Interruptible sleep (event ka wait, signal se jaag sakta hai) |
| **D** | **Uninterruptible sleep** (aksar disk I/O, signal se nahi jaagta) |
| **T** | Stopped (jaise Ctrl+Z se) |
| **Z** | **Zombie** (terminated par parent ne wait nahi kiya: Part B) |

```bash
$ ps -eo pid,ppid,stat,comm | head -5
  PID  PPID STAT COMMAND
    1     0 Ss   systemd
    2     0 S    kthreadd
  ...                          # (typical output, aapke system par alag hoga)
```

## 5️⃣ 🔢 Numericals

### ✏️ Solved Example 1: State trace

**Q.** Ek process P pehle **3 ms CPU** use karta hai, phir file read karta hai (**5 ms I/O**), phir **2 ms CPU** use karke exit kar jaata hai. State sequence likho aur Running aur Waiting mein kitna time bitaya (Ready queue ka wait ignore karo).

**Solution:**

```
New -> Ready -> Running (3 ms) -> Waiting (5 ms) -> Ready -> Running (2 ms) -> Terminated
```

- Running time = 3 + 2 = **5 ms**
- Waiting time = **5 ms**
- Dhyan do: I/O ke baad **Waiting → Ready → Running** (direct Running nahi).

### ✏️ Solved Example 2: Maximum processes in each state (GATE-style)

**Q.** Ek system mein **10 processes** hain aur **1 CPU**. Har state mein maximum kitne ho sakte hain?

**Solution:**
- **Running:** ek CPU ek time par ek hi process chalata hai, to **max = 1**. (Agar saare blocked hon to Running = 0.)
- **Ready:** ek Running ho aur baaki sab Ready ho sakte hain, to **max = 10 − 1 = 9**.
- **Waiting:** saare 10 ek saath I/O ka wait kar sakte hain (CPU tab idle), to **max = 10**.

**Same question, 4 CPUs:**
- Running max = **4**
- Ready max = 10 − 4 = **6** (jab 4 Running hain aur baaki Ready)
- Waiting max = **10**

---

# 2.4 PCB (Process Control Block)

## 1️⃣ Ye kya hai?

**PCB (Process Control Block)**, jise **Task Control Block** bhi kehte hain, ek **kernel data structure** hai jisme **ek process ke baare mein saari information** store hoti hai. OS ke liye **PCB hi process hai**. Process ko track, schedule aur resume karne ke liye PCB chahiye. Linux mein isse **`task_struct`** kehte hain.

## 2️⃣ Analogy: Patient ki medical file / Student ka admission file 📁

Hospital mein har patient ki ek **file** hoti hai: naam, ID, abhi ka status, reports, kaunsa doctor, pichla treatment. Doctor change ho ya patient ko beech mein rok ke wapas bulana ho, **file se wahin se continue** kar sakte hain. PCB process ki wahi file hai.

## 3️⃣ Kyun zaroori hai?

- **Context switch** mein process ka state **save** aur **restore** karna padta hai. Kahan save karoge? **PCB mein.**
- OS ko pata hona chahiye process kaun hai (PID), kis state mein hai, kitni memory use kar raha hai, kaunsi files khuli hain.
- Scheduler, memory manager, file system sab PCB se hi information lete hain.

## 4️⃣ Kaise kaam karta hai? PCB ke contents

```
 +--------------------------------+
 | Process ID (PID)               |  <- identity
 | Parent PID (PPID)              |
 | Process STATE (Ready/Run/...)  |
 +--------------------------------+
 | Program Counter (PC)           |  <- CPU context
 | CPU registers (acc, SP, ...)   |    (context switch par save/restore)
 +--------------------------------+
 | Scheduling info:               |
 |   priority, queue pointers,    |
 |   scheduling parameters        |
 +--------------------------------+
 | Memory-management info:        |
 |   base/limit registers,        |
 |   page table / segment table   |
 +--------------------------------+
 | Accounting info:               |
 |   CPU time used, time limits,  |
 |   job/process numbers          |
 +--------------------------------+
 | I/O status info:               |
 |   open files list, I/O devices |
 |   allocated to this process    |
 +--------------------------------+
```

| Field | Kaam |
|---|---|
| **PID, PPID** | Process ki pehchaan aur parent |
| **Process state** | New/Ready/Running/Waiting/Terminated |
| **Program counter** | Agli instruction ka address, jahan se resume karna hai |
| **CPU registers** | Process ke register values (accumulator, stack pointer, index registers, flags) |
| **Scheduling info** | Priority, ready/wait queue ke pointers |
| **Memory-management info** | Process ki memory kahan hai: page table, base/limit |
| **Accounting info** | Kitna CPU time use hua, time limits |
| **I/O status info** | Khuli files, allocated devices |

- **Process table** = saare PCBs ka collection (kernel memory mein, **user ke access se bahar**).
- PCBs **ready queue / wait queues mein linked list** ki tarah jude hote hain.

**Linux command:** `cat /proc/<pid>/status` (us process ki PCB ka kuch hissa dikhata hai):

```bash
$ grep -E '^(Name|State|Pid|PPid)' /proc/self/status
Name:	grep
State:	R (running)
Pid:	421
PPid:	409
```
*(Pid aapke system par alag hoga.)*

## ❌ Common mistakes & confusions (2.4)

- **"PCB process ke code ko store karta hai"** ❌. PCB **metadata** store karta hai (state, registers, pointers). Code/data process ki memory mein hota hai.
- **"PCB user space mein hota hai"** ❌. PCB **kernel memory** mein hota hai.
- **PCB har process ka alag** hota hai. Process banne par PCB create hota hai, khatam hone par delete.

---

# 2.5 Context Switching

## 1️⃣ Ye kya hai?

**Context switch** = CPU ko ek process se doosre process ko dene ki process, jisme **purane process ka context (state) save** karte hain aur **naye process ka context restore** karte hain. **Context = PCB mein stored information** (PC, registers, memory info).

> ⚠️ **Context switch pure overhead hai.** Switch ke dauran system **koi useful kaam nahi karta.**

## 2️⃣ Analogy: Exhibition mein chess player ♟️

Ek grandmaster 10 boards par saath khel raha hai. Ek board se doosre par jaate waqt wo **pichli position yaad** rakhta hai (save) aur naye board ki **position yaad karta hai** (restore). Is switch mein khud koi chaal nahi chali, bas time laga. Ye overhead hai.

## 3️⃣ Kyun zaroori hai?

Multiprogramming aur time-sharing ke liye CPU ko processes ke beech rotate karna hi padta hai. Bina context save kiye, jab process dobara chalega to wo **wahin se nahi, shuru se** (ya galat state mein) chalega.

## 4️⃣ Kaise kaam karta hai?

**Kab hota hai?** Timer interrupt (quantum khatam), process ka I/O ke liye block hona, higher priority process aana, ya process ka exit.

```
  P0 chal raha hai (user mode)
        |
        |  interrupt / system call
        v
  KERNEL:
   1. P0 ka CPU context (PC, registers) -> PCB0 mein SAVE
   2. PCB0.state = Ready (ya Waiting)  [Running se]
   3. Scheduler agla process chunta hai (P1)
   4. Memory map badlo (P1 ka page table load; TLB flush/switch)
   5. P1 ka saved context PCB1 se -> CPU registers mein RESTORE
   6. PCB1.state = Running
        |
        v   (return to user mode)
  P1 wahin se chalta hai jahan pehle ruka tha

  Time :  [ P0 running ] [ switch overhead ] [ P1 running ] [ switch ] [ P0 ] ...
                          (koi useful kaam nahi)
```

**Context switch ki cost kis par depend karti hai?**
- Registers ki sankhya (zyada registers = zyada save/restore)
- Memory-management setup (page table switch, **TLB flush**)
- **Cache pollution:** naye process ka data cache mein nahi hota, to shuru mein cache misses
- Hardware support: kuch CPUs mein multiple register sets hote hain, to switch sirf pointer badalna hota hai

Typical cost **kuch microseconds** hoti hai (hardware aur OS par depend). Isliye time quantum itna chhota nahi rakhte ki overhead hi sab kha jaye.

### Mode switch vs Context switch vs Thread switch

| | **Mode switch** | **Context (process) switch** | **Thread switch** (Section 3) |
|---|---|---|---|
| Kya badalta hai | CPU ka user ↔ kernel mode | Poora process (registers + address space) | Thread (same process ke andar) |
| PCB save/restore | ❌ | ✅ | Thread control block |
| Memory map badalna | ❌ | ✅ (TLB flush etc.) | ❌ (same address space) |
| Cost | **Kam** | **Zyada** | Beech ka (process switch se sasta) |

## 5️⃣ 🔢 Numericals: Context switch overhead

### 📐 Formula

Agar **time quantum = q** aur **context switch time = s** hai, to ek cycle mein useful kaam q aur overhead s:

```
   CPU efficiency (useful fraction) = q / (q + s)
   Overhead fraction                = s / (q + s)
```

### ✏️ Solved Example 1

**Q.** q = 4 ms, s = 1 ms. CPU efficiency aur overhead?

- Ek cycle = q + s = 4 + 1 = 5 ms
- Efficiency = 4 / 5 = **0.8 = 80%**
- Overhead = 1 / 5 = **20%** ✅

### ✏️ Solved Example 2

**Q.** q = 100 ms, s = 1 ms. CPU efficiency?

- Efficiency = 100 / (100 + 1) = 100 / 101 = 0.990099 ≈ **99.01%**
- Overhead ≈ **0.99%** ✅

👉 **Insight:** q bada karo to overhead kam, par bahut bada q hone par **response time kharab** (interactive users ko wait). Isliye balance chahiye (Section 4: Round Robin).

### 📝 Practice Problems

1. q = 20 ms, s = 2 ms. CPU efficiency?
2. s = 1 ms hai. Efficiency **kam se kam 95%** chahiye to minimum q kitna?
3. 8 processes, **2 CPUs**. Max kitne Running, Ready, Waiting ho sakte hain?
4. Ek system mein **100 context switches per second** hote hain, har switch **0.5 ms** ka hai. Overhead kitna %?
5. Ek process: **4 ms CPU → 6 ms I/O → 3 ms CPU**. State sequence likho aur total Running aur Waiting time batao.

**Answers:**

1. 20 / (20 + 2) = 20/22 = **90.91%**
2. q / (q + 1) ≥ 0.95 ⇒ q ≥ 0.95q + 0.95 ⇒ 0.05q ≥ 0.95 ⇒ **q ≥ 19 ms** (check: 19/20 = 0.95 ✅)
3. Running max = **2**, Ready max = 8 − 2 = **6**, Waiting max = **8**
4. Overhead per second = 100 × 0.5 ms = 50 ms. 50 ms / 1000 ms = **5%**
5. `New → Ready → Running (4 ms) → Waiting (6 ms) → Ready → Running (3 ms) → Terminated`. Running = 4 + 3 = **7 ms**, Waiting = **6 ms**

## ❌ Common mistakes & confusions (2.5)

- **"Context switch = mode switch"** ❌. System call mein mode switch hota hai par process wahi rehta hai. Context switch mein process badalta hai.
- **"Context switch useful kaam hai"** ❌. Ye pure overhead hai.
- **"Context switch ek system call hai"** ❌. Kernel (scheduler) karta hai, kisi interrupt ya system call ke baad.
- Context switch ka time **fixed nahi**, hardware aur OS par depend karta hai.

---

# 2.6 Schedulers aur Dispatcher

## 1️⃣ Ye kya hai?

**Scheduler** OS ka wo component hai jo **decide karta hai ki kaun sa process kab aur kahan jayega** (memory mein aaye, CPU par chale, swap out ho).

3 types ke schedulers hain: **Long-term**, **Short-term**, **Medium-term**.
**Dispatcher** wo module hai jo short-term scheduler ke chune process ko **actual mein CPU de deta hai**.

## 2️⃣ Analogy: Airport 🛫

| Airport | OS |
|---|---|
| **Check-in counter**: kaun se passengers terminal ke andar jaayenge (limit hai) | **Long-term scheduler** |
| **Gate staff**: boarding ke liye agla passenger kaun | **Short-term scheduler** |
| **Lounge se gate par laana / hatana** | **Medium-term scheduler** (swap) |
| Passenger ko **actually plane mein bithana aur gate band karna** | **Dispatcher** |

## 3️⃣ Kyun zaroori hai?

- Memory aur CPU **limited** hain, processes **zyada**. OS ko decide karna padta hai kaun pehle.
- CPU idle na rahe, memory overload na ho, system responsive rahe.

## 4️⃣ Kaise kaam karta hai?

### Pehle: CPU-bound vs I/O-bound processes

| | **I/O-bound** | **CPU-bound** |
|---|---|---|
| Zyada time kahan | **I/O mein** | **Computation** mein |
| CPU bursts | **Chhote aur kai** | **Lambe aur kam** |
| Example | Text editor, web browser, file copy | Video encoding, scientific simulation |

Agar saare processes I/O-bound hon to CPU idle rahega. Agar saare CPU-bound hon to I/O devices idle aur ready queue lambi. **Acha scheduler dono ka mix rakhta hai.**

### Queueing diagram (ek nazar mein)

```
  Job pool (disk)
       |
       |  [LONG-TERM scheduler]  (kaun memory mein aaye)
       v
  +-----------+     [SHORT-TERM scheduler]     +-----+
  | READY     | ---------------------------->  | CPU |----> exit
  | QUEUE     |        (+ dispatcher)          +-----+
  +-----------+                                  |  |
       ^   ^                                     |  |
       |   |    time quantum over / preempted    |  | I/O request
       |   +-------------------------------------+  v
       |                                        +-----------+
       +----------------------------------------| I/O queue |  (device kaam khatam karta hai)
                    I/O complete                +-----------+

  [MEDIUM-TERM scheduler]: memory kam pade to kuch processes ko disk par
  swap OUT karta hai, baad mein swap IN.
```

### A) Long-Term Scheduler (Job Scheduler)

- Decide karta hai **kaun se processes job pool (disk) se memory ke Ready queue mein aayenge** (admit).
- **Degree of multiprogramming control** karta hai (memory mein kitne processes).
- **Kam baar** chalta hai (seconds ya minutes mein ek baar). Isliye slow ho sakta hai.
- **I/O-bound aur CPU-bound ka acha mix** select karta hai.
- **Time-sharing systems (UNIX, Windows)** mein aksar **long-term scheduler hota hi nahi**: har naya process seedha memory mein jaata hai (limit users/hardware se).

### B) Short-Term Scheduler (CPU Scheduler)

- Ready queue se **ek process chunta hai jise CPU milega**.
- **Bahut frequently** chalta hai (har kuch milliseconds mein, har context switch par). Isliye **bahut fast** hona chahiye.
- CPU scheduling algorithms (FCFS, SJF, RR...) yahin use hote hain: **Section 4**.

### C) Medium-Term Scheduler

- Memory ka load kam karne ke liye kuch processes ko **memory se disk par swap out (suspend)** karta hai, aur baad mein **swap in** karta hai.
- **Degree of multiprogramming kam** karta hai.
- Time-sharing systems mein use hota hai. (Swapping ka detail Section 8.)

### Comparison table (⭐ most asked)

| | **Long-term** | **Short-term** | **Medium-term** |
|---|---|---|---|
| Doosra naam | **Job scheduler** | **CPU scheduler** | **Swapper** |
| Kya decide karta hai | Kaun **memory mein aaye** (New → Ready) | Kaun **CPU par chale** (Ready → Running) | Kaun **memory se swap out/in** ho |
| Frequency | **Kam** (slow) | **Bahut zyada** (fast) | Beech ka |
| Speed | Slow | **Fastest** | Medium |
| Degree of multiprogramming | **Control** karta hai | Control nahi karta | **Kam** karta hai |
| Time-sharing mein | Aksar **absent** | **Hamesha present** | Kabhi-kabhi |
| Process state change | New → Ready | Ready → Running | Ready/Waiting ↔ Suspended |

### D) Dispatcher

**Dispatcher** wo module hai jo **short-term scheduler ke chune hue process ko CPU ka control de deta hai**. Ye kaam karta hai:

1. **Context switch** (purane process ka state save, naye ka restore)
2. **User mode mein switch**
3. User program mein **sahi location par jump** (jahan se resume karna hai)

**Dispatch latency** = ek process ko rokne aur doosre ko shuru karne mein lagne wala time. Dispatcher **bahut fast** hona chahiye kyunki har context switch par chalta hai.

| | **Scheduler** | **Dispatcher** |
|---|---|---|
| Kaam | **Decide** karta hai **kaun** chalega (policy) | Chune hue process ko **CPU de deta hai** (mechanism) |
| Kya karta hai | Ready queue se process **select** | **Context switch**, user mode, jump |
| Algorithm hota hai? | ✅ (FCFS, RR, ...) | ❌ (sirf implementation) |
| Kab chalta hai | Selection ke waqt | Scheduler ke select karne ke **baad** |
| Latency | — | **Dispatch latency** |

> 💡 Yaad rakhne ka tareeka: **Scheduler = "kaun?"**, **Dispatcher = "chalo, ab tum!"**

## ❌ Common mistakes & confusions (2.6)

- **"Scheduler aur dispatcher same hain"** ❌. Scheduler chunta hai, dispatcher CPU deta hai.
- **"Medium-term scheduler har OS mein hota hai"** ❌. Mostly time-sharing systems mein, swapping ke liye.
- **"Long-term scheduler CPU deta hai"** ❌. CPU short-term deta hai. Long-term sirf admit karta hai.
- **"Degree of multiprogramming long-term control karta hai"** ✅ sahi. Aur medium-term use **kam** karta hai.
- Short-term scheduler ko **fast** hona chahiye kyunki wo bahut baar chalta hai. Agar scheduling mein hi zyada time gaya to overhead.

---

# 🎤 Interview Corner (Part A)

🔥 = very frequently asked   ⭐ = sometimes asked

**Q1 🔥 Program aur process mein kya fark hai?**
> "Program disk par pada passive executable file hai, jabki process program in execution hai, yaani active entity jiske paas PC, registers, memory aur resources hote hain. Ek program ke kai processes ban sakte hain."

**Q2 🔥 Process ke memory layout mein kaun se sections hote hain?**
> "Text, jisme code hota hai aur wo read-only hota hai. Data, initialized globals ke liye. BSS, uninitialized globals ke liye. Heap, dynamic memory ke liye jo upar ki taraf badhta hai. Aur Stack, function calls, locals aur return addresses ke liye jo neeche ki taraf badhta hai."

**Q3 🔥 Process states aur unke transitions batao.**
> "Paanch state model hai: New, Ready, Running, Waiting aur Terminated. New se Ready admit hone par, Ready se Running scheduler dispatch par, Running se Ready time quantum khatam ya preempt hone par, Running se Waiting I/O ya event maangne par, Waiting se Ready event complete hone par, aur Running se Terminated exit par."

**Q4 🔥 PCB kya hai aur isme kya hota hai?**
> "PCB kernel ka data structure hai jisme process ki saari information hoti hai: PID, state, program counter, CPU registers, scheduling info, memory management info, accounting info aur I/O status. Context switch ke time isi mein process ka state save aur restore hota hai."

**Q5 🔥 Context switch kya hai? Ye overhead kyun hai?**
> "Context switch mein CPU ek process se doosre par jaata hai. Purane process ka state PCB mein save hota hai aur naye process ka restore. Is dauran koi useful kaam nahi hota, upar se TLB flush aur cache misses bhi hote hain, isliye ye pure overhead hai."

**Q6 🔥 Long-term, short-term aur medium-term scheduler mein fark?**
> "Long-term scheduler decide karta hai kaun se processes memory mein aayenge aur degree of multiprogramming control karta hai, aur ye kam chalta hai. Short-term scheduler Ready queue se CPU ke liye process chunta hai aur bahut frequently chalta hai. Medium-term scheduler processes ko memory se swap out aur swap in karta hai, jisse degree of multiprogramming kam hoti hai."

**Q7 🔥 Scheduler aur dispatcher mein fark? Dispatch latency kya hai?**
> "Scheduler decide karta hai kaun sa process chalega, dispatcher us process ko CPU deta hai: context switch, user mode mein switch aur sahi jagah jump. Dispatch latency wo time hai jo ek process ko rokne aur doosre ko shuru karne mein lagta hai."

**Q8 ⭐ Stack aur heap mein fark?**
> "Stack automatic memory hai jo function calls ke locals aur return addresses ke liye hota hai, LIFO, fast, chhota aur neeche ki taraf badhta hai. Heap programmer-managed dynamic memory hai, bada, thoda slow aur upar ki taraf badhta hai. Stack overflow aur memory leak inke typical errors hain."

**Q9 ⭐ CPU-bound aur I/O-bound process kya hote hain?**
> "CPU-bound process zyada time computation mein lagata hai aur uske CPU bursts lambe hote hain. I/O-bound process zyada time I/O mein lagata hai aur uske CPU bursts chhote aur zyada hote hain. Scheduler dono ka mix rakhta hai taaki CPU aur I/O dono busy rahein."

**Q10 ⭐ Waiting se seedha Running kyun nahi jaa sakta?**
> "Kyunki I/O complete hone ke baad bhi CPU ek hi process ko milta hai aur wo scheduler decide karta hai. Isliye process pehle Ready queue mein jaata hai aur scheduler ke chunne par hi Running hota hai."

**Q11 ⭐ Suspended state ya swapping kya hai?**
> "Memory kam padne par medium-term scheduler kuch processes ko disk par swap out kar deta hai, jisse unki state Ready Suspended ya Blocked Suspended ho jaati hai. Memory milne par unhe swap in karke wapas Ready ya Waiting mein laate hain."

**Q12 ⭐ Context switch aur mode switch mein fark?**
> "Mode switch mein sirf CPU user se kernel mode (ya ulta) jaata hai aur process wahi rehta hai, jaise system call mein. Context switch mein process hi badal jaata hai, isliye PCB save aur restore hota hai aur ye zyada costly hai."

### 🪤 Cross-question traps

**Trap 1:** *"Ek hi program do baar chalaya to kitne processes?"*
→ **Do.** Dono ke alag PID, PCB aur address space hote hain. Text section physically share ho sakta hai, par wo alag processes hain.

**Trap 2:** *"Kya Ready state se process seedha Waiting mein jaa sakta hai?"*
→ **Nahi.** Waiting mein jaane ke liye I/O ya event maangna padta hai, aur wo sirf Running process hi kar sakta hai.

**Trap 3:** *"Local variable stack par hota hai to `malloc` wala pointer kahan rahega aur wo memory kahan?"*
→ **Pointer (local variable) stack par**, aur **malloc ki hui memory heap par.**

**Trap 4:** *"Kya context switch ke baad naya process hamesha shuru se chalta hai?"*
→ **Nahi.** Context restore hota hai, to process wahin se resume hota hai jahan ruka tha (saved PC se).

---

# 📝 MCQ Practice (Part A)

**Q1.** Process kya hai?
(A) Disk par stored program  (B) Program in execution  (C) CPU ka ek hissa  (D) Compiler ka output
**Ans: (B)**: Process active entity hai, program passive.

**Q2.** Local variables process ke kis section mein store hote hain?
(A) Heap  (B) Data  (C) Stack  (D) Text
**Ans: (C)**: Function ke locals stack frame mein rehte hain.

**Q3.** `malloc()` se allocate hui memory kahan se aati hai?
(A) Stack  (B) Heap  (C) BSS  (D) Text
**Ans: (B)**: Dynamic memory allocation heap se hoti hai.

**Q4.** Niche mein se kaun sa process state transition possible **nahi** hai?
(A) Ready → Running  (B) Running → Waiting  (C) Waiting → Ready  (D) Waiting → Running
**Ans: (D)**: Waiting process pehle Ready mein jaata hai, phir scheduler Running karta hai.

**Q5.** Niche mein se kaun sa PCB mein store **nahi** hota?
(A) Process ID  (B) Program counter  (C) Open files ki list  (D) Process ke heap ka poora content
**Ans: (D)**: PCB metadata rakhta hai. Heap ka data process ki memory mein hota hai.

**Q6.** Context switch time ke baare mein kaun sa statement sahi hai?
(A) Useful kaam hai  (B) Pure overhead hai  (C) Sirf user mode mein hota hai  (D) Zero hota hai
**Ans: (B)**: Switch ke dauran koi useful kaam nahi hota.

**Q7.** Degree of multiprogramming kaun sa scheduler control karta hai?
(A) Short-term  (B) Medium-term  (C) Long-term  (D) Dispatcher
**Ans: (C)**: Long-term scheduler decide karta hai kitne processes memory mein admit honge.

**Q8.** Kaun sa scheduler sabse zyada baar chalta hai?
(A) Long-term  (B) Short-term  (C) Medium-term  (D) Job scheduler
**Ans: (B)**: CPU scheduler har kuch milliseconds mein chalta hai.

**Q9.** Time-sharing systems (UNIX/Windows) mein aksar kaun sa scheduler absent hota hai?
(A) Short-term  (B) Long-term  (C) Dispatcher  (D) CPU scheduler
**Ans: (B)**: Naye processes seedha memory mein jaate hain.

**Q10.** Dispatcher ka kaam kya hai?
(A) Ready queue se process chunna  (B) Process ko memory mein load karna  (C) Chune hue process ko CPU ka control dena  (D) Disk scheduling
**Ans: (C)**: Context switch, user mode, aur sahi jagah jump.

**Q11.** Time quantum = 4 ms aur context switch time = 1 ms ho to CPU efficiency kitni hogi?
(A) 25%  (B) 75%  (C) 80%  (D) 100%
**Ans: (C)**: 4 / (4 + 1) = 0.8 = 80%.

**Q12.** Ek single-CPU system mein n processes hain. Sahi statement kaun sa hai?
(A) Maximum n processes Running ho sakte hain  (B) Maximum 1 Running aur maximum n Waiting ho sakte hain  (C) Maximum n−1 Waiting ho sakte hain  (D) Kam se kam 1 hamesha Running hoga
**Ans: (B)**: Ek CPU par ek hi Running. Saare processes ek saath Waiting ho sakte hain (CPU idle).

---

# ⚡ Quick Revision Cheat-sheet (Part A)

- **Program = passive** (disk, file). **Process = active** (program in execution) jiske paas PC, registers, memory, resources aur PCB hota hai. Ek program ke **kai processes** ho sakte hain.
- **Memory layout (low → high):** **Text** (code, read-only) → **Data** (initialized globals) → **BSS** (uninitialized globals) → **Heap** (↑ `malloc`) → ... → **Stack** (↓ locals, return address).
- **5 states:** New → **Ready** → **Running** → **Waiting** → Terminated. **Waiting → Running aur Ready → Waiting possible nahi.** Waiting se pehle Ready.
- **PCB** = kernel ka per-process data structure (PID, state, PC, registers, scheduling, memory, accounting, I/O info). Linux: `task_struct`.
- **Context switch** = PCB save/restore, **pure overhead**. **Efficiency = q / (q + s)**. Mode switch ≠ context switch.
- **Long-term** (job scheduler: memory mein admit, degree of multiprogramming control, slow) · **Short-term** (CPU scheduler: fast, frequent) · **Medium-term** (swapping).
- **Dispatcher** = context switch + user mode + jump. **Scheduler = kaun, Dispatcher = chalo ab tum.** **Dispatch latency** = process roknay aur shuru karne ka time.

---

## ➡️ Next: Section 2, Part B

**Process creation (`fork`, `exec`, `wait`), parent-child relationship, zombie aur orphan processes, process termination (`exit`), full C code with output, Linux commands (`ps`, `top`, `kill`, `pstree`).**

Ready ho to **"next"** bolo. 🚀
