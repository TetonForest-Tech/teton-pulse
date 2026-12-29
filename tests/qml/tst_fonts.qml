import QtQuick
import QtTest
import "../../package/contents/ui" as Pulse
Item {
    width: 140; height: 140
    Pulse.Gauge {
        id: gauge
        side: 36; slotWidth: 0; fahrenheit: true; hot: 90
        spec: [0,1,0,""]
    }
    TestCase {
        name: "GaugeFonts"
        when: windowShown
        function test_compact() {
            const number=findChild(gauge,"number")
            const unit=findChild(gauge,"unit")
            for(const sample of [[0,1,"100","%"],[1,0,"128.0","GiB"],[2,2,"212","°F"],[9,3,"12,000","RPM"],[10,2,"113","°F"]]) {
                gauge.spec=[sample[0],sample[1],0,""]
                gauge.numeric=sample[2]
                gauge.suffix=sample[3]
                for(let i=0;i<4;i++) {
                    gauge.fontChoice=i
                    wait(25)
                    compare(unit.visible,[1,9].includes(sample[0]))
                    verify(unit.visible || number.text.endsWith(sample[3]))
                    for(let item of [number,unit]) if(item.visible) {
                        verify(item.contentWidth<=item.width+1)
                        verify(item.contentHeight<=item.height+1)
                    }
                }
            }
            gauge.side=90
            verify(unit.visible)
        }
    }
}
