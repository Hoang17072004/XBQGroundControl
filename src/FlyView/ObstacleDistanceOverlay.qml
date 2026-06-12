import QtQuick

import QGroundControl

Canvas {
    id: canvas
    anchors.fill: parent
    visible: true//QGroundControl.settingsManager.flyViewSettings.showObstacleDistanceOverlay.value > 0 && _activeVehicle && _activeVehicle.objectAvoidance.available

    // property var    curSystem:          controller ? controller.activeSystem : null
    // property var    curMessage:         curSystem && curSystem.messages.count ? curSystem.messages.get(curSystem.selected) : null
    // property int    curCompID:          0
    // property real   maxButtonWidth:     0
    // property var obstacleDistanceMessage: curSystem&&curSystem.messages.count?curSystem.findMessage(330,1):null

    // onObstacleDistanceMessageChanged: {
    //     if (!obstacleDistanceMessage) return;
    //     for (let i=0;i<obstacleDistanceMessage.count;i++) {
    //         console.log("hello anh em: ",obstacleDistanceMessage.fields[i].name,",co day nghe: ",obstacleDistanceMessage.fields[i].value)
    //     }
    // }
    // onCurSystemChanged: {
    //     if (curSystem) console.log("Change cur system"); else console.log("Not changed");
    // }


    // MAVLinkInspectorController {
    //     id: controller
    // }
    // RowLayout{
    //     anchors.centerIn: parent
    //     Repeater{
    //         model:obstacleDistanceMessage? obstacleDistanceMessage.fields:[]
    //         delegate: ColumnLayout{
    //             Text{
    //                 text:modelData.value
    //             }
    //             Text{
    //                 text:modelData.name
    //             }
    //         }

    //     }
    // }



    property var showText: true
    property var interval: 200
    property var _ranges: []
    property var _incrementDeg: 0
    property var _offsetDeg: 0
    property var _heading: 0
    property var _maxRadiusMeters: 0
    property var _rangesLen: 0
    property var _degToRangeIdx: function(deg, useHeading) {
        return rangeIdx(deg, _incrementDeg, _offsetDeg, _rangesLen, useHeading ? _heading : 0)
    }
    property var _rangeToShow: function(range) {
        const feets = QGroundControl.settingsManager.unitsSettings.horizontalDistanceUnits.value === UnitsSettings.HorizontalDistanceUnitsFeet
        range = feets ? range * 3.2808399 : range
        return range.toFixed(2)
    }
    // Text {
    //     text:
    // }
    // Rectangle{
    //     color: "red"
    //     width: 200
    //     height: 200
    //     anchors.centerIn: parent
    // }

    // Converts degrees to index from ranges
    function rangeIdx(deg, increment, offset, len, heading) {
        var degrees = deg + offset - heading
        if (degrees > 360) degrees = degrees - 360
        if (degrees < 0) degrees = degrees + 360;
        const i = degrees / increment
        return (len + Math.ceil(i)) % len
    }

    Timer {
        interval: canvas.interval
        running: true
        repeat: true
        onTriggered: canvas.requestPaint()
    }

    onPaint: {
        //test
        // obstacleDistanceMessage= curSystem&&curSystem.messages.count?curSystem.findMessage(330,1):null
        // print("Len: ",obstacleDistanceMessage.count)
        // for (let i=0;i<obstacleDistanceMessage.fields.length;i++) {
        //     console.log("hello anh em: ",obstacleDistanceMessage.fields[i].name,",co day nghe: ",obstacleDistanceMessage.fields[i].value)
        // }
        //endtest
        if (!_activeVehicle)
            return

        var ctx = getContext("2d");
        ctx.reset()

        _ranges = _activeVehicle.objectAvoidance.distances
        // for (let i=0;i<_ranges.length;i++) {
        //     console.log("Range I: ",i,",vlaue=",_ranges[i])
        // }

        _incrementDeg = _activeVehicle.objectAvoidance.increment
        if (_ranges.length == 0 || _incrementDeg == 0)
            return

        _offsetDeg = _activeVehicle.objectAvoidance.angleOffset
        _heading = _activeVehicle.heading.value
        _maxRadiusMeters = _activeVehicle.objectAvoidance.maxDistance / 100
        _rangesLen = 360.0 / _incrementDeg
        if (_rangesLen > _ranges.length)
            _rangesLen = _ranges.length

        paintObstacleOverlay(ctx)
    }
}
