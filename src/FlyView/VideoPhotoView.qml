import QtQuick
import QtQuick.Controls
import QtQuick.Layouts
import QGroundControl
import QGroundControl.Controls
Rectangle{
    anchors.fill: parent
    color: ScreenTools.graycolor
    radius: 10
    clip: true
    ColumnLayout{
        anchors.margins: 10
        spacing: 10
        anchors.fill: parent
        PhotoVideoPageHeader{
            Layout.fillWidth: true
            Layout.preferredHeight: 50
        }
        Rectangle{
            clip: true
            Layout.fillWidth: true
            Layout.fillHeight: true
            color: ScreenTools.blurgraycolor
            radius: 10
            GridView{
                id:gridview
                anchors.fill: parent
                cellWidth: Math.max(0.25*parent.width,100)
                cellHeight: cellWidth*9/16.0
                model: ListModel{
                    ListElement{
                        source:"/res/icons/smoking.png"

                    }
                    ListElement{
                        source:"/res/icons/imagetree.jpg"

                    }
                    ListElement{
                        source:"/res/icons/redyellow.png"

                    }
                    ListElement{
                        source:"/res/icons/imagececius.png"

                    }
                    ListElement{
                        source:"/res/icons/smoking.png"

                    }
                    ListElement{
                        source:"/res/icons/imagetree.jpg"

                    }
                    ListElement{
                        source:"/res/icons/redyellow.png"

                    }
                    ListElement{
                        source:"/res/icons/imagececius.png"

                    }
                }
                delegate: Rectangle{
                    width: gridview.cellWidth
                    height: gridview.cellHeight
                    radius: 10
                    color: ScreenTools.blurgraycolor
                    clip: true
                    Image{
                        anchors.fill: parent
                        anchors.margins: 5
                        fillMode: Image.PreserveAspectFit
                        source: model.source
                    }
                }
            }

        }


    }
    // Rectangle {
    //     width: 600
    //     height: 400
    //     color: "black"
    //     anchors.centerIn: parent

    //     PointCloudView {
    //         id: pc
    //         anchors.fill: parent
    //         Component.onCompleted: pc.generateTestPointCloud()
    //     }
    // }
}
