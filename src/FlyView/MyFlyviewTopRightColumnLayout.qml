import QtQuick
import QtQuick.Layouts

import QGroundControl
import QGroundControl.Controls
import QGroundControl.FlyView
import QGroundControl.FlightMap
Rectangle{
    id:root
    height: rootheight//control.implicitHeight
    width: Math.min(parent.width*0.1,100)//control.implicitWidth
    color: "transparent"
    property int rootheight:100
    ColumnLayout {
        spacing: ScreenTools.defaultFontPixelHeight / 2
        anchors.fill: parent
        id:control
        TerrainProgress {
            Layout.fillWidth: true
            // visible: false
        }

        // We use a Loader to load the photoVideoControlComponent only when we have an active vehicle and a camera manager.
        // This make it easier to implement PhotoVideoControl without having to check for the mavlink camera
        // to be null all over the place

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
                    height:400//root.rootheight
                    iconwidth: root.width
                }
            }
        }
    }
}
