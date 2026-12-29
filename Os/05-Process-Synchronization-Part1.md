# 📘 Operating Systems — Section 5: Process Synchronization (Part A)

> **Is part mein (Part A):**
> 5.1 Race Condition
> 5.2 Critical Section Problem aur uski **3 requirements**
> 5.3 Peterson's Solution
> 5.4 Hardware support: Test-and-Set, Compare-and-Swap, atomic variables
> 5.5 Mutex Locks, Spinlocks, Busy Waiting
> 5.6 Semaphores (binary / counting)
> 5.7 Monitors aur Condition Variables
> 5.8 Comparison tables, numericals, code (C aur Java)
>
> **Next part (Part B):** Classic problems with full code: **Producer-Consumer, Readers-Writers, Dining Philosophers, Sleeping Barber**

---

## 📑 Index

1. [5.1 Race Condition](#51-race-condition)
2. [5.2 Critical Section Problem](#52-critical-section-problem)
3. [5.3 Peterson's Solution](#53-petersons-solution)
4. [5.4 Hardware Support](#54-hardware-support-test-and-set-compare-and-swap)
5. [5.5 Mutex aur Spinlock](#55-mutex-locks-spinlocks-aur-busy-waiting)
6. [5.6 Semaphores](#56-semaphores)
7. [5.7 Monitors](#57-monitors-aur-condition-variables)
8. [5.8 Comparison tables](#58-comparison-tables-)
9. [Numericals](#-numericals)
10. [Code](#-code-c-aur-java)
11. [Interview Corner](#-interview-corner-part-a)
12. [MCQ Practice](#-mcq-practice-part-a)
13. [Quick Revision Cheat-sheet](#-quick-revision-cheat-sheet-part-a)

---

# 5.1 Race Condition

## 1️⃣ Ye kya hai?

Jab **do ya zyada processes/threads ek hi shared data ko saath-saath access/modify** karte hain, aur **final result is baat par depend karta hai ki kaun kab chala (execution ka exact order)**, to ise **race condition** kehte hain. Result **unpredictable** ho jaata hai.

- Process/threads **cooperating** hote hain jab wo data share karte hain (threads mein memory by default shared, Section 3).
- Race condition ka asli reason: ek "chhota" operation (jaise `count++`) **ek hi step nahi** hota, **kai machine instructions** hoti hain, aur scheduler beech mein process badal sakta hai.

## 2️⃣ Real-life analogy: Train ki last seat 🚆

Do log ek hi waqt par app par **last seat** book karte hain.
- Dono ne dekha: "1 seat available."
- Dono ne "Book" dabaya.
- Dono ko confirmation mil gaya, **seat ek, tickets do** 😱.

Problem: **check aur update ek saath (atomically) nahi hue.** Ye "check-then-act" race hai. Bank mein bhi aisa hota hai: joint account se do log ek saath paise nikaalein.

## 3️⃣ Kyun hota hai? (`count++` ka andar ka kaam)

C mein `count++` ek line hai, par machine level par **3 steps**:

```
 register1 = count        // 1. LOAD   (memory se register mein)
 register1 = register1+1  // 2. ADD    (register mein badhao)
 count     = register1    // 3. STORE  (wapas memory mein)
```

Ab maan lo `count = 5` hai aur **do threads T1 aur T2** dono `count++` chalate hain. Agar scheduler beech mein switch kare:

| Step | Thread | Operation | register (T1/T2) | count (memory) |
|---|---|---|---|---|
| 1 | T1 | LOAD: R1 = count | R1 = 5 | 5 |
| 2 | T2 | LOAD: R2 = count | R2 = 5 | 5 |
| 3 | T1 | ADD: R1 = R1 + 1 | R1 = 6 | 5 |
| 4 | T2 | ADD: R2 = R2 + 1 | R2 = 6 | 5 |
| 5 | T1 | STORE: count = R1 | | **6** |
| 6 | T2 | STORE: count = R2 | | **6** ❌ |

Do increments hue, par `count` sirf **6** hua (7 hona chahiye tha). **Ek update kho gaya (lost update).**

## 4️⃣ Solution ka idea

Shared data ko access karne wale code hisse ko **ek time par sirf ek process** execute kare. Ye hissa **critical section** hai (5.2). Isi ko **mutual exclusion** kehte hain.

## ❌ Common mistakes & confusions (5.1)

- **"`count++` ek instruction hai, to safe hai"** ❌. Ye 3 steps hai (load, add, store), atomic nahi.
- **"Race condition sirf multi-core par hota hai"** ❌. **Single core** par bhi hota hai, kyunki scheduler kabhi bhi beech mein preempt kar sakta hai.
- **"Race condition har baar galat result deta hai"** ❌. Kabhi sahi, kabhi galat (**non-deterministic**), isliye pakadna mushkil hai.
- Race sirf **write** nahi, **read-modify-write** aur **check-then-act** patterns mein hoti hai.

---

# 5.2 Critical Section Problem

## 1️⃣ Ye kya hai?

**Critical Section (CS)** = process ke code ka wo hissa jisme wo **shared resources** (shared variables, files, tables) access/modify karta hai.

**Critical Section Problem:** aisa **protocol** design karna jisse jab ek process CS mein ho to **koi doosra process apni CS mein na ghus sake**.

## 2️⃣ Analogy: Ek hi bathroom, bahut saare log 🚪

Ghar mein ek hi bathroom hai. Andar jaane wala **darwaza andar se lock** kar leta hai (entry), kaam karta hai (critical section), bahar nikalke **lock kholta hai** (exit). Baaki log bahar wait karte hain.

## 3️⃣ Structure of a process

```
 do {
     [ ENTRY SECTION ]       // permission maango (lock lo)
         CRITICAL SECTION    // shared data par kaam
     [ EXIT SECTION ]        // permission wapas (lock chhodo)
         REMAINDER SECTION   // baaki kaam (shared data nahi)
 } while (true);
```

## 4️⃣ Solution ki 3 requirements (⭐⭐⭐ bahut zaroori)

| Requirement | Matlab |
|---|---|
| **1. Mutual Exclusion** | Ek process CS mein ho to **koi aur** apni CS mein **nahi** ja sakta |
| **2. Progress** | Agar CS khaali hai aur kuch processes andar jaana chahte hain, to **sirf wahi processes jo remainder section mein nahi hain** decide karne mein hissa lenge ki agla kaun jayega, aur ye decision **hamesha ke liye taala nahi ja sakta** (**no indefinite postponement**). Matlab: koi process jo CS mein nahi hai, wo doosre ko rok nahi sakta |
| **3. Bounded Waiting** | Process ke CS maangne ke baad aur use milne se pehle, **doosre processes kitni baar CS mein ja sakte hain, uski ek limit** honi chahiye (**starvation nahi**) |

> Saath mein assumption: har process **non-zero speed** par chalta hai, aur **CPU ki sankhya ya relative speed** ke baare mein koi assumption nahi.

**Yaad rakhne ka tareeka:**
- **Mutual Exclusion** = "ek hi andar" (safety)
- **Progress** = "koi bekaar mein na roke, decision atke nahi" (no deadlock-like freezing)
- **Bounded Waiting** = "har kisi ki baari aayegi" (fairness)

## 5️⃣ OS kernel mein bhi race conditions

Kernel mein bhi shared data hota hai (process table, open-files list, memory allocation lists, interrupt handlers).
- **Non-preemptive kernel:** kernel mode mein process ko preempt nahi karte jab tak wo kernel se bahar na aaye ya block na ho. Single-CPU par kernel data races se free.
- **Preemptive kernel:** kernel mode mein bhi preemption ho sakta hai. **Zyada responsive** (real-time ke liye better), par **race conditions ke liye careful design** chahiye. Linux (2.6 se) preemptive kernel hai.

## ❌ Common mistakes & confusions (5.2)

- **Progress aur Bounded Waiting ko confuse karna.** Progress = decision atka nahi (deadlock jaisi situation nahi). Bounded waiting = kisi process ka lagataar nazar-andaaz hona nahi (starvation).
- **Critical section = poora process ka code** ❌. Sirf shared data access wala chhota hissa.
- Mutual exclusion akela kaafi nahi, **3 requirements** teeno chahiye.

---

# 5.3 Peterson's Solution

## 1️⃣ Ye kya hai?

**Peterson's solution** ek **software-based** classic algorithm hai jo **sirf 2 processes** ke beech critical section problem solve karta hai. Ye **teeno requirements** satisfy karta hai.

**Do shared variables:**
```c
int  turn;        // kiski baari: 0 ya 1
bool flag[2];     // flag[i] = true  ==> process i CS mein jaana chahta hai
```

## 2️⃣ Analogy: Sankari gali / door par "pehle aap" 🚪

Do log ek hi chhote darwaze par pahunche. Pehle har ek bolta hai **"main jaana chahta hoon"** (flag = true) aur phir **tameez se bolta hai "par pehle aap jaiye"** (turn = doosra). Jo **baad mein** "pehle aap" bolta hai, wo asal mein **peeche reh jaata hai** (kyunki turn ki last value usi ne likhi). Isse tie hamesha ek taraf break ho jaata hai.

## 3️⃣ Pehle do galat koshishein (isse Peterson samajh aata hai)

| Attempt | Idea | Problem |
|---|---|---|
| **Sirf `turn` (strict alternation)** | Baari-baari | **Progress fail.** Agar P1 remainder section mein atka hai to P0 dobara CS mein nahi ja sakta, chahe CS khaali ho |
| **Sirf `flag[]`** | "Agar doosre ka flag true hai to ruko" | **Deadlock.** Dono ne flag true kiya, dono ne doosre ka flag true dekha, dono wait karte reh gaye |

Peterson dono ko jodta hai: **flag = interest, turn = tie-breaker**.

## 4️⃣ Algorithm (process Pi, doosra Pj, j = 1 − i)

```c
do {
    flag[i] = true;                      // 1. main CS chahta hoon
    turn = j;                            // 2. par pehle aap (j) jaiye
    while (flag[j] && turn == j)         // 3. jab tak doosra bhi chahta hai AUR uski baari hai
        ;                                //    wait (busy waiting)

        /* CRITICAL SECTION */

    flag[i] = false;                     // 4. main ab CS nahi chahta

        /* REMAINDER SECTION */
} while (true);
```

**Kaise kaam karta hai? (tie trace)** Dono ek saath ghusne ki koshish karein:

| Step | P0 | P1 | flag[0], flag[1], turn |
|---|---|---|---|
| 1 | `flag[0] = true` | | T, F, ? |
| 2 | | `flag[1] = true` | T, T, ? |
| 3 | `turn = 1` | | T, T, 1 |
| 4 | | `turn = 0` (**last write**) | T, T, **0** |
| 5 | check: `flag[1] && turn == 1` ⇒ T && **F** ⇒ **false** ⇒ **P0 CS mein jaata hai** ✅ | | |
| 6 | | check: `flag[0] && turn == 0` ⇒ T && **T** ⇒ **true** ⇒ **P1 wait karta hai** ⏳ | |

`turn` ek hi variable hai, to uski value ya 0 hogi ya 1. **Jisne last likha wo haarta hai.**

## 5️⃣ Teeno requirements check

| Requirement | Kyun satisfy |
|---|---|
| **Mutual Exclusion** | Dono CS mein tabhi ho sakte hain jab dono ke liye `while` condition false ho. Iska matlab `flag[0] && flag[1]` dono true hain, par tab `turn` ek hi value (0 ya 1) hogi, to ek ka condition true rahega. Dono ek saath andar nahi |
| **Progress** | Agar Pj interested nahi (`flag[j] = false`), to Pi ko turant entry. Remainder mein baitha process rok nahi sakta |
| **Bounded Waiting** | Pi ke wait karte waqt Pj ek baar CS karke jab wapas aata hai, `turn = i` kar deta hai, to Pi ko ek hi baar ke baad mauka milta hai (**max 1 baar wait**) |

## 6️⃣ ⚠️ Peterson's ki limitations (modern hardware)

1. **Sirf 2 processes** ke liye (generalizations jaise **filter lock** aur **Lamport's bakery algorithm** n processes ke liye hain).
2. **Busy waiting** (CPU waste).
3. **Modern CPUs/compilers instructions reorder** karte hain (memory reordering, jaise pehle `turn = j` pehle likh dena ya store ko baad mein visible hona). **Normal variables se Peterson galat chal sakta hai.** Isiliye hamare code mein **C11 atomics (seq_cst)** use ho rahe hain, ya **memory barriers** lagane padte hain. Isliye Peterson aaj **seekhne ka algorithm** hai, real code mein hardware primitives use hote hain.

---

# 5.4 Hardware Support: Test-and-Set, Compare-and-Swap

## 1️⃣ Ye kya hai? Kyun?

Software-only solutions complex aur modern hardware par unreliable hain. Isliye CPU **special atomic instructions** deta hai jo **ek hi indivisible step** mein "check + update" karte hain. **Atomic** ka matlab: beech mein koi doosra process/CPU ghus nahi sakta.

### Option 1: Interrupts disable karna

- Uniprocessor par CS ke dauraan interrupts band kar do to preemption nahi hoga.
- ❌ **Multiprocessor par kaam nahi** (doosra CPU to chal raha hai), user programs ko ye power dena **dangerous**, aur timer/clock par bhi asar.

### Option 2: Test-and-Set (TAS) 🔒

Ek atomic instruction jo **purani value return karta hai aur nayi value `true` set kar deta hai**.

```c
// ye poora function HARDWARE mein ATOMICALLY execute hota hai
bool test_and_set(bool *target) {
    bool old = *target;
    *target = true;
    return old;
}
```

**Lock ke liye use:**
```c
bool lock = false;                       // shared. false = lock khaali

do {
    while (test_and_set(&lock))          // jab tak purani value true thi (kisi ne le rakha hai), spin
        ;                                // busy wait
        /* CRITICAL SECTION */
    lock = false;                        // lock chhodo
        /* REMAINDER SECTION */
} while (true);
```

- Jis process ne `test_and_set` kiya aur **false mila**, usne lock le liya (aur ab lock true hai). Baaki ko **true** milega, wo spin karenge.
- ✅ Mutual exclusion, ✅ Progress, ❌ **Bounded waiting nahi** (koi process lagataar haarta reh sakta hai, starvation possible).
- *(Bounded waiting wala TAS version bhi hota hai jisme ek `waiting[]` array aur "agla kaun" scan hota hai. Rarely asked.)*

### Option 3: Compare-and-Swap (CAS) 🔁

```c
// ye bhi ATOMICALLY execute hota hai
int compare_and_swap(int *value, int expected, int new_value) {
    int temp = *value;
    if (*value == expected)
        *value = new_value;
    return temp;                         // hamesha purani value
}
```

**Idea:** "Agar value abhi bhi wohi hai jo maine socha tha (`expected`), to use `new_value` kar do. Warna kuch mat karo, mujhe batao."

**Lock ke liye:**
```c
int lock = 0;                            // 0 = free, 1 = taken
while (compare_and_swap(&lock, 0, 1) != 0)   // 0 tha to 1 kar diya (lock mila), warna spin
    ;
    /* CRITICAL SECTION */
lock = 0;
```

**CAS ka bada use: lock-free update.** Bina lock ke counter badhana: purana value padho, naya compute karo, **CAS se likho. Fail hua (kisi ne beech mein badal diya) to retry.**

### Option 4: Atomic variables

Higher-level: **atomic integer** (C11 `atomic_int`, Java `AtomicInteger`) jinke operations (`++`, `+=`, compare-and-set) andar se **CAS/TAS** se atomic bante hain.

### TAS vs CAS

| | **Test-and-Set** | **Compare-and-Swap** |
|---|---|---|
| Operation | Value ko hamesha `true` set karta hai, purani return | **Sirf tab** update jab value expected ke barabar ho |
| Flexibility | Sirf boolean flag | **Kisi bhi value par** |
| Use | Simple spinlock | Locks + **lock-free data structures** |
| Bounded waiting | ❌ | ❌ (basic form) |

## ❌ Common mistakes & confusions (5.3, 5.4)

- **"Peterson n processes ke liye hai"** ❌ Sirf 2.
- **"Test-and-Set sirf test karta hai"** ❌ Test + Set dono, **ek atomic step** mein.
- **"Atomic = fast"** ❌ Atomic = indivisible. Contended atomic operations (cache line bouncing) slow ho sakti hain.
- Simple TAS lock mein **starvation** possible hai (bounded waiting nahi).
- **`volatile` kaafi nahi hai** race rokne ke liye (C mein). Atomicity ke liye **atomic types ya locks** chahiye.

---

# 5.5 Mutex Locks, Spinlocks aur Busy Waiting

## 1️⃣ Ye kya hai?

**Mutex lock** (**mut**ual **ex**clusion) = CS protect karne ka **simplest tool**. Do operations:

```c
acquire() {                      // lock maango
    while (!available)
        ;                        // busy wait
    available = false;
}
release() {                      // lock chhodo
    available = true;
}
```
`acquire()` aur `release()` khud **atomic** hone chahiye (TAS/CAS se).

Use pattern:
```c
acquire(lock);
   /* critical section */
release(lock);
```

## 2️⃣ Busy waiting aur Spinlock

- **Busy waiting:** process lock ke liye **loop mein spin** karta rehta hai, **CPU waste** karta hai.
- **Spinlock:** jo mutex busy waiting use karta hai use **spinlock** kehte hain ("process lock ke liye spin karta hai").

| | **Spinlock** (busy wait) | **Blocking mutex** (sleep) |
|---|---|---|
| Lock na mile to | **Spin** karta hai (CPU par chalta rehta hai) | **Sleep/block** hota hai, CPU chhod deta hai, lock milne par jagaya jaata hai |
| Context switch | ❌ Nahi | ✅ Haan (block aur wake par) |
| CPU waste | **Haan** (spinning) | Nahi |
| Kab achha | **Bahut chhoti CS** (lock kuch nanoseconds/microseconds hold ho) aur **multiprocessor** | **Lambi CS** ya jab lock holder ko der lag sakti hai, **uniprocessor** |
| Rule of thumb | Agar lock hold time **2 context switch se kam** hai to spinlock behtar | Warna blocking |
| Single CPU par | Bekaar: spinning process doosre ko chalne nahi deta (holder ko CPU mile hi nahi) | Theek |

> 💡 **Uniprocessor par spinlock ki problem (maine test mein dekhi):** Agar lock-holder ko beech mein preempt kar diya gaya aur doosra thread spin karne laga, to doosra **apna poora time slice spin mein waste** karta hai. Hamari 1-core test machine par pure-spin Peterson demo kabhi-kabhi **bahut slow ho gaya**, to spin loop mein `sched_yield()` daalna pada (neeche code mein).

## 3️⃣ Kernel mein spinlock

Linux kernel **spinlocks** (chhoti, interrupt-safe CS, multiprocessor) aur **mutexes** (jahan sleep ho sakta hai) dono use karta hai.

---

# 5.6 Semaphores

## 1️⃣ Ye kya hai?

**Semaphore** (Dijkstra, 1965) = ek **integer variable S** jo sirf do **atomic** operations se access hota hai:

```c
wait(S)   // ya P(S)  [Dutch: proberen = "try"]
{
    while (S <= 0)
        ;            // busy wait (basic version)
    S--;
}

signal(S) // ya V(S)  [Dutch: verhogen = "increment"]
{
    S++;
}
```
Dono operations **atomic** hain (kisi ke beech mein nahi aa sakta).

## 2️⃣ Analogy: Parking lot ya key-bank 🅿️

Parking mein **N slots** hain (semaphore = N).
- Gaadi aayi → **wait/P:** slot lo (S--). Slot nahi (S = 0) to **gate par ruko**.
- Gaadi gayi → **signal/V:** slot wapas (S++), gate par ruki gaadi ko ek andar bhejo.

## 3️⃣ Kyun zaroori hai?

Mutex sirf "ek andar" (mutual exclusion) deta hai. Semaphore **zyada powerful** hai:
1. **Mutual exclusion** (S = 1)
2. **Limited resources ka counting** (S = N)
3. **Ordering / signaling** (S = 0: "pehle ye ho, phir wo")

## 4️⃣ Kaise kaam karta hai?

### Types

| | **Binary Semaphore** | **Counting Semaphore** |
|---|---|---|
| Value range | **0 ya 1** | **Koi bhi non-negative integer** (0 se N) |
| Use | **Mutual exclusion** (mutex jaisa) | **N identical resources** (printers, buffer slots, DB connections) |
| Initial value | 1 | N (resources ki sankhya) |

### Busy waiting hataana: block/wakeup implementation (⭐)

Spin karne ki jagah process ko **sula do (block)** aur signal par **jaga do (wakeup)**:

```c
typedef struct {
    int value;
    struct process *list;        // waiting processes ki queue
} semaphore;

wait(semaphore *S) {
    S->value--;
    if (S->value < 0) {
        // is process ko S->list mein add karo
        block();                 // process waiting state mein, CPU chhod do
    }
}

signal(semaphore *S) {
    S->value++;
    if (S->value <= 0) {
        // S->list se ek process P hatao
        wakeup(P);               // P ko ready queue mein daalo
    }
}
```

**Negative value ka matlab:** **|value| = kitne processes block hokar wait kar rahe hain.** Jaise `S = −3` ⇒ 3 processes waiting.

Waiting list **FIFO** rakhne se **bounded waiting** milti hai (LIFO se starvation ho sakta hai).

### Semaphore ke 3 uses

**(a) Mutual exclusion (binary, S = 1):**
```c
semaphore mutex = 1;

wait(mutex);          // entry
   /* critical section */
signal(mutex);        // exit
```

**(b) Ordering / synchronization (S = 0):** Statement S1 (process P1) **ke baad hi** S2 (process P2) chale:
```c
semaphore sync = 0;

P1:  S1;  signal(sync);
P2:  wait(sync);  S2;
```
Agar P2 pehle aa gaya to `sync = 0` hai, wo **block** ho jaata hai jab tak P1 `signal` na kare.

**(c) Resource counting (S = N):** 5 printers ⇒ `semaphore printers = 5;` Har user `wait(printers)` se printer leta hai, `signal(printers)` se wapas karta hai. 6th user **block** ho jaata hai.

### Semaphore ki problems

| Problem | Kaise |
|---|---|
| **Deadlock** | P0: `wait(S); wait(Q);` aur P1: `wait(Q); wait(S);` ⇒ dono ek-doosre ke second semaphore ka wait karte atak jaate hain (Section 6) |
| **Starvation** | Waiting queue LIFO ho to ek process hamesha peeche rahe |
| **Priority inversion** | Low priority ke paas semaphore, high wait karta hai, medium low ko preempt karta hai (Section 4.6). **Priority inheritance** se solve |
| **Programming errors** | `signal(mutex); ... wait(mutex);` (ulta) ⇒ mutual exclusion toot jaata hai. `wait(mutex); ... wait(mutex);` ⇒ khud deadlock. `wait` ya `signal` bhool jaana |

## ❌ Common mistakes & confusions (5.5, 5.6)

- **"Semaphore = mutex"** ❌ (neeche table). Binary semaphore mutex jaisa kaam kar sakta hai, par **dono alag concepts** hain.
- **Semaphore negative ho sakta hai?** Busy-waiting wali definition mein **nahi**, block/wakeup implementation mein **haan** (magnitude = waiters).
- **`signal` pehle ho gaya aur `wait` baad mein** to signal **yaad rehta hai** (value badh jaati hai). Condition variable mein aisa nahi (5.7).
- **Counting semaphore ko 1 se initialize karna** jab 5 resources hain, to sirf ek hi use kar paayega.

---

# 5.7 Monitors aur Condition Variables

## 1️⃣ Ye kya hai?

Semaphores ke saath galti karna aasan hai (`wait`/`signal` ka order, bhool jaana). **Monitor** ek **high-level synchronization construct** hai jo **compiler/language level** par mutual exclusion guarantee karta hai.

**Monitor = ek abstract data type (ADT)** jisme:
- **Shared data** (private),
- **Procedures (methods)** jo us data par kaam karte hain,
- **Synchronization** built-in.

**Rule: ek time par monitor ke andar sirf ek process active ho sakta hai.** (Mutual exclusion **automatic** hai, programmer ko explicitly lock nahi lagana padta.)

```
 monitor BankAccount {
     private int balance;                  // shared data

     procedure deposit(int x)  { balance += x; }
     procedure withdraw(int x) { balance -= x; }
 }
 // Do process ek saath deposit/withdraw call karein, to ek andar jaata hai, doosra bahar wait karta hai.
```

## 2️⃣ Analogy: Ek-ek karke jaane wala ATM cabin 🏧

ATM cabin mein sirf ek insaan andar ja sakta hai (monitor ka mutual exclusion). Agar andar wale ko pata chale ki "paisa khatam hai, kisi ke paisa daalne ka wait karna padega", to wo **cabin se bahar baithne wali bench** (condition queue) par jaake **wait** karta hai aur **cabin ka darwaza doosre ke liye khol deta hai**.

## 3️⃣ Condition Variables

Kabhi-kabhi sirf "ek andar" kaafi nahi, process ko **kisi condition ka wait** karna hota hai (jaise "buffer khaali ho"). Iske liye **condition variables**: `condition x, y;`

| Operation | Kya karta hai |
|---|---|
| **`x.wait()`** | Calling process **suspend** ho jaata hai aur **monitor chhod deta hai** (taaki doosra andar aa sake). Jab tak koi `x.signal()` na kare |
| **`x.signal()`** | **Ek suspended process ko jagata hai** (jo `x.wait()` par tha). Agar **koi wait nahi kar raha to `signal` ka koi asar nahi** (ye semaphore se bada fark hai) |

> ⚠️ **Semaphore signal vs Condition signal:**
> - Semaphore ka `signal(S)` **yaad rakhta hai** (S++).
> - Condition variable ka `signal()` **bhool jaata hai** agar koi wait mein nahi tha.
> Isiliye condition variable ke saath hamesha **`while (!condition) wait();`** likhte hain (aur condition state variable mein rakhte hain).

**Signal ke baad kaun chalega?** (Hoare vs Mesa style, rarely asked)
- **Signal-and-wait (Hoare):** signaller ruk jaata hai, jagaya hua process turant chalta hai.
- **Signal-and-continue (Mesa):** signaller chalta rehta hai, jagaya hua baad mein. Java aur pthreads yehi use karte hain, isiliye **`while` loop** mein condition dobara check karte hain.

## 4️⃣ Languages mein monitors

| Language | Kaise |
|---|---|
| **Java** | Har object ka ek monitor. **`synchronized`** methods/blocks, **`wait()`**, **`notify()`**, **`notifyAll()`** |
| **C (pthreads)** | `pthread_mutex_t` + **`pthread_cond_t`** (`pthread_cond_wait`, `pthread_cond_signal`) |
| **Python** | `threading.Lock`, `threading.Condition` |

---

# 5.8 Comparison tables ⭐

### Mutex vs Semaphore (⭐⭐⭐ most asked)

| | **Mutex** | **Semaphore** |
|---|---|---|
| Kya hai | **Locking mechanism** | **Signaling mechanism** |
| Value | Locked/unlocked (binary) | **Integer** (counting ya binary) |
| **Ownership** | ✅ **Jo lock leta hai wahi unlock** karta hai | ❌ **Koi bhi** process signal kar sakta hai |
| Use | Sirf **mutual exclusion** | Mutual exclusion + **ordering** + **resource counting** |
| Multiple resources | ❌ (ek hi) | ✅ (counting semaphore) |
| Priority inheritance | Aksar support | Usually nahi |
| Example | Shared counter ki protection | Producer-consumer buffer slots, thread ordering |

### Spinlock vs Mutex (blocking)
(5.5 mein table hai.)

### Semaphore vs Monitor

| | **Semaphore** | **Monitor** |
|---|---|---|
| Level | **Low-level** (OS primitive) | **High-level** (language construct) |
| Mutual exclusion | Programmer `wait/signal` se manually | **Automatic** (ek time ek active) |
| Galti ka chance | **Zyada** (order, bhoolna) | Kam |
| Condition wait | Semaphore value se | **Condition variables** (`wait/signal`) |
| Signal bina waiter ke | **Yaad rehta hai** | **Khatam** (koi asar nahi) |
| Examples | POSIX `sem_t`, Windows semaphores | Java `synchronized`, pthreads mutex+cond |

### Sab tools ek nazar mein

| Tool | Busy wait? | Counting? | Ownership | Level |
|---|---|---|---|---|
| Peterson | ✅ | ❌ | N/A | Software algorithm (2 processes) |
| TAS/CAS lock | ✅ | ❌ | N/A | Hardware atomic instruction |
| **Spinlock** | ✅ | ❌ | Haan | Kernel/user |
| **Mutex** | ❌ (blocks) | ❌ | **Haan** | OS |
| **Semaphore** | ❌ (blocks) | ✅ | ❌ | OS |
| **Monitor** | ❌ | via conditions | Haan (implicit) | Language |

---

# 🔢 Numericals

### ✏️ Solved Example 1: Lost update trace

(5.1 mein diya hai: `count = 5`, do threads `count++`, interleaving ke baad `count = 6`. Aur serial order mein `count = 7`.)

**Possible final values: 6 ya 7.**

### ✏️ Solved Example 2: x++ ka minimum/maximum final value (⭐ GATE-style)

**Q.** `x = 0` shared hai. **Do threads** hain, har thread `x = x + 1` ko **N baar** karta hai (har increment = LOAD, ADD, STORE). Final value kya-kya ho sakti hai?

Maine **saare interleavings brute-force** chala ke check kiye (code neeche hai):

| Har thread kitni baar increment | Total interleavings | **Possible final values** |
|---|---|---|
| N = 1 | 20 | **{1, 2}** |
| N = 2 | 924 | **{2, 3, 4}** |
| N = 3 | 48,620 | **{2, 3, 4, 5, 6}** |

**Max = 2N** (koi lost update nahi). **Min:**
- N = 1: **1** (dono ne 0 padha, dono ne 1 likha).
- **N ≥ 2: min = 2** (famous result ⭐). Ye **1 nahi ho sakta**, par 2 ho sakta hai.

**N = 2 mein min = 2 ka explicit trace** (P1, P2 dono ko 2-2 increments karne hain):

| Step | Kaun | Kya | x (memory) |
|---|---|---|---|
| 1 | P1 | LOAD x ⇒ r1 = 0 | 0 |
| 2 | P2 | poora pehla increment: LOAD (0), ADD (1), STORE | **1** |
| 3 | P1 | ADD r1 = 1, STORE (P2 ka increment kho gaya) | **1** |
| 4 | P2 | LOAD x ⇒ r2 = 1 (apna doosra increment shuru) | 1 |
| 5 | P1 | poora doosra increment: LOAD (1), ADD (2), STORE | **2** |
| 6 | P2 | ADD r2 = 2, STORE | **2** |

Final **x = 2**, jabki 4 hona chahiye tha ✅.

**3 threads, har ek 1 increment:** possible values **{1, 2, 3}** (verified). Generally n threads, 1-1 increment: min 1, max n.

### ✏️ Solved Example 3: Semaphore value (⭐ GATE favourite)

**(a)** Counting semaphore **S = 10** se shuru. **6 `wait` (P)** aur **4 `signal` (V)** operations complete hue. Final value?
→ S = 10 − 6 + 4 = **8** ✅

**(b)** **S = 3**. **8 `wait`** aur **2 `signal`**. Final value aur kitne processes blocked?
→ S = 3 − 8 + 2 = **−3** ⇒ **3 processes blocked** (|−3|). *(Block/wakeup implementation mein.)* ✅

**(c)** Binary semaphore (mutex) **S = 1**. **4 processes** ek saath `wait(S)` karte hain.
→ Pehla andar (S = 0), baaki 3 block (S = −1, −2, −3). **S = 1 − 4 = −3**, **1 CS mein, 3 blocked** ✅

**(d)** 5 printers, `S = 5`, 8 processes request karte hain. 5 ko mil gaya, 3 block, **S = 5 − 8 = −3** ✅

### ✏️ Solved Example 4: Ordering puzzle

Teen processes, **S1 = 0, S2 = 0**:

```
P1:  print "A";  signal(S1);
P2:  wait(S1);   print "B";  signal(S2);
P3:  wait(S2);   print "C";
```
**Output kya hoga?** P2 tab tak ruka rahega jab tak P1 A print na kare. P3 tab tak jab tak P2 B print na kare. Isliye **hamesha `A B C`** (kisi bhi order mein processes shuru hon) ✅

**Agar S1 = 1 shuru mein ho to?** P2 `wait(S1)` seedha paas ho jaayega (value 1 ⇒ 0), to **B, A se pehle** print ho sakta hai ⇒ **A B C ki guarantee toot gayi**. Isiliye ordering ke liye semaphore **0 se** shuru karte hain.

### ✏️ Solved Example 5: Deadlock hone wala semaphore code

```
S1 = 0, S2 = 0
P1:  wait(S1);  print "X";  signal(S2);
P2:  wait(S2);  print "Y";  signal(S1);
```
Dono pehle `wait` par atak jaate hain (dono 0 hain). **Deadlock**, kuch print nahi hoga ✅

### 📝 Practice Problems

1. `x = 0`. Do threads, har ek `x++` **ek baar**. Possible final values?
2. Wahi, par **do threads, har ek x++ 2 baar** (LOAD/ADD/STORE). Kya final value **1** ho sakti hai? **3**?
3. Counting semaphore **S = 5**. **12 wait** aur **4 signal**. Final S aur kitne blocked?
4. Binary semaphore `S = 1`, 6 processes `wait(S)` karte hain. Kitne CS mein, kitne blocked, S kya?
5. `S1 = S2 = 0`. `P1: wait(S1); X; signal(S2);` `P2: wait(S2); Y; signal(S1);` Kya hoga?
6. Peterson mein agar dono processes **simultaneously** `flag = true` set karke `turn` likhein aur `turn` ki last value 1 ho, to kaun CS mein jayega?

### ✅ Answers

1. **{1, 2}**
2. **1 nahi ho sakta** (N ≥ 2 mein min = 2). **3 ho sakta hai.** Possible: **{2, 3, 4}**
3. S = 5 − 12 + 4 = **−3** ⇒ **3 blocked**
4. **1 CS mein, 5 blocked, S = 1 − 6 = −5**
5. **Deadlock** (dono ek-doosre ke signal ka wait karte rah jaate hain), kuch print nahi hota
6. Peterson mein P0 `turn = 1` likhta hai ("pehle P1 jaaye") aur P1 `turn = 0` likhta hai ("pehle P0 jaaye"). Agar **last value `turn = 1`** hai, to iska matlab **P0 ne last likha**.
   - **P0** ka condition: `flag[1] && turn == 1` ⇒ true && true ⇒ **true** ⇒ **P0 wait karta hai** ⏳
   - **P1** ka condition: `flag[0] && turn == 0` ⇒ true && false ⇒ **false** ⇒ **P1 CS mein jaata hai** ✅
   - **Rule: jisne `turn` ki last value likhi, wahi haarta hai (wait karta hai).**

---

# 💻 Code (C aur Java)

## 1️⃣ Python: brute-force interleavings (numerical 2 verify karne ke liye)

```python
# interleave.py -- 2 threads, har ek N baar x = x + 1 (LOAD, ADD, STORE). Saare interleavings try karo.
from itertools import combinations

def run(n_inc, n_threads=2):
    steps_per_thread = 3 * n_inc                       # LOAD, ADD, STORE  x n_inc
    total = steps_per_thread * n_threads
    results = set(); count = 0
    for pos in combinations(range(total), steps_per_thread):   # thread 0 ke steps kin positions par
        who = [1] * total
        for p in pos: who[p] = 0
        x = 0; local = [0] * n_threads; pc = [0] * n_threads
        for t in who:
            op = pc[t] % 3
            if op == 0:   local[t] = x            # LOAD
            elif op == 1: local[t] += 1           # ADD
            else:         x = local[t]            # STORE
            pc[t] += 1
        results.add(x); count += 1
    return sorted(results), count

for n in (1, 2, 3):
    vals, c = run(n)
    print(f"2 threads, har ek {n} increment: {c} interleavings -> final values {vals}")
```

**Output (test kiya hua):**
```
2 threads, har ek 1 increment: 20 interleavings -> final values [1, 2]
2 threads, har ek 2 increment: 924 interleavings -> final values [2, 3, 4]
2 threads, har ek 3 increment: 48620 interleavings -> final values [2, 3, 4, 5, 6]
```

## 2️⃣ C: Peterson's solution (2 threads)

```c
/* peterson.c -- Peterson's solution (2 threads) C11 atomics ke saath
   Compile: gcc -O2 peterson.c -o peterson -pthread                        */
#include <stdio.h>
#include <stdbool.h>
#include <stdatomic.h>
#include <pthread.h>
#include <sched.h>

#define N 200000

atomic_bool flag[2];          /* flag[i] = true: thread i critical section chahta hai */
atomic_int  turn;             /* turn = j: "pehle aap (j) jaiye" */
long counter = 0;             /* shared data (plain variable, Peterson lock se protected) */

void lock(int i) {
    int j = 1 - i;
    atomic_store(&flag[i], true);          /* 1. main interested hoon */
    atomic_store(&turn, j);                /* 2. par pehle aap jaiye */
    while (atomic_load(&flag[j]) && atomic_load(&turn) == j)
        sched_yield();                     /* 3. wait: doosra interested hai AUR uski turn hai
                                              (yield: CPU chhod do taaki single-core par bhi na atke) */
}
void unlock(int i) {
    atomic_store(&flag[i], false);         /* main ab interested nahi */
}

void *worker(void *arg) {
    int i = *(int *)arg;
    for (int k = 0; k < N; k++) {
        lock(i);                           /* entry section */
        counter++;                         /* CRITICAL SECTION */
        unlock(i);                         /* exit section */
    }
    return NULL;
}

int main(void) {
    pthread_t t0, t1; int id0 = 0, id1 = 1;
    pthread_create(&t0, NULL, worker, &id0);
    pthread_create(&t1, NULL, worker, &id1);
    pthread_join(t0, NULL); pthread_join(t1, NULL);
    printf("Expected %d, mila %ld\n", 2 * N, counter);
    return 0;
}
```

**Output (6 baar chalaya, har baar sahi):**
```
Expected 400000, mila 400000
```

> 📝 **Honest note:** Pehle maine spin loop **khaali** (`;`) rakha tha. **Meri 1-core test machine par 5 mein se 2 baar** program 20 second se zyada atak gaya: ek thread spin karta raha, aur holder ko CPU hi nahi mila (do threads baari-baari ek-ek time slice spin mein waste karte rahe). Multi-core par pure spin theek chalta hai. `sched_yield()` daalne ke baad single core par bhi sab runs turant (0.01 se 0.14 sec) khatam hue. **Ye busy waiting ki asli kamzori hai.**

## 3️⃣ C: Test-and-Set spinlock aur Compare-and-Swap

```c
/* spin_cas.c -- Test-and-Set spinlock aur Compare-and-Swap (C11 atomics)
   Compile: gcc -O2 spin_cas.c -o spin_cas -pthread                       */
#include <stdio.h>
#include <stdatomic.h>
#include <pthread.h>

#define THREADS 4
#define N 50000

atomic_flag lock_flag = ATOMIC_FLAG_INIT;   /* false = lock free */
long counter_tas = 0;                       /* TAS spinlock se protected */
atomic_long counter_cas = 0;                /* CAS se lock-free update */

void spin_lock(void)   { while (atomic_flag_test_and_set(&lock_flag)) ; }  /* TEST-AND-SET */
void spin_unlock(void) { atomic_flag_clear(&lock_flag); }

void *tas_worker(void *arg) {
    for (int i = 0; i < N; i++) {
        spin_lock();
        counter_tas++;                      /* critical section */
        spin_unlock();
    }
    return NULL;
}

void *cas_worker(void *arg) {
    for (int i = 0; i < N; i++) {
        long old = atomic_load(&counter_cas), desired;
        do {
            desired = old + 1;              /* naya value */
        } while (!atomic_compare_exchange_weak(&counter_cas, &old, desired));
        /* CAS: agar counter abhi bhi 'old' hai to desired likh do, warna (old refresh hoke) retry */
    }
    return NULL;
}

int main(void) {
    pthread_t t[THREADS];
    for (int i = 0; i < THREADS; i++) pthread_create(&t[i], NULL, tas_worker, NULL);
    for (int i = 0; i < THREADS; i++) pthread_join(t[i], NULL);
    printf("TAS spinlock : expected %d, mila %ld\n", THREADS * N, counter_tas);

    for (int i = 0; i < THREADS; i++) pthread_create(&t[i], NULL, cas_worker, NULL);
    for (int i = 0; i < THREADS; i++) pthread_join(t[i], NULL);
    printf("CAS lock-free: expected %d, mila %ld\n", THREADS * N, (long)atomic_load(&counter_cas));
    return 0;
}
```

**Output (5 baar chalaya, har baar same):**
```
TAS spinlock : expected 200000, mila 200000
CAS lock-free: expected 200000, mila 200000
```

`atomic_flag_test_and_set` hi hardware ka **Test-and-Set** hai. `atomic_compare_exchange_weak` hi **CAS** hai (fail par `old` ko current value se refresh kar deta hai, to loop dobara try karta hai).

## 4️⃣ C: POSIX Semaphores (ordering, counting, binary)

```c
/* sem_demo.c -- POSIX semaphores: ordering, counting aur binary (mutex jaisa)
   Compile: gcc sem_demo.c -o sem_demo -pthread                              */
#include <stdio.h>
#include <pthread.h>
#include <semaphore.h>
#include <stdatomic.h>
#include <time.h>
#include <unistd.h>

sem_t order_sem;                 /* initial 0 : signaling / ordering ke liye */
sem_t slots;                     /* initial 2 : counting semaphore (2 resources) */
sem_t bin;                       /* initial 1 : binary semaphore (mutual exclusion) */
atomic_int inside = 0, max_inside = 0;
long shared_counter = 0;

void *task_A(void *a) {                       /* pehle chalna chahiye */
    sleep(1);                                 /* thoda time lagta hai */
    printf("A: pehla kaam khatam, B ko signal bhej raha hoon\n");
    fflush(stdout);
    sem_post(&order_sem);                     /* signal(order_sem): value 0 -> 1 */
    return NULL;
}
void *task_B(void *a) {                       /* A ke BAAD chalna chahiye */
    printf("B: shuru ho gaya, A ka wait kar raha hoon...\n");
    fflush(stdout);
    sem_wait(&order_sem);                     /* wait(order_sem): value 0 hai to BLOCK */
    printf("B: A ke baad wala kaam kar raha hoon\n");
    return NULL;
}

void *user(void *a) {                         /* limited resource ka user */
    sem_wait(&slots);                         /* ek slot lo (khaali nahi to block) */
    int now = atomic_fetch_add(&inside, 1) + 1;
    int m = atomic_load(&max_inside);
    while (now > m && !atomic_compare_exchange_weak(&max_inside, &m, now)) ;
    usleep(100000);                           /* 0.1 sec resource use */
    atomic_fetch_sub(&inside, 1);
    sem_post(&slots);                         /* slot wapas */
    return NULL;
}

void *inc(void *a) {                          /* binary semaphore se mutual exclusion */
    for (int i = 0; i < 100000; i++) {
        sem_wait(&bin);                       /* P(bin)  : entry */
        shared_counter++;                     /* critical section */
        sem_post(&bin);                       /* V(bin)  : exit  */
    }
    return NULL;
}

int main(void) {
    /* --- 1) Ordering: semaphore = 0 --- */
    sem_init(&order_sem, 0, 0);
    pthread_t a, b;
    pthread_create(&b, NULL, task_B, NULL);   /* B pehle shuru kiya, par wo wait karega */
    pthread_create(&a, NULL, task_A, NULL);
    pthread_join(a, NULL); pthread_join(b, NULL);

    /* --- 2) Counting semaphore: 5 threads, sirf 2 ek saath --- */
    sem_init(&slots, 0, 2);
    pthread_t t[5];
    struct timespec s, e; clock_gettime(CLOCK_MONOTONIC, &s);
    for (int i = 0; i < 5; i++) pthread_create(&t[i], NULL, user, NULL);
    for (int i = 0; i < 5; i++) pthread_join(t[i], NULL);
    clock_gettime(CLOCK_MONOTONIC, &e);
    double el = (e.tv_sec - s.tv_sec) + (e.tv_nsec - s.tv_nsec) / 1e9;
    printf("\nCounting semaphore (2 slots, 5 threads): ek saath max andar = %d, total time = %.1f sec\n",
           (int)atomic_load(&max_inside), el);

    /* --- 3) Binary semaphore as mutex --- */
    sem_init(&bin, 0, 1);
    pthread_t c[4];
    for (int i = 0; i < 4; i++) pthread_create(&c[i], NULL, inc, NULL);
    for (int i = 0; i < 4; i++) pthread_join(c[i], NULL);
    printf("Binary semaphore (4 threads x 100000): expected 400000, mila %ld\n", shared_counter);
    return 0;
}
```

**Output (2 baar chalaya, same):**
```
B: shuru ho gaya, A ka wait kar raha hoon...
A: pehla kaam khatam, B ko signal bhej raha hoon
B: A ke baad wala kaam kar raha hoon

Counting semaphore (2 slots, 5 threads): ek saath max andar = 2, total time = 0.3 sec
Binary semaphore (4 threads x 100000): expected 400000, mila 400000
```

**Samajh:**
1. **Ordering:** B pehle shuru hua par `sem_wait` par **block** ho gaya (value 0). A ne 1 sec baad `sem_post` kiya to B chala.
2. **Counting:** 5 threads, 2 slots ⇒ ek saath **max 2** andar. 5 threads / 2 = 3 rounds × 0.1 sec = **0.3 sec** ✅
3. **Binary:** mutex jaisa, counter sahi.

## 5️⃣ Java: Monitor (`synchronized`, `wait`, `notifyAll`)

```java
// MonitorDemo.java -- Java monitor: synchronized, wait(), notifyAll()
// Run: java MonitorDemo.java
public class MonitorDemo {

    static class UnsafeCounter {                 // koi sync nahi
        int c = 0;
        void inc() { c++; }
    }
    static class SafeCounter {                   // har method monitor lock leta hai
        private int c = 0;
        synchronized void inc() { c++; }
        synchronized int get() { return c; }
    }
    static class PingPong {                      // monitor + condition (wait/notifyAll)
        private boolean pingTurn = true;
        synchronized void ping(int i) throws InterruptedException {
            while (!pingTurn) wait();            // condition false: monitor chhodke WAIT
            System.out.println("ping " + i);
            pingTurn = false;
            notifyAll();                         // sone wale threads ko jagao
        }
        synchronized void pong(int i) throws InterruptedException {
            while (pingTurn) wait();
            System.out.println("pong " + i);
            pingTurn = true;
            notifyAll();
        }
    }

    public static void main(String[] args) throws Exception {
        final int N = 1_000_000;
        UnsafeCounter u = new UnsafeCounter();
        SafeCounter  s = new SafeCounter();
        Runnable r = () -> { for (int i = 0; i < N; i++) { u.inc(); s.inc(); } };
        Thread t1 = new Thread(r), t2 = new Thread(r);
        t1.start(); t2.start(); t1.join(); t2.join();
        System.out.println("UnsafeCounter: expected " + 2 * N + ", mila " + u.c);
        System.out.println("SafeCounter  : expected " + 2 * N + ", mila " + s.get());

        PingPong pp = new PingPong();
        Thread a = new Thread(() -> { try { for (int i = 1; i <= 3; i++) pp.ping(i); } catch (InterruptedException e) {} });
        Thread b = new Thread(() -> { try { for (int i = 1; i <= 3; i++) pp.pong(i); } catch (InterruptedException e) {} });
        b.start(); a.start(); a.join(); b.join();       // pong thread pehle start, par ping hi pehle chalega
    }
}
```

**Output (Java 21 par 3 baar chalaya; ping-pong har baar same):**
```
UnsafeCounter: expected 2000000, mila 1918374      <- 3 mein se sirf ek run mein; baaki 2 runs mein 2000000 aaya
SafeCounter  : expected 2000000, mila 2000000      <- teeno runs mein sahi
ping 1
pong 1
ping 2
pong 2
ping 3
pong 3
```

> ⚠️ **Dhyan:** 3 mein se **sirf ek run** mein race dikhi (1,918,374). Baaki 2 runs mein `UnsafeCounter` ka result sahi aaya, par iska matlab ye nahi ki code theek hai. Bas us run mein scheduler ne beech mein switch nahi kiya (meri test machine par 1 core hai), **bug phir bhi maujood tha.** Race condition ki yahi khatarnak baat hai: **kabhi kabhi sahi result de ke chhup jaati hai.**

**PingPong:** `b` (pong) pehle start hua, par `pingTurn = true` hai, to **pong `wait()`** par chala gaya. ping ke baad `notifyAll()` se pong jaga. Dono **monitor + condition (`while` + `wait`)** se baari-baari chale.

## 6️⃣ Linux commands (synchronization se related)

| Command | Kya karta hai |
|---|---|
| `flock /tmp/my.lock -c "command"` | **File lock** (mutex jaisa) ke saath command chalao. Doosra same lock wala wait karega |
| `flock -n /tmp/my.lock -c "cmd"` | Lock na mile to turant fail (non-blocking) |
| `ipcs -s` | System V **semaphores** ki list |
| `ls /dev/shm` | POSIX named semaphores/shared memory (`sem.*` files) |
| `ps -eLf` | Threads ki list (race debugging ke liye) |

---

# 🎤 Interview Corner (Part A)

🔥 = very frequently asked   ⭐ = sometimes asked

**Q1 🔥 Race condition kya hai? Example do.**
> "Race condition tab hoti hai jab do ya zyada processes ya threads shared data ko saath-saath access karte hain aur final result unke execution order par depend karta hai. Jaise do threads count++ karein: ye load, add aur store ke teen steps hain, beech mein switch ho jaye to ek update kho jaata hai aur count 7 ki jagah 6 aata hai."

**Q2 🔥 Critical section problem kya hai aur uski requirements kya hain?**
> "Critical section code ka wo hissa hai jisme shared data access hota hai. Problem ye hai ki ek time par sirf ek process andar ho. Solution ki teen requirements: mutual exclusion, progress, aur bounded waiting."

**Q3 🔥 Progress aur bounded waiting mein fark?**
> "Progress ka matlab hai ki agar CS khaali hai to wo process jo remainder section mein nahi hain, unke beech se agla chunne ka decision hamesha ke liye taala nahi ja sakta, yaani koi bekaar mein rok nahi sakta. Bounded waiting ka matlab hai ki ek process ke request karne ke baad doosre kitni baar CS mein ja sakte hain, us par limit ho, yaani starvation nahi."

**Q4 🔥 Peterson's solution samjhao.**
> "Peterson do processes ke liye software solution hai jisme do shared variables hote hain: turn aur flag array. Process pehle apna flag true karta hai aur turn doosre ko de deta hai, phir tab tak wait karta hai jab tak doosre ka flag true aur turn doosre ki ho. Jisne turn last likha wo wait karta hai. Ye teeno requirements satisfy karta hai, par sirf do processes ke liye hai aur modern hardware par memory barriers ke bina galat ho sakta hai."

**Q5 🔥 Test-and-Set aur Compare-and-Swap kya hain?**
> "Ye hardware ke atomic instructions hain. Test-and-set purani value return karke flag ko true set karta hai, ek hi atomic step mein. Compare-and-swap value ko sirf tab nayi value se badalta hai jab wo expected value ke barabar ho. Inse locks aur lock-free data structures bante hain. Basic versions mein bounded waiting nahi hoti."

**Q6 🔥 Mutex aur semaphore mein fark?**
> "Mutex ek locking mechanism hai jisme ownership hoti hai, yaani jisne lock liya wahi unlock karega, aur ye sirf mutual exclusion ke liye hai. Semaphore ek signaling mechanism hai, integer value ke saath, koi bhi process signal kar sakta hai, aur ye ordering aur resource counting ke liye bhi use hota hai."

**Q7 🔥 Binary aur counting semaphore mein fark?**
> "Binary semaphore ki value sirf 0 ya 1 hoti hai aur ye mutual exclusion ke liye use hota hai. Counting semaphore ki value kisi bhi non-negative integer tak ja sakti hai aur ye N identical resources, jaise printers ya buffer slots, manage karta hai."

**Q8 🔥 Spinlock kya hai? Kab use karte hain?**
> "Spinlock mein lock na milne par process loop mein spin karta rehta hai, yaani busy waiting. Ye tab acha hai jab critical section bahut chhoti ho aur multiprocessor system ho, kyunki context switch ki cost bachti hai. Single processor par ya lambi critical section mein ye CPU waste karta hai, wahan blocking mutex behtar hai."

**Q9 🔥 Monitor kya hai? Semaphore se kaise alag?**
> "Monitor ek high-level construct hai jisme shared data, procedures aur synchronization ek saath bundled hote hain, aur ek time par sirf ek process andar active hota hai, ye mutual exclusion automatic hai. Condition variables se wait aur signal hota hai. Semaphore low-level hai aur galti ka chance zyada hai. Java mein synchronized, wait aur notify monitor ka example hain."

**Q10 ⭐ Semaphore ko busy waiting ke bina kaise implement karte hain? Negative value ka matlab?**
> "Semaphore ke saath ek waiting queue rakhte hain. Wait mein value decrement hoti hai aur agar negative ho jaye to process block hokar queue mein jaata hai. Signal mein value increment hoti hai aur agar value zero ya negative hai to queue se ek process jagaya jaata hai. Negative value ka magnitude blocked processes ki sankhya hota hai."

**Q11 ⭐ Semaphores ke saath kaun si problems aati hain?**
> "Deadlock agar do semaphores ko ulte order mein liya jaye, starvation agar waiting queue LIFO ho, priority inversion, aur programming errors jaise wait aur signal ka order ulta ya bhool jaana, jisse mutual exclusion toot jaata hai."

**Q12 ⭐ Semaphore ke signal aur condition variable ke signal mein fark?**
> "Semaphore ka signal value badhata hai, isliye agar koi wait nahi kar raha tab bhi wo yaad rehta hai. Condition variable ka signal agar koi waiter nahi hai to bekaar jaata hai, isiliye condition ko hamesha while loop mein check karte hain."

**Q13 ⭐ Interrupts disable karke critical section kyun nahi banate?**
> "Single processor par chal sakta hai, par multiprocessor par doosre CPU par interrupts disable karne se doosre CPUs ruk nahi jaate, aur user programs ko ye power dena unsafe hai aur system timer ya I/O par asar daalta hai."

### 🪤 Cross-question traps

**Trap 1:** *"count++ ek hi line hai, to atomic nahi hoga kya?"*
→ **Nahi.** C ki ek line machine level par load, add, store teen steps hai. Atomic banane ke liye lock ya atomic type chahiye.

**Trap 2:** *"Binary semaphore aur mutex bilkul same hain na?"*
→ **Nahi.** Mutex mein ownership hoti hai (jo lock le wahi unlock kare), aur binary semaphore ko koi bhi process signal kar sakta hai. Mutex mutual exclusion ke liye, semaphore signaling ke liye zyada suitable.

**Trap 3:** *"Peterson's solution aaj kal real systems mein use hota hai?"*
→ **Nahi.** Modern CPUs instruction reorder karte hain aur ye sirf 2 processes ke liye hai. Real code mein hardware atomics aur OS locks use hote hain. Ye concept samajhne ke liye hai.

**Trap 4:** *"Spinlock hamesha mutex se fast hai?"*
→ **Nahi.** Sirf bahut chhoti critical section aur multiprocessor par. Single core par ya lambi CS mein spinning CPU waste karti hai aur holder ko chalne bhi nahi deti.

**Trap 5:** *"Agar signal pehle ho gaya aur wait baad mein, to signal kho jaayega?"*
→ **Semaphore mein nahi** (value badh jaati hai). **Condition variable mein haan** (agar us waqt koi wait nahi kar raha tha).

---

# 📝 MCQ Practice (Part A)

**Q1.** Race condition kab hoti hai?
(A) Jab process terminate ho  (B) Jab result shared data ke access ke order par depend kare  (C) Jab memory full ho  (D) Jab CPU idle ho
**Ans: (B)**

**Q2.** Critical section problem ke solution ki requirements mein kaun sa shaamil **nahi** hai?
(A) Mutual exclusion  (B) Progress  (C) Bounded waiting  (D) Sab processes ki speed barabar hona
**Ans: (D)**: Solution kisi speed assumption par nahi chalna chahiye.

**Q3.** "Bounded waiting" kis problem se bachata hai?
(A) Deadlock  (B) Starvation  (C) Race condition  (D) Thrashing
**Ans: (B)**

**Q4.** Peterson's solution kitne processes ke liye hai?
(A) 1  (B) 2  (C) n  (D) 3
**Ans: (B)**

**Q5.** Peterson's solution mein `turn` variable ka kya role hai?
(A) Ye batata hai ki kaun CS mein hai  (B) Tie-breaker: dono interested hon to kiski baari  (C) Ye lock ka count rakhta hai  (D) Ye process ID hai
**Ans: (B)**

**Q6.** Test-and-Set instruction kya karti hai?
(A) Sirf value test karti hai  (B) Value read karke atomically `true` set karti hai aur purani value return karti hai  (C) Do values swap karti hai  (D) Interrupt disable karti hai
**Ans: (B)**

**Q7.** Spinlock ka main nuksaan kya hai?
(A) Deadlock  (B) Busy waiting se CPU waste  (C) Memory zyada leta hai  (D) Ownership nahi hoti
**Ans: (B)**

**Q8.** Counting semaphore ki initial value 10 hai. 6 `wait` aur 4 `signal` ke baad value?
(A) 0  (B) 8  (C) 10  (D) 12
**Ans: (B)**: 10 − 6 + 4 = 8.

**Q9.** Semaphore ki value −3 hai. Iska matlab?
(A) Semaphore corrupt hai  (B) 3 processes blocked hain  (C) 3 resources free hain  (D) 3 processes CS mein hain
**Ans: (B)**

**Q10.** Do threads, har ek `x = x + 1` do-do baar (x = 0 se shuru, load-add-store). Minimum possible final value?
(A) 0  (B) 1  (C) 2  (D) 4
**Ans: (C)**: Brute force se verified: possible {2, 3, 4}.

**Q11.** `S1 = S2 = 0`. `P1: print A; signal(S1)`. `P2: wait(S1); print B; signal(S2)`. `P3: wait(S2); print C`. Output?
(A) Koi bhi order  (B) Hamesha A B C  (C) Deadlock  (D) C A B
**Ans: (B)**

**Q12.** Monitor mein ek time par kitne processes active ho sakte hain?
(A) Unlimited  (B) Sirf ek  (C) Do  (D) Jitne CPUs hon
**Ans: (B)**

**Q13.** Mutex ki kaun si property semaphore mein nahi hoti?
(A) Locking  (B) **Ownership** (jo lock le wahi unlock kare)  (C) Atomic operations  (D) Waiting queue
**Ans: (B)**

**Q14.** Condition variable par `signal()` kiya gaya jab koi process wait nahi kar raha tha. Kya hoga?
(A) Signal yaad rakha jaayega  (B) Koi asar nahi  (C) Deadlock  (D) Exception
**Ans: (B)**

---

# ⚡ Quick Revision Cheat-sheet (Part A)

- **Race condition:** shared data par concurrent access, result order par depend. `count++` = **load, add, store** (3 steps), atomic nahi. Single core par bhi hota hai. `count=5`, 2 threads ⇒ 6 ya 7.
- **Critical section** (entry / CS / exit / remainder). **3 requirements: Mutual Exclusion, Progress, Bounded Waiting.**
- **Peterson (2 processes):** `flag[i] = true; turn = j; while (flag[j] && turn == j);` Teeno requirements ✅, par sirf 2 processes, busy waiting, modern hardware par barriers/atomics chahiye.
- **Hardware:** **Test-and-Set** (atomic: old return + set true), **Compare-and-Swap** (update sirf tab jab value == expected). Basic TAS lock mein bounded waiting nahi. Atomic variables = CAS-based.
- **Mutex:** acquire/release, **ownership**. **Spinlock** = busy waiting mutex (chhoti CS + multiprocessor).
- **Semaphore:** integer S, atomic **wait/P (S--)**, **signal/V (S++)**. **Binary (0/1)** ME ke liye, **counting (N)** resources ke liye, **S = 0** ordering ke liye. Block/wakeup: **S < 0 ⇒ |S| processes blocked**. Problems: deadlock, starvation, priority inversion, galat order.
- **Monitor:** ADT + automatic mutual exclusion + **condition variables** (`wait` suspend + monitor chhodta, `signal` ek ko jagata; **waiter nahi to signal bekaar**). Java: `synchronized`, `wait`, `notify`/`notifyAll`.
- **Mutex vs Semaphore:** locking vs signaling, ownership vs koi bhi, ME vs ME + ordering + counting.
- **Numericals:** S = 10, 6 wait + 4 signal ⇒ **8**. S = 3, 8 wait + 2 signal ⇒ **−3 (3 blocked)**. 2 threads x N≥2 increments ⇒ **min 2**, max 2N.

---

## ➡️ Next: Section 5, Part B

**Classic synchronization problems with full code: Producer-Consumer (bounded buffer), Readers-Writers (first/second readers-writers problem), Dining Philosophers (deadlock-free solutions), Sleeping Barber (brief). C (pthreads + semaphores), aur Python/Java versions, with output.**

Ready ho to **"next"** bolo. 🚀
