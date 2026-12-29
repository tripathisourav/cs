# 📘 Operating Systems — Section 1: Introduction to OS (Part B)

> **Part A (ho chuka):** OS kya hai, Types of OS, Kernel vs OS, User/Kernel mode
>
> **Is part mein (Part B):**
> 1.4 System Calls
> 1.5 Interrupts & Traps
> 1.6 OS Structures: Monolithic, Layered, Microkernel (aur Hybrid/Modular)
> 1.7 Booting Process (BIOS, UEFI, Bootloader)
> 1.8 Shell
>
> **Next section:** Section 2: Process Management

---

## 📑 Index

1. [1.4 System Calls](#14-system-calls)
2. [1.5 Interrupts aur Traps](#15-interrupts-aur-traps)
3. [1.6 OS Structures](#16-os-structures-monolithic-layered-microkernel)
4. [1.7 Booting Process, BIOS aur UEFI](#17-booting-process-bios-aur-uefi)
5. [1.8 Shell](#18-shell)
6. [Interview Corner](#-interview-corner-part-b)
7. [MCQ Practice](#-mcq-practice-part-b)
8. [Quick Revision Cheat-sheet](#-quick-revision-cheat-sheet-part-b)

---

# 1.4 System Calls

## 1️⃣ Ye kya hai?

**System call** wo **programmatic interface** hai jisse ek **user program kernel se service maangta hai**. User mode mein program hardware ya kernel data ko directly touch nahi kar sakta (Part A mein padha), isliye har "OS-level" kaam (file kholna, process banana, network use karna) system call se hota hai.

> 📝 **One-liner:** *"System call user program aur kernel ke beech ka controlled entry point hai. Isse program kernel mode mein jaakar privileged kaam karwa sakta hai."*

## 2️⃣ Real-life analogy: Restaurant ka Waiter 🍽️

Customer kitchen mein ghus ke khud khana nahi bana sakta. Wo **waiter** ko order deta hai (system call), waiter kitchen (kernel) tak pahunchata hai, chef khana banata hai, aur waiter khana wapas laa deta hai.

- Waiter ke paas **fixed menu** hai → system calls ki **fixed list** hoti hai.
- Customer ko kitchen ke andar ka process nahi pata → **abstraction**.
- Waiter galat order (jaise menu mein nahi) reject karta hai → kernel **arguments validate** karta hai.

## 3️⃣ Kyun zaroori hai?

- User mode mein **privileged instructions blocked** hain, to kaam karwane ka koi **safe tareeka** chahiye.
- **Protection:** kernel har request ko check karta hai (permission, valid address) tabhi karta hai.
- **Abstraction & portability:** program ko hardware ki detail nahi chahiye, sirf `read()` / `write()` bolna hai.

## 4️⃣ Kaise kaam karta hai?

### (a) API vs System Call

Programmer aam taur par seedha system call nahi karta, wo **API / library function** use karta hai (POSIX API, Win32 API, C library `libc`). Library ka **wrapper function** andar se actual system call karta hai.

```
 Aapka C program:      printf("Hello")
        |
        v
 C Library (libc):     printf() -> buffering/formatting -> write() wrapper
        |
        v   (yahan se kernel mode)
 System call:          write(1, "Hello", 5)   ---> KERNEL
```

| | **API / Library function** | **System call** |
|---|---|---|
| Kahan chalta hai | **User mode** | **Kernel mode** mein kaam hota hai |
| Example | `printf()`, `strlen()`, `malloc()`, `sqrt()` | `write()`, `read()`, `fork()`, `open()` |
| Speed | Fast (agar kernel nahi chahiye) | Slower (mode switch ka overhead) |
| Kyun use karte hain | Portability, simplicity, buffering | Kernel service ka asli entry point |
| Har library function syscall karta hai? | ❌ Nahi (`strlen`, `sqrt` nahi karte) | ✅ Ye khud syscall hai |

### (b) Step-by-step: ek system call ke andar kya hota hai (x86-64 Linux)

```
 USER MODE
 1. Program: write(1, buf, 5) call karta hai (libc wrapper)
 2. Wrapper: syscall number -> RAX register   (write = 1)
             arguments      -> RDI, RSI, RDX, R10, R8, R9
 3. Wrapper "syscall" instruction chalata hai  (TRAP)
 ============================================================  <- mode switch
 KERNEL MODE
 4. CPU mode bit 0 (kernel) karta hai, kernel ke entry point par jaata hai
 5. Kernel RAX ke number se SYSTEM CALL TABLE mein index karta hai
    -> sys_write() ka address milta hai
 6. Kernel arguments VALIDATE karta hai (valid fd? valid pointer? permission?)
 7. Kaam karta hai (data device/file tak pahunchata hai)
 8. Result RAX mein rakhta hai (error ho to negative errno)
 ============================================================  <- mode switch
 USER MODE
 9. "return from trap" -> user mode, wrapper result ke saath return karta hai
    (error par libc -1 return karke errno set karta hai)
```

- **System call table:** array jisme har number ka kernel function address hota hai.
- **Legacy 32-bit x86** mein `int 0x80` software interrupt use hota tha. Modern CPUs par `syscall` / `sysenter` instruction (faster). ARM par `svc`.
- Kuch common x86-64 Linux numbers: `read = 0`, `write = 1`, `open = 2`, `close = 3`, `getpid = 39`, `fork = 57`. (Ye numbers architecture-specific hain, yaad karne ki zaroorat nahi, concept samjho.)

### (c) Parameters kaise pass hote hain? (3 methods)

| Method | Kaise | Kab use hota hai |
|---|---|---|
| **Registers** | Parameters seedha registers mein | Simple, fast. Jab parameters kam hon (Linux x86-64 mostly) |
| **Block / Table in memory** | Parameters memory block mein, **block ka address register mein** | Jab parameters registers se zyada hon (Linux/Solaris approach) |
| **Stack** | Program parameters stack par **push**, OS **pop** karta hai | Block jaisa, size limit nahi |

### (d) Types of System Calls (6 categories ⭐ bahut important)

| Category | Kaam | **UNIX / Linux** | **Windows** |
|---|---|---|---|
| **Process control** | Process banana, khatam karna, wait, memory allocate | `fork()`, `exec()`, `wait()`, `exit()`, `kill()` | `CreateProcess()`, `ExitProcess()`, `WaitForSingleObject()` |
| **File management** | File create/delete/open/close/read/write | `open()`, `read()`, `write()`, `close()` | `CreateFile()`, `ReadFile()`, `WriteFile()`, `CloseHandle()` |
| **Device management** | Device request/release, read/write | `ioctl()`, `read()`, `write()` | `SetConsoleMode()`, `ReadConsole()`, `WriteConsole()` |
| **Information maintenance** | System/process info get/set, time | `getpid()`, `alarm()`, `sleep()` | `GetCurrentProcessId()`, `SetTimer()`, `Sleep()` |
| **Communication (IPC)** | Pipes, shared memory, message passing | `pipe()`, `shmget()`, `mmap()` | `CreatePipe()`, `CreateFileMapping()`, `MapViewOfFile()` |
| **Protection** | Permissions set/get | `chmod()`, `umask()`, `chown()` | `SetFileSecurity()`, `InitializeSecurityDescriptor()` |

*(Naam ya categories textbook ke hisaab se thode alag ho sakte hain, par ye 6 Galvin/Silberschatz ki standard list hai.)*

### (e) System programs (quick note)

**System programs** (utilities) jaise `ls`, `cp`, `mkdir`, `ps`, text editors, compiler: ye **user-level programs** hain jo andar se **system calls** karte hain. User ko aksar system calls nahi dikhte, sirf system programs dikhte hain.

## 5️⃣ Code: System calls in action (C)

```c
/* syscalls.c -- system call vs library function
   Compile: gcc syscalls.c -o syscalls
   Run    : ./syscalls                                   */
#include <stdio.h>
#include <string.h>
#include <unistd.h>
#include <fcntl.h>
#include <sys/syscall.h>

int main(void) {
    const char *m1 = "1) write() system call se seedha print\n";
    write(STDOUT_FILENO, m1, strlen(m1));          /* fd 1 = stdout */

    printf("2) printf() = library function (andar se write() hi call karta hai)\n");
    fflush(stdout);

    printf("3) getpid() system call se PID mila: %d\n", getpid());
    fflush(stdout);

    /* File system calls: open -> write -> close -> open -> read -> close */
    int fd = open("demo.txt", O_CREAT | O_WRONLY | O_TRUNC, 0644);
    if (fd < 0) { perror("open"); return 1; }
    write(fd, "Hello OS\n", 9);
    close(fd);

    char buf[32];
    fd = open("demo.txt", O_RDONLY);
    ssize_t n = read(fd, buf, sizeof(buf) - 1);
    buf[n] = '\0';
    close(fd);
    printf("4) File se %zd bytes padhe: %s", n, buf);
    fflush(stdout);

    const char *m2 = "5) Raw syscall(SYS_write): library wrapper bhi skip\n";
    syscall(SYS_write, 1, m2, strlen(m2));
    printf("6) x86-64 Linux par SYS_write ka number = %d\n", SYS_write);
    return 0;
}
```

**Output (x86-64 Linux par test kiya hua; PID har baar alag hoga):**

```
1) write() system call se seedha print
2) printf() = library function (andar se write() hi call karta hai)
3) getpid() system call se PID mila: 414
4) File se 9 bytes padhe: Hello OS
5) Raw syscall(SYS_write): library wrapper bhi skip
6) x86-64 Linux par SYS_write ka number = 1
```

**`strace` se system calls dekhna** (Linux tool, agar installed ho: `sudo apt install strace`):

```bash
$ strace -e trace=openat,write,close ./syscalls
# typical output ka ek hissa (exact lines system par alag hongi):
openat(AT_FDCWD, "demo.txt", O_WRONLY|O_CREAT|O_TRUNC, 0644) = 3
write(3, "Hello OS\n", 9)               = 9
close(3)                                = 0
```

(Modern glibc `open()` ko andar se `openat` system call mein convert karta hai. File descriptor **3** isliye mila kyunki 0, 1, 2 pehle se stdin/stdout/stderr ke liye hain.)

**Aur useful commands:** `man 2 write` (section 2 = system calls ka manual), `strace -c ./prog` (syscalls ka summary count).

## ❌ Common mistakes & confusions (1.4)

- **"printf() ek system call hai"** ❌. `printf` library function hai, andar `write()` system call karta hai.
- **System call = function call** ❌. Normal function call mein mode switch nahi hota, system call mein hota hai (isliye costly).
- **Har system call context switch karata hai** ❌. Mode switch hota hai, process wahi rehta hai. Haan, `read()` jaise blocking call mein process block ho sakta hai aur tab alag process chalta hai.
- API aur system call same nahi: API = interface (rules), system call = kernel entry. Ek API function kai system calls kar sakta hai, ya koi nahi.

---

# 1.5 Interrupts aur Traps

## 1️⃣ Ye kya hai?

- **Interrupt:** CPU ko bheja gaya **signal** jo kehta hai *"abhi jo kar rahe ho rok ke mera kaam karo."* Ye mainly **hardware devices** (keyboard, disk, timer, network card) se aata hai aur **asynchronous** hota hai (kabhi bhi aa sakta hai).
- **Trap / Exception:** **CPU ya software** ke andar se generate hone wala **synchronous** event. Ya to **error** (divide by zero, invalid memory) ya **intentional** (system call).
- **ISR (Interrupt Service Routine / Interrupt Handler):** wo kernel code jo us interrupt ko handle karta hai.

> 📌 **Textbook nuance:** Galvin: *trap (exception) = software-generated interrupt*. Intel terminology: **exceptions** = **faults + traps + aborts**. Interview mein simple rakho: **interrupt = hardware, asynchronous; trap/exception = software/CPU, synchronous.**

## 2️⃣ Real-life analogy 📚

Aap padh rahe ho:

- **Doorbell bajti hai** (kisi ne bahar se bulaya, aapko pata nahi tha kab) → **Interrupt**. Aap bookmark lagate ho (state save), darwaza kholte ho (ISR), wapas aake wahi se padhna shuru.
- **Aap khud sawal ke liye teacher ko bulate ho** ya padhte waqt koi galti ho gayi aur teacher aa gayi → **Trap** (system call ya exception). Ye aapke apne kaam se hua.

## 3️⃣ Kyun zaroori hai?

Bina interrupts ke CPU ko har device ko baar-baar poochna padta ("data aaya?" "data aaya?") jise **polling / busy waiting** kehte hain, jo CPU time waste karta hai.

| | **Polling** | **Interrupt** |
|---|---|---|
| Kaun initiate karta hai | CPU baar-baar check karta hai | **Device** CPU ko bataata hai |
| CPU waste | Zyada (busy waiting) | Kam |
| Response | Predictable par wasteful | Event par turant |
| Kab acha | Device bahut fast ya kam devices | Slow/unpredictable devices (keyboard, disk, network) |

Interrupts se hi **timer interrupt** milta hai, jisse kernel **preemptive scheduling** karta hai aur kisi program ko CPU par hamesha kabza nahi karne deta. (Polling vs Interrupt vs DMA ka detail Section 11.)

## 4️⃣ Kaise kaam karta hai?

### (a) Interrupt handling steps

```
 Program chal raha hai (user mode)
        |
        |  Disk ne kaam khatam kiya -> INTERRUPT signal (IRQ line)
        v
 1. CPU current instruction COMPLETE karta hai
    (CPU har instruction ke baad interrupt line check karta hai)
 2. CPU state SAVE karta hai (PC, flags/registers) kernel stack par
 3. MODE SWITCH: user -> kernel
 4. INTERRUPT VECTOR TABLE (IVT / IDT) mein interrupt number se index karke
    ISR ka ADDRESS milta hai
 5. ISR run hota hai (device ko acknowledge karo, data uthao, status update)
 6. "Return from interrupt" (iret): saved state RESTORE, kernel -> user mode
        |
        v
 Program wahin se aage chalta hai jahan ruka tha
```

- **Interrupt Vector Table (IVT)** = table jisme har interrupt number ke liye ISR ka address hota hai. Modern x86 par isse **IDT (Interrupt Descriptor Table)** kehte hain (256 entries).
- **Maskable interrupts:** CPU inhe temporarily **ignore/disable** kar sakta hai (critical section mein). **Non-maskable interrupt (NMI):** disable nahi hota (severe hardware errors, jaise memory parity error).
- **Interrupt priority:** high-priority interrupt low-priority ISR ko beech mein rok sakta hai (nested interrupts).
- ISR **chhota aur fast** hona chahiye (aksar kaam do hisson mein baanta jaata hai: pehle urgent hissa, baaki baad mein).

### (b) Types

| Type | Source | Example | Synchronous? |
|---|---|---|---|
| **Hardware interrupt** | External device | Keyboard press, disk I/O complete, network packet, **timer** | ❌ Asynchronous |
| **Software interrupt / Trap** | Program instruction | **System call** (`syscall`/`int 0x80`), breakpoint | ✅ Synchronous |
| **Exception: Fault** | Error jo **fix ho sakta hai** | **Page fault** (OS page laata hai, **wahi instruction dobara chalta hai**) | ✅ Synchronous |
| **Exception: Trap** | Instruction ke **baad** report hota hai | Breakpoint, overflow, (syscall) | ✅ Synchronous |
| **Exception: Abort** | **Severe, unrecoverable** | Hardware failure | ✅ |

> Common exceptions: **divide by zero** (x86 vector 0), **invalid memory access / segmentation fault**, **page fault** (vector 14), **illegal instruction**, **privileged instruction in user mode** (jo Part A ke demo mein hua).

### (c) Interrupt vs Trap (frequently asked ⭐)

| | **Interrupt** | **Trap / Exception** |
|---|---|---|
| Source | **External** hardware (device, timer) | **Internal**: CPU / currently running program |
| Timing | **Asynchronous** (kabhi bhi) | **Synchronous** (kisi specific instruction se) |
| Cause | Device ko attention chahiye | Error ya intentional (system call) |
| Predictable? | Nahi | Haan (same instruction, same result) |
| Maskable? | Zyadatar haan (NMI chhodkar) | Generally nahi |
| Example | Keyboard, timer, disk complete | Divide by zero, page fault, system call |
| Handler | ISR | Exception handler / syscall handler |

### (d) Trap ka ek real demo: divide by zero → kernel → signal

```c
/* divzero.c -- CPU exception (trap) -> kernel -> signal -> handler
   Compile: gcc divzero.c -o divzero                                */
#include <stdio.h>
#include <signal.h>
#include <string.h>
#include <unistd.h>

void handler(int sig) {
    const char *m = "Handler: SIGFPE mila! Kernel ne divide-by-zero exception pakda.\n";
    write(STDOUT_FILENO, m, strlen(m));   /* signal handler mein write() safe hai */
    _exit(1);                             /* wapas return karte to wahi instruction dobara fault karta */
}

int main(void) {
    signal(SIGFPE, handler);              /* SIGFPE ke liye handler register */
    volatile int a = 10, b = 0;
    printf("10 / 0 karne ja rahe hain...\n");
    fflush(stdout);
    int c = a / b;                        /* CPU: divide error exception (#DE) */
    printf("Result: %d\n", c);            /* yahan tak kabhi nahi pahunchenge */
    return 0;
}
```

**Output (x86-64 Linux par test kiya hua):**

```
10 / 0 karne ja rahe hain...
Handler: SIGFPE mila! Kernel ne divide-by-zero exception pakda.
```
(Exit code = 1, kyunki handler ne `_exit(1)` kiya.)

**Kya hua andar?**
`a / b` → CPU ne **divide error exception** raise kiya → control **kernel ke exception handler** ko mila → kernel ne process ko **SIGFPE signal** bheja → humara handler chala. (Signals ka detail Section 7: IPC.)

**Linux command:** `cat /proc/interrupts` → har CPU par har interrupt line ki count dikhata hai (timer, keyboard, disk, network).

## ❌ Common mistakes & confusions (1.5)

- **"Interrupt aur trap same hain"**: dono mein CPU kernel ko control deta hai, par interrupt **external/asynchronous** aur trap **internal/synchronous** hai.
- **"System call interrupt hai"**: precisely system call ek **trap (software interrupt)** hai, hardware interrupt nahi.
- **Interrupt vs Signal:** interrupt **CPU level** par hota hai (hardware se kernel tak), **signal** ek **OS-level software notification** hai jo kisi **process** ko bheji jaati hai (jaise SIGINT = Ctrl+C).
- **Page fault "error" nahi hai**, ek normal recoverable fault hai (Section 9).
- Interrupt aane par CPU **turant mid-instruction rukta nahi**, current instruction poori hone ke baad check karta hai.

---

# 1.6 OS Structures: Monolithic, Layered, Microkernel

## 1️⃣ Ye kya hai?

**OS ka internal design**, yaani kernel ke components (process mgmt, memory mgmt, file system, drivers, networking) **kaise organize** hain aur **aapas mein kaise baat** karte hain. Isse **kernel architecture / OS structure** kehte hain.

## 2️⃣ Analogy 🏢

- **Monolithic:** ek bada hall jahan sab departments (accounts, HR, IT) ek hi jagah baithe hain. Baat-cheet bahut fast (seedha chillao), par ek department ki aag poore hall ko jala degi.
- **Layered:** multi-storey building. Har floor sirf neeche wale floor ki service use karta hai.
- **Microkernel:** chhota head office (sirf zaroori kaam) + baaki departments alag-alag chhoti shops jinse **messages** (phone/mail) se baat hoti hai. Ek shop band ho to head office chalta rahe, par har baat mein **message ka time** lagta hai.

## 3️⃣ Kyun zaroori hai?

OS bahut bada aur complex software hai. Structure decide karta hai ki OS kitna **fast, reliable, secure, maintainable aur extensible** hoga. Har design ke trade-offs hote hain.

## 4️⃣ Kaise kaam karta hai? (Structures)

### 🔹 A) Simple structure (MS-DOS jaisa), sirf mention

Koi clear separation nahi. Application programs seedha hardware/BIOS routines access kar sakte hain. **Unprotected**, ek buggy program poora system gira sakta hai. Ye ab outdated hai.

### 🔹 B) Monolithic Kernel

**Poora OS ek hi bada program** hai jo **kernel mode** mein, **ek hi address space** mein chalta hai. Process management, memory, file system, device drivers, networking sab **kernel ke andar**.

```
 +-------------------------------------------------+
 |  USER SPACE:   Applications, Shell, Libraries   |
 +==================== system call interface =====+
 |  KERNEL SPACE (ek hi bada program):             |
 |  +-----------+  +--------+  +-------------+     |
 |  | Process   |  | Memory |  | File System |     |
 |  | Mgmt      |  | Mgmt   |  |             |     |
 |  +-----------+  +--------+  +-------------+     |
 |  +-----------+  +--------+  +-------------+     |
 |  | Device    |  | Network|  | IPC / Sched |     |
 |  | Drivers   |  | Stack  |  |             |     |
 |  +-----------+  +--------+  +-------------+     |
 +-------------------------------------------------+
 |  HARDWARE                                       |
 +-------------------------------------------------+
   Components aapas mein seedhe FUNCTION CALLS se baat karte hain.
```

| ✅ Fayde | ❌ Nuksaan |
|---|---|
| **Bahut fast** (function call, message passing nahi) | Kernel **bahut bada**, maintain karna mushkil |
| Simple communication | **Ek driver ka bug poora kernel gira sakta hai** |
| Kam overhead | Naye feature add karna / debug karna mushkil |
| | Kam secure (sab kuch kernel privilege mein) |

**Examples:** traditional UNIX, **Linux** (monolithic, par **loadable kernel modules** support karta hai), BSD.

### 🔹 C) Layered Approach

OS ko **layers** mein todte hain: **layer 0 = hardware**, sabse upar **layer N = user interface**. **Har layer sirf apne neeche wali layers ki services use karti hai.**

```
 +-----------------------------+
 | Layer N   : User Interface  |
 +-----------------------------+
 | Layer N-1 : ...             |
 +-----------------------------+
 | Layer 2   : Memory / Files  |
 +-----------------------------+
 | Layer 1   : CPU Scheduling  |
 +-----------------------------+
 | Layer 0   : HARDWARE        |
 +-----------------------------+
   (Request upar se neeche, layer-by-layer jaati hai)
```

| ✅ Fayde | ❌ Nuksaan |
|---|---|
| **Simple**, har layer alag test/debug ho sakti hai | Layers **carefully define** karna mushkil (kaun kis par depend karta hai) |
| Modularity, verification aasan | **Slow**: ek request kai layers se guzarti hai (overhead) |
| | Rigid |

**Example:** **THE operating system** (Dijkstra) classic example. Modern OS mein layering ka concept use hota hai (jaise network stack), par pure layered OS rare hain.

### 🔹 D) Microkernel

Kernel mein **sirf bilkul zaroori cheezein**: **basic CPU scheduling, low-level memory management, aur IPC (message passing)**. Baaki sab (**file system, device drivers, networking**) **user space mein servers** ke roop mein chalte hain.

```
 +---------------------------------------------------------+
 | USER SPACE:                                             |
 |  [App]  [File Server] [Device Drivers] [Network Server] |
 |     \        |              |               /           |
 |      \_______|_____ MESSAGE PASSING ________/            |
 +=========================================================+
 | KERNEL SPACE:  MICROKERNEL                              |
 |   (IPC, basic scheduling, basic memory management)      |
 +---------------------------------------------------------+
 | HARDWARE                                                |
 +---------------------------------------------------------+
   App file maange -> message File Server ko (kernel ke through) -> reply wapas
```

| ✅ Fayde | ❌ Nuksaan |
|---|---|
| **Reliable:** driver/server crash ho to kernel nahi girta, server restart ho sakta hai | **Slower:** user-kernel **message passing** aur extra context switches |
| **Secure** (kam code kernel mode mein) | Messaging ka copy overhead |
| Naye services add karna aasan (user space mein), **portable** | Design complex |
| Kernel chhota, verify karna aasan | |

**Examples:** **Mach** (CMU), **QNX**, **MINIX 3**, **L4**.

### 🔹 E) Hybrid aur Modular kernels (practical OS)

- **Hybrid kernel:** microkernel ki modularity + monolithic ki speed. Kuch services kernel mode mein rakhte hain performance ke liye. **Examples:** **Windows NT family**, **macOS/iOS (XNU = Mach + BSD)**. *(Classification debated hai, kuch log inhe monolithic bolte hain; textbook mein "hybrid" likha jaata hai.)*
- **Modular kernel (Loadable Kernel Modules, LKM):** core kernel chhota, aur **drivers/file systems runtime par load/unload** hote hain bina reboot ke. **Linux** aisa karta hai.

```bash
lsmod            # loaded kernel modules ki list
modinfo <name>   # kisi module ki info
sudo modprobe <name>   # module load karna (dependencies ke saath)
sudo rmmod <name>      # module unload karna
```

## 5️⃣ Comparison tables

### Monolithic vs Microkernel (⭐ most asked)

| | **Monolithic** | **Microkernel** |
|---|---|---|
| Kernel size | **Bada** | **Chhota** |
| Kaun kernel mode mein | Sab services (FS, drivers, networking) | Sirf scheduling basics, memory basics, IPC |
| Services kahan | **Kernel space** | **User space** (servers) |
| Communication | **Direct function calls** | **Message passing** (IPC) |
| Performance | **Fast** | Slower (message overhead) |
| Reliability | Kam (driver bug = crash) | **Zyada** (server crash isolated) |
| Security | Kam | Zyada |
| Extensibility | Mushkil | **Aasan** |
| Examples | UNIX, Linux | Mach, QNX, MINIX 3, L4 |

### Ek nazar mein sab structures

| Structure | Key idea | Speed | Reliability | Example |
|---|---|---|---|---|
| Simple | Koi structure nahi | Fast | Bahut kam | MS-DOS |
| Monolithic | Sab kuch ek kernel mein | **Fast** | Kam | UNIX, Linux |
| Layered | Layers, sirf neeche ki use | Slow | Achi | THE OS |
| Microkernel | Minimal kernel + user servers | Slower | **Best** | QNX, MINIX 3 |
| Hybrid | Dono ka mix | Medium-fast | Medium | Windows NT, macOS |

## ❌ Common mistakes & confusions (1.6)

- **"Linux microkernel hai"** ❌ → Linux **monolithic** hai (modules ke saath modular). Linus Torvalds aur Tanenbaum ki famous debate isi par thi.
- **"Monolithic = non-modular"** ❌. Linux monolithic hai par LKM se modular.
- **"Microkernel zyada fast hota hai kyunki chhota hai"** ❌. Message passing ki wajah se aam taur par slower hota hai.
- **Microkernel mein file system kernel ke andar hota hai** ❌. User space server hota hai.
- Layered approach mein layer sirf **neeche** wali layers ko call karti hai, upar wali ko nahi.

---

# 1.7 Booting Process, BIOS aur UEFI

## 1️⃣ Ye kya hai?

**Booting** = computer on karne par **OS (kernel) ko secondary storage (disk) se main memory (RAM) mein load karke start karne** ki process. Ye kaam ek chhota program karta hai jise **bootstrap program (bootstrap loader)** kehte hain, jo **firmware (ROM/flash)** mein stored hota hai.

- **Cold boot (hard boot):** power off se on karna.
- **Warm boot (soft boot / reboot):** system on rehte hue restart.

**Firmware** = hardware mein permanently stored software (ROM/flash chip). **BIOS** aur **UEFI** dono firmware hain jo boot ke waqt sabse pehle chalte hain.

## 2️⃣ Real-life analogy: Gaadi start karna 🚗

Key lagana (power on) → dashboard par self-check lights (**POST**) → engine start karne wala **self-starter** (firmware/bootstrap) → gear lagana (**bootloader**) → gaadi chalna (**OS**).
Self-starter itna chhota hai ki khud gaadi nahi chala sakta, par **engine ko shuru karne ke liye zaroori hai.**

## 3️⃣ Kyun zaroori hai? (Chicken-and-egg problem 🐔🥚)

- **RAM volatile hai** (power band to khaali). **OS disk par** hai.
- CPU sirf **RAM se** (ya fixed ROM address se) instructions chala sakta hai.
- To OS ko RAM mein kaun laayega? **OS khud nahi laa sakta, wo to abhi chal hi nahi raha!**

**Solution:** CPU power on par **ek fixed address** se instructions uthata hai jahan **ROM/flash mein bootstrap program (firmware)** hota hai. Wo chhota program disk se bada program (bootloader → kernel) load karta hai.

## 4️⃣ Kaise kaam karta hai?

### (a) Boot sequence (BIOS + MBR, classic)

```
 1. POWER ON
      |   CPU reset hota hai, FIXED ADDRESS (reset vector) se instruction uthata hai
      |   -> wahan FIRMWARE (BIOS) ROM/flash mein hai
      v
 2. FIRMWARE (BIOS): POST (Power-On Self Test)
      |   RAM, CPU, keyboard, graphics, devices check
      |   fail hua to beep codes / error
      v
 3. Boot device dhoondhna (boot order: SSD/HDD, USB, network ...)
      |
      v
 4. MBR (pehla 512-byte sector) RAM mein load hota hai, control usko milta hai
      |   (BIOS usse memory address 0x7C00 par load karta hai)
      v
 5. BOOTLOADER (GRUB / Windows Boot Manager): MBR chhota hai, to ye
      |   bade stage-2 bootloader ko load karta hai
      |   OS select menu (dual boot), kernel + initramfs load
      v
 6. KERNEL load hota hai RAM mein, khud ko initialize karta hai
      |   (memory, CPU, drivers, root file system mount)
      v
 7. KERNEL pehla user process start karta hai: init / systemd (PID 1)
      |   services start (network, login, GUI)
      v
 8. LOGIN prompt / Desktop ready
```

### (b) UEFI boot (modern)

```
 Power On -> UEFI firmware -> POST/hardware init
          -> boot manager GPT disk ke ESP (EFI System Partition, FAT32) ko padhta hai
          -> seedha .efi bootloader file load karta hai
             (e.g. \EFI\BOOT\BOOTX64.EFI, grubx64.efi, bootmgfw.efi)
          -> (Secure Boot ho to signature verify)
          -> Bootloader -> Kernel -> init/systemd -> Login
```

UEFI mein **MBR ka boot code chalane ki zaroorat nahi**, firmware khud file system samajhkar `.efi` files padhta hai.

### (c) MBR structure (512 bytes)

```
 +---------------------------+---------------------+----------------+
 | Boot code (bootstrap)     | Partition table     | Boot signature |
 |   446 bytes               | 4 x 16 = 64 bytes   | 2 bytes (0x55AA)|
 +---------------------------+---------------------+----------------+
                       Total = 446 + 64 + 2 = 512 bytes
```

- MBR mein sirf **4 primary partitions** (ya 3 primary + 1 extended jisme logical partitions).
- **GPT (GUID Partition Table)** modern replacement hai (UEFI ke saath usually).

### (d) 🔢 Mini numericals: MBR aur GPT ki disk size limit

**Solved Example 1: MBR ki 2 TB limit kyun?**
- MBR sector address (LBA) **32-bit** ka hota hai ⇒ maximum **2³² sectors**
- Har sector = 512 bytes = 2⁹ bytes
- Max size = 2³² × 2⁹ = **2⁴¹ bytes = 2 TiB** (≈ 2.2 TB decimal) ✅

**Solved Example 2: GPT ki limit**
- GPT **64-bit LBA** ⇒ 2⁶⁴ sectors × 512 B = 2⁶⁴ × 2⁹ = **2⁷³ bytes**
- 2⁷⁰ bytes = 1 ZiB, to 2⁷³ = **8 ZiB** (≈ **9.4 ZB** decimal) ✅ (practically unlimited)

**Practice problems:**
1. MBR (32-bit LBA) agar **4096-byte sectors** use kare to max disk size?
2. MBR partition table mein har entry 16 bytes ki hai. 64 bytes mein kitni entries? (Isse 4-primary-partition limit samjho.)
3. GPT (64-bit LBA) mein **4096-byte sectors** ke saath max size?

**Answers:**
1. 2³² × 4096 = 2³² × 2¹² = 2⁴⁴ bytes = **16 TiB**
2. 64 / 16 = **4 entries**
3. 2⁶⁴ × 2¹² = 2⁷⁶ bytes = 2⁷⁶ / 2⁷⁰ = 2⁶ = **64 ZiB**

### (e) BIOS vs UEFI (⭐ frequently asked)

| | **BIOS (Basic Input/Output System)** | **UEFI (Unified Extensible Firmware Interface)** |
|---|---|---|
| Era | Purana (1980s se) | Modern (BIOS ka successor) |
| CPU mode | **16-bit real mode** (1 MB addressable) | **32/64-bit** mode |
| Partition scheme | **MBR** | **GPT** (mostly) |
| Max disk size | **2 TiB** | ~**9.4 ZB** (practically unlimited) |
| Partitions | 4 primary | Typically **128** |
| Boot method | MBR ka boot code chalata hai | `.efi` bootloader file ESP se load karta hai |
| **Secure Boot** | ❌ | ✅ (signed bootloaders verify) |
| Speed | Slower boot | **Faster** boot |
| Interface | Text-based menu, keyboard | Graphical, mouse support |
| Extras | Limited | Network boot, drivers, shell, extensible |
| Settings store | CMOS (battery-backed) | NVRAM |

> 📌 UEFI mein **CSM (Compatibility Support Module)** hota hai jisse legacy BIOS-style boot bhi chal sakta hai.
> 📌 **CMOS** = chhoti battery-backed memory jisme BIOS settings (date/time, boot order) save hoti hain. CMOS battery dead ho to time reset hota hai.

### (f) Bootloader vs Bootstrap vs Kernel

| | **Bootstrap program (firmware)** | **Bootloader** | **Kernel** |
|---|---|---|---|
| Kahan hai | ROM / flash (BIOS/UEFI) | Disk (MBR/ESP, /boot) | Disk, boot ke baad RAM mein |
| Kaam | Hardware init, bootloader dhoondhna | **Kernel ko RAM mein load** karna | OS chalana |
| Examples | BIOS, UEFI | **GRUB**, Windows Boot Manager | Linux kernel, `ntoskrnl.exe` |

**Linux boot chain:** Firmware → **GRUB** → **kernel (vmlinuz) + initramfs** → **systemd (PID 1)** → services → login.
**Windows boot chain (UEFI):** Firmware → Windows Boot Manager (`bootmgfw.efi`) → `winload.efi` → `ntoskrnl.exe` → services → logon.

### (g) Linux commands (boot related)

| Command | Kya karta hai |
|---|---|
| `who -b` | System last kab boot hua |
| `dmesg \| less` | Kernel ke boot messages |
| `journalctl -b` | Current boot ke logs (systemd) |
| `systemd-analyze` | Boot mein kitna time laga |
| `ls /sys/firmware/efi` | Ye folder ho to system **UEFI** mode mein boot hua |

## ❌ Common mistakes & confusions (1.7)

- **BIOS = bootloader** ❌. BIOS firmware hai, bootloader (GRUB) alag program hai jo disk par rehta hai.
- **"OS ROM mein stored hota hai"** ❌. Sirf **bootstrap/firmware** ROM/flash mein hota hai. OS disk par hota hai.
- **MBR = Master Boot Record (boot sector)**, **not** "Main Boot Record".
- **UEFI sirf BIOS ka naya naam hai** ❌. Architecturally alag hai (GPT, Secure Boot, `.efi` apps).
- **Kernel panic (Linux) / BSOD (Windows)** boot ya runtime par critical kernel error ka result hai.

---

# 1.8 Shell

## 1️⃣ Ye kya hai?

**Shell** ek **command interpreter** hai: wo program jo user se commands leta hai, unhe **interpret** karta hai, aur **kernel ko system calls ke through execute** karwata hai. Isse OS ka **outer layer** (kernel ke around "shell", jaise nut ke aas-paas chhilka) samjho.

- **CLI shell:** text commands (bash, zsh, cmd, PowerShell).
- **GUI shell:** graphical (Windows Explorer, GNOME Shell).

**Popular shells:** `sh` (Bourne shell), **`bash`** (Bourne Again SHell, Linux ka default), `zsh` (macOS default), `csh`, `ksh`, `fish`. Windows: `cmd.exe`, **PowerShell**.

## 2️⃣ Analogy: Translator / Waiter 🗣️

Aap Hindi mein bolte ho, kernel sirf "system call" ki language samajhta hai. **Shell translator** hai: aapka command samajh ke kernel ko sahi system calls bhejta hai aur result aapko dikhata hai.

## 3️⃣ Kyun zaroori hai?

- Kernel seedha user se baat nahi karta, use **user-friendly interface** chahiye.
- **Automation:** commands ko file mein likhkar **shell scripts** bana sakte hain.
- **Power users** ke liye GUI se zyada fast aur flexible (pipes, redirection, wildcards).

## 4️⃣ Kaise kaam karta hai?

Shell ka loop (REPL jaisa):

```
        +------------------------------------------------+
        |  1. PROMPT dikhao   ($ )                       |
        |  2. COMMAND padho   (jaise: ls -l)             |
        |  3. PARSE karo: words mein todo, wildcards (*),|
        |     variables ($HOME), pipes (|), redirection  |
        |  4. Built-in command? (cd, exit, export)       |
        |        |                         |             |
        |       Haan                      Nahi           |
        |   Shell KHUD chalata hai     5. fork() -> CHILD|
        |                              6. child: exec()  |
        |                                 program load   |
        |                              7. parent: wait() |
        |  8. Wapas step 1 (naya prompt)                 |
        +------------------------------------------------+
```

**Khaas baat: `cd` built-in kyun hota hai?** ⭐ (interview favourite)
Agar `cd` alag program hota to **child process** ki working directory badalti, aur child khatam hote hi sab khatam. **Parent (shell)** ki directory wahi rehti. Isliye `cd` ko **shell khud (built-in)** chalata hai, taaki **shell ke apne process ki** directory badle. Isi tarah `exit`, `export` bhi built-in hain.

### Shell vs Terminal vs Kernel

| | **Terminal (emulator)** | **Shell** | **Kernel** |
|---|---|---|---|
| Kya hai | Text window/program jo input-output dikhata hai | **Command interpreter** program | OS ka core |
| Kaam | Keyboard input shell ko dena, shell ka output dikhana | Commands samajhna aur chalana | Hardware control, system calls handle |
| Example | GNOME Terminal, Windows Terminal, iTerm | bash, zsh, PowerShell | Linux kernel |

### Mini shell in C (fork → exec → wait ka preview)

*(fork, exec, wait ka poora detail Section 2 mein, abhi bas shell ki working samjho.)*

```c
/* minishell.c -- ek chhota shell: prompt -> read -> fork -> exec -> wait
   Compile: gcc minishell.c -o minishell                                  */
#include <stdio.h>
#include <stdlib.h>
#include <string.h>
#include <unistd.h>
#include <sys/wait.h>

int main(void) {
    char line[256];
    char *args[32];

    while (1) {
        printf("mysh> ");                           /* 1. prompt */
        fflush(stdout);
        if (!fgets(line, sizeof line, stdin)) break; /* 2. command padho (EOF = Ctrl+D) */

        int i = 0;                                  /* 3. parse: words mein todo */
        for (char *t = strtok(line, " \t\n"); t && i < 31; t = strtok(NULL, " \t\n"))
            args[i++] = t;
        args[i] = NULL;
        if (i == 0) continue;                       /* khaali line */

        if (strcmp(args[0], "exit") == 0) break;    /* built-in: exit */
        if (strcmp(args[0], "cd") == 0) {           /* built-in: cd (shell ke apne process mein) */
            if (i < 2 || chdir(args[1]) != 0) perror("cd");
            continue;
        }

        pid_t pid = fork();                         /* 4. naya child process */
        if (pid == 0) {
            execvp(args[0], args);                  /* 5. child: program load karo */
            perror("command not found");            /* exec fail hua to hi yahan aayega */
            exit(1);
        } else if (pid > 0) {
            wait(NULL);                             /* 6. parent: child ka wait */
        } else {
            perror("fork");
        }
    }
    printf("\nBye!\n");
    return 0;
}
```

**Ek interactive session ka transcript** (code compile karke test kiya gaya; `mysh>` ke baad wali cheezein aapke type kiye commands hain, baaki output hai):

```
mysh> echo hello OS
hello OS
mysh> cd /tmp
mysh> pwd
/tmp
mysh> foobar
command not found: No such file or directory
mysh> exit

Bye!
```

### Shell ke Linux commands

| Command | Kya batata hai |
|---|---|
| `echo $SHELL` | Aapka default login shell |
| `cat /etc/shells` | System par available valid shells |
| `type cd` → `cd is a shell builtin` | Command built-in hai ya external program |
| `type ls` → `ls is /usr/bin/ls` | Ye external program hai |

(Pipes, redirection, shell scripting: Section 13.)

## ❌ Common mistakes & confusions (1.8)

- **Shell = Kernel** ❌. Shell ek **user-mode program** hai jo kernel se baat karta hai.
- **Shell = Terminal** ❌. Terminal window hai, shell andar chalne wala interpreter.
- **Shell ek hi hota hai** ❌. Kai shells hain, user switch kar sakta hai.
- **Sab commands external programs hain** ❌. `cd`, `exit`, `export` built-in hain.

---

# 🎤 Interview Corner (Part B)

🔥 = very frequently asked   ⭐ = sometimes asked

**Q1 🔥 System call kya hai aur kyun zaroori hai?**
> "System call user program aur kernel ke beech ka controlled interface hai. User mode mein privileged kaam, jaise file read ya process creation, direct nahi ho sakte, isliye program system call se kernel se request karta hai. Isse protection aur abstraction dono milte hain."

**Q2 🔥 System call kaise kaam karta hai? Steps batao.**
> "Program library wrapper call karta hai. Wrapper system call number aur arguments registers mein rakhta hai aur trap instruction chalata hai. CPU kernel mode mein jaata hai, kernel system call table se number ke through handler dhoondhta hai, arguments validate karta hai, kaam karta hai, result return karta hai, aur phir CPU wapas user mode mein aata hai."

**Q3 🔥 System calls ke types batao.**
> "Chhe categories hain: process control (fork, exec, wait, exit), file management (open, read, write, close), device management (ioctl), information maintenance (getpid, sleep), communication (pipe, shmget), aur protection (chmod, chown)."

**Q4 🔥 System call aur library function (API) mein kya fark hai?**
> "Library function user mode ka function hai jo portability aur convenience deta hai, aur kabhi system call karta hai kabhi nahi. System call kernel ka entry point hai jisme mode switch hota hai, isliye costly hota hai. Jaise printf library function hai jo andar write system call karta hai."

**Q5 🔥 Interrupt aur trap mein fark?**
> "Interrupt external hardware se aata hai aur asynchronous hota hai, jaise keyboard ya timer. Trap ya exception CPU ya running program ke andar se synchronous hota hai, jaise divide by zero, page fault ya system call."

**Q6 🔥 Interrupt aane par kya hota hai?**
> "CPU current instruction poori karta hai, state save karta hai, kernel mode mein jaata hai, interrupt vector table se ISR ka address uthata hai, ISR chalata hai, phir saved state restore karke interrupted program ko wahin se resume karata hai."

**Q7 🔥 Monolithic kernel aur microkernel mein fark?**
> "Monolithic mein sab services kernel space mein hoti hain, communication function calls se hoti hai, isliye fast hai par ek driver ka bug poora system gira sakta hai. Microkernel mein sirf basic cheezein kernel mein hoti hain, baaki services user space servers hain jo message passing se baat karte hain. Ye zyada reliable aur secure hai par slower."

**Q8 ⭐ Layered approach ke fayde aur nuksaan?**
> "Fayde: simplicity, modularity, har layer alag test ho sakti hai. Nuksaan: layers define karna mushkil, aur request kai layers se guzarti hai to performance overhead."

**Q9 🔥 Booting process explain karo.**
> "Power on par CPU firmware, yaani BIOS ya UEFI, se start hota hai. POST hota hai, boot device milta hai, bootloader load hota hai, bootloader kernel ko RAM mein load karta hai, kernel khud ko initialize karke pehla process, init ya systemd, start karta hai, aur phir login ya desktop aata hai."

**Q10 ⭐ BIOS aur UEFI mein fark?**
> "BIOS purana 16-bit firmware hai jo MBR use karta hai aur 2 TB tak disk support karta hai. UEFI modern hai, 32/64-bit hai, GPT use karta hai, Secure Boot, fast boot aur bade disks support karta hai, aur ESP se .efi bootloader seedha load karta hai."

**Q11 ⭐ Bootloader kya hai aur kyun chahiye?**
> "Bootloader wo program hai jo kernel ko disk se RAM mein load karke control deta hai, jaise GRUB. Firmware itna chhota aur limited hota hai ki seedha OS load nahi kar sakta, aur bootloader dual-boot jaise options bhi deta hai."

**Q12 🔥 Shell kya hai? `cd` built-in kyun hota hai?**
> "Shell command interpreter hai jo commands leke system calls ke through kernel se chalwata hai. Zyadatar commands ke liye shell fork karke child mein exec karta hai. cd built-in isliye hai kyunki wo shell ke apne process ki working directory badalta hai. Agar child mein chalta to sirf child ki directory badalti aur parent ki nahi."

### 🪤 Cross-question traps

**Trap 1:** *"printf ek system call hai na?"*
→ **Nahi.** `printf` C library function hai (formatting + buffering). Andar se `write()` system call hota hai.

**Trap 2:** *"Har system call ke saath context switch hota hai?"*
→ **Nahi.** Mode switch hota hai (user ↔ kernel), wahi process chalta rehta hai. Context switch tab hota hai jab scheduler doosra process chunta hai (jaise blocking call ke baad).

**Trap 3:** *"Microkernel chhota hai, to zyada fast hoga na?"*
→ **Nahi.** Services user space mein hain aur message passing ka overhead hota hai, isliye aam taur par monolithic se slow. Fayda reliability, security aur modularity ka hai.

**Trap 4:** *"OS ROM mein stored hota hai?"*
→ **Nahi.** Sirf firmware/bootstrap ROM ya flash mein hota hai. OS disk par hota hai aur boot ke waqt RAM mein load hota hai.

---

# 📝 MCQ Practice (Part B)

**Q1.** System call ka use kya hai?
(A) Hardware ko directly program karna  (B) User program ka kernel se service maangna  (C) Compiler ko call karna  (D) Memory format karna
**Ans: (B)**: System call user mode program ka kernel service ke liye controlled entry point hai.

**Q2.** Niche mein se kaun sa ek system call hai?
(A) `printf()`  (B) `strlen()`  (C) `fork()`  (D) `sqrt()`
**Ans: (C)**: baaki teen C library functions hain.

**Q3.** Divide by zero kis tarah ka event hai?
(A) Hardware interrupt (device se)  (B) Trap / exception  (C) DMA transfer  (D) Polling
**Ans: (B)**: CPU ke andar, running instruction se, synchronous.

**Q4.** Kisi interrupt ke ISR ka address kahan se milta hai?
(A) Page table  (B) PCB  (C) Interrupt Vector Table  (D) File allocation table
**Ans: (C)**: IVT/IDT mein interrupt number se ISR ka address.

**Q5.** Microkernel architecture mein file system aur device drivers kahan chalte hain?
(A) Kernel mode, kernel ke andar  (B) User space mein servers ke roop mein  (C) BIOS mein  (D) Hardware mein
**Ans: (B)**: microkernel sirf minimal services kernel mein rakhta hai.

**Q6.** Kaun sa kernel structure aam taur par sabse kam communication overhead deta hai?
(A) Microkernel  (B) Layered  (C) Monolithic  (D) Client-server
**Ans: (C)**: components seedha function calls se baat karte hain.

**Q7.** Linux kernel kis type ka hai?
(A) Pure microkernel  (B) Monolithic (loadable modules ke saath)  (C) Layered  (D) Exokernel
**Ans: (B)**

**Q8.** Bootstrap program kahan stored hota hai?
(A) Hard disk ke last sector mein  (B) RAM mein  (C) ROM / flash (firmware) mein  (D) Cache mein
**Ans: (C)**: RAM volatile hai aur OS abhi load nahi hua, isliye firmware mein.

**Q9.** MBR ke 512 bytes mein partition table kitne bytes ka hota hai?
(A) 16  (B) 64  (C) 446  (D) 512
**Ans: (B)**: 4 entries × 16 bytes. (446 + 64 + 2 = 512)

**Q10.** `cd` command shell ka built-in kyun hai?
(A) Kyunki ye bahut fast hai  (B) Kyunki ye shell ke apne process ki working directory badalta hai  (C) Kyunki kernel ise support nahi karta  (D) Kyunki ye ek system call hai
**Ans: (B)**: child process parent ki directory nahi badal sakta.

**Q11.** Layered OS mein ek layer kis layer ki services use kar sakti hai?
(A) Sirf upar wali  (B) Sirf neeche wali  (C) Kisi bhi  (D) Koi nahi
**Ans: (B)**: layer N sirf lower layers ko call karti hai.

**Q12.** Niche mein se kaun sa feature UEFI mein hai par legacy BIOS mein nahi?
(A) 16-bit real mode only  (B) 2 TB disk limit  (C) Secure Boot  (D) MBR-only boot
**Ans: (C)**

---

# ⚡ Quick Revision Cheat-sheet (Part B)

- **System call** = user program ka kernel service ke liye **controlled entry** (trap). **API/library function ≠ system call** (`printf` library, `write` syscall).
- **Steps:** syscall number + args registers mein → trap instruction → kernel mode → **system call table** → validate → kaam → result → return to user mode.
- **6 types:** process control, file mgmt, device mgmt, information maintenance, communication, protection.
- **Interrupt** = hardware, **asynchronous**, ISR via **IVT/IDT**. **Trap/exception** = CPU/software, **synchronous** (divide by zero, page fault, syscall). Page fault = recoverable **fault**.
- **Monolithic** (fast, big, UNIX/Linux) · **Layered** (simple, slow, THE OS) · **Microkernel** (small, reliable, slower, QNX/MINIX/Mach) · **Hybrid** (Windows NT, macOS XNU) · Linux = **monolithic + loadable modules**.
- **Boot:** Power on → **BIOS/UEFI + POST** → boot device → **bootloader (GRUB)** → **kernel** → **init/systemd (PID 1)** → login. **MBR = 446 + 64 + 2 = 512 bytes**, 2 TiB limit, 4 primary partitions. **UEFI = GPT, Secure Boot, ESP, .efi**.
- **Shell** = command interpreter (user-mode program). Loop: prompt → read → parse → **fork + exec + wait** (ya built-in). **`cd` built-in** kyunki shell ke apne process ki directory badalni hai.

---

## ✅ Section 1 (Introduction to OS) complete!

**Aapne ye cover kiya:** OS basics, types of OS, kernel vs OS, user/kernel mode, system calls, interrupts & traps, kernel structures, booting (BIOS/UEFI), shell.

## ➡️ Next: Section 2: Process Management (Part A)

**Program vs Process, process memory layout (stack/heap/data/text), process states aur state diagram, PCB, context switching, long/short/medium-term schedulers, dispatcher.**

Ready ho to **"next"** bolo. 🚀
