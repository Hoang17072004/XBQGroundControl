import QtQuick
import QtQuick.Controls
import QtQuick.Layouts
import QGroundControl.Controls
Rectangle{
    width: layout.preferredWidth
    height: layout.preferredHeight
    color: "red"
    property int imagewidth: 50
    RowLayout{
        id:layout
        spacing: 20
        Rectangle{
            Layout.preferredWidth: imagewidth
            Layout.preferredHeight: width
            color: "transparent"
            Rectangle{
                anchors.fill: parent
                radius: width/2
                color: ScreenTools.graycolor
                opacity: 0.6
            }

            QGCColoredImage{
                source: "/res/icons/map1.png"
                anchors.centerIn: parent
                width: 0.6*imagewidth
                height: width
                color: "white"
                fillMode: Image.PreserveAspectFit
            }
        }
        Rectangle{
            Layout.preferredWidth: imagewidth
            Layout.preferredHeight: width
            color: "transparent"
            Rectangle{
                anchors.fill: parent
                color: ScreenTools.graycolor
                radius: width/2
            }

            ColumnLayout{
                spacing: 0

                anchors.centerIn: parent
                QGCColoredImage{
                    Layout.leftMargin: 6
                    color: "white"
                    source: "/res/icons/3d.png"
                    Layout.preferredWidth: 10
                    Layout.preferredHeight: 10
                    fillMode: Image.PreserveAspectFit
                }
                QGCColoredImage{
                    color: "white"
                    source: "/res/icons/map2.png"
                    Layout.preferredWidth: 30
                    Layout.preferredHeight: width
                    fillMode: Image.PreserveAspectFit
                }
            }
        }
        Rectangle{
            Layout.preferredWidth: imagewidth
            Layout.preferredHeight: imagewidth
            color: "transparent"
            Rectangle{
               anchors.fill: parent
                color: ScreenTools.graycolor
                radius: width/2
                opacity: 0.6
            }
            QGCColoredImage{
                anchors.fill: parent
                fillMode: Image.PreserveAspectFit
                source: "/res/icons/rada2.svg"
                color: "white"


            }
        }




    }

}
