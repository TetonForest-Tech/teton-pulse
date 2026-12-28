const fs = require('node:fs'), vm = require('node:vm'), assert = require('node:assert/strict')
const m={}
vm.runInNewContext(fs.readFileSync(__dirname+'/../package/contents/ui/Model.js','utf8').replace('.pragma library',''),m)
assert.equal(m.slots('[]').length,6)
assert.equal(m.slots('broken')[2][0],2)
assert.deepEqual([64,65,80,90].map(t=>m.heat(t,90)),['#32ce86','#f6d33d','#ff902d','#ff474f'])
assert.deepEqual([90,89,90,91,92,93,96,87,95,85,95,95].map((c,i)=>m.alertDue(c,90,i*2000)),[false,false,false,false,false,true,false,false,false,false,true,false])
