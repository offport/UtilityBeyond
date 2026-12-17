<p align="center">
  <picture>
    <source media="(prefers-color-scheme: dark)" srcset="logo/mark-dark.svg">
    <img src="logo/mark-light.svg" width="300" alt="Utility Beyond logo: a utility belt buckle with a red hub, flanked by two gadget pods">
  </picture>
</p>

<h1 align="center">Utility Beyond</h1>

One external SSD that boots 33 operating systems and rescue environments, carries 40 portable tools, and explains itself with an offline, searchable field guide.

This repository holds the **docs, boot menu theme and build recipe** only. It contains no ISO, no tool and no binary: every image and program is downloaded from its publisher when you build the drive.

![Boot menu](screenshots/boot-menu.png)
*The boot menu (layout preview rendered from the theme files).*

## What it is

Utility Beyond is a 1 TB external SSD set up with [Ventoy](https://www.ventoy.net). You plug it in, boot from it, and pick a system from the menu. Plugged into a running Windows PC it is also a toolbox.

| Part | What it gives you |
|---|---|
| Bootables | Live and installer images: Windows 10 and 11, Windows Server 2016 to 2025, Ubuntu, Debian, Fedora, Mint, Kali, Parrot, Tails, Qubes, Proxmox, TrueNAS, OPNsense, and rescue systems such as Hiren's BootCD PE, Clonezilla, SystemRescue, GParted, Memtest86+ and ShredOS. |
| Portable tools | Ready-to-run folders for disk, network, forensics, encryption and recovery work. |
| Remote access tools | Five portable remote access tools with a guide on when to use which. |
| Field Guide | A single HTML page: type a task ("forgot password", "clone disk"), get the right tool, click for a step-by-step card. Works offline. |
| Boot menu theme | A custom Ventoy theme with the project logo and readable menu names. |

The full list with descriptions, best uses and sizes is in [docs/INVENTORY.md](docs/INVENTORY.md).

## The Field Guide

![Field Guide search](screenshots/field-guide-search.png)
*Search by task.*

![Field Guide card](screenshots/field-guide-card.png)
*Each result opens a card: what it is, how to run it from the drive, a tutorial, tips and the official source.*

![Toolkit index](screenshots/toolkit-index.png)
*The Toolkit index: the printable inventory.*

## What is in this repository

| Path | Contents |
|---|---|
| `docs/USB-Field-Guide.html` | The interactive guide. Its data lives in the `ITEMS`, `TASKS` and `TUT` arrays inside the file. |
| `docs/USB-Toolkit.html` | The inventory page. Tables render from the `META`, `BOOT`, `TOOLS` and `REMOTE` arrays. |
| `docs/Remote-Access-Guide.html` | Comparison of the remote access tools. |
| `docs/INVENTORY.md` | The drive's own README: layout and every item. |
| `docs/BUILD-PROMPT.txt` | A prompt for an AI agent that builds the drive from scratch: it asks which disk to use, downloads and verifies everything from the publishers, and installs the theme and docs. |
| `docs/UPDATE-PROMPT.txt` | A prompt for an AI agent that updates the whole drive. It lists the official source and the check for every item, so it doubles as the download manifest. |
| `boot/ventoy/ventoy.json` | Boot menu names (one alias per image) and the theme settings. |
| `boot/ventoy/theme/multiboot/` | The theme: `theme.txt` and its PNG pieces. The three `.pf2` fonts are not stored here; you generate them (step 5). |
| `theme-kit/` | How the theme is made: `art.html` + `render_art.mjs` (logo strip and heading), `build_pieces.py` (flat pieces), `gen_pf2.py` (TTF to GRUB font), `vm_cycle.ps1` (boot test in VirtualBox). |
| `scripts/` | The PowerShell scripts used to download, verify and copy the images and tools, plus `gen_readme.js` and the Kon-Boot image builder. |
| `logo/` | The project mark and favicons as SVG. |

## Build your own

The quick way: clone this repository, plug in the drive, open an AI agent that can run PowerShell in the cloned folder, and paste [docs/BUILD-PROMPT.txt](docs/BUILD-PROMPT.txt). It asks before it erases anything. The steps below are the same build done by hand.

You need a Windows PC, a USB drive (the layout below assumes 1 TB; anything from 256 GB works with fewer images), Python 3 with Pillow, and Node.js if you want to redraw the artwork.

The scripts are a record of how this drive was built. They contain fixed paths (`C:\UtilityBeyond\ISO`, `C:\UtilityBeyond\work`) and some target the earlier 120 GB stick by its `Ventoy` label. Change the paths and labels at the top of each script before you run it.

### 1. Install Ventoy

1. Download Ventoy from <https://www.ventoy.net> and check its SHA-256.
2. Run `Ventoy2Disk.exe`. In **Option**, choose **Partition Style: GPT**, and in **Partition Configuration** reserve space at the end of the disk for the extra volumes (about 780 GB on a 1 TB drive).
3. Install. This erases the drive.

### 2. Create the volumes

Ventoy creates the first two partitions. Create the others in the reserved space with Disk Management.

| # | Label | Size | Purpose |
|---|---|---|---|
| 1 | `UB-BOOT` | 150 GB, exFAT | Ventoy data partition: the images. Rename Ventoy's partition to this label. |
| 2 | `VTOYEFI` | 32 MB | Ventoy boot loader. Leave alone. |
| 3 | `UB-TOOLS` | 40 GB, exFAT | `\Tools`, `\RemoteAccess`, `\Docs`. |
| 4 | `UB-FILES` | rest, exFAT | General storage. |

Do not turn on the drive's built-in hardware encryption and never run `diskpart clean` on the finished drive. Either one breaks booting.

### 3. Download the images

Get every image from its publisher and verify it before copying it to the root of `UB-BOOT`.

- The source and the check for each image are listed in `docs/UPDATE-PROMPT.txt`.
- The `scripts/dl_*.ps1` files show the method: download, compare the SHA-256 against the publisher's value, copy only if it matches, then compare sizes.
- Windows 10 and 11 images come from Microsoft, through [Fido](https://github.com/pbatard/Fido). Windows Server evaluation images come from the Microsoft Evaluation Center.
- Kon-Boot is commercial. Buy it, then `scripts/konboot/build_img.py` builds a bootable image from your own installer. Nothing of it is stored here.

Rules that kept this drive trustworthy:

- Verify every download: publisher checksum for images, code signature for tools.
- Before every write, check that the target volume has the expected label.
- Keep a master copy of each image on the PC.

### 4. Add the tools

Put each tool in its own folder under `\Tools` or `\RemoteAccess` on `UB-TOOLS`. Use portable builds that run from the folder, not installers or self-extractors. `scripts/dl_tools.ps1`, `dl_tools2.ps1` and `dl_batch3.ps1` show the sources and the signature checks. Tools that antivirus programs flag (Nmap, Hashcat, John the Ripper) stay as sealed archives.

### 5. Install the boot menu theme

1. Copy `boot/ventoy/` to `UB-BOOT:\ventoy\`.
2. Generate the three fonts. Download JetBrains Mono from <https://www.jetbrains.com/lp/mono/> (OFL licence), then from `theme-kit/`:

   ```
   python gen_pf2.py JetBrainsMono-Regular.ttf 20 "JetBrains Mono Regular 20" "JetBrains Mono" normal jbmono-regular-20.pf2
   python gen_pf2.py JetBrainsMono-Bold.ttf    20 "JetBrains Mono Bold 20"    "JetBrains Mono" bold   jbmono-bold-20.pf2
   python gen_pf2.py JetBrainsMono-Regular.ttf 16 "JetBrains Mono Regular 16" "JetBrains Mono" normal jbmono-regular-16.pf2
   ```

   Copy the three `.pf2` files into `UB-BOOT:\ventoy\theme\multiboot\`.
3. Edit `ventoy.json` so each `menu_alias` entry matches the exact file name of an image on your drive. Plain ASCII only.

To change the artwork, edit `theme-kit/art.html` and run `node render_art.mjs` (needs Playwright; fix the paths at the top of the script), and run `python build_pieces.py` for the flat pieces. In Ventoy 1.1.19 the scrollbar property in `theme.txt` is called `scrollbar_slice`.

### 6. Add the docs

Copy `docs/USB-Field-Guide.html`, `docs/USB-Toolkit.html` and `docs/UPDATE-PROMPT.txt` to `UB-TOOLS:\Docs\`, `docs/Remote-Access-Guide.html` to `UB-TOOLS:\RemoteAccess\`, and `docs/INVENTORY.md` to `UB-BOOT:\README.md`.

If your set of images or tools differs, edit the data arrays in the two HTML pages so the docs match what is on the drive.

### 7. Test

Boot the drive once in UEFI mode and, if you can, once in legacy BIOS mode. If the menu shows as plain text, the theme did not load: check the paths in `ventoy.json` and that the three fonts are in place. `theme-kit/vm_cycle.ps1` shows how to test in VirtualBox against a throwaway virtual disk instead of the real drive.

## Keeping it current

Paste `docs/UPDATE-PROMPT.txt` into an AI agent that can run PowerShell on the PC with the drive attached. It checks each image and tool against its official source, replaces what is out of date, and refreshes the docs. After the drive changes, copy the updated docs back into this repository.

## Use

Use the password, cracking and scanning tools only on systems you are authorised to test.
