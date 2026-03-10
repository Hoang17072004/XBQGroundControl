import QtQuick

Rectangle {
    id: root
    property int w
    property int h
    property string label
    property real conf

    width: w
    height: h
    color: "transparent"
    border.width: 2
    border.color: "red"

    Text {
        text: label + " " + (conf * 100).toFixed(1) + "%"
        color: "red"
        anchors.bottom: parent.top
    }

    // Timer {
    //     interval: 1000   // ms
    //     running: true
    //     repeat: false
    //     onTriggered: root.destroy()
    // }
}
