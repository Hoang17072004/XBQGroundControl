import QtQuick
import QtQuick.Layouts

import QGroundControl
import QGroundControl.Controls
import QGroundControl.FlyView
import QGroundControl.FlightMap
Rectangle{
    id:root
    height: rootheight//control.implicitHeight
    width: Math.min(rootheight*0.3,50)//control.implicitWidth
    color: "transparent"
    property int rootheight:400
    ColumnLayout {
        spacing: ScreenTools.defaultFontPixelHeight / 2
        anchors.fill: parent
        id:control
        TerrainProgress {
            Layout.fillWidth: true
            // visible: false
        }


        width: 100//photocontroller.width//photoVideoControlLoader.item.width+20
        // MyPhotoVideoControl {
        //     id:photocontroller
        //     rootheight:control.rootheight
        // }
        // property real rightEdgeCenterInset: visible ? parent.width  : 0
        Loader {
            id:                 photoVideoControlLoader
            Layout.alignment:   Qt.AlignRight
            sourceComponent:    globals.activeVehicle && globals.activeVehicle.cameraManager ? photoVideoControlComponent : undefined

            property real rightEdgeCenterInset: visible ? parent.width - x : 0

            Component {
                id: photoVideoControlComponent

                MyPhotoVideoControl {
                    height:root.rootheight
                    iconwidth: root.width
                }
            }
        }
    }
}
