const fs = require('node:fs'), vm = require('node:vm'), assert = require('node:assert/strict')
const m={}
vm.runInNewContext(fs.readFileSync(__dirname+'/../package/contents/ui/Model.js','utf8').replace('.pragma library',''),m)
assert.equal(m.slots('[]').length,6)
assert.equal(m.slots('broken')[2][0],2)
assert.deepEqual([64,65,80,90].map(t=>m.heat(t,90)),['#32ce86','#f6d33d','#ff902d','#ff474f'])
assert.deepEqual([90,89,90,91,92,93,96,87,95,85,95,95].map((c,i)=>m.alertDue(c,90,i*2000)),[false,false,false,false,false,true,false,false,false,false,true,false])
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
