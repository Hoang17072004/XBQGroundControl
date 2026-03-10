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
    // clip: true
    // id:     control
    width:  parent.width
    height: ScreenTools.toolbarHeight
    // property color  _mainStatusBGColor: "white"

    property var    _activeVehicle:     QGroundControl.multiVehicleManager.activeVehicle
    property bool   _communicationLost: _activeVehicle ? _activeVehicle.vehicleLinkManager.communicationLost : false
    property color  _mainStatusBGColor: qgcPal.brandingPurple
    property real   _leftRightMargin:   ScreenTools.defaultFontPixelWidth * 0.75
    property var    _guidedController:  globals.guidedControllerFlyView


    // property int _currentMissionIndex : _activeVehicle?_activeVehicle.missionCurrentItem:-1
    // property var    _currentMissionItem:       _currentMissionIndex!=-1?  _planMasterController.missionController.visualItems.get(_currentMissionIndex):null
    //end
    // property int imageheight
    function dropMainStatusIndicatorTool() {
        mainStatusIndicator.dropMainStatusIndicator();
    }
    Rectangle{
        anchors.left: parent.left
        // anchors.right: parent.right
        anchors.top: parent.bottom
        height: 10
        width: parent.width*mainWindow.lowestbatterypercent/100.0
        color: "#45a83c"
        // Thêm đoạn này vào:
            Behavior on width {
                NumberAnimation {
                    duration: 500       // Thời gian chạy animation (500ms)
                    easing.type: Easing.InOutQuad // Kiểu chuyển động (mượt ở đầu và cuối)
                }
            }
    }
    GuidedActionConfirm {
        anchors.top: parent.bottom
        anchors.topMargin: 10
        anchors.horizontalCenter: parent.horizontalCenter
        id:                         guidedActionConfirm
        height:                     parent.height
        // anchors.horizontalCenter:   parent.horizontalCenter
        guidedController:           control._guidedController
        guidedValueSlider:          control.guidedValueSlider
        utmspSliderTrigger:         control.utmspSliderTrigger
        messageDisplay:             guidedActionMessageDisplay
        // Rectangle{
        //     anchors.fill: parent

        // }
    }

    // Rectangle{
    //     anchors.top: parent.bottom
    //     anchors.topMargin: 10
    //     anchors.horizontalCenter: parent.horizontalCenter
    //     height: parent.height
    //     width: guidedActionConfirm.width+20
    //     // color: "transparent"

    // }
    RowLayout{
        id:layoutmain
        anchors.fill: parent
        // anchors.margins: 10
        spacing: 0

        // height: parent.height
        // Text{
        //     text: mainWindow.isflyview?"Co kdkdkd":"Khong dkdkdk"
        // }

        Rectangle{
            color: "transparent"
            Rectangle{
                anchors.fill: parent
                color: "#532013"
                 opacity: 0.8
            }

            Layout.fillHeight: true
            Layout.preferredWidth: height
            Image{
                anchors.margins: 4
                anchors.fill: parent
                source: "/res/icons/mycompany.jpg"
                // Layout.fillHeight: true
                // Layout.margins: 4
                // Layout.preferredHeight: 50
                // Layout.alignment: Qt.AlignVCenter
                // Layout.preferredWidth: height
                fillMode: Image.PreserveAspectFit


            }
            MouseArea{
                anchors.fill: parent
                onClicked: {
                          mainWindow.showToolSelectDialog()
                }
            }
        }



        // QGCToolBarButton {
        //     id:                 qgcButton
        //     Layout.fillHeight:  true
        //     icon.source:        "/res/QGCLogoFull.svg"
        //     logo:               true
        //     onClicked:          mainWindow.showToolSelectDialog()
        // }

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

            RowLayout {
                height: parent.height - 20
                width: parent.width
                anchors.verticalCenter: parent.verticalCenter
                spacing: 10 // Khoảng cách giữa các item

                MainStatusIndicator {
                    Layout.leftMargin: 10
                    Layout.alignment: Qt.AlignVCenter
                    pointSize: 16
                    Layout.fillWidth: true
                    Layout.fillHeight: true
                }

                Item {
                    Layout.fillWidth: true
                }
                FlightModeIndicator {
                    Layout.fillHeight: true
                    // height: parent.height
                    visible: _activeVehicle
                }

                // Sử dụng một Row hoặc RowLayout để nhóm các indicator từ Repeater
                Row {
                    id: indicatorRow
                    Layout.fillHeight: true
                    spacing: 20
                    // FlightModeIndicator {
                    //     height: parent.height
                    //     visible: _activeVehicle
                    // }
                    Repeater {
                        model: QGroundControl.corePlugin.toolBarIndicators
                        Loader {
                            height: parent.height
                            // Bỏ Layout.fillWidth: true, để item tự quyết định chiều rộng
                            source: modelData
                            visible: item && item.showIndicator
                        }
                    }

                    Repeater {
                        model: _activeVehicle ? _activeVehicle.toolIndicators : []
                        Loader {
                            height: parent.height
                            source: modelData
                            visible: item && item.showIndicator
                        }
                    }
                    // Text {
                    //     id: clockText
                    //     font.pointSize: 20

                    //     Timer {
                    //         interval: 1000 // 1 giây cập nhật 1 lần
                    //         running: true
                    //         repeat: true
                    //         onTriggered: {
                    //             clockText.text = Qt.formatDateTime(new Date(), "dddd, dd/MM/yyyy HH:mm:ss")
                    //         }
                    //     }
                    // }
                }
                Rectangle{
                    visible: control.width>700//layoutmain.implicitWidth
                    Layout.fillHeight: true
                    Layout.preferredWidth: clocklayout.implicitWidth
                    color: "transparent"
                    Layout.rightMargin: 20

                    // Layout.preferred

                    Timer{
                        id: timer
                        interval: 1000
                        running: true
                        repeat: true
                        onTriggered: {
                            let arr=["Sunday","Monday","Tuesday","Wedesaday","Friday","Thurday","Satureday"]
                            let months=["Jan","Feb","Mar","Apr","May","Jun","Jul","Aug","Sep","Oct","Nov","Dec"]
                            let data=new Date()

                            let day=data.getDate()
                            let month=data.getMonth()+1
                            let year=data.getFullYear()
                            let weekday=data.getDay()
                            let hours=data.getHours()
                            let minutes=data.getMinutes()
                            hourcomponent.text=hours+":"+minutes
                            dayofweek.text=arr[weekday]
                            datecomponent.text=day + " "+months[month]

                        }
                    }
                    RowLayout{
                        height: parent.height
                        id:clocklayout
                        spacing: 10
                        Text{
                            id:hourcomponent
                            color: "white"
                            text: "11:30"
                            font.pointSize: 14

                        }
                        ColumnLayout{
                            Text{
                                id:dayofweek
                                color: "white"
                                text: "Mon"
                                font.pointSize: 10
                            }
                            Text{
                                id: datecomponent
                                color: "white"
                                text: "15 January"
                                font.pointSize: 10
                            }
                        }
                    }
                }


                // Nếu muốn đẩy các item về bên trái và để khoảng trống bên phải
                // Item {
                //     Layout.fillWidth: true
                // }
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
