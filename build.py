"""Build a local product page, KDE package and source archive. No network access."""
from pathlib import Path
from zipfile import ZipFile, ZIP_DEFLATED
import shutil, json, tempfile, hashlib
from zipfile import ZipInfo
from html.parser import HTMLParser

root = Path(__file__).resolve().parent
output = root / "dist"
package = root / "package"
site = root / "web"
store_url = "https://www.opendesktop.org/p/2385719/"
info = json.loads((package / "metadata.json").read_text())["KPlugin"]

def files(base):
    return sorted(p for p in base.rglob("*") if p.is_file() and not any(part.startswith(".") or part=="__pycache__" for part in p.relative_to(base).parts))

class Archive(ZipFile):
    def write(self, path, arcname):
        entry = ZipInfo(str(arcname))
        entry.external_attr = 0o100644 << 16
        self.writestr(entry, Path(path).read_bytes(), compress_type=ZIP_DEFLATED)

def stage(dist):
    dist.mkdir()
    shutil.copytree(site, dist, dirs_exist_ok=True)
    shutil.copy2(package / "contents" / info["Icon"].lstrip("/"), dist / "teton-pulse-assets")
    with Archive(dist / "Teton-Pulse.plasmoid", "w", ZIP_DEFLATED) as widget:
        for path in files(package):
            widget.write(path, path.relative_to(package))
        widget.write(root / "LICENSE","LICENSE")
    with Archive(dist / "Teton-Pulse-source.zip", "w", ZIP_DEFLATED) as source:
        for base in [package, site, root / "tests"]:
            for path in files(base):
                source.write(path, Path("Teton-Pulse") / path.relative_to(root))
        for name in ["LICENSE","README.md","CHANGELOG.md","build.py",".gitignore","settings-preview.png","preview.png"]:
            source.write(root / name, "Teton-Pulse/"+name)
    class Check(HTMLParser):
        def handle_starttag(self,tag,attrs):
            for key,value in attrs:
                if key not in ("href","src") or value.startswith("#"): continue
                if value not in (info["Website"], store_url) and not (dist / value).is_file():
                    raise ValueError(value)
    page = dist / "teton-pulse.html"
    html = page.read_text().replace("{{VERSION}}",info["Version"])
    page.write_text(html)
    if info["Website"] not in html or info["Version"] not in html:
        raise ValueError("Product page URL or version differs from package metadata")
    Check().feed(html)
    manifest = {str(p.relative_to(dist)): hashlib.sha256(p.read_bytes()).hexdigest() for p in files(dist)}
    (dist/"sha256.json").write_text(json.dumps(manifest, indent=2)+"\n")

def build():
    with tempfile.TemporaryDirectory(dir=root) as temp:
        fresh = Path(temp)/"dist"
        previous = Path(temp)/"previous"
        stage(fresh)
        if output.exists():
            output.rename(previous)
        try:
            fresh.rename(output)
        except OSError:
            if previous.exists():
                previous.rename(output)
            raise
    print(output/"teton-pulse.html")

if __name__ == "__main__":
    build()
