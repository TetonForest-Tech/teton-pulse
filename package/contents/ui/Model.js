.pragma library
var names = [qsTr("CPU use"), qsTr("Memory used"), qsTr("Hottest CPU"), qsTr("Memory use %"), qsTr("Swap used"), qsTr("CPU frequency"), qsTr("Download"), qsTr("Upload"), qsTr("Free memory"), qsTr("Dell fan"), qsTr("SSD temperature"), qsTr("Custom KDE ID"), qsTr("GPU use"), qsTr("GPU temperature"), qsTr("Disk read"), qsTr("Disk write"), qsTr("Battery charge"), qsTr("Battery power"), qsTr("Fan speed"), qsTr("Drive temperature"),
    qsTr("Upload / Download"), qsTr("Read / Write"), qsTr("CPU use / Temperature"),
    qsTr("Used / Total memory"), qsTr("Charge / Time remaining"), qsTr("GPU use / Temperature"),
    qsTr("GPU memory"), qsTr("Time remaining")]
var ids = ["cpu/all/usage","memory/physical/used","cpu/all/maximumTemperature","memory/physical/usedPercent","memory/swap/used","cpu/all/averageFrequency","network/all/download","network/all/upload","memory/physical/free","lmsensors/dell_smm-virtual-0/fan1","lmsensors/nvme-pci-0100/temp1","","gpu/all/usage","","disk/all/read","disk/all/write","","","","",
    "network/all/upload","disk/all/read","cpu/all/usage","memory/physical/used","","","gpu/all/usedVram",""]
var styles = [qsTr("Progress ring"), qsTr("Filled bar"), qsTr("Segmented ring"), qsTr("Digital"), qsTr("Half dial"), qsTr("History")]
var colors = ["#389bd5","#418ec2","#31cd8a","#b184f6","#eca54b","#29bcb5","#ee6c87"]
var defaults = [[0,0,0,""],[1,1,1,""],[2,2,2,""],[18,3,3,""],[6,5,4,""],[7,5,5,""]]
function slots(s) {
    let parsed = []
    try { parsed = JSON.parse(s) } catch(e) {}
    return defaults.map((d,i) => validSpec(parsed?.[i]) ? parsed[i].slice() : d.slice())
}
function heat(v,hot) {
    return v >= hot ? "#ff474f" : v >= hot-10 ? "#ff902d" : v >= hot-25 ? "#f6d33d" : "#32ce86"
}
function alertDue(state,c,hot,now) {
    if (state.hot!==hot) {
        state.latched=false
        state.hot=hot
        state.start=-1
    }
    if (now-state.last>3500 || now<state.last) state.start=-1
    state.last=now
    if (!Number.isFinite(c) || c<hot) {
        state.start=-1
        if (Number.isFinite(c) && c<=hot-5) state.latched=false
        return false
    }
    if (state.start<0) state.start=now
    if (state.latched || (c<hot+5 && now-state.start<6000)) return false
    state.latched=true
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
var shortNames = [qsTr("CPU"), qsTr("RAM"), qsTr("Temp"), qsTr("RAM %"), qsTr("Swap"), qsTr("Clock"), qsTr("Down"), qsTr("Up"), qsTr("Free"), qsTr("Fan"), qsTr("SSD"), qsTr("Custom"), qsTr("GPU"), qsTr("GPU temp"), qsTr("Read"), qsTr("Write"), qsTr("Battery"), qsTr("Power"), qsTr("Fan"), qsTr("Drive"),
    qsTr("Network"),qsTr("Disk"),qsTr("CPU"),qsTr("Memory"),qsTr("Battery"),qsTr("GPU"),qsTr("VRAM"),qsTr("Time")]

function within(n,a,b) { return Number.isInteger(n) && n>=a && n<=b }
function validSpec(s) {
    return Array.isArray(s) && (s.length===4 || (s.length===5 && ([18,19].includes(s[0]) ? validDevice(s[4]) : configurable(s[0]) && validOptions(s[4])))) && within(s[0],0,names.length-1)
        && within(s[1],0,styles.length-1) && within(s[2],0,colors.length-1)
        && typeof s[3]==="string" && s[3].length<=512 && !/[\x00-\x1f]/.test(s[3])
}
function validSlots(raw,count) {
    try {
        const a=JSON.parse(raw)
        return Array.isArray(a) && (a.length<=6 && a.every(validSpec))
    } catch(e) { return false }
}
function replaced(csv,i,value) {
    const v=csv.split(",")
    v[i]=value
    return v.join(",")
}
function validList(csv,min,max) {
    return typeof csv==="string" && csv.split(",").length===6 &&
        csv.split(",").every(x=>/^\d+$/.test(x) && (x==="0" || within(Number(x),min,max)))
}
var keys=["slotsJson","gaugeCount","hiddenMask","gap","showNames","desktopNames","arrangement","widths","manualWidths","limits","fahrenheit","alerts","hot","gaugeFont"]
function snapshot(page) {
    const data={format:"TetonPulse/1"}
    keys.forEach(k=>data[k]=page["cfg_"+k])
    return data
}
function parsePreset(raw) {
    if(typeof raw!=="string" || raw.length>16384) return null
    try {
        const p=JSON.parse(raw)
        if(p.gaugeFont===undefined) p.gaugeFont=0 // 0.9.0 preset
        if(!within(p.gaugeFont,0,3) || p.format!=="TetonPulse/1" || !within(p.gaugeCount,1,6) ||
           !validSlots(p.slotsJson,p.gaugeCount) || typeof p.slotsJson!=="string" ||
           !within(p.hiddenMask,0,(1<<p.gaugeCount)-2) || !within(p.gap,0,100) ||
           !within(p.arrangement,0,2) || !within(p.hot,60,100) ||
           !validList(p.widths,20,320) || !validList(p.manualWidths,20,320) ||
           !validList(p.limits,1,2147483647) ||
           !["showNames","desktopNames","fahrenheit","alerts"].every(k=>typeof p[k]==="boolean")) return null
        return p
    } catch(e) { return null }
}
function automatic(kind) { return [13,16,17].includes(kind) }
function discover(kind,items) {
    if(kind===18 || kind===19) {
        const group=devices(items,{}).filter(d=>d.kind===kind)
        return (group.find(d=>kind===18 && /cpu.*fan/i.test(d.label)) || group[0])?.id || ""
    }
    const pattern=({13:/^gpu\/[^/]+\/temperature$/,16:/^power\/[^/]+\/chargePercentage$/,
        17:/^power\/[^/]+\/chargeRate$/})[kind]
    if(!pattern) return ""
    const matches=items.filter(x=>pattern.test(x.id))
    const preferred=matches.find(x=>/battery|BAT\d/i.test(x.name))
    return (preferred || matches[0])?.id || ""
}
function fraction(value,limit) {
    return Number.isFinite(value) && limit>0 ? Math.max(0,Math.min(1,value/limit)) : 0
}

// Preserve the original 9/10 slots verbatim. Only new choices use the
// optional fifth field, so stale custom KDE IDs never become device pins.
function family(k) { return k===9 ? 18 : k===10 ? 19 : k }
var sensorKinds=names.map((_,i)=>i).filter(i=>family(i)===i)
function selector(spec) {
    return [9,10].includes(spec[0]) ? "id:"+ids[spec[0]] : typeof spec[4]==="string" ? spec[4] : ""
}
function validDevice(s) {
    return typeof s==="string" && /^(max|disk:[0-9a-f]{32}|id:[^\x00-\x1f]{1,512})$/.test(s)
}
function deviceKind(id) {
    if(/^(lmsensors|gpu)\/[^/]+\/fan(\d+|Speed|SpeedRPM|Rpm)$/i.test(id)) return 18
    if(/^lmsensors\/(nvme|drivetemp|hddtemp|sata|smart)[^/]*\/temp1$/i.test(id) ||
       /^disk\/(?!all\/)[^/]+\/temperature$/i.test(id)) return 19
    return 0
}
function devices(items,metadata) {
    const list=[]
    for(const x of items) {
        const kind=deviceKind(x.id)
        if(!kind) continue
        const parts=x.id.split("/")
        const driver=parts[1]
        const info=metadata[driver] || {}
        let label=(x.name || "").split(" · ").pop().replace(/\s*\([^)]*\)$/,"")
        if(kind===18) {
            if(!label || /^fan\d+$/i.test(label)) label=parts[2].replace(/fan(\d+)/i,"Fan $1")
            label+=" · "+driver.replace(/-virtual-0$/,"").replace(/_/g," ").toUpperCase()
        } else {
            label=info.label || driver.replace(/^nvme-pci-/i,"NVMe · PCI ").replace(/^drivetemp-/i,"Drive · ")
        }
        list.push({kind,id:x.id,label,token:info.token || "id:"+x.id,
                   maximum:Number(info[parts[2]]) || 0,driver})
    }
    return list.map(d=>Object.assign({},d,{
        token:list.some(y=>y!==d && y.token===d.token) ? "id:"+d.id : d.token,
        label:list.some(y=>y!==d && y.label===d.label) ? d.label+" · "+d.id.split("/").slice(1).join("/") : d.label
    }))
}
function matchesDevice(d,token) { return d.token===token || "id:"+d.id===token }
function choose(kind,token,list) {
    const group=list.filter(x=>x.kind===kind)
    if(token && token!=="max") return group.find(x=>matchesDevice(x,token)) || null
    const live=group.filter(x=>Number.isFinite(x.value) && (kind===18 ? x.value>=0 : x.value>0))
    if(token==="max") return live.reduce((best,d)=>!best || d.value>best.value ? d : best,null)
    return live.find(d=>kind===18 && /cpu.*fan|fan.*cpu/i.test(d.label)) || live[0] || null
}
function choices(kind,token,list) {
    const out=[{label:qsTr("Automatic"),token:""},
               {label:kind===18 ? qsTr("Fastest fan") : qsTr("Hottest drive"),token:"max"}]
    for(const d of list.filter(x=>x.kind===kind))
        out.push({label:d.label,token:matchesDevice(d,token) ? token : d.token})
    if(!out.some(d=>d.token===token)) out.push({label:qsTr("Saved device unavailable"),token})
    return out
}

var groups=[
    {name:qsTr("CPU"),kinds:[0,5,2,22],icon:"cpu"},
    {name:qsTr("Memory"),kinds:[1,3,8,4,23],icon:"memory"},
    {name:qsTr("Network"),kinds:[7,6,20],icon:"network-wired"},
    {name:qsTr("Storage"),kinds:[14,15,21,19],icon:"drive-harddisk"},
    {name:qsTr("Fans"),kinds:[18],icon:"speedometer"},
    {name:qsTr("Graphics"),kinds:[12,13,26,25],icon:"video-display"},
    {name:qsTr("Battery"),kinds:[16,17,27,24],icon:"battery"},
    {name:qsTr("Advanced"),kinds:[11],icon:"configure"}
]
function savedKinds(raw) {
    try {
        const a=JSON.parse(raw)
        if(Array.isArray(a)) return a.filter((k,i)=>sensorKinds.includes(k) && a.indexOf(k)===i)
    } catch(e) {}
    return []
}
function paired(k) { return k>=20 && k<=25 }
function network(k) { return k===6 || k===7 || k===20 }
function configurable(k) { return paired(k) || network(k) }
function options(s) {
    return Object.assign({iface:"all",bits:false,precision:1,layout:0,second:s[2]===2?0:2},configurable(s[0]) ? s[4] : {})
}
function validOptions(o) {
    return !!o && typeof o==="object" && !Array.isArray(o) &&
        Object.keys(o).every(k=>["iface","bits","precision","layout","second"].includes(k)) &&
        typeof o.iface==="string" && /^[a-zA-Z0-9_.:@-]{1,64}$/.test(o.iface) &&
        typeof o.bits==="boolean" && within(o.precision,0,3) && within(o.layout,0,2) && within(o.second,0,colors.length-1)
}
function interfaces(items,current) {
    const list=[{label:qsTr("All interfaces"),key:"all"}]
    for(const x of items) {
        const match=/^network\/([a-zA-Z0-9_.:@-]{1,64})\/(upload|download)$/.exec(x.id)
        if(!match || list.some(o=>o.key===match[1])) continue
        const key=match[1]
        const type=/^wl/.test(key) ? qsTr("Wi-Fi") : /^(eth|en)/.test(key) ? qsTr("Ethernet") : ""
        list.push({key,label:type ? type+" · "+key : key})
    }
    if(!list.some(o=>o.key===current)) list.push({key:current,label:current+" · "+qsTr("Unavailable")})
    return list
}
function scaled(v,bits,places,rate=true) {
    if(!Number.isFinite(v) || v<0) return "—"
    let n=v*(bits?8:1), i=0
    while(i<5 && Number(n.toFixed(places))>=1000) { n/=1000; i++ }
    return n.toLocaleString(Qt.locale(),"f",places)+" "+["","k","M","G","T","P"][i]+(bits?"b":"B")+(rate?"/s":"")
}
function advance(counter,value) {
    if(!Number.isFinite(value) || value<0) return counter
    if(!counter) return {last:value,total:0}
    return {last:value,total:counter.total+(value>=counter.last ? value-counter.last : value)}
}
function duration(ms) {
    if(!Number.isFinite(ms) || ms<=0) return "—"
    const minutes=Math.max(1,Math.round(ms/60000))
    return Math.floor(minutes/60)+"h "+String(minutes%60).padStart(2,"0")+"m"
}
