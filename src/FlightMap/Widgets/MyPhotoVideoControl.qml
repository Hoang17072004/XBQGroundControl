import QtQuick
import QtPositioning
import QtQuick.Layouts
import QtQuick.Controls
import QtQuick.Dialogs

import QGroundControl
import QGroundControl.Controls
import QGroundControl.FactControls

Rectangle {
    id: root
    width:      iconwidth//mainLayout.implicitWidth + (_smallMargins * 2)
    height:     200//Math.max(0.5*rootheight,mainLayout.implicitHeight + (_smallMargins * 2))
    color:      "transparent"//Qt.rgba(qgcPal.window.r, qgcPal.window.g, qgcPal.window.b, 0.5)
    radius:     _margins
    visible:    _camera.capturesVideo || _camera.capturesPhotos || _camera.hasTracking || _camera.hasVideoStream

    property real   _margins:                   ScreenTools.defaultFontPixelHeight / 2
    property real   _smallMargins:              ScreenTools.defaultFontPixelWidth / 2
    property var    _activeVehicle:             globals.activeVehicle
    property var    _cameraManager:             _activeVehicle.cameraManager
    property var    _camera:                    _cameraManager.currentCameraInstance
    property bool   _cameraInPhotoMode:         _camera.cameraMode === MavlinkCameraControl.CAM_MODE_PHOTO
    property bool   _cameraInVideoMode:         !_cameraInPhotoMode
    property bool   _videoCaptureIdle:          _camera.videoCaptureStatus === MavlinkCameraControl.VIDEO_CAPTURE_STATUS_STOPPED
    property bool   _photoCaptureSingleIdle:    _camera.photoCaptureStatus === MavlinkCameraControl.PHOTO_CAPTURE_IDLE
    property bool   _photoCaptureIntervalIdle:  _camera.photoCaptureStatus === MavlinkCameraControl.PHOTO_CAPTURE_INTERVAL_IDLE
    property bool   _photoCaptureIdle:          _photoCaptureSingleIdle || _photoCaptureIntervalIdle

    property int rootheight:100
    property int iconwidth: 40
    property bool isledon: false
    property var ledcontrol: LedControl

    ColumnLayout{
        height: parent.height
        id:mainLayout
        spacing: 20
        Rectangle{
            Layout.fillHeight: true
            Layout.fillWidth: true
            Image{
                width: root.iconwidth
                height: width
                anchors.verticalCenter: parent.verticalCenter
                fillMode: Image.PreserveAspectFit
                source: isledon?"/res/icons/led.png":"/res/icons/flash.png"
                MouseArea{
                    anchors.fill: parent
                    onClicked: {
                        isledon=!isledon
                        ledcontrol.setLed(_activeVehicle,5,isledon)
                        ledcontrol.setLed(_activeVehicle,6,isledon)
                    }
                }
            }

        }

        Rectangle{
            Layout.fillHeight: true
            Layout.fillWidth: true

            Rectangle{
                width:  root.iconwidth
                anchors.verticalCenter: parent.verticalCenter
                height: width

                radius: width/2
                color: "white"
                Rectangle{
                    anchors.centerIn: parent
                    width: parent.width-10
                    height: width
                    radius: width/2
                    color: "#FF3F3F"
                }


            }
        }
        Rectangle{
            Layout.fillHeight: true
            Layout.fillWidth: true
            Rectangle{
                width: root.iconwidth
                anchors.verticalCenter: parent.verticalCenter
                height: width
                radius: width/2

            }
        }
        Rectangle{
            Layout.fillHeight: true
            Layout.fillWidth: true
            Rectangle{
                width: root.iconwidth
                height: width
                radius: width/2
                anchors.verticalCenter: parent.verticalCenter
                color: "transparent"
                QGCColoredImage{
                    color: "white"
                    anchors.centerIn: parent
                    source: "/res/icons/video.png"
                    width: parent.width-10
                    height: width

                }
            }
        }
        Rectangle{
            Layout.fillHeight: true
            Layout.fillWidth: true
            visible: false
            Rectangle{
                width: root.iconwidth
                height: width
                radius: width/2
                anchors.verticalCenter: parent.verticalCenter
                color: "white"
                QGCColoredImage{
                    color: "white"
                    anchors.centerIn: parent
                    source: "/res/icons/teeth.png"
                    width: parent.width-10
                    height: parent.height-10
                }
            }
        }

    }
}
