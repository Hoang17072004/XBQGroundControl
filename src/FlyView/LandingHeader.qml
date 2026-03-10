import QtQuick
import QtQuick.Controls
import QtQuick.Layouts
import QGroundControl
import QGroundControl.FlyView
import QGroundControl.Controls
Rectangle{
    color: ScreenTools.graycolor
    // property bool noMessages: messageText.length === 0
    property int _severity: 2
    property color  _mainStatusBGColor: qgcPal.brandingPurple
    property bool   _communicationLost: _activeVehicle ? _activeVehicle.vehicleLinkManager.communicationLost : false
    property real   _leftRightMargin:   ScreenTools.defaultFontPixelWidth * 0.75
    property var    _guidedController:  globals.guidedControllerFlyView
    id:root
    property var _fact: null

    //myown
    property var    _activeVehicle:     QGroundControl.multiVehicleManager.activeVehicle
    property bool   _armed:             _activeVehicle ? _activeVehicle.armed : false
    property real   _margins:           ScreenTools.defaultFontPixelWidth
    property real   _spacing:           ScreenTools.defaultFontPixelWidth / 2
    property bool   _allowForceArm:      false
    property bool   _healthAndArmingChecksSupported: _activeVehicle ? _activeVehicle.healthAndArmingCheckReport.supported : false
    property bool   _vehicleFlies:      _activeVehicle ? _activeVehicle.airShip || _activeVehicle.fixedWing || _activeVehicle.vtol || _activeVehicle.multiRotor : false
    property var    _vehicleInAir:      _activeVehicle ? _activeVehicle.flying || _activeVehicle.landing : false
    property bool   _vtolInFWDFlight:   _activeVehicle ? _activeVehicle.vtolInFwdFlight : false




    // width: mainlayout.preferredWidth
    // height: mainlayout.height
    function formatMessage(rawString) {
        // 1. Loại bỏ các thẻ HTML để lấy chuỗi text thuần túy
        const cleanText = rawString.replace(/<\/?[^>]+(>|$)/g, "").trim();

        // 2. Sử dụng Regex linh hoạt hơn
        // Nhóm 1: Nội dung trong [ ] (Thời gian)
        // Nhóm 2: Chữ sau dấu ] và trước dấu : (Severity)
        // Nhóm 3: Toàn bộ nội dung sau dấu : đầu tiên (Message)
        const regex = /\[(.*?)\]\s*([^:]+):\s*(.*)/;

        const match = cleanText.match(regex);

        if (match) {
            return {
                timestamp: match[1].trim(),
                severity: match[2].trim(),
                message: match[3].trim()
            };
        }

        return null;
    }
    // property string messageVehicle: text
    Component.onCompleted: {
        if (_activeVehicle) {
            // messageText.text = _activeVehicle.formattedMessages
            _activeVehicle.resetAllMessages()
            messageModel.clear()

        } else {
            // messageText.text = ""
            messageModel.clear()
            console.warn("_activeVehicle is null")
        }
    }

    Connections {
        target: _activeVehicle
        function onNewFormattedMessage(formattedMessage) {
            console.log("premess: ",formattedMessage)
            let t=formatMessage(formattedMessage)
            if (!t)  messageModel.append({"msgContent":"No data"})
            else
                messageModel.append({"msgContent":t.message})
            console.log("new message: ",t.message)
            // messageTe
            // messageText.insert(0, formatMessage(formattedMessage))
        }
    }

    // id:root
    radius: 4
    Rectangle{

        // Layout.alignment: Qt.AlignHCenter
        // Layout.fillHeight: true
        // Layout.fillWidth: true

        height: parent.height-8
        anchors.centerIn: parent
        color: ScreenTools.blurgraycolor
        width: Math.min(secondlayout.implicitWidth+20,0.4*root.width)
        clip: true
        radius: 8
        RowLayout{
            id:secondlayout
            spacing: 10
            anchors.fill: parent
            anchors.leftMargin: 10
            anchors.rightMargin: 10
            anchors.topMargin: 4
            anchors.bottomMargin: 4
            // anchors.horizontalCenter: parent.horizontalCenter
            QGCColoredImage{
                Layout.fillHeight: true
                Layout.preferredWidth: height
                fillMode: Image.PreserveAspectFit
                color: ScreenTools.greencolor
                source: "/res/icons/icon-park-outline_drone.png"

                // Layout.fillHeight: true
            }
            MainStatusIndicator{
                id:indicatorstatus
                Layout.preferredWidth: Math.min(indicatorstatus.implicitWidth,0.4*root.width)
                color: ScreenTools.greencolor
                Layout.fillHeight: true
            }

            // Text{
            //     text: qsTr("Ready to Fly")
            //     color: ScreenTools.greencolor
            //     font.pointSize: 12

            // }
        }
    }
    RowLayout{
        anchors.fill: parent
        id:mainlayout
        anchors.topMargin: 4
        anchors.bottomMargin: 4
        anchors.leftMargin: 10
        anchors.rightMargin: 10
        Image{
            source: "/res/icons/mycompany.jpg"
            id: controlicon
            Layout.fillHeight: true
            Layout.preferredWidth: height
            fillMode: Image.PreserveAspectFit
            // Layout.preferredWidth: 20
            // color: "white"
            MouseArea{
                anchors.fill: parent
                onClicked:          mainWindow.showToolSelectDialog()
            }

            // Component{
            //     id: tempcomponent
            //     Rectangle{
            //         width: 100
            //         height: 200
            //         color: "red"
            //     }
            // }

            // MouseArea{
            //     anchors.fill: parent
            //     onClicked: {
            //         mainWindow.showmypopup(tempcomponent, controlicon)
            //     }
            // }
        }
        // BatteryIndicator{

        // }

        // QGCToolBarButton {
        //     id:                 qgcButton
        //     Layout.fillHeight:  true
        //     icon.source:        "/res/QGCLogoFull.svg"
        //     logo:               true
        //     onClicked:          mainWindow.showToolSelectDialog()
        // }
        // Item{
        //     Layout.fillWidth: true
        // }
        Item{
            Layout.fillWidth: true
            Layout.fillHeight: true


        }
        // Item {
        //     Layout.fillWidth: true
        // }
        RowLayout{
            Layout.fillHeight: true
            Layout.alignment: Qt.AlignRight
            LandingHeaderButton{
                Layout.fillHeight: true
                Layout.preferredHeight: 40
                Layout.preferredWidth: height
                icon.source: "/res/icons/video.png"
                onClicked: {
                    mainWindow.showVideoPhoto()
                }
            }
            LandingHeaderButton{
                Layout.fillHeight: true
                Layout.preferredHeight: 40
                Layout.preferredWidth: height
                icon.source: "/res/icons/notify.png"
                onClicked: {
                    mainWindow.showmypopup(notifycomponent, this)
                }
            }
            LandingHeaderButton{
                Layout.fillHeight: true
                Layout.preferredHeight: 40
                Layout.preferredWidth: height
                icon.source: "/res/icons/avata2.png"
                onClicked: {
                    mainWindow.showmypopup(accountcomponent,this)
                }
            }

        }

    }
    ListModel{
        id: messageModel
    }
    Component{
        id:notifycomponent
        Rectangle{
            id: notifyRoot
            width: Math.min(0.5*root.width,280)
            height: Math.min(0.5*root.parent.height+50,mainnotifylayout.implicitHeight+50)
            color: "transparent"
            Rectangle{
                anchors.fill: parent

                opacity: 0.6
                color: ScreenTools.graycolor
                radius: 10
            }
            ColumnLayout{

                width: parent.width
                id: mainnotifylayout
                anchors.fill: parent
                anchors.margins: 10
                // anchors.rightMargin: 20
                // clip: true
                spacing: 20
                anchors.bottomMargin: 10
                Rectangle{
                    width: parent.width
                    Layout.preferredHeight: 30
                    color: ScreenTools.blurgraycolor
                    visible: messageModel.count==0

                    // Layout.margins: 10


                    radius: 10
                    Text{
                        anchors.centerIn: parent
                        text: qsTr("No message")
                        color: "white"
                        font.pointSize: 10
                    }
                }
                ScrollView{
                    Layout.fillWidth: true
                    height: notifyRoot.height-50
                    Layout.fillHeight: true

                    // Layout.topMargin: 20
                    // anchors.fill: parent
                    // anchors.topMargin: 10
                    // ScrollBar.vertical: ScrollBar {

                    //     hoverEnabled: false
                    // }



                    ListView{
                        id: templayout
                        implicitHeight: contentHeight
                        width: parent.width
                        model: messageModel
                        anchors.fill: parent

                        // anchors.topMargin: 20
                        anchors.margins: 10
                        // anchors.topMargin: 20
                        spacing: 6


                        delegate:  Rectangle{
                            // width: parent.width
                            width: parent.width
                            // Layout.preferredHeight: 100
                            color: ScreenTools.blurgraycolor
                            radius: 10

                            height: sublayout.implicitHeight+12

                            RowLayout{
                                anchors.verticalCenter: parent.verticalCenter
                                width: parent.width-10
                                id: sublayout
                                anchors.left: parent.left
                                //  anchors.margins: 10
                                clip: true
                                // anchors.leftMargin: 20
                                // anchors.rightMargin: 20

                                Row{
                                    // Layout.fillWidth: true
                                    // Layout.fillHeight: true
                                    // Layout.preferredWidth: 4

                                    Layout.margins: 8
                                    // Layout.leftMargin: 14
                                    spacing: 6
                                    Rectangle{
                                        height: 30
                                        width: height
                                        color: ScreenTools.greencolor
                                        radius: width/2
                                        QGCColoredImage{
                                            anchors.fill: parent
                                            anchors.margins: 4
                                            source:"/res/icons/icon-park-outline_drone.png"
                                            color: "black"
                                        }

                                    }

                                    Text{
                                        width: 60
                                        anchors.verticalCenter: parent.verticalCenter

                                        color: "white"
                                        font.pointSize: 10
                                        text: qsTr("Battery")
                                    }
                                }
                                Text{
                                    Layout.fillWidth: true
                                    Layout.rightMargin: 14
                                    rightPadding: 14
                                    // Layout.preferredWidth: 6
                                    text: model.msgContent//"Drone battery is low. Please connect to the charger"
                                    wrapMode: Text.WordWrap
                                    color: "white"
                                    Layout.preferredHeight: implicitHeight
                                }





                            }
                        }
                        onCountChanged: {
                            positionViewAtEnd() // Hoặc currentIndex = count - 1
                        }
                    }

                }
                Button{

                    text: qsTr("Clear all")
                    padding: 10
                    id: clearbutton
                    Layout.alignment: Qt.AlignRight

                    // Layout.rightMargin: 20
                    // Layout.bottomMargin: 20
                    background: Rectangle{
                        radius: 10
                        color: "black"
                        opacity: 0.6
                        // radius: 10

                    }
                    contentItem: Text{
                        text: clearbutton.text
                        font.pointSize: 10
                        color: "white"
                        horizontalAlignment: Text.AlignHCenter
                        verticalAlignment:  Text.AlignVCenter
                    }

                    onClicked: {
                        messageModel.clear()
                    }

                }
            }
        }
    }
    Component{
        id:accountcomponent

        Rectangle{
            width: accountmainlayout.implicitWidth+28
            height: accountmainlayout.implicitHeight+28
            color: "black"
            radius: 10
            ColumnLayout{
                id: accountmainlayout
                anchors.fill: parent
                anchors.margins: 10
                spacing: 10
                clip: true
                RowLayout{
                    spacing: 10
                    Rectangle{
                        color: "#625B71"
                        Layout.preferredHeight: 50
                        Layout.preferredWidth: height
                        radius: width/2
                        clip: true
                        QGCColoredImage{
                            anchors.fill: parent
                            source: "/res/icons/Avatar1.png"
                            color: "black"
                        }
                    }
                    Text{
                        text: qsTr("daikadauga")
                        color: "white"
                        font.pointSize: 12
                    }
                }
                Rectangle{
                    color: "#cc0104"
                    Layout.preferredWidth: logoutbuttonlayout.implicitWidth+20
                    Layout.preferredHeight: logoutbuttonlayout.implicitHeight+12
                    radius: 10
                    Layout.alignment: Qt.AlignHCenter
                    RowLayout{
                        anchors.centerIn: parent
                        anchors.margins: 6
                        id:logoutbuttonlayout
                        Text{
                            text: qsTr("Logout")
                            font.pointSize: 10
                            // Layout.verticalCenter: Text.verticalAlignment

                        }
                        QGCColoredImage{
                            Layout.preferredWidth: 20
                            Layout.preferredHeight: width
                            color: "white"
                            source: "/res/icons/logout.png"
                            Layout.alignment: Qt.AlignVCenter
                        }

                    }
                }
            }
        }

    }
}
