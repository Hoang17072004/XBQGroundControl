import QtQuick
import QtQuick.Controls
import QtLocation
import QtPositioning
import QtQuick.Dialogs
import QtQuick.Layouts

import QGroundControl
import QGroundControl.Controls
import QGroundControl.FlyView
import QGroundControl.FlightMap
Rectangle {
    id: root
    radius: 10
    clip: true
    // height: 0.5 * parent.height
    // width: Math.min(0.3 * parent.width, 300)
    width: Math.max(height*12/16,toplayout.implicitWidth+20)
    color: "black" // Đặt màu nền tối để phân biệt nếu bản đồ chưa load
    property  var _activeVehicle: QGroundControl.multiVehicleManager.activeVehicle
    //from PlanToolBarIndicators
    // property var    planMasterController

    property var    _planMasterController:      planMasterController
   // property var    _currentMissionItem:        _planMasterController.missionController.currentPlanViewItem ///< Mission item to display status for =>backup for me
    //myown
    property int _lastindex: {
        var count = _planMasterController.missionController.visualItems.count;
        if (_currentMissionIndex !== -1 && count > 0) {
            return count - 1;
        }
        return -1;
    }
    property var _lastmissionitem: _lastindex>=0?_planMasterController.missionController.visualItems.get(_lastindex):null
    property int _currentMissionIndex : _activeVehicle?_activeVehicle.missionCurrentItem:-1
    property var    _currentMissionItem:       _currentMissionIndex!=-1?  _planMasterController.missionController.visualItems.get(_currentMissionIndex):null

    property var planMasterController: null
    property real _missionTotalDistance:_planMasterController? _planMasterController.missionController.missionTotalDistance :0
     property real remainingDistance: _missionTotalDistance>0&&_currentMissionItem? Math.min(Math.max(0,_missionTotalDistance -_currentMissionItem.distanceFromStart +_activeVehicle.coordinate.distanceTo(_currentMissionItem.coordinate)),_missionTotalDistance):0
    onPlanMasterControllerChanged: {
        console.log("Plan master change")
    }
    on_CurrentMissionIndexChanged: {
        _lastindex=_planMasterController.missionController.visualItems.count-1
    }

    Rectangle{
        anchors.fill: parent
        color: "transparent"
        radius: 10
        clip: true
        Loader {
            id: mapLoader
            anchors.fill: parent
            clip: true
            // Kiểm tra kỹ điều kiện load
            sourceComponent: (root.planMasterController !== null) ? mapcomponent : null

            onStatusChanged: {
                if (mapLoader.status === Loader.Error) {
                    console.log("Lỗi load component bản đồ!");
                }
            }
        }


    }
    Item{
        width: parent.width
        anchors.left: parent.left
        anchors.top: parent.top
        height: 34
        Rectangle{
            anchors.fill: parent
            color: ScreenTools.graycolor
            opacity: 0.6

        }
        RowLayout{
            id:toplayout
            Button{


                // padding: 10
                contentItem: Row{
                    anchors.centerIn: parent

                    QGCColoredImage{
                        color: "white"
                        width: 20
                        height: 20
                        anchors.verticalCenter: parent.verticalCenter
                        fillMode: Image.PreserveAspectFit
                        source: "/res/icons/flower.png"

                    }
                    // Text{

                    //     text: _activeVehicle?_activeVehicle.distanceToHome.enumStringValue+" "+_activeVehicle.distanceToHome.units:"--"
                    //     color: "white"
                    //     font.pointSize: 12
                    //     verticalAlignment: Text.verticalAlignment
                    //     anchors.verticalCenter: parent.verticalCenter

                    // }
                    // Text{

                    //     text: _currentMissionItem?Math.round( _currentMissionItem.coordinate.longitude)+","+Math.round( _currentMissionItem.coordinate.latitude):"----"
                    //     color: "white"
                    //     font.pointSize: 12
                    //     // verticalAlignment: Text.verticalAlignment
                    //     anchors.verticalCenter: parent.verticalCenter

                    // }
                    Text{

                        text: Math.round(remainingDistance)+(_activeVehicle? _activeVehicle.flightDistance.units:"--")
                        anchors.leftMargin: 10
                        color: "white"
                        font.pointSize: 10
                        // verticalAlignment: Text.verticalAlignment
                        anchors.verticalCenter: parent.verticalCenter

                    }
                }
                background: Rectangle{
                    radius: 6
                    color: "#138BE8"
                    opacity: 0.6

                }
            }
            Text{
                Layout.fillWidth: true
                color: "white"
                font.pointSize: 12
                Layout.leftMargin: 10
                text: _lastmissionitem? Math.round(_lastmissionitem.coordinate.longitude)+","+Math.round( _lastmissionitem.coordinate.latitude):"----"
                Layout.alignment: Qt.AlignHCenter

            }
        }

    }

    Component {
        id: mapcomponent
        CustomDarkMapView {
            clip: true
            // Không cần anchors.fill ở đây nếu Loader đã quản lý,
            // nhưng để cho chắc chắn bạn có thể giữ lại
            anchors.fill: parent
            planMasterController: root.planMasterController

            Item{
                width: parent.width
                anchors.bottom: parent.bottom
                anchors.left: parent.left
                height: bottomlayout.implicitHeight+10
                // clip: true
                Rectangle{
                    anchors.fill: parent
                    color: ScreenTools.graycolor
                    opacity: 0.6
                }
                ColumnLayout{
                    // clip: true

                    anchors.fill: parent
                    anchors.margins: 6
                    width: parent.width
                    id:bottomlayout
                    spacing: 0
                    Text{
                        Layout.alignment: Qt.AlignHCenter
                        color: "white"
                        font.pointSize: 10
                        text: qsTr("DESTINATION")
                    }
                    Button{
                        Layout.alignment: Qt.AlignHCenter
                        Layout.preferredHeight: 26
                        Layout.preferredWidth: parent.width-20
                        contentItem: Text{
                            text: _lastmissionitem?Math.round( _lastmissionitem.coordinate.longitude)+","+Math.round(_lastmissionitem.coordinate.latitude):"----"// +_activeVehicle.coordinate.latitude
                            color: "white"
                            anchors.centerIn: parent
                            horizontalAlignment: Text.AlignHCenter
                            verticalAlignment: Text.AlignVCenter
                            font.pointSize: 10

                        }
                        background: Rectangle{
                            radius: 6
                            color: ScreenTools.blurgraycolor
                            opacity: 0.6
                        }
                    }
                }

            }
        }
    }
}
