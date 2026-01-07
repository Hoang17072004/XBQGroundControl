import QtQuick
import QtQuick.Controls
import QtQuick.Layouts
import QGroundControl
import QGroundControl.Controls
Rectangle{
    color: ScreenTools.graycolor
    // width: mainlayout.preferredWidth
    // height: mainlayout.height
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
            Layout.fillHeight: true
            Layout.preferredWidth: height
            fillMode: Image.PreserveAspectFit
            // Layout.preferredWidth: 20
            color: "white"
        }
        Item{
            Layout.fillWidth: true
        }

        Rectangle{
            Layout.alignment: Qt.AlignHCenter
            Layout.fillHeight: true
            color: ScreenTools.blurgraycolor
            Layout.preferredWidth: secondlayout.implicitWidth+20
            radius: 8
            RowLayout{
                id:secondlayout
                spacing: 10
                anchors.fill: parent
                anchors.leftMargin: 10
                anchors.rightMargin: 10
                anchors.topMargin: 4
                anchors.bottomMargin: 4
                QGCColoredImage{
                    Layout.fillHeight: true
                    Layout.preferredWidth: height
                    fillMode: Image.PreserveAspectFit
                    color: ScreenTools.greencolor
                    source: "/res/icons/icon-park-outline_drone.png"

                    // Layout.fillHeight: true
                }
                Text{
                    text: qsTr("Ready to Fly")
                    color: ScreenTools.greencolor
                    font.pointSize: 12

                }
            }
        }
        Item {
            Layout.fillWidth: true
        }
        RowLayout{
            Layout.fillHeight: true
            Layout.alignment: Qt.AlignRight
            LandingHeaderButton{
                Layout.fillHeight: true
                Layout.preferredWidth: height
                icon.source: "/res/icons/video.png"
            }
            LandingHeaderButton{
                Layout.fillHeight: true
                Layout.preferredWidth: height
                icon.source: "/res/icons/notify.png"
            }
            LandingHeaderButton{
                Layout.fillHeight: true
                Layout.preferredWidth: height
                icon.source: "/res/icons/avata2.png"
            }

        }

    }
}
