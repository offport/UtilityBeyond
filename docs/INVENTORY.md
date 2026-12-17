# Utility Beyond: Field Index

Utility Beyond is one 1 TB Ventoy multiboot drive carrying 33 bootable systems, 40 portable tools and 5 remote access tools. ISO images were checked against the publishers' checksums; tools against their code signatures.

Generated 2026-12-15.

## Drive layout (GPT)

| # | Volume label | Size | Purpose |
|---|---|---|---|
| 1 | `UB-BOOT` | 150 GB, exFAT | Ventoy data: bootable images and this README. |
| 2 | `VTOYEFI` | 32 MB | Ventoy boot loader. Never touch. |
| 3 | `UB-TOOLS` | 40 GB, exFAT | `\Tools`, `\RemoteAccess`, `\Docs`. |
| 4 | `UB-FILES` | rest of the drive, exFAT | General storage. |

Never run `diskpart clean` on this drive, and never turn on the drive's built-in hardware encryption: either one breaks booting.

## What is on the drive

| Volume and path | Contents |
|---|---|
| `UB-BOOT` `\*.iso` | Bootable images. Boot from the drive and the Ventoy menu lists them. |
| `UB-BOOT` `\ventoy\ventoy.json` | Boot menu names (one per image) and the boot theme settings. |
| `UB-BOOT` `\ventoy\theme\multiboot` | The boot menu theme: Utility Beyond logo and name, JetBrains Mono fonts and colours matching the Field Guide. |
| `UB-TOOLS` `\Tools` | Portable tools, one folder each. |
| `UB-TOOLS` `\RemoteAccess` | Portable remote access tools. |
| `UB-TOOLS` `\RemoteAccess\Remote-Access-Guide.html` | Features of each remote access tool and when to use which. |
| `UB-TOOLS` `\Docs\USB-Field-Guide.html` | Interactive guide: search a task (e.g. "forgot password"), filter by OS, click any result for a rich card (what it is, how to run, a step-by-step tutorial with a diagram where it helps, tips, source). Offline, no AI. |
| `UB-TOOLS` `\Docs\USB-Toolkit.html` | This index as a printable web page, with collapsible tables. |
| `UB-TOOLS` `\Docs\UPDATE-PROMPT.txt` | A prompt to paste into an AI agent to update everything here. |
| `UB-BOOT` `\README.md` | This file. |

## Bootables (33, 126.79 GB)

| Image | What it is | Best use | Size |
|---|---|---|---|
| Security Onion 2.4.211 | Linux platform for threat hunting, security monitoring and log management. | Stand up a live IDS with full packet capture and log analysis to investigate suspicious traffic. | 14.42 GB |
| Tsurugi Linux 26.03 | DFIR distribution packed with digital‑forensics and incident‑response tools. | Acquire and examine a disk image from a compromised machine without altering the evidence. | 10.98 GB |
| Qubes OS R4.3.2 | Security OS that isolates work into separate Xen virtual machines. | Open a risky attachment in a disposable VM that leaves the rest of the system untouched. | 7.88 GB |
| Windows 11 26H2 | Microsoft's latest Windows 11, Enterprise evaluation build. | Clean install on a new PC, or a 90‑day test VM without a licence key. | 7.66 GB |
| Parrot Security 7.5 | Debian‑based pentesting and privacy distro, a lighter cousin of Kali. | Run an authorised security assessment with anonymity and crypto tools alongside. | 7.24 GB |
| Ubuntu 26.10 Desktop | Latest Ubuntu desktop Linux: live session plus installer. | Boot live to pull files off a PC whose Windows will not start. | 6.16 GB |
| Windows 10 22H2 | Final Windows 10 feature release. | Reinstall or repair older hardware that cannot run Windows 11. | 5.72 GB |
| Kali Linux 2026.3 | Penetration‑testing distro with hundreds of security tools, live. | Run an authorised Wi‑Fi or network assessment with nothing installed. | 5.53 GB |
| BlackArch Linux Slim 2023.05 | Arch-based penetration-testing live system with a very large tool repository. | Reach a niche security tool that Kali and Parrot do not carry. | 5.46 GB |
| Windows Server 2016 Eval | Windows Server 2016 evaluation, Standard and Datacenter. | Build a lab domain controller to practise Active Directory on an older release. | 6.49 GB |
| Windows Server 2025 Eval | Windows Server 2025 evaluation, Standard and Datacenter. | Test the newest server release and its roles in a VM. | 5.60 GB |
| Windows Server 2019 Eval | Windows Server 2019 evaluation, Standard and Datacenter. | Stand up DNS, IIS or Hyper-V in a lab on a widely used release. | 4.93 GB |
| Windows Server 2022 Eval | Windows Server 2022 evaluation, Standard and Datacenter. | Practise a modern server role before deploying it for real. | 4.70 GB |
| CAINE 14.0 | Italian computer‑forensics live distro; mounts disks read‑only by default. | Image and examine a suspect drive with a guarantee you never write to it. | 3.88 GB |
| Hiren's BootCD PE | Windows PE rescue desktop full of repair utilities. | Reset a forgotten local Windows password or fix a broken boot record. | 3.86 GB |
| Debian 13 Live | The rock‑stable upstream Linux, GNOME live session plus installer. | A no‑surprises general‑purpose Linux for a server or an older laptop. | 3.56 GB |
| Linux Mint 22.3 | Approachable Ubuntu‑based desktop with the Cinnamon interface. | Hand an ex‑Windows user a familiar desktop that runs well on modest hardware. | 2.88 GB |
| Fedora 45 Workstation | Red Hat's leading‑edge desktop Linux with the newest GNOME. | Develop on current kernels and toolchains close to what enterprise Linux will ship. | 2.72 GB |
| Ubuntu 26.10 Server | Minimal headless Ubuntu for servers. | Turn a spare box into a home server or Docker host. | 2.70 GB |
| TrueNAS 27.0 | ZFS network‑attached‑storage OS, installs to a dedicated box. | Turn spare drives into a resilient NAS with snapshots and network shares. | 2.52 GB |
| OPNsense 26.7 | FreeBSD‑based firewall and router platform with a web interface. | Build your own firewall/router on a small PC with two network ports. | 1.96 GB |
| Tails 7.19 | Amnesic privacy OS that sends all traffic through Tor. | Work on someone else's computer and leave no trace on its disk. | 1.77 GB |
| Proxmox VE 9.3 | Bare‑metal hypervisor for KVM virtual machines and LXC containers. | Convert an old PC into a virtualisation host with a web console. | 1.68 GB |
| Rescuezilla 2.6.2 | Graphical disk imaging and cloning, compatible with Clonezilla images. | Back up a whole disk through a wizard, or open an image to pull out one file. | 1.48 GB |
| SystemRescue 13.03 | Arch‑based rescue toolkit for Linux and Windows systems. | chroot into a broken Linux install, repair GRUB, or image a failing disk with ddrescue. | 1.34 GB |
| OpenMediaVault 8.3.1 | Debian-based NAS system with a web interface; installs to a dedicated PC. | Turn an old PC or mini PC with mixed disks into a simple home NAS with SMB shares. 64-bit PCs only, not ARM boxes. | 1.16 GB |
| GParted Live | Live disk for partitioning and resizing. | Shrink a Windows partition to make room for a dual boot. | 0.67 GB |
| Kaspersky Rescue Disk | Bootable antivirus that scans Windows from outside. | Clean a PC so infected that scanners inside Windows are blocked. Update its databases online first. | 0.66 GB |
| Clonezilla Live | Disk and partition imaging and cloning. | Clone an old HDD to a new SSD, or take a full image before a risky change. | 0.49 GB |
| ShredOS 0.43.1 | Secure disk wipe: boots straight into nwipe. | Overwrite a drive before selling or recycling it. Unplug the drives you want to keep first. | 0.33 GB |
| FreeDOS 1.4 Live | Open-source DOS for firmware flashers and old vendor utilities. | Flash a BIOS that ships as a DOS program. Legacy BIOS boot only; put the flasher on a FAT32 stick. | 0.29 GB |
| Kon‑Boot 2in1 3.9 | Login bypass: patches the kernel in memory at boot so a local Windows account signs in with no password (that boot only; nothing on disk is changed). A commercial tool; the image is built from a purchased installer. | Get back into your own PC after forgetting the local password. Needs Secure Boot off; works best on legacy/older UEFI. | 0.05 GB |
| Memtest86+ 9.10 | Standalone RAM tester. | Leave it running overnight to prove or rule out bad memory behind random crashes. | 0.01 GB |

## Tools (40, 6.10 GB)

**archive** means the tool is kept zipped so antivirus leaves it alone: unzip before use. **installer** means it is a setup program, not a run-from-USB build.

| Tool | What it does | Best use / example | Size |
|---|---|---|---|
| 7‑Zip | File archiver for 7z, zip, rar, tar and more. | Open an ISO or installer as an archive and pull out one file: `7z x file.iso -oOut` | 6 MB |
| Angry IP Scanner | Fast scanner for live hosts and open ports on an IP range. | Scan `192.168.1.0/24` to list every device on an unfamiliar network. | 3 MB |
| BleachBit | Frees disk space and shreds files and usage traces. | Clear browser traces and wipe free space before handing a PC to someone else. | 49 MB |
| Brave | Chromium-based browser with ad and tracker blocking built in. | Run `Start Brave.cmd`; the profile stays on the drive. | 549 MB |
| CPU‑Z | Detailed CPU, motherboard and memory report. | Read the exact RAM module type and free slots before buying an upgrade. | 13 MB |
| CrystalDiskInfo | Reads SMART health data from hard disks, SSDs and NVMe drives. | Check whether a slow or noisy disk is failing before you trust it with data. | 19 MB |
| CyberChef | Offline browser app for encoding, decoding, crypto and data analysis. | Paste an unknown Base64 or hex blob and let the `Magic` recipe unpick the layers. | 80 MB |
| DB Browser (SQLite) | Visual editor for SQLite and SQLCipher databases. | Open a browser's `History` file or an app's `.db` and query it with SQL. | 49 MB |
| Display Driver Uninstaller | Removes NVIDIA, AMD and Intel graphics drivers completely. | In Safe Mode, clean out a broken graphics driver, then install a fresh one. | 3 MB |
| draw.io Desktop | Offline diagram editor: flowcharts, network maps, architecture diagrams. | Draw a network diagram on a PC with no internet; files stay local as `.drawio` and export to PNG, SVG or PDF. | 450 MB |
| Emsisoft Emergency Kit | On‑demand malware scanner and remover. | Second‑opinion scan of a suspect PC straight from the stick. | 750 MB |
| Everything | Instant filename search across every NTFS drive. | Type `ext:kdbx` or `*.pst` and see every match on the machine at once. | 3 MB |
| Firefox | Mozilla Firefox running from the drive with its own profile. | Run `Start Firefox.cmd` to download drivers on a PC whose own browser is broken. | 362 MB |
| Git | Version control; PortableGit includes a full Bash shell. | `git clone` a repo on a machine with nothing installed; Git Bash also gives you grep, ssh and curl. | 420 MB |
| Google Chrome | Google Chrome running from the drive with its own profile. | Run `Start Chrome.cmd` when a web app or admin console needs Chrome. | 510 MB |
| Gpg4win (**installer**) | GnuPG encryption suite with the Kleopatra key manager. | Check a download against its `.sig` file, or encrypt a file to someone's public key. | 43 MB |
| Hashcat (**archive**) | GPU password‑recovery and password‑audit tool. | Measure how well your own organisation's password policy holds up in an authorised audit. | 22 MB |
| HWMonitor | Live temperatures, voltages and fan speeds. | Watch CPU temperature under load to diagnose overheating or a dead fan. | 6 MB |
| John the Ripper (**archive**) | Password‑audit tool, jumbo build, many formats. | Recover the password of your own old archive or document when you have forgotten it. | 62 MB |
| KeePassXC | Offline password manager with an encrypted local vault. | Carry your vault on the stick and auto‑type logins on any PC, with no cloud account. | 137 MB |
| mRemoteNG | Tabbed remote‑connection manager for RDP, SSH, VNC and more. | Keep every server you manage in one window, grouped in folders. | 81 MB |
| Nmap (**archive**) | Network mapper: host discovery and service inventory. | Inventory your own network to find forgotten devices and services that should not be exposed. | 22 MB |
| Notepad++ | Light text and source‑code editor. | Open a huge log, search it with a regular expression, compare two config files. | 27 MB |
| O&O ShutUp10++ | Privacy and telemetry switches for Windows 10 and 11. | Apply the recommended preset on a fresh Windows install; it can undo every change. | 82 MB |
| PuTTY | SSH, Telnet and serial client with file‑transfer tools. | SSH into a server, or open a `COM` port to configure a switch or router by serial cable. | 7 MB |
| Python 3.14 | Portable Python with pip and a starter set of packages (requests, pandas, scapy, paramiko, cryptography and more). | `python -m http.server 8000` shares a folder over the LAN; `python -m pip install name` adds a package to the stick. | 315 MB |
| Rufus | Writes a bootable USB from an ISO. | Make a single‑purpose installer stick for someone else from an ISO on this drive. | 2 MB |
| SumatraPDF | Fast reader for PDF, ePub and comic files. | Read manuals on a locked‑down PC that has no PDF reader. | 19 MB |
| Sysinternals | Microsoft's Windows troubleshooting suite, 160+ tools. | Autoruns plus Process Monitor show what starts with Windows and what each process touches. | 450 MB |
| System Informer | Process and resource viewer, successor to Process Hacker. | See per‑process network and disk activity, and which service lives in which svchost. | 51 MB |
| TestDisk & PhotoRec | Recovers lost partitions and deleted files. | PhotoRec brings photos back from a memory card that was formatted by mistake. | 87 MB |
| Tor Browser | Hardened Firefox that routes traffic through Tor. | Run `Start Tor Browser.cmd` on a borrowed PC; history stays on the stick. | 352 MB |
| TreeSize Free | Folder sizes as a sorted tree. | Run as administrator on `C:` to find the folder that filled the disk. | 60 MB |
| VeraCrypt (**installer**) | Disk and container encryption. | Keep sensitive files in an encrypted container on this stick (mounting needs admin rights). | 42 MB |
| VS Code | Extensible code editor. | Edit code and configs on any machine; a `data` folder beside `Code.exe` keeps settings on the stick. | 961 MB |
| WinDirStat | Disk usage as a coloured treemap. | Spot one giant file at a glance. | 8 MB |
| WinSCP | Graphical SFTP, SCP and FTP client with a two-pane file manager. | Drag files to and from a Linux server; saved sites live in `WinSCP.ini` on the drive. | 20 MB |
| Wireshark (**installer**) | Network protocol analyser. | Open a capture and filter on `dns` to see which names a machine looked up. | 86 MB |
| WizTree | Very fast disk‑space analyser that reads the NTFS file table. | Scan a multi‑terabyte drive in seconds and sort by largest file. | 20 MB |
| Ventoy | The tool that built this drive. | Run `Ventoy2Disk.exe` and choose Update to refresh the boot loader without touching the ISOs. | 18 MB |

### PuTTY: 6 programs

| Program | What it does | Example |
|---|---|---|
| PuTTY | The interactive SSH, Telnet and serial terminal. | Save a session per host so one double‑click connects. |
| PSCP | Secure copy from the command line. | `pscp file.txt user@host:/tmp/` |
| PSFTP | Interactive SFTP client. | Browse a server and `get` or `put` files. |
| Plink | Command‑line connection tool for scripts. | Run one remote command from a batch file. |
| PuTTYgen | Creates and converts SSH key pairs. | Generate an Ed25519 key, or convert `.pem` to `.ppk`. |
| Pageant | SSH agent that holds your keys in memory. | Type the key passphrase once per session. |

### Sysinternals: 34 key utilities

| Program | What it does | Example |
|---|---|---|
| Process Explorer | Task Manager on steroids: process tree, handles, DLLs. | Find which process holds a file you cannot delete. |
| Process Monitor | Live log of file, registry, process and network activity. | Filter on one program to see why it fails with "access denied". |
| Autoruns | Everything set to run at boot and logon. | Hide Microsoft entries and review what is left. |
| PsExec | Runs a program on another computer you administer. | Open a command prompt on a remote server. |
| TCPView | Live TCP and UDP endpoints per process. | See which program is talking to an unknown address. |
| Handle | Lists open handles per process. | `handle report.xlsx` shows who has it open. |
| ListDLLs | DLLs loaded in each process. | Spot an unsigned DLL inside a trusted process. |
| Sysmon | Detailed system activity logging for security monitoring. | Log process creation and network connections to the event log. |
| Sigcheck | Verifies file signatures. | `sigcheck -u -e C:\Windows\System32` lists unsigned files. |
| Streams | Shows NTFS alternate data streams. | Find data hidden behind an ordinary file. |
| SDelete | Securely overwrites files and free space. | `sdelete -z D:` before disposing of a drive. |
| AccessChk | Effective permissions on files, keys and services. | Check what a given account can really write to. |
| AccessEnum | Overview of who can access a folder tree. | Find a folder open to Everyone. |
| Autologon | Sets up automatic logon with an encrypted password. | Kiosk or lab machines. |
| BgInfo | Prints system details on the desktop wallpaper. | Show hostname and IP on every server desktop. |
| Coreinfo | Maps logical CPUs to cores, sockets and features. | Check whether the CPU supports virtualisation. |
| Disk2vhd | Images a running disk to a VHD file. | Turn a physical PC into a virtual machine. |
| DiskView | Graphical sector map of a disk. | See where a file physically sits. |
| Du | Disk usage per folder. | `du -l 1 C:\Users` |
| Junction | Creates and lists NTFS junctions. | Move a folder to another drive without breaking paths. |
| LogonSessions | Lists active logon sessions. | See who else is signed in to a server. |
| ProcDump | Writes a memory dump on crash, hang or CPU spike. | `procdump -c 90 app.exe` captures the moment it spikes. |
| PsInfo | System summary, local or remote. | Uptime, OS build and install date in one command. |
| PsKill | Ends a process by name or ID. | Stop a hung program that Task Manager cannot. |
| PsList | Process and thread statistics. | Watch one process's memory over time. |
| PsLoggedon | Who is logged on to a machine. | Check before you reboot a shared server. |
| PsService | Views and controls services. | Restart a service on a remote server. |
| RAMMap | Breakdown of physical memory use. | Explain where the RAM went when Task Manager cannot. |
| RegJump | Opens regedit at a given key. | Paste a key path and land on it. |
| ShareEnum | Lists network shares and their permissions. | Audit shares on your own domain. |
| Strings | Extracts readable text from a binary. | Look for URLs and paths inside a suspicious file. |
| VMMap | Virtual and physical memory map of a process. | Track down a memory leak. |
| WinObj | Browser for the NT object namespace. | Explore devices, symbolic links and named pipes. |
| ZoomIt | Screen zoom and drawing for presentations. | `Ctrl+1` to zoom, `Ctrl+2` to draw. |

## Remote access (5, 100 MB)

AnyDesk and TeamViewer are free for personal use only.

| Tool | What it does | Best use / example | Size |
|---|---|---|---|
| RustDesk | Open‑source remote desktop in a single exe. | Help a relative: they run it and read you the ID and one‑time password. You can host your own relay server later. | 25 MB |
| MobaXterm Portable | SSH, SFTP, RDP, VNC and an X server in one window. | SSH into a Linux box and get a file browser of the remote side next to the terminal. | 29 MB |
| AnyDesk | Remote desktop in a single exe that runs without installing. | Quick support session with someone non‑technical. | 8 MB |
| TeamViewer QuickSupport | Run‑once module for the person receiving help. | Send them this exe; they run it and give you the ID and password. | 36 MB |
| DWService agent | Agent that lets you control the PC from any web browser. | Choose Run at launch for a one‑off session with nothing left installed. | 2 MB |
