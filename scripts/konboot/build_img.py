import sys, os, struct, shutil
sys.path.insert(0, r"C:\UtilityBeyond\work\konboot\pylibs")
from pyfatfs.PyFat import PyFat
from pyfatfs.PyFatFS import PyFatFS

BASE   = r"C:\UtilityBeyond\work\konboot"
SRC    = os.path.join(BASE, "payload", "kon-bootUSB")
BUILD  = os.path.join(BASE, "build")
PART   = os.path.join(BUILD, "part.img")
DISK   = os.path.join(BUILD, "konboot_2in1_3.9.img")

SECTOR     = 512
PART_LBA   = 2048                      # 1 MiB alignment
PART_BYTES = 48 * 1024 * 1024          # 48 MiB FAT32 partition
PART_SECS  = PART_BYTES // SECTOR

os.makedirs(BUILD, exist_ok=True)
for p in (PART, DISK):
    if os.path.exists(p):
        os.remove(p)

# 1) create the FAT32 filesystem (partition content only)
with open(PART, "wb") as f:          # mkfs opens rb+, so the file must pre-exist at full size
    f.truncate(PART_BYTES)
pf = PyFat()
pf.mkfs(PART, PyFat.FAT_TYPE_FAT32, size=PART_BYTES, label="KONBOOT")
pf.close()
print("mkfs ok, part.img =", os.path.getsize(PART), "bytes")

# 2) populate it exactly like USB_INSTALL_DIFF.vbs (+ konbootPLUS.img referenced by menu.lst)
fs = PyFatFS(PART)
def putfile(srcpath, dstpath):
    with open(srcpath, "rb") as f:
        data = f.read()
    fs.writebytes(dstpath, data)
    print("  +", dstpath, len(data))

# whole EFI tree
for root, dirs, files in os.walk(os.path.join(SRC, "EFI")):
    rel = os.path.relpath(root, SRC).replace("\\", "/")
    if not fs.exists("/" + rel):
        fs.makedirs("/" + rel, recreate=True)
    for fn in files:
        putfile(os.path.join(root, fn), "/" + rel + "/" + fn)

# root files from USBFILES
for fn in ("grldr","konboot.img","konbootOLD.img","konbootPLUS.img",
           "menu.lst","konexec64.exe","konexec32.exe"):
    putfile(os.path.join(SRC, "USBFILES", fn), "/" + fn)

fs.close()
print("populated; part.img =", os.path.getsize(PART), "bytes")

# 3) assemble the disk image: 1 MiB gap (MBR + alignment) + partition
with open(DISK, "wb") as d:
    d.write(b"\x00" * (PART_LBA * SECTOR))          # reserved area incl. MBR
    with open(PART, "rb") as p:
        shutil.copyfileobj(p, d)
    # pad partition up to declared size if mkfs made it shorter
    cur = d.tell()
    want = (PART_LBA + PART_SECS) * SECTOR
    if cur < want:
        d.write(b"\x00" * (want - cur))

# 4) write MBR partition table (entry 1: active, FAT32-LBA, start=2048)
with open(DISK, "r+b") as d:
    d.seek(446)
    entry = struct.pack("<B3sB3sII",
                        0x80,                 # active
                        b"\xfe\xff\xff",      # start CHS (use-LBA sentinel)
                        0x0C,                 # type FAT32 LBA
                        b"\xfe\xff\xff",      # end CHS (use-LBA sentinel)
                        PART_LBA,             # start LBA
                        PART_SECS)            # sector count
    d.write(entry)
    d.seek(510)
    d.write(b"\x55\xaa")

print("disk image =", os.path.getsize(DISK), "bytes")

# 5) verify by re-opening the partition region read-only and listing it
fs2 = PyFatFS(DISK, offset=PART_LBA * SECTOR, read_only=True)
print("--- verify: files inside the image ---")
for path in sorted(fs2.walk.files()):
    print("   ", path, fs2.getsize(path))
fs2.close()
print("BUILD OK")
