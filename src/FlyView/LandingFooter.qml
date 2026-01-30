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

    Component {
        id: batteryVisual

        Row {
            Layout.fillHeight:  true
            spacing:            ScreenTools.defaultFontPixelWidth / 4
            // anchors.centerIn: parent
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
                // anchors.centerIn: parent
                Layout.alignment:       Qt.AlignHCenter
                font.pointSize:         8//_showBoth ? ScreenTools.defaultFontPointSize : ScreenTools.mediumFontPointSize
                color:                 "white"// qgcPal.windowTransparentText
                text:                   getBatteryPercentageText()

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
}
