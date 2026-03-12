import QtQuick
import QtQuick.Controls
import QtQuick.Dialogs
import QtQuick.Layouts
import QtQuick.Dialogs
import QGroundControl
import QGroundControl.FactControls
import QGroundControl.Controls

SettingsPage {
    property var    _settingsManager:           QGroundControl.settingsManager
    property var    _appSettings:               _settingsManager.appSettings
    property var    _brandImageSettings:        _settingsManager.brandImageSettings
    property Fact   _appFontPointSize:          _appSettings.appFontPointSize
    property Fact   _userBrandImageIndoor:      _brandImageSettings.userBrandImageIndoor
    property Fact   _userBrandImageOutdoor:     _brandImageSettings.userBrandImageOutdoor
    property Fact   _appSavePath:               _appSettings.savePath
    property real   _urlFieldWidth:             ScreenTools.defaultFontPixelWidth * 40
    property int curactive:0

    SettingsGroupLayout {
        Layout.fillWidth:   true
        heading:            qsTr("Server")
        headingDescription: qsTr("Urls to your server to control authentication")
        enabled:            true//!_videoAutoStreamConfig

        LabelledFactTextField {
            Layout.fillWidth:           true
            textFieldPreferredWidth:    _urlFieldWidth
            label:                      qsTr("Login url")
            fact:                       _appSettings.loginUrl
            visible:                    true//_isRTSP && _videoSettings.rtspUrl.visible

        }
        LabelledFactTextField {
            Layout.fillWidth:           true
            textFieldPreferredWidth:    _urlFieldWidth
            label:                      qsTr("Authenticate url")
            fact:                       _appSettings.authenticateUrl
            visible:                    true//_isRTSP && _videoSettings.rtspUrl.visible

        }

    }
    SettingsGroupLayout {
        Layout.fillWidth:   true
        heading:            qsTr("First Model")
        headingDescription: qsTr("Path to model Yolov9 onnx on your local machine")
        enabled:            true//!_videoAutoStreamConfig

        RowLayout{
            Layout.fillWidth: true
            width: parent.width
            height: 40
            LabelledFactTextField{
                Layout.fillWidth: true
                textFieldPreferredWidth: ScreenTools.defaultFontPixelWidth * 40
                Layout.fillHeight: true
                label: qsTr("")
                fact: _appSettings.modelPath

            }
            Button{
                Layout.fillHeight: true
                Layout.preferredWidth: 80
                contentItem: Text{
                    text: qsTr("Choose")
                    color: "white"
                    anchors.centerIn: parent
                    horizontalAlignment: Text.AlignHCenter
                    verticalAlignment: Text.AlignVCenter
                }
                background: Rectangle{
                    color: "black"
                    radius: 8

                }
                onClicked: {
                    curactive=0;
                    fileDialog.open()
                }
            }



        }



    }
    FileDialog{
        id:fileDialog
        title: qsTr("Choose AI model yolov9(8) onnx")
        nameFilters: ["Model files (*.onnx)", "All files (*)"]
        onAccepted: {
            console.log("CHon file:", selectedFile)
            var path = selectedFile.toString().replace("file:///", "")
            console.log("Chosen file:", path)
            if (curactive==0)_appSettings.modelPath.value=path; else _appSettings.secondmodelPath.value=path;

        }
    }
    SettingsGroupLayout {
        Layout.fillWidth:   true
        heading:            qsTr("Second Model")
        headingDescription: qsTr("Path to model Yolov9 onnx on your local machine")
        enabled:            true//!_videoAutoStreamConfig

        RowLayout{
            Layout.fillWidth: true
            width: parent.width
            height: 40
            LabelledFactTextField{
                Layout.fillWidth: true
                textFieldPreferredWidth: ScreenTools.defaultFontPixelWidth * 40
                Layout.fillHeight: true
                label: qsTr("")
                fact: _appSettings.secondmodelPath

            }
            Button{
                Layout.fillHeight: true
                Layout.preferredWidth: 80
                contentItem: Text{
                    text: qsTr("Choose")
                    color: "white"
                    anchors.centerIn: parent
                    horizontalAlignment: Text.AlignHCenter
                    verticalAlignment: Text.AlignVCenter
                }
                background: Rectangle{
                    color: "black"
                    radius: 8

                }
                onClicked: {

                    curactive=1; fileDialog.open()
                }
            }



        }
    }


}
