import QtQuick
import QtQuick.Controls
import QtQuick.Layouts
import QGroundControl
import QGroundControl.Controls
Rectangle{
    id: control
    height: mainlayout.implicitHeight//Math.min(mainlayout.implicitHeight,optionheight)
    property int optionheight:200
    radius: 8
    color: "transparent"
    property var    _activeVehicle:       QGroundControl.multiVehicleManager.activeVehicle
    property bool   _communicationLost: _activeVehicle ? _activeVehicle.vehicleLinkManager.communicationLost : false
    property string _flightdistance: _activeVehicle?_activeVehicle.flightDistance.enumOrValueString+" "+_activeVehicle.flightDistance.units:qsTr("--.--")
    property string _groundspeed: _activeVehicle?_activeVehicle.groundSpeed.enumOrValueString+ " "+_activeVehicle.groundSpeed.units:qsTr("--.--")
    property string _flighttime: _activeVehicle?_activeVehicle.flightTime.enumOrValueString:qsTr("--.--")
    property string _altitudeRelative: _activeVehicle?_activeVehicle.altitudeRelative.enumOrValueString+" "+_activeVehicle.altitudeRelative.units:qsTr("--.--")
    //from battery
    property var    _batterySettings:   QGroundControl.settingsManager.batteryIndicatorSettings
    property Fact   _indicatorDisplay:  _batterySettings.valueDisplay
    property bool   _showPercentage:    _indicatorDisplay.rawValue === 0
    property bool   _showVoltage:       _indicatorDisplay.rawValue === 1
    property bool   _showBoth:          _indicatorDisplay.rawValue === 2
    property int    _lowestBatteryId:   -1      // -1: show all batteries, otherwise show only battery with this id
    property int    _loweresBatteryValue: 0
    property int    _loweresBatteryPercent:0

    // Properties to hold the thresholds
    property int threshold1: _batterySettings.threshold1.rawValue
    property int threshold2: _batterySettings.threshold2.rawValue


    //end from  battery


    function capitalizeWords(sentence) {
        return sentence.replace(/(?:^|\s)\S/g, function(a) { return a.toUpperCase(); });
    }

    RowLayout{
        spacing: 10
        id:mainlayout
        // height: 100
        anchors.fill: parent
        Rectangle{
            Layout.fillWidth: true
            Layout.preferredWidth: 3
            color: ScreenTools.blurgraycolor
            // Layout.fillHeight: true
            Layout.preferredHeight: leftlayout.implicitHeight+20
            Layout.fillHeight: true
            radius: 8
            clip: true
            ColumnLayout{
                id:leftlayout
                anchors.verticalCenter: parent.verticalCenter
                anchors.left: parent.left
                anchors.leftMargin: 10
                anchors.right: parent.right
                anchors.rightMargin: 10
                clip: true

                Image{
                    Layout.preferredHeight: 60
                    Layout.preferredWidth: parent.width
                    fillMode: Image.PreserveAspectFit
                    source: "/res/icons/airplane1.png"

                }
                Image{
                    Layout.preferredHeight: 20
                    Layout.preferredWidth: parent.width
                    fillMode: Image.PreserveAspectFit
                    source: "/res/icons/fennixicon.png"
                }
                Rectangle{
                    height: 1
                    color: "white"
                    Layout.fillWidth: true

                }
                RowLayout{
                    Layout.preferredWidth: parent.width
                    ColumnLayout{
                        // anchors.fill: parent
                        // Layout.preferredWidth: parent.width
                        Layout.alignment: Qt.AlignHCenter
                        Layout.fillWidth: true

                        Text{
                            font.pointSize: 10
                            color: "white"
                            text: qsTr("Speed")
                        }
                        Text{

                            font.pointSize: 10
                            color: "white"
                            text: _groundspeed
                        }
                    }
                    ColumnLayout{
                        // anchors.fill: parent
                        // Layout.preferredWidth: parent.width
                        Layout.alignment: Qt.AlignHCenter
                        Layout.fillWidth: true

                        Text{
                            font.pointSize: 10
                            color: "white"
                            text: qsTr("Distance")
                        }
                        Text{
                            font.pointSize: 10
                            color: "white"
                            text: _altitudeRelative
                        }
                    }
                    ColumnLayout{
                        // anchors.fill: parent
                        // Layout.preferredWidth: parent.width
                        Layout.alignment: Qt.AlignHCenter
                        Layout.fillWidth: true
                        clip: true
                        Text{
                            font.pointSize: 10
                            color: "white"
                            text: qsTr("Flight Time")
                        }
                        Text{
                            font.pointSize: 10
                            color: "white"
                            text: _flighttime
                        }
                    }


                }
            }
        }
        Rectangle{
            Layout.fillWidth: true
            Layout.preferredWidth: 4
            color: ScreenTools.blurgraycolor
            radius:8
            // Layout.fillHeight: true
            Layout.preferredHeight: middlelayout.implicitHeight+20
            Layout.fillHeight: true
            ColumnLayout{
                id:middlelayout
                anchors.verticalCenter: parent.verticalCenter
                anchors.left: parent.left
                anchors.right: parent.right
                anchors.leftMargin: 10
                anchors.rightMargin: 10
                spacing: 10

                RowLayout{
                    Layout.preferredHeight: 40
                    Rectangle{
                        Layout.fillWidth: true
                        LandingHeaderButton{
                            anchors.centerIn: parent
                            height: 40
                            width: height
                            icon.source: "/res/icons/bluetooth.png"
                            color: "#555555"
                        }
                    }
                    Rectangle{
                        Layout.fillWidth: true
                        LandingHeaderButton{
                            anchors.centerIn: parent
                            height: 40
                            width: height
                            icon.source: "/res/icons/wifi.png"
                            color: "#555555"
                        }
                    }
                    Rectangle{
                        Layout.fillWidth: true
                        LandingHeaderButton{
                            anchors.centerIn: parent
                            height: 40
                            width: height
                            icon.source: "/res/icons/heading.png"
                            color: "#555555"
                        }
                    }
                    Rectangle{
                        Layout.fillWidth: true
                        Layout.preferredHeight: 40
                        color: "transparent"

                        Rectangle{
                            anchors.centerIn: parent
                            height: parent.height
                            width: height
                            color:  "#555555"
                            radius: width/2
                            Row{
                                anchors.centerIn: parent
                                height: 30//parent.height
                                width:26
                                // height: parent.width
                                MyBatteryIndicator{
                                    _expand: false
                                    // anchors.centerIn: parent
                                    // width: 50
                                    // height: 50
                                }
                            }



                            // ColumnLayout{
                            //     spacing: 0
                            //     anchors.centerIn: parent







                            // }

                        }
                    }


                }
                Rectangle{
                    color: ScreenTools.graycolor
                    Layout.preferredWidth: 0.8*parent.width
                    Layout.alignment: Qt.AlignHCenter
                    Layout.preferredHeight: 30
                    radius: 8
                    Text{
                        anchors.centerIn: parent
                        color: ScreenTools.greencolor
                        font.pointSize: 14
                        text: qsTr("Launch Pilot Mode")
                    }
                    MouseArea{
                        anchors.fill: parent
                        onClicked: {
                            mainWindow.showFlyView()
                        }
                    }

                }
            }

        }
        Rectangle{
            Layout.fillWidth: true
            Layout.preferredWidth: 3
            // Layout.fillHeight: true
            color: ScreenTools.blurgraycolor
            Layout.preferredHeight: rightlayout.implicitHeight+20
            Layout.fillHeight: true
            radius: 8
            ColumnLayout{
                id:rightlayout
                anchors.verticalCenter: parent.verticalCenter
                anchors.left: parent.left
                anchors.right: parent.right
                anchors.leftMargin: 10
                anchors.rightMargin: 10
                // width: parent.width
                spacing: 8
                Rectangle{
                    Layout.preferredHeight: 30
                    radius: 8
                    color: ScreenTools.graycolor
                    Layout.fillWidth: true
                    Text{
                        anchors.centerIn: parent
                        font.pointSize: 12
                        color: "white"
                        text: "Pre Flight Check"
                    }
                }
                ScrollView{
                    Layout.fillWidth: true
                    Layout.preferredHeight: 100
                    Layout.preferredWidth: 100
                    ColumnLayout{
                        width: parent.width
                        // Layout.fillWidth: true
                        Repeater{
                            // Layout.fillWidth: true
                            model: (
                                       QGroundControl.multiVehicleManager.activeVehicle &&
                                       QGroundControl.multiVehicleManager.activeVehicle.autopilotPlugin &&
                                       QGroundControl.multiVehicleManager.activeVehicle.autopilotPlugin.setupComplete
                                       ) ? QGroundControl.multiVehicleManager.activeVehicle.autopilotPlugin.vehicleComponents
                                         : []

                            Rectangle{
                                // Layout.preferredWidth: 100
                                Layout.fillWidth: true
                                Layout.preferredHeight: 20
                                // height: 20
                                color: ScreenTools.graycolor
                                radius: 8
                                // visible: modelData.requiresSetup && modelData.setupSource !== ""

                                RowLayout{
                                    anchors.left: parent.left
                                    anchors.leftMargin: 10
                                    anchors.right: parent.right
                                    anchors.rightMargin: 10

                                    Text{
                                        color: ScreenTools.greencolor
                                        font.pointSize: 10
                                        text: capitalizeWords(modelData.name)
                                        font.bold: true
                                    }
                                    Text{
                                        color: ScreenTools.greencolor
                                        font.pointSize: 10
                                        text: modelData.setupComplete?qsTr("Passed"): qsTr("Not passed")

                                    }
                                    Rectangle{
                                        Layout.fillWidth: true
                                    }

                                    QGCColoredImage{
                                        Layout.preferredHeight: 10
                                        Layout.preferredWidth: height
                                        fillMode: Image.PreserveAspectFit
                                        Layout.alignment: Qt.AlignRight
                                        color: modelData.setupComplete?ScreenTools.greencolor:"white"
                                        source: modelData.setupComplete?"/res/icons/pass.png":"/res/icons/notpass.png"
                                    }
                                }
                            }
                        }
                    }

                }






            }
        }
    }


}
