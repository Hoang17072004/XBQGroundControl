import QtQuick
import QtQuick.Controls
import QtQuick.Layouts
import QGroundControl
import QGroundControl.Controls
Rectangle {
    color: "black"
    property alias video1: flightdisplayviewvideo1
    property alias video2: flightdisplayviewvideo2
    // property alias _bodylayout: bodylayout
    id: root
    // property alias videoLoader1: _videoLoader1
    // property alias videoLoader2: _videoLoader2
    ColumnLayout{
        anchors.fill: parent
        anchors.margins: 6
        spacing: 10
        LandingHeader{
            Layout.fillWidth: true
            Layout.preferredHeight: 50

        }

        RowLayout{
            id: bodylayout
            Layout.fillWidth: true
            Layout.fillHeight: true
            // Loader{
            //     id: _videoLoader1
            //     Layout.fillHeight: true
            //     Layout.fillWidth: true
            //     sourceComponent: mainWindow.video1
            // }
            // Connections{
            //     target: mainWindow
            //     function onIsflyviewChanged() {
            //         if (!mainWindow.isflyview) {
            //             videoLoader1.sourceComponent = null
            //                 Qt.callLater(function() {
            //                     videoLoader1.sourceComponent = mainWindow.video1
            //                 })
            //             videoLoader2.sourceComponent = null
            //                 Qt.callLater(function() {
            //                     videoLoader2.sourceComponent = mainWindow.video2
            //                 })
            //         }
            //     }
            // }
            // Loader{
            //     id: _videoLoader2
            //     Layout.fillHeight: true
            //     Layout.fillWidth: true
            //     sourceComponent: mainWindow.video2
            // }

            FlightDisplayViewVideo{
                id:flightdisplayviewvideo1
                Layout.fillWidth: true
                Layout.fillHeight: true
                noVideoImage: "/res/icons/imagetree.jpg"
                videoobjectname: "videoContent"
                idx:0
            }
            FlightDisplayViewVideo{
                id:flightdisplayviewvideo2
                Layout.fillWidth: true
                Layout.fillHeight: true
                noVideoImage: "/res/icons/imagececius.png"
                videoobjectname:"secondvideoContent"
                idx: 2
            }
        }
        LandingFooter{
            optionheight:0.3*root.height
            Layout.fillWidth: true
            // Layout.preferredHeight: 100
            // height:
        }
    }



}
