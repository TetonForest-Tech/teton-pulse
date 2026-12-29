.pragma library
// Fixed, read-only probe. No sensor ID, saved setting or hardware string
// is interpolated into this command. Only metadata leaves the process.
var command = `/usr/bin/python3 -I -c '
from pathlib import Path
import hashlib, json, re
def read(p):
    try:
        return p.read_text().strip()
    except (OSError, UnicodeError):
        return ""
out = {}
for h in Path("/sys/class/hwmon").glob("hwmon*"):
    name = read(h/"name")
    dev = (h/"device").resolve()
    address = read(dev/"address") or dev.name
    pci = re.fullmatch("0000:([0-9a-f]{2}):([0-9a-f]{2})[.]([0-7])",address)
    if pci:
        chip = name+"-pci-"+pci[1]+format(int(pci[2],16)*8+int(pci[3]),"02x")
    elif "virtual" in dev.parts or "platform" in dev.parts:
        chip = name+"-virtual-0"
    else:
        continue
    record = {}
    for f in h.glob("fan*_max"):
        raw = read(f)
        if raw.isdecimal():
            record[f.name.split("_")[0]] = int(raw)
    if name == "nvme" and pci:
        model = read(dev/"model")
        drives = sorted(d for d in dev.glob("nvme*n*") if (d/"nsid").exists())
        gb = sum(int(read(d/"size") or "0") for d in drives)*512/1000000000
        size = "" if not gb or re.search("[0-9] *[GT]B",model,re.I) else " "+str(round(gb))+" GB"
        record["label"] = (model or dev.name)+size+" · NVMe"
        uid = read(dev/"serial") or (read(drives[0]/"wwid") if drives else "")
        if uid and uid.strip("0 -"):
            record["token"] = "disk:"+hashlib.sha256((model+"|"+uid).encode()).hexdigest()[:32]
    if record:
        out[chip] = record
print(json.dumps(out))
'`
