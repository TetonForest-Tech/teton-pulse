"""Build a local product page, KDE package and source archive. No network access."""
from pathlib import Path
from zipfile import ZipFile, ZIP_DEFLATED
import shutil, json
from html.parser import HTMLParser

root = Path(__file__).resolve().parent
dist = root / "dist"
package = root / "package"
site = root / "web"
info = json.loads((package / "metadata.json").read_text())["KPlugin"]

def files(base):
    return sorted(p for p in base.rglob("*") if p.is_file() and not any(part.startswith(".") or part=="__pycache__" for part in p.relative_to(base).parts))

def build():
    dist.mkdir(exist_ok=True)
    shutil.copytree(site, dist, dirs_exist_ok=True)
    shutil.copy2(package / "contents" / info["Icon"].lstrip("/"), dist / "teton-pulse-assets")
    with ZipFile(dist / "Teton-Pulse.plasmoid", "w", ZIP_DEFLATED) as widget:
        for path in files(package):
            widget.write(path, path.relative_to(package))
        widget.write(root / "LICENSE","LICENSE")
    with ZipFile(dist / "Teton-Pulse-source.zip", "w", ZIP_DEFLATED) as source:
        for base in [package, site, root / "tests"]:
            for path in files(base):
                source.write(path, Path("Teton-Pulse") / path.relative_to(root))
        for name in ["LICENSE","README.md","CHANGELOG.md","build.py",".gitignore","settings-preview.png"]:
            source.write(root / name, "Teton-Pulse/"+name)
    class Check(HTMLParser):
        def handle_starttag(self,tag,attrs):
            for key,value in attrs:
                if key not in ("href","src") or value.startswith("#"): continue
                if value!=info["Website"] and not (dist / value).is_file():
                    raise ValueError(value)
    page = dist / "teton-pulse.html"
    html = page.read_text()
    if info["Website"] not in html or info["Version"] not in html:
        raise ValueError("Product page URL or version differs from package metadata")
    Check().feed(html)
    print(page)

if __name__ == "__main__":
    build()
