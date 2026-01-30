import QtQuick
import QtQuick.Controls
import QtQuick.Layouts
import QGroundControl.Controls
import QGroundControl
Rectangle{
    width: layout.preferredWidth
    height: layout.preferredHeight
    color: "red"
    property int imagewidth: 40
    property var    _settingsManager:               QGroundControl.settingsManager
    property Fact   _mapTypeFact:       _settingsManager.flightMapSettings.mapType
    property Fact   _mapProviderFact:   _settingsManager.flightMapSettings.mapProvider
    property var    _mapEngineManager:              QGroundControl.mapEngineManager
    // property Fact   _mapTypeFact:       _settingsManager.flightMapSettings.mapType
    signal opendarkmap()



    RowLayout{
        id:layout
        spacing: 20
        Rectangle{
            Layout.preferredWidth: imagewidth
            Layout.preferredHeight: width
            color: "transparent"
            id: googlemapbutton
            property bool isactive: false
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
                color:googlemapbutton.isactive|| mapgooglemouse.containsMouse?"#2ffbfb":"white"
                fillMode: Image.PreserveAspectFit
            }
            MouseArea{
                anchors.fill: parent
                id: mapgooglemouse
                hoverEnabled: true
                onClicked: {
                    console.log("change map clicked")
                    googlemapbutton.isactive=!googlemapbutton.isactive
                    if (googlemapbutton.isactive) {
                        // _mapProviderFact.rawValue = comboBox.textAt(index)
                        // _mapTypeFact.rawValue = _mapEngineManager.mapTypeList(comboBox.textAt(index))[0]

                        mainWindow.streetmapActive=true
                        // _mapProviderFact.rawValue = "Google"//comboBox.textAt(index)
                        // _mapTypeFact.rawValue = _mapEngineManager.mapTypeList("Street Map")[0]
                    } else {
                        mainWindow.streetmapActive=false
                        // _mapProviderFact.rawValue = "Google"//comboBox.textAt(index)
                        // _mapTypeFact.rawValue = _mapEngineManager.mapTypeList("Satellite")[0]
                    }
                }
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
                opacity: 0.6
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
            id:smallmapbutton
            property bool expand:false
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
                color: smallmapmouse.containsMouse||smallmapbutton.expand?"#2ffbfb": "white"


            }
            MouseArea{
                id:smallmapmouse
                anchors.fill: parent
                hoverEnabled: true
                onClicked: {
                    smallmapbutton.expand=!smallmapbutton.expand
                    opendarkmap()
                }

            }
        }




    }

}
