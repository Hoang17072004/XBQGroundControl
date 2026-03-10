import QtQuick
import QtQuick.Controls
import QtQuick.Layouts
import QGroundControl.Controls
import QGroundControl
import QGroundControl.Custom
Rectangle{
    anchors.fill: parent
    color: "black"
    // property var authenticate: MyAuthenticate

    Image {
        anchors.fill: parent
        source: "/res/icons/airplane1.png"
        fillMode: Image.PreserveAspectFit
    }
    Image{
        height: 40
        width: 40
        fillMode: Image.PreserveAspectFit
        source: "/res/icons/mycompany.jpg"
        // color: "white"
        anchors.left: parent.left
        anchors.top: parent.top
        anchors.leftMargin: 20
        anchors.topMargin: 20
    }
    Image{
        height: 40
        width: 100
        fillMode: Image.PreserveAspectFit
        source: "/res/icons/fennixicon.png"
        anchors.right: parent.right
        anchors.top: parent.top
        anchors.topMargin: 20
        anchors.rightMargin: 20
        visible: false

    }
    RowLayout{
        spacing: 20
        anchors.left: parent.left
        anchors.bottom: parent.bottom
        anchors.leftMargin: 20
        anchors.bottomMargin: 20
        RowLayout{
            spacing: 4
            QGCColoredImage{
                source :"/res/icons/avata2.png"
                height: 30
                width: 30
                fillMode: Image.PreserveAspectFit
                color: "white"
            }
            Text{
                font.pointSize: 12
                color: "white"
                text: qsTr("Profile")
            }
        }
        RowLayout{
            spacing: 4
            QGCColoredImage{
                source :"/res/icons/guied.png"
                height: 30
                width: 30
                fillMode: Image.PreserveAspectFit
                color: "white"
            }
            Text{
                font.pointSize: 12
                color: "white"
                text: qsTr("Profile")
            }
        }
        RowLayout{
            spacing: 4
            QGCColoredImage{
                source :"/res/icons/album.png"
                height: 30
                width: 30
                fillMode: Image.PreserveAspectFit
                color: "white"
            }
            Text{
                font.pointSize: 12
                color: "white"
                text: qsTr("Album")
            }
        }
        RowLayout{
            spacing: 4
            QGCColoredImage{
                source :"/res/icons/guied.png"
                height: 30
                width: 30
                fillMode: Image.PreserveAspectFit
                color: "white"
            }
            Text{
                font.pointSize: 12
                color: "white"
                text: qsTr("Guied")
            }
        }
    }
    Button{
        anchors.bottom: parent.bottom
        anchors.right: parent.right
        anchors.bottomMargin: 20
        anchors.rightMargin: 40
        implicitWidth: 80
        implicitHeight: 40
        contentItem: Text{
            // anchors.centerIn: parent
            color:"white"
            font.pointSize: 12
            text: qsTr("Go Fly")
            horizontalAlignment: Text.AlignHCenter
            verticalAlignment: Text.AlignVCenter
            // anchors.centerIn: parent
        }
        background: Rectangle{
            color: ScreenTools.blurgraycolor
            radius:10
            anchors.fill: parent
            // width: 80
            // height: 40
        }
        onClicked:{
            mainWindow.showFlyView()
        }

    }

    BoxLogin{
        visible: false
    }





}
