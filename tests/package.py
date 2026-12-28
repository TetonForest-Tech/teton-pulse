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
assert pages == ['Settings.qml', 'PanelLayout.qml', 'Alerts.qml', 'Help.qml']
assert all((ui/name).is_file() for name in pages)
assert data['KPlugin']['Version']=='0.2.0'
assert data['KPlugin']['License']=='GPL-3.0-or-later'
assert data['KPlugin']['BugReportUrl']=='https://tetonforest.tech/onyx-support'
assert all(icon.endswith('-symbolic') for icon in re.findall(r'icon: "([^"]+)"',(config/'config.qml').read_text()))

assert data['KPlugin']['Website']=='https://tetonforest.tech/onyx.html'
help_page=(ui/'Help.qml').read_text()
assert 'metadata.website' in help_page and 'metadata.bugReportUrl' in help_page
assert not any(s in help_page for s in ['XMLHttpRequest', 'Qt.openUrlExternally', 'http://', 'https://'])
icon = data['KPlugin']['Icon']
assert icon == '/icons/onyx.svg'
assert ET.parse(package/'contents'/icon.lstrip('/')).getroot().get('viewBox') == '0 0 128 128'
gauge_icon=package/'contents/icons/gauges-symbolic.svg'
assert ET.parse(gauge_icon).getroot().get('viewBox')=='0 0 32 32'
for page in [config/'config.qml',ui/'Help.qml']:
    assert '../icons/gauges-symbolic.svg' in page.read_text()
