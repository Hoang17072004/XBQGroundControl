import QtQuick
import QtQuick.Shapes
import QtQuick.Controls
import QtQuick.Layouts
import QGroundControl.Controls

Rectangle{
    // anchors.verticalCenter: parent.verticalCenter
    // anchors.left: parent.left
    // anchors.leftMargin: 4
    width: 30
    height: 60
    color: "transparent"
    property bool expand: false
    id:root
    // signal clicked

    Rectangle{
        anchors.fill: parent
        color: ScreenTools.graycolor
        opacity: 0.8
        radius: 6
    }

    Shape {
        width: 10
        height: 20
        anchors.verticalCenter: parent.verticalCenter
        anchors.left: parent.left
        anchors.leftMargin: 8
        visible: !expand

        ShapePath {
            strokeColor: "white"
            strokeWidth: 2
            fillColor: "white"

            // Đỉnh mũi tên (bên phải, giữa chiều cao)
            startX: 10; startY: 10

            // Góc trên bên trái
            PathLine { x: 0; y: 0 }

            // Góc dưới bên trái
            PathLine { x: 0; y: 20 }

            // Quay lại đỉnh mũi tên
            PathLine { x: 10; y: 10 }

        }


    }
    Shape {
        width: 10
        height: 20
        anchors.verticalCenter: parent.verticalCenter
        anchors.left: parent.left
        anchors.leftMargin: 8
        visible: expand
        ShapePath {
            strokeColor: "white"
            strokeWidth: 1
            fillColor: "white"

            // Đỉnh mũi tên (bên trái, giữa)
            startX: 0; startY: 10

            // Góc trên bên phải
            PathLine { x: 10; y: 0 }

            // Góc dưới bên phải
            PathLine { x: 10; y: 20 }

            // Đóng về đỉnh
            PathLine { x: 0; y: 10 }
        }
    }
    MouseArea{
        anchors.fill: parent
        onClicked: {
            expand=!expand
        }
    }


}
