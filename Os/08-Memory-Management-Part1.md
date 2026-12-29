# 📘 Operating Systems — Section 8: Memory Management (Part A)

> **Is part mein (Part A):**
> 8.1 Logical vs Physical address, **Address Binding**, **MMU**, base-limit registers
> 8.2 **Swapping**
> 8.3 **Contiguous allocation**: fixed/variable partitioning, **First/Best/Worst Fit**, **Fragmentation**, **Compaction**
> 8.4 **Paging** basics: page, frame, page table, **address translation**
> 💻 Code: Python (partition simulator, paging calculator), C (asli address se page number + offset)
>
> **Next part (Part B):** TLB aur **Effective Access Time** numericals, multilevel paging, inverted aur hashed page tables, **segmentation**, segmented paging

---

## 📑 Index

1. [8.1 Address, Binding, MMU](#81-logical-vs-physical-address-address-binding-mmu)
2. [8.2 Swapping](#82-swapping)
3. [8.3 Contiguous Allocation](#83-contiguous-memory-allocation)
4. [8.4 Paging](#84-paging)
5. [Code](#-code)
6. [Practice Problems](#-practice-problems-answers-ke-saath)
7. [Interview Corner](#-interview-corner-part-a)
8. [MCQ Practice](#-mcq-practice-part-a)
9. [Quick Revision Cheat-sheet](#-quick-revision-cheat-sheet-part-a)

---

# 8.1 Logical vs Physical Address, Address Binding, MMU

## 1️⃣ Ye kya hai?

**Memory management** = OS ka wo hissa jo **main memory (RAM)** ko **track, allocate aur protect** karta hai. CPU sirf **registers aur main memory** ko seedha access kar sakta hai. Isliye program ko chalne ke liye **RAM mein hona** padta hai.

Kai processes ek saath memory mein hote hain, to OS ko ye 4 kaam karne padte hain:
1. **Kaun sa hissa kiske paas** hai (track).
2. **Kis process ko kab, kitni memory** (allocate/deallocate).
3. **Ek process doosre ki memory na chhoo sake** (protection).
4. **Memory waste na ho** (fragmentation).

## 2️⃣ Analogy: Hotel ke rooms 🏨

Aapke **booking ka room number "Room 5"** (logical) hota hai, par **asli kamra kaun sa floor/kaun si jagah** hai wo reception (**MMU**) tay karta hai (physical). Aapko **sirf apna Room 5** pata hota hai, doosre guest ke rooms nahi dikhte.

## 3️⃣ Logical vs Physical Address (⭐⭐)

| | **Logical (Virtual) Address** | **Physical Address** |
|---|---|---|
| Kaun banata hai | **CPU** (program ke instructions) | **MMU** (translation ke baad) |
| Kaun dekhta hai | **User program** | **Memory unit** (RAM ka address bus) |
| Jagah | Logical (virtual) address space | **Physical address space** |
| Process ko pata? | ✅ Haan | ❌ Kabhi nahi |
| Example | `0 se limit tak` | `base + logical` |

**Logical address space** = process ke saare logical addresses ka set. **Physical address space** = unhi se bane physical addresses ka set. **Compile-time aur load-time binding** mein dono **same** hote hain. **Execution-time binding** mein **alag**.

## 4️⃣ Address Binding (program ka address kab "pakka" hota hai?)

Program ke instructions mein variables/functions ke **symbolic addresses** hote hain. Unhe **actual memory address** se jodna = **address binding**. Ye **3 stages** mein ho sakta hai:

| Binding time | Kab | Condition | Nuksaan |
|---|---|---|---|
| **Compile time** | Compile par | Pehle se pata ho ki process **memory mein kahan** rahega. **Absolute code** | Location badli to **dobara compile** karna |
| **Load time** | Load par | **Relocatable code** banta hai, loader address tay karta hai | Process memory mein **hil nahi sakta** (hilne par dobara load) |
| **Execution (run) time** | **Chalte waqt** | Process **beech mein ek jagah se doosri jagah** ja sakta hai. **Hardware support (MMU) chahiye** | Hardware aur complexity. **Aaj ke saare general-purpose OS yehi use karte hain** |

## 5️⃣ MMU (Memory Management Unit)

**MMU** = hardware jo **run-time par logical address ko physical address mein badalta hai.**

**Sabse simple scheme: relocation register (base register).** Process jo bhi logical address banata hai, MMU usme **relocation register ki value jod deta hai.**

```
   CPU                     MMU                         MEMORY
   logical address  ──►  [ + relocation register ] ──► physical address ──► RAM
        346                    +14000                      14346
```
User program ko kabhi pata nahi chalta ki physical address kya hai. Wo sirf **0 se max** tak ke addresses dekhta hai.

## 6️⃣ Base aur Limit registers: Protection (⭐⭐)

Har process ko ek **contiguous range** milti hai:
- **Base (relocation) register:** physical memory mein process kahan se shuru.
- **Limit register:** process ka **size** (kitne addresses valid hain).

```
   logical address ──► [ < limit ? ] ──yes──► [ + base ] ──► physical address
                            │
                            no
                            ▼
                    TRAP (addressing error) ──► OS process ko terminate/kill karta hai
```

**Rule:** agar **logical address < limit** ho to **physical = base + logical**, warna **trap**.

**Ye registers sirf OS (kernel mode) badal sakta hai** (privileged instructions, Section 1.3). Isi se ek process doosre ki ya OS ki memory ko nahi chhoo sakta. Context switch par **dispatcher** naye process ke base/limit load karta hai.

### ✏️ Solved Example 1: Base-limit

**Q.** Base = **300040**, Limit = **120900**. Logical addresses 0, 1000, 120899, 120900, 130000 ka kya hoga?

- Valid physical range: **300040 se 300040 + 120900 − 1 = 420939**
- 0 → 300040 + 0 = **300040** ✅
- 1000 → **301040** ✅
- 120899 → **420939** ✅ (aakhri valid address)
- **120900** → 120900 < 120900? ❌ ⇒ **TRAP**
- **130000** → ❌ ⇒ **TRAP**

*(Python se verify kiya.)*

## 7️⃣ Dynamic Loading aur Linking (brief)

| | Matlab | Fayda |
|---|---|---|
| **Dynamic loading** | Routine **tab load** hota hai jab pehli baar call ho | Memory bachti hai (unused code load nahi hota). OS support zaroori nahi |
| **Static linking** | Libraries **executable ke andar copy** | Simple, par har program mein library ki copy (size bada) |
| **Dynamic linking** | Linking **run-time par** hoti hai. **Shared libraries** (`.so`, `.dll`) | **Ek copy kai processes share** karte hain, memory bachti hai, library update aasan. OS support chahiye |

## ❌ Common mistakes & confusions (8.1)

- **"Physical address CPU banata hai"** ❌. CPU **logical** banata hai, **MMU** physical.
- **"Execution-time binding mein bhi logical = physical"** ❌. Wahan alag hote hain.
- **Limit register ka matlab "ending physical address"** ❌. Limit = **size** (range ki lambai).
- **Base-limit check logical address par hota hai**, physical par nahi.

---

# 8.2 Swapping

## 1️⃣ Ye kya hai?

**Swapping** = process ko **main memory se backing store (disk/SSD) par bhejna (swap out / roll out)** aur baad mein **wapas laana (swap in / roll in)**. Isse **sabhi processes ka total size physical memory se zyada** ho sakta hai.

```
                swap out  ───────────────►
   MAIN MEMORY                                BACKING STORE (disk)
   [ P1 ] [ P2 ] [ OS ]                       [ P3 (swapped) ]
                ◄───────────────  swap in
```

## 2️⃣ Analogy: Mez par jagah kam 📚

Study table par jitni kitabein aati hain wahi khuli rakhte ho. Zyada kitab chahiye to **kuch almari mein rakh dete ho (swap out)**, jab zaroorat ho to wapas nikaal lete ho (**swap in**).

## 3️⃣ Kaise kaam karta hai? Kab hota hai?

- **Medium-term scheduler** (Section 2.6) decide karta hai kaun swap out ho (jaise low priority ya lambe samay se waiting process).
- **Swap in** karte waqt process ko **kahin bhi** rakh sakte hain **agar execution-time binding** ho. Compile/load-time binding ho to **wahi purani jagah** chahiye.
- **Cost:** **swap time zyadatar transfer time** hota hai, jo **process ke size** ke barabar badhta hai.
- **Dhyan:** jis process ka **I/O pending** hai use swap nahi karte (ya I/O data OS ke buffer mein karte hain), warna I/O galat memory mein ho jaayega.
- **Aaj ka haal:** poore **process** ko swap karna (standard swapping) **rarely**. Modern systems **paging ke saath page-level swapping** karte hain (Section 9). Mobile OS aksar traditional swap use nahi karte (limited flash space), memory kam padne par apps ko **kill ya compress** karte hain.

### ✏️ Solved Example 2: Swap time (⭐)

**Q.** User process **100 MB** ka hai. Backing store ek disk hai jiski **transfer rate 50 MB/s** aur **latency 8 ms** hai. Swap time?

- Transfer time = 100 MB / 50 MB/s = **2 sec = 2000 ms**
- Ek taraf (swap out ya in) = 2000 + 8 = **2008 ms**
- **Swap out + swap in = 2 × 2008 = 4016 ms ≈ 4 sec** ✅

**Seekh:** Agar **CPU scheduling quantum** sirf kuch ms hai, to itna lamba swap time **bekaar** hai. Isliye **sirf utni memory swap karo jitni sach mein use ho rahi hai.**

---

# 8.3 Contiguous Memory Allocation

## 1️⃣ Ye kya hai?

**Contiguous allocation** = har process ko **memory ka ek hi continuous (jud hua) block** milta hai. Memory typically do hisson mein: **OS** (low memory, jahan interrupt vector bhi rehta hai) aur **user processes** (baaki).

## 2️⃣ Do tareeke

### 🔹 A) Fixed (Static) Partitioning

- Memory **boot par hi fixed-size partitions** mein baant di jaati hai (barabar ya alag-alag size ke).
- **Har partition mein ek process.** Process ke liye partition chhota ho to wo **ghus nahi sakta**.
- **Degree of multiprogramming = partitions ki sankhya** (limited).
- **Problem: Internal fragmentation** (process chhota, partition bada, andar ka bacha hissa waste).

### 🔹 B) Variable (Dynamic) Partitioning

- Process aane par **exact size ka partition** banta hai (jitna chahiye utna).
- Process khatam hone par partition **free (hole)** ban jaata hai.
- **Memory mein kai hole alag-alag size ke** bikhre rehte hain.
- **Problem: External fragmentation.**

```
 Fixed partitions                         Variable partitions (kuch der baad)
 +------+                                 +----------+
 | OS   |                                 |   OS     |
 +------+                                 +----------+
 | P1   | (100K, P1 ne 60K liya,          |   P1     |
 | 40K  |  40K waste = internal)          +----------+
 +------+                                 |  HOLE    |  <- external fragmentation:
 | P2   |                                 +----------+     bikhre chhote holes
 +------+                                 |   P3     |
 | free |                                 +----------+
 +------+                                 |  HOLE    |
                                          +----------+
```

## 3️⃣ Placement (Dynamic Storage Allocation) Algorithms (⭐⭐⭐)

Naye process (size n) ke liye **free holes ki list** mein se kaun sa hole chunein?

| Algorithm | Kaise chunta hai | Fayde | Nuksaan |
|---|---|---|---|
| **First Fit** | **Pehla hole jo itna bada ho** (n ya zyada) | **Fast** (jaldi mil jaata hai) | Shuru ke holes chhote tukdon mein bikhar jaate hain |
| **Best Fit** | **Sabse chhota hole jo fit ho** | Bade holes bache rehte hain | **Poori list search** (slow, jab tak sorted na ho). Bacha hua tukda **bahut chhota** (kaam ka nahi) ⇒ **zyada tiny holes** |
| **Worst Fit** | **Sabse bada hole** | Bacha hua tukda **bada** (use ho sakta hai) | Bade holes khatam ho jaate hain, **poori list search**. Practically sabse kharab |
| **Next Fit** | First fit, par **pichli jagah se aage** search | First fit se thoda fast | Memory ke end mein bade holes tod deta hai |

> 📌 **Galvin ke experiments:** **First fit aur best fit**, **worst fit se behtar** (time aur utilization dono mein). **First fit aksar fast** hai.

### ✏️ Solved Example 3: First / Best / Worst Fit (classic ⭐⭐⭐)

**Q.** Memory mein free holes (address order mein): **100K, 500K, 200K, 300K, 600K.** Processes **P1 = 212K, P2 = 417K, P3 = 112K, P4 = 426K** (isi order mein aate hain). Teeno algorithms mein kaun sa process kahan jaayega? Kaun sa **wait** karega?

#### 🔹 First Fit

| Process | Size | Kaun sa hole (pehla jo fit ho) | Hole bacha |
|---|---|---|---|
| P1 | 212K | **500K** (100K chhota, 500K fit) | 500 − 212 = **288K** |
| P2 | 417K | 100 ❌, 288 ❌, 200 ❌, 300 ❌, **600K** ✅ | 600 − 417 = **183K** |
| P3 | 112K | 100 ❌, **288K** ✅ (500 wala bacha hissa) | 288 − 112 = **176K** |
| P4 | 426K | 100, 176, 200, 300, 183: **sab < 426** ❌ | **WAIT** ⏳ |

Holes ab: **100, 176, 200, 300, 183** (total free = 959K, par **koi bhi 426K ka nahi** ⇒ **external fragmentation**).

#### 🔹 Best Fit

| Process | Size | Sabse chhota hole jo fit ho | Hole bacha |
|---|---|---|---|
| P1 | 212K | candidates: 500, 300, 600 ⇒ **300K** | 300 − 212 = **88K** |
| P2 | 417K | candidates: 500, 600 ⇒ **500K** | 500 − 417 = **83K** |
| P3 | 112K | candidates: 200, 600 ... ⇒ **200K** | 200 − 112 = **88K** |
| P4 | 426K | candidates: **600K** | 600 − 426 = **174K** |

**Saare 4 processes fit ho gaye ✅.** Holes: 100, 83, 88, 88, 174 (total free = 533K).

#### 🔹 Worst Fit

| Process | Size | Sabse bada hole | Hole bacha |
|---|---|---|---|
| P1 | 212K | **600K** | 600 − 212 = **388K** |
| P2 | 417K | **500K** (ab sabse bada 500) | 500 − 417 = **83K** |
| P3 | 112K | **388K** | 388 − 112 = **276K** |
| P4 | 426K | holes: 100, 83, 200, 300, 276: **sab < 426** ❌ | **WAIT** ⏳ |

**Result:** **Best fit ne sab ko jagah di** (P4 tak). **First aur Worst fit mein P4 wait karta hai.** *(Teeno ko simulator se verify kiya.)*

> ⚠️ Ye **hamesha** nahi hota ki best fit jeete. Kisi aur data par first fit bhi jeet sakta hai. Exam mein **step-by-step table** dikhao.

### ✏️ Solved Example 4: Fixed partitions (no splitting) mein internal fragmentation

Wahi partitions **100K, 500K, 200K, 300K, 600K** (fixed, har ek mein ek hi process), wahi processes.

| Algorithm | Allocation | Total internal fragmentation |
|---|---|---|
| **First fit** | P1 → 500K (288K waste), P2 → 600K (183K), P3 → 200K (88K), **P4 wait** | 288 + 183 + 88 = **559K** |
| **Best fit** | P1 → 300K (88K), P2 → 500K (83K), P3 → 200K (88K), P4 → 600K (174K) | 88 + 83 + 88 + 174 = **433K** |
| **Worst fit** | P1 → 600K (388K), P2 → 500K (83K), P3 → 300K (188K), **P4 wait** | 388 + 83 + 188 = **659K** |

**Dhyan:** fixed partition mein partition **toot ta nahi** (bacha hissa waste = internal fragmentation). Variable partitioning mein bacha hissa **naya hole** ban jaata hai.

## 4️⃣ Fragmentation (⭐⭐⭐)

| | **Internal Fragmentation** | **External Fragmentation** |
|---|---|---|
| Kya hai | Process ko **allocated block ke andar** ka unused hissa | **Total free memory kaafi hai par bikhri hui** (kai chhote holes), koi ek bada block nahi |
| Kahan hota hai | **Fixed partitioning**, **paging** (aakhri page) | **Variable partitioning**, **segmentation**, contiguous allocation |
| Hissa kiske paas | **Allocated** block ke andar (use nahi ho sakta) | **Free** hai, par **bikhra hua** |
| Kaise kam karein | **Chhote block/page size**, best fit | **Compaction**, **paging/segmentation** (non-contiguous) |
| Example | 500K partition mein 212K process ⇒ **288K waste** | 4 holes (30K+40K+60K) hain par **90K process** nahi aa sakta |

**50-percent rule (Knuth):** first fit ke saath **agar N blocks allocated hain, to lagbhag 0.5 N aur blocks fragmentation mein kho jaate hain.** Matlab **1/3 memory unusable** ho sakti hai.

### Compaction

**Compaction** = saare **free holes ko ek bade block mein** jodne ke liye **processes ko memory mein ek taraf khisakna.**

- Sirf tab possible jab **relocation dynamic (execution-time binding)** ho, kyunki processes ka **physical address badalta hai**.
- **Costly** (bahut data copy hota hai, system us dauran busy).
- Alternative: **non-contiguous** allocation (paging/segmentation).

### ✏️ Solved Example 5: Compaction ka numerical

**Q.** Memory **400K**. Layout: **OS 0–50K, P1 50–120K (70K), hole 120–150K (30K), P2 150–230K (80K), hole 230–270K (40K), P3 270–340K (70K), hole 340–400K (60K).** Naya process **P4 = 100K** aana chahta hai.

- Total free = 30 + 40 + 60 = **130K ≥ 100K**, par **sabse bada hole sirf 60K** ⇒ **P4 nahi aa sakta** (external fragmentation).
- **Compaction:** P2 aur P3 ko neeche khiskao:
  - OS 0–50, P1 50–120, **P2 120–200** (80K), **P3 200–270** (70K), **hole 270–400 = 130K**.
  - **Data move hua:** P2 (80K) + P3 (70K) = **150K** copy hua.
- Ab **P4 (100K)** 270–370 mein aa gaya, **30K hole bacha** ✅.
- Check: 50 + 70 + 80 + 70 = 270 ✅, 400 − 270 = 130 ✅.
- 💡 **Smart tareeka:** P4 ko sirf **100K ka continuous hole** chahiye. Agar **sirf P3 (70K) ko 230K par khiska do**, to **300–400K = 100K** ka hole ban jaata hai aur P4 fit ho jaata hai. **Sirf 70K data move** (full compaction ke 150K ke bajaye). Exam mein poori compaction dikhana safe hai, par **optimal** poochhe to ye selective tareeka batao.

## ❌ Common mistakes & confusions (8.3)

- **"Fixed partitioning mein external fragmentation"** ❌. Wahan **internal**. (Free partition alag process ko chahiye hi to milta hai.)
- **"Best fit hamesha best"** ❌. Bahut tiny holes banata hai, aur slow (poori list search).
- **"Compaction kabhi bhi ho sakta hai"** ❌. Sirf **execution-time binding** (dynamic relocation) mein.
- **Internal vs External ulta likhna.** Yaad: **Internal = andar (allocated ke andar), External = bahar (free hai par bikhra)**.
- First fit mein bacha hua hissa **naya hole** ban jaata hai (variable partitioning), fixed mein nahi.

---

# 8.4 Paging

## 1️⃣ Ye kya hai?

**Paging** = **non-contiguous memory allocation** scheme. Process ko memory mein **ek jagah continuous milna zaroori nahi.**

- **Physical memory** ko **fixed-size blocks = Frames** mein baanto.
- **Logical memory** ko **same size ke blocks = Pages** mein baanto.
- **Page size = Frame size** (hamesha **power of 2**, jaise 4 KB).
- Process ke har **page** ko memory ke **kisi bhi free frame** mein rakh do.
- **Page Table:** har process ka table jo batata hai **kaunsa page kaun se frame mein hai.**

**Fayda:** **External fragmentation bilkul nahi** (har free frame use ho sakta hai). Sirf **internal fragmentation** (process ka aakhri page poora na bhare).

## 2️⃣ Analogy: Kitab ke pages alag-alag drawers mein 📖

Ek lambi kitaab (process) ke **pages** alag-alag drawers (frames) mein rakhe hain. **Index register (page table)** batata hai "page 3 drawer 7 mein hai." Padhne wale ko lagta hai kitaab **continuous** hai, par asal mein pages **bikhre** hain.

## 3️⃣ Address translation (⭐⭐⭐)

**CPU ka logical address do hisson mein:**

```
   Logical address (m bits):    | Page number (p) | Page offset (d) |
                                 <--- m − n bits -> <----- n bits ---->

   Page size = 2^n bytes.   Offset = page ke andar ki position (n bits).
```

**Steps:**
1. Logical address se **page number p** aur **offset d** nikaalo.
2. **Page table[p]** dekho ⇒ **frame number f**.
3. **Physical address = f × (page size) + d** (yaani **frame number aur offset ko jod do**).

```
   CPU ──► [ p | d ] ──► PAGE TABLE ──► f ──► [ f | d ] ──► PHYSICAL MEMORY
                      p ──► | .. |
                            |  f |   (page table ka p-th entry)
```

**Offset kabhi nahi badalta.** Sirf **page number ko frame number se replace** hota hai.

### Formulas (⭐⭐⭐ yaad kar lo)

| Cheez | Formula |
|---|---|
| Logical address space (LAS) = 2^m ⇒ **logical address bits** | **m** |
| Page size = 2^n ⇒ **offset bits** | **n** |
| **Page number bits** | **m − n** |
| **Number of pages** | LAS / page size = **2^(m − n)** |
| Physical address space (PAS) = 2^k ⇒ physical address bits | **k** |
| **Frame number bits** | **k − n** |
| **Number of frames** | PAS / frame size = **2^(k − n)** |
| **Page table size** | **number of pages × page-table-entry (PTE) size** |
| **Physical address** | **f × page size + d** |
| Logical address se page/offset | **p = address ÷ page size (quotient)**, **d = address mod page size (remainder)** |

**Page size power of 2 kyun?** Taaki **address ko seedha bits mein toda ja sake** (top bits = page number, neeche ke bits = offset), division/multiplication ki zaroorat nahi, sirf bit shift/mask.

### ✏️ Solved Example 6: Chhota example (Galvin) ⭐

**Q.** **Page size = 4 bytes.** Physical memory **32 bytes (8 frames)**. Process ki logical memory **16 bytes = 4 pages.** Page table: **page 0 → frame 5, page 1 → frame 6, page 2 → frame 1, page 3 → frame 2.** Logical address **0, 3, 4, 13** ke physical addresses?

| Logical | Page p = addr ÷ 4 | Offset d = addr mod 4 | Frame f | Physical = f × 4 + d |
|---|---|---|---|---|
| 0 | 0 | 0 | 5 | 5 × 4 + 0 = **20** |
| 3 | 0 | 3 | 5 | 5 × 4 + 3 = **23** |
| 4 | 1 | 0 | 6 | 6 × 4 + 0 = **24** |
| 13 | 3 | 1 | 2 | 2 × 4 + 1 = **9** |

✅ (Code se verify.) Dhyan do: **page 0 ke saare addresses (0 se 3) frame 5 (physical 20 se 23) mein gaye**. Par **logical address 13 (page 3) ka physical address sirf 9** hai, kyunki page 3 **frame 2** mein hai. Yaani **logical order aur physical order ka koi rishta nahi** (pages bikhre hue hain), yahi non-contiguous allocation hai.

### ✏️ Solved Example 7: 1 KB pages

**Q.** Page size **1 KB (1024 B)**. Logical address **3500**. Page table mein **page 3 → frame 7**. Physical address?
- p = 3500 ÷ 1024 = **3** (3 × 1024 = 3072), d = 3500 − 3072 = **428**
- Physical = 7 × 1024 + 428 = 7168 + 428 = **7596** ✅

### ✏️ Solved Example 8: Bits aur page table size

**(a)** **32-bit logical address**, page size **4 KB (2^12)**.
- Offset bits n = **12**, page number bits = 32 − 12 = **20**
- Pages = 2^20 = **1,048,576 (1 M)**
- Agar PTE = **4 bytes**: page table = 1 M × 4 B = **4 MB per process** ✅

**(b)** Physical memory **64 MB (2^26)**, page **4 KB (2^12)**.
- Frames = 2^(26 − 12) = 2^14 = **16,384**. Frame number bits = **14**.

**(c)** **Logical address space 64 KB (2^16)**, page **1 KB (2^10)**, **physical memory 1 MB (2^20)**.
- Pages = 2^(16 − 10) = **64**, page number bits = **6**, offset = **10**
- Frames = 2^(20 − 10) = **1024**, frame number bits = **10**
- Physical address = 10 (frame) + 10 (offset) = **20 bits** ✅

### ✏️ Solved Example 9: Internal fragmentation in paging (Galvin)

**Q.** Page size **2048 B**. Process size **72,766 B**. Kitne pages, kitni internal fragmentation?
- 72766 ÷ 2048 = 35 pages poore (35 × 2048 = 71,680) aur **1086 bytes bache**
- **Total pages = 36**, aakhri page mein sirf 1086 bytes use hue
- **Internal fragmentation = 2048 − 1086 = 962 bytes** ✅
- **Average:** har process ka aakhri page **aadha** waste ⇒ **~ half page per process.**

### ✏️ Solved Example 10: Optimal page size (bonus ⭐)

**Trade-off:** **chhota page** ⇒ internal fragmentation kam, par **page table bada**. **Bada page** ⇒ page table chhota, par **zyada internal fragmentation.**

Average process size **s**, page table entry size **e**, page size **p** ke liye overhead = **s·e / p** (page table) **+ p / 2** (internal frag). Minimum **p = √(2·s·e)**.

**Q.** s = 1 MB (2^20), e = 8 B. Optimal p?
- p = √(2 × 2^20 × 8) = √(2^24) = **4096 = 4 KB** ✅

| Page size p | Page table (s·e/p) | Internal frag (p/2) | Total overhead |
|---|---|---|---|
| 1024 | 8192 | 512 | 8704 |
| 2048 | 4096 | 1024 | 5120 |
| **4096** | 2048 | 2048 | **4096** ← minimum |
| 8192 | 1024 | 4096 | 5120 |
| 16384 | 512 | 8192 | 8704 |

Yahi wajah hai ki **aaj ke OS ka default page size 4 KB** hai.

## 4️⃣ Page table ka implementation

- **Har process ka apna page table**, **main memory mein** rehta hai.
- **PTBR (Page-Table Base Register):** page table ka starting address. **PTLR (Page-Table Length Register):** page table kitna bada hai.
- **Context switch** par **PTBR badla** jaata hai (naye process ka page table). Isiliye **context switch costly**.
- **Problem:** har memory reference ke liye **2 memory accesses** (ek page table se frame nikaalne, doosra asli data ke liye) ⇒ **slow**. **Solution: TLB** (Part B).

**Page table entry mein kya hota hai?**

| Field | Matlab |
|---|---|
| **Frame number** | Page kis frame mein hai |
| **Valid / Invalid bit** | **Valid:** page process ke logical space mein hai aur memory mein. **Invalid:** page process ka hai hi nahi (ya memory mein nahi). Invalid par access ⇒ **trap** |
| **Protection bits** | Read / Write / Execute permissions |
| Dirty / Reference bits | Virtual memory (Section 9) ke liye |

**Frame table:** OS ka ek global table jo har **physical frame** ke liye batata hai **free hai ya allocated** (aur kis process ko).

**Shared pages:** **Reentrant (read-only) code** (jaise `libc`, text editor) ki **ek hi physical copy** kai processes ke page tables mein map kar dete hain. Memory bachti hai.

## 5️⃣ Paging vs Contiguous allocation

| | **Contiguous (variable partition)** | **Paging** |
|---|---|---|
| Memory ek jagah continuous | ✅ Haan | ❌ Nahi (pages bikhre) |
| External fragmentation | ✅ Hota hai | ❌ **Nahi** |
| Internal fragmentation | Fixed mein | ✅ Aakhri page mein (aadha page avg) |
| Compaction | Chahiye | **Nahi chahiye** |
| Hardware support | Base/limit | **Page table + MMU** |
| Address translation | Ek addition | **Table lookup** (TLB se tez) |
| Sharing | Mushkil | **Aasan** (shared pages) |
| Overhead | Kam | **Page table memory** |

## ❌ Common mistakes & confusions (8.4)

- **"Paging mein koi fragmentation nahi"** ❌. **External nahi**, **internal haan**.
- **Page size ≠ frame size** ❌. **Barabar** hote hain.
- **Translation mein offset badalta hai** ❌. **Offset same**, sirf page number → frame number.
- **Page table CPU ke registers mein** ❌ (chhote tables ke alawa). Aam taur par **main memory mein**, PTBR sirf start batata hai.
- **Page table size = pages ki sankhya** ❌. **Pages × PTE size** (bytes).
- **Logical address ko seedha page size se multiply** ❌. **Divide (quotient/remainder)**, ya bits todo.

---

# 💻 Code

## 1️⃣ Python: Contiguous allocation (First/Best/Worst Fit)

```python
# partition_sim.py -- Contiguous memory allocation: First Fit / Best Fit / Worst Fit (variable partitioning)
# Run: python3 partition_sim.py

def allocate(holes, processes, strategy):
    """holes: list of hole sizes (memory ke free blocks, address order mein)
       processes: list of (name, size)   strategy: 'first' | 'best' | 'worst'
       har allocation par hole TOOT-ta hai: bacha hua hissa naya chhota hole ban jaata hai"""
    holes = list(holes)
    result = {}
    for name, size in processes:
        cand = [i for i, h in enumerate(holes) if h >= size]
        if not cand:
            result[name] = None                        # kisi hole mein nahi aaya: WAIT
            continue
        if strategy == "first": i = cand[0]                                   # pehla jo fit ho
        elif strategy == "best": i = min(cand, key=lambda k: holes[k])        # sabse chhota jo fit ho
        else:                    i = max(cand, key=lambda k: holes[k])        # sabse bada
        result[name] = (i, holes[i])                   # (hole index, us waqt hole ka size)
        holes[i] -= size                               # bacha hua hissa
    return result, holes

holes = [100, 500, 200, 300, 600]
procs = [("P1", 212), ("P2", 417), ("P3", 112), ("P4", 426)]
for s in ("first", "best", "worst"):
    res, left = allocate(holes, procs, s)
    print(f"\n{s.upper()} FIT   holes = {holes}")
    for name, size in procs:
        r = res[name]
        print(f"  {name} ({size}K) ->", f"hole #{r[0]+1} (size {r[1]}K, bacha {r[1]-size}K)" if r else "KISI MEIN NAHI AAYA (wait)")
    print("  baad mein holes:", left, "| total free =", sum(left))
```

**Output (test kiya hua):**

```
FIRST FIT   holes = [100, 500, 200, 300, 600]
  P1 (212K) -> hole #2 (size 500K, bacha 288K)
  P2 (417K) -> hole #5 (size 600K, bacha 183K)
  P3 (112K) -> hole #2 (size 288K, bacha 176K)
  P4 (426K) -> KISI MEIN NAHI AAYA (wait)
  baad mein holes: [100, 176, 200, 300, 183] | total free = 959

BEST FIT   holes = [100, 500, 200, 300, 600]
  P1 (212K) -> hole #4 (size 300K, bacha 88K)
  P2 (417K) -> hole #2 (size 500K, bacha 83K)
  P3 (112K) -> hole #3 (size 200K, bacha 88K)
  P4 (426K) -> hole #5 (size 600K, bacha 174K)
  baad mein holes: [100, 83, 88, 88, 174] | total free = 533

WORST FIT   holes = [100, 500, 200, 300, 600]
  P1 (212K) -> hole #5 (size 600K, bacha 388K)
  P2 (417K) -> hole #2 (size 500K, bacha 83K)
  P3 (112K) -> hole #5 (size 388K, bacha 276K)
  P4 (426K) -> KISI MEIN NAHI AAYA (wait)
  baad mein holes: [100, 83, 200, 300, 276] | total free = 959
```
Ye **Solved Example 3** se bilkul match karta hai ✅.

## 2️⃣ Python: Paging calculator

```python
# paging_calc.py -- Paging ke numericals verify karne ke liye
import math

def translate(laddr, page_size, page_table):
    page, offset = divmod(laddr, page_size)            # page = quotient, offset = remainder
    if page >= len(page_table) or page_table[page] is None:
        return page, offset, None                      # invalid page -> trap
    return page, offset, page_table[page] * page_size + offset   # f * page_size + d

print("== Galvin chhota example: page size 4, page table [5,6,1,2] ==")
for la in (0, 3, 4, 13):
    print(f"  logical {la:>2} -> page/offset {divmod(la,4)} -> physical {translate(la, 4, [5,6,1,2])[2]}")

p, o, pa = translate(3500, 1024, [None, None, None, 7])
print("\npage", p, "offset", o, "physical", pa)

m, n = 32, 12                                           # 32-bit logical, 4 KB page
print("\npage number bits =", m - n, "| pages =", 2 ** (m - n), "| page table (4 B/entry) =", 2 ** (m - n) * 4 / 2**20, "MB")

size, ps = 72766, 2048
print("\ninternal frag =", math.ceil(size / ps) * ps - size, "bytes")

s_, e_ = 2**20, 8
print("optimal page size =", math.sqrt(2 * s_ * e_))
```

**Output (test kiya hua):**
```
== Galvin chhota example: page size 4, page table [5,6,1,2] ==
  logical  0 -> page/offset (0, 0) -> physical 20
  logical  3 -> page/offset (0, 3) -> physical 23
  logical  4 -> page/offset (1, 0) -> physical 24
  logical 13 -> page/offset (3, 1) -> physical 9

page 3 offset 428 physical 7596

page number bits = 20 | pages = 1048576 | page table (4 B/entry) = 4.0 MB

internal frag = 962 bytes
optimal page size = 4096.0
```

## 3️⃣ C: Apne process ke asli address ko page number + offset mein todna

```c
/* pagesplit.c -- apne process ke asli (virtual) addresses ko page number aur offset mein todna
   Compile: gcc pagesplit.c -o pagesplit                                                      */
#include <stdio.h>
#include <stdlib.h>
#include <stdint.h>
#include <unistd.h>

int global_var = 1;

int main(void) {
    long page_size = sysconf(_SC_PAGESIZE);                 /* OS ka page size (aksar 4096) */
    int shift = __builtin_ctzl(page_size);                  /* page_size = 2^shift  (offset ke bits) */
    int local_a = 1, local_b = 2;
    int *heap = malloc(sizeof(int));

    printf("Page size = %ld bytes = 2^%d  =>  offset %d bits\n\n", page_size, shift, shift);
    printf("%-10s %-18s %-16s %-8s\n", "Variable", "Address (hex)", "Page number", "Offset");
    struct { const char *name; void *addr; } v[] = {
        {"main()", (void *)main}, {"global_var", &global_var},
        {"heap", heap}, {"local_a", &local_a}, {"local_b", &local_b}
    };
    for (int i = 0; i < 5; i++) {
        uintptr_t a = (uintptr_t)v[i].addr;
        printf("%-10s 0x%-16lx 0x%-14lx %-8lu\n", v[i].name, (unsigned long)a,
               (unsigned long)(a >> shift), (unsigned long)(a & (page_size - 1)));   /* page = addr / size, offset = addr % size */
    }
    printf("\nlocal_a aur local_b ek hi page mein? %s\n",
           ((uintptr_t)&local_a >> shift) == ((uintptr_t)&local_b >> shift) ? "haan (same page number)" : "nahi");
    free(heap);
    return 0;
}
```

**Output (x86-64 Linux par test kiya hua; addresses har run mein alag, kyunki ASLR):**
```
Page size = 4096 bytes = 2^12  =>  offset 12 bits

Variable   Address (hex)      Page number      Offset
main()     0x55bb7286f1c9     0x55bb7286f      457
global_var 0x55bb72872010     0x55bb72872      16
heap       0x55bba53972a0     0x55bba5397      672
local_a    0x7ffcef1dd7d8     0x7ffcef1dd      2008
local_b    0x7ffcef1dd7dc     0x7ffcef1dd      2012

local_a aur local_b ek hi page mein? haan (same page number)
```

**Observations:**
1. Page size **4096 = 2^12** ⇒ **offset 12 bits** (hex mein **neeche ke 3 digits**).
2. **Page number = address ko 12 bit right shift** (hex mein aakhri 3 digits hata do). Jaise `0x7ffcef1dd7d8` ⇒ page `0x7ffcef1dd`, offset `0x7d8 = 2008` ✅
3. `local_a` aur `local_b` ke addresses sirf 4 bytes door hain, **same page** mein hain (page number same, offset alag).

## 4️⃣ Linux commands (memory)

| Command | Kya dikhata hai |
|---|---|
| `getconf PAGESIZE` | Page size (aksar **4096**, test kiya hua) |
| `free -h` | Total/used/free memory, swap |
| `cat /proc/meminfo` | Detailed memory info (`MemTotal`, `MemFree`, `SwapTotal`...) |
| `vmstat 1` | Memory, swap in/out (`si`/`so`), CPU, har second |
| `cat /proc/<pid>/maps` | Process ke memory regions (code, heap, stack, libraries) |
| `pmap <pid>` | Process ka memory map (size ke saath) |
| `swapon --show` | Swap partitions/files |
| `top` | **VIRT** (virtual size), **RES** (physical RAM mein), **SHR** (shared) |

```bash
$ getconf PAGESIZE
4096
$ free -h
               total        used        free      shared  buff/cache   available
Mem:           3.9Gi       223Mi       3.8Gi        17Mi        85Mi       3.7Gi
```
*(Ye meri test machine ka output hai, aapka alag hoga.)*

---

# 📝 Practice Problems (answers ke saath)

1. **Page size 2 KB.** Logical address **9000**. Page number aur offset? Agar **page 4 → frame 10** ho to physical address?
2. **32-bit logical address**, page size **8 KB**. Page number bits, pages ki sankhya, aur page table size (**4-byte PTE**)?
3. Physical memory **256 MB**, page size **4 KB**. Kitne frames aur frame number bits?
4. Process size **10,000 bytes**, page size **1024 bytes**. Kitne pages, aur internal fragmentation?
5. Holes: **150K, 350K, 100K, 250K** (address order). Processes **P1 = 200K, P2 = 100K, P3 = 300K**. **First, Best, Worst fit** mein kaun kahan jaayega, kaun wait karega?
6. **Base = 40000, Limit = 8000.** Logical **100, 7999, 8000** ka kya hoga?
7. Process **200 MB**, disk **100 MB/s**, latency **10 ms**. Ek taraf aur **swap out + swap in** time?
8. Page size **256 B**. Logical address **0x2F4**. **Page table[2] = frame 5.** Physical address (decimal aur hex)?
9. Memory 400K (wahi layout jo 8.3 Example 5 mein tha): OS 0–50, P1 50–120, hole 30K, P2 150–230, hole 40K, P3 270–340, hole 60K. **Sirf P3 ko neeche khiskao** (P2 ke turant baad, 230K se). Kya **P4 (100K)** ab fit hoga? **Kitna data move** hua, aur full compaction (150K) se kitna kam?

### ✅ Answers

1. 9000 ÷ 2048 = **4**, offset = 9000 − 4 × 2048 = 9000 − 8192 = **808**. Physical = 10 × 2048 + 808 = 20480 + 808 = **21288**.
2. Offset bits = 13 (8 KB = 2^13), **page number bits = 32 − 13 = 19**, pages = 2^19 = **524,288**, page table = 524,288 × 4 B = **2 MB**.
3. 256 MB = 2^28, page 2^12 ⇒ frames = 2^16 = **65,536**, **frame number bits = 16**.
4. 10000 ÷ 1024 ⇒ 9 pages poore (9216) + 784 bytes ⇒ **10 pages**. Internal fragmentation = 10 × 1024 − 10000 = **240 bytes**.
5. **First fit:** P1 (200K) → 350K hole (bacha 150K). P2 (100K) → pehla hole **150K** (bacha 50K). P3 (300K): holes 50, 150, 100, 250, **koi nahi** ⇒ **P3 wait**.
   **Best fit:** P1 → **250K** (smallest ≥ 200, bacha 50K). P2 → **100K** (exact fit, bacha 0). P3 → **350K** (bacha 50K). **Sab fit.**
   **Worst fit:** P1 → **350K** (bacha 150K). P2 → **250K** (ab sabse bada, bacha 150K). P3 (300K): holes 150, 150, 100, 150 ⇒ **P3 wait**.
6. 100 → 40100 ✅. 7999 → **47999** ✅. 8000 → **TRAP** ❌ (8000 < 8000 false).
7. Transfer = 200 / 100 = 2 sec = 2000 ms. Ek taraf = 2000 + 10 = **2010 ms**. **Swap out + in = 4020 ms**.
8. 0x2F4 = 756. Page = 756 ÷ 256 = **2**, offset = 756 − 512 = **244 (0xF4)**. Physical = 5 × 256 + 244 = 1280 + 244 = **1524 = 0x5F4**. *(Hex mein: page 0x2, offset 0xF4, frame 0x5 ⇒ 0x5F4 seedha, kyunki 256 = 2^8, offset 8 bits = 2 hex digits.)*
9. **P3 (70K)** ko 270–340 se **230–300** par khiskao. Ab **300 se 400K tak 100K ka ek continuous hole** ban gaya ⇒ **P4 (100K) ekdum fit** ✅ (bacha 0). **Data move = sirf 70K** (full compaction ke 150K se **80K kam**). Baaki holes: 30K (120–150) alag rehta hai. **Seekh:** hamesha **poori compaction zaroori nahi**, sirf utna khiskao jitna kaam ke liye chahiye (**selective compaction**).

---

# 🎤 Interview Corner (Part A)

🔥 = very frequently asked   ⭐ = sometimes asked

**Q1 🔥 Logical aur physical address mein fark? MMU kya hai?**
> "Logical address CPU generate karta hai aur user program ko wahi dikhta hai. Physical address wo hai jo memory unit actually dekhta hai. MMU ek hardware hai jo run-time par logical address ko physical address mein translate karta hai, simplest form mein relocation register ki value jodkar."

**Q2 🔥 Address binding ke stages batao.**
> "Compile time, load time aur execution time. Compile time mein absolute code banta hai jiski location pehle se pata honi chahiye. Load time mein relocatable code load hone par bind hota hai. Execution time mein process chalte waqt memory mein move ho sakta hai, jiske liye MMU hardware chahiye, aur modern OS yehi use karte hain."

**Q3 🔥 Base aur limit registers kya karte hain?**
> "Base register process ki physical memory mein starting location batata hai aur limit register uska size. Har logical address pehle limit se compare hota hai, chhota ho to base jodkar physical address banta hai, warna trap. Ye registers sirf kernel mode mein badle ja sakte hain, isse ek process doosre ki memory nahi chhoo sakta."

**Q4 🔥 Swapping kya hai? Uski cost?**
> "Swapping mein process ko main memory se backing store par bheja jaata hai aur baad mein wapas laaya jaata hai, jisse total process size physical memory se zyada ho sakta hai. Cost mostly transfer time hai jo process ke size ke proportional hota hai, jaise 100 MB process 50 MB/s disk par ek taraf lagbhag 2 second leta hai."

**Q5 🔥 Fixed aur variable partitioning mein fark?**
> "Fixed partitioning mein memory boot par fixed size ke partitions mein baant di jaati hai, har mein ek process, isliye internal fragmentation hoti hai aur degree of multiprogramming limited hoti hai. Variable partitioning mein process ke size ke exact partitions bante hain, isliye internal fragmentation nahi hoti par external fragmentation hoti hai."

**Q6 🔥 First fit, best fit aur worst fit samjhao.**
> "First fit pehla itna bada hole chunta hai jo fit ho, fast hai. Best fit sabse chhota hole chunta hai jo fit ho, utilization acchi par poori list search aur bahut chhote bekaar holes bante hain. Worst fit sabse bada hole chunta hai, jisse bacha hua hissa bada rehta hai, par practically sabse kharab perform karta hai."

**Q7 🔥 Internal aur external fragmentation mein fark? Compaction kya hai?**
> "Internal fragmentation allocated block ke andar ka unused hissa hai, jaise fixed partition ya paging ka aakhri page. External fragmentation mein total free memory kaafi hoti hai par chhote holes mein bikhri hoti hai. Compaction processes ko khiska kar free holes ko ek bade block mein jodta hai, jo sirf dynamic relocation ke saath possible hai aur costly hai."

**Q8 🔥 Paging kya hai aur address translation kaise hota hai?**
> "Paging mein physical memory fixed-size frames mein aur logical memory same size ke pages mein baanti jaati hai, aur page table page number ko frame number se map karta hai. Logical address ko page number aur offset mein todte hain, page table se frame number lete hain, aur physical address frame number aur wahi offset jodkar banta hai. Isse external fragmentation nahi hoti."

**Q9 🔥 Page size hamesha power of 2 kyun hota hai?**
> "Taaki logical address ko seedha bits mein todna aasan ho, upar ke bits page number aur neeche ke bits offset, bina division ya multiplication ke."

**Q10 ⭐ Paging mein fragmentation aur page size ka trade-off?**
> "Paging mein external fragmentation nahi hoti, par aakhri page mein internal fragmentation hoti hai, average aadha page per process. Chhota page size internal fragmentation kam karta hai par page table bada hota hai. Bada page table chhota karta hai par fragmentation badhati hai. Isliye 4 KB jaisa balanced size use hota hai."

**Q11 ⭐ Page table kahan rehta hai? Isse kya problem aati hai?**
> "Har process ka page table main memory mein rehta hai aur PTBR uska starting address batata hai. Isse har memory access ke liye do accesses lagte hain, ek page table ke liye aur ek asli data ke liye, jise TLB se tez kiya jaata hai."

**Q12 ⭐ Valid-invalid bit aur shared pages kya hain?**
> "Valid-invalid bit batata hai ki page process ke logical address space mein hai ya nahi, invalid access par trap hota hai. Shared pages mein reentrant code ki ek hi physical copy kai processes ke page tables mein map hoti hai, jaise libc."

### 🪤 Cross-question traps

**Trap 1:** *"Paging mein koi fragmentation nahi hoti na?"*
→ **External nahi hoti, internal hoti hai** (process ka aakhri page poora na bhare to). Average aadha page per process.

**Trap 2:** *"Best fit hamesha sabse achha hai?"*
→ **Nahi.** Poori list search chahiye (slow) aur bahut chhote, bekaar holes banata hai. Hamare example mein best fit ne sab ko jagah di, par har data par aisa nahi hota.

**Trap 3:** *"Compaction jab chahe kar sakte hain?"*
→ **Nahi.** Sirf **execution-time binding** mein, kyunki processes ke physical addresses badalte hain. Compile/load-time binding mein possible nahi.

**Trap 4:** *"Translation ke dauran offset bhi badal jaata hai?"*
→ **Nahi.** Offset **same** rehta hai, sirf page number frame number se replace hota hai.

**Trap 5:** *"Limit register mein process ka ending physical address hota hai?"*
→ **Nahi.** Limit **size** hai (range ki lambai), ending address nahi. Check **logical address < limit** se hota hai.

---

# 📝 MCQ Practice (Part A)

**Q1.** CPU jo address generate karta hai wo kya kehlata hai?
(A) Physical address  (B) Logical address  (C) Frame address  (D) Absolute address
**Ans: (B)**

**Q2.** Logical address ko physical address mein runtime par kaun badalta hai?
(A) Compiler  (B) Loader  (C) MMU  (D) Linker
**Ans: (C)**

**Q3.** Execution-time address binding ke liye kya zaroori hai?
(A) Sirf compiler  (B) Hardware support (MMU)  (C) Static linking  (D) Fixed partitioning
**Ans: (B)**

**Q4.** Base = 300040, Limit = 120900. Logical address 130000 par kya hoga?
(A) Physical 430040  (B) Trap  (C) Physical 130000  (D) Swap out
**Ans: (B)**: 130000 ≥ limit ⇒ addressing error.

**Q5.** Fixed partitioning mein kaun si fragmentation hoti hai?
(A) External  (B) Internal  (C) Dono nahi  (D) Sirf compaction ke baad
**Ans: (B)**

**Q6.** Compaction kis problem ko solve karta hai?
(A) Internal fragmentation  (B) External fragmentation  (C) Thrashing  (D) Deadlock
**Ans: (B)**

**Q7.** Best fit algorithm kaun sa hole chunta hai?
(A) Pehla jo fit ho  (B) Sabse chhota jo fit ho  (C) Sabse bada  (D) Random
**Ans: (B)**

**Q8.** Holes: 100K, 500K, 200K, 300K, 600K. Processes 212K, 417K, 112K, 426K. First fit mein kaun sa process wait karega?
(A) 212K  (B) 417K  (C) 112K  (D) 426K
**Ans: (D)**: Pehle 3 fit ho jaate hain, baad mein koi hole 426K ka nahi.

**Q9.** Paging kis fragmentation ko khatam karta hai?
(A) Internal  (B) External  (C) Dono  (D) Koi nahi
**Ans: (B)**

**Q10.** Page size 4 KB hai. Offset ke kitne bits?
(A) 10  (B) 12  (C) 14  (D) 16
**Ans: (B)**: 4 KB = 2^12.

**Q11.** 32-bit logical address aur 4 KB page. Pages ki sankhya?
(A) 2^10  (B) 2^12  (C) 2^20  (D) 2^32
**Ans: (C)**: 2^(32 − 12).

**Q12.** Page size 1 KB, logical address 3500. Page number aur offset?
(A) 3 aur 428  (B) 4 aur 428  (C) 3 aur 500  (D) 2 aur 1452
**Ans: (A)**: 3500 = 3 × 1024 + 428.

**Q13.** Page size 4 bytes. Page table: 0→5, 1→6, 2→1, 3→2. Logical address 13 ka physical?
(A) 9  (B) 13  (C) 21  (D) 29
**Ans: (A)**: page 3, offset 1 ⇒ frame 2 ⇒ 2 × 4 + 1 = 9.

**Q14.** Process 72,766 bytes, page 2048 bytes. Internal fragmentation?
(A) 0  (B) 962  (C) 1086  (D) 2048
**Ans: (B)**: 36 pages × 2048 − 72766 = 962.

---

# ⚡ Quick Revision Cheat-sheet (Part A)

- **Logical (CPU/user dekhta hai)** vs **Physical (memory unit)**. **MMU** run-time par translate karta hai. **Binding:** compile (absolute) → load (relocatable) → **execution (MMU, modern OS)**.
- **Base + Limit:** `logical < limit ? physical = base + logical : TRAP`. Limit = **size**. Registers kernel mode mein hi badlte hain.
- **Swapping:** process memory ↔ backing store. **Cost ≈ transfer time** (100 MB @ 50 MB/s = 2000 ms + 8 ms latency ⇒ swap out + in = **4016 ms**). Execution-time binding chahiye.
- **Fixed partitioning ⇒ internal fragmentation. Variable ⇒ external fragmentation.** **First fit** (fast), **Best fit** (chhota hole, slow, tiny holes), **Worst fit** (bada hole, practically kharab). **50% rule:** ~1/3 memory unusable.
- **Compaction** (external frag ka solution): sirf **dynamic relocation** mein, costly.
- **Paging:** frames = pages (power of 2). `p = addr ÷ size`, `d = addr mod size`, **physical = f × size + d**. **External frag nahi, internal haan (~aadha page)**.
- **Formulas:** pages = 2^(m−n), frames = 2^(k−n), **page table = pages × PTE size**. 32-bit, 4 KB ⇒ **20 + 12 bits**, 1 M pages, **4 MB** table (4 B PTE).
- **Page table:** per process, **main memory** mein, **PTBR/PTLR**; **valid/invalid + protection bits**; shared reentrant pages. Har access par **2 memory accesses** ⇒ **TLB** (Part B).
- **Optimal page size p = √(2·s·e)** (s = 1 MB, e = 8 B ⇒ **4 KB**).
- **Classic numericals:** Galvin paging example (4-byte pages): 0→20, 3→23, 4→24, **13→9**. Holes 100/500/200/300/600 + processes 212/417/112/426: **first: P4 wait, best: sab fit, worst: P4 wait**.

---

## ➡️ Next: Section 8, Part B

**TLB (Translation Lookaside Buffer), hit ratio aur Effective Memory Access Time (EAT) ke solved numericals, multilevel paging, inverted page table, hashed page table, segmentation, segmented paging (aur paging vs segmentation comparison).**

Ready ho to **"next"** bolo. 🚀
