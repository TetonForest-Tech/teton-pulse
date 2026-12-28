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
assert len(pages) == 4 and all((ui/name).is_file() for name in pages)
support = (ui/'SupportOnyx.qml').read_text()
assert 'preview.open()' in support
assert all(s not in support for s in ['https:', 'http:', 'openUrlExternally','XMLHttpRequest'])
