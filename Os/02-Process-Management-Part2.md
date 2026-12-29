# 📘 Operating Systems — Section 2: Process Management (Part B)

> **Part A (ho chuka):** Program vs Process, memory layout, process states, PCB, context switch, schedulers, dispatcher
>
> **Is part mein (Part B):**
> 2.7 Process Creation: parent-child, process tree, `fork()`, `exec()`, `wait()`, Windows `CreateProcess()`
> 2.8 Process Termination: `exit()`, exit status, reasons
> 2.9 Zombie aur Orphan processes
> 2.10 Linux process commands (`ps`, `top`, `pstree`, `kill`, ...)
> 🔢 Fork-puzzle numericals (placement tests ka favourite)
>
> **Next section:** Section 3: Threads & Multithreading

---

## 📑 Index

1. [2.7 Process Creation](#27-process-creation)
2. [2.8 Process Termination](#28-process-termination)
3. [2.9 Zombie aur Orphan](#29-zombie-aur-orphan-processes)
4. [2.10 Linux process commands](#210-linux-process-commands)
5. [Numericals: fork puzzles](#-numericals-fork-puzzles)
6. [Interview Corner](#-interview-corner-part-b)
7. [MCQ Practice](#-mcq-practice-part-b)
8. [Quick Revision Cheat-sheet](#-quick-revision-cheat-sheet-part-b)

---

# 2.7 Process Creation

## 1️⃣ Ye kya hai?

Process **khud nahi banta**. Ek **existing process (parent)** system call ke through ek **naya process (child)** banata hai. Child aage aur processes bana sakta hai, aur isse ek **process tree** ban jaata hai. Har process ka ek unique **PID** hota hai.

- Boot par kernel pehla user process banata hai: **`init` / `systemd` (PID 1)**. Baaki sab uske descendants hain.
- UNIX/Linux mein process creation ke **3 key system calls**:

| System call | Kaam |
|---|---|
| **`fork()`** | Parent ka **duplicate (clone)** naya process banata hai |
| **`exec()` family** | Current process ko **naye program se replace** karta hai |
| **`wait()`** | Parent ko **child ke khatam hone tak rokta** hai aur exit status deta hai |

## 2️⃣ Real-life analogy: Manager aur Clone 👔

- **fork():** Manager apna **clone** banata hai (bilkul uske jaisa, wahi yaadein, wahi kaam ki jagah par).
- **exec():** Clone ko **naya job profile** de diya jaata hai. Uska purana dimaag replace ho gaya, ab wo kuch aur hi kaam karega. (Clone wahi insaan/ID rahi, bas kaam badal gaya.)
- **wait():** Asli manager **ruk ke intezaar** karta hai ki clone ka kaam khatam ho aur result mil jaye.

## 3️⃣ Kyun zaroori hai?

- **Concurrency:** ek program kai kaam saath-saath kare (web server har client ke liye naya process).
- **Shell** har command (`ls`, `gcc`...) isi tarah chalata hai (Part A, 1.8).
- **Modularity:** ek bada kaam chhote processes mein baantna.

> 💡 **Design insight (⭐ interview):** UNIX mein `fork` aur `exec` **alag** hain. Dono ke beech child apne **file descriptors badal sakta hai** (jaise `ls > out.txt` ke liye stdout ko file par redirect karna), phir `exec` karta hai. Isi flexibility ki wajah se shell mein pipes aur redirection itne aasan hain.

## 4️⃣ Kaise kaam karta hai?

### (a) Process tree

```
 systemd (PID 1)
   ├── sshd
   │     └── sshd (login session)
   │            └── bash            <- aapka shell
   │                  ├── ls        (shell ne fork + exec kiya)
   │                  └── ./myprog
   ├── cron
   └── NetworkManager ...
```
*(Typical picture; `pstree -p` se aap apne system par dekh sakte ho.)*

### (b) Parent-child ke beech teen choices (textbook concept)

| Choice | UNIX/Linux mein |
|---|---|
| **Resource sharing** | Child ko parent ke open files (file descriptors) milte hain. Memory ki **copy** milti hai |
| **Execution** | Dono **concurrently** chal sakte hain, ya parent `wait()` karke **ruk sakta** hai |
| **Address space** | Child = parent ka **duplicate** (`fork`). Baad mein `exec` se **naya program** load ho sakta hai |

### (c) `fork()`: process ka clone

**fork() kya karta hai?**
- Naya process (child) banata hai jo parent ka **almost exact copy** hai: code, data, heap, stack ki **copy** (alag address space), same **program counter** (dono `fork()` ke **baad wali line** se chalte hain), open files ka copy.
- Child ka **naya PID** hota hai, aur uska **PPID = parent ka PID**.
- Alag PCB banta hai.
- Dono processes **independent** hain. Child ne variable badla to parent ka variable nahi badalta.
- *(Optimization: **Copy-on-Write**. Pages tab tak share hote hain jab tak koi likhe nahi. Detail Section 9.)*

**fork() ka return value** (ye samajhna sabse zaroori hai ⭐):

| `fork()` return karta hai | Matlab | Kisko |
|---|---|---|
| **Negative (−1)** | **Fail hua** (process limit ya memory nahi), child nahi bana | Parent |
| **0** | "Main **child** hoon" | **Child** process |
| **Positive (> 0)** | "Main **parent** hoon", ye value **child ka PID** hai | **Parent** process |

> Ek call, do return: ek baar parent mein, ek baar child mein. Isliye `fork()` ke baad `if (pid == 0) ... else ...` se dono ko alag kaam dete hain.

### (d) `exec()` family: process ka program badalna

- **Current process ki memory image ko naye program se replace** kar deta hai: code, data, heap, stack sab naye. **PID same rehta hai**, naya process nahi banta.
- **Kamyab hone par exec kabhi return nahi karta** (purana code ab hai hi nahi). Fail hone par `-1` return karta hai aur aage ki lines chalti hain.

| Function | Naam ka matlab |
|---|---|
| `execl("/bin/ls", "ls", "-l", NULL)` | **l** = arguments **list** ki tarah |
| `execlp("ls", "ls", "-l", NULL)` | l + **p** = program ko **PATH** mein dhoondho |
| `execv("/bin/ls", argv)` | **v** = arguments **vector (array)** ki tarah |
| `execvp("ls", argv)` | v + p |
| `execle(path, "ls", ..., NULL, envp)` | l + **e** = **environment** variables khud do |
| `execve(path, argv, envp)` | v + e (ye **asli system call** hai, baaki library wrappers) |

Yaad rakhne ke liye: **l** = list, **v** = vector, **p** = PATH search, **e** = environment.

### (e) `wait()` aur `waitpid()`

- `wait(&status)`: parent **block** ho jaata hai (Running → Waiting) jab tak koi **child terminate** na ho. Return karta hai **child ka PID** (child na ho to −1). `status` mein child ka exit status hota hai.
- `waitpid(pid, &status, options)`: **specific child** ka wait, ya `WNOHANG` option se **non-blocking** check.
- **Status padhne ke macros:** `WIFEXITED(status)` (normal exit hua?), `WEXITSTATUS(status)` (exit code).
- `wait()` ka ek aur zaroori kaam: child ko **"reap"** karna, yaani uski process table entry free karna (nahi to **zombie**, 2.9).

### (f) Poora flow: fork → exec → wait

```
 PARENT (shell)                      CHILD
      |
   fork() ---------------------->  (parent ki copy, PID alag)
      |                                  |
   wait()  (Waiting state)         exec("ls")  -> ab ye 'ls' program hai
      |                                  |
      |                            ls chalta hai ... exit(0)
      |<------- SIGCHLD / wake up -------|
   wait() return, status mila
      |
   aage kaam / naya prompt
```

### (g) UNIX vs Windows

| | **UNIX/Linux** | **Windows** |
|---|---|---|
| Process creation | **`fork()`** + **`exec()`** (do alag steps) | **`CreateProcess()`** (ek hi call) |
| Child ka address space | Parent ka **duplicate**, phir exec se naya | **Seedha naya program** load hota hai |
| Parameters | `fork()` ke koi parameter nahi | `CreateProcess()` ke kai parameters (program, security, flags...) |
| Parent ka wait | `wait()` / `waitpid()` | `WaitForSingleObject()` |
| Termination | `exit()` | `ExitProcess()` |

## 5️⃣ Code (C) with output

### Program 1: `fork()` ka return value aur alag address space

```c
/* fork_basic.c -- fork() ka return value aur alag address space
   Compile: gcc fork_basic.c -o fork_basic                       */
#include <stdio.h>
#include <stdlib.h>
#include <unistd.h>
#include <sys/wait.h>

int main(void) {
    int x = 100;
    printf("Before fork: PID = %d, x = %d\n", getpid(), x);
    fflush(stdout);                     /* buffer khaali karo, warna child mein bhi copy ho jayega */

    pid_t pid = fork();                 /* yahan se do processes chalte hain */

    if (pid < 0) {                      /* fork fail */
        perror("fork failed");
        exit(1);
    } else if (pid == 0) {              /* CHILD: fork ne 0 return kiya */
        x += 50;                        /* child apni COPY badal raha hai */
        printf("CHILD : PID = %d, PPID = %d, fork() returned %d, x = %d\n",
               getpid(), getppid(), pid, x);
        exit(0);
    } else {                            /* PARENT: fork ne child ka PID return kiya */
        wait(NULL);                     /* child ke khatam hone ka wait */
        printf("PARENT: PID = %d, fork() returned %d (child ka PID), x = %d\n",
               getpid(), pid, x);
    }
    return 0;
}
```

**Output (x86-64 Linux par test kiya hua; PIDs har run mein alag honge):**

```
Before fork: PID = 391, x = 100
CHILD : PID = 392, PPID = 391, fork() returned 0, x = 150
PARENT: PID = 391, fork() returned 392 (child ka PID), x = 100
```

**Observations:**
1. Child ka **PPID (391) = parent ka PID**.
2. Child mein `fork()` ne **0**, parent mein **392 (child ka PID)** return kiya.
3. Child ne `x = 150` kiya, par parent ka `x` **100 hi raha**, kyunki address spaces alag hain.
4. `wait(NULL)` ki wajah se parent ka message child ke baad aaya. **Bina wait ke order guarantee nahi** hota (scheduler decide karta hai ki pehle kaun chale).

### Program 2: `fork` + `exec` + `wait`

```c
/* exec_demo.c -- fork + exec + wait
   Compile: gcc exec_demo.c -o exec_demo                          */
#include <stdio.h>
#include <stdlib.h>
#include <unistd.h>
#include <sys/wait.h>

int main(void) {
    pid_t pid = fork();

    if (pid < 0) {
        perror("fork");
        exit(1);
    } else if (pid == 0) {
        /* CHILD: apni process image 'echo' program se REPLACE kar do */
        printf("CHILD : ab exec se 'echo' program load kar raha hoon (PID %d)\n", getpid());
        fflush(stdout);
        execlp("echo", "echo", "Hello from the exec'd program!", NULL);
        /* exec kamyab hua to neeche ki lines kabhi nahi chalengi */
        perror("exec failed");
        exit(1);
    } else {
        int status;
        wait(&status);                              /* child ka wait + exit status */
        if (WIFEXITED(status))
            printf("PARENT: child ka exit status = %d\n", WEXITSTATUS(status));
    }
    return 0;
}
```

**Output:**

```
CHILD : ab exec se 'echo' program load kar raha hoon (PID 400)
Hello from the exec'd program!
PARENT: child ka exit status = 0
```

Dhyan do: `"Hello from the exec'd program!"` **echo program** ne print kiya, humare C code ne nahi. `exec` ke baad `perror("exec failed")` wali line **nahi chali**, kyunki process ka purana code replace ho chuka tha.

### Program 3: Exit status `wait` se padhna

```c
#include <stdio.h>
#include <stdlib.h>
#include <unistd.h>
#include <sys/wait.h>

int main(void) {
    pid_t pid = fork();
    if (pid == 0) { exit(3); }                 /* child 3 status ke saath exit */
    int status;
    waitpid(pid, &status, 0);
    if (WIFEXITED(status))
        printf("Child exit status = %d\n", WEXITSTATUS(status));
    return 0;
}
```

**Output:** `Child exit status = 3`

## ❌ Common mistakes & confusions (2.7)

- **"fork() naya program chalata hai"** ❌. `fork` sirf **copy** banata hai. Naya program `exec` se load hota hai.
- **"exec() naya process banata hai"** ❌. Wahi process (same PID) ka program badalta hai.
- **"fork ke baad pehle parent chalega"** ❌. Koi guarantee nahi. Scheduler decide karta hai.
- **"Child ka variable badalne se parent ka badlega"** ❌. Alag address spaces (copy).
- `fork()` ke baad **buffered printf** ki trap: dekho 🪤 Traps section aur practice problem 5.

---

# 2.8 Process Termination

## 1️⃣ Ye kya hai?

**Process termination** = process ka execution khatam hona aur OS ka uske resources wapas lena.

## 2️⃣ Process kaise terminate hota hai?

| Tareeka | Kaise | Example |
|---|---|---|
| **Normal exit** | `exit(status)` ya `main()` se `return` | Program ne kaam poora kiya |
| **Error exit** | Program khud error dekh ke `exit(non-zero)` | File nahi mili, `exit(1)` |
| **Fatal error (OS ne maara)** | Illegal operation par kernel signal bhejta hai | Segmentation fault, divide by zero, illegal instruction |
| **Doosre process ne maara** | `kill()` signal ya parent ka abort | `kill -9 <pid>`; Windows mein `TerminateProcess()` |

**Parent child ko kyun terminate karta hai?** Child ne resource limit cross ki, child ka kaam ab zaroori nahi, ya parent khud exit ho raha hai (kuch OS mein **cascading termination**: parent ke saath saare descendants khatam; UNIX mein aisa nahi, wahan orphans adopt ho jaate hain, 2.9).

## 3️⃣ Kaise kaam karta hai? Exit ke baad kya hota hai?

```
 process exit() karta hai
      |
      1. Exit STATUS parent ke liye store hota hai
      2. OS RESOURCES free karta hai: memory, open files, locks, I/O buffers
      3. PCB state = Terminated, par PCB/process table ENTRY bachi rehti hai
         (jab tak parent wait() se status na le)  <- yahi ZOMBIE hai
      4. Parent ko SIGCHLD signal jaata hai
      5. Is process ke children (agar hain) -> init (PID 1) adopt kar leta hai
      6. Parent wait() kare -> entry hata di jaati hai ("reaped")
```

**Exit status:**
- **0 = success**, **non-zero = error** (convention). Sirf neeche ke 8 bits (0 se 255).
- Shell mein `echo $?` se pichle command ka exit status dekho.
- Agar process **signal se maara gaya** to shell exit code = **128 + signal number** dikhata hai. Jaise SIGTERM (15) → **143**, SIGKILL (9) → 137.

**`exit()` vs `_exit()`:**

| | `exit()` | `_exit()` |
|---|---|---|
| Kya karta hai | stdio buffers **flush** karta hai, `atexit()` handlers chalata hai, phir `_exit()` | **Turant** kernel mein terminate, koi flush nahi |
| Level | C library function | System call |

**Common signals jo process terminate karte hain:**

| Signal | Kaise | Catch/ignore ho sakta hai? |
|---|---|---|
| **SIGINT (2)** | Ctrl+C | ✅ |
| **SIGTERM (15)** | `kill <pid>` (default), graceful request | ✅ (cleanup ka mauka) |
| **SIGKILL (9)** | `kill -9 <pid>` | ❌ **Nahi.** Kernel zabardasti maarta hai |

## ❌ Common mistakes & confusions (2.8)

- **"kill -9 hamesha sahi tareeka hai"** ❌. Pehle `kill` (SIGTERM) try karo taaki process cleanup kar sake. `-9` last resort hai.
- **"exit status 0 = failure"** ❌. 0 = success.
- Terminated process ke **resources free** ho jaate hain, par **process table entry parent ke wait() tak** rehti hai.

---

# 2.9 Zombie aur Orphan Processes

## 1️⃣ Ye kya hai?

| | **Zombie** 🧟 | **Orphan** 👶 |
|---|---|---|
| Matlab | **Child terminate ho chuka hai**, par **parent ne `wait()` nahi kiya**, to entry process table mein bachi hai | **Parent terminate ho gaya** jabki **child abhi zinda** hai |
| State | **Terminated** (`Z`, `<defunct>`) | **Running/Ready/Waiting** (normal) |

## 2️⃣ Real-life analogy 🏫

- **Zombie:** Ek student ne school chhod diya (process khatam), par **principal ne uska Transfer Certificate (TC = exit status) collect nahi karwaya**. Student ab school mein nahi hai, par **register mein naam abhi bhi hai**.
- **Orphan:** Bachche ke **parents ghar chhod ke chale gaye** (parent exit), bachcha zinda hai aur **ghar mein rehta hai**. Ek **guardian (init/systemd)** use adopt kar leta hai.

## 3️⃣ Kyun hota hai? (Zombie ka reason)

Parent ko child ka **exit status** jaanne ka haq hai. Isliye kernel child ke marne ke baad bhi **minimum info (PID, exit status)** rakhta hai jab tak parent `wait()` na kare. Agar parent kabhi `wait()` nahi karta, to entry **hamesha** pari rehti hai.

## 4️⃣ Kaise kaam karta hai?

### 🧟 Zombie

- `ps` mein state **`Z`**, aur command ke saath **`<defunct>`** likha hota hai.
- **Memory/CPU nahi khata**, sirf **process table ki ek entry (aur PID)** rok ke rakhta hai.
- **Problem:** agar bahut saare zombies ban jaayein to **PID/process table bhar jaata hai** aur naye processes `fork()` nahi ho paate.
- **Zombie ko `kill` nahi kar sakte** (`kill -9` bhi bekaar, wo pehle hi mar chuka hai).
- **Hataane ke tareeke:**
  1. Parent **`wait()` / `waitpid()`** kare (sahi solution).
  2. **Parent ko kill** karo, to zombies **init** ke paas chale jaate hain aur init unhe reap kar deta hai.
- **Rokne ke tareeke (programming):**
  - Parent mein `wait()` / `waitpid()`.
  - **SIGCHLD handler** mein `waitpid(-1, NULL, WNOHANG)` loop mein.
  - `signal(SIGCHLD, SIG_IGN)` (Linux par kernel khud reap kar deta hai).

### 👶 Orphan

- Parent ke exit hone par kernel orphan ko **re-parent** karta hai: naya parent **init / systemd (PID 1)** (ya koi "subreaper").
- Init **periodically `wait()`** karta rehta hai, to orphan ke marne par wo **zombie nahi banta**.
- Orphan **normal tarah chalta rehta hai**, ye koi problem nahi. Bahut baar **daemons** (background services) jaan-boojh ke orphan banaye jaate hain (Section 13).

## 5️⃣ Code: Zombie banana

```c
/* zombie.c -- child khatam, par parent wait() nahi karta -> ZOMBIE
   Compile: gcc zombie.c -o zombie
   Run    : ./zombie &      (background mein), phir: ps -o pid,ppid,stat,cmd --ppid <parent pid> */
#include <stdio.h>
#include <stdlib.h>
#include <unistd.h>

int main(void) {
    pid_t pid = fork();

    if (pid == 0) {                                   /* CHILD */
        printf("CHILD : main (PID %d) abhi exit kar raha hoon\n", getpid());
        exit(0);                                      /* child khatam */
    } else {                                          /* PARENT */
        printf("PARENT: PID %d, child PID %d. 15 sec sone ja raha hoon, wait() NAHI karunga\n",
               getpid(), pid);
        fflush(stdout);
        sleep(15);                                    /* is dauran child = ZOMBIE */
    }
    return 0;
}
```

**Output + `ps` (test kiya hua):**

```
PARENT: PID 470, child PID 472. 15 sec sone ja raha hoon, wait() NAHI karunga
CHILD : main (PID 472) abhi exit kar raha hoon

$ ps -o pid,ppid,stat,cmd --ppid 470
  PID  PPID STAT CMD
  472   470 Z    [zombie] <defunct>
```

Child (472) ka STAT **`Z`** aur CMD **`<defunct>`** hai. Parent ke 15 sec baad exit hote hi zombie hat jaayega (init reap kar dega).

## 6️⃣ Code: Orphan banana

```c
/* orphan.c -- parent pehle khatam, child baad mein -> ORPHAN
   Compile: gcc orphan.c -o orphan                              */
#include <stdio.h>
#include <stdlib.h>
#include <unistd.h>

int main(void) {
    pid_t pid = fork();

    if (pid == 0) {                                   /* CHILD */
        printf("CHILD : shuru mein PPID = %d (asli parent)\n", getppid());
        fflush(stdout);
        sleep(2);                                     /* parent is dauran exit ho jayega */
        printf("CHILD : ab PPID = %d (naya parent: init/systemd ya subreaper)\n", getppid());
    } else {                                          /* PARENT */
        printf("PARENT: PID %d, main turant exit kar raha hoon\n", getpid());
        exit(0);                                      /* child abhi zinda hai -> ORPHAN */
    }
    return 0;
}
```

**Output (test kiya hua):**

```
PARENT: PID 481, main turant exit kar raha hoon
CHILD : shuru mein PPID = 481 (asli parent)
CHILD : ab PPID = 1 (naya parent: init/systemd ya subreaper)
```

Child ka **PPID 481 se badal kar 1** ho gaya, yaani **init ne adopt kar liya**. (Kuch modern desktops par PPID 1 ki jagah user session ka "subreaper" process bhi aa sakta hai.)

## 7️⃣ Comparison: Zombie vs Orphan (⭐ most asked)

| | **Zombie** | **Orphan** |
|---|---|---|
| Kaun khatam hua | **Child** | **Parent** |
| Kaun zinda | Parent (par wait nahi kar raha) | Child |
| Process state | Terminated (`Z`) | Normal (running/sleeping) |
| Resources | Sirf process table entry | Poore resources use kar raha hai |
| Harmful? | **Haan**, bahut ho gaye to PID table bhar jaati hai | Nahi |
| Kaun fix karta hai | Parent `wait()` kare, ya parent ko maaro | **init adopt** kar leta hai |
| `kill` se hat sakta hai | ❌ (pehle hi mara hua) | ✅ (zinda process hai) |
| Use case | Bug ka symptom | Daemons banane mein intentional |

## ❌ Common mistakes & confusions (2.9)

- **"Zombie memory khata hai"** ❌. Sirf process table entry (PID) rokta hai.
- **"Zombie ko kill -9 se maarenge"** ❌. Wo pehle hi mara hua hai. Parent ko reap karna hai.
- **"Orphan bura hota hai / zombie ban jaata hai"** ❌. Init adopt karta hai aur reap karta hai.
- Zombie aur orphan **ulte** hain: zombie mein **child** pehle khatam, orphan mein **parent** pehle khatam.

---

# 2.10 Linux process commands

## 1️⃣ Commands table

| Command | Kya karta hai | Example |
|---|---|---|
| `ps` | Current terminal ke processes | `ps` |
| `ps aux` | **Saare** processes (BSD style) | `ps aux \| grep nginx` |
| `ps -ef` | Saare processes, **PPID** ke saath (UNIX style) | `ps -ef` |
| `ps -o pid,ppid,stat,cmd` | Chuni hui columns | `ps -eo pid,ppid,stat,comm` |
| `top` | **Live** process monitor (CPU/memory) | `top` (quit: `q`) |
| `htop` | `top` ka friendly version (agar installed ho) | `htop` |
| `pstree -p` | Process **tree** PIDs ke saath | `pstree -p` |
| `pgrep <name>` | Naam se PID dhoondho | `pgrep firefox` |
| `kill <pid>` | **SIGTERM (15)** bhejo, gracefully band | `kill 1234` |
| `kill -9 <pid>` | **SIGKILL**, zabardasti band | `kill -9 1234` |
| `pkill <name>` | Naam se process kill | `pkill firefox` |
| `jobs`, `bg`, `fg` | Shell ke background/foreground jobs | `fg %1` |
| `command &` | Command **background** mein chalao | `sleep 100 &` |
| `nohup cmd &` | Terminal band hone par bhi chalta rahe | `nohup ./server &` |
| `echo $$` | **Current shell ka PID** | |
| `echo $?` | **Pichle command ka exit status** | |
| Ctrl+C / Ctrl+Z | **SIGINT** (band) / **SIGTSTP** (suspend, state `T`) | |

## 2️⃣ `ps` ki output kaise padhein

```bash
$ ps -o pid,ppid,stat,cmd
  PID  PPID STAT CMD
  485   462 S    sleep 100
```

| Column | Matlab |
|---|---|
| **PID / PPID** | Process ID / Parent process ID |
| **STAT** | State: `R` running, `S` sleeping, `D` uninterruptible, `T` stopped, `Z` zombie |
| **CMD** | Command |

`ps aux` mein extra columns: **USER**, **%CPU**, **%MEM**, **VSZ** (virtual memory size), **RSS** (physical memory in use), **TTY**, **START**, **TIME**.

## 3️⃣ `top` ki header samjho (typical)

```
Tasks: 210 total,   1 running, 208 sleeping,   0 stopped,   1 zombie
%Cpu(s):  5.0 us,  2.0 sy,  0.0 ni, 92.0 id,  1.0 wa
MiB Mem :   7900.0 total,   3000.0 free,   2500.0 used,   2400.0 buff/cache
  PID USER   PR  NI    VIRT    RES    SHR S  %CPU %MEM     TIME+ COMMAND
```

- **Tasks line** mein **zombie count** dikhta hai.
- **S column** = process state (R/S/D/T/Z).
- **PR/NI** = priority aur nice value (Section 4).
- **us/sy/id/wa** = user, system, idle, I/O wait CPU time.

## 4️⃣ `kill` ka ek test

```bash
$ sleep 100 &            # background process
[1] 485
$ kill -15 485           # ya sirf: kill 485  (SIGTERM)
$ wait 485; echo $?
143                      # 128 + 15 = SIGTERM se maara gaya
```
(Test kiya hua: exit code **143** mila.)

---

# 🔢 Numericals: fork puzzles

> 📌 **Golden rules:**
> 1. **Har `fork()` call jo execute hoti hai, ek naya process banati hai.** Us waqt jitne processes chal rahe hain, **sabhi** aage ki `fork()` execute karte hain.
> 2. **n unconditional sequential `fork()` calls → total 2ⁿ processes** (yaani 2ⁿ − 1 naye child).
> 3. Condition mein `fork()` ho to dhyan do: **parent ko >0** (true), **child ko 0** (false) milta hai. `&&` mein **short-circuit** hota hai: pehla false ho to doosra evaluate **nahi** hota.
> 4. Poochha jaata hai: **kitne baar kuch print hoga** ya **kitne processes** honge. Sabhi answers niche **chala ke verify** kiye gaye hain.

### ✏️ Solved Example 1

```c
fork();
fork();
printf("X\n");
```

- Shuru mein 1 process (P).
- **Pehla fork:** P → P, C1 (2 processes).
- **Doosra fork:** dono execute karte hain. P → +C2, C1 → +C3 (4 processes).
- Sab `printf` karte hain ⇒ **4 baar "X"** ✅ (new processes = 3)

### ✏️ Solved Example 2

```c
fork(); fork(); fork();
printf("X\n");
```
2³ = **8 baar "X"** ✅ (7 naye child).

### ✏️ Solved Example 3: loop mein fork

```c
for (int i = 0; i < 3; i++)
    fork();
printf("X\n");
```
Har iteration mein processes double: 1 → 2 → 4 → 8. **8 baar "X"** ✅. *(General: n iterations ⇒ 2ⁿ.)*

### ✏️ Solved Example 4

```c
if (fork() == 0)
    fork();
printf("X\n");
```
- P ne fork kiya → child C bana. **P** ko return >0, condition **false**, P andar nahi gaya.
- **C** ko 0 mila, condition **true**, C ne ek aur fork kiya → grandchild G.
- Processes: P, C, G ⇒ **3 baar "X"** ✅

### ✏️ Solved Example 5 (short-circuit ⭐)

```c
if (fork() && fork())
    fork();
printf("X\n");
```
- **P:** pehla fork → A bana (P ko >0, true) → doosra fork evaluate hota hai → B bana (P ko >0, true) → condition **true** ⇒ P ne body ka fork kiya → D bana.
- **A:** pehle fork se mila **0** → condition false, `&&` **short-circuit**, doosra fork **execute hi nahi hua**.
- **B:** doosre fork ka child, use **0** mila ⇒ false, body skip.
- **D:** body ke fork ka child, `if` ke baad se chalta hai.
- Print karne wale: **P, A, B, D = 4** ✅

### ✏️ Solved Example 6

```c
fork();
if (fork())
    fork();
printf("X\n");
```
Pehle fork ke baad 2 processes. Har ek process X: doosra fork → Y1 banata hai (X ko >0 true) ⇒ X body ka fork karke Y2 banata hai. Y1 ko 0 milta hai (skip). Har process se 3 nikle (X, Y1, Y2). Total = 2 × 3 = **6 baar "X"** ✅

### 📝 Practice Problems

1. Code mein **5 unconditional `fork()`** calls ek ke baad ek hain. Total kitne processes? Naye kitne?
2. `for (i = 0; i < 4; i++) fork();` kitne processes banata hai?
3. `fork(); fork(); if (fork() == 0) fork(); printf("X\n");` kitni baar "X" print hoga?
4. `if (fork() == 0) { fork(); fork(); } printf("X\n");` kitni baar "X"?
5. `printf("A"); fork(); printf("B");` (stdout pipe/file ya bina newline wale terminal par) kya print hoga?

**Answers (sab chala ke verify kiye):**

1. 2⁵ = **32 processes**, naye = **31**.
2. 2⁴ = **16 processes**.
3. Pehle 2 forks ⇒ 4 processes. Har process `if (fork()==0) fork();` chalata hai ⇒ har ek se 3 (khud + child + grandchild). 4 × 3 = **12**.
4. Parent P: 1. Child C: 2 forks ⇒ C ke 4 processes. Total = 1 + 4 = **5**.
5. **`ABAB`**. `"A"` stdout **buffer** mein tha (newline nahi, flush nahi), `fork()` ne **buffer ki copy** child ko bhi de di. Dono processes ne `B` add kiya aur exit par flush kiya ⇒ har ek ne "AB" print kiya.

---

# 🎤 Interview Corner (Part B)

🔥 = very frequently asked   ⭐ = sometimes asked

**Q1 🔥 `fork()` kya karta hai? Iska return value kya hota hai?**
> "fork() ek naya child process banata hai jo parent ka duplicate hota hai: alag PID, parent ke address space ki copy aur same program counter. Parent ko child ka PID milta hai, child ko 0, aur fail hone par minus one."

**Q2 🔥 `fork()` aur `exec()` mein kya fark hai?**
> "fork naya process banata hai jo parent ki copy hai. exec naya process nahi banata, current process ki memory image ko naye program se replace kar deta hai, PID same rehta hai. Shell inhi dono ko milake koi bhi command chalata hai."

**Q3 🔥 `wait()` kyun use karte hain?**
> "Parent wait() se child ke terminate hone ka intezaar karta hai aur uska exit status leta hai. Isse child ki process table entry free hoti hai, yaani reap hoti hai. Agar wait na karein to child zombie ban jaata hai."

**Q4 🔥 Zombie process kya hai? Kaise bachte hain?**
> "Zombie wo process hai jo terminate ho chuka hai par parent ne wait nahi kiya, to uski process table entry bachi rehti hai. ps mein Z state aur defunct dikhta hai. Isse bachne ke liye parent wait ya waitpid kare, SIGCHLD handler mein reap kare, ya SIGCHLD ko ignore set kare."

**Q5 🔥 Orphan process kya hai? Kaun adopt karta hai?**
> "Orphan wo child hai jiska parent pehle terminate ho gaya aur child abhi chal raha hai. Use init ya systemd, yaani PID 1, adopt kar leta hai, aur wo child ke terminate hone par use reap karta hai."

**Q6 🔥 Zombie aur orphan mein fark?**
> "Zombie mein child pehle khatam hota hai aur parent wait nahi karta, to entry bachi rehti hai. Orphan mein parent pehle khatam hota hai aur child zinda rehta hai. Zombie harmful ho sakta hai kyunki PID table bharti hai, orphan harmless hai kyunki init adopt kar leta hai."

**Q7 🔥 `fork(); fork(); fork();` se kitne processes bante hain?**
> "Teen unconditional forks se 2 ki power 3, yaani 8 processes. Ek original aur 7 naye. Har fork ke saath processes double hote hain."

**Q8 ⭐ Kya zombie process ko kill kiya ja sakta hai?**
> "Nahi, wo pehle hi terminate ho chuka hota hai, kill -9 bhi kaam nahi karta. Hatane ke liye parent ko wait karna padega, ya parent ko kill karo taaki init zombie ko reap kar de."

**Q9 ⭐ Process kin tareeqon se terminate hota hai?**
> "Normal exit, error exit, fatal error jaise segmentation fault ya divide by zero jisme kernel signal bhejta hai, aur kisi doosre process ke kill se. Terminate hone par OS resources free karta hai, exit status parent ke liye rakhta hai, aur parent ko SIGCHLD bhejta hai."

**Q10 ⭐ Windows mein process creation kaise hota hai?**
> "Windows mein CreateProcess() ek hi call mein naya process banata hai aur seedha naya program load karta hai. UNIX ki tarah fork aur exec alag nahi hote."

**Q11 ⭐ Copy-on-write kya hai?**
> "fork ke baad parent aur child ke memory pages physically share hote hain aur read-only mark hote hain. Jab koi ek page par likhta hai tabhi us page ki copy banti hai. Isse fork fast hota hai aur memory bachti hai. Detail virtual memory section mein."

**Q12 ⭐ `exit()` aur `_exit()` mein fark?**
> "exit() C library function hai jo stdio buffers flush karta hai aur atexit handlers chalata hai, phir _exit() call karta hai. _exit() seedha system call hai jo bina flush kiye process terminate karta hai."

### 🪤 Cross-question traps

**Trap 1:** *"fork ke baad pehle parent chalega ya child?"*
→ **Koi guarantee nahi.** Scheduler decide karta hai. Order chahiye to `wait()` ya synchronization use karo.

**Trap 2:** *"exec ke baad naya PID milta hai?"*
→ **Nahi.** exec naya process nahi banata, PID aur PCB wahi rehte hain, bas memory image badal jaati hai.

**Trap 3:** *"`printf("Hello"); fork();` mein Hello kitni baar print hoga?"*
→ Agar `\n` nahi hai ya stdout pipe/file par hai, to buffer ki copy child ko bhi mil jaati hai, aur **Hello do baar** aa sakta hai. `fflush(stdout)` fork se pehle karo.

**Trap 4:** *"Zombie ka memory leak hota hai na?"*
→ **Nahi.** Sirf process table entry (PID) bhari rehti hai, process ki memory pehle hi free ho chuki hoti hai. Par bahut zyada zombies hon to naye processes nahi ban paate.

---

# 📝 MCQ Practice (Part B)

**Q1.** `fork()` child process mein kya return karta hai?
(A) Child ka PID  (B) Parent ka PID  (C) 0  (D) −1
**Ans: (C)**: Child ko 0, parent ko child ka PID milta hai.

**Q2.** `fork()` fail hone par kya return karta hai?
(A) 0  (B) 1  (C) −1  (D) Parent ka PID
**Ans: (C)**: Negative value (−1), aur child process nahi banta.

**Q3.** `fork(); fork(); fork();` ke baad kul kitne processes honge (original ko milake)?
(A) 3  (B) 6  (C) 7  (D) 8
**Ans: (D)**: 2³ = 8.

**Q4.** Successful `exec()` call ke baad process ka PID kya hota hai?
(A) Naya PID  (B) Same PID  (C) 0  (D) Parent ka PID
**Ans: (B)**: exec sirf memory image replace karta hai, process wahi rehta hai.

**Q5.** Terminate ho chuka process jiska parent ne `wait()` nahi kiya, kya kehlata hai?
(A) Orphan  (B) Daemon  (C) Zombie  (D) Thread
**Ans: (C)**

**Q6.** Orphan process ko kaun adopt karta hai?
(A) Shell  (B) Kernel scheduler  (C) init / systemd (PID 1)  (D) Koi nahi
**Ans: (C)**

**Q7.** `wait()` system call kya karta hai?
(A) Naya process banata hai  (B) Parent ko tab tak rokta hai jab tak koi child terminate na ho aur status collect karta hai  (C) Process ko kill karta hai  (D) CPU scheduling badalta hai
**Ans: (B)**

**Q8.** Niche mein se kis process ko `kill -9` se bhi nahi hataya ja sakta?
(A) Orphan  (B) Background process  (C) Zombie  (D) Sleeping process
**Ans: (C)**: Zombie pehle hi terminate ho chuka hai, usse hataane ke liye parent ko reap karna hoga.

**Q9.** `if (fork() == 0) fork(); printf("X");` kitni baar "X" print karega?
(A) 2  (B) 3  (C) 4  (D) 1
**Ans: (B)**: P, child C, aur C ka child G.

**Q10.** Windows mein `fork() + exec()` ka equivalent kya hai?
(A) `CreateThread()`  (B) `CreateProcess()`  (C) `ExitProcess()`  (D) `WaitForSingleObject()`
**Ans: (B)**

**Q11.** Niche mein se kaun sa statement `fork()` ke baare mein sahi hai?
(A) Child aur parent ka address space same hota hai (shared)  (B) Child ka PID parent ke PID ke barabar hota hai  (C) Child ko parent ke address space ki alag copy milti hai  (D) fork naya program load karta hai
**Ans: (C)**

**Q12.** Ek process SIGTERM se maara gaya. Shell mein uska exit code kya dikhega?
(A) 15  (B) 0  (C) 143  (D) 9
**Ans: (C)**: 128 + 15 = 143.

---

# ⚡ Quick Revision Cheat-sheet (Part B)

- **Creation:** parent `fork()` → child (copy, naya PID). `fork()` returns **0 in child, child's PID in parent, −1 on failure**. `exec()` = **process ka program replace** (PID same, success par return nahi). `wait()` = parent ko block karke child ka **exit status** + **reap**.
- **exec family:** **l** list, **v** vector, **p** PATH, **e** environment. Asli system call = `execve`.
- **Windows:** `CreateProcess()` = fork + exec ek saath.
- **Termination:** `exit()` (flush) vs `_exit()` (seedha). **Status 0 = success.** Signal se maare gaye = **128 + signal** (SIGTERM → 143). `kill` = SIGTERM (15), `kill -9` = SIGKILL (cannot be caught).
- **Zombie** = child khatam, parent ne wait nahi kiya (`Z`, `<defunct>`, sirf PID entry). Kill nahi hota. Fix: parent `wait()` / SIGCHLD handler / parent ko kill.
- **Orphan** = parent khatam, child zinda. **init/systemd (PID 1)** adopt karta hai. Harmless.
- **Fork counting:** n unconditional forks ⇒ **2ⁿ** processes. Condition mein `fork()`: parent true (>0), child false (0), `&&` short-circuit. **Buffer trap:** bina flush ke `printf` + `fork` ⇒ output do baar.
- **Commands:** `ps aux`, `ps -ef`, `top`, `pstree -p`, `kill`, `kill -9`, `jobs/bg/fg`, `echo $$`, `echo $?`.

---

## ✅ Section 2 (Process Management) complete!

**Aapne ye cover kiya:** program vs process, memory layout, states, PCB, context switch, schedulers, dispatcher, process creation (`fork`/`exec`/`wait`), termination, zombie aur orphan, Linux process commands.

## ➡️ Next: Section 3: Threads & Multithreading

**Thread vs process, user-level vs kernel-level threads, multithreading models (many-to-one, one-to-one, many-to-many), benefits aur issues, thread lifecycle, thread pools, concurrency vs parallelism, with C (pthreads), Python aur Java code.**

Ready ho to **"next"** bolo. 🚀
