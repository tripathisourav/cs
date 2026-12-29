# 📘 Operating Systems — Section 8: Memory Management (Part B)

> **Part A (ho chuka):** Address binding, MMU, base-limit, swapping, contiguous allocation, fragmentation, compaction, paging basics
>
> **Is part mein (Part B):**
> 8.5 **TLB** aur **Effective Access Time (EAT)** ke numericals
> 8.6 **Multilevel Paging**
> 8.7 **Inverted Page Table**, 8.8 **Hashed Page Table**
> 8.9 **Segmentation**
> 8.10 **Segmented Paging**, aur **Paging vs Segmentation**
> 💻 Code: Python (EAT calculator, LRU TLB simulator, multilevel/segmentation calculator)
>
> **Next section:** Section 9: Virtual Memory (Part A)

---

## 📑 Index

1. [8.5 TLB aur EAT](#85-tlb-translation-lookaside-buffer-aur-effective-access-time)
2. [8.6 Multilevel Paging](#86-multilevel-paging-hierarchical)
3. [8.7 Inverted aur 8.8 Hashed Page Table](#87-inverted-page-table)
4. [8.9 Segmentation](#89-segmentation)
5. [8.10 Segmented Paging aur Paging vs Segmentation](#810-segmented-paging)
6. [Code](#-code)
7. [Practice Problems](#-practice-problems-answers-ke-saath)
8. [Interview Corner](#-interview-corner-part-b)
9. [MCQ Practice](#-mcq-practice-part-b)
10. [Quick Revision Cheat-sheet](#-quick-revision-cheat-sheet-part-b)

---

# 8.5 TLB (Translation Lookaside Buffer) aur Effective Access Time

## 1️⃣ Ye kya hai?

**TLB** = ek **chhota, bahut tez (hardware) cache** jo **recently use hue page table entries** (page number → frame number) yaad rakhta hai. Ye **associative memory** hota hai: **saari entries ek saath (parallel) check** hoti hain, ek-ek karke nahi.

## 2️⃣ Analogy: Phone ki "Recent contacts / Speed dial" 📱

Poori **phonebook (page table)** mein naam dhoondhne mein time lagta hai. Isliye phone **abhi-abhi call kiye numbers** ko ek chhoti list mein rakhta hai. Number us list mein mil gaya to turant, warna phonebook mein dhoondho aur us number ko list mein daal do.

## 3️⃣ Kyun zaroori hai?

Part A mein dekha: paging mein **har memory reference par 2 memory accesses** lagte hain:
1. **Page table** se frame number padhne ke liye (memory mein).
2. **Asli data** padhne ke liye.

Isse har access **2 guna slow**. TLB isse bachata hai, kyunki **locality of reference** ki wajah se program wahi kuch pages **baar-baar** use karta hai (isliye TLB hit ratio aksar 90% se 99%+).

## 4️⃣ Kaise kaam karta hai?

```
        Logical address: [ p | d ]
                │
                ▼
         ┌─────────────┐   HIT    ┌────────────────────────┐
         │ TLB: p mil  │─────────►│ frame f turant (kuch ns)│──┐
         │ gaya?       │          └────────────────────────┘  │
         └─────┬───────┘                                       ▼
               │ MISS                               Physical address [ f | d ] ──► RAM
               ▼
   Page table (memory mein) se f padho   ──► TLB mein (p, f) daalo ──► [ f | d ] ──► RAM
   (extra memory access)                      (naye entry ke liye purani hatao: LRU/random)
```

- **TLB hit:** page number TLB mein mila ⇒ frame turant mila. **Sirf 1 memory access** (data ka).
- **TLB miss:** page table se frame padho (memory access), entry TLB mein daalo, phir data. **2 accesses** (single-level paging mein).
- **TLB full** ho to **replacement** (LRU, round-robin ya random). Kuch entries **wired down** hoti hain (jaise kernel code), jinhe replace nahi karte.
- **Context switch par TLB ka kya?** Alag process ka page table alag. Do options:
  - **TLB flush** (saari entries hata do) ⇒ naye process ke shuru mein **bahut misses**.
  - **ASID (Address-Space Identifier)** har TLB entry ke saath: entry sirf **usi process** ke liye valid, **flush ki zaroorat nahi.**
- **Hit ratio (h)** = kitne percent references TLB mein mile.
- **TLB reach** = **TLB entries × page size** (TLB kitni memory ko "cover" karta hai). Reach badhane ke liye **bada page size (huge pages, jaise 2 MB)** ya zyada entries.

## 5️⃣ 📐 Effective Access Time (EAT) ke formulas (⭐⭐⭐)

**Notation:** **m** = memory access time, **ε** (epsilon) = TLB lookup time, **h** = hit ratio.

```
 Single-level paging:
   TLB HIT  : ε + m                  (TLB lookup + data access)
   TLB MISS : ε + m + m = ε + 2m     (TLB lookup + page table access + data access)

   EAT = h × (ε + m)  +  (1 − h) × (ε + 2m)
       = ε + m + (1 − h) × m                       <-- simplified form

 n-level paging (miss par n page-table accesses):
   TLB MISS : ε + n×m + m = ε + (n + 1)×m
   EAT = h × (ε + m)  +  (1 − h) × (ε + (n + 1)×m)
       = ε + m + (1 − h) × n × m

 Agar question mein "TLB lookup time negligible/ignore" ho:
   EAT = h × m + (1 − h) × 2m          (single-level)
```

> ⚠️ **Convention dhyan se padho.** Kuch books/questions TLB lookup time **ε sirf hit par** ya **ignore** karte hain. Question jo formula follow karne ko kahe wahi use karo. Upar wala (ε **dono** cases mein lagta hai) sabse standard hai (Galvin).

### ✏️ Solved Example 1: Galvin (⭐⭐⭐)

**Q.** Memory access **m = 100 ns**, TLB lookup **ε = 20 ns**. Hit ratio **80%** aur phir **99%**. EAT? Slowdown?

**(a) h = 80%:**
- Hit: 20 + 100 = **120 ns**. Miss: 20 + 100 + 100 = **220 ns**.
- EAT = 0.80 × 120 + 0.20 × 220 = 96 + 44 = **140 ns** ✅
- Bina paging ke access time = 100 ns, to **slowdown = (140 − 100)/100 = 40%**

**(b) h = 99%:**
- EAT = 0.99 × 120 + 0.01 × 220 = 118.8 + 2.2 = **121 ns** ✅
- **Slowdown = 21%**

👉 **Hit ratio 80% se 99% karne par EAT 140 se 121 ns.** TLB ka kamaal.

### ✏️ Solved Example 2: TLB time ignore (GATE-style)

**Q.** m = 100 ns, hit ratio **90%**, TLB lookup time **negligible**. EAT?
- EAT = 0.9 × 100 + 0.1 × (100 + 100) = 90 + 20 = **110 ns** ✅

### ✏️ Solved Example 3: Two-level aur three-level paging

**Q.** m = 100 ns, ε = 10 ns, **h = 90%**. **Two-level** paging ka EAT?
- Hit: 10 + 100 = **110**. Miss: 10 + 2 × 100 (do page table levels) + 100 (data) = **310 ns**.
- EAT = 0.9 × 110 + 0.1 × 310 = 99 + 31 = **130 ns** ✅
- **Three-level:** miss = 10 + 3 × 100 + 100 = **410**, EAT = 0.9 × 110 + 0.1 × 410 = 99 + 41 = **140 ns** ✅
- Formula check: ε + m + (1 − h) × n × m = 10 + 100 + 0.1 × 2 × 100 = 130 ✅

**Bina TLB ke** (h = 0), n-level paging ka access time = **(n + 1) × m**: 2-level ⇒ **300 ns**, 3-level ⇒ **400 ns**.

### ✏️ Solved Example 4: Kitna hit ratio chahiye? (reverse)

Simplified formula (single-level): **EAT = ε + m + (1 − h) × m**.

**(a)** m = 100, ε = 20. **Target EAT = 140 ns.**
- 140 = 20 + 100 + (1 − h) × 100 ⇒ (1 − h) = 0.2 ⇒ **h = 80%** ✅

**(b)** Same, **target EAT = 125 ns.**
- 125 = 120 + (1 − h) × 100 ⇒ (1 − h) = 0.05 ⇒ **h = 95%** ✅

### ✏️ Solved Example 5: TLB Reach

| TLB | Page size | Reach |
|---|---|---|
| 64 entries | 4 KB | 64 × 4 KB = **256 KB** |
| 128 entries | 8 KB | **1 MB** |
| 1024 entries | 4 KB | **4 MB** |
| 1024 entries | **2 MB (huge page)** | **2 GB** |

👉 **Huge pages se TLB reach 512 guna** (4 KB → 2 MB). Isi liye databases/VMs huge pages use karte hain. (Linux par `Hugepagesize: 2048 kB`, neeche test kiya.)

### ✏️ Solved Example 6: LRU TLB simulation (⭐)

**Q.** TLB size **4**, replacement **LRU**. Page reference string (20 references): **1, 2, 1, 3, 1, 2, 4, 1, 2, 5, 1, 2, 1, 3, 1, 2, 4, 1, 2, 5**. Hit ratio? EAT (ε = 10, m = 100)?

| # | Page | Result | TLB ke baad (purana → naya) |
|---|---|---|---|
| 1 | 1 | MISS | [1] |
| 2 | 2 | MISS | [1, 2] |
| 3 | 1 | **HIT** | [2, 1] |
| 4 | 3 | MISS | [2, 1, 3] |
| 5 | 1 | **HIT** | [2, 3, 1] |
| 6 | 2 | **HIT** | [3, 1, 2] |
| 7 | 4 | MISS | [3, 1, 2, 4] |
| 8 | 1 | **HIT** | [3, 2, 4, 1] |
| 9 | 2 | **HIT** | [3, 4, 1, 2] |
| 10 | 5 | MISS (3 hata) | [4, 1, 2, 5] |
| 11 | 1 | **HIT** | [4, 2, 5, 1] |
| 12 | 2 | **HIT** | [4, 5, 1, 2] |
| 13 | 1 | **HIT** | [4, 5, 2, 1] |
| 14 | 3 | MISS (4 hata) | [5, 2, 1, 3] |
| 15 | 1 | **HIT** | [5, 2, 3, 1] |
| 16 | 2 | **HIT** | [5, 3, 1, 2] |
| 17 | 4 | MISS (5 hata) | [3, 1, 2, 4] |
| 18 | 1 | **HIT** | [3, 2, 4, 1] |
| 19 | 2 | **HIT** | [3, 4, 1, 2] |
| 20 | 5 | MISS (3 hata) | [4, 1, 2, 5] |

- **Hits = 12, Misses = 8 ⇒ hit ratio = 12/20 = 0.60 (60%).**
- EAT = 0.6 × (10 + 100) + 0.4 × (10 + 200) = 66 + 84 = **150 ns** ✅
- Pages 1 aur 2 **baar-baar** aaye ⇒ TLB mein bane rahe (**locality**). Dusre size ke liye (simulator se): TLB size 2 ⇒ **4 hits**, size 3 ⇒ **12 hits**, size 5 ⇒ **15 hits** (5 alag pages ⇒ sirf 5 compulsory misses).

## ❌ Common mistakes & confusions (8.5)

- **"TLB page table ka hissa hai jo memory mein hai"** ❌. TLB **alag hardware cache** hai. Page table memory mein hai.
- **Miss par sirf ε + m** ❌. Miss par **ε + (levels × m) + m**.
- **EAT mein ε sirf miss par** ❌ (standard mein dono par).
- **Multilevel paging se access time kam** ❌. **Badhta hai** (zyada levels ⇒ miss par zyada accesses). TLB usse chhupata hai.
- **Context switch par TLB hamesha flush** ❌. **ASID** ho to nahi.
- Hit ratio ko **percent** mein daal ke formula lagana (80 ke jagah **0.8** use karo).

---

# 8.6 Multilevel Paging (Hierarchical)

## 1️⃣ Ye kya hai?

**Problem:** page table **bahut bada** ho sakta hai.
- **32-bit address, 4 KB page:** 2^20 pages ⇒ **4 MB** page table (4-byte entry) **har process ke liye**, aur wo **continuous memory** maangta hai.
- **64-bit address:** single-level table **impossible** (2^52 entries!).

**Solution: page table ko bhi paging mein baanto.** Yaani **page table ka page table**. **Outer page table → inner page table → frame.** **Sirf wahi inner tables memory mein rakho jo zaroori hain.**

## 2️⃣ Analogy: Kitab ka index 📚

Poori kitaab ka bahut lamba index banane ke bajaye: **pehle "chapter ka index" (outer)**, phir us chapter ke andar ka **"section ka index" (inner)**, phir page. Jo chapters aap padhte hi nahi, unka andar ka index banane/rakhne ki zaroorat hi nahi.

## 3️⃣ Kaise kaam karta hai? (Two-level, 32-bit)

Logical address (32 bits) = **p1 (10) | p2 (10) | d (12)**:
- **p1:** **outer page table** ka index
- **p2:** **inner (second-level) page table** ka index
- **d:** page ke andar ka offset

```
   Logical address:  [  p1 (10)  |  p2 (10)  |   d (12)   ]
                         │           │            │
        outer table[p1] ─┘           │            │
              │ (inner table ka frame)             │
              ▼                                    │
        inner table[p2] ─────────────┘             │
              │ (data frame number f)               │
              ▼                                    ▼
        Physical address  =  [   f   |   d   ]  ──► RAM
```

**Steps:** (1) outer[p1] ⇒ inner table kahan hai, (2) inner[p2] ⇒ frame f, (3) physical = f × 4096 + d.
**Memory accesses (TLB ke bina):** two-level ⇒ **3** (outer, inner, data). **n-level ⇒ n + 1.**

**Ye split kaise aaya?** Rule: **har page table ek page mein fit** hona chahiye.
- Page size 4 KB, PTE 4 B ⇒ ek table mein 4096/4 = **1024 entries = 2^10** ⇒ **10 bits per level**.
- Page number bits = 32 − 12 = 20 ⇒ **10 + 10** ⇒ **2 levels**.

### 📐 Levels kaise nikaalein (⭐⭐⭐)

```
   offset bits          n  = log2(page size)
   page number bits     = virtual address bits − n
   entries per table    = page size / PTE size
   bits per level       = log2(entries per table)
   number of levels     = ceil( page number bits / bits per level )
```

### ✏️ Solved Example 7: Page table ka size (single vs two-level)

**Q.** 32-bit, 4 KB page, 4 B PTE. Process **8 MB** memory use karta hai: **4 MB neeche (code/data)** aur **4 MB upar (stack)**. Page table memory?

- **Single-level:** 2^20 entries × 4 B = **4 MB** (poora, chahe process ne kam use kiya).
- **Two-level:** ek **inner table 1024 pages = 4 MB** cover karta hai. Process ko **2 inner tables** (ek neeche wale 4 MB ke liye, ek upar wale ke liye) + **1 outer table** chahiye. Har table = 1024 × 4 B = **4 KB** (ek page).
  Total = (1 + 2) × 4 KB = **12 KB** ✅
- **12 KB vs 4 MB: 340 guna kam!** (Baaki inner tables banti hi nahi.)

### ✏️ Solved Example 8: Address ko split karo

**Q.** 32-bit address **0x00403025**, 10 | 10 | 12 split. Outer index, inner index, offset?
- Outer = address ke **top 10 bits** ⇒ 0x403025 ÷ 2^22 ⇒ **1**
- Inner = **agle 10 bits** ⇒ (0x403025 ≫ 12) & 0x3FF = 0x403 & 0x3FF = **3**
- Offset = **aakhri 12 bits** = 0x025 = **37**

### ✏️ Solved Example 9: Kitne levels chahiye? (⭐ GATE-style)

| Virtual address | Page size | PTE | Offset | Page-no bits | Entries/table | Bits/level | **Levels** |
|---|---|---|---|---|---|---|---|
| **48-bit** | 4 KB | 8 B | 12 | 36 | 512 | 9 | **4** (9+9+9+9) ✅ x86-64 |
| **40-bit** | 16 KB | 4 B | 14 | 26 | 4096 | 12 | **3** (12+12+2) |
| **42-bit** | 8 KB | 4 B | 13 | 29 | 2048 | 11 | **3** (11+11+7) |
| **57-bit** | 4 KB | 8 B | 12 | 45 | 512 | 9 | **5** (9×5) ✅ 5-level paging |

*(Sab simulator se verify.)* Jab bits poore barabar na baante, **top level chhota** ho sakta hai (jaise 11+11+**7**), uski table bhi ek page se chhoti.

> 📝 **Real systems:** **32-bit x86** 2 levels (10|10|12). **x86-64** aam taur par **4 levels (48-bit virtual)**, newer CPUs mein **5 levels (57-bit)**. Meri test machine ke `/proc/cpuinfo` mein **`address sizes: 52 bits physical, 57 bits virtual`** likha tha, yaani CPU 5-level paging **support** karta hai (OS aam taur par 48-bit use karta hai jab tak zaroorat na ho).

| ✅ Fayde | ❌ Nuksaan |
|---|---|
| Page table **memory kam** (sirf zaroori inner tables) | Miss par **zyada memory accesses** (n + 1) |
| Tables **non-contiguous** ho sakti hain | Translation hardware complex |
| Bade (64-bit) address spaces possible | TLB zaroori |

## ❌ Common mistakes & confusions (8.6)

- **"Multilevel paging se translation tez"** ❌. **Slow** (zyada levels), memory **bachti hai**.
- **Har level ke bits barabar** ❌ zaroori nahi. Top level chhota ho sakta hai.
- **Levels = address bits ÷ 10** ❌. Formula: **ceil(page no. bits ÷ bits per level)**, jahan bits per level PTE size aur page size se aata hai.
- Outer table bhi **ek page** mein fit honi chahiye (isiliye hi levels badhte hain).

---

# 8.7 Inverted Page Table

## 1️⃣ Ye kya hai?

Normal page table mein **har process ka table**, jisme **har virtual page ki entry** hoti hai. **Inverted page table** mein **poore system ke liye ek hi table**, jisme **har physical frame ki ek entry**.

- **Entry = ⟨process id (pid), page number⟩** (aur kuch control bits).
- **Index = frame number.**

## 2️⃣ Analogy: Hotel ka "room register" 🏨

Normal: har guest ke paas apna card ("main room 5 mein hoon"). Inverted: reception ke paas **ek register**, **har room ke saamne** likha hai kaun sa guest. Kisi guest ko dhoondhna ho to register mein **search** karna padega.

## 3️⃣ Kaise kaam karta hai?

```
   Logical address: [ pid | p | d ]
        │
        ▼   inverted table mein ⟨pid, p⟩ SEARCH karo
   +---------------------------+
   | frame 0 :  ⟨pid, page⟩    |
   | frame 1 :  ⟨pid, page⟩    |
   |   ...                     |
   | frame i :  ⟨pid, p⟩  <──── mil gaya, to frame number = i
   +---------------------------+
        ▼
   Physical address = [ i | d ]
```

**Table ka size = frames ki sankhya × entry size** (processes ya virtual address space ke size par **depend nahi**).

### ✏️ Solved Example 10: Size comparison

**Q.** RAM **4 GB**, page **4 KB**, **32-bit** virtual address, **100 processes**. Traditional vs inverted table?
- **Traditional:** har process 2^20 × 4 B = **4 MB**, 100 processes ⇒ **400 MB**
- **Inverted:** frames = 4 GB / 4 KB = **2^20 = 1,048,576**. Entry (pid + page + bits) ≈ **8 B** ⇒ 2^20 × 8 B = **8 MB** ✅ (sirf ek table, processes kitne bhi ho)

**Q.** RAM **16 GB**, page 4 KB, entry **12 B**. Inverted table?
- Frames = 2^34 / 2^12 = **2^22 = 4,194,304**
- Size = 4,194,304 × 12 B = **50,331,648 B = 48 MB** ✅

| ✅ Fayde | ❌ Nuksaan |
|---|---|
| **Bahut kam memory** (physical memory ke hisaab se) | **Search slow** (poora table scan) ⇒ **hash table + TLB** se tez karte hain |
| Processes badhne par table nahi badhta | **Shared pages** mushkil (ek frame ki ek hi entry, ek hi ⟨pid, page⟩) |
| 64-bit address spaces ke liye theek | Virtual memory (page out) ke liye alag table chahiye |

**Kaun use karta hai:** PowerPC, UltraSPARC (hashed inverted). Aam x86 Linux/Windows **multilevel** use karte hain.

---

# 8.8 Hashed Page Table

**Bade address spaces (32 bit se zyada)** ke liye. **Virtual page number ko hash function** se **ek hash table ki entry** par map karte hain. Ek entry (bucket) mein **linked list**, kyunki kai pages ek hi hash par aa sakte hain (collision).

```
   Virtual page number p ──► hash(p) ──► bucket
   bucket: [ (p1, frame f1) ] ─► [ (p2, frame f2) ] ─► [ (p3, frame f3) ] ─► NULL
   Chain mein p dhoondho ⇒ mil gaya to frame number.
```
Har chain element: **⟨virtual page number, frame number, next pointer⟩**. **Clustered page tables:** ek entry kai (jaise 16) consecutive pages ko refer karti hai, sparse address spaces ke liye achha.

### Page table structures ka comparison

| | **Single-level** | **Multilevel** | **Hashed** | **Inverted** |
|---|---|---|---|---|
| Table kitne | Har process ka | Har process ka (tree) | Har process ka (ya global) | **Poore system ka 1** |
| Size depend karta hai | Virtual address space | Use hue address space | Use hue pages | **Physical memory** |
| Lookup | 1 access | **n accesses** | Hash + chain | Search (hash se) |
| Sparse/bade address space | Kharab | **Achha** | Achha | Achha |
| Sharing | Aasan | Aasan | Aasan | **Mushkil** |
| Example | Chhote systems | **x86, x86-64** | Bade address spaces | PowerPC |

---

# 8.9 Segmentation

## 1️⃣ Ye kya hai?

**Segmentation** = memory management scheme jo **user ke view** ko support karta hai. Program ko **logical units (segments)** ka collection maante hain: **main program, functions, stack, heap, symbol table, arrays...** Har segment **variable size** ka hota hai.

**Logical address = ⟨segment number s, offset d⟩.**

## 2️⃣ Analogy: Kitab ke chapters 📕

Paging = kitaab ko **barabar size ke sheets** mein kaat do (fixed, program ko pata nahi). Segmentation = kitab ko **chapters** ke hisab se baanto (introduction, chapter 1, chapter 2...). Har chapter ki **alag lambai**, aur ye programmer ke **logical** view ke hisaab se hai.

## 3️⃣ Kyun zaroori hai?

- **User ka natural view:** code, data, stack alag cheezein hain.
- **Protection aasan:** code segment **read-only/execute**, data segment **read-write**.
- **Sharing aasan:** poora library segment share kar do.

## 4️⃣ Kaise kaam karta hai?

**Segment table:** har segment ki entry = **(base, limit)**:
- **base:** segment physical memory mein kahan shuru
- **limit:** segment ki **lambai**

(Table mein saath mein **valid bit aur protection bits** bhi hote hain. **STBR** = segment-table base register, **STLR** = segment-table length register.)

```
   Logical address: <s, d>
        │
        ▼  s < STLR?  (nahi to trap)
   Segment table[s] = (base, limit)
        │
        ▼
   d < limit ?  ──no──► TRAP (addressing error)
        │yes
        ▼
   Physical address = base + d
```

### ✏️ Solved Example 11: Galvin ka segment table (⭐⭐⭐)

| Segment | Limit (lambai) | Base |
|---|---|---|
| 0 | 1000 | 1400 |
| 1 | 400 | 6300 |
| 2 | 400 | 4300 |
| 3 | 1100 | 3200 |
| 4 | 1000 | 4700 |

| Logical address ⟨s, d⟩ | Check d < limit | Physical = base + d |
|---|---|---|
| **⟨2, 53⟩** | 53 < 400 ✅ | 4300 + 53 = **4353** |
| **⟨3, 852⟩** | 852 < 1100 ✅ | 3200 + 852 = **4052** |
| **⟨0, 1222⟩** | 1222 < 1000? ❌ | **TRAP** |
| ⟨1, 400⟩ | 400 < 400? ❌ (limit = size, 0 se 399 valid) | **TRAP** |
| ⟨4, 999⟩ | 999 < 1000 ✅ | 4700 + 999 = **5699** |
| ⟨0, 999⟩ | ✅ | 1400 + 999 = **2399** |

*(Simulator se verify.)*

### ✏️ Solved Example 12: Address ke bits

**Q.** 16-bit logical address, **top 3 bits segment number.** Max segments aur max segment size?
- Segments = 2^3 = **8**
- Offset bits = 16 − 3 = **13** ⇒ max segment size = 2^13 = **8192 B = 8 KB** ✅

### Segmentation ki khasiyat

| ✅ Fayde | ❌ Nuksaan |
|---|---|
| **User/programmer view** match karta hai | **External fragmentation** (variable-size segments, holes) |
| **Internal fragmentation nahi** (exact size) | **Contiguous segment** chahiye, compaction ki zaroorat |
| Protection aur sharing **segment level** par aasan | Segment table + 2 memory accesses (TLB chahiye) |
| Segment ka size **dynamically badh** sakta hai | Allocation (first/best fit) jaisa pura jhanjhat |

## ❌ Common mistakes & confusions (8.9)

- **"Segmentation mein fragmentation nahi"** ❌. **External haan**, internal nahi.
- **Limit ko ending address samajhna** ❌. Limit = **size**, check **d < limit**.
- **Segment size fixed** ❌. **Variable** (isiliye external fragmentation).
- **Segment number programmer se chhupa hota hai** ❌. Segmentation **programmer/compiler ko dikhti hai** (paging nahi dikhti).

---

# 8.10 Segmented Paging

## 1️⃣ Ye kya hai?

**Segmentation + Paging dono.** Pehle program ko **segments** mein baanto (user view), phir **har segment ko pages mein** (fixed-size frames). Isse **segmentation ke fayde** (sharing, protection) bhi milte hain aur **external fragmentation** bhi khatam ho jaati hai.

**Logical address = ⟨segment s, page p, offset d⟩.**

## 2️⃣ Kaise kaam karta hai?

```
   <s, p, d>
      │
      ▼  Segment table[s]  =  (page-table base, length)   (is segment ka ALAG page table)
      ▼  p < length ? (nahi to trap)
      ▼  Page table of segment s [p]  ⇒  frame f
      ▼
   Physical address = f × page size + d
```

**Memory accesses (TLB ke bina):** segment table + page table + data = **3**.

### ✏️ Solved Example 13

**(a)** Page size **256 B**. Segment 1 ka page table **[7, 2, 9, 4]** (4 pages). Address **⟨s = 1, p = 2, d = 100⟩**.
- p = 2 < 4 ✅. Frame = page_table[2] = **9**. Physical = 9 × 256 + 100 = 2304 + 100 = **2404** ✅

**(b)** Page size **512 B**. Segment 2 ka page table **[3, 8, 1, 6, 0, 12, 5, 9]**. Address **⟨s = 2, p = 5, d = 300⟩**.
- Frame = page_table[5] = **12**. Physical = 12 × 512 + 300 = 6144 + 300 = **6444** ✅

**Real example:** **Intel IA-32 (32-bit x86)** logical address ko **segmentation unit** se **linear address**, phir **paging unit** se physical address banata tha. **x86-64** mein segmentation lagbhag **flat/unused** hai (sirf kuch jagah, jaise FS/GS registers thread-local storage ke liye).

## 🔥 Paging vs Segmentation (⭐⭐⭐ most asked)

| | **Paging** | **Segmentation** |
|---|---|---|
| Division | **Fixed-size pages** | **Variable-size segments** |
| Kaun decide karta hai | **OS/hardware** (user ko nahi dikhta) | **Programmer/compiler** (user view) |
| Logical address | ⟨page number, offset⟩ | ⟨segment number, offset⟩ |
| Table | **Page table** (frame number) | **Segment table** (**base, limit**) |
| Fragmentation | **Internal** (aakhri page) | **External** |
| Size | Fixed (power of 2) | Variable |
| Sharing/Protection | Mushkil (page level, user logic nahi dikhta) | **Aasan** (logical unit level) |
| Offset check | Zaroori nahi (offset < page size apne aap) | **d < limit** zaroori |
| Speed | Tez (fixed size, simple) | Slower |
| Compaction | Nahi | Chahiye ho sakti hai |
| Example | Linux, Windows (flat) | Purane systems, IA-32 |

---

# 💻 Code

## 1️⃣ Python: EAT calculator

```python
# eat_calc.py -- TLB aur Effective Access Time (EAT) numericals
def eat(m, tlb, h, levels=1):
    """m = memory access time, tlb = TLB lookup time, h = hit ratio, levels = page table ke levels
       hit : tlb + m
       miss: tlb + levels*m (page table walk) + m (asli data)  = tlb + (levels+1)*m"""
    return h * (tlb + m) + (1 - h) * (tlb + (levels + 1) * m)

def required_hit_ratio(m, tlb, target, levels=1):
    # eat = tlb + m + (1-h)*levels*m   =>   h = 1 - (target - tlb - m)/(levels*m)
    return 1 - (target - tlb - m) / (levels * m)

print("h=80% :", eat(100, 20, 0.80), "ns")
print("h=99% :", eat(100, 20, 0.99), "ns")
print("Two-level: tlb=10, m=100, h=90% ->", eat(100, 10, 0.9, levels=2), "ns")
print("3-level  : tlb=10, m=100, h=90% ->", eat(100, 10, 0.9, levels=3), "ns")
print("Required hit ratio for EAT 140:", required_hit_ratio(100, 20, 140))
print("Required hit ratio for EAT 125:", required_hit_ratio(100, 20, 125))
```

**Output (test kiya hua):**
```
h=80% : 140.0 ns
h=99% : 121.0 ns
Two-level: tlb=10, m=100, h=90% -> 130.0 ns
3-level  : tlb=10, m=100, h=90% -> 140.0 ns
Required hit ratio for EAT 140: 0.8
Required hit ratio for EAT 125: 0.95
```

## 2️⃣ Python: LRU TLB simulator

```python
# tlb_sim.py -- LRU TLB simulation: page reference string par hit/miss aur hit ratio
from collections import OrderedDict

def simulate(refs, size):
    tlb = OrderedDict()                       # key = page number, order = LRU (sabse purana pehle)
    hits = 0; log = []
    for p in refs:
        if p in tlb:
            hits += 1; tlb.move_to_end(p); log.append((p, "HIT ", list(tlb)))
        else:
            if len(tlb) == size: tlb.popitem(last=False)     # sabse purana nikaalo (LRU)
            tlb[p] = True; log.append((p, "MISS", list(tlb)))
    return hits, log

refs = [1, 2, 1, 3, 1, 2, 4, 1, 2, 5, 1, 2, 1, 3, 1, 2, 4, 1, 2, 5]
hits, log = simulate(refs, 4)
for p, r, t in log: print(f"  page {p}: {r}  TLB = {t}")
h = hits / len(refs)
print(f"\nHits = {hits}/{len(refs)}  ->  hit ratio = {h:.2f}")
print("EAT (tlb=10, m=100) =", h * 110 + (1 - h) * 210, "ns")
```

**Output (test kiya hua; pehle 5 aur aakhri lines):**
```
  page 1: MISS  TLB = [1]
  page 2: MISS  TLB = [1, 2]
  page 1: HIT   TLB = [2, 1]
  page 3: MISS  TLB = [2, 1, 3]
  page 1: HIT   TLB = [2, 3, 1]
  ...
Hits = 12/20  ->  hit ratio = 0.60
EAT (tlb=10, m=100) = 150.0 ns
```
(Poora trace Solved Example 6 ki table mein hai.)

## 3️⃣ Python: Multilevel paging, inverted table, segmentation

```python
# multilevel.py -- Multilevel paging, inverted page table aur segmentation ke numericals
import math

def levels_needed(va_bits, page_size, pte_size):
    offset = int(math.log2(page_size))
    per_table = page_size // pte_size                 # ek page table ek page mein fit => itne entries
    bits_per_level = int(math.log2(per_table))
    page_bits = va_bits - offset
    levels = math.ceil(page_bits / bits_per_level)
    return offset, page_bits, per_table, bits_per_level, levels

print("48-bit, 4 KB, 8 B PTE :", levels_needed(48, 4096, 8))
print("40-bit, 16 KB, 4 B PTE:", levels_needed(40, 16384, 4))
print("42-bit, 8 KB, 4 B PTE :", levels_needed(42, 8192, 4))

a = 0x00403025
print("outer =", (a >> 22) & 0x3FF, "| inner =", (a >> 12) & 0x3FF, "| offset =", a & 0xFFF)

frames = 16 * 2**30 // 4096
print("Inverted table (16 GB, 4 KB page, 12 B/entry) =", frames * 12 / 2**20, "MB")

seg = {0: (1400, 1000), 1: (6300, 400), 2: (4300, 400), 3: (3200, 1100), 4: (4700, 1000)}
def seg_translate(s, d):
    base, limit = seg[s]
    return base + d if d < limit else "TRAP"
for s, d in [(2, 53), (3, 852), (0, 1222), (4, 999)]:
    print(f"<{s}, {d}> ->", seg_translate(s, d))
```

**Output (test kiya hua):**
```
48-bit, 4 KB, 8 B PTE : (12, 36, 512, 9, 4)
40-bit, 16 KB, 4 B PTE: (14, 26, 4096, 12, 3)
42-bit, 8 KB, 4 B PTE : (13, 29, 2048, 11, 3)
outer = 1 | inner = 3 | offset = 37
Inverted table (16 GB, 4 KB page, 12 B/entry) = 48.0 MB
<2, 53> -> 4353
<3, 852> -> 4052
<0, 1222> -> TRAP
<4, 999> -> 5699
```
Tuple ka format `(offset bits, page-number bits, entries/table, bits/level, levels)`.

## 4️⃣ Linux commands

```bash
$ grep -m1 "address sizes" /proc/cpuinfo        # CPU ke address bits
address sizes   : 52 bits physical, 57 bits virtual      # meri test machine (aapki alag ho sakti hai)
$ grep -E "PageTables|Hugepagesize" /proc/meminfo
PageTables:         1184 kB                              # kernel ne page tables mein kitni memory lagayi
Hugepagesize:       2048 kB                              # huge page = 2 MB (TLB reach badhane ke liye)
```
- **`perf stat -e dTLB-loads,dTLB-load-misses ./prog`**: TLB misses naapne ke liye (agar `perf` installed ho. Meri test machine mein nahi tha, isliye ye command maine **run nahi kiya**).

---

# 📝 Practice Problems (answers ke saath)

1. **m = 200 ns, ε = 20 ns, h = 90%.** Single-level paging ka EAT?
2. **Two-level paging.** m = 100 ns, ε = 10 ns, **h = 95%.** EAT?
3. m = 100 ns, ε = 20 ns. **EAT ≤ 130 ns** chahiye. Kam se kam hit ratio?
4. **TLB 128 entries, page size 8 KB.** TLB reach?
5. Galvin segment table (8.9) par: **⟨1, 400⟩, ⟨4, 999⟩, ⟨0, 999⟩** ke physical addresses?
6. **42-bit virtual address, page size 8 KB, PTE 4 B.** Kitne levels aur bits ka split?
7. **Inverted page table:** RAM **16 GB**, page **4 KB**, entry **12 B**. Table ka size?
8. **Segmented paging:** page size **512 B**, **⟨s = 2, p = 5, d = 300⟩**, segment 2 ka page table **[3, 8, 1, 6, 0, 12, 5, 9]**. Physical address?
9. **Bina TLB ke 3-level paging**, m = 100 ns. Ek memory reference ka time?
10. **LRU TLB (size 3)**, references: **1, 2, 3, 1, 2, 3, 4, 1, 2, 3.** Kitne hits?

### ✅ Answers

1. Hit: 20 + 200 = 220. Miss: 20 + 400 = 420. EAT = 0.9 × 220 + 0.1 × 420 = 198 + 42 = **240 ns**.
2. Hit: 10 + 100 = 110. Miss: 10 + 2 × 100 + 100 = 310. EAT = 0.95 × 110 + 0.05 × 310 = 104.5 + 15.5 = **120 ns**.
3. EAT = ε + m + (1 − h) × m = 120 + 100 × (1 − h) ≤ 130 ⇒ (1 − h) ≤ 0.1 ⇒ **h ≥ 0.9 (90%)**.
4. 128 × 8 KB = 1024 KB = **1 MB**.
5. ⟨1, 400⟩: 400 < 400? ❌ ⇒ **TRAP**. ⟨4, 999⟩: 4700 + 999 = **5699**. ⟨0, 999⟩: 1400 + 999 = **2399**.
6. Offset = 13 bits, page no. bits = 29. Entries/table = 8192 / 4 = 2048 = 2^11 ⇒ 11 bits/level. Levels = ⌈29 / 11⌉ = **3**. Split **11 + 11 + 7** (top level 7 bits, chhota).
7. Frames = 2^34 / 2^12 = 2^22 = **4,194,304**. Table = 4,194,304 × 12 B = **50,331,648 B = 48 MB**.
8. Frame = pt[5] = **12**. Physical = 12 × 512 + 300 = 6144 + 300 = **6444**.
9. 3 page table accesses + 1 data = **4 accesses** ⇒ 4 × 100 = **400 ns**.
10. 1 M, 2 M, 3 M, 1 H, 2 H, 3 H [TLB = 1,2,3]; 4 M (1 hata, [2,3,4]); 1 M (2 hata, [3,4,1]); 2 M (3 hata, [4,1,2]); 3 M (4 hata). **Hits = 3** ⇒ hit ratio 3/10 = **30%**. *(Simulator se verify.)* Seekh: working set (1,2,3) + naya page 4 aane par LRU purana hataata hai, phir ek-ek karke sab miss, ye **loop jab TLB se bada** ho to LRU ka classic nuksaan hai.

---

# 🎤 Interview Corner (Part B)

🔥 = very frequently asked   ⭐ = sometimes asked

**Q1 🔥 TLB kya hai aur kyun zaroori hai?**
> "TLB ek chhota, tez hardware cache hai jo recently use hue page table entries, yaani page number se frame number ka mapping, store karta hai. Paging mein har memory reference par do memory accesses lagte hain, ek page table ke liye aur ek data ke liye. TLB hit hone par page table access bach jaata hai, aur locality of reference ki wajah se hit ratio aksar 90 percent se zyada hota hai."

**Q2 🔥 Effective Access Time ka formula aur ek example?**
> "EAT equals h times epsilon plus m, plus 1 minus h times epsilon plus 2m, jahan h hit ratio, epsilon TLB lookup time aur m memory access time hai. Jaise m 100 ns, epsilon 20 ns aur hit ratio 80 percent par EAT 0.8 times 120 plus 0.2 times 220, yaani 140 ns, aur 99 percent hit ratio par 121 ns."

**Q3 🔥 TLB miss hone par kya hota hai?**
> "Hardware ya OS memory mein page table se frame number padhta hai, phir wo entry TLB mein daal deta hai, jiske liye TLB full ho to LRU ya random se ek purani entry hataate hain. Phir data access hota hai."

**Q4 ⭐ Context switch par TLB ka kya hota hai?**
> "Har process ka page table alag hota hai, isliye ya to TLB flush kiya jaata hai, jisse naye process ko shuru mein bahut misses milte hain, ya TLB entries ke saath ASID, yaani address-space identifier, rakhte hain taaki flush na karna pade."

**Q5 ⭐ TLB reach kya hai?**
> "TLB entries ki sankhya ko page size se multiply karne par jo memory TLB cover kar sakta hai. Jaise 64 entries aur 4 KB pages par 256 KB. Huge pages se reach bahut badh jaati hai."

**Q6 🔥 Multilevel paging kyun chahiye aur kaise kaam karti hai?**
> "Single-level page table bahut bada hota hai, jaise 32-bit address aur 4 KB pages par 4 MB per process, aur 64-bit par impossible. Multilevel paging page table ko hi paging mein baant deti hai, outer table inner tables ko point karta hai, aur sirf zaroori inner tables memory mein rehte hain. Isse memory bachti hai, par miss par zyada memory accesses lagte hain."

**Q7 🔥 Two-level paging mein ek reference par kitne memory accesses?**
> "TLB ke bina teen: outer table, inner table aur data. N-level paging mein n plus 1. TLB hit hone par sirf data ka ek access."

**Q8 ⭐ Inverted page table kya hai?**
> "Isme poore system ke liye ek hi table hota hai jisme har physical frame ki ek entry hoti hai, jisme process id aur page number store hota hai. Size physical memory par depend karta hai, processes ki sankhya par nahi. Nuksaan ye ki lookup ke liye search karna padta hai, isliye hash table aur TLB use karte hain, aur shared pages mushkil hote hain."

**Q9 ⭐ Hashed page table?**
> "Virtual page number ko hash karke hash table ki entry milti hai jahan collision ke liye linked list hoti hai, jisme virtual page number, frame number aur next pointer hota hai. 32-bit se bade address spaces ke liye use hota hai."

**Q10 🔥 Segmentation aur paging mein fark?**
> "Paging mein memory fixed-size pages aur frames mein baanti jaati hai, user ko nahi dikhti, internal fragmentation hoti hai. Segmentation mein variable-size logical segments hote hain jaise code, data aur stack, programmer ke view ke hisaab se, aur external fragmentation hoti hai. Paging mein page table, segmentation mein segment table jisme base aur limit hote hain."

**Q11 🔥 Segmentation mein address translation kaise hoti hai?**
> "Logical address segment number aur offset ka hota hai. Segment table se us segment ka base aur limit lete hain. Agar offset limit se chhota hai to physical address base plus offset hota hai, warna addressing error ka trap."

**Q12 ⭐ Segmented paging kya hai?**
> "Isme pehle program segments mein baanta jaata hai aur har segment ko pages mein, har segment ka alag page table hota hai. Logical address segment, page aur offset ka hota hai. Isse segmentation ke sharing aur protection ke fayde bhi milte hain aur external fragmentation bhi nahi hoti. Intel IA-32 isi ka example hai."

**Q13 ⭐ 64-bit systems mein hierarchical page tables kyun?**
> "64-bit address space mein single-level table mein 2 ki power 52 entries hoti, jo impossible hai. Isliye x86-64 chaar levels, 48-bit virtual address, use karta hai, jisme har level ke 9 bits aur 12 bit offset hota hai."

### 🪤 Cross-question traps

**Trap 1:** *"TLB miss aur page fault same hain na?"*
→ **Nahi.** **TLB miss** = TLB mein entry nahi mili, par page memory mein hai (page table se mil jaati hai). **Page fault** = page memory mein hai hi nahi, disk se laana padega (Section 9).

**Trap 2:** *"Multilevel paging se memory access fast ho jaata hai?"*
→ **Nahi.** Isse **page table ka size** kam hota hai, par **miss par accesses badhte hain** (n + 1). Tez karne ka kaam **TLB** karta hai.

**Trap 3:** *"EAT mein miss par ε nahi lagta?"*
→ Standard formula mein **ε har baar** lagta hai (TLB pehle dekhna padta hai). Question jo convention bataye usko follow karo.

**Trap 4:** *"Segmentation mein koi fragmentation nahi hoti?"*
→ **External fragmentation hoti hai** (variable-size segments), internal nahi.

**Trap 5:** *"Inverted page table ka size processes badhne par badhta hai?"*
→ **Nahi.** Size **physical frames** par depend karta hai.

---

# 📝 MCQ Practice (Part B)

**Q1.** TLB kya hai?
(A) Disk ka cache  (B) Page table entries ka tez associative cache  (C) Segment table  (D) CPU register file
**Ans: (B)**

**Q2.** TLB hit hone par kya milta hai?
(A) Page fault  (B) Frame number bina page table access ke  (C) Disk block  (D) Segment base
**Ans: (B)**

**Q3.** m = 100 ns, ε = 20 ns, hit ratio 80%. EAT?
(A) 120 ns  (B) 140 ns  (C) 160 ns  (D) 220 ns
**Ans: (B)**: 0.8 × 120 + 0.2 × 220 = 140.

**Q4.** TLB time negligible, m = 100 ns, hit ratio 90%. EAT?
(A) 100  (B) 110  (C) 120  (D) 190
**Ans: (B)**: 0.9 × 100 + 0.1 × 200 = 110.

**Q5.** Two-level paging mein TLB miss par kitne memory accesses (data samet)?
(A) 1  (B) 2  (C) 3  (D) 4
**Ans: (C)**: outer, inner, data.

**Q6.** 32-bit address, 4 KB page, 4 B PTE. Two-level split?
(A) 8 | 12 | 12  (B) 10 | 10 | 12  (C) 12 | 12 | 8  (D) 16 | 4 | 12
**Ans: (B)**

**Q7.** 64 entries wala TLB, 4 KB pages. TLB reach?
(A) 64 KB  (B) 128 KB  (C) 256 KB  (D) 4 MB
**Ans: (C)**

**Q8.** Inverted page table ka size kis par depend karta hai?
(A) Processes ki sankhya  (B) Virtual address space  (C) Physical memory ke frames  (D) Page table levels
**Ans: (C)**

**Q9.** Segment table: segment 2 ka base 4300, limit 400. Logical ⟨2, 53⟩ ka physical address?
(A) 4353  (B) 4300  (C) 453  (D) TRAP
**Ans: (A)**

**Q10.** Segment limit 1000. Logical ⟨0, 1222⟩ par?
(A) Physical base + 1222  (B) Trap  (C) Swap  (D) Page fault
**Ans: (B)**

**Q11.** Segmentation mein kaun si fragmentation hoti hai?
(A) Sirf internal  (B) Sirf external  (C) Dono  (D) Koi nahi
**Ans: (B)**

**Q12.** Kaun sa scheme programmer ke logical view ko support karta hai?
(A) Paging  (B) Segmentation  (C) Swapping  (D) Compaction
**Ans: (B)**

**Q13.** TLB ke saath ASID rakhne ka fayda?
(A) TLB bada hota hai  (B) Context switch par TLB flush nahi karna padta  (C) Page fault kam  (D) Page size badhta hai
**Ans: (B)**

**Q14.** x86-64 (48-bit virtual) mein 4 KB pages aur 8 B PTE ke saath kitne page-table levels?
(A) 2  (B) 3  (C) 4  (D) 5
**Ans: (C)**: 36 page-number bits ÷ 9 bits per level = 4.

---

# ⚡ Quick Revision Cheat-sheet (Part B)

- **TLB** = page table entries ka chhota, tez, **associative hardware cache**. **Hit:** 1 access. **Miss:** page table walk. **ASID** ho to context switch par flush nahi. **TLB reach = entries × page size** (64 × 4 KB = 256 KB; huge page 2 MB ⇒ 1024 entries = 2 GB).
- **EAT = h(ε + m) + (1−h)(ε + (n+1)m) = ε + m + (1−h)·n·m.** Galvin: m = 100, ε = 20: **h = 80% ⇒ 140 ns**, **h = 99% ⇒ 121 ns**. TLB time ignore: **h·m + (1−h)·2m** (90% ⇒ 110). **Bina TLB, n-level = (n+1)·m.**
- **Hit ratio nikalna:** `EAT = ε + m + (1−h)·n·m` ko h ke liye solve karo (EAT 140 ⇒ h = 80%, EAT 125 ⇒ 95%).
- **Multilevel paging:** page table ko page karo, **har table ek page mein fit**. **Entries/table = page size ÷ PTE size**, **levels = ⌈page-number bits ÷ bits per level⌉**. 32-bit, 4 KB, 4 B ⇒ **10|10|12**, 2 levels. **x86-64: 48-bit ⇒ 4 levels (9+9+9+9+12)**, 57-bit ⇒ 5 levels. Process 8 MB use kare to **12 KB vs 4 MB** table.
- **Inverted PT:** poore system ka **1 table**, **har frame ki 1 entry ⟨pid, page⟩**, size = **frames × entry size**, search slow (hash), sharing mushkil. **Hashed PT:** vpn → hash → chain, bade address spaces.
- **Segmentation:** variable-size **logical** segments, address **⟨s, d⟩**, table **(base, limit)**, **d < limit ⇒ base + d, warna trap**. **External fragmentation**, internal nahi. Galvin: ⟨2,53⟩→4353, ⟨3,852⟩→4052, **⟨0,1222⟩→TRAP**.
- **Segmented paging:** ⟨s, p, d⟩, har segment ka apna page table, **external frag nahi**, 3 accesses bina TLB. (IA-32.)
- **Paging vs Segmentation:** fixed vs variable · invisible vs visible to programmer · internal vs external frag · page table vs (base, limit).
- **TLB miss ≠ page fault.**

---

## ✅ Section 8 (Memory Management) complete!

**Aapne ye cover kiya:** logical/physical address, binding, MMU, base-limit, swapping, contiguous allocation (first/best/worst fit), fragmentation, compaction, paging, TLB aur EAT, multilevel/inverted/hashed page tables, segmentation, segmented paging.

## ➡️ Next: Section 9: Virtual Memory (Part A)

**Virtual memory ka concept aur benefits, demand paging, page fault handling ke steps, effective access time with page faults (numericals), copy-on-write, memory-mapped files. Phir Part B mein page replacement algorithms (FIFO, Optimal, LRU, Second Chance, LFU, MFU) ke solved numericals, Belady's anomaly, thrashing aur working set.**

Ready ho to **"next"** bolo. 🚀
