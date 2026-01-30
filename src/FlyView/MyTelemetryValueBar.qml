import QtQuick
import QtQuick.Layouts
import QtQuick.Controls
import QtQml

import QGroundControl.Controls
import QGroundControl.FlightMap
import QGroundControl
Rectangle{
    id: root
    color: "transparent"
    width: layout.implicitWidth
    height: layout.implicitHeight
    property int pointsize: parent.width<800?12:16
    FontLoader{
        id: customFont
        source: "/res/fonts/orbitron/orbitron-bold.otf"
    }

    GridLayout{
        id: layout
        width: parent.width
        // id:layout
        columns: 4
        property var _activeVehicle: QGroundControl.multiVehicleManager.activeVehicle
        rowSpacing: 20
        columnSpacing: 20
        function getFirstCaptureCharacter(str){
            if(str.length==0) return ""
            return str.charAt(0).toUpperCase()
        }

        Repeater{
            model:  _activeVehicle?[_activeVehicle.flightDistance,_activeVehicle.flightTime,_activeVehicle.groundSpeed,_activeVehicle.airSpeed,
                                    _activeVehicle.altitudeRelative,_activeVehicle.heading,_activeVehicle.rollRate,_activeVehicle.pitchRate]:[]
            RowLayout{
                Text{
                    text:  layout.getFirstCaptureCharacter(modelData.name)
                    color: "white"
                    font.pointSize: root.pointsize
                    font.bold: true
                    font.family: customFont.name
                }
                Text{
                    text: modelData.enumOrValueString

                    color: "white"
                    font.pointSize: root.pointsize
                    font.bold: true
                    font.family: customFont.name
                }
                Text{
                    text: modelData.units
                    color: "white"
                    font.bold: true
                    opacity: 0.8
                    font.pointSize: root.pointsize
                    font.family: customFont.name
                }
            }
        }
    }
}
