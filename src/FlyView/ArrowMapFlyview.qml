import QtQuick
import QtQuick.Shapes
import QtQuick.Controls
import QtQuick.Layouts
import QGroundControl.Controls

Rectangle{
    // anchors.verticalCenter: parent.verticalCenter
    // anchors.left: parent.left
    // anchors.leftMargin: 4
    width: height/2//30
    // id:root
    property int unit: width/3
    height: Math.min(60,0.1*parent.height)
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
        width: 1.0/3*parent.width
        height: 2*width
        anchors.verticalCenter: parent.verticalCenter
        anchors.left: parent.left
        anchors.leftMargin: 8
        visible: !expand

        ShapePath {
            strokeColor: "white"
            strokeWidth: 2
            fillColor: "white"

            // Đỉnh mũi tên (bên phải, giữa chiều cao)
            startX:unit ; startY: unit

            // Góc trên bên trái
            PathLine { x: 0; y: 0 }

            // Góc dưới bên trái
            PathLine { x: 0; y: 2*unit }

            // Quay lại đỉnh mũi tên
            PathLine { x: unit; y: unit }

        }


    }
    Shape {
        width: 1.0/3*parent.width
        height: 2*width
        anchors.verticalCenter: parent.verticalCenter
        anchors.left: parent.left
        anchors.leftMargin: 8
        visible: expand
        ShapePath {
            strokeColor: "white"
            strokeWidth: 1
            fillColor: "white"

            // Đỉnh mũi tên (bên trái, giữa)
            startX: 0; startY: unit

            // Góc trên bên phải
            PathLine { x: unit; y: 0 }

            // Góc dưới bên phải
            PathLine { x: unit; y: 2*unit }

            // Đóng về đỉnh
            PathLine { x: 0; y: unit }
        }
    }
    MouseArea{
        anchors.fill: parent
        onClicked: {
            expand=!expand
        }
    }


}
