# 📘 Operating Systems — Section 7: Inter-Process Communication (IPC)

> **Is section mein:**
> 7.1 IPC kya hai? Do models: **Shared Memory vs Message Passing**
> 7.2 **Pipes** (unnamed aur named/FIFO)
> 7.3 **Message Queues**
> 7.4 **Shared Memory**
> 7.5 **Sockets**
> 7.6 **Signals**
> 7.7 Sab mechanisms ka comparison, kab kya use karein
> 💻 Code: C (`pipe`, `dup2`, `mkfifo`, `mq_*`, `shm_open`/`mmap`, `socketpair`, `sigaction`), Python (TCP client-server)
>
> **Next section:** Section 8: Memory Management (Part A)

---

## 📑 Index

1. [7.1 IPC basics aur 2 models](#71-ipc-kya-hai)
2. [7.2 Pipes](#72-pipes)
3. [7.3 Message Queues](#73-message-queues)
4. [7.4 Shared Memory](#74-shared-memory)
5. [7.5 Sockets](#75-sockets)
6. [7.6 Signals](#76-signals)
7. [7.7 Comparison](#77-sab-ipc-mechanisms-ka-comparison)
8. [Numericals aur Practice](#-numericals-aur-practice)
9. [Linux commands](#-linux-commands-ipc)
10. [Interview Corner](#-interview-corner)
11. [MCQ Practice](#-mcq-practice)
12. [Quick Revision Cheat-sheet](#-quick-revision-cheat-sheet)

---

# 7.1 IPC kya hai?

## 1️⃣ Ye kya hai?

**Inter-Process Communication (IPC)** = wo mechanisms jinse **alag-alag processes ek-doosre ko data bhejte ya events batate hain.**

Processes do tarah ke hote hain:
- **Independent:** kisi aur process se na data share karta, na affect hota.
- **Cooperating:** doosre processes ko **affect kar sakta ya unse affect ho sakta** hai. Inhe **IPC** chahiye.

**Cooperation ke reasons:**
| Reason | Matlab |
|---|---|
| **Information sharing** | Kai processes ko ek hi data chahiye (jaise shared clipboard, file) |
| **Computation speedup** | Kaam ko hisson mein baant ke parallel chalana |
| **Modularity** | System ko alag-alag processes mein todna (jaise browser ke tabs) |
| **Convenience** | Ek user ek saath kai kaam kare (edit, print, compile) |

Process ka address space **alag aur protected** hota hai (Section 2), isliye ek process doosre ki memory seedha nahi padh sakta. OS ko **special channel** dena padta hai. Wahi IPC hai.

## 2️⃣ Analogy: Do alag kamron mein baithe log 🏠

Do log alag kamron (alag address spaces) mein hain. Baat karne ke tareeke:
- **Shared memory** = **dono ke kamre ke beech ek shared whiteboard.** Ek likhta hai, doosra padhta hai. Fast, par dono ko **tay karna padega kaun kab likhe** (synchronization).
- **Message passing** = **chitthi/phone call.** Ek bhejta hai, OS (post office) pahunchata hai. Aasan aur safe, par har baar **post office se guzarna** padta hai (slow).

## 3️⃣ Do fundamental models (⭐⭐⭐)

```
   SHARED MEMORY                              MESSAGE PASSING

   Process A         Process B                Process A         Process B
   +-------+         +-------+                +-------+         +-------+
   |       |         |       |                |       |         |       |
   +---+---+         +---+---+                +---+---+         +---+---+
       |   shared region   |                      | send(msg)       ^ receive(msg)
       +-----> [ SHARED ] <+                      v                 |
               [ MEMORY ]                      +--------------------------+
   ------------------------------- user        |  KERNEL (message queue)  |
   KERNEL: sirf setup (mapping)                +--------------------------+
```

| | **Shared Memory** | **Message Passing** |
|---|---|---|
| Kaise | Processes ek **common memory region** map karte hain, seedha read/write | OS ke through **send() / receive()** |
| **Speed** | **Fastest** (setup ke baad **kernel nahi chahiye**, copy nahi) | Slower (har message par **system call + data copy**: user → kernel → user) |
| Kernel involvement | Sirf **setup** par | **Har message** par |
| **Synchronization** | **Programmer ko khud** karni padti hai (race conditions!) | OS handle karta hai (send/receive hi sync hain) |
| Data size | Bada data aasani se | Chhote messages ke liye better |
| **Distributed (alag machines)** | ❌ Mushkil | ✅ Aasan (sockets) |
| Conflicts | Zyada dhyan chahiye | Kam |
| Examples | POSIX `shm_open`+`mmap`, System V `shmget` | **Pipes, message queues, sockets** |

## 4️⃣ Message passing ke design choices (textbook concepts)

| Choice | Options |
|---|---|
| **Naming** | **Direct:** receiver ka naam batao (`send(P, msg)`, `receive(Q, msg)`). **Indirect:** **mailbox/port** ke through (`send(A, msg)`, `receive(A, msg)`), kai processes ek mailbox share kar sakte hain |
| **Synchronization** | **Blocking (synchronous)** send: receiver ke lene tak ruko. **Non-blocking (asynchronous)** send: bhejke aage badho. Receive bhi blocking ya non-blocking. **Dono blocking = rendezvous** |
| **Buffering** (link ki capacity) | **Zero capacity** (koi buffer nahi, sender ruka rehta hai), **Bounded** (N messages), **Unbounded** (infinite queue) |

---

# 7.2 Pipes

## 🔹 A) Unnamed (Ordinary) Pipe

### 1️⃣ Ye kya hai?

**Pipe** = ek **kernel buffer** jisse ek process likhta hai aur doosra padhta hai. Ye **unidirectional (ek taraf)** hota hai (data ek hi direction mein behta hai). Shell ka **`|`** isi par bana hai.

`pipe(int fd[2])` do **file descriptors** deta hai:
- **`fd[0]` = READ end**
- **`fd[1]` = WRITE end**

### 2️⃣ Analogy: Paani ka pipe 🚰

Ek sira (write end) se paani daalo, doosre sire (read end) se niklega. Paani ek hi taraf behta hai. Pipe mein **pehle jo gaya wahi pehle nikla (FIFO)**.

### 3️⃣ Kyun zaroori hai?

Do related processes ko **sabse aasan** tareeke se data bhejna: `ls | wc -l`, `cat file | grep error | sort`. Har command ka **output agle ka input**.

### 4️⃣ Kaise kaam karta hai?

- Pipe **`fork()` se pehle** banao, taaki child ko dono fds **inherit** ho jayein. Isiliye ordinary pipe sirf **related processes** (parent-child, siblings) ke liye hai.
- **Do-tarfa chahiye to do pipes.**
- **Kernel buffer** ka size limited hai (Linux par default **64 KiB = 65536 bytes**). Buffer full ho to **writer block** hota hai. Khaali ho to **reader block** hota hai.
- **Unused ends zaroor band karo** (neeche rules).

**Pipe ke 3 important rules (⭐ interview):**

| Situation | Kya hota hai |
|---|---|
| **Saare write ends band** ho gaye aur reader `read()` kare | `read()` **0 return karta hai = EOF** |
| **Koi write end abhi bhi khula** hai (aur pipe khaali) | `read()` **block** hota hai, EOF nahi milta ⚠️ |
| **Saare read ends band**, writer `write()` kare | Writer ko **SIGPIPE** milta hai (default: process terminate), ya write `EPIPE` error deta hai |

### 5️⃣ Code 1: Parent likhta hai, child padhta hai

```c
/* pipe1.c -- Unnamed pipe: parent likhta hai, child padhta hai
   Compile: gcc pipe1.c -o pipe1                                */
#include <stdio.h>
#include <stdlib.h>
#include <string.h>
#include <unistd.h>
#include <sys/wait.h>

int main(void) {
    int fd[2];                                   /* fd[0] = READ end, fd[1] = WRITE end */
    if (pipe(fd) == -1) { perror("pipe"); exit(1); }
    printf("pipe() ke baad: read fd = %d, write fd = %d\n", fd[0], fd[1]);

    fflush(stdout);                              /* fork se pehle buffer khaali (warna child bhi print dohraayega) */
    pid_t pid = fork();                          /* fork ke baad dono processes ke paas dono fds hain */
    if (pid == 0) {                              /* CHILD: sirf padhega */
        close(fd[1]);                            /* write end band (zaroori: EOF ke liye) */
        char buf[100];
        ssize_t n = read(fd[0], buf, sizeof buf - 1);   /* data aane tak BLOCK */
        buf[n] = '\0';
        printf("CHILD  ne padha (%zd bytes): \"%s\"\n", n, buf);
        close(fd[0]);
        exit(0);
    }
    /* PARENT: sirf likhega */
    close(fd[0]);                                /* read end band */
    const char *msg = "Namaste child, main parent hoon";
    write(fd[1], msg, strlen(msg));
    close(fd[1]);                                /* write end band: reader ko EOF milega */
    wait(NULL);
    return 0;
}
```

**Output (test kiya hua):**
```
pipe() ke baad: read fd = 3, write fd = 4
CHILD  ne padha (31 bytes): "Namaste child, main parent hoon"
```
fds **3 aur 4** isliye, kyunki 0, 1, 2 (stdin, stdout, stderr) pehle se khule hain.

> 📝 **Honest note:** Pehle maine `fflush(stdout)` nahi likha tha, aur output mein `pipe() ke baad...` line **do baar** aayi (jab stdout pipe/file par ho, to fork buffer ki copy bhi child ko de deta hai). Ye wahi **printf + fork trap** hai jo Section 2.7 mein tha.

### 6️⃣ Code 2: Shell ka `ls | wc -l` khud banana (⭐ interview favourite)

```c
/* pipe2.c -- shell ka  `ls | wc -l`  khud implement karna (pipe + fork + dup2 + exec)
   Compile: gcc pipe2.c -o pipe2                                                    */
#include <stdio.h>
#include <stdlib.h>
#include <unistd.h>
#include <sys/wait.h>

int main(void) {
    int fd[2];
    pipe(fd);

    if (fork() == 0) {                           /* CHILD 1: ls  (producer) */
        dup2(fd[1], STDOUT_FILENO);              /* stdout ko pipe ke write end par laga do */
        close(fd[0]); close(fd[1]);              /* original fds ki ab zaroorat nahi */
        execlp("ls", "ls", "/etc", NULL);
        perror("exec ls"); exit(1);
    }
    if (fork() == 0) {                           /* CHILD 2: wc -l  (consumer) */
        dup2(fd[0], STDIN_FILENO);               /* stdin ko pipe ke read end par laga do */
        close(fd[0]); close(fd[1]);
        execlp("wc", "wc", "-l", NULL);
        perror("exec wc"); exit(1);
    }
    close(fd[0]); close(fd[1]);                  /* PARENT dono ends band kare (warna wc ko EOF nahi milega) */
    wait(NULL); wait(NULL);
    return 0;
}
```

**Output (test kiya hua):**
```
132
```
Shell se `ls /etc | wc -l` bhi **132** diya ✅.

**`dup2(old, new)` kya karta hai?** `new` fd ko `old` ki **copy** bana deta hai. `dup2(fd[1], 1)` ke baad **jo bhi stdout (fd 1) par likhega wo pipe mein jayega**. `exec` ke baad bhi fds same rehte hain, isliye `ls` ko pata bhi nahi ki uska output pipe mein ja raha hai. Yahi hai **shell pipelines ka raaz**.

```
 ls (stdout=fd1) ──►[ pipe fd[1] ═══ kernel buffer ═══ fd[0] ]──► wc (stdin=fd0)
```

### 7️⃣ Code 3: EOF ka trap (write end band na karna)

```c
#include <stdio.h>
#include <stdlib.h>
#include <string.h>
#include <unistd.h>
#include <sys/wait.h>
int main(int argc, char **argv) {
    int close_write = (argc > 1);                /* argument do to parent write end band karega */
    int fd[2]; pipe(fd);
    if (fork() == 0) {
        close(fd[1]);
        char buf[64]; ssize_t n; long total = 0;
        while ((n = read(fd[0], buf, sizeof buf)) > 0) total += n;   /* EOF (0) aane tak padho */
        printf("CHILD: EOF mila, total %ld bytes padhe\n", total);
        exit(0);
    }
    close(fd[0]);
    write(fd[1], "hello", 5);
    if (close_write) close(fd[1]);               /* sahi: write end band */
    wait(NULL);                                  /* write end khula raha to child kabhi EOF nahi dekhega */
    return 0;
}
```

| Run | Result (test kiya hua) |
|---|---|
| `./pipe_eof close` (write end band) | `CHILD: EOF mila, total 5 bytes padhe`, exit 0 ✅ |
| `./pipe_eof` (write end **band nahi kiya**) | **Kuch print nahi hua, `timeout` ne 3 sec baad maara** (exit 124). Child kabhi EOF nahi dekhta, parent child ka wait karta hai, **deadlock** ☠️ |

**Seekh:** **Jitne bhi process pipe ka write end pakde hain, sabko band karna zaroori hai**, tabhi reader ko EOF milega. Isiliye `pipe2.c` mein parent ne bhi dono ends band kiye.

### 8️⃣ Pipe ki capacity (test kiya)

Python se non-blocking write ko tab tak chalaya jab tak `EAGAIN` (pipe full) na aaye:
```
Bytes jo reader ke bina likhe ja sake: 65536 = 16 writes of 4096
```
**65536 bytes (64 KiB)** aur uske baad writer block hota (blocking mode mein). Ye hi **bounded buffer** hai (Section 5.9).

## 🔹 B) Named Pipe (FIFO)

### 1️⃣ Ye kya hai?

**FIFO** = pipe jise **file-system mein ek naam** milta hai (special file). Isliye **unrelated processes** bhi use kar sakte hain (jinke beech parent-child ka rishta nahi). `mkfifo()` se banta hai. Process khatam hone ke baad bhi **naam file-system mein rehta hai** (jab tak `unlink` na karo).

### 2️⃣ Analogy: Sarkaari daak-peti 📮

Ordinary pipe = ghar ke andar ka private paani ka pipe. FIFO = **gali ke kone par lagi daak-peti** jiska ek naam/pata hai. **Koi bhi** wahan letter daal sakta hai aur koi bhi **nikaal** sakta hai (agar usse pata ho).

### 3️⃣ Kaise kaam karta hai?

- `mkfifo("/tmp/demo_fifo", 0666)`: FIFO file banti hai.
- Ek process **`open(path, O_WRONLY)`**, doosra **`open(path, O_RDONLY)`**. **Open tab tak block** hota hai jab tak doosra sira bhi na khule.
- Phir normal `read()`/`write()`. Data **kernel buffer** se jaata hai, **disk par nahi likhta.**
- Half-duplex (ek time par ek direction). Do-tarfa chahiye to do FIFOs.

### 4️⃣ Code

```c
/* fifo.c -- Named pipe (FIFO): do ALAG processes file-system ke naam se baat karte hain
   Compile: gcc fifo.c -o fifo                                                            */
#include <stdio.h>
#include <stdlib.h>
#include <string.h>
#include <fcntl.h>
#include <unistd.h>
#include <sys/stat.h>
#include <sys/wait.h>

#define FIFO_PATH "/tmp/demo_fifo"

int main(void) {
    unlink(FIFO_PATH);
    if (mkfifo(FIFO_PATH, 0666) == -1) { perror("mkfifo"); exit(1); }   /* file-system mein ek special file banti hai */

    pid_t pid = fork();
    if (pid == 0) {                                       /* READER process */
        int fd = open(FIFO_PATH, O_RDONLY);               /* writer aane tak BLOCK */
        char buf[100];
        ssize_t n = read(fd, buf, sizeof buf - 1);
        buf[n] = '\0';
        printf("READER ne FIFO se padha: \"%s\"\n", buf);
        close(fd);
        exit(0);
    }
    /* WRITER process (parent) -- koi bhi doosra program bhi ho sakta tha */
    int fd = open(FIFO_PATH, O_WRONLY);                   /* reader aane tak BLOCK */
    const char *msg = "FIFO se salaam";
    write(fd, msg, strlen(msg));
    close(fd);
    wait(NULL);
    unlink(FIFO_PATH);                                    /* FIFO file hata do */
    return 0;
}
```

**Output (test kiya hua):** `READER ne FIFO se padha: "FIFO se salaam"`

**Shell se bhi FIFO:**
```bash
$ mkfifo /tmp/shfifo
$ ls -l /tmp/shfifo
prw-r--r-- 1 ... /tmp/shfifo         # pehla letter 'p' = pipe
$ cat /tmp/shfifo &                  # reader background mein
$ echo "hello via FIFO" > /tmp/shfifo
hello via FIFO                       # (test kiya hua)
```

### Unnamed pipe vs Named pipe (⭐)

| | **Unnamed (ordinary) pipe** | **Named pipe (FIFO)** |
|---|---|---|
| Naam | Nahi (sirf fds) | **File-system mein naam** |
| Banane ka call | `pipe()` | `mkfifo()` |
| Kaun use kar sakta hai | **Related processes** (fork se inherit) | **Koi bhi unrelated processes** |
| Lifetime | Process ke saath khatam | **Jab tak delete na karo** file-system mein rehta hai |
| Direction | Unidirectional | Unidirectional (half-duplex) |
| Example | `ls \| wc` | Do alag programs (logger aur reader) |

## ❌ Common mistakes & confusions (7.2)

- **"Pipe bidirectional hai"** ❌. Ordinary pipe **ek direction**. Do-tarfa ke liye **do pipes** (ya `socketpair`).
- **`fork()` ke baad pipe banana** ❌. **Pehle `pipe()`, phir `fork()`**, warna child ko fds nahi milenge.
- **Unused ends band na karna** ⇒ EOF nahi milta, **hang** (upar demo).
- **FIFO data disk par store karta hai** ❌. Sirf kernel buffer. File ka naam hi file-system mein hai.
- **Pipe message boundaries rakhta hai** ❌. Pipe **byte stream** hai (do `write()` ek `read()` mein mil sakte hain).

---

# 7.3 Message Queues

## 1️⃣ Ye kya hai?

**Message Queue** = **kernel ke andar messages ki queue.** Sender message queue mein **daalta** hai, receiver **nikaalta** hai. **Message boundaries safe** rehti hain (har message alag item). Messages ko **priority/type** mil sakta hai.

**Do APIs:** **POSIX** (`mq_open`, `mq_send`, `mq_receive`) aur **System V** (`msgget`, `msgsnd`, `msgrcv`).

## 2️⃣ Analogy: Post office ki sorting box 📬

Letters ek box mein jaate hain. Receiver kabhi bhi aake nikaal sakta hai (sender aur receiver **ek saath zinda hone ki zaroorat nahi**). **Urgent** letters pehle nikalte hain (priority).

## 3️⃣ Kyun zaroori hai? (Pipe se behtar kab?)

- **Asynchronous:** sender aur receiver alag time par chal sakte hain.
- **Message boundaries:** pipe mein bytes ka stream hota hai, MQ mein **poore messages**.
- **Priority** ya **type** se selective receive.
- Queue **kernel mein persistent** rehti hai (jab tak `mq_unlink`/`msgctl(IPC_RMID)` na ho).

## 4️⃣ Kaise kaam karta hai? (POSIX)

1. `mq_open(name, flags, mode, &attr)`: queue banao/kholo (`attr`: max messages, max message size).
2. `mq_send(mq, msg, len, priority)`: queue mein daalo.
3. `mq_receive(mq, buf, size, &priority)`: **sabse high priority** wala (same priority mein **sabse purana**) nikalta hai. Queue khaali ho to **block**.
4. `mq_close`, `mq_unlink`: band aur delete.

```c
/* mq.c -- POSIX message queue: mq_open / mq_send / mq_receive
   Compile: gcc mq.c -o mq -lrt                                            */
#include <stdio.h>
#include <stdlib.h>
#include <string.h>
#include <fcntl.h>
#include <mqueue.h>
#include <unistd.h>
#include <sys/wait.h>

#define QNAME "/demo_mq"

int main(void) {
    struct mq_attr attr = { .mq_flags = 0, .mq_maxmsg = 10, .mq_msgsize = 64, .mq_curmsgs = 0 };
    mq_unlink(QNAME);
    mqd_t mq = mq_open(QNAME, O_CREAT | O_RDWR, 0644, &attr);
    if (mq == (mqd_t)-1) { perror("mq_open"); return 1; }

    if (fork() == 0) {                                          /* CHILD: receiver */
        char buf[64]; unsigned prio;
        for (int i = 0; i < 3; i++) {
            ssize_t n = mq_receive(mq, buf, sizeof buf, &prio); /* sabse HIGH priority pehle */
            buf[n] = '\0';
            printf("RECEIVER ne liya: \"%s\" (priority %u)\n", buf, prio);
        }
        exit(0);
    }
    /* PARENT: sender -- 3 messages alag-alag priority ke saath */
    mq_send(mq, "pehla (low)",    12, 1);
    mq_send(mq, "doosra (HIGH)",  14, 9);
    mq_send(mq, "teesra (mid)",   13, 5);
    wait(NULL);
    mq_close(mq); mq_unlink(QNAME);
    return 0;
}
```

**Output (test kiya hua):**
```
RECEIVER ne liya: "doosra (HIGH)" (priority 9)
RECEIVER ne liya: "teesra (mid)" (priority 5)
RECEIVER ne liya: "pehla (low)" (priority 1)
```
**Bheje gaye order:** low (1), HIGH (9), mid (5). **Mile gaye order: 9, 5, 1** ⇒ **priority ke hisaab se**, bhejne ke order se nahi ✅.

*(Linux par compile mein `-lrt` lagana padta hai. Meri test machine par `/dev/mqueue` mounted nahi tha, phir bhi POSIX MQ chala.)*

### Pipe vs Message Queue

| | **Pipe** | **Message Queue** |
|---|---|---|
| Data | **Byte stream** | **Discrete messages** (boundaries) |
| Priority/type | ❌ | ✅ |
| Related processes zaroori? | Unnamed: haan | ❌ (naam/key se) |
| Dono ek saath zinda | Zaroori (data kernel buffer mein, process mare to pipe band) | Zaroori nahi (queue persist karti hai) |
| Direction | Ek taraf | Kisi bhi direction (kai senders/receivers) |

---

# 7.4 Shared Memory

## 1️⃣ Ye kya hai?

**Shared memory** = **ek memory region jo do ya zyada processes ke address spaces mein map** hota hai. Ek process jo likhta hai, doosra **turant** dekh leta hai. **Sabse tez IPC.**

## 2️⃣ Analogy: Shared whiteboard 📝 (dono kamron ke beech ki khidki par)

## 3️⃣ Kyun zaroori hai? Kaise kaam karta hai?

- Message passing mein har message par **system call + 2 copies** (sender → kernel → receiver). Shared memory mein **setup ke baad koi system call nahi, koi extra copy nahi**, process seedha memory padhta/likhta hai.
- **Setup kernel karta hai:** processes ke **page tables** mein ek hi physical frames ko map kar deta hai (Section 8–9).
- **Kaam ke steps (POSIX):**
  1. `shm_open(name, ...)`: shared memory object banao/kholo.
  2. `ftruncate(fd, size)`: size set karo.
  3. `mmap(..., MAP_SHARED, fd, 0)`: apne address space mein map karo.
  4. Normal pointer se **read/write**.
  5. `munmap`, `shm_unlink`: cleanup.
- (System V: `shmget`, `shmat`, `shmdt`, `shmctl`.)

> ⚠️ **Kernel synchronization nahi deta!** Do processes ek hi memory par likhein to **race condition** (Section 5). Isliye **semaphore/mutex** zaroori (process-shared).

```
  Process A (virtual)          PHYSICAL RAM            Process B (virtual)
   0x7f...1000 ───────────►  [ shared frame ] ◄───────── 0x7e...5000
   (alag virtual addresses, par ek hi physical memory)
```

## 4️⃣ Code 1: Shared memory + process-shared semaphore

```c
/* shm.c -- Shared memory (POSIX shm_open + mmap) + process-shared semaphore se sync
   Compile: gcc shm.c -o shm -lrt -pthread                                          */
#include <stdio.h>
#include <stdlib.h>
#include <string.h>
#include <fcntl.h>
#include <semaphore.h>
#include <sys/mman.h>
#include <sys/stat.h>
#include <unistd.h>
#include <sys/wait.h>

#define SHM_NAME "/demo_shm"

typedef struct {
    sem_t ready;            /* process-shared semaphore: writer "data tayyar hai" ka signal deta hai */
    int   counter;
    char  text[64];
} Shared;

int main(void) {
    shm_unlink(SHM_NAME);
    int fd = shm_open(SHM_NAME, O_CREAT | O_RDWR, 0644);    /* shared memory object banao */
    ftruncate(fd, sizeof(Shared));                          /* size set karo */
    Shared *sh = mmap(NULL, sizeof(Shared), PROT_READ | PROT_WRITE, MAP_SHARED, fd, 0);  /* apne address space mein map */
    sem_init(&sh->ready, 1 /* pshared = processes ke beech */, 0);

    if (fork() == 0) {                                      /* CHILD: reader */
        sem_wait(&sh->ready);                               /* writer ke signal ka wait */
        printf("CHILD  ne shared memory se padha: \"%s\", counter = %d\n", sh->text, sh->counter);
        sh->counter += 100;                                 /* child ne bhi badla, parent ko dikhega */
        munmap(sh, sizeof(Shared));
        exit(0);
    }
    /* PARENT: writer */
    strcpy(sh->text, "shared memory mein salaam");          /* seedha memory mein likha, koi system call nahi */
    sh->counter = 42;
    sem_post(&sh->ready);                                   /* "data tayyar" */
    wait(NULL);
    printf("PARENT ne dekha: child ke baad counter = %d\n", sh->counter);

    munmap(sh, sizeof(Shared)); close(fd); shm_unlink(SHM_NAME);
    return 0;
}
```

**Output (test kiya hua):**
```
CHILD  ne shared memory se padha: "shared memory mein salaam", counter = 42
PARENT ne dekha: child ke baad counter = 142
```
Child ne `counter` 42 se 142 kiya, **parent ne wahi badla hua value dekha** ⇒ memory sach mein shared hai ✅. Semaphore ne ensure kiya ki child **writer ke data likhne ke baad hi** padhe.

## 5️⃣ Code 2: Normal variable vs shared variable (fork ke baad)

```c
/* shm_vs_fork.c -- fork ke baad normal variable alag, MAP_SHARED variable share
   Compile: gcc shm_vs_fork.c -o shm_vs_fork                                     */
#include <stdio.h>
#include <sys/mman.h>
#include <unistd.h>
#include <sys/wait.h>
int main(void) {
    int normal = 1;
    int *shared = mmap(NULL, sizeof(int), PROT_READ | PROT_WRITE, MAP_SHARED | MAP_ANONYMOUS, -1, 0);
    *shared = 1;
    if (fork() == 0) { normal = 99; *shared = 99; _exit(0); }   /* child dono badalta hai */
    wait(NULL);
    printf("normal variable = %d (child ka change dikha? nahi)\n", normal);
    printf("shared variable = %d (child ka change dikha? haan)\n", *shared);
    return 0;
}
```

**Output (test kiya hua):**
```
normal variable = 1 (child ka change dikha? nahi)
shared variable = 99 (child ka change dikha? haan)
```
**Normal variable** ki fork ke baad **alag copy** (Section 2.7). **`MAP_SHARED`** wali memory **dono processes ke liye ek hi.**

## ❌ Common mistakes & confusions (7.3, 7.4)

- **"Shared memory mein OS synchronization deta hai"** ❌. Programmer ko **semaphore/mutex** lagana padta hai.
- **"Shared memory = threads ka heap"**: threads ek hi process mein by default memory share karte hain. **Shared memory IPC** alag **processes** ke liye hai.
- **Shared memory ko cleanup na karna** (`shm_unlink`) ⇒ system mein padi rehti hai (`/dev/shm`).
- **Message queue priority mein FIFO** ❌. Priority ke hisaab se nikalta hai (same priority mein FIFO).

---

# 7.5 Sockets

## 1️⃣ Ye kya hai?

**Socket** = communication ka **endpoint**. Do sockets ke beech **do-tarfa (bidirectional)** channel banta hai, **same machine** par ya **alag machines (network)** par. **Network IPC ka sabse aam tareeka** (web, chat, database connections sab sockets par).

**Socket types:**
| Type | Protocol | Matlab |
|---|---|---|
| **Stream socket** (`SOCK_STREAM`) | **TCP** | Reliable, ordered, connection-oriented byte stream |
| **Datagram socket** (`SOCK_DGRAM`) | **UDP** | Unreliable, connectionless, chhote packets |
| **Unix domain socket** (`AF_UNIX`) | local | **Same machine** par, network stack ke bina, fast |

Network socket ka address = **IP address + port number** (jaise `127.0.0.1:5055`). **Port** batata hai ki machine par kaun si application.

## 2️⃣ Analogy: Telephone call ☎️

**TCP** = phone call (pehle connect karo, dono taraf baat, sab kuch sahi order mein). **UDP** = SMS/postcard (bhej diya, pahunchega ya nahi pata nahi, jaldi).

## 3️⃣ Kaise kaam karta hai? Client-Server flow (⭐)

```
        SERVER                                CLIENT
   socket()   (socket banao)             socket()
   bind()     (IP:port se jodo)
   listen()   (connections ke liye taiyaar)
   accept()   ◄──────── connect() ──────── connect()   (3-way handshake)
      │                                       │
   recv() ◄───────────── data ────────────── send()
   send() ─────────────── data ───────────► recv()
      │                                       │
   close()                                 close()
```

**Server:** `socket → bind → listen → accept → recv/send → close`.
**Client:** `socket → connect → send/recv → close`.
`accept()` **naya socket** deta hai (us client ke liye), purana `listen` wala socket aur clients ke liye bacha rehta hai.

### TCP vs UDP (⭐)

| | **TCP** | **UDP** |
|---|---|---|
| Connection | **Connection-oriented** (handshake) | **Connectionless** |
| Reliability | Haan (retransmission, ordering, ack) | Nahi |
| Speed | Slower (overhead) | **Faster** |
| Boundaries | Byte stream | **Message (datagram) boundaries** |
| Use | Web (HTTP), email, file transfer | Video/voice streaming, DNS, gaming |

## 4️⃣ Code 1: `socketpair()` (related processes, do-tarfa, Unix domain)

```c
/* sockpair.c -- socketpair(): do-tarfa (bidirectional) IPC, related processes ke liye
   Compile: gcc sockpair.c -o sockpair                                             */
#include <stdio.h>
#include <stdlib.h>
#include <string.h>
#include <sys/socket.h>
#include <unistd.h>
#include <sys/wait.h>

int main(void) {
    int sv[2];
    socketpair(AF_UNIX, SOCK_STREAM, 0, sv);        /* sv[0] aur sv[1]: dono read AUR write kar sakte hain */

    if (fork() == 0) {                              /* CHILD */
        close(sv[0]);
        char buf[64];
        ssize_t n = read(sv[1], buf, sizeof buf - 1); buf[n] = '\0';
        printf("CHILD  ko mila  : \"%s\"\n", buf);
        write(sv[1], "pong", 4);                     /* usi socket se wapas jawab */
        exit(0);
    }
    close(sv[1]);
    write(sv[0], "ping", 4);
    char buf[128];
    ssize_t n = read(sv[0], buf, sizeof buf - 1); buf[n] = '\0';
    printf("PARENT ko jawab : \"%s\"\n", buf);
    wait(NULL);
    return 0;
}
```

**Output (test kiya hua):**
```
CHILD  ko mila  : "ping"
PARENT ko jawab : "pong"
```
Ek hi socket se **dono directions** mein baat hui (pipe mein do pipes lagte).

## 5️⃣ Code 2: TCP client-server (Python, localhost)

```python
# tcp_echo.py -- TCP client-server (localhost): server thread + client, socket API ka asli flow
import socket, threading

HOST, PORT = "127.0.0.1", 5055
ready = threading.Event()

def server():
    srv = socket.socket(socket.AF_INET, socket.SOCK_STREAM)    # TCP socket
    srv.setsockopt(socket.SOL_SOCKET, socket.SO_REUSEADDR, 1)
    srv.bind((HOST, PORT))                                     # 1. bind  : address do
    srv.listen(1)                                              # 2. listen: connections ka intezaar shuru
    ready.set()
    conn, addr = srv.accept()                                  # 3. accept: client aane tak BLOCK
    data = conn.recv(1024)                                     # 4. recv
    print(f"SERVER ne mila: {data.decode()!r} (client address {addr[0]})")
    conn.sendall(b"echo: " + data)                             # 5. send
    conn.close(); srv.close()

t = threading.Thread(target=server); t.start()
ready.wait()

cli = socket.socket(socket.AF_INET, socket.SOCK_STREAM)
cli.connect((HOST, PORT))                                      # client: connect
cli.sendall(b"hello server")
print("CLIENT ko jawab mila:", cli.recv(1024).decode())
cli.close(); t.join()
```

**Output (test kiya hua):**
```
SERVER ne mila: 'hello server' (client address 127.0.0.1)
CLIENT ko jawab mila: echo: hello server
```

## ❌ Common mistakes & confusions (7.5)

- **"Socket sirf network ke liye hai"** ❌. **Unix domain sockets** same machine par IPC ke liye hain.
- **Server `connect()` karta hai** ❌. Server `bind/listen/accept`, client `connect`.
- **`accept()` wahi socket deta hai jo `listen` ne kiya** ❌. `accept()` **naya connected socket** return karta hai.
- **UDP reliable hai** ❌.
- **TCP mein message boundaries milti hain** ❌. Stream hai, ek `recv()` mein do `send()` ka data ya aadha data aa sakta hai.

---

# 7.6 Signals

## 1️⃣ Ye kya hai?

**Signal** = **chhota software notification** jo kernel ya koi process kisi **process ko bhejta hai** ("kuch hua hai"). Ye **IPC ka sabse light** form hai, par **data nahi** le jaata (sirf signal number). Section 1.5 ke **interrupt** ka **user-level** roop samjho.

## 2️⃣ Analogy: Doorbell ya WhatsApp ping 🔔

Bell ki awaaz mein "kaun hai" ya "kitna" nahi hota, sirf **"koi aaya hai"**. Aap tay karte ho ki kya karna hai: darwaza kholo (handler), ignore karo, ya default tareeke se react karo.

## 3️⃣ Kaise kaam karta hai?

**Signal kab/kaun bhejta hai:**
- **Kernel:** hardware exception par (SIGSEGV = invalid memory, SIGFPE = divide by zero), timer par (SIGALRM), child khatam hone par (SIGCHLD).
- **User (keyboard):** **Ctrl+C = SIGINT**, **Ctrl+Z = SIGTSTP**, **Ctrl+\ = SIGQUIT**.
- **Process se process:** `kill(pid, sig)`, shell command `kill`.

**Process signal aane par 3 mein se ek karta hai:**
1. **Default action** (zyadatar: terminate, kuch: ignore, stop, continue, core dump).
2. **Ignore** karo (`SIG_IGN`).
3. **Handler** chalao (apna function, `signal()` ya behtar **`sigaction()`**).

> ⚠️ **Do signals kabhi catch/ignore nahi ho sakte: SIGKILL (9) aur SIGSTOP (19).** Taaki OS/admin hamesha process ko maar/rok sake.

### Common signals (Linux x86 par numbers; ek line mein mat ratto, concept yaad rakho)

| Signal | No. | Kab/Kaise | Default action |
|---|---|---|---|
| **SIGHUP** | 1 | Terminal band hua | Terminate |
| **SIGINT** | 2 | **Ctrl+C** | Terminate |
| **SIGQUIT** | 3 | Ctrl+\ | Terminate + core dump |
| **SIGKILL** | 9 | `kill -9` | **Terminate (catch nahi ho sakta)** |
| **SIGUSR1 / SIGUSR2** | 10 / 12 | User-defined | Terminate |
| **SIGSEGV** | 11 | Invalid memory access | Terminate + core dump |
| **SIGPIPE** | 13 | Band pipe/socket par write | Terminate |
| **SIGALRM** | 14 | `alarm()` timer khatam | Terminate |
| **SIGTERM** | 15 | `kill` (default), **graceful** request | Terminate |
| **SIGCHLD** | 17 | Child khatam/stop hua | **Ignore** |
| **SIGCONT** | 18 | Stopped process ko resume | Continue |
| **SIGSTOP** | 19 | Process ko rok do | **Stop (catch nahi ho sakta)** |
| **SIGTSTP** | 20 | **Ctrl+Z** | Stop |

*(Ye numbers maine Python ke `signal` module se verify kiye. Alag architectures par kuch numbers alag ho sakte hain, isliye **naam** yaad rakho.)*

**Signal handler ke rules (⭐):**
- Handler **chhota** rakho, aur sirf **async-signal-safe** functions (jaise `write`, `_exit`) call karo. `printf`/`malloc` handler mein **unsafe** (kisi bhi waqt interrupt hone par data corrupt ho sakta hai).
- Handler ke sath share hone wale variable **`volatile sig_atomic_t`** rakho.
- Signal **queue nahi hote (standard signals)**: ek hi type ke kai signals ek saath aaye to **ek hi** mil sakta hai.

## 4️⃣ Code 1: Signals bhejna, handle karna, SIGKILL catch na hona

```c
/* sig.c -- Signals: sigaction se handler, kill() se bhejna, SIGKILL catch nahi hota
   Compile: gcc sig.c -o sig                                                       */
#include <stdio.h>
#include <stdlib.h>
#include <string.h>
#include <signal.h>
#include <unistd.h>
#include <errno.h>
#include <sys/wait.h>

volatile sig_atomic_t usr1_count = 0, got_term = 0;

void on_usr1(int sig) { usr1_count++; }                  /* handler chhota rakho: sirf flag/counter */
void on_term(int sig) { got_term = 1; }

int main(void) {
    printf("Signal numbers (Linux): SIGINT=%d SIGKILL=%d SIGUSR1=%d SIGALRM=%d SIGTERM=%d SIGCHLD=%d SIGSTOP=%d\n",
           SIGINT, SIGKILL, SIGUSR1, SIGALRM, SIGTERM, SIGCHLD, SIGSTOP);

    /* SIGKILL ke liye handler lagane ki koshish */
    struct sigaction sa; memset(&sa, 0, sizeof sa); sa.sa_handler = on_usr1;
    if (sigaction(SIGKILL, &sa, NULL) == -1)
        printf("sigaction(SIGKILL) fail: %s  (SIGKILL aur SIGSTOP catch/ignore nahi ho sakte)\n", strerror(errno));
    fflush(stdout);

    pid_t pid = fork();
    if (pid == 0) {                                      /* CHILD: signals ka intezaar */
        struct sigaction a; memset(&a, 0, sizeof a);
        a.sa_handler = on_usr1; sigaction(SIGUSR1, &a, NULL);   /* SIGUSR1 ka handler */
        a.sa_handler = on_term; sigaction(SIGTERM, &a, NULL);   /* SIGTERM ka handler (graceful) */
        while (!got_term) pause();                       /* signal aane tak so jao */
        printf("CHILD: SIGUSR1 %d baar mila, SIGTERM mila, saaf-safai karke exit\n", (int)usr1_count);
        exit(7);
    }
    sleep(1);                                            /* child ko handler lagane do */
    kill(pid, SIGUSR1); sleep(1);                        /* parent signal bhejta hai */
    kill(pid, SIGUSR1); sleep(1);
    kill(pid, SIGTERM);                                  /* ab terminate karne ko bolo */
    int status; waitpid(pid, &status, 0);
    if (WIFEXITED(status)) printf("PARENT: child normal exit hua, status = %d\n", WEXITSTATUS(status));

    /* ab ek child jo kuch handle nahi karta: default action se SIGTERM par marega */
    pid = fork();
    if (pid == 0) { pause(); exit(0); }
    sleep(1); kill(pid, SIGTERM); waitpid(pid, &status, 0);
    if (WIFSIGNALED(status)) printf("PARENT: doosra child signal %d (SIGTERM) se mara (default action)\n", WTERMSIG(status));
    return 0;
}
```

**Output (test kiya hua):**
```
Signal numbers (Linux): SIGINT=2 SIGKILL=9 SIGUSR1=10 SIGALRM=14 SIGTERM=15 SIGCHLD=17 SIGSTOP=19
sigaction(SIGKILL) fail: Invalid argument  (SIGKILL aur SIGSTOP catch/ignore nahi ho sakte)
CHILD: SIGUSR1 2 baar mila, SIGTERM mila, saaf-safai karke exit
PARENT: child normal exit hua, status = 7
PARENT: doosra child signal 15 (SIGTERM) se mara (default action)
```

**Samajh:**
- `sigaction(SIGKILL)` **fail** hua (`Invalid argument`) ⇒ SIGKILL par handler lag hi nahi sakta ✅
- Pehle child ne **handler** lagaya, to SIGUSR1 par **2 baar counter badha** aur SIGTERM par **gracefully exit(7)** kiya (cleanup ka mauka).
- Doosre child ne **handler nahi lagaya**, to SIGTERM par **default action** (terminate) hua, aur parent ko `WIFSIGNALED` mila.

*(Ek chhoti kamzori: `while (!got_term) pause();` mein check aur pause ke beech signal aa jaye to wo "lost" ho sakta hai. Production mein **`sigsuspend()`** use hota hai, jo race-free hai.)*

## 5️⃣ Code 2: `alarm()` aur SIGALRM

```c
#include <stdio.h>
#include <signal.h>
#include <unistd.h>
volatile sig_atomic_t fired = 0;
void on_alarm(int s) { fired = 1; }
int main(void) {
    signal(SIGALRM, on_alarm);
    alarm(2);                                  /* 2 second baad kernel SIGALRM bhejega */
    printf("alarm(2) laga diya, pause() mein so raha hoon...\n"); fflush(stdout);
    pause();                                   /* signal aane tak */
    printf("SIGALRM mila (fired = %d)\n", (int)fired);
    return 0;
}
```
**Output (test kiya hua):** `alarm(2) laga diya, pause() mein so raha hoon...`, phir ~2 sec baad `SIGALRM mila (fired = 1)` (poora run **2.002 sec**).

## 6️⃣ Shell mein signals

```bash
$ bash -c 'trap "echo SIGINT pakda gaya" INT; kill -INT $$; echo "script chalti rahi"'
SIGINT pakda gaya
script chalti rahi                       # (test kiya hua: trap ne SIGINT ko handle kar liya)

$ sleep 30 & kill -9 $!; wait $!; echo $?     # SIGKILL
137                                      # 128 + 9
$ sleep 30 & kill $!;  wait $!; echo $?       # SIGTERM (default kill)
143                                      # 128 + 15
```

## ❌ Common mistakes & confusions (7.6)

- **"SIGKILL ko handle kar sakte hain"** ❌ (aur SIGSTOP bhi nahi).
- **"Signal mein data bhej sakte hain"** ❌ Standard signals sirf **number** le jaate hain. (Real-time signals `sigqueue` se ek value le ja sakte hain, rarely poochha jaata hai.)
- **Signal handler mein `printf`/`malloc`** ❌ (async-signal-unsafe).
- **Signal = interrupt** ❌. **Interrupt CPU level** (hardware), **signal OS level** (process ko notification). Interrupt kernel handle karta hai, **signal process ko deliver** hota hai.
- **`kill` command sirf maarta hai** ❌. `kill` ka matlab "signal bhejna" hai (jaise `kill -USR1`, `kill -STOP`, `kill -CONT`).

---

# 7.7 Sab IPC mechanisms ka comparison

| Mechanism | Direction | Related processes zaroori? | Speed | Data type | Kernel har baar? | Persistence | Sync | Use |
|---|---|---|---|---|---|---|---|---|
| **Unnamed pipe** | Ek taraf | **Haan** | Medium | Byte stream | Haan | Process ke saath | Built-in (block) | Shell pipelines, parent-child |
| **Named pipe (FIFO)** | Ek taraf | Nahi | Medium | Byte stream | Haan | File-system mein naam | Built-in | Unrelated processes, logging |
| **Message queue** | Kai | Nahi | Medium | **Messages** (priority) | Haan | Jab tak delete na ho | Built-in | Async tasks, priority msgs |
| **Shared memory** | Kai | Nahi | **Fastest** | Kuch bhi (raw memory) | **Nahi** (setup ke baad) | Jab tak unlink na ho | **Khud karo** | Bada data, high performance |
| **Socket** | **Do-tarfa** | Nahi | Medium/slow (network) | Stream/datagram | Haan | Connection tak | Built-in | **Network**, client-server |
| **Signal** | Ek taraf | Nahi (PID chahiye) | Fast | **Sirf signal number** | Haan | Nahi | N/A | Events/notification (terminate, reload) |

**Kab kya?**

| Zaroorat | Choose |
|---|---|
| Parent-child ke beech simple data, shell jaisa | **Unnamed pipe** |
| Do alag programs ke beech simple stream | **FIFO** |
| Messages alag-alag, priority, async | **Message queue** |
| **Bahut bada data, speed zaroori** | **Shared memory** (+ semaphore) |
| **Alag machines** par, ya client-server | **Sockets** |
| Sirf kisi event ki khabar (stop, reload config, timer) | **Signals** |

---

# 🔢 Numericals aur Practice

### ✏️ Solved Example 1: Pipe capacity

Linux par pipe ki capacity **65536 bytes** (maine measure ki). Writer **4096-byte** ke blocks likhta hai, **koi reader nahi**. Kitne writes complete honge, aur kab block hoga?
- 65536 / 4096 = **16 writes** poore honge.
- **17th write block** ho jaayega (pipe full) jab tak koi reader data na padhe.

### ✏️ Solved Example 2: File descriptor numbers

Naya process (fds 0, 1, 2 khule hain). `pipe(fd)` ke baad `fd[0]` aur `fd[1]`?
- Sabse chhote free fds milte hain: **`fd[0] = 3`, `fd[1] = 4`** ✅ (test kiya).
- `dup2(fd[1], 1)` ke baad **fd 1 (stdout) ab pipe ka write end** hai.

### ✏️ Solved Example 3: Message queue priority order

Messages ek-ek karke bheje: **A (prio 3), B (prio 7), C (prio 7), D (prio 1)**. Receive order?
- Sabse high priority pehle: **7 wale**: B aur C. **Same priority mein FIFO**: **B phir C**.
- Phir **3**: A. Phir **1**: D.
- **Order: B, C, A, D** ✅ *(pichle code ki tarah: priority 9, 5, 1 ke order mein mile the.)*

### ✏️ Solved Example 4: Copy cost (message passing vs shared memory)

**1000 messages**, har ek **4 KB**. Message passing mein har message **2 baar copy** hota hai (sender ke user space se kernel mein, kernel se receiver ke user space mein).
- Total copied = 1000 × 4 KB × 2 = **8000 KB (≈ 7.8 MB)**
- **Shared memory:** setup ke baad data **seedha** share hota hai, **koi kernel copy nahi** (sirf sender ka likhna aur receiver ka padhna). Isliye bade data ke liye shared memory fast hai.

### ✏️ Solved Example 5: Exit status

- Process **SIGKILL** se mara: shell mein `$?` = **128 + 9 = 137** ✅ (test kiya)
- **SIGTERM** se: **128 + 15 = 143** ✅ (test kiya)
- **SIGSEGV** se (segmentation fault): **128 + 11 = 139** (Section 1.3 ke demo mein bhi 139 aaya tha)

### 📝 Practice Problems

1. `ls | grep a | wc -l` mein kitne **pipes** aur kitne **processes** (shell ko chhodkar) bante hain?
2. Ek writer 10 KB ka data pipe mein likh raha hai aur reader abhi shuru nahi hua. Pipe ki capacity 64 KiB hai. Kya writer block hoga?
3. Messages bheje: **P (prio 2), Q (prio 9), R (prio 2), S (prio 5)** (isi order mein). Receive order?
4. Parent ne child ke liye pipe banaya, data likha, par **write end band nahi kiya**. Child `while (read(...) > 0)` chala raha hai. Kya hoga?
5. TCP server ke liye socket calls ka sahi order likho. Client ke liye?
6. Process ko **SIGSTOP** bheja gaya. Kya wo handler se isse catch kar sakta hai? Phir wo kaise resume hoga?
7. 500 messages, har ek 2 KB. Message passing mein kul kitna data copy hoga? Shared memory mein?

### ✅ Answers

1. **2 pipes**, **3 processes** (ls, grep, wc).
2. **Nahi.** 10 KB < 64 KiB, to sab data pipe mein jaa sakta hai bina block hue.
3. Prio 9 pehle: **Q**. Phir 5: **S**. Phir 2 wale FIFO: **P, R**. **Order: Q, S, P, R.**
4. Child ko kabhi **EOF nahi milega** (kyunki write end khula hai, parent ke paas), child `read` par **block** rahega. Agar parent `wait()` kar raha hai to **deadlock** (test kiya, 3 sec timeout).
5. Server: **socket → bind → listen → accept → recv/send → close**. Client: **socket → connect → send/recv → close**.
6. **Nahi**, SIGSTOP catch nahi ho sakta. Resume karne ke liye **SIGCONT** bhejna padta hai.
7. Message passing: 500 × 2 KB × 2 = **2000 KB (~1.95 MB)**. Shared memory mein **~0 extra kernel copies**.

---

# 🐧 Linux commands (IPC)

| Command | Kya karta hai |
|---|---|
| `ls \| wc -l`, `cat f \| grep x` | Pipes (shell `\|`) |
| `mkfifo /tmp/f` | Named pipe banao. `ls -l` mein type **`p`** |
| `ipcs` | System V IPC (shared memory, message queues, semaphores) ki list. `ipcs -m` / `-q` / `-s` |
| `ipcrm -m <id>` / `-q <id>` | System V IPC object delete |
| `ls /dev/shm` | POSIX shared memory aur named semaphores (files ki tarah dikhte hain) |
| `kill -l` | Saare signals ki list |
| `kill -USR1 <pid>`, `kill -STOP/-CONT <pid>` | Signal bhejo |
| `trap 'cmd' INT TERM` | Shell script mein signal handle karo |
| `nc -l 5000` / `nc localhost 5000` | Simple TCP server/client (netcat; version ke hisaab se `-l -p 5000` bhi) |
| `ss -tlnp` | Listening TCP sockets aur unke processes |

---

# 🎤 Interview Corner

🔥 = very frequently asked   ⭐ = sometimes asked

**Q1 🔥 IPC kya hai aur kyun zaroori hai?**
> "IPC wo mechanisms hain jinse alag processes ek-doosre ko data bhejte ya events batate hain. Har process ka address space alag aur protected hota hai, isliye cooperating processes ko information sharing, speedup, modularity aur convenience ke liye OS ke diye hue channel chahiye."

**Q2 🔥 IPC ke do models batao aur compare karo.**
> "Shared memory aur message passing. Shared memory mein processes ek common region map karte hain, seedha read-write karte hain, ye fastest hai kyunki setup ke baad kernel nahi chahiye, par synchronization programmer ko karni padti hai. Message passing mein send aur receive OS ke through hota hai, synchronization built-in hai, distributed systems mein bhi chalta hai, par har message par system call aur copying ka overhead hota hai."

**Q3 🔥 Pipe kya hai? Unnamed aur named pipe mein fark?**
> "Pipe kernel ka buffer hai jisse ek process likhta hai aur doosra padhta hai, unidirectional. Unnamed pipe pipe() se banta hai, sirf related processes ke liye, process ke saath khatam hota hai. Named pipe ya FIFO mkfifo() se banta hai, file-system mein naam hota hai, isliye unrelated processes bhi use kar sakte hain."

**Q4 🔥 Pipe mein unused ends kyun band karte hain?**
> "Reader ko EOF tab milta hai jab saare write ends band ho jayein. Agar koi process write end khula rakhe to reader block hota rehta hai. Aur agar saare read ends band hon aur writer likhe to use SIGPIPE milta hai."

**Q5 🔥 Shell mein `ls | wc` kaise kaam karta hai?**
> "Shell pipe banata hai, do child fork karta hai. Pehle child mein dup2 se stdout ko pipe ke write end par laga ke ls exec karta hai. Doosre child mein stdin ko pipe ke read end par laga ke wc exec karta hai. Parent dono ends band karta hai taaki wc ko EOF mile."

**Q6 🔥 Message queue aur pipe mein fark?**
> "Pipe byte stream hai, message queue mein discrete messages hote hain jinki boundaries safe rehti hain. Message queue mein priority ya type ho sakta hai, aur sender-receiver ko ek saath zinda hone ki zaroorat nahi, jabki pipe process ke saath khatam ho jaata hai."

**Q7 🔥 Sabse tez IPC kaun sa hai aur kyun? Uski problem?**
> "Shared memory, kyunki setup ke baad data seedha memory ke through jaata hai, koi system call ya extra copy nahi. Problem ye hai ki synchronization OS nahi deta, race conditions se bachne ke liye semaphore ya mutex programmer ko lagane padte hain."

**Q8 🔥 Signal kya hai? SIGKILL aur SIGTERM mein fark?**
> "Signal ek chhota software notification hai jo kernel ya koi process kisi process ko bhejta hai. SIGTERM graceful request hai, process isko catch karke cleanup kar sakta hai. SIGKILL ko catch ya ignore nahi kiya ja sakta, kernel turant process ko maarta hai. SIGSTOP bhi catch nahi hota."

**Q9 ⭐ Socket kya hai? Client-server ke steps?**
> "Socket communication ka endpoint hai, same machine par ya network par. Server socket, bind, listen, accept karta hai. Client socket aur connect karta hai. Phir dono send aur recv se data bhejte hain aur close karte hain. TCP reliable stream deta hai, UDP unreliable datagrams."

**Q10 ⭐ Do unrelated processes kaise communicate kar sakte hain?**
> "Named pipe, message queue, shared memory ko naam se open karke, sockets, ya file ke through. Unnamed pipe nahi chalega kyunki wo fork se inherit hota hai."

**Q11 ⭐ Signal handler mein kya dhyan rakhna chahiye?**
> "Handler chhota rakho, sirf async-signal-safe functions use karo jaise write, printf ya malloc nahi, aur share hone wale variables ko volatile sig_atomic_t rakho. Standard signals queue nahi hote, to ek type ke kai signals ek ho sakte hain."

**Q12 ⭐ Direct aur indirect communication, blocking aur non-blocking send?**
> "Direct mein sender receiver ka naam deta hai, indirect mein mailbox ya port ke through. Blocking send mein sender receive hone tak ruka rehta hai, non-blocking mein bhejkar aage badh jaata hai. Dono blocking ho to rendezvous kehte hain."

### 🪤 Cross-question traps

**Trap 1:** *"Pipe do-tarfa hota hai na?"*
→ **Nahi.** Ordinary pipe unidirectional hai. Do-tarfa ke liye **do pipes** ya **socketpair**.

**Trap 2:** *"Shared memory mein OS sab sambhal leta hai, to sync ki zaroorat nahi?"*
→ **Galat.** OS sirf memory map karta hai. Do processes ek saath likhein to **race condition**. Semaphore/mutex chahiye.

**Trap 3:** *"fork ke baad pipe() bana lein to?"*
→ Child ko wo pipe **mile hi nahi**. **Pehle pipe(), phir fork().**

**Trap 4:** *"Signal se data bhej sakte hain?"*
→ Standard signals mein **sirf signal number**. Data ke liye pipe, message queue, shared memory.

**Trap 5:** *"SIGKILL ke liye handler likh ke cleanup kar lenge."*
→ **Nahi.** SIGKILL aur SIGSTOP catch/ignore nahi hote. Cleanup ke liye **SIGTERM** use karo.

---

# 📝 MCQ Practice

**Q1.** Sabse tez IPC mechanism?
(A) Pipe  (B) Message queue  (C) Shared memory  (D) Socket
**Ans: (C)**: Setup ke baad kernel involvement aur copy nahi.

**Q2.** `pipe(fd)` call ke baad `fd[0]` kya hai?
(A) Write end  (B) Read end  (C) Process ID  (D) Error code
**Ans: (B)**

**Q3.** Unnamed pipe kin processes ke beech use ho sakta hai?
(A) Koi bhi unrelated  (B) Related processes (fork se inherit)  (C) Alag machines  (D) Sirf threads
**Ans: (B)**

**Q4.** Named pipe (FIFO) kaise banta hai?
(A) `pipe()`  (B) `mkfifo()`  (C) `socket()`  (D) `shmget()`
**Ans: (B)**

**Q5.** Pipe ka reader tab tak EOF nahi dekhta jab tak:
(A) Reader read end band na kare  (B) Saare write ends band na ho jayein  (C) Pipe full na ho  (D) Process terminate na ho
**Ans: (B)**

**Q6.** Pipe ke saare read ends band hain aur writer write karta hai. Kya milta hai?
(A) EOF  (B) SIGPIPE  (C) SIGCHLD  (D) Kuch nahi
**Ans: (B)**

**Q7.** Kaun sa signal catch ya ignore nahi ho sakta?
(A) SIGINT  (B) SIGTERM  (C) SIGKILL  (D) SIGUSR1
**Ans: (C)**: (SIGSTOP bhi.)

**Q8.** Ctrl+C se kaun sa signal jaata hai?
(A) SIGTERM  (B) SIGKILL  (C) SIGINT  (D) SIGTSTP
**Ans: (C)**

**Q9.** Message passing aur shared memory mein fark: kaun si sahi hai?
(A) Message passing mein har message ke liye kernel chahiye  (B) Shared memory mein OS sync karta hai  (C) Message passing sirf ek machine par chalta hai  (D) Shared memory distributed systems ke liye best hai
**Ans: (A)**

**Q10.** TCP server ke liye sahi order?
(A) socket, connect, listen, accept  (B) socket, bind, listen, accept  (C) bind, socket, accept, listen  (D) socket, accept, bind, listen
**Ans: (B)**

**Q11.** Kaun sa IPC message boundaries preserve karta hai?
(A) Pipe  (B) FIFO  (C) Message queue  (D) Shared memory (raw)
**Ans: (C)**: Pipe/FIFO byte stream hain.

**Q12.** `kill -9 <pid>` kya bhejta hai?
(A) SIGTERM  (B) SIGINT  (C) SIGKILL  (D) SIGSTOP
**Ans: (C)**

**Q13.** Segmentation fault se mare process ka shell exit status?
(A) 11  (B) 139  (C) 137  (D) 143
**Ans: (B)**: 128 + 11 (SIGSEGV).

**Q14.** Alag machines par chal rahe processes ke beech communication ke liye sabse suitable?
(A) Unnamed pipe  (B) Shared memory  (C) Sockets  (D) Signals
**Ans: (C)**

---

# ⚡ Quick Revision Cheat-sheet

- **IPC** = cooperating processes ke beech data/event bhejna. **2 models: Shared Memory** (fastest, sync khud karo) vs **Message Passing** (kernel har baar, sync built-in, distributed ok).
- **Message passing ke choices:** direct/indirect (mailbox), blocking/non-blocking (**dono blocking = rendezvous**), buffering (zero/bounded/unbounded).
- **Unnamed pipe:** `pipe(fd)` → **fd[0] read, fd[1] write**, unidirectional, **related processes**, pehle `pipe()` phir `fork()`, **unused ends band karo**, saare write ends band ⇒ **EOF**, read ends band + write ⇒ **SIGPIPE**, capacity **64 KiB**. Shell `|` = pipe + fork + **dup2** + exec.
- **FIFO (named pipe):** `mkfifo`, file-system mein naam, **unrelated processes**, open tab tak block jab tak doosra sira na khule.
- **Message queue:** discrete messages + **priority**, async, boundaries safe. POSIX `mq_open/send/receive` (`-lrt`), System V `msgget/snd/rcv`.
- **Shared memory:** `shm_open` + `ftruncate` + `mmap(MAP_SHARED)`; **zero copy**, par **sync khud** (semaphore/mutex).
- **Sockets:** endpoint, **server: socket → bind → listen → accept**, **client: socket → connect**. TCP (reliable stream) vs UDP (fast datagram). `socketpair` / Unix domain = local do-tarfa.
- **Signals:** software notification, **sirf number**. **SIGKILL (9) aur SIGSTOP (19) catch nahi hote.** Ctrl+C = SIGINT, Ctrl+Z = SIGTSTP, `kill` = SIGTERM. Handler chhota + async-signal-safe. Exit status = **128 + signal** (SIGKILL 137, SIGTERM 143, SIGSEGV 139).
- **Kab kya:** simple parent-child ⇒ pipe · unrelated stream ⇒ FIFO · priority msgs ⇒ message queue · bada data/speed ⇒ shared memory · network ⇒ socket · event ⇒ signal.

---

## ✅ Section 7 (IPC) complete!

## ➡️ Next: Section 8: Memory Management (Part A)

**Logical vs physical address, address binding, MMU, swapping, contiguous allocation (fixed/variable partitioning, first/best/worst fit), internal vs external fragmentation, compaction, aur paging basics (page table, frame, offset, address translation) with solved numericals.**

Ready ho to **"next"** bolo. 🚀
