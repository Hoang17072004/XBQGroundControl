import QtQuick
import QtQuick.Controls
import QtQuick.Layouts
import QGroundControl
import QGroundControl.Controls
Rectangle{
    height: mainlayout.implicitHeight
    radius: 8
    color: "transparent"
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
            ColumnLayout{
                id:leftlayout
                anchors.verticalCenter: parent.verticalCenter
                anchors.left: parent.left
                anchors.leftMargin: 10
                anchors.right: parent.right
                anchors.rightMargin: 10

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
                            text: qsTr("20 Km/h")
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
                            text: qsTr("12 Km")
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
                            text: qsTr("Flight Time")
                        }
                        Text{
                            font.pointSize: 10
                            color: "white"
                            text: qsTr("12:24")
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
                            ColumnLayout{
                                spacing: 0
                                anchors.centerIn: parent

                                QGCColoredImage{
                                    color: "white"
                                    Layout.preferredWidth: 24
                                    Layout.preferredHeight: 24
                                    // fillMode: Image.PreserveAspectFit
                                    id:batteryimage
                                    fillMode: Image.PreserveAspectFit
                                    source: "/res/icons/borderbattery.png"
                                    Rectangle{
                                        // anchors.top: parent.top
                                        height: parent.height*0.4
                                        anchors.left: parent.left
                                        anchors.leftMargin: -1
                                        anchors.verticalCenter: parent.verticalCenter
                                        color: "white"
                                        width: parent.width*0.36
                                        radius: 2
                                    }
                                }
                                Text{
                                    font.pointSize: 8
                                    color: "white"
                                    text: qsTr("12%")
                                }



                            }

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
                Rectangle{
                    Layout.fillWidth: true
                    Layout.preferredHeight: 20
                    color: ScreenTools.graycolor
                    radius: 8
                    RowLayout{
                        anchors.left: parent.left
                        anchors.leftMargin: 10
                        anchors.right: parent.right
                        anchors.rightMargin: 10

                        Text{
                            color: ScreenTools.greencolor
                            font.pointSize: 10
                            text: qsTr("Sensors")
                            font.bold: true
                        }
                        Text{
                            color: ScreenTools.greencolor
                            font.pointSize: 10
                            text: qsTr("Passed")

                        }
                        Rectangle{
                            Layout.fillWidth: true
                        }

                        QGCColoredImage{
                            Layout.preferredHeight: 10
                            Layout.preferredWidth: height
                            fillMode: Image.PreserveAspectFit
                            Layout.alignment: Qt.AlignRight
                            color: "white"
                            source: "/res/icons/pass.png"
                        }
                    }
                }
                Rectangle{
                    Layout.fillWidth: true
                    Layout.preferredHeight: 20
                    color: ScreenTools.graycolor
                    radius: 8
                    RowLayout{
                        anchors.left: parent.left
                        anchors.leftMargin: 10
                        anchors.right: parent.right
                        anchors.rightMargin: 10

                        Text{
                            color: ScreenTools.greencolor
                            font.pointSize: 10
                            text: qsTr("Sensors")
                            font.bold: true
                        }
                        Text{
                            color: ScreenTools.greencolor
                            font.pointSize: 10
                            text: qsTr("Passed")

                        }
                        Rectangle{
                            Layout.fillWidth: true
                        }

                        QGCColoredImage{
                            Layout.preferredHeight: 10
                            Layout.preferredWidth: height
                            fillMode: Image.PreserveAspectFit
                            Layout.alignment: Qt.AlignRight
                            color: "white"
                            source: "/res/icons/pass.png"
                        }
                    }
                }
                Rectangle{
                    Layout.fillWidth: true
                    Layout.preferredHeight: 20
                    color: ScreenTools.graycolor
                    radius: 8
                    RowLayout{
                        anchors.left: parent.left
                        anchors.leftMargin: 10
                        anchors.right: parent.right
                        anchors.rightMargin: 10

                        Text{
                            color: ScreenTools.greencolor
                            font.pointSize: 10
                            text: qsTr("Sensors")
                            font.bold: true
                        }
                        Text{
                            color: ScreenTools.greencolor
                            font.pointSize: 10
                            text: qsTr("Passed")

                        }
                        Rectangle{
                            Layout.fillWidth: true
                        }

                        QGCColoredImage{
                            Layout.preferredHeight: 10
                            Layout.preferredWidth: height
                            fillMode: Image.PreserveAspectFit
                            Layout.alignment: Qt.AlignRight
                            color: "white"
                            source: "/res/icons/pass.png"
                        }
                    }
                }
                Rectangle{
                    Layout.fillWidth: true
                    Layout.preferredHeight: 20
                    color: ScreenTools.graycolor
                    radius: 8
                    RowLayout{
                        anchors.left: parent.left
                        anchors.leftMargin: 10
                        anchors.right: parent.right
                        anchors.rightMargin: 10

                        Text{
                            color: ScreenTools.greencolor
                            font.pointSize: 10
                            text: qsTr("Sensors")
                            font.bold: true
                        }
                        Text{
                            color: ScreenTools.greencolor
                            font.pointSize: 10
                            text: qsTr("Passed")

                        }
                        Rectangle{
                            Layout.fillWidth: true
                        }

                        QGCColoredImage{
                            Layout.preferredHeight: 10
                            Layout.preferredWidth: height
                            fillMode: Image.PreserveAspectFit
                            Layout.alignment: Qt.AlignRight
                            color: "white"
                            source: "/res/icons/pass.png"
                        }
                    }
                }

            }
        }
    }
}
