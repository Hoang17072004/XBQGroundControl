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

    // ============================================
    // VIDEO LIFECYCLE MANAGEMENT
    // ============================================
    Component.onCompleted: {
        console.log("Landing.qml: Component completed - starting video")
        videoRestartDelay.restart()
    }

    Component.onDestruction: {
        console.log("Landing.qml: Component destroying - stopping video")
        QGroundControl.videoManager.stopVideo()
    }

    onVisibleChanged: {
        if (visible) {
            console.log("Landing.qml: Became visible - restarting video")
            QGroundControl.videoManager.stopVideo()
            videoRestartDelay.restart()
        } else {
            console.log("Landing.qml: Became hidden - stopping video")
            QGroundControl.videoManager.stopVideo()
        }
    }

    Timer {
        id: videoRestartDelay
        interval: 2500  // Increased from 2000 to 2500ms for dual receivers
        running: false
        repeat: false
        onTriggered: {
            console.log("Landing.qml: Video restart timer triggered - starting video")
            QGroundControl.videoManager.startVideo()
        }
    }
    // ============================================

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
