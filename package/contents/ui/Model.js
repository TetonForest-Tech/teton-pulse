.pragma library
var names = ["CPU use","Memory used","Hottest CPU","Memory use %","Swap used","CPU frequency","Download","Upload","Free memory","Dell fan","SSD temperature","Custom KDE ID"]
var ids = ["cpu/all/usage","memory/physical/used","cpu/all/maximumTemperature","memory/physical/usedPercent","memory/swap/used","cpu/all/averageFrequency","network/all/download","network/all/upload","memory/physical/free","lmsensors/dell_smm-virtual-0/fan1","lmsensors/nvme-pci-0100/temp1",""]
var styles = ["Progress ring","Filled bar","Segmented ring","Digital","Half dial","History"]
var colors = ["#389bd5","#418ec2","#31cd8a","#b184f6","#eca54b","#29bcb5","#ee6c87"]
var defaults = [[0,0,0,""],[1,1,1,""],[2,2,2,""],[9,3,3,""],[6,5,4,""],[7,5,5,""]]
function slots(s) {
    let parsed = []
    try { parsed = JSON.parse(s) } catch(e) {}
    return defaults.map((d,i) => Array.isArray(parsed?.[i]) && parsed[i].length===4 ? parsed[i].slice() : d.slice())
}
function heat(v,hot) {
    return v >= hot ? "#ff474f" : v >= hot-10 ? "#ff902d" : v >= hot-25 ? "#f6d33d" : "#32ce86"
}
var latched=false, start=-1
function alertDue(c,hot,now) {
    if (!isFinite(c) || c < hot) {
        start=-1
        if (c <= hot-5) latched=false
        return false
    }
    if (start < 0) start=now
    if (latched || (c < hot+5 && now-start<6000)) return false
    latched=true
    return true
}

// Legacy counts already describe the active prefix. The remaining slots stay
// dormant, with their original data, until the user adds them again.
function visibleRows(count,mask) {
    const rows=[]
    for(let i=0;i<count;i++) if(!(mask & (1<<i))) rows.push(i)
    return rows.length ? rows : [0]
}
function reordered(items,from,to) {
    const list=items.slice()
    list.splice(to,0,list.splice(from,1)[0])
    return list
}
function movedMask(mask,from,to) {
    const hidden=defaults.map((_,i)=>!!(mask & (1<<i)))
    return reordered(hidden,from,to).reduce((sum,set,i)=>set ? sum|(1<<i) : sum,0)
}

var gaps=[5,10,15]
function gapFor(px) {
    return gaps.reduce((a,b)=>Math.abs(px-b)<Math.abs(px-a) ? b : a)
}
function degrees(c,f) { return f ? Math.round(c*9/5+32) : c }
function celsius(t,f) { return f ? Math.round((t-32)*5/9) : t }
var shortNames=["CPU","RAM","Temp","RAM %","Swap","Clock","Down","Up","Free","Fan","SSD","Custom"]
