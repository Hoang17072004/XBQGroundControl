import QtQuick
import QtQuick.Controls
import QtQuick.Layouts
import QGroundControl
import QGroundControl.FlyView
import QGroundControl.Controls
import QGroundControl.FactControls
Rectangle{
    id:control
    color: ScreenTools.graycolor
    // property bool noMessages: messageText.length === 0
    property int _severity: 2
    property color  _mainStatusBGColor: qgcPal.brandingPurple
    property bool   _communicationLost: _activeVehicle ? _activeVehicle.vehicleLinkManager.communicationLost : false
    property real   _leftRightMargin:   ScreenTools.defaultFontPixelWidth * 0.75
    property var    _guidedController:  globals.guidedControllerFlyView
    // id:root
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

    function _recalcLowestBatteryIdFromVoltage() {
        if (_activeVehicle) {
            // If there is only one battery then it is the lowest
            if (_activeVehicle.batteries.count === 1) {
                _lowestBatteryId = _activeVehicle.batteries.get(0).id.rawValue
                _loweresBatteryValue=_activeVehicle.batteries.get(0).voltage.rawValue
                return
            }

            // If we have valid voltage for all batteries we use that to determine lowest battery
            let allHaveVoltage = true
            for (var i = 0; i < _activeVehicle.batteries.count; i++) {
                let battery = _activeVehicle.batteries.get(i)
                if (isNaN(battery.voltage.rawValue)) {
                    allHaveVoltage = false
                    break
                }
            }
            if (allHaveVoltage) {
                let lowestBattery = _activeVehicle.batteries.get(0)
                let lowestBatteryId = lowestBattery.id.rawValue
                for (var i = 1; i < _activeVehicle.batteries.count; i++) {
                    let battery = _activeVehicle.batteries.get(i)
                    if (battery.voltage.rawValue < lowestBattery.voltage.rawValue) {
                        lowestBattery = battery
                        lowestBatteryId = battery.id.rawValue

                    }
                }
                _loweresBatteryValue=lowestBattery.voltage.rawValue
                _lowestBatteryId = lowestBatteryId
                return
            }
        }

        // Couldn't determine lowest battery, show all
        _lowestBatteryId = -1
    }

    function _recalcLowestBatteryIdFromPercentage() {
        if (_activeVehicle) {
            // If there is only one battery then it is the lowest
            if (_activeVehicle.batteries.count === 1) {
                _lowestBatteryId = _activeVehicle.batteries.get(0).id.rawValue
                _loweresBatteryValue=_activeVehicle.batteries.get(0).voltage.rawValue
                _loweresBatteryPercent=_loweresBatteryValue
                mainWindow.lowestbatterypercent=_loweresBatteryPercent
                return
            }

            // If we have valid percentage for all batteries we use that to determine lowest battery
            let allHavePercentage = true
            for (var i = 0; i < _activeVehicle.batteries.count; i++) {
                let battery = _activeVehicle.batteries.get(i)
                if (isNaN(battery.percentRemaining.rawValue)) {
                    allHavePercentage = false
                    break
                }
            }
            if (allHavePercentage) {
                let lowestBattery = _activeVehicle.batteries.get(0)
                let lowestBatteryId = lowestBattery.id.rawValue
                for (var i = 1; i < _activeVehicle.batteries.count; i++) {
                    let battery = _activeVehicle.batteries.get(i)
                    if (battery.percentRemaining.rawValue < lowestBattery.percentRemaining.rawValue) {
                        lowestBattery = battery
                        lowestBatteryId = battery.id.rawValue

                    }
                }
                _lowestBatteryId = lowestBatteryId
                _loweresBatteryValue=lowestBattery.percentRemaining.rawValue
                mainWindow.lowestbatterypercent=_loweresBatteryPercent
                _loweresBatteryPercent=_loweresBatteryValue
                return
            }
        }

        // Couldn't determine lowest battery, show all
        _lowestBatteryId = -1
    }

    function _recalcLowestBatteryIdFromChargeState() {
        if (_activeVehicle) {
            // If there is only one battery then it is the lowest
            if (_activeVehicle.batteries.count === 1) {
                _lowestBatteryId = _activeVehicle.batteries.get(0).id.rawValue
                _loweresBatteryValue=_activeVehicle.batteries.get(0).chargeState.rawValue
                return
            }

            // If we have valid chargeState for all batteries we use that to determine lowest battery
            let allHaveChargeState = true
            for (var i = 0; i < _activeVehicle.batteries.count; i++) {
                let battery = _activeVehicle.batteries.get(i)
                if (battery.chargeState.rawValue === MAVLink.MAV_BATTERY_CHARGE_STATE_UNDEFINED) {
                    allHaveChargeState = false
                    break
                }
            }
            if (allHaveChargeState) {
                let lowestBattery = _activeVehicle.batteries.get(0)
                let lowestBatteryId = lowestBattery.id.rawValue
                for (var i = 1; i < _activeVehicle.batteries.count; i++) {
                    let battery = _activeVehicle.batteries.get(i)
                    if (battery.chargeState.rawValue > lowestBattery.chargeState.rawValue) {
                        lowestBattery = battery
                        lowestBatteryId = battery.id.rawValue
                    }
                }
                _lowestBatteryId = lowestBatteryId
                _loweresBatteryValue=lowestBattery.chargeState.rawValue
                return
            }
        }

        // Couldn't determine lowest battery, show all
        _lowestBatteryId = -1
    }

    function _recalcLowestBatteryId() {
        if (!_activeVehicle || _activeVehicle.batteries.count === 0) {
            _lowestBatteryId = -1
            _loweresBatteryValue=0
            return
        }
        if (_batterySettings.valueDisplay.rawValue === 0) {
            // User wants percentage display so use that if available
            _recalcLowestBatteryIdFromPercentage()
        } else if (_batterySettings.valueDisplay.rawValue === 1) {
            // User wants voltage display so use that if available
            _recalcLowestBatteryIdFromVoltage()
        }
        // If we still dont have a lowest battery id then try charge state
        if (_lowestBatteryId === -1) {
            _recalcLowestBatteryIdFromChargeState()
        }
    }

    Component.onCompleted: _recalcLowestBatteryId()

    Connections {
        target: _activeVehicle ? _activeVehicle.batteries : null
        function onCountChanged() {_recalcLowestBatteryId() }
    }

    //end from  battery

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
    RowLayout{
        anchors.fill: parent
        id:mainlayout
        anchors.topMargin: 4
        anchors.bottomMargin: 4
        anchors.leftMargin: 10
        anchors.rightMargin: 10
        QGCColoredImage{
            source: "/res/icons/tsallaloww1.png"
            id: controlicon
            Layout.fillHeight: true
            Layout.preferredWidth: height
            fillMode: Image.PreserveAspectFit
            // Layout.preferredWidth: 20
            color: "white"
            // Component{
            //     id: tempcomponent
            //     Rectangle{
            //         width: 100
            //         height: 200
            //         color: "red"
            //     }
            // }

            MouseArea{
                anchors.fill: parent
                onClicked: {
                    mainWindow.showLanding()
                }
            }
        }
        QGCToolBarButton {
            id:                 qgcButton
            Layout.fillHeight:  true
            icon.source:        "/res/QGCLogoFull.svg"
            logo:               true
            onClicked:          mainWindow.showToolSelectDialog()
        }
        Item{
            Layout.fillWidth: true
        }

        Rectangle{
            color: ScreenTools.blurgraycolor
            Layout.fillHeight: true
            radius: 20
            width: centerlayout.implicitWidth+20
            RowLayout{
                id:centerlayout
                height: parent.height-6
                anchors.centerIn: parent
                Button{
                    id:videosbutton
                    text: qsTr("Videos")
                    property bool choosed:false
                    hoverEnabled: true
                    icon.source: "/res/icons/camera1.png"
                    icon.color: videosbutton.choosed?ScreenTools.blurgraycolor: "white"

                    contentItem: Row{
                        anchors.centerIn: parent

                        spacing: 8
                        QGCColoredImage{
                            source: videosbutton.icon.source
                            color: videosbutton.choosed?"black": "white"
                            anchors.verticalCenter: parent.verticalCenter

                            width: 20
                            height: 20
                        }
                        Text{
                            text: videosbutton.text
                            color:videosbutton.choosed?"black" :"white"
                            font.pointSize: 12
                            horizontalAlignment: Text.AlignHCenter
                            verticalAlignment: Text.AlignVCenter
                            anchors.verticalCenter: parent.verticalCenter
                        }
                    }
                    background: Rectangle{
                        implicitWidth: 80
                        implicitHeight: centerlayout.height
                        radius:20
                        color: videosbutton.choosed?"white":ScreenTools.blurgraycolor

                    }
                    onClicked:{
                        videosbutton.choosed=true
                        photobutton.choosed=false
                    }


                }
                Button{
                    id:photobutton
                    text: qsTr("Photos")
                    property bool choosed:false
                    hoverEnabled: true
                    icon.source: "/res/icons/camera2.png"
                    icon.color: photobutton.choosed?ScreenTools.blurgraycolor: "white"

                    contentItem: Row{
                        anchors.centerIn: parent
                        spacing: 8
                        QGCColoredImage{
                            source: photobutton.icon.source
                            color: photobutton.choosed?"black": "white"
                            anchors.verticalCenter: parent.verticalCenter
                            width: 20
                            height: 20
                        }
                        Text{
                            text: photobutton.text
                            color:photobutton.choosed?"black" :"white"
                            font.pointSize: 12
                            horizontalAlignment: Text.AlignHCenter
                            verticalAlignment: Text.AlignVCenter
                            anchors.verticalCenter: parent.verticalCenter
                        }
                    }
                    background: Rectangle{
                        implicitWidth: 80
                        implicitHeight: centerlayout.height
                        radius:20
                        color: photobutton.choosed?"white":ScreenTools.blurgraycolor

                    }
                    onClicked:{
                        videosbutton.choosed=false
                        photobutton.choosed=true
                    }
                }
            }
        }

        Item {
            Layout.fillWidth: true
        }
        RowLayout{
            Layout.fillHeight: true
            Layout.alignment: Qt.AlignRight
            Rectangle{
                Layout.fillHeight: true
                Layout.preferredWidth: height
                color:  "#555555"
                radius: width/2
                id:batterybutton
                MouseArea {
                    anchors.fill:   parent
                    onClicked:      mainWindow.showIndicatorDrawer(batteryPopup, batterybutton)
                }
                ColumnLayout{
                    spacing: 0
                    anchors.centerIn: parent


                    QGCColoredImage{
                        color: "white"
                        Layout.preferredWidth: 24
                        Layout.preferredHeight: 12
                        // fillMode: Image.PreserveAspectFit
                        id:batteryimage
                        fillMode: Image.PreserveAspectFit
                        source: "/res/icons/battery.svg"
                        Rectangle{
                            anchors.top: parent.top
                            anchors.topMargin: 2
                            anchors.bottom: parent.bottom
                            anchors.bottomMargin: 2
                            // height: parent.implicitHeight -4//*0.4
                            // anchors.topMargin: -1
                            anchors.left: parent.left
                            anchors.leftMargin: 2
                            // anchors.verticalCenter: parent.verticalCenter
                            color: "white"
                            width: Math.min(parent.width*_loweresBatteryPercent/100.0,parent.width-10)
                            // topLeftRadius: 2
                            // topRightRadius: 2
                            radius: 2

                        }
                    }
                    RowLayout {
                        id:             batteryIndicatorRow
                        // anchors.top:    parent.top
                        // anchors.bottom: parent.bottom
                        spacing:        ScreenTools.defaultFontPixelWidth / 2

                        Repeater {
                            model: _activeVehicle ? _activeVehicle.batteries : 0

                            Loader {
                                Layout.fillHeight:  true
                                sourceComponent:    batteryVisual
                                visible:            control._lowestBatteryId === -1 || object.id.rawValue === control._lowestBatteryId || !control._batterySettings.consolidateMultipleBatteries.rawValue

                                property var battery: object
                            }
                        }
                    }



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
            width: Math.min(0.5*control.width,280)
            height: Math.min(0.5*control.parent.height+50,mainnotifylayout.implicitHeight+50)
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
    Component {
        id: batteryVisual

        Row {
            Layout.fillHeight:  true
            spacing:            ScreenTools.defaultFontPixelWidth / 4
            Layout.alignment: Qt.AlignHCenter

            function getBatteryColor() {
                switch (battery.chargeState.rawValue) {
                    case MAVLink.MAV_BATTERY_CHARGE_STATE_OK:
                        if (!isNaN(battery.percentRemaining.rawValue)) {
                            if (battery.percentRemaining.rawValue > threshold1) {
                                return qgcPal.colorGreen
                            } else if (battery.percentRemaining.rawValue > threshold2) {
                                return qgcPal.colorYellowGreen
                            } else {
                                return qgcPal.colorYellow
                            }
                        } else {
                            return qgcPal.text
                        }
                    case MAVLink.MAV_BATTERY_CHARGE_STATE_LOW:
                        return qgcPal.colorOrange
                    case MAVLink.MAV_BATTERY_CHARGE_STATE_CRITICAL:
                    case MAVLink.MAV_BATTERY_CHARGE_STATE_EMERGENCY:
                    case MAVLink.MAV_BATTERY_CHARGE_STATE_FAILED:
                    case MAVLink.MAV_BATTERY_CHARGE_STATE_UNHEALTHY:
                        return qgcPal.colorRed
                    default:
                        return qgcPal.text
                }
            }

            function getBatterySvgSource() {
                switch (battery.chargeState.rawValue) {
                    case MAVLink.MAV_BATTERY_CHARGE_STATE_OK:
                        if (!isNaN(battery.percentRemaining.rawValue)) {
                            if (battery.percentRemaining.rawValue > threshold1) {
                                return "/qmlimages/BatteryGreen.svg"
                            } else if (battery.percentRemaining.rawValue > threshold2) {
                                return "/qmlimages/BatteryYellowGreen.svg"
                            } else {
                                return "/qmlimages/BatteryYellow.svg"
                            }
                        }
                    case MAVLink.MAV_BATTERY_CHARGE_STATE_LOW:
                        return "/qmlimages/BatteryOrange.svg" // Low with orange svg
                    case MAVLink.MAV_BATTERY_CHARGE_STATE_CRITICAL:
                        return "/qmlimages/BatteryCritical.svg" // Critical with red svg
                    case MAVLink.MAV_BATTERY_CHARGE_STATE_EMERGENCY:
                    case MAVLink.MAV_BATTERY_CHARGE_STATE_FAILED:
                    case MAVLink.MAV_BATTERY_CHARGE_STATE_UNHEALTHY:
                        return "/qmlimages/BatteryEMERGENCY.svg" // Exclamation mark
                    default:
                        return "/qmlimages/Battery.svg" // Fallback if percentage is unavailable
                }
            }

            function getBatteryPercentageText() {
                if (!isNaN(battery.percentRemaining.rawValue)) {
                    if (battery.percentRemaining.rawValue > 98.9) {
                        return qsTr("100%")
                    } else {
                        return battery.percentRemaining.valueString + battery.percentRemaining.units
                    }
                } else if (!isNaN(battery.voltage.rawValue)) {
                    return battery.voltage.valueString + battery.voltage.units
                } else if (battery.chargeState.rawValue !== MAVLink.MAV_BATTERY_CHARGE_STATE_UNDEFINED) {
                    return battery.chargeState.enumStringValue
                }
                return qsTr("n/a")
            }

            function getBatteryVoltageText() {
                if (!isNaN(battery.voltage.rawValue)) {
                    return battery.voltage.valueString + battery.voltage.units
                } else if (battery.chargeState.rawValue !== MAVLink.MAV_BATTERY_CHARGE_STATE_UNDEFINED) {
                    return battery.chargeState.enumStringValue
                }
                return qsTr("n/a")
            }

            Timer {
                id:         debounceRecalcTimer
                interval:   50
                running:    false
                repeat:     false
                onTriggered: {
                    control._recalcLowestBatteryId()
                }
            }
            Connections {
                target: battery.percentRemaining
                function onRawValueChanged() {
                    debounceRecalcTimer.restart()
                }
            }
            Connections {
                target: battery.voltage
                function onRawValueChanged() {
                    debounceRecalcTimer.restart()
                }
            }
            Connections {
                target: battery.chargeState
                function onRawValueChanged() {
                    debounceRecalcTimer.restart()
                }
            }

           //  QGCColoredImage {
           //      anchors.top:        parent.top
           //      anchors.bottom:     parent.bottom
           //      width:              height
           //      sourceSize.width:   width
           //      source:             getBatterySvgSource()
           //      fillMode:           Image.PreserveAspectFit
           //      color:              getBatteryColor()
           //  }

           // ColumnLayout {
           //      id:                     batteryInfoColumn
           //      anchors.top:            parent.top
           //      anchors.bottom:         parent.bottom
           //      spacing:                0
            QGCLabel {
                Layout.alignment:       Qt.AlignHCenter
                font.pointSize:         8//_showBoth ? ScreenTools.defaultFontPointSize : ScreenTools.mediumFontPointSize
                color:                 "white"// qgcPal.windowTransparentText
                text:                   getBatteryPercentageText()
                // anchors.centerIn: parent
                visible:                true//_showBoth ||_showVoltage
            }



           //      QGCLabel {
           //          Layout.alignment:       Qt.AlignHCenter
           //          font.pointSize:         _showBoth ? ScreenTools.defaultFontPointSize : ScreenTools.mediumFontPointSize
           //          color:                  qgcPal.windowTransparentText
           //          text:                   getBatteryVoltageText()
           //          visible:                _showBoth || _showVoltage
           //      }
           //  }
        }
    }


    Component {
        id: batteryPopup

        ToolIndicatorPage {
            showExpand:         expandedComponent ? true : false
            waitForParameters:  control.waitForParameters
            contentComponent:   batteryContentComponent
            expandedComponent:  batteryExpandedComponent
        }
    }



    Component {
        id: batteryContentComponent

        ColumnLayout {
            spacing: ScreenTools.defaultFontPixelHeight / 2

            Component {
                id: batteryValuesAvailableComponent

                QtObject {
                    property bool functionAvailable:         battery.function.rawValue !== MAVLink.MAV_BATTERY_FUNCTION_UNKNOWN
                    property bool showFunction:              functionAvailable && battery.function.rawValue != MAVLink.MAV_BATTERY_FUNCTION_ALL
                    property bool temperatureAvailable:      !isNaN(battery.temperature.rawValue)
                    property bool currentAvailable:          !isNaN(battery.current.rawValue)
                    property bool mahConsumedAvailable:      !isNaN(battery.mahConsumed.rawValue)
                    property bool timeRemainingAvailable:    !isNaN(battery.timeRemaining.rawValue)
                    property bool percentRemainingAvailable: !isNaN(battery.percentRemaining.rawValue)
                    property bool chargeStateAvailable:      battery.chargeState.rawValue !== MAVLink.MAV_BATTERY_CHARGE_STATE_UNDEFINED
                }
            }

            Repeater {
                model: _activeVehicle ? _activeVehicle.batteries : 0

                SettingsGroupLayout {
                    heading:        qsTr("Battery %1").arg(_activeVehicle.batteries.length === 1 ? qsTr("Status") : object.id.rawValue)
                    contentSpacing: 0
                    showDividers:   false

                    property var batteryValuesAvailable: batteryValuesAvailableLoader.item

                    Loader {
                        id:                 batteryValuesAvailableLoader
                        sourceComponent:    batteryValuesAvailableComponent

                        property var battery: object
                    }

                    LabelledLabel {
                        label:  qsTr("Charge State")
                        labelText:  object.chargeState.enumStringValue
                        visible:    batteryValuesAvailable.chargeStateAvailable
                    }

                    LabelledLabel {
                        label:      qsTr("Remaining")
                        labelText:  object.timeRemainingStr.value
                        visible:    batteryValuesAvailable.timeRemainingAvailable
                    }

                    LabelledLabel {
                        label:      qsTr("Remaining")
                        labelText:  object.percentRemaining.valueString + " " + object.percentRemaining.units
                        visible:    batteryValuesAvailable.percentRemainingAvailable
                    }

                    LabelledLabel {
                        label:      qsTr("Voltage")
                        labelText:  object.voltage.valueString + " " + object.voltage.units
                    }

                    LabelledLabel {
                        label:      qsTr("Consumed")
                        labelText:  object.mahConsumed.valueString + " " + object.mahConsumed.units
                        visible:    batteryValuesAvailable.mahConsumedAvailable
                    }

                    LabelledLabel {
                        label:      qsTr("Temperature")
                        labelText:  object.temperature.valueString + " " + object.temperature.units
                        visible:    batteryValuesAvailable.temperatureAvailable
                    }

                    LabelledLabel {
                        label:      qsTr("Function")
                        labelText:  object.function.enumStringValue
                        visible:    batteryValuesAvailable.showFunction
                    }
                }
            }
        }
    }

    Component {
        id: batteryExpandedComponent

        ColumnLayout {
            spacing: ScreenTools.defaultFontPixelHeight / 2

            property real batteryIconHeight: ScreenTools.defaultFontPixelWidth * 3

            FactPanelController { id: controller }

            SettingsGroupLayout {
                heading:            qsTr("Battery Display")
                Layout.fillWidth:   true

                FactCheckBoxSlider {
                    Layout.fillWidth:   true
                    fact:               _batterySettings.consolidateMultipleBatteries
                    text:               qsTr("Only show battery with lowest charge")
                    visible:            fact.visible
                }

                LabelledFactComboBox {
                    label:      qsTr("Value")
                    fact:       _batterySettings.valueDisplay
                    visible:    fact.visible
                }

                ColumnLayout {
                    QGCLabel { text: qsTr("Coloring") }

                    RowLayout {
                        spacing: ScreenTools.defaultFontPixelWidth

                        // Battery 100%
                        RowLayout {
                            spacing: ScreenTools.defaultFontPixelWidth * 0.05  // Tighter spacing for icon and label
                            QGCColoredImage {
                                source: "/qmlimages/BatteryGreen.svg"
                                width: height
                                height: batteryIconHeight
                                fillMode: Image.PreserveAspectFit
                                color: qgcPal.colorGreen
                            }
                            QGCLabel { text: qsTr("100%") }
                        }

                        // Threshold 1
                        RowLayout {
                            spacing: ScreenTools.defaultFontPixelWidth * 0.05  // Tighter spacing for icon and field
                            QGCColoredImage {
                                source: "/qmlimages/BatteryYellowGreen.svg"
                                width: height
                                height: batteryIconHeight
                                fillMode: Image.PreserveAspectFit
                                color: qgcPal.colorYellowGreen
                            }
                            FactTextField {
                                id: threshold1Field
                                fact: _batterySettings.threshold1
                                implicitWidth: ScreenTools.defaultFontPixelWidth * 6
                                height: ScreenTools.defaultFontPixelHeight * 1.5
                                enabled: fact.visible
                                onEditingFinished: {
                                    // Validate and set the new threshold value
                                    _batterySettings.setThreshold1(parseInt(text));
                                }
                            }
                        }

                        // Threshold 2
                        RowLayout {
                            spacing: ScreenTools.defaultFontPixelWidth * 0.05  // Tighter spacing for icon and field
                            QGCColoredImage {
                                source: "/qmlimages/BatteryYellow.svg"
                                width: height
                                height: batteryIconHeight
                                fillMode: Image.PreserveAspectFit
                                color: qgcPal.colorYellow
                            }
                            FactTextField {
                                fact: _batterySettings.threshold2
                                implicitWidth: ScreenTools.defaultFontPixelWidth * 6
                                height: ScreenTools.defaultFontPixelHeight * 1.5
                                enabled: fact.visible
                                onEditingFinished: {
                                    // Validate and set the new threshold value
                                    _batterySettings.setThreshold2(parseInt(text));
                                }
                            }
                        }

                        // Low state
                        RowLayout {
                            spacing: ScreenTools.defaultFontPixelWidth * 0.05  // Tighter spacing for icon and label
                            QGCColoredImage {
                                source: "/qmlimages/BatteryOrange.svg"
                                width: height
                                height: batteryIconHeight
                                fillMode: Image.PreserveAspectFit
                                color: qgcPal.colorOrange
                            }
                            QGCLabel { text: qsTr("Low") }
                        }

                        // Critical state
                        RowLayout {
                            spacing: ScreenTools.defaultFontPixelWidth * 0.05  // Tighter spacing for icon and label
                            QGCColoredImage {
                                source: "/qmlimages/BatteryCritical.svg"
                                width: height
                                height: batteryIconHeight
                                fillMode: Image.PreserveAspectFit
                                color: qgcPal.colorRed
                            }
                            QGCLabel { text: qsTr("Critical") }
                        }
                    }
                }
            }

            Loader {
                Layout.fillWidth:   true
                source:             _activeVehicle.expandedToolbarIndicatorSource("Battery")
            }

            SettingsGroupLayout {
                visible: _activeVehicle.autopilotPlugin.knownVehicleComponentAvailable(AutoPilotPlugin.KnownPowerVehicleComponent) &&
                            QGroundControl.corePlugin.showAdvancedUI

                LabelledButton {
                    label:      qsTr("Vehicle Power")
                    buttonText: qsTr("Configure")

                    onClicked: {
                        mainWindow.showKnownVehicleComponentConfigPage(AutoPilotPlugin.KnownPowerVehicleComponent)
                        mainWindow.closeIndicatorDrawer()
                    }
                }
            }
        }
    }


}
