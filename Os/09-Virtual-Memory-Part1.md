# 📘 Operating Systems — Section 9: Virtual Memory (Part A)

> **Is part mein (Part A):**
> 9.1 **Virtual Memory** kya hai, benefits
> 9.2 **Demand Paging**, valid-invalid bit
> 9.3 **Page Fault** aur uske handling ke steps
> 9.4 **Effective Access Time with Page Fault** (numericals)
> 9.5 **Copy-on-Write (COW)**
> 9.6 **Memory-Mapped Files**
> 💻 Code: C (demand paging ke asli page-fault counts, COW, `mmap`), Python (EAT calculator)
>
> **Next part (Part B):** **Page Replacement Algorithms** (FIFO, Optimal, LRU, Second Chance/Clock, LFU, MFU) ke solved numericals, **Belady's Anomaly**, frame allocation, **Thrashing**, **Working Set model**

---

## 📑 Index

1. [9.1 Virtual Memory](#91-virtual-memory-kya-hai)
2. [9.2 Demand Paging](#92-demand-paging)
3. [9.3 Page Fault aur handling](#93-page-fault-aur-uska-handling)
4. [9.4 EAT with Page Fault](#94-effective-access-time-with-page-fault)
5. [9.5 Copy-on-Write](#95-copy-on-write-cow)
6. [9.6 Memory-Mapped Files](#96-memory-mapped-files)
7. [Practice Problems](#-practice-problems-answers-ke-saath)
8. [Interview Corner](#-interview-corner-part-a)
9. [MCQ Practice](#-mcq-practice-part-a)
10. [Quick Revision Cheat-sheet](#-quick-revision-cheat-sheet-part-a)

---

# 9.1 Virtual Memory kya hai?

## 1️⃣ Ye kya hai?

**Virtual memory** = ek technique jisse **process ko chalne ke liye poora ka poora memory mein hona zaroori nahi.** Process ka **logical (virtual) address space**, **physical memory se bahut bada** ho sakta hai. Sirf **abhi zaroorat wale hisse (pages)** RAM mein rehte hain, baaki **disk par (swap space / backing store)**.

Programmer ko lagta hai ki uske paas **bahut badi continuous memory** hai. **OS aur MMU** peeche-peeche ye illusion sambhalte hain.

## 2️⃣ Real-life analogy: Library aur study table 📚

Library mein **10 lakh kitabein** (virtual memory, disk) hain, par aapke **study table (RAM)** par sirf **5-6 kitabein** aati hain. Aap sirf wahi kitaab table par rakhte ho jo **abhi padh rahe ho.** Doosri kitaab chahiye ho to **shelf se laate ho** (aur purani wapas rakhte ho). Aapko lagta hai ki **poori library aapke paas hai.**

## 3️⃣ Kyun zaroori hai?

Real programs ka **poora code ek saath kabhi use nahi hota**: error handling routines, kam use hone wale features, bade arrays/tables jinka sirf chhota hissa kaam aata hai. Phir bhi bina virtual memory ke **poora program RAM mein** chahiye hota. Isse:
- Program size **RAM se limited**.
- **Kam processes** ek saath memory mein ⇒ CPU utilization kam.
- Program load hone mein **bahut I/O**.

## 4️⃣ Fayde (⭐ interview)

| Fayda | Matlab |
|---|---|
| **Bade programs** | Program size RAM se zyada ho sakta hai |
| **Zyada multiprogramming** | Har process ke **kam pages** memory mein ⇒ **zyada processes** ek saath ⇒ CPU utilization aur throughput badhta hai |
| **Kam I/O** | Load/swap karte waqt **sirf zaroori pages** padhne/likhne padte hain |
| **Process creation tez** | **Copy-on-Write** (9.5) |
| **Sharing** | Shared libraries aur shared memory pages **ek hi copy** (Section 7) |
| **Aasan programming** | Programmer ko **physical memory ki limit** ki chinta nahi |

## 5️⃣ Kaise kaam karta hai? (structure)

```
   VIRTUAL ADDRESS SPACE (bada, process ka apna)
   +----------------------+  high address
   |        Stack ↓       |
   |      (khaali jagah)  |   <- sparse: beech mein hole, jiske liye
   |        Heap ↑        |      physical memory use hi nahi hoti
   |  Data / BSS / Text   |
   +----------------------+  0
           |   page table (har page ke liye: frame ya "disk par")
           ▼
   PHYSICAL MEMORY (chhoti)           BACKING STORE (disk / swap space)
   [ sirf zaroori pages ]  <──────►   [ baaki pages ]
```

**Virtual memory aam taur par demand paging se implement hoti hai** (9.2). (Segmentation se bhi ho sakti hai, par rare.)

## ❌ Common mistakes & confusions (9.1)

- **"Virtual memory = RAM badhana / swap partition"** ❌. Ye ek **abstraction/technique** hai. Swap space uska ek hissa hai.
- **"Virtual memory se programs fast chalte hain"** ❌. Ye **memory ki kami** handle karta hai. Agar bahut page faults hon to **slow** (thrashing, Part B).
- **Virtual address space = physical memory size** ❌. Virtual space **bahut bada** (32-bit par 4 GB, 64-bit par aur bhi bada), RAM chhoti.
- **Virtual memory sirf disk par hoti hai** ❌. Ye **RAM + disk dono ka combination** hai.

---

# 9.2 Demand Paging

## 1️⃣ Ye kya hai?

**Demand paging** = page ko **tabhi memory mein laao jab uski zaroorat ho (on demand).** Ye paging + swapping ka combination hai.

- **Lazy swapper / Pager:** **Swapper poore process** ko swap karta hai. **Pager sirf zaroori pages** laata hai. Demand paging mein pager use hota hai.
- **Pure demand paging:** process **bina kisi page ke** shuru hota hai. Pehle instruction par hi page fault, phir jaise-jaise chalega pages aate jaayenge.
- **Prepaging:** aage kaam aane wale pages **pehle se** load kar lena (guess karke).

## 2️⃣ Analogy: Zaroorat par saman mangwana 🛒

Poore mahine ka saman ek saath ghar mein rakhne ke bajaye (poora process load), aap **jab zaroorat ho tab kirana store se mangwaate ho** (demand paging). Ghar (RAM) chhota hai, par kaam chal jaata hai.

## 3️⃣ Kaise kaam karta hai? Valid-Invalid bit

**Page table** ki har entry mein **valid-invalid bit**:

| Bit | Matlab |
|---|---|
| **Valid (v)** | Page process ke logical space mein hai **aur abhi memory mein hai** (frame number mila hua) |
| **Invalid (i)** | **Ya to** page process ka legal page hi nahi hai, **ya** legal hai par **abhi disk par hai (memory mein nahi)** |

```
   Page table                        Physical memory           Backing store (disk)
   page 0:  frame 4  [v] ─────────►  frame 4: page 0
   page 1:  --       [i]  ........................................►  page 1 (disk par)
   page 2:  frame 6  [v] ─────────►  frame 6: page 2
   page 3:  --       [i]  ........................................►  page 3 (disk par)
   page 4:  frame 9  [v] ─────────►  frame 9: page 4
   page 5:  --       [i]  (process ka hai hi nahi: illegal)
```

**Invalid page ko access karna ⇒ page fault (trap)** ⇒ OS dekhta hai ki wo **legal par disk par** hai (to laao) ya **illegal** hai (to process ko maar do, **segmentation fault**).

**Zaroori hardware support:**
1. **Valid-invalid bit wali page table.**
2. **Secondary memory (swap space)**, aksar **disk/SSD ka ek hissa**, jahan memory mein na rehne wale pages rakhe hain.
3. **Instruction ko restart** kar sakne ki capability (page fault ke baad wahi instruction dobara chalana).

**Performance kyun theek?** **Locality of reference:** program kuch hi pages ko **baar-baar** use karta hai (temporal locality), aur paas-paas ke addresses (spatial locality). Isiliye page faults **kam** aate hain.

## 4️⃣ Code: Demand paging ko apni aankhon se dekho (C)

```c
/* demand.c -- Demand paging ko dekhna: malloc par memory milti hai, par ASLI frames pehli baar chhune par
   Compile: gcc demand.c -o demand                                                                          */
#include <stdio.h>
#include <stdlib.h>
#include <string.h>
#include <unistd.h>
#include <sys/resource.h>

long minor_faults(void) { struct rusage r; getrusage(RUSAGE_SELF, &r); return r.ru_minflt; }

long status_kb(const char *key) {                    /* /proc/self/status se VmSize / VmRSS padho (KB) */
    FILE *f = fopen("/proc/self/status", "r"); char line[256]; long v = -1;
    while (fgets(line, sizeof line, f))
        if (strncmp(line, key, strlen(key)) == 0) { sscanf(line + strlen(key), " %ld", &v); break; }
    fclose(f); return v;
}

int main(void) {
    size_t size = 100UL * 1024 * 1024;                /* 100 MB */
    long page = sysconf(_SC_PAGESIZE);
    printf("Page size = %ld B | 100 MB = %zu pages\n\n", page, size / page);
    printf("%-34s %10s %12s %12s\n", "Step", "faults", "VmSize(KB)", "VmRSS(KB)");

    long f0 = minor_faults();
    printf("%-34s %10ld %12ld %12ld\n", "1. shuru mein", 0L, status_kb("VmSize:"), status_kb("VmRSS:"));

    char *p = malloc(size);                           /* VIRTUAL space mili, physical frames abhi nahi */
    long f1 = minor_faults() - f0;
    printf("%-34s %10ld %12ld %12ld\n", "2. malloc(100 MB) ke baad", f1, status_kb("VmSize:"), status_kb("VmRSS:"));

    for (size_t i = 0; i < size; i += page) p[i] = 1; /* har page ko PEHLI baar chhua => har page par page fault */
    long f2 = minor_faults() - f0;
    printf("%-34s %10ld %12ld %12ld\n", "3. har page ek baar touch kiya", f2, status_kb("VmSize:"), status_kb("VmRSS:"));

    for (size_t i = 0; i < size; i += page) p[i] = 2; /* dobara: pages ab memory mein hain */
    long f3 = minor_faults() - f0;
    printf("%-34s %10ld %12ld %12ld\n", "4. dobara touch (2nd pass)", f3, status_kb("VmSize:"), status_kb("VmRSS:"));

    printf("\nPehli baar touch par naye faults = %ld  (pages = %zu)\n", f2 - f1, size / page);
    printf("Doosri baar touch par naye faults = %ld\n", f3 - f2);
    return 0;
}
```

**Output (x86-64 Linux par test kiya hua):**

```
Page size = 4096 B | 100 MB = 25600 pages

Step                                   faults   VmSize(KB)    VmRSS(KB)
1. shuru mein                               0         2688         1636
2. malloc(100 MB) ke baad                   4       105092         1764
3. har page ek baar touch kiya          25603       105092       104160
4. dobara touch (2nd pass)              25603       105092       104160

Pehli baar touch par naye faults = 25599  (pages = 25600)
Doosri baar touch par naye faults = 0
```

**Ye kya dikhata hai (⭐ bahut seekhne wali baat):**
1. **`malloc(100 MB)` par `VmSize` (virtual) 2688 KB se 105092 KB ho gaya** (~100 MB badha), par **`VmRSS` (asli RAM) sirf 1636 → 1764 KB** (negligible). **Memory sirf "wada" thi, frames nahi mile.**
2. **Har page ko pehli baar chhune par page fault:** 25,600 pages ke liye **~25,599 faults**. Ab **`VmRSS` ≈ 104 MB** ho gaya (frames mil gaye).
3. **Doosri pass mein 0 naye faults:** pages ab memory mein hain. Yahi demand paging hai.
4. Ye **minor page faults** hain (disk I/O nahi: OS ne bas ek **khaali (zero-filled) frame** diya). Aage dekhoge: **major** fault mein disk se padhna padta hai.

## ❌ Common mistakes & confusions (9.2)

- **"malloc karte hi RAM mil jaati hai"** ❌. **Virtual space** milti hai, **frames pehli baar touch par** (demo se dekha).
- **Invalid bit = sirf illegal address** ❌. **Legal par disk par** bhi ho sakta hai.
- **Pager = swapper** ❌. **Swapper poora process**, **pager sirf zaroori pages.**
- **Locality na ho to demand paging bekaar** ✅ sahi hai (bahut faults).

---

# 9.3 Page Fault aur uska handling

## 1️⃣ Ye kya hai?

**Page fault** = process ne aisa **page access kiya jiski page-table entry mein invalid bit** hai (page memory mein nahi hai). Ye **hardware se aane wala trap** hai jo OS ko control de deta hai. **Ye error nahi, normal ghatna hai** (demand paging ka hissa).

## 2️⃣ Page Fault handling: 6 steps (⭐⭐⭐)

```
 (1) CPU ne page reference kiya ──► page table mein INVALID bit mila
        │
        ▼ trap to OS (PAGE FAULT)
 (2) OS internal table (PCB) check karta hai:
        ├── Illegal reference?  ──► process TERMINATE (segmentation fault)
        └── Legal par memory mein nahi (disk par) ──► aage
        │
 (3) Free frame dhoondho  (free-frame list se; na ho to page replacement, Part B)
        │
 (4) Disk operation schedule karo: page ko disk se us frame mein padho
        │      process BLOCKED (Running → Waiting), CPU kisi aur process ko
        │
 (5) Disk interrupt aaya, padhna khatam:
        page table update (frame number, valid bit = v), internal table update
        │
 (6) Jis instruction se fault hua tha use RESTART karo
        process Ready → Running; ab wahi instruction poora ho jaata hai
```

**Instruction restart kyun possible?** Fault hone par CPU ka state (PC, registers) save hota hai. Page aane ke baad wahi instruction **dobara shuru**, jaise kuch hua hi nahi. (Jo instruction memory ko beech mein modify karti hai uske liye hardware extra dhyan rakhta hai.)

## 3️⃣ Page Fault service time ke 3 hisse

| Hissa | Kya | Typical time |
|---|---|---|
| Fault interrupt service | OS ka handler chalna | **1 se 100 µs** |
| **Page ko padhna (disk I/O)** | Seek + rotational latency + transfer | **~8 ms (HDD)** (SSD par kaafi kam, ~0.1 ms ya aas-paas) |
| Process restart | Instruction dobara chalana | **1 se 100 µs** |

👉 **Disk wala hissa baaki dono se ~1000 guna bada hota hai.** Isiliye page fault bahut mehnga hai.

## 4️⃣ Minor vs Major page fault (⭐ Linux)

| | **Minor (soft) fault** | **Major (hard) fault** |
|---|---|---|
| Page kahan hai | **Memory mein hi hai** (jaise zero page, shared page, page cache) | **Sirf disk par** |
| Kaam | Bas **page table mein mapping** jodna ya **khaali frame dena** | **Disk se padhna** |
| Cost | **Sasta** (microseconds) | **Mehnga** (milliseconds) |
| Hamara demo | **25,599 minor faults** | — |

Linux mein ye counts `ps -o min_flt,maj_flt` aur `getrusage()` (`ru_minflt`, `ru_majflt`) se milte hain.

## 5️⃣ Page fault vs TLB miss vs Segmentation fault (⭐ confusion)

| | **TLB miss** | **Page fault** | **Segmentation fault** |
|---|---|---|---|
| Matlab | TLB mein entry nahi | Page table mein **invalid** (page memory mein nahi) | **Illegal address** (process ka hai hi nahi) ya galat permission |
| Page memory mein? | **Haan** | **Nahi** (legal par disk par / abhi allocate nahi) | Wahan page hai hi nahi |
| Kaun handle | Hardware/OS (page table dekh ke) | **OS** (disk se laata hai) | OS **process ko SIGSEGV** bhejke maarta hai |
| Cost | Kuch ns se sub-µs | **ms (major)** | Process khatam |

**Page fault ke baad free frame na ho to?** OS ko **kisi purane page ko hataana** padta hai: **page replacement** (algorithms Part B mein). Agar hataya hua page **modified (dirty)** hai to use **pehle disk par likhna** padta hai (extra I/O).

## ❌ Common mistakes & confusions (9.3)

- **"Page fault ek error hai"** ❌. **Normal event**, OS usse handle karta hai (sirf illegal access par process maarta hai).
- **"Page fault mein process hamesha terminate"** ❌. Sirf **illegal reference** par.
- **Page fault aur TLB miss same** ❌ (upar table).
- **Fault ke baad agla instruction chalta hai** ❌. **Wahi instruction restart** hota hai.
- **Page fault ke dauran CPU idle** ❌. OS **doosre process ko CPU** de deta hai (isiliye multiprogramming zaroori).

---

# 9.4 Effective Access Time with Page Fault

## 1️⃣ Formula (⭐⭐⭐)

Maan lo **p** = **page fault rate (probability)**, 0 ≤ p ≤ 1. **m** = memory access time. **T_fault** = page fault service time (pura).

```
        EAT  =  (1 − p) × m   +   p × T_fault
```

- p = 0 ⇒ koi fault nahi ⇒ EAT = m.
- p = 1 ⇒ har access par fault.

**Page fault ke saath chhota sa fark bhi bahut asar karta hai**, kyunki T_fault (ms) ≫ m (ns).

### ✏️ Solved Example 1: Galvin (⭐⭐⭐)

**Q.** m = **200 ns**, page-fault service time = **8 ms** (= 8,000,000 ns). p = **1/1000**. EAT? Slowdown?

- EAT = (1 − p) × 200 + p × 8,000,000 = 200 + p × (8,000,000 − 200) = **200 + 7,999,800 × p** ns
- p = 0.001 ⇒ EAT = 200 + 7,999.8 = **8199.8 ns ≈ 8.2 µs** ✅
- Slowdown = 8199.8 / 200 ≈ **41 guna** *(Galvin round karke "factor of 40" kehta hai)*. **1000 mein sirf 1 fault** aur computer **41 guna slow!**

**Ab batao: slowdown 10% se kam rakhna ho to p kitna?**
- EAT < 220 ns (200 ka 110%) ⇒ 200 + 7,999,800 × p < 220 ⇒ p < 20 / 7,999,800 = **2.5 × 10⁻⁶**
- Yaani **399,990 accesses mein 1 se kam fault** ✅ (kareeb **4 lakh mein 1**).

👉 **Seekh:** page fault rate **bahut kam** rakhna padta hai. Isiliye **good page replacement algorithm** aur **locality** zaroori.

### ✏️ Solved Example 2: Dirty pages ke saath (⭐ GATE-style)

**Q.** m = 100 ns. p = 0.01. Page fault ke **70%** cases mein replace hone wala page **clean** (service time **8 ms**), **30%** mein **dirty** (pehle disk par likhna padta hai, service time **20 ms**). EAT?

- Average service time = 0.7 × 8 ms + 0.3 × 20 ms = 5.6 + 6 = **11.6 ms**
- EAT = 0.99 × 100 ns + 0.01 × 11,600,000 ns = 99 + 116,000 = **116,099 ns ≈ 116 µs** ✅

### ✏️ Solved Example 3: Reverse, kitna p chahiye?

**Q.** m = 100 ns, service time = 10 ms. **EAT ≤ 120 ns** ke liye maximum p?
- 100 + p × (10,000,000 − 100) ≤ 120 ⇒ p ≤ 20 / 9,999,900 ≈ **2.0 × 10⁻⁶**
- Yaani **~5 lakh accesses mein 1 fault** se zyada nahi ✅

### ✏️ Solved Example 4: TLB + page fault dono (⭐)

**Q.** TLB hit ratio h = 0.9, ε = 10 ns, m = 100 ns, page fault rate p = 0.001, service = 8 ms. EAT?
- Fault ke bina EAT (single-level): 0.9 × 110 + 0.1 × 210 = 99 + 21 = **120 ns**
- Fault ke saath: (1 − 0.001) × 120 + 0.001 × 8,000,000 = 119.88 + 8000 = **8119.88 ns** ✅

*(Sab Python se verify; code neeche.)*

## ❌ Common mistakes & confusions (9.4)

- **p ko percent mein daalna** (jaise 0.1 ki jagah 1/1000). **p probability** hai (0 se 1).
- **Service time ns mein, memory time ms mein mix** karna. **Units barabar** karo (ns ya ms).
- **EAT = m + p × T_fault** (ye approximate hai jab p chhota). **Exact: (1 − p) × m + p × T_fault.**
- Dirty page ka **extra write time** bhoolna.

---

# 9.5 Copy-on-Write (COW)

## 1️⃣ Ye kya hai?

**COW** = `fork()` ke baad **child ko parent ke pages ki copy turant nahi milti.** Dono **same physical pages share** karte hain, **read-only (COW) mark** karke. **Jab koi ek process us page par likhta hai, tab sirf us page ki copy** banti hai.

## 2️⃣ Analogy: Shared Google Doc ka "Make a copy" ✏️

Dost ko apni notebook ka **photocopy** dene ke bajaye, dono **same notebook padhte ho** (share). Jis din koi **kuch likhna** chahe, **sirf us ek page ki photocopy** bana ke wo apne paas rakh leta hai.

## 3️⃣ Kyun zaroori hai?

`fork()` mein agar **poori memory copy** karte to bahut **slow** aur **memory-heavy** hota, aur aksar child **turant `exec()`** karke naya program chalata hai (copy bekaar). COW se **fork() lagbhag free** ho jaata hai.

## 4️⃣ Kaise kaam karta hai?

```
 fork() ke turant baad:
   Parent page table:  page A ──► frame 7  [read-only, COW]
   Child  page table:  page A ──► frame 7  [read-only, COW]     (ek hi physical frame)

 Child page A par LIKHTA hai:
   (1) write read-only page par ⇒ PAGE FAULT
   (2) OS: COW page hai ⇒ NAYA free frame lo (zero-fill pool se), page A ki copy usme
   (3) Child ka page table: page A ──► frame 12 [read-write]   (parent ka frame 7 jaisa ka taisa)
   (4) Write instruction restart ⇒ ab child apne frame par likhta hai
```
Jo pages **kisi ne nahi likhe** (code, read-only data), wo **hamesha share** rehte hain.

**vfork():** child **parent ka address space bina copy ke seedha use** karta hai, parent **tab tak suspend** jab tak child `exec` ya `exit` na kare. **Sirf tab safe jab child turant exec kare.** (COW se zyada risky, par aur tez.)

## 5️⃣ Code: COW ko naap ke dekho (C)

```c
/* cow.c -- Copy-on-Write: fork ke baad child jab tak likhe nahi, pages share; likhne par page-wise copy
   Compile: gcc cow.c -o cow         Run: ./cow read | ./cow write10 | ./cow writeall               */
#include <stdio.h>
#include <stdlib.h>
#include <string.h>
#include <unistd.h>
#include <sys/resource.h>
#include <sys/wait.h>

long minor_faults(void) { struct rusage r; getrusage(RUSAGE_SELF, &r); return r.ru_minflt; }

int main(int argc, char **argv) {
    const char *mode = argc > 1 ? argv[1] : "read";
    size_t pages = 20000, page = sysconf(_SC_PAGESIZE);            /* 20000 x 4 KB = ~78 MB */
    char *p = malloc(pages * page);
    for (size_t i = 0; i < pages; i++) p[i * page] = 'P';          /* parent ne saare pages touch kiye (frames mile) */

    fflush(stdout);
    pid_t pid = fork();                                            /* fork: koi page copy NAHI hua, sirf page tables */
    if (pid == 0) {
        long before = minor_faults();
        long sum = 0;
        if (strcmp(mode, "read") == 0) {
            for (size_t i = 0; i < pages; i++) sum += p[i * page];                     /* sirf padho */
        } else {
            size_t n = strcmp(mode, "write10") == 0 ? pages / 10 : pages;              /* 10% ya 100% pages likho */
            for (size_t i = 0; i < n; i++) p[i * page] = 'C';
        }
        long after = minor_faults();
        printf("CHILD  [%-8s]: naye page faults = %ld\n", mode, after - before);
        fflush(stdout);                                            /* _exit buffer flush nahi karta */
        _exit(0);
    }
    wait(NULL);
    printf("PARENT: p[0] = '%c' (child ne 'C' likha tha, parent ka copy nahi badla)\n", p[0]);
    return 0;
}
```

**Output (test kiya hua):**

| Run | Child ka kaam | Child ke naye page faults | Matlab |
|---|---|---|---|
| `./cow read` | Sirf padha (20,000 pages) | **2** | Koi copy nahi, sab pages **share** |
| `./cow write10` | 10% pages likhe (**2,000 pages**) | **2002** | **Sirf likhe hue pages ki copy** (har ek par 1 fault) |
| `./cow writeall` | Saare pages likhe (**20,000 pages**) | **20002** | Poora copy (fir bhi ek-ek karke, on demand) |

Teeno mein **parent ka `p[0]` = `'P'` hi raha** ⇒ child ke likhne se parent ka data **nahi badla** (alag copy bani) ✅. Baseline **+2 faults** child ke apne chhote kaamon (stack, printf) ke hain.

**Numerical (isi se):** 20,000 pages × 4 KB = 80,000 KB ≈ **78 MB**. Child ne 10% likha ⇒ **2,000 pages × 4 KB = 8,000 KB ≈ 7.8 MB** copy hue, **poore 78 MB nahi**. **~90% copy bach gayi.** Aur agar child turant `exec()` kare to lagbhag **0** pages copy honge.

## ❌ Common mistakes & confusions (9.5)

- **"fork() par memory turant copy hoti hai"** ❌. **COW:** copy **likhne par, page-wise.**
- **"COW mein parent ka data badal jaata hai"** ❌. Likhne wale ko **nayi private copy** milti hai.
- **COW sirf fork ke liye** ❌. Ye **zero-fill-on-demand**, `MAP_PRIVATE` file mapping mein bhi use hota hai.
- **vfork aur fork same** ❌. vfork **address space share**, parent **suspend**.

---

# 9.6 Memory-Mapped Files

## 1️⃣ Ye kya hai?

**Memory-mapped file** = file ko **process ke virtual address space mein map** kar dena. Phir file ko **normal memory ki tarah pointer se** padhte/likhte hain, **`read()`/`write()` ke bina.**

- File ke pages **demand paging** se aate hain (pehli baar access par page fault, OS file ka block memory mein laata hai).
- **Likhne par** (MAP_SHARED) changes file mein wapas jaate hain (OS khud, ya `msync()` / `munmap()` par).
- **Kai processes** ek hi file ko map karein to **ek hi physical pages share** karte hain ⇒ **IPC (shared memory)** ka tareeka (Section 7).

## 2️⃣ Analogy: Kitaab ko seedha dekhna vs notes banana 📖

`read()` = kitaab ke kuch pages ka **photocopy** (alag buffer) bana kar padhna. **`mmap`** = **kitaab ko seedha apni mez par khol lena.** Jo likha, wahi kitaab mein likha gaya.

## 3️⃣ Kaise kaam karta hai?

```c
char *m = mmap(NULL, length, PROT_READ | PROT_WRITE, MAP_SHARED, fd, 0);
//             addr  size    permissions            sharing    file offset
m[0] = 'X';          // seedha file ke pehle byte ko badal diya (memory ki tarah)
munmap(m, length);   // mapping hatao (aur changes disk par)
```

| Flag | Matlab |
|---|---|
| **`MAP_SHARED`** | Changes **file mein** jaate hain aur **doosre processes ko dikhte** hain |
| **`MAP_PRIVATE`** | **COW**: apni private copy, **file nahi badalti** |
| **`MAP_ANONYMOUS`** | File nahi, sirf **zero-filled memory** (malloc ke bade allocations aise hi) |

### Code

```c
/* mmap_demo.c -- Memory-mapped file: file ko memory ki tarah padho/likho
   Compile: gcc mmap_demo.c -o mmap_demo                                   */
#include <stdio.h>
#include <stdlib.h>
#include <string.h>
#include <fcntl.h>
#include <unistd.h>
#include <sys/mman.h>
#include <sys/stat.h>

int main(void) {
    const char *path = "/tmp/mmap_demo.txt";
    int fd = open(path, O_CREAT | O_RDWR | O_TRUNC, 0644);
    const char *text = "Hello OS, ye file mmap se badli jayegi\n";
    write(fd, text, strlen(text));

    struct stat st; fstat(fd, &st);
    char *m = mmap(NULL, st.st_size, PROT_READ | PROT_WRITE, MAP_SHARED, fd, 0);   /* file ko address space mein map */
    if (m == MAP_FAILED) { perror("mmap"); return 1; }

    printf("mmap se padha (read() ke bina): %.*s", (int)st.st_size, m);            /* pointer se seedha padhna */
    memcpy(m, "HELLO", 5);                                                         /* pointer se likhna = file mein likhna */
    msync(m, st.st_size, MS_SYNC);                                                 /* disk par pakka karo */
    munmap(m, st.st_size);
    close(fd);

    char buf[100] = {0};
    fd = open(path, O_RDONLY); read(fd, buf, sizeof buf - 1); close(fd);
    printf("Normal read() se file ka naya content: %s", buf);
    unlink(path);
    return 0;
}
```

**Output (test kiya hua):**
```
mmap se padha (read() ke bina): Hello OS, ye file mmap se badli jayegi
Normal read() se file ka naya content: HELLO OS, ye file mmap se badli jayegi
```
`memcpy(m, "HELLO", 5)` ek **memory write** thi, par **file ka content badal gaya** (`Hello` → `HELLO`) ✅.

### `read()/write()` vs `mmap`

| | **`read()` / `write()`** | **`mmap`** |
|---|---|---|
| Data copy | Kernel buffer → user buffer (**extra copy**) | **Seedha page cache ke pages map** (kam copy) |
| System call | Har read/write par | Sirf map/unmap par |
| Access | Sequential/explicit offset | **Random access** pointer se aasan |
| Bade files | Buffer chahiye | Poori file map kar sakte hain, **zaroorat ke pages hi load** |
| Sharing | Alag copies | **Pages share** (IPC) |
| Kab achha | Chhoti files, streaming | Bade files, random access, shared data |

**Real use:** executables aur **shared libraries** (`.so`) ko load karna `mmap` se hi hota hai. **Windows:** `CreateFileMapping`, `MapViewOfFile`. **Java:** `MappedByteBuffer` (`FileChannel.map`). **Python:** `mmap` module.

## ❌ Common mistakes & confusions (9.6)

- **"mmap poori file RAM mein load kar deta hai"** ❌. **Demand paging**, sirf chhue hue pages.
- **"MAP_PRIVATE se file badal jaati hai"** ❌. **Private COW copy**, file nahi.
- **"mmap se changes turant disk par"** ❌. OS **baad mein** likhta hai, pakka karne ke liye **`msync()`**.
- **File ke size se bahar wale mapped hisse ko chhuna** ❌ ⇒ **SIGBUS (bus error)**. Zaroorat ho to pehle `ftruncate()` se file ko badi karo (jaise `shm.c` mein Section 7 mein kiya tha).

---

# 💻 Code: Page fault ka EAT (Python)

```python
# fault_eat.py -- Page fault ke saath Effective Access Time (EAT)
#   EAT = (1 - p) * memory_access + p * page_fault_service_time
def eat(p, m_ns, fault_ns):
    return (1 - p) * m_ns + p * fault_ns

m = 200                       # ns
fault = 8_000_000             # 8 ms = 8,000,000 ns
print("p = 1/1000 ->", round(eat(1/1000, m, fault), 1), "ns")
limit_p = (220 - 200) / (fault - 200)                      # slowdown 10% se kam
print(f"10% se kam slowdown: p < {limit_p:.3e}  = 1 fault per {1/limit_p:,.0f} accesses")

svc = 0.7 * 8e6 + 0.3 * 20e6                               # dirty pages ke saath average service time
print("Dirty case EAT:", eat(0.01, 100, svc), "ns")
```

**Output (test kiya hua):**
```
p = 1/1000 -> 8199.8 ns
10% se kam slowdown: p < 2.500e-06  = 1 fault per 399,990 accesses
Dirty case EAT: 116099.0 ns
```

## 🐧 Linux commands (virtual memory)

| Command | Kya dikhata hai |
|---|---|
| `ps -o pid,min_flt,maj_flt,vsz,rss,cmd -p <pid>` | Process ke **minor/major faults**, **VSZ (virtual)**, **RSS (resident)** |
| `grep -E "VmSize|VmRSS|VmSwap" /proc/<pid>/status` | Virtual size, resident, swap mein kitna |
| `cat /proc/<pid>/smaps` | Har mapping ka detail (kitna resident, shared, private) |
| `vmstat 1` | **`si`/`so`** (swap in/out), **`bi`/`bo`** (block I/O), har second |
| `free -h`, `swapon --show` | Memory aur swap ki sthiti |
| `perf stat -e page-faults,major-faults ./prog` | Faults count (agar `perf` installed ho; **maine run nahi kiya**) |
| `/usr/bin/time -v ./prog` | Major/minor faults ki report (agar installed ho; mere sandbox mein nahi tha, **run nahi kiya**) |

```bash
$ ps -o pid,min_flt,maj_flt,vsz,rss,cmd -p $$      # (test kiya hua format)
  PID  MINFL  MAJFL    VSZ   RSS CMD
  402    521      0   4332  3432 /bin/bash ...
```

---

# 📝 Practice Problems (answers ke saath)

1. **m = 100 ns**, page-fault service time **5 ms**, fault rate **p = 1/5000**. EAT?
2. **m = 250 ns**, service **6 ms**. **5% se zyada slowdown** nahi chahiye. Maximum p?
3. **m = 100 ns**, EAT **1 µs (1000 ns)** mil raha hai, service time **10 ms**. Page fault rate p?
4. **p = 0.01**, **m = 100 ns**. **80% faults mein clean page** (service **8 ms**), **20% dirty** (**20 ms**). EAT?
5. Ek program **25,600 pages** ko pehli baar touch karta hai (sab major faults). **HDD (10 ms/fault)** par vs **SSD (0.1 ms/fault)** par kitna time lagega (sirf fault handling)?
6. Parent process **100 MB**, page size **4 KB**. `fork()` ke baad child **20% pages** badalta hai. COW mein kitna data copy hua, aur kitne pages?
7. Process ke **8 logical pages (0 se 7)** hain. Page table mein pages 0, 2, 5 **valid**, baaki **invalid**. Process page **5**, page **3**, page **9** access karta hai. Har ek ka kya hoga?
8. TLB hit ratio **0.95**, ε = **10 ns**, m = **100 ns**, p = **0.0005**, service **8 ms**. EAT? (single-level paging.)

### ✅ Answers

1. EAT = (1 − 1/5000) × 100 + (1/5000) × 5,000,000 = 99.98 + 1000 = **1099.98 ns ≈ 1.1 µs** (m ka **11 guna**).
2. 5% slowdown ⇒ EAT ≤ 262.5 ns. 250 + p × (6,000,000 − 250) ≤ 262.5 ⇒ p ≤ 12.5 / 5,999,750 ≈ **2.08 × 10⁻⁶** (≈ **4.8 lakh accesses mein 1 fault**).
3. 100 + p × (10,000,000 − 100) = 1000 ⇒ p = 900 / 9,999,900 ≈ **9.0 × 10⁻⁵** (≈ 1 fault per 11,111 accesses).
4. Avg service = 0.8 × 8 + 0.2 × 20 = 6.4 + 4 = **10.4 ms**. EAT = 0.99 × 100 + 0.01 × 10,400,000 = 99 + 104,000 = **104,099 ns ≈ 104 µs**.
5. HDD: 25,600 × 10 ms = 256,000 ms = **256 sec (~4 min 16 sec)**. SSD: 25,600 × 0.1 ms = 2,560 ms = **2.56 sec**. (SSD **100 guna tez.**)
6. Pages = 100 MB / 4 KB = 25,600. 20% = **5,120 pages** copy hue. Data = 5,120 × 4 KB = 20,480 KB = **20 MB** (poore 100 MB ke bajaye).
7. **Page 5:** valid ⇒ **normal access, fault nahi.** **Page 3:** legal par invalid (disk par) ⇒ **page fault**, OS disk se laayega, instruction restart. **Page 9:** process ke address space mein hai hi nahi (0 se 7 hi legal) ⇒ **illegal reference ⇒ process terminate (segmentation fault).**
8. Fault ke bina EAT = 0.95 × 110 + 0.05 × 210 = 104.5 + 10.5 = **115 ns**. Fault ke saath = (1 − 0.0005) × 115 + 0.0005 × 8,000,000 = 114.9425 + 4000 = **4114.94 ns ≈ 4.1 µs**.

---

# 🎤 Interview Corner (Part A)

🔥 = very frequently asked   ⭐ = sometimes asked

**Q1 🔥 Virtual memory kya hai? Fayde?**
> "Virtual memory ek technique hai jisme process ko poora memory mein hone ki zaroorat nahi, uska logical address space physical memory se bada ho sakta hai. Sirf zaroori pages RAM mein hote hain, baaki disk par. Fayde: bade programs chal sakte hain, zyada processes ek saath rehte hain jisse CPU utilization badhta hai, load aur swap mein kam I/O lagta hai, aur sharing aur fast process creation milti hai."

**Q2 🔥 Demand paging kya hai?**
> "Demand paging mein page ko tabhi memory mein laate hain jab uski zaroorat ho. Pager sirf zaroori pages laata hai, poore process ko nahi, jabki swapper poore process ko swap karta hai. Pure demand paging mein process bina kisi page ke shuru hota hai."

**Q3 🔥 Page fault kya hai aur kaise handle hota hai?**
> "Jab process aisa page access kare jiski page table entry invalid hai, hardware OS ko trap deta hai, ye page fault hai. OS pehle dekhta hai ki reference illegal to nahi, illegal ho to process terminate. Legal ho to free frame dhoondhta hai, disk se page ko us frame mein padhne ka operation schedule karta hai, tab tak process block rehta hai. Padhna khatam hone par page table update karta hai aur fault wale instruction ko restart karta hai."

**Q4 🔥 Valid-invalid bit ka matlab?**
> "Valid ka matlab page process ke logical space mein hai aur memory mein hai. Invalid ka matlab ya to page illegal hai, ya legal hai par abhi disk par hai. Invalid access par page fault hota hai."

**Q5 🔥 Page fault ke saath EAT ka formula? Fault rate kitna kam hona chahiye?**
> "EAT equals 1 minus p times m plus p times page fault service time. Service time milliseconds mein hota hai jabki m nanoseconds mein, isliye chhota sa p bhi bahut asar karta hai. Jaise m 200 ns, service time 8 ms aur p 1 by 1000 par EAT lagbhag 8.2 microseconds, yaani 41 guna slow. 10 percent se kam slowdown ke liye p 2.5 times 10 to the power minus 6 se chhota hona chahiye."

**Q6 ⭐ Minor aur major page fault mein fark?**
> "Minor fault mein page memory mein hi hota hai, jaise zero-filled frame ya shared page, bas mapping jodni hoti hai, disk I/O nahi hota, sasta hai. Major fault mein page sirf disk par hota hai, use padhna padta hai, jo milliseconds ka kaam hai."

**Q7 🔥 Copy-on-Write kya hai?**
> "fork ke baad parent aur child pages ko share karte hain, read-only mark karke. Jab koi ek process kisi page par likhta hai to page fault hota hai, OS us page ki ek nayi copy banata hai aur likhne wale ke page table mein lagata hai. Sirf modified pages copy hote hain, isliye fork tez aur memory-efficient hota hai."

**Q8 ⭐ fork aur vfork mein fark?**
> "fork COW ke saath child ko parent ke address space ki lazy copy deta hai. vfork mein child parent ka address space seedha use karta hai aur parent tab tak suspend rehta hai jab tak child exec ya exit na kare. vfork sirf tab safe hai jab child turant exec kare."

**Q9 ⭐ Memory-mapped file kya hai aur fayda?**
> "File ko process ke address space mein map kar dete hain aur pointer se padhte-likhte hain, read aur write system calls ke bina. Pages demand paging se aate hain, extra copy bachti hai, random access aasan hai, aur kai processes MAP_SHARED se pages share karke IPC bhi kar sakte hain."

**Q10 ⭐ Page fault aur segmentation fault mein fark?**
> "Page fault mein legal page abhi memory mein nahi hota, OS use laata hai aur process aage chalta hai. Segmentation fault mein process ne illegal address ya galat permission se access kiya, OS use SIGSEGV bhejkar terminate kar deta hai."

**Q11 ⭐ Free frame na ho to page fault par kya hota hai?**
> "OS page replacement karta hai: kisi purane page ko memory se hataata hai. Agar wo page modified, yaani dirty, hai to use pehle disk par likhna padta hai. Kaun sa page hataya jaaye, ye page replacement algorithm tay karta hai, jaise FIFO, LRU aur Optimal."

**Q12 ⭐ malloc(100 MB) karte hi RAM mil jaati hai?**
> "Nahi. malloc virtual address space deta hai. Asli physical frames demand paging se pehli baar page touch karne par page fault ke through milte hain. Maine test mein dekha: malloc ke baad virtual size 100 MB badhi par resident size lagbhag wahi rahi."

### 🪤 Cross-question traps

**Trap 1:** *"Page fault matlab program mein bug?"*
→ **Nahi.** Ye **normal event** hai, demand paging ka hissa. Sirf **illegal access** bug (segfault).

**Trap 2:** *"Virtual memory se programs hamesha fast hote hain?"*
→ **Nahi.** Ye memory ki kami handle karta hai. **Zyada page faults** (thrashing) ho to **bahut slow**.

**Trap 3:** *"fork() par poori memory copy hoti hai na?"*
→ **Nahi, COW.** Copy sirf likhne par, page-wise. (Demo: child ne sirf padha to 2 faults, 10% likha to 2002.)

**Trap 4:** *"mmap file ko RAM mein load kar deta hai?"*
→ **Nahi.** Sirf mapping banti hai, pages **demand par** aate hain.

**Trap 5:** *"Page fault ke dauran CPU ruk jaata hai?"*
→ **Nahi.** Faulting process **blocked**, CPU doosre process ko milta hai.

---

# 📝 MCQ Practice (Part A)

**Q1.** Virtual memory ka main fayda?
(A) RAM ki speed badhana  (B) Process ko poora memory mein hone ki zaroorat nahi  (C) Disk size badhana  (D) CPU fast karna
**Ans: (B)**

**Q2.** Demand paging mein page kab memory mein laaya jaata hai?
(A) Process load hote hi saare  (B) Jab uski zaroorat ho  (C) Jab process terminate ho  (D) Boot par
**Ans: (B)**

**Q3.** Page table mein invalid bit ka matlab?
(A) Page hamesha illegal  (B) Page illegal ya legal par memory mein nahi  (C) Page dirty hai  (D) Page shared hai
**Ans: (B)**

**Q4.** Page fault handle karne ka sahi order?
(A) Trap → free frame dhoondho → disk se padho → page table update → instruction restart  (B) Disk se padho → trap → restart  (C) Restart → trap → padho  (D) Page table update → trap
**Ans: (A)** (illegal check bhi trap ke baad hota hai).

**Q5.** Page fault ke baad kaun sa instruction chalta hai?
(A) Agla instruction  (B) Wahi instruction dobara  (C) Process shuru se  (D) Koi nahi
**Ans: (B)**

**Q6.** EAT with page fault ka formula?
(A) m + p  (B) (1 − p) × m + p × T_fault  (C) p × m  (D) m × T_fault
**Ans: (B)**

**Q7.** m = 200 ns, service 8 ms, p = 1/1000. EAT lagbhag?
(A) 200 ns  (B) 1 µs  (C) 8.2 µs  (D) 8 ms
**Ans: (C)**: 200 + 7,999.8 = 8,199.8 ns.

**Q8.** Page fault service time mein sabse bada hissa?
(A) Interrupt service  (B) Disk se page padhna  (C) Instruction restart  (D) Page table update
**Ans: (B)**

**Q9.** Copy-on-Write mein page ki copy kab banti hai?
(A) fork() ke waqt  (B) Jab koi process us page par likhe  (C) Jab koi padhe  (D) Process terminate par
**Ans: (B)**

**Q10.** Child ne fork ke baad sirf data padha. COW mein kitne pages copy hue?
(A) Sab  (B) Aadhe  (C) Koi nahi  (D) Sirf stack
**Ans: (C)**

**Q11.** Memory-mapped file mein `MAP_PRIVATE` ka matlab?
(A) Changes file mein jaate hain  (B) Private COW copy, file nahi badalti  (C) File read-only  (D) File delete
**Ans: (B)**

**Q12.** Illegal address (process ke space se bahar) access karne par?
(A) Page fault, page load  (B) Process terminate (segmentation fault)  (C) Swap out  (D) TLB flush
**Ans: (B)**

**Q13.** Pager aur swapper mein fark?
(A) Koi nahi  (B) Pager sirf zaroori pages, swapper poora process  (C) Pager disk, swapper RAM  (D) Pager sirf kernel
**Ans: (B)**

**Q14.** `malloc(100 MB)` ke turant baad kaun sa size lagbhag 100 MB badhta hai?
(A) VmRSS (resident)  (B) VmSize (virtual)  (C) Dono  (D) Koi nahi
**Ans: (B)**: Frames pehli baar touch par milte hain (demo mein dekha).

---

# ⚡ Quick Revision Cheat-sheet (Part A)

- **Virtual memory:** process poora RAM mein nahi, **virtual space physical se bada**, baaki **disk (swap)** par. Fayde: bade programs, **zyada multiprogramming**, kam I/O, sharing, fast fork. Aksar **demand paging** se.
- **Demand paging:** page **tabhi laao jab zaroorat**. **Pager** (pages) vs **swapper** (poora process). **Pure demand paging** = bina pages ke shuru. **Valid-invalid bit:** invalid = illegal **ya** legal par disk par.
- **Page fault steps:** trap → **legal?** (nahi to terminate) → **free frame** → **disk se padho** (process block) → **page table update** → **instruction restart**.
- **Service time:** interrupt (1–100 µs) + **disk ~8 ms** + restart (1–100 µs). **Minor** fault (memory mein, sasta) vs **Major** (disk, mehnga).
- **EAT = (1−p)·m + p·T_fault.** Galvin: m = 200 ns, 8 ms, p = 1/1000 ⇒ **8.2 µs (~41x slow)**. 10% se kam slowdown ⇒ **p < 2.5×10⁻⁶**. Dirty pages ka **extra write**. **Units barabar** karo.
- **Page fault ≠ TLB miss ≠ segfault.** Page fault normal event, segfault illegal access (SIGSEGV).
- **COW:** fork par pages share (read-only COW), **likhne par us page ki copy**. Demo: read ⇒ 2 faults, 10% write (2000 pages) ⇒ 2002, all write ⇒ 20002. **vfork:** address space share, parent suspend.
- **mmap:** file ko address space mein map, pointer se access, **demand paged**. `MAP_SHARED` (file badalti, IPC), `MAP_PRIVATE` (COW), `MAP_ANONYMOUS`. Changes `msync()`/`munmap()` par pakke.
- **Demo yaad:** `malloc(100 MB)` ⇒ **VmSize +100 MB, RSS nahi badha**; pehli baar touch ⇒ **25,599 faults** (25,600 pages), doosri baar **0**.

---

## ➡️ Next: Section 9, Part B

**Page replacement algorithms: FIFO, Optimal, LRU, Second Chance (Clock), LFU, MFU ke fully solved numericals (reference strings, frames table, page fault count), Belady's Anomaly, frame allocation (equal/proportional, global/local), Thrashing, aur Working Set model. Python simulator ke saath.**

Ready ho to **"next"** bolo. 🚀
