import QtQuick
import QtQuick.Controls
import QtQuick.Layouts
import QGroundControl
import QGroundControl.Controls
import QGroundControl.FlyView
Rectangle{
    id: control
    property var guidedValueSlider
    property bool utmspSliderTrigger
    radius: 10
    color: "transparent"
    clip: true
    // id:     control
    width:  parent.width
    height: ScreenTools.toolbarHeight
    // property color  _mainStatusBGColor: "white"

    property var    _activeVehicle:     QGroundControl.multiVehicleManager.activeVehicle
    property bool   _communicationLost: _activeVehicle ? _activeVehicle.vehicleLinkManager.communicationLost : false
    property color  _mainStatusBGColor: qgcPal.brandingPurple
    property real   _leftRightMargin:   ScreenTools.defaultFontPixelWidth * 0.75
    property var    _guidedController:  globals.guidedControllerFlyView
    // property int imageheight
    function dropMainStatusIndicatorTool() {
        mainStatusIndicator.dropMainStatusIndicator();
    }

    RowLayout{
        anchors.fill: parent
        // anchors.margins: 10
        spacing: 0

        // height: parent.height
        Rectangle{

            color: "#532013"
            opacity: 0.8
            Layout.fillHeight: true
            Layout.preferredWidth: height
            QGCColoredImage{
                anchors.margins: 4
                anchors.fill: parent
                source: "/res/icons/tsallaloww1.png"
                // Layout.fillHeight: true
                Layout.margins: 4
                // Layout.preferredHeight: 50
                // Layout.alignment: Qt.AlignVCenter
                // Layout.preferredWidth: height
                fillMode: Image.PreserveAspectFit


            }
        }
        Rectangle{
            Layout.fillHeight: true
            Layout.preferredWidth: 100
            GuidedActionConfirm {
                id:                         guidedActionConfirm
                height:                     parent.height
                anchors.horizontalCenter:   parent.horizontalCenter
                guidedController:           control._guidedController
                guidedValueSlider:          control.guidedValueSlider
                utmspSliderTrigger:         control.utmspSliderTrigger
                messageDisplay:             guidedActionMessageDisplay
            }
        }


        QGCToolBarButton {
            id:                 qgcButton
            Layout.fillHeight:  true
            icon.source:        "/res/QGCLogoFull.svg"
            logo:               true
            onClicked:          mainWindow.showToolSelectDialog()
        }

        Rectangle{
            Layout.fillHeight: true
            Layout.fillWidth: true
            color: "transparent"

            Rectangle{
                opacity: 0.8
                anchors.fill: parent
                gradient: Gradient{
                    orientation: Gradient.Horizontal
                    GradientStop{
                        position: 0.0
                        color:  "#5a721d"
                    }
                    GradientStop{
                        position: 1.0
                        color: "#5a664c"
                    }
                }
            }

            RowLayout{
                height: parent.height-20
                width: parent.width
                anchors.verticalCenter: parent.verticalCenter
                MainStatusIndicator{
                    // anchors.left: parent.left
                    // anchors.leftMargin: 10
                    Layout.leftMargin: 10
                    // Layout.fillWidth: true
                    Layout.alignment: Qt.AlignVCenter
                    pointSize: 12
                    // color: "white"

                    // text: qsTr("Arm")
                    // color: "white"
                    // font.pointSize: 12
                }
                // Item{
                //     Layout.fillWidth: true
                // }

                Rectangle{
                    Layout.fillHeight: true
                    Layout.alignment: Qt.AlignRight
                    // Layout.fillWidth: true
                    Layout.preferredWidth: Math.max(secondlayout.implicitWidth,control.width*0.5)
                    color: "transparent"
                    // Layout.margins: 10


                    RowLayout{
                        height: parent.height
                        // anchors.verticalCenter: parent.verticalCenter
                        width: parent.width
                        id:secondlayout
                        spacing: 10
                        RowLayout{
                            Layout.fillHeight: true
                            spacing: 2
                            QGCColoredImage{
                                color: "white"
                                source: "/res/icons/icon-park-outline_drone.png"
                                Layout.fillHeight: true
                                // Layout.margins: 4
                                Layout.preferredWidth: height
                                fillMode: Image.PreserveAspectFit
                            }
                            Text{
                                text: qsTr("Position")
                                color: "white"
                                font.pointSize: 10

                            }

                        }
                        RowLayout{
                            Layout.fillHeight: true
                            Layout.fillWidth: true
                            spacing: 2
                            QGCColoredImage{
                                color: "white"
                                source: "/res/icons/sattely.png"
                                Layout.fillHeight: true
                                Layout.preferredWidth: height
                                // Layout.margins: 4
                                fillMode: Image.PreserveAspectFit
                                Text{
                                    anchors.top: parent.top
                                    anchors.right: parent.right
                                    // anchors.topMargin: 5
                                    // anchors.rightMargin: 5
                                    color: "white"
                                    text: qsTr("18")
                                    font.pointSize: 8
                                }
                            }
                            QGCColoredImage{
                                color: "white"
                                source: "/res/icons/wifi2.png"
                                Layout.fillHeight: true
                                Layout.preferredWidth: height
                                // Layout.margins: 4
                                fillMode: Image.PreserveAspectFit
                            }
                        }
                        RowLayout{
                            spacing: 2
                            Layout.fillHeight: true
                            Layout.fillWidth: true
                            QGCColoredImage{
                                Layout.fillHeight: true
                                // Layout.margins: 4
                                Layout.preferredWidth:height
                                color: "white"
                                source: "/res/icons/radio.png"


                            }
                            QGCColoredImage{
                                Layout.fillHeight: true
                                // Layout.margins: 4
                                Layout.preferredWidth: height
                                color: "white"
                                source: "/res/icons/wifi2.png"
                            }
                        }
                        RowLayout{
                            spacing: 2
                            Layout.fillWidth: true
                            Layout.fillHeight: true
                            QGCColoredImage{
                                Layout.fillHeight: true
                                // Layout.margins: 4
                                Layout.preferredWidth: height
                                // color: "white"
                                source: "/res/icons/game-icons_battery-75.png"
                            }
                            Text{
                                color: "white"
                                font.pointSize: 10
                                text: qsTr("75%")
                            }
                        }
                        RowLayout{
                            Layout.fillHeight: true
                            Layout.fillWidth: true
                            spacing: 4
                            Text{
                                text: qsTr("11:30")
                                font.pointSize: 14
                                color: "white"

                            }
                            ColumnLayout{
                                spacing: 4
                                Text{
                                    text: qsTr("Mon")
                                    font.pointSize: 10
                                    color: "white"
                                }
                                Text{
                                    text: qsTr("15 January")
                                    font.pointSize: 10
                                    color: "white"
                                }
                            }
                        }
                    }
                }
            }
        }
    }

    Rectangle {
        id:                         guidedActionMessageDisplay
        anchors.top:                control.bottom
        anchors.topMargin:          _margins
        x:                          control.mapFromItem(guidedActionConfirm.parent, guidedActionConfirm.x, 0).x + (guidedActionConfirm.width - guidedActionMessageDisplay.width) / 2
        width:                      messageLabel.contentWidth + (_margins * 2)
        height:                     messageLabel.contentHeight + (_margins * 2)
        color:                      qgcPal.windowTransparent
        radius:                     ScreenTools.defaultBorderRadius
        visible:                    guidedActionConfirm.visible

        QGCLabel {
            id:         messageLabel
            x:          _margins
            y:          _margins
            width:      ScreenTools.defaultFontPixelWidth * 30
            wrapMode:   Text.WordWrap
            text:       guidedActionConfirm.message
        }

        PropertyAnimation {
            id:         messageOpacityAnimation
            target:     guidedActionMessageDisplay
            property:   "opacity"
            from:       1
            to:         0
            duration:   500
        }

        Timer {
            id:             messageFadeTimer
            interval:       4000
            onTriggered:    messageOpacityAnimation.start()
        }
    }

    ParameterDownloadProgress {
        anchors.fill: parent
    }
}
