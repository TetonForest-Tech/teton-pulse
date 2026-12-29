const fs = require('node:fs'), vm = require('node:vm'), assert = require('node:assert/strict')
const m={qsTr:s=>s}
vm.runInNewContext(fs.readFileSync(__dirname+'/../package/contents/ui/Model.js','utf8').replace('.pragma library',''),m)
assert.equal(m.slots('[]').length,6)
assert.equal(m.slots('broken')[2][0],2)
assert.deepEqual([64,65,80,90].map(t=>m.heat(t,90)),['#32ce86','#f6d33d','#ff902d','#ff474f'])
const state={}
assert.deepEqual([90,89,90,91,92,93,96,87,95,85,95,95].map((c,i)=>m.alertDue(state,c,90,i*2000)),[false,false,false,false,false,true,false,false,false,false,true,false])
for(let n=1;n<=6;n++) {
    assert.deepEqual([...m.visibleRows(n,0)],Array.from({length:n},(_,i)=>i))
    for(let mask=0;mask<(1<<n)-1;mask++) {
        for(let a=0;a<n;a++) for(let b=0;b<n;b++) {
            const order=m.reordered([0,1,2,3,4,5],a,b)
            const hidden=m.movedMask(mask,a,b)
            assert.deepEqual([...m.visibleRows(n,hidden)].map(i=>order[i]).sort(),[...m.visibleRows(n,mask)])
            assert.equal(m.movedMask(hidden,b,a),mask)
        }
    }
}
for(let px=0;px<=100;px++) {
    assert.equal(m.gapFor(px),px<=7 ? 5 : px<=12 ? 10 : 15)
}
for(let c=60;c<=100;c++) {
    for(const f of [false,true]) assert.equal(m.celsius(m.degrees(c,f),f),c)
}
for(const reversed of [false,true]){
    const a={},b={},events=[]
    for(let t=0;t<=10000;t+=2000) {
        for(const h of reversed?[100,90]:[90,100]) if(m.alertDue(h===90?a:b,91,h,t)) events.push([h,t])
    }
    assert.deepEqual(events,[[90,6000]])
}
const gap={}
for(const t of [0,2000,4000,12000,14000,16000]) assert.equal(m.alertDue(gap,91,90,t),false)
assert.equal(m.alertDue(gap,91,90,18000),true)
assert.equal(m.alertDue(gap,96,90,20000),false)
assert.equal(m.alertDue(gap,96,91,22000),true)
const missing={}
for(const [i,c] of [91,91,NaN,91,91,91].entries()) assert.equal(m.alertDue(missing,c,90,i*2000),false)
assert.equal(m.fraction(45,90)*12,6)
assert.equal(m.fraction(4500,6000),0.75)
assert.equal(m.fraction(10,0),0)
for(const invalid of ['broken','[[99,1,2,""]]','[[0,6,2,""]]','[[0,1,9,""]]']) assert(!m.validSlots(invalid,1))
assert.equal(m.discover(18,[{id:'lmsensors/asus/fan1',name:'CPU Fan'}]),'lmsensors/asus/fan1')
assert.equal(m.discover(19,[{id:'lmsensors/nvme-pci-0200/temp1'},{id:'lmsensors/nvme-pci-0300/temp1'}]),'lmsensors/nvme-pci-0200/temp1')
const token='disk:'+'a'.repeat(32)
const channels=[
    {id:'lmsensors/board/fan1',name:'Chassis fan (RPM)'},
    {id:'lmsensors/asus/fan2',name:'CPU fan (RPM)'},
    {id:'gpu/gpu0/fanSpeed',name:'GPU fan (RPM)'},
    {id:'lmsensors/nvme-pci-0100/temp1',name:'Composite'},
    {id:'lmsensors/nvme-pci-0200/temp1',name:'Composite'},
    {id:'lmsensors/nvme-pci-0100/temp2',name:'Controller'},
    {id:'lmsensors/drivetemp-scsi-0-0/temp1',name:'SATA'}
]
const meta={'nvme-pci-0100':{label:'SSD',token},'nvme-pci-0200':{label:'SSD'},asus:{fan2:5300}}
const readings=m.devices(channels,meta).map((d,i)=>({...d,value:[4000,0,3200,42,58,35][i]}))
assert.equal(readings.length,6)
assert.notEqual(readings[3].label,readings[4].label)
assert.equal(m.choose(18,'',readings).maximum,5300)
assert.equal(m.choose(18,'',readings).value,0)
assert.equal(m.choose(18,'max',readings).value,4000)
assert.equal(m.choose(19,'max',readings).value,58)
assert.equal(m.choose(19,token,readings).value,42)
readings[4].value=NaN
assert.equal(m.choose(19,'max',readings).value,42)
assert.equal(m.choose(19,token,readings.filter(d=>d.token!==token)),null)
assert.equal(m.choose(19,'max',[]),null)
assert.equal(m.choose(18,'max',[]),null)
assert.equal(m.choose(19,token,m.devices(channels,{'nvme-pci-0200':{token}})).id,channels[4].id)
assert.equal(m.devices(channels,{'nvme-pci-0200':{token},'nvme-pci-0100':{token}}).some(d=>d.token===token),false)
assert(m.validSpec([19,2,1,'',token]))
assert(!m.validSpec([19,2,1,'','bad']))
assert.equal(m.selector([9,1,0,'']),'id:lmsensors/dell_smm-virtual-0/fan1')
assert.equal(m.selector([10,1,0,'']),'id:lmsensors/nvme-pci-0100/temp1')
assert.equal(m.selector([18,3,2,'previous/custom']),'')
assert.equal(m.defaults[3][0],18)
assert.deepEqual([...m.groups.flatMap(g=>g.kinds)].sort((a,b)=>a-b),[...m.sensorKinds])
assert.equal(m.names.length,m.ids.length)
assert.equal(m.names.length,m.shortNames.length)
assert.equal(m.validSpec([20,3,0,"",m.options([20,3,0,""])]),true)
for(const invalid of [{iface:'../bad'},{precision:4},{layout:3},{bits:'yes'},{second:-1}])
    assert(!m.validSpec([20,3,0,"",{...m.options([20,3,0,""]),...invalid}]))
assert.deepEqual([...m.savedKinds('[1,999,20,20,9]')],[1,20])
assert.equal(m.advance(m.advance(m.advance(null,1000),1200),25).total,225)
assert.equal(m.duration(5400000),'1h 30m')
assert.equal(m.duration(0),'—')
assert.deepEqual([...m.interfaces([{id:'network/enp3s0/upload'},{id:'network/enp3s0/download'},{id:'network/wlp2s0/download'}],'all')].map(i=>i.key),['all','enp3s0','wlp2s0'])
