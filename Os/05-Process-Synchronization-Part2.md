# 📘 Operating Systems — Section 5: Process Synchronization (Part B)

> **Part A (ho chuka):** Race condition, critical section, Peterson, TAS/CAS, mutex, spinlock, semaphores, monitors
>
> **Is part mein (Part B): Classic synchronization problems, full code ke saath**
> 5.9 Producer-Consumer (Bounded Buffer)
> 5.10 Readers-Writers
> 5.11 Dining Philosophers
> 5.12 Sleeping Barber (brief)
> 5.13 Comparison, numericals, practice, interview, MCQs
>
> **Next section:** Section 6: Deadlocks (Part A)

---

## 📑 Index

1. [5.9 Producer-Consumer](#59-producer-consumer-problem-bounded-buffer)
2. [5.10 Readers-Writers](#510-readers-writers-problem)
3. [5.11 Dining Philosophers](#511-dining-philosophers-problem)
4. [5.12 Sleeping Barber](#512-sleeping-barber-problem-brief)
5. [5.13 Comparison tables](#513-classic-problems-ka-comparison)
6. [Numericals aur Practice](#-numericals-aur-practice)
7. [Interview Corner](#-interview-corner-part-b)
8. [MCQ Practice](#-mcq-practice-part-b)
9. [Quick Revision Cheat-sheet](#-quick-revision-cheat-sheet-part-b)

---

## 🎯 Ye classic problems kyun padhte hain?

Ye problems **real synchronization challenges ke chhote models** hain. Interviews aur tests mein inka **solution (semaphore code)**, **kya galat ho sakta hai (deadlock/starvation)** aur **real-world example** poochha jaata hai.

| Problem | Real-world situation | Mukhya seekh |
|---|---|---|
| Producer-Consumer | Pipes, print queue, message queue | Counting semaphores + mutex, buffer full/empty |
| Readers-Writers | Database, shared file | Shared (read) vs exclusive (write) access, starvation |
| Dining Philosophers | Multiple resources lena | **Deadlock** aur resource ordering |
| Sleeping Barber | Server queue, clinic | Bounded waiting queue, sleep/wakeup |

---

# 5.9 Producer-Consumer Problem (Bounded Buffer)

## 1️⃣ Ye kya hai?

Do tarah ke processes/threads ek **fixed size N** ke **shared buffer** se baat karte hain:
- **Producer** data banata hai aur buffer mein **daalta** hai.
- **Consumer** buffer se data **nikaalta** aur use karta hai.

**Constraints:**
1. Buffer **full** ho to producer ko **wait** karna hai.
2. Buffer **empty** ho to consumer ko **wait** karna hai.
3. Buffer ko ek time par sirf **ek** hi access kare (nahi to indexes corrupt).

## 2️⃣ Real-life analogy: Canteen ki samosa tray 🥟

Kitchen (**producer**) samosa banake **tray** par rakhta hai. Tray mein sirf **N = 5** samosa aate hain. Students (**consumer**) tray se uthate hain.
- Tray **bhari** hai to cook ruk jaata hai (full ⇒ producer wait).
- Tray **khaali** hai to students line mein ruk jaate hain (empty ⇒ consumer wait).
- Do log ek hi samosa ko ek saath pakadne ki koshish na karein (mutual exclusion).

## 3️⃣ Kyun zaroori hai?

Bina sync ke: producer full buffer par overwrite kar dega (data loss), consumer khaali buffer se garbage padhega, aur dono ke `in/out/count` update mein race condition. Real systems: **Unix pipe (`|`)**, print spooler, message queues, video streaming buffers.

## 4️⃣ Kaise kaam karta hai? Teen semaphores

| Semaphore | Initial | Kaam |
|---|---|---|
| **`mutex`** | **1** | Buffer ki mutual exclusion (binary) |
| **`empty`** | **N** | **Khaali slots** ki ginti |
| **`full`** | **0** | **Bhare slots** ki ginti |

```c
// Producer                         // Consumer
do {                                do {
    /* item banao */                    wait(full);        // bhara slot chahiye
    wait(empty);   // khaali slot      wait(mutex);       // buffer ka lock
    wait(mutex);   // buffer lock      /* buffer se item nikalo */
    /* item buffer mein daalo */        signal(mutex);
    signal(mutex);                      signal(empty);     // ek slot khaali hua
    signal(full);  // ek item badha     /* item use karo */
} while (true);                     } while (true);
```

**Ye kyun kaam karta hai:**
- `empty` batata hai kitni jagah baaki hai. 0 hone par producer **block**.
- `full` batata hai kitne items hain. 0 hone par consumer **block**.
- `mutex` sirf **indexes/buffer ki update** protect karta hai.
- Invariant: **`empty + full = N`** (jab koi beech mein operation mein na ho).

### ⚠️ Order ka mahatva: `wait(empty)` **pehle**, `wait(mutex)` **baad mein**

Agar producer mein order ulta kar do (`wait(mutex)` pehle, `wait(empty)` baad mein):

| Step | Kya hota hai |
|---|---|
| 1 | Buffer **full** hai (`empty = 0`) |
| 2 | Producer `wait(mutex)` le leta hai (**mutex uske paas**) |
| 3 | Producer `wait(empty)` par **block** (jagah nahi) |
| 4 | Consumer `wait(full)` paas karta hai, par `wait(mutex)` par **block** (mutex producer ke paas) |
| 5 | Producer consumer ka wait karta hai (jagah banane ke liye), consumer producer ka (mutex chhodne ke liye) ⇒ **DEADLOCK** ☠️ |

(Maine ye test kiya: neeche code mein `-DSWAP` ke saath program **hamesha atak gaya**.) **`signal` ka order** (mutex pehle ya empty pehle) **correctness par asar nahi daalta**, sirf `wait` ka order matter karta hai.

### Variants

| Variant | Kya badalta hai |
|---|---|
| **Unbounded buffer** | Buffer ki limit nahi: `empty` semaphore ki zaroorat nahi, sirf `full` + `mutex` |
| **Bounded buffer** | Upar wala (N slots) |
| **Single producer, single consumer** | Circular buffer mein `in` sirf producer, `out` sirf consumer badalta hai, to alag index hone ki wajah se `mutex` ki zaroorat nahi (par `empty` aur `full` chahiye) |
| **Multiple producers/consumers** | `mutex` zaroori |

## 5️⃣ Code: C (POSIX threads + semaphores)

```c
/* pc.c -- Producer-Consumer (Bounded Buffer) semaphores ke saath
   Compile: gcc pc.c -o pc -pthread                                      */
#include <stdio.h>
#include <pthread.h>
#include <semaphore.h>
#include <unistd.h>

#ifndef BUFFER_SIZE
#define BUFFER_SIZE 5
#endif
#ifndef PRODUCERS
#define PRODUCERS 2
#endif
#ifndef CONSUMERS
#define CONSUMERS 2
#endif
#ifndef ITEMS_PER_PRODUCER
#define ITEMS_PER_PRODUCER 20
#endif

int buffer[BUFFER_SIZE];
int in = 0, out = 0;                 /* in: agla khaali slot, out: agla bhara slot */
int count = 0, max_count = 0;        /* buffer mein abhi kitne items (sirf statistics ke liye) */
long produced_sum = 0, consumed_sum = 0;
int produced_n = 0, consumed_n = 0;

sem_t empty;                         /* khaali slots ki ginti, initial = BUFFER_SIZE */
sem_t full;                          /* bhare slots ki ginti,  initial = 0           */
sem_t mutex;                         /* buffer ka mutual exclusion, initial = 1      */

void *producer(void *arg) {
    int id = *(int *)arg;
    for (int i = 1; i <= ITEMS_PER_PRODUCER; i++) {
        int item = id * 100 + i;                 /* item produce karo */
#ifdef SWAP                                      /* GALAT order: deadlock demo */
        sem_wait(&mutex);
        sem_wait(&empty);
#else
        sem_wait(&empty);                        /* 1. khaali slot ka wait */
        sem_wait(&mutex);                        /* 2. buffer ka lock      */
#endif
        buffer[in] = item; in = (in + 1) % BUFFER_SIZE;      /* CRITICAL SECTION */
        count++; if (count > max_count) max_count = count;
        produced_sum += item; produced_n++;
#ifdef TRACE
        printf("Producer %d ne banaya %3d  (buffer mein %d)\n", id, item, count);
#endif
        sem_post(&mutex);                        /* 3. lock chhodo          */
        sem_post(&full);                         /* 4. ek bhara slot badha  */
    }
    return NULL;
}

void *consumer(void *arg) {
    int id = *(int *)arg;
    int n = PRODUCERS * ITEMS_PER_PRODUCER / CONSUMERS;
    for (int i = 0; i < n; i++) {
        sem_wait(&full);                         /* 1. bhare slot ka wait */
        sem_wait(&mutex);                        /* 2. buffer ka lock     */
        int item = buffer[out]; out = (out + 1) % BUFFER_SIZE;   /* CRITICAL SECTION */
        count--;
        consumed_sum += item; consumed_n++;
#ifdef TRACE
        printf("      Consumer %d ne liya  %3d  (buffer mein %d)\n", id, item, count);
#endif
        sem_post(&mutex);                        /* 3. lock chhodo         */
        sem_post(&empty);                        /* 4. ek khaali slot badha */
#ifdef SLOW_CONSUMER
        usleep(20000);                           /* consumer dheera */
#endif
    }
    return NULL;
}

int main(void) {
    sem_init(&empty, 0, BUFFER_SIZE);
    sem_init(&full,  0, 0);
    sem_init(&mutex, 0, 1);

    pthread_t p[PRODUCERS], c[CONSUMERS];
    int pid[PRODUCERS], cid[CONSUMERS];
    for (int i = 0; i < PRODUCERS; i++) { pid[i] = i + 1; pthread_create(&p[i], NULL, producer, &pid[i]); }
    for (int i = 0; i < CONSUMERS; i++) { cid[i] = i + 1; pthread_create(&c[i], NULL, consumer, &cid[i]); }
    for (int i = 0; i < PRODUCERS; i++) pthread_join(p[i], NULL);
    for (int i = 0; i < CONSUMERS; i++) pthread_join(c[i], NULL);

    printf("Produced: %d items, sum = %ld\n", produced_n, produced_sum);
    printf("Consumed: %d items, sum = %ld\n", consumed_n, consumed_sum);
    printf("Buffer mein ek saath max items = %d (buffer size %d)\n", max_count, BUFFER_SIZE);
    return 0;
}
```

**Run 1: 2 producers × 20 items, 2 consumers, buffer 5 (3 baar chalaya, har baar same):**
```
Produced: 40 items, sum = 6420
Consumed: 40 items, sum = 6420
Buffer mein ek saath max items = 5 (buffer size 5)
```
Sum check: producer 1 ke items 101..120 ka sum = 2210, producer 2 ke 201..220 ka sum = 4210, total **6420** ✅. Produced = Consumed, kuch kho nahi gaya, kuch duplicate nahi hua, aur buffer kabhi 5 se zyada nahi bhara.

**Run 2: trace dekhne ke liye (1 producer, 1 consumer, 6 items, buffer 2): `gcc -DTRACE -DPRODUCERS=1 -DCONSUMERS=1 -DITEMS_PER_PRODUCER=6 -DBUFFER_SIZE=2 pc.c -o pc_trace -pthread`**
```
Producer 1 ne banaya 101  (buffer mein 1)
Producer 1 ne banaya 102  (buffer mein 2)
      Consumer 1 ne liya  101  (buffer mein 1)
Producer 1 ne banaya 103  (buffer mein 2)
      Consumer 1 ne liya  102  (buffer mein 1)
      Consumer 1 ne liya  103  (buffer mein 0)
Producer 1 ne banaya 104  (buffer mein 1)
      Consumer 1 ne liya  104  (buffer mein 0)
Producer 1 ne banaya 105  (buffer mein 1)
      Consumer 1 ne liya  105  (buffer mein 0)
Producer 1 ne banaya 106  (buffer mein 1)
      Consumer 1 ne liya  106  (buffer mein 0)
```
*(Ye ek sample run hai, interleaving har baar alag ho sakta hai. Dekho: buffer kabhi 2 se zyada nahi hua, aur items **FIFO order** mein nikle.)*

**Run 3: galat order (`-DSWAP -DSLOW_CONSUMER`):** `timeout 5 ./pc_swap` ⇒ **kuch print hi nahi hua, program 5 sec mein atka mila (exit code 124 = timeout)**. Deadlock ✅ (upar ka table). Sahi order mein (`-DSLOW_CONSUMER`, 10 items per producer) program turant chal gaya: `Produced: 20 items, sum = 3110`, `Consumed: 20 items, sum = 3110`.

## 6️⃣ Code: Java (Monitor: `synchronized` + `wait/notifyAll`)

```java
// BoundedBufferDemo.java -- Producer-Consumer, Java monitor (synchronized + wait/notifyAll)
// Run: java BoundedBufferDemo.java
public class BoundedBufferDemo {

    static class BoundedBuffer {
        private final int[] buf;
        private int in = 0, out = 0, count = 0;
        BoundedBuffer(int size) { buf = new int[size]; }

        synchronized void put(int item) throws InterruptedException {
            while (count == buf.length) wait();          // buffer full: producer WAIT
            buf[in] = item; in = (in + 1) % buf.length; count++;
            notifyAll();                                 // consumers ko jagao
        }
        synchronized int take() throws InterruptedException {
            while (count == 0) wait();                   // buffer empty: consumer WAIT
            int item = buf[out]; out = (out + 1) % buf.length; count--;
            notifyAll();                                 // producers ko jagao
            return item;
        }
    }

    static long producedSum = 0, consumedSum = 0;

    public static void main(String[] args) throws Exception {
        BoundedBuffer bb = new BoundedBuffer(5);
        int producers = 2, consumers = 2, perProducer = 20;
        Thread[] ts = new Thread[producers + consumers];

        for (int p = 0; p < producers; p++) {
            final int id = p + 1;
            ts[p] = new Thread(() -> {
                try {
                    for (int i = 1; i <= perProducer; i++) {
                        int item = id * 100 + i;
                        bb.put(item);
                        synchronized (BoundedBufferDemo.class) { producedSum += item; }
                    }
                } catch (InterruptedException e) {}
            });
        }
        for (int c = 0; c < consumers; c++) {
            ts[producers + c] = new Thread(() -> {
                try {
                    for (int i = 0; i < producers * perProducer / consumers; i++) {
                        int item = bb.take();
                        synchronized (BoundedBufferDemo.class) { consumedSum += item; }
                    }
                } catch (InterruptedException e) {}
            });
        }
        for (Thread t : ts) t.start();
        for (Thread t : ts) t.join();
        System.out.println("Produced sum = " + producedSum + ", Consumed sum = " + consumedSum);
    }
}
```

**Output (Java 21 par 2 baar chalaya):**
```
Produced sum = 6420, Consumed sum = 6420
```

**Monitor version ke baare mein:**
- Semaphores ki jagah **ek monitor** (`synchronized` methods) aur **conditions** (`while (count == buf.length) wait();`).
- **`while` loop zaroori hai** (`if` nahi), kyunki jagne ke baad condition dobara check karni padti hai (Mesa-style monitors, Part A).
- Java mein ready-made: **`java.util.concurrent.BlockingQueue`** (`ArrayBlockingQueue`). Python mein **`queue.Queue`**. Production code mein inhi ka use hota hai.

## 7️⃣ Real-world: Unix pipe ek bounded buffer hai

```bash
cat bigfile.txt | grep error | wc -l
```
Har `|` ke beech ek **kernel buffer** hai. Producer (`cat`) likhta hai, consumer (`grep`) padhta hai. Linux mein pipe ka default capacity **64 KiB (65536 bytes)**, maine check kiya. Buffer full hone par **writer block** ho jaata hai, khaali hone par **reader block**. Ye bilkul bounded buffer hai.

`yes | head -n 3` mein `head` 3 lines padhke band ho jaata hai, aur `yes` ko **SIGPIPE** milta hai (exit status **141** = 128 + 13), kyunki consumer chala gaya.

## ❌ Common mistakes & confusions (5.9)

- **`wait(mutex)` ko `wait(empty)` se pehle likhna** ⇒ **deadlock** (upar demo).
- **Sirf `mutex` use karna, `empty/full` nahi** ⇒ full buffer par overwrite, empty par garbage read.
- **`count` variable se hi wait karna (busy loop)** ⇒ CPU waste, aur `count` ki khud race condition.
- **Producer/consumer sirf ek ho tab bhi `empty/full` zaroori** hain, mutex hata sakte hain.
- Monitor/condition variable mein **`if` ki jagah `while`** use karo.

---

# 5.10 Readers-Writers Problem

## 1️⃣ Ye kya hai?

Ek **shared database/file** hai. Kuch processes sirf **padhte (readers)** hain, kuch **likhte (writers)**.

**Rules:**
1. **Kai readers ek saath** padh sakte hain (padhne se data nahi badalta).
2. **Writer ko akele** access chahiye. Jab writer likh raha ho to **na koi doosra writer, na koi reader**.

## 2️⃣ Real-life analogy: Notice board aur Google Doc 📋

College ka **notice board**: kitne bhi students ek saath padh sakte hain (readers). Par jab **clerk naya notice chipka raha ho** (writer), tab sabko hat jaana padega, aur wo akela kaam karega.

## 3️⃣ Kyun zaroori hai?

Agar reader beech mein writer ke aadhe update ke time padh le to **inconsistent data** dikhega (jaise `a` update ho gaya par `b` nahi). Saath hi, saare readers ko bhi ek-ek karke chalane se **concurrency kharab**, isliye readers ko parallel chalane denge.

## 4️⃣ Variants (⭐ interview)

| Variant | Kaun pehle | Problem |
|---|---|---|
| **First (readers preference)** | Reader ko kabhi wait nahi, agar koi reader pehle se padh raha hai | **Writer starvation** (readers aate rahein to writer ka number nahi aata) |
| **Second (writers preference)** | Writer ready ho to naye readers ko rokte hain | **Reader starvation** |
| **Third (fair)** | Arrival order ka dhyan | Starvation nahi, par complex |

## 5️⃣ Solution (first readers-writers problem)

**Shared data:**
```c
semaphore rw_mutex = 1;    // writer ka exclusive access (aur pehle reader ka lock)
semaphore mutex    = 1;    // read_count ki protection
int read_count     = 0;    // abhi kitne readers padh rahe hain
```

```c
// WRITER                          // READER
do {                               do {
    wait(rw_mutex);                    wait(mutex);
    /* WRITING */                      read_count++;
    signal(rw_mutex);                  if (read_count == 1)
} while (true);                            wait(rw_mutex);   // PEHLA reader writers ko rokta hai
                                       signal(mutex);

                                       /* READING (kai readers ek saath) */

                                       wait(mutex);
                                       read_count--;
                                       if (read_count == 0)
                                           signal(rw_mutex); // AAKHRI reader writers ko jaane deta hai
                                       signal(mutex);
                                   } while (true);
```

**Idea:** Readers ek "group" ki tarah behave karte hain. **Pehla reader** `rw_mutex` leta hai (writers ke liye lock), baaki readers seedha andar. **Aakhri reader** `rw_mutex` chhodta hai.

### 📊 Trace (readers preference ka starvation dekhein)

| Time | Event | `read_count` | `rw_mutex` | Kya hota hai |
|---|---|---|---|---|
| t1 | **R1** aaya | 1 | 1 → **0** | R1 pehla reader, `rw_mutex` le leta hai, padhta hai |
| t2 | **R2** aaya | 2 | 0 | R2 bhi seedha padhta hai (concurrent) |
| t3 | **W1** aaya | 2 | 0 | `wait(rw_mutex)` par **W1 block** |
| t4 | **R3** aaya | 3 | 0 | **W1 intezaar kar raha hai, phir bhi R3 seedha padhta hai** (readers preference!) |
| t5 | R1, R2 khatam | 1 | 0 | R3 abhi padh raha hai |
| t6 | R3 khatam | **0** | 0 → signal | Aakhri reader `signal(rw_mutex)` ⇒ **W1 ko mauka** |

Agar t4 jaisi tarah **naye readers lagataar aate rahein** aur `read_count` kabhi 0 na ho, to **W1 kabhi nahi chalega** ⇒ **writer starvation**.

## 6️⃣ Code: C (semaphores, first readers-writers)

```c
/* rw.c -- Readers-Writers (first problem: readers ko preference)
   Compile: gcc rw.c -o rw -pthread
   Run    : ./rw sync       (semaphores ke saath)
            ./rw nosync     (bina synchronization)                        */
#include <stdio.h>
#include <string.h>
#include <pthread.h>
#include <semaphore.h>
#include <stdatomic.h>
#include <unistd.h>

#define READERS 3
#define WRITERS 2
#define R_ITER 30
#define W_ITER 15

sem_t rw_mutex;                 /* writer ko exclusive access / pehla reader lock leta hai, initial 1 */
sem_t mutex;                    /* read_count ki protection, initial 1 */
int read_count = 0;             /* abhi kitne readers padh rahe hain */
int use_sync = 1;

struct { int a, b; } data = {0, 0};      /* writer a phir b likhta hai; a != b ka matlab beech mein padh liya */

atomic_int active_readers, active_writers, max_readers, violations, inconsistent;

void *writer(void *arg) {
    int id = *(int *)arg;
    for (int k = 1; k <= W_ITER; k++) {
        if (use_sync) sem_wait(&rw_mutex);              /* writer: exclusive access */

        int w = atomic_fetch_add(&active_writers, 1) + 1;
        if (w > 1 || atomic_load(&active_readers) > 0) atomic_fetch_add(&violations, 1);
        data.a = id * 100 + k;                           /* WRITING (do steps) */
        usleep(1000);
        data.b = data.a;
        atomic_fetch_sub(&active_writers, 1);

        if (use_sync) sem_post(&rw_mutex);
        usleep(3000);
    }
    return NULL;
}

void *reader(void *arg) {
    for (int k = 0; k < R_ITER; k++) {
        if (use_sync) {
            sem_wait(&mutex);
            read_count++;
            if (read_count == 1) sem_wait(&rw_mutex);    /* PEHLA reader writers ko rokta hai */
            sem_post(&mutex);
        }

        int r = atomic_fetch_add(&active_readers, 1) + 1;
        int m = atomic_load(&max_readers);
        while (r > m && !atomic_compare_exchange_weak(&max_readers, &m, r)) ;
        if (atomic_load(&active_writers) > 0) atomic_fetch_add(&violations, 1);
        int x = data.a; usleep(500); int y = data.b;     /* READING */
        if (x != y) atomic_fetch_add(&inconsistent, 1);
        atomic_fetch_sub(&active_readers, 1);

        if (use_sync) {
            sem_wait(&mutex);
            read_count--;
            if (read_count == 0) sem_post(&rw_mutex);    /* AAKHRI reader writers ko jaane deta hai */
            sem_post(&mutex);
        }
        usleep(1000);
    }
    return NULL;
}

int main(int argc, char **argv) {
    if (argc > 1 && strcmp(argv[1], "nosync") == 0) use_sync = 0;
    sem_init(&rw_mutex, 0, 1);
    sem_init(&mutex, 0, 1);
    pthread_t r[READERS], w[WRITERS]; int wid[WRITERS];
    for (int i = 0; i < READERS; i++) pthread_create(&r[i], NULL, reader, NULL);
    for (int i = 0; i < WRITERS; i++) { wid[i] = i + 1; pthread_create(&w[i], NULL, writer, &wid[i]); }
    for (int i = 0; i < READERS; i++) pthread_join(r[i], NULL);
    for (int i = 0; i < WRITERS; i++) pthread_join(w[i], NULL);

    printf("Mode: %s\n", use_sync ? "SYNC (semaphores)" : "NOSYNC");
    printf("Ek saath max readers      = %d\n", (int)atomic_load(&max_readers));
    printf("Rule violations (writer ke saath koi aur) = %d\n", (int)atomic_load(&violations));
    printf("Inconsistent reads (a != b)               = %d\n", (int)atomic_load(&inconsistent));
    return 0;
}
```

**`./rw sync` (3 baar chalaya, har baar same):**
```
Mode: SYNC (semaphores)
Ek saath max readers      = 3
Rule violations (writer ke saath koi aur) = 0
Inconsistent reads (a != b)               = 0
```

**`./rw nosync` (3 baar chalaya, numbers har run mein alag):**
```
Rule violations (writer ke saath koi aur) = 46      (doosre runs: 45, 44)
Inconsistent reads (a != b)               = 9       (doosre runs: 6, 15)
```

**Samajh:**
- Sync mein **3 readers ek saath** padh sake (concurrency ✅), par **writer ke saath koi nahi aaya** (violations 0) aur **koi reader aadha-update nahi padh paya** (inconsistent 0).
- Bina sync ke **44 se 46 baar** rule toota aur **6 se 15 baar** readers ne aadha-likha data padha (`a` naya, `b` purana).

## 7️⃣ Real systems mein

| Jagah | Kaise |
|---|---|
| **POSIX** | `pthread_rwlock_t`: `pthread_rwlock_rdlock()` (shared), `pthread_rwlock_wrlock()` (exclusive), `pthread_rwlock_unlock()` |
| **Java** | `ReentrantReadWriteLock` (`readLock()`, `writeLock()`) |
| **Databases** | **Shared lock (S)** = read, **Exclusive lock (X)** = write. Kai S saath chalte hain, X akela |

## ❌ Common mistakes & confusions (5.10)

- **"Readers-writers mein reader ko bhi exclusive access chahiye"** ❌. Readers ek saath chal sakte hain, yahi problem ka point hai.
- **`read_count` ko bina `mutex` ke badalna** ⇒ khud race condition.
- **First solution fair hai** ❌. Writer starve ho sakta hai.
- **Writer-writer aur reader-writer exclusion chahiye, reader-reader nahi.**

---

# 5.11 Dining Philosophers Problem

## 1️⃣ Ye kya hai?

**5 philosophers** ek gol mez par baithe hain. Har ek ke beech **ek chopstick**, yaani kul **5 chopsticks**. Philosopher ya to **sochta (thinking)** hai ya **khaata (eating)**. Khaane ke liye use **apne dono taraf ki chopsticks (left aur right)** chahiye. Ek chopstick ek time par sirf ek ke paas.

```
         P0
     C0      C1          Pi ko chahiye: Ci (left) aur C(i+1)%5 (right)
   P4          P1        Ek chopstick do padosiyon ke beech shared hai
     C4      C2
         P3  C3  P2
```

Ye problem **multiple resources** lene mein **deadlock** aur **starvation** ka model hai.

## 2️⃣ Real-life analogy 🍜

5 dost noodles khane baithe hain, aur har do ke beech sirf ek chopstick. Sab ne **ek saath apne baayein haath ki chopstick** utha li, ab sab **daayein wali ka intezaar** kar rahe hain, jo padosi ke haath mein hai. Koi nahi khayega, sab bhooke baithe rahenge 😅.

## 3️⃣ Kyun zaroori hai? (Naive solution aur uska deadlock)

```c
semaphore chopstick[5];            // sab initial 1

// philosopher i
do {
    wait(chopstick[i]);                  // left uthao
    wait(chopstick[(i + 1) % 5]);        // right uthao
        /* EATING */
    signal(chopstick[i]);                // wapas rakho
    signal(chopstick[(i + 1) % 5]);
        /* THINKING */
} while (true);
```
**Mutual exclusion ✅**, par **DEADLOCK ho sakta hai**: agar **saare 5 ek saath apni left chopstick utha lein**, to har ek right ka wait karta rahega (jo uske padosi ke paas hai). **Circular wait** ⇒ koi aage nahi badhta.

Is deadlock ko **Coffman ki 4 conditions** mein se **hold-and-wait + circular wait** ka result samajhna (Section 6).

## 4️⃣ Deadlock-free solutions (⭐ interview)

| # | Solution | Idea | Kaun si condition tooti? |
|---|---|---|---|
| **1** | **Max N−1 philosophers ek saath baithen** (`room` semaphore = 4) | 5 chopsticks aur sirf 4 log, to kam se kam ek ke paas dono chopsticks aa jayengi (**pigeonhole**) | Circular wait nahi ban sakta |
| **2** | **Dono chopsticks ek saath (atomically) uthao** (ek mutex ke andar) | Ya dono mile ya koi nahi | **Hold-and-wait** nahi |
| **3** | **Asymmetric:** odd philosophers pehle left, even pehle right | Chakra toot jaata hai | Circular wait nahi |
| **4** | **Resource ordering / hierarchy:** chopsticks ko number do (0 se 4). **Hamesha chhota number pehle** uthao | Last philosopher (P4: C4 aur C0) pehle C0 phir C4 uthata hai, cycle nahi ban sakta | Circular wait nahi |
| **5** | **Monitor solution** | State: THINKING / HUNGRY / EATING. Philosopher tabhi EATING mein jaata hai jab **dono padosi EATING nahi hain** | Hold-and-wait nahi |

**Pigeonhole proof (solution 1):** Table par max 4 philosophers, 5 chopsticks. Agar har baithe philosopher ke paas sirf 1 chopstick ho (worst case) to 4 chopsticks use mein hain aur **1 free** hai. Us free chopstick ke kam se kam ek padosi baithe hain, aur us padosi ke paas apni doosri chopstick pehle se hai (worst case mein har baithe ke paas ek hi hai). Wo free chopstick utha ke kha leta hai, phir dono chhodta hai, to baaki aage badh sakte hain. Deadlock nahi.

> ⚠️ **Dhyan:** Deadlock-free ka matlab starvation-free nahi. Koi philosopher bad luck se baar-baar chhoot sakta hai (practically semaphores ki FIFO queue se kam hota hai).

### Monitor solution (pseudo-code, brief)

```
monitor DiningPhilosophers {
    enum { THINKING, HUNGRY, EATING } state[5];
    condition self[5];

    pickup(i):  state[i] = HUNGRY;  test(i);  if (state[i] != EATING) self[i].wait();
    putdown(i): state[i] = THINKING;  test((i+4)%5);  test((i+1)%5);   // padosiyon ko check
    test(i):    if (state[(i+4)%5] != EATING && state[i] == HUNGRY && state[(i+1)%5] != EATING) {
                    state[i] = EATING;  self[i].signal();
                }
}
```

## 5️⃣ Code: C (3 modes: naive, room, order)

```c
/* dp.c -- Dining Philosophers (5 philosophers, 5 chopsticks)
   Compile: gcc dp.c -o dp -pthread
   Run    : ./dp naive    (deadlock ho sakta hai!)
            ./dp room     (ek time par max 4 philosophers mez par)
            ./dp order    (chopsticks ko number order mein uthao)           */
#include <stdio.h>
#include <string.h>
#include <pthread.h>
#include <semaphore.h>
#include <stdatomic.h>
#include <unistd.h>

#define N 5
#define MEALS 3

sem_t chop[N];                 /* chop[i]: i-th chopstick (binary semaphore, initial 1) */
sem_t room;                    /* sirf N-1 philosophers ko ek saath baithne do (initial N-1) */
atomic_int eating[N];          /* kaun kha raha hai (check ke liye) */
atomic_int violations;         /* padosi dono ek saath khaye to violation */
int meals[N];
int mode = 0;                  /* 0 naive, 1 room, 2 order */

void *philosopher(void *arg) {
    int i = *(int *)arg;
    int left = i, right = (i + 1) % N;

    for (int m = 0; m < MEALS; m++) {
        usleep(1000);                                    /* THINKING */

        if (mode == 0) {                                 /* NAIVE: pehle left, phir right */
            sem_wait(&chop[left]);
            usleep(50000);                               /* beech mein thoda time (deadlock pakadne ke liye) */
            sem_wait(&chop[right]);
        } else if (mode == 1) {                          /* ROOM: max N-1 philosophers */
            sem_wait(&room);
            sem_wait(&chop[left]);
            sem_wait(&chop[right]);
        } else {                                         /* ORDER: chhota number pehle */
            int first  = left < right ? left : right;
            int second = left < right ? right : left;
            sem_wait(&chop[first]);
            sem_wait(&chop[second]);
        }

        atomic_store(&eating[i], 1);                     /* EATING */
        if (atomic_load(&eating[(i + N - 1) % N]) || atomic_load(&eating[(i + 1) % N]))
            atomic_fetch_add(&violations, 1);            /* padosi bhi kha raha hai? galat! */
        usleep(2000);
        atomic_store(&eating[i], 0);
        meals[i]++;

        sem_post(&chop[left]);                           /* chopsticks wapas */
        sem_post(&chop[right]);
        if (mode == 1) sem_post(&room);
    }
    return NULL;
}

int main(int argc, char **argv) {
    if (argc > 1 && strcmp(argv[1], "room") == 0)  mode = 1;
    if (argc > 1 && strcmp(argv[1], "order") == 0) mode = 2;
    for (int i = 0; i < N; i++) sem_init(&chop[i], 0, 1);
    sem_init(&room, 0, N - 1);

    pthread_t t[N]; int id[N];
    for (int i = 0; i < N; i++) { id[i] = i; pthread_create(&t[i], NULL, philosopher, &id[i]); }
    for (int i = 0; i < N; i++) pthread_join(t[i], NULL);

    printf("Mode: %s\n", mode == 0 ? "naive" : mode == 1 ? "room (N-1)" : "order (resource hierarchy)");
    printf("Meals: ");
    for (int i = 0; i < N; i++) printf("P%d=%d ", i, meals[i]);
    printf("\nPadosi ek saath khaye (violations) = %d\n", (int)atomic_load(&violations));
    return 0;
}
```

**Results (maine teeno modes test kiye):**

| Mode | Result |
|---|---|
| **`./dp naive`** | **Kuch print nahi hua, 5 sec baad `timeout` ne maar diya (exit code 124). DEADLOCK** ☠️ (har philosopher ne left uthayi aur 50 ms ke gap mein sab ne le li) |
| **`./dp room`** (3 baar) | `Meals: P0=3 P1=3 P2=3 P3=3 P4=3`, `violations = 0` ✅ |
| **`./dp order`** (3 baar) | `Meals: P0=3 P1=3 P2=3 P3=3 P4=3`, `violations = 0` ✅ |

```
Mode: order (resource hierarchy)
Meals: P0=3 P1=3 P2=3 P3=3 P4=3
Padosi ek saath khaye (violations) = 0
```

Do solutions mein sab 5 philosophers ne apne 3-3 meals kha liye, aur kabhi do padosi ek saath nahi khaaye (mutual exclusion ✅, deadlock nahi ✅).

> 📝 **Dhyan:** Naive mode mein maine bewajah 50 ms ka gap daala taaki deadlock **pakka** dikhe. Bina gap ke deadlock **kabhi-kabhi** hota hai (timing par depend), aur aisa hi bug production mein bahut der se pakad mein aata hai.

## ❌ Common mistakes & confusions (5.11)

- **Naive solution sahi hai kyunki mutual exclusion hai** ❌. Mutual exclusion hai, par **deadlock** ka risk hai.
- **Deadlock-free = starvation-free** ❌.
- **Dining philosophers sirf khaane ka puzzle hai** ❌. Ye **ek se zyada resources lene** ki har situation ka model hai (jaise do locks lene wale threads).
- Resource ordering mein **sab processes ko same global order follow karna** zaroori hai.

---

# 5.12 Sleeping Barber Problem (brief)

## 1️⃣ Ye kya hai?

Ek **barber shop** hai: **1 barber**, **1 barber chair**, aur **N waiting chairs**.
- Koi customer nahi ho to barber **so jaata** hai.
- Customer aaya aur barber **so raha** hai to use **jagata** hai.
- Customer aaya aur barber **busy** hai: waiting chair **khaali** ho to **baith jaata** hai, warna **chala jaata** hai (shop chhod deta hai).

## 2️⃣ Analogy: Chhote clinic ka doctor 🩺

Doctor ke paas sirf 3 kursiyan hain waiting ke liye. Kursi nahi mili to patient laut jaata hai. Patient nahi ho to doctor aaram karta hai.

## 3️⃣ Kyun zaroori hai?

Ye **limited-size queue + sleep/wakeup** ka model hai: web server ki **accept queue**, DB connection pool, call-center. Race conditions: barber "koi customer nahi" check karke sone ja raha ho aur usi pal customer aa jaye to **customer jagata hi nahi** (lost wakeup).

## 4️⃣ Solution (semaphores)

```c
semaphore customers = 0;     // waiting customers ki ginti (barber isi par sota hai)
semaphore barber    = 0;     // barber ready hai (customer isi par wait karta hai)
semaphore mutex     = 1;     // 'waiting' ki protection
int waiting = 0;             // waiting room mein kitne customers (semaphore ki value padhne ki bajaye)
#define CHAIRS N

// BARBER                          // CUSTOMER
while (true) {                     wait(mutex);
    wait(customers);   // koi nahi  if (waiting < CHAIRS) {
                       // to SO JAO     waiting++;
    wait(mutex);                         signal(customers);   // barber ko jagao
    waiting--;                           signal(mutex);
    signal(barber);    // "aaiye"        wait(barber);        // barber ke bulane ka wait
    signal(mutex);                       /* baal katwao */
    /* baal kaato */                 } else {
}                                        signal(mutex);       // kursi nahi, chala jaata hai
                                     }
```
`waiting` counter isliye rakhte hain kyunki semaphore ki value seedha padhna **portable/reliable** nahi hota.

## 5️⃣ Code: Python (threads + semaphores)

```python
# barber.py -- Sleeping Barber problem: semaphores (threading) ke saath
# Run: python3 barber.py
import threading, time

CHAIRS = 2                       # waiting room mein kursiyan
customers = threading.Semaphore(0)   # waiting customers ki ginti (0 = koi nahi: barber so jaata hai)
barber    = threading.Semaphore(0)   # barber ready hai (customer ko bulane ke liye)
mutex     = threading.Lock()         # 'waiting' variable ki protection
waiting   = 0
start     = time.time()
print_lock = threading.Lock()        # prints ek-doosre mein mix na hon
HAIRCUT   = 0.4                      # 0.4 sec = 4 "minute"

def log(msg):
    with print_lock:
        print(f"[t={time.time() - start:3.1f}s] {msg}", flush=True)

def barber_thread():
    global waiting
    while True:
        customers.acquire()          # koi customer nahi to SO JAO (block)
        with mutex:
            waiting -= 1             # ek customer ko kursi se bulaya
        barber.release()             # "aaiye, main ready hoon"
        log("Barber: baal kaat raha hai")
        time.sleep(HAIRCUT)          # haircut

def customer_thread(name):
    global waiting
    with mutex:
        if waiting < CHAIRS:         # kursi khaali hai?
            waiting += 1
            log(f"{name}: aaya, baith gaya (waiting = {waiting})")
            customers.release()      # barber ko jagao / bataao ek customer hai
        else:
            log(f"{name}: kursi nahi mili, CHALA GAYA")
            return
    barber.acquire()                 # barber ke bulane ka wait
    log(f"{name}: baal katwa raha hai")

threading.Thread(target=barber_thread, daemon=True).start()
for i, at in enumerate([0.0, 0.1, 0.2, 0.3, 0.45, 0.5], 1):
    time.sleep(max(0, at - (time.time() - start)))
    threading.Thread(target=customer_thread, args=(f"C{i}",)).start()
time.sleep(2.2)                      # sab khatam hone do
```

**Output (4 baar chalaya, har baar bilkul same):**
```
[t=0.0s] C1: aaya, baith gaya (waiting = 1)
[t=0.0s] Barber: baal kaat raha hai
[t=0.0s] C1: baal katwa raha hai
[t=0.1s] C2: aaya, baith gaya (waiting = 1)
[t=0.2s] C3: aaya, baith gaya (waiting = 2)
[t=0.3s] C4: kursi nahi mili, CHALA GAYA
[t=0.4s] Barber: baal kaat raha hai
[t=0.4s] C2: baal katwa raha hai
[t=0.5s] C5: aaya, baith gaya (waiting = 2)
[t=0.5s] C6: kursi nahi mili, CHALA GAYA
[t=0.8s] Barber: baal kaat raha hai
[t=0.8s] C3: baal katwa raha hai
[t=1.2s] Barber: baal kaat raha hai
[t=1.2s] C5: baal katwa raha hai
```
**Serve hue:** C1, C2, C3, C5. **Chale gaye:** C4, C6. *(Ye wahi scenario hai jo neeche numerical 5 mein haath se solve kiya hai, time scale 10 guna chhota.)*

(Pehle maine `log` mein print lock nahi lagaya tha, to ek run mein do threads ke prints ek line mein mix ho gaye. Lock lagane ke baad output hamesha clean aaya. Ye bhi ek chhota sa synchronization ka example hai 🙂)

## ❌ Common mistakes & confusions (5.12)

- **Customer ko kursi check aur `waiting++` ek saath (mutex ke andar) na karna** ⇒ do customers ek saath last kursi le lenge.
- **`waiting` counter ke bina semaphore value se decide karna** (unreliable).
- Barber ka "so jaana" **busy waiting nahi hai**, wo `wait(customers)` par **block** hota hai.

---

# 5.13 Classic problems ka comparison

| | **Producer-Consumer** | **Readers-Writers** | **Dining Philosophers** | **Sleeping Barber** |
|---|---|---|---|---|
| **Kya model karta hai** | Bounded buffer, data producer ↔ consumer | Shared data: kai readers, akela writer | Multiple resources, deadlock | Bounded waiting queue, sleep/wake |
| **Semaphores** | `mutex`, `empty` (N), `full` (0) | `rw_mutex`, `mutex`, `read_count` | `chopstick[5]` (+ `room` = 4) | `customers`, `barber`, `mutex`, `waiting` |
| **Mukhya khatra** | Galat `wait` order ⇒ **deadlock** | **Starvation** (writer ya reader) | **Deadlock**, starvation | Lost wakeup, race on `waiting` |
| **Concurrency** | Producer aur consumer parallel (buffer ke bahar) | **Readers parallel** | Non-adjacent philosophers parallel | Customer arrivals parallel |
| **Real-world** | Pipes, message queues, print spooler | Database, file system, cache | Multi-lock threads, DB transactions | Web server queue, call center |
| **Library support** | `BlockingQueue`, `queue.Queue` | `pthread_rwlock`, `ReentrantReadWriteLock` | Lock ordering rules | Thread pool + bounded queue |

---

# 🔢 Numericals aur Practice

### ✏️ Solved Example 1: Producer-Consumer semaphore values

**Q.** Buffer size **N = 8**. Shuru mein `empty = 8`, `full = 0`, `mutex = 1`. Producer ne **5 items** daale, consumer ne **2 items** nikaale. Semaphores ki values?

- Producer: har item par `wait(empty)` (−1), `signal(full)` (+1). 5 baar ⇒ `empty = 8 − 5 = 3`, `full = 0 + 5 = 5`.
- Consumer: har item par `wait(full)` (−1), `signal(empty)` (+1). 2 baar ⇒ `full = 5 − 2 = 3`, `empty = 3 + 2 = 5`.
- `mutex` har operation ke baad wapas **1**.
- **Final: `empty = 5`, `full = 3`, `mutex = 1`.** Check: `empty + full = 5 + 3 = 8 = N` ✅

### ✏️ Solved Example 2: Buffer full ho jaaye to?

**Q.** N = 5, ek producer, koi consumer nahi chal raha. Producer 6 items produce karna chahta hai. Kya hoga?

- Pehle 5 items: `empty` 5 → 0, `full` 0 → 5. ✅
- **6th item:** `wait(empty)` par **producer block** hota hai (value 0). Textbook (block/wakeup) implementation mein `empty = −1` (1 process waiting). POSIX `sem_getvalue` aksar 0 dikhata hai.
- **Producer tab tak atka rahega jab tak consumer ek item na nikaale** (`signal(empty)`).

### ✏️ Solved Example 3: Readers-Writers trace

(5.10 ke trace table mein diya hai: R1, R2 padhte hain, W1 block, R3 bhi padhta hai, W1 sirf tab chalta hai jab `read_count` 0 ho.)

**Order of access: R1, R2, R3 (concurrent) → W1 (last).** Writer starvation ka example.

### ✏️ Solved Example 4: Dining Philosophers: kitne philosophers ek saath kha sakte hain?

Har philosopher ko **2 chopsticks** chahiye aur n philosophers par n chopsticks hain.
- Max concurrent eaters = **⌊n / 2⌋**
- n = 5 ⇒ **2** (2 log 4 chopsticks use karte hain, 1 chopstick bachti hai)
- n = 6 ⇒ **3**, n = 7 ⇒ **3**, n = 8 ⇒ **4**, n = 9 ⇒ **4** ✅ (code se verify kiya)

**Room solution mein `room` semaphore ki initial value:** n − 1 = **4**.

### ✏️ Solved Example 5: Sleeping Barber timeline

**Q.** Haircut = **4 minute**. Waiting chairs = **2**. Customers C1..C6 aate hain **t = 0, 1, 2, 3, 4.5, 5** par. Kaun serve hoga, kaun chala jayega, barber ka timeline?

| Time | Event | Waiting room | Barber |
|---|---|---|---|
| 0 | **C1** aaya. Barber so raha tha, jaag gaya | khaali | C1 ke baal (0 se 4) |
| 1 | **C2** aaya, kursi khaali | **C2** | busy |
| 2 | **C3** aaya, kursi khaali | **C2, C3** | busy |
| 3 | **C4** aaya, **dono kursi bhari** | C2, C3 | busy ⇒ **C4 chala gaya** ❌ |
| 4 | Barber ne C1 ka kaam khatam kiya, **C2** ko bulaya | **C3** | C2 ke baal (4 se 8) |
| 4.5 | **C5** aaya, ek kursi khaali | **C3, C5** | busy |
| 5 | **C6** aaya, dono kursi bhari | C3, C5 | busy ⇒ **C6 chala gaya** ❌ |
| 8 | C2 khatam, **C3** ko bulaya | **C5** | C3 ke baal (8 se 12) |
| 12 | C3 khatam, **C5** ko bulaya | khaali | C5 ke baal (12 se 16) |

**Served: C1, C2, C3, C5 (4 customers). Lost: C4, C6 (2 customers).** Barber total busy = 16 min ✅ *(Python simulation se bhi verify kiya, aur thread program ne bhi yahi diya.)*

### 📝 Practice Problems

1. Buffer N = 10. Producer ne 14 items produce kiye, consumer ne 9 consume kiye. `empty`, `full`, `mutex` ki values?
2. N = 4, ek producer 5 baar produce karne ki koshish karta hai, consumer chal hi nahi raha. Kaun sa operation block hoga aur `empty`, `full` kya honge?
3. Readers-writers (readers preference): R1 aaya, phir W1, phir R2 aaya. R1 aur R2 dono abhi padh rahe hain, phir R1 gaya, phir R2 gaya. W1 ko kab mauka milega?
4. 9 philosophers aur 9 chopsticks. Ek saath maximum kitne kha sakte hain?
5. Dining philosophers ke "room" solution mein 5 philosophers aur 5 chopsticks hain. `room` semaphore ki value kya honi chahiye aur ye deadlock kaise rokta hai?
6. Haircut = 5 min, **1 waiting chair**, customers C1..C5 aate hain **t = 0, 2, 3, 6, 7** par. Kaun serve hoga, kaun chala jayega?
7. Producer-consumer mein agar **consumer ka order ulta** kar do (`wait(mutex)` pehle, phir `wait(full)`), to kab deadlock hoga?

### ✅ Answers

1. Buffer mein items = 14 − 9 = 5. **`empty = 10 − 5 = 5`, `full = 5`, `mutex = 1`.** (Check: 5 + 5 = 10 ✅)
2. Pehle 4 produce ho jaate hain (`empty` = 0, `full` = 4). **5th produce par `wait(empty)` block** hota hai. `empty = 0` (textbook mein −1), `full = 4`.
3. R1 pehla reader hai (`rw_mutex` lock), W1 `rw_mutex` par block, R2 seedha padhta hai (`read_count = 2`). R1 gaya (`read_count = 1`), R2 gaya (`read_count = 0` ⇒ `signal(rw_mutex)`). **W1 ko mauka R2 ke jaane ke baad milega.** Order: **R1, R2 (concurrent), phir W1.**
4. ⌊9 / 2⌋ = **4**
5. **`room = 4` (N − 1)**. Sirf 4 philosophers ek saath chopsticks maangte hain, to 5 chopsticks mein se kam se kam 1 free rahegi, aur kisi ek philosopher ko dono chopsticks mil jaati hain. **Circular wait nahi ban sakta**, isliye deadlock nahi.
6. C1: 0–5. C2 (t = 2): waiting chair par baith gaya. C3 (t = 3): chair bhari hai ⇒ **chala gaya**. t = 5: barber C2 ko bulata hai (5–10), chair khaali. C4 (t = 6): baith gaya. C5 (t = 7): chair bhari ⇒ **chala gaya**. t = 10: C4 (10–15). **Served: C1, C2, C4. Lost: C3, C5.** *(Simulation se verify.)*
7. Consumer `wait(mutex)` le leta hai aur **buffer khaali** hone par `wait(full)` par block hota hai (mutex uske paas). Producer ko `wait(mutex)` nahi milta (consumer ke paas), to wo item daal hi nahi paata ⇒ **DEADLOCK**. Ye tab hoga jab **buffer khaali** ho aur consumer pehle pahunche.

---

# 🎤 Interview Corner (Part B)

🔥 = very frequently asked   ⭐ = sometimes asked

**Q1 🔥 Producer-Consumer problem explain karo aur semaphore solution do.**
> "Producer data buffer mein daalta hai aur consumer nikaalta hai, buffer ki size fixed hai. Teen semaphores use karte hain: mutex ek se initial, buffer ka mutual exclusion ke liye. Empty N se initial, khaali slots ki ginti. Full zero se initial, bhare slots ki ginti. Producer pehle wait empty, phir wait mutex, item daalta hai, signal mutex, signal full. Consumer pehle wait full, phir wait mutex, item nikaalta hai, signal mutex, signal empty."

**Q2 🔥 Producer-Consumer mein `wait(mutex)` aur `wait(empty)` ka order badal diya to kya hoga?**
> "Deadlock ho sakta hai. Buffer full ho, producer mutex le lekar empty par wait kare, aur consumer ko buffer se item nikaalne ke liye mutex chahiye jo producer ke paas hai. Dono ek-doosre ka wait karte reh jaate hain. Isliye resource wale semaphore, yaani empty ya full, pehle wait karte hain aur mutex baad mein."

**Q3 🔥 Readers-Writers problem kya hai? First aur second variant mein fark?**
> "Shared data ko kai readers ek saath padh sakte hain, par writer ko akele access chahiye. First variant mein readers ko preference hai, writer starve ho sakta hai. Second variant mein writers ko preference hai, readers starve ho sakte hain. Teesra fair variant dono ke starvation se bachata hai."

**Q4 🔥 Readers-writers solution mein `read_count` aur `rw_mutex` ka role?**
> "read_count batata hai ki kitne readers padh rahe hain, aur uski update mutex se protect hoti hai. Pehla reader rw_mutex leta hai jisse writers ruk jaate hain, baaki readers seedha andar aa jaate hain. Aakhri reader rw_mutex chhodta hai jisse writer ko mauka milta hai."

**Q5 🔥 Dining Philosophers problem aur uska deadlock explain karo.**
> "Paanch philosophers aur paanch chopsticks hain, khaane ke liye dono taraf ki chopstick chahiye. Agar sab ek saath apni left chopstick utha lein to sab right ka wait karte reh jaate hain, circular wait ban jaata hai aur deadlock hota hai."

**Q6 🔥 Dining philosophers ke deadlock-free solutions batao.**
> "Zyada se zyada N minus 1 philosophers ko ek saath baithne do. Ya dono chopsticks ko atomically lo. Ya asymmetric order rakho, jaise odd pehle left aur even pehle right. Ya chopsticks ko number dekar hamesha chhota number pehle uthao, jise resource ordering kehte hain. Monitor-based solution mein philosopher tabhi khaata hai jab dono padosi nahi kha rahe."

**Q7 ⭐ Kya deadlock-free solution starvation-free bhi hota hai?**
> "Zaroori nahi. Deadlock-free solution mein bhi ek philosopher ko baar-baar mauka na milne ka chance reh sakta hai. Starvation hatane ke liye fairness, jaise FIFO queue ya aging, alag se chahiye."

**Q8 ⭐ Sleeping Barber problem kya hai aur kaun si semaphores use hoti hain?**
> "Ek barber, ek chair aur N waiting chairs hain. Customer nahi to barber sota hai. Customer aaye to jagata hai ya waiting mein baithta hai, aur kursi na ho to chala jaata hai. Customers aur barber semaphores zero se start hote hain, mutex waiting counter ko protect karta hai, aur waiting ek integer counter hai."

**Q9 🔥 Pipe ka producer-consumer se kya relation hai?**
> "Unix pipe ek kernel ka bounded buffer hai. Writer producer ki tarah likhta hai aur buffer full hone par block hota hai. Reader consumer ki tarah padhta hai aur buffer khaali hone par block hota hai. Linux mein default pipe capacity 64 KB hai."

**Q10 ⭐ Real code mein ye problems kaise solve karte hain? Library support?**
> "Producer-consumer ke liye BlockingQueue ya queue.Queue. Readers-writers ke liye pthread_rwlock ya ReentrantReadWriteLock. Dining philosophers jaisi multiple-lock situations mein lock ordering ka rule follow karte hain. Bounded queues ke liye thread pools."

**Q11 ⭐ Binary semaphore se producer-consumer solve ho sakta hai?**
> "Haan, par empty aur full counting semaphores se kaam saaf rehta hai, kyunki unhe N slots ki ginti rakhni hoti hai. Binary semaphores se karne par extra counters aur zyada complex logic lagta hai."

### 🪤 Cross-question traps

**Trap 1:** *"Producer-consumer mein sirf mutex kaafi nahi hai kya?"*
→ **Nahi.** Mutex sirf ek-ek karke access deta hai. Buffer full/empty hone par **kisi ko rukna** hai, uske liye **empty aur full counting semaphores** chahiye.

**Trap 2:** *"Readers-writers mein jab writer wait kar raha ho aur naya reader aaye to?"*
→ **First (readers preference) solution mein naya reader seedha padhne lagta hai**, writer ko aur wait karna padta hai. Isliye writer starvation hoti hai.

**Trap 3:** *"Dining philosophers mein chopsticks zyada hon to deadlock ho sakta hai?"*
→ **Pool model mein** (koi bhi chopstick koi bhi philosopher utha sakta hai): n philosophers, har ek ko 2 chopsticks chahiye. Agar kul chopsticks **R ≥ n + 1** hain, to deadlock **impossible** hai (worst case har ke paas 1 hai, phir bhi ek extra bachti hai jisse kisi ek ko dusri mil jaati hai). **Standard 5-chopstick adjacent wale version mein R = n = 5**, isliye deadlock possible hai. (Is formula ki detail Section 6 mein.)

**Trap 4:** *"Sleeping barber mein customer ke aate hi barber ko jagana kaise guarantee hota hai?"*
→ **`signal(customers)`** se. Agar barber `wait(customers)` par soya tha to jag jaata hai. Agar barber busy tha, to **semaphore ki value badh jaati hai** (signal yaad rehta hai), aur barber agla `wait(customers)` bina rukke paas kar leta hai. Isliye **lost wakeup nahi hota.**

---

# 📝 MCQ Practice (Part B)

**Q1.** Bounded buffer problem mein `empty` semaphore ki initial value?
(A) 0  (B) 1  (C) N (buffer size)  (D) N − 1
**Ans: (C)**: Shuru mein saare N slots khaali hain.

**Q2.** Bounded buffer mein `full` semaphore ki initial value?
(A) 0  (B) 1  (C) N  (D) −1
**Ans: (A)**: Shuru mein koi item nahi.

**Q3.** Producer-consumer mein producer ke liye sahi order kaun sa hai?
(A) wait(mutex), wait(empty)  (B) wait(empty), wait(mutex)  (C) signal(empty), wait(mutex)  (D) wait(full), wait(mutex)
**Ans: (B)**: Pehle resource semaphore, phir mutex. Ulta order deadlock deta hai.

**Q4.** N = 8 buffer. 5 items produce hue aur 2 consume. `empty` aur `full`?
(A) 3 aur 5  (B) 5 aur 3  (C) 8 aur 0  (D) 6 aur 2
**Ans: (B)**: empty = 8 − 5 + 2 = 5, full = 5 − 2 = 3.

**Q5.** Producer-consumer mein `mutex` kis liye hai?
(A) Buffer full check karne ke liye  (B) Buffer ke shared data ka mutual exclusion  (C) Items count karne ke liye  (D) Consumer ko block karne ke liye
**Ans: (B)**

**Q6.** Readers-writers (first problem) mein kis ko starvation ho sakta hai?
(A) Readers  (B) Writers  (C) Dono kabhi nahi  (D) Sirf pehle reader ko
**Ans: (B)**: Naye readers lagataar aate rahein to writer ka number nahi aata.

**Q7.** Readers-writers solution mein `rw_mutex` kaun leta hai?
(A) Har reader  (B) Sirf pehla reader aur har writer  (C) Sirf aakhri reader  (D) Koi nahi
**Ans: (B)**: Pehla reader writers ko rokta hai, aakhri reader chhodta hai. Writer har baar leta hai.

**Q8.** Dining Philosophers mein 5 philosophers ek saath kitne max kha sakte hain?
(A) 1  (B) 2  (C) 3  (D) 5
**Ans: (B)**: ⌊5 / 2⌋ = 2.

**Q9.** Naive dining philosophers solution mein deadlock kab hota hai?
(A) Jab sab ek saath apni left chopstick utha lein  (B) Jab koi nahi khata  (C) Jab sirf ek philosopher ho  (D) Kabhi nahi
**Ans: (A)**: Circular wait ban jaata hai.

**Q10.** Dining philosophers ka kaun sa solution deadlock-free **nahi** hai?
(A) Max N − 1 philosophers  (B) Resource ordering  (C) Sab pehle left chopstick uthayein  (D) Dono chopsticks atomically
**Ans: (C)**

**Q11.** Sleeping barber mein barber jab koi customer nahi ho to kya karta hai?
(A) Busy wait karta hai  (B) `wait(customers)` par block hokar so jaata hai  (C) Shop band kar deta hai  (D) Terminate ho jaata hai
**Ans: (B)**

**Q12.** Haircut 4 min, 2 waiting chairs. Customers t = 0, 1, 2, 3 par aate hain. Kitne chale jaayenge?
(A) 0  (B) 1  (C) 2  (D) 3
**Ans: (B)**: C1 barber chair par, C2 aur C3 waiting chairs par, **C4 (t = 3)** ko kursi nahi, chala gaya.

**Q13.** Unix pipe (`|`) kis classic problem ka example hai?
(A) Dining philosophers  (B) Readers-writers  (C) Producer-consumer  (D) Sleeping barber
**Ans: (C)**

---

# ⚡ Quick Revision Cheat-sheet (Part B)

- **Producer-Consumer:** semaphores **`mutex = 1`, `empty = N`, `full = 0`**. Producer: `wait(empty); wait(mutex); add; signal(mutex); signal(full)`. Consumer: `wait(full); wait(mutex); remove; signal(mutex); signal(empty)`. **`wait(mutex)` pehle likha to deadlock.** `empty + full = N`. Pipe = bounded buffer (64 KiB).
- **Readers-Writers:** `rw_mutex = 1`, `mutex = 1`, `read_count`. **Pehla reader `rw_mutex` leta hai, aakhri chhodta hai.** Readers saath, writer akela. **First = readers preference ⇒ writer starvation**, **second = writers preference ⇒ reader starvation**. `pthread_rwlock`, DB shared/exclusive locks.
- **Dining Philosophers:** 5 philosophers, 5 chopsticks, dono chahiye. **Naive (sab left pehle) ⇒ deadlock.** Solutions: **N−1 room**, **atomic pickup**, **asymmetric (odd/even)**, **resource ordering**, **monitor**. Max eaters = **⌊n/2⌋**. Deadlock-free ≠ starvation-free.
- **Sleeping Barber:** `customers = 0`, `barber = 0`, `mutex = 1`, `waiting` counter, CHAIRS = N. Barber `wait(customers)` par soata hai. Kursi nahi ⇒ customer chala jaata hai.
- **Numericals:** N = 8, 5 produce, 2 consume ⇒ `empty = 5`, `full = 3`. 6th produce on full N = 5 ⇒ producer block. 9 philosophers ⇒ max 4 eaters. Barber (4 min, 2 chairs, arrivals 0,1,2,3,4.5,5) ⇒ served C1 C2 C3 C5, lost C4 C6.
- **Seekh:** order of `wait` matter karta hai (deadlock), **resource ordering** deadlock tod deta hai, **starvation** alag problem hai (aging/fair queues).

---

## ✅ Section 5 (Process Synchronization) complete!

**Aapne ye cover kiya:** race condition, critical section aur uski 3 requirements, Peterson, TAS/CAS, mutex/spinlock, semaphores, monitors, aur 4 classic problems (Producer-Consumer, Readers-Writers, Dining Philosophers, Sleeping Barber) full code aur output ke saath.

## ➡️ Next: Section 6: Deadlocks (Part A)

**Deadlock ki definition, 4 necessary conditions (Coffman), Resource Allocation Graph (RAG) aur graph se deadlock detect karna, deadlock handling strategies (prevention, avoidance, detection and recovery, ostrich algorithm). Phir Part B mein Banker's Algorithm (safe state, safe sequence) ke fully solved numericals, aur deadlock vs starvation vs livelock.**

Ready ho to **"next"** bolo. 🚀
