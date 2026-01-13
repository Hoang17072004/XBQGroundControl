import QtQuick
import QtQuick.Controls
import QtQuick.Layouts
import QGroundControl
import QGroundControl.Controls
Rectangle {
    color: "black"
    ColumnLayout{
        anchors.fill: parent
        anchors.margins: 6
        spacing: 10
        LandingHeader{
            Layout.fillWidth: true
            Layout.preferredHeight: 50

        }

        RowLayout{
            Layout.fillWidth: true
            Layout.fillHeight: true
            FlightDisplayViewVideo{
                Layout.fillWidth: true
                Layout.fillHeight: true
                noVideoImage: "/res/icons/imagetree.jpg"
                videoobjectname: "videoContent"
            }
            FlightDisplayViewVideo{
                Layout.fillWidth: true
                Layout.fillHeight: true
                noVideoImage: "/res/icons/imagececius.png"
                videoobjectname: "secondvideoContent"
            }
        }
        LandingFooter{
            Layout.fillWidth: true
            // Layout.preferredHeight: 100

        }
    }



}
