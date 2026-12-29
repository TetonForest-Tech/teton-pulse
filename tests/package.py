from pathlib import Path
import json, re, xml.etree.ElementTree as ET
package = Path(__file__).resolve().parents[1] / 'package'
ui = package/'contents/ui'
config = package/'contents/config'
data = json.loads((package/'metadata.json').read_text())
assert data['KPlugin']['Id'] == 'tech.tetonforest.onyx'
keys = {e.attrib['name'] for e in ET.parse(config/'main.xml').findall('.//{*}entry')}
assert keys == set(re.findall(r'property \w+ cfg_(\w+)', (ui/'ConfigPage.qml').read_text()))
pages = re.findall(r'source: "([^"]+)"', (config/'config.qml').read_text())
assert pages == ['Settings.qml', 'PanelLayout.qml', 'Alerts.qml', 'Presets.qml', 'Help.qml']
assert all((ui/name).is_file() for name in pages)
version=data['KPlugin']['Version']
assert re.fullmatch(r'\d+\.\d+\.\d+',version)
for path in ['README.md','CHANGELOG.md']:
    assert version in " ".join((package.parent/path).read_text().splitlines()[:10])
assert data['KPlugin']['License']=='GPL-3.0-or-later'
assert 'BugReportUrl' not in data['KPlugin']
assert all(icon.endswith('-symbolic') for icon in re.findall(r'icon: "([^"]+)"',(config/'config.qml').read_text()))

assert data['KPlugin']['Website']=='https://tetonforest.tech/teton-pulse.html'
help_page=(ui/'Help.qml').read_text()
assert 'metadata.website' in help_page and 'metadata.bugReportUrl' not in help_page
assert not any(s in help_page for s in ['XMLHttpRequest', 'Qt.openUrlExternally', 'http://', 'https://'])
icon = data['KPlugin']['Icon']
assert icon == '/icons/tft_gauge.png'
assert (package/'contents'/icon.lstrip('/')).read_bytes().startswith(b'\x89PNG\r\n\x1a\n')
for source in [help_page,(config/'config.qml').read_text()]:
    assert f'Qt.resolvedUrl("..{icon}")' in source

assert data['KPlugin']['Name']=='Teton Pulse'
for filename,title in zip(pages, ['Gauges','Layout','Alerts','Presets','Help']):
    assert f'title: qsTr("{title}")' in (ui/filename).read_text()
