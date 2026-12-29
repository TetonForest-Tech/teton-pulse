import QtQuick
import org.kde.ksysguard.sensors as S

QtObject {
    id: catalog
    property var items: []
    property S.SensorTreeModel tree: S.SensorTreeModel {
        onModelReset: refresh.restart()
        onRowsInserted: refresh.restart()
        onRowsRemoved: refresh.restart()
        onDataChanged: refresh.restart()
    }
    property Timer refresh: Timer {
        interval: 180
        running: true
        onTriggered: {
            const result=[]
            function visit(parent,path) {
                const count=parent ? tree.rowCount(parent) : tree.rowCount()
                for(let i=0;i<count;i++) {
                    const ix=parent ? tree.index(i,0,parent) : tree.index(i,0)
                    const key=tree.data(ix,S.SensorTreeModel.SensorId)
                    const title=tree.data(ix,Qt.DisplayRole)
                    if(tree.rowCount(ix)) visit(ix,path+title+" · ")
                    else if(key && !/[\\*?]/.test(key) && !/\/(name|prettyName|osVersion)$/.test(key))
                        result.push({id:key,name:path+title})
                }
            }
            visit(null,"")
            catalog.items=result
        }
    }
}
