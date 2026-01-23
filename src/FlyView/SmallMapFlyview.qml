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
    width: Math.min(0.3 * parent.width, 300)
    height: Math.min(0.5 * parent.height, 400)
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
                anchors.left: parent.left
                anchors.top: parent.top
                height: 40
                Rectangle{
                    anchors.fill: parent
                    color: ScreenTools.graycolor
                    opacity: 0.6

                }
                RowLayout{
                    Button{
                        // padding: 10
                        contentItem: Row{
                            anchors.centerIn: parent

                            QGCColoredImage{
                                color: "white"
                                width: 30
                                height: 30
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
                                font.pointSize: 12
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
            Item{
                width: parent.width
                anchors.bottom: parent.bottom
                anchors.left: parent.left
                height: 60
                Rectangle{
                    anchors.fill: parent
                    color: ScreenTools.graycolor
                    opacity: 0.6
                }
                ColumnLayout{

                    anchors.fill: parent
                    anchors.margins: 6
                    width: parent.width
                    spacing: 0
                    Text{
                        Layout.alignment: Qt.AlignHCenter
                        color: "white"
                        font.pointSize: 14
                        text: qsTr("DESTINATION")
                    }
                    Button{
                        Layout.alignment: Qt.AlignHCenter
                        contentItem: Text{
                            text: _lastmissionitem?Math.round( _lastmissionitem.coordinate.longitude)+","+Math.round(_lastmissionitem.coordinate.latitude):"----"// +_activeVehicle.coordinate.latitude
                            color: "white"
                        }
                        background: Rectangle{
                            radius: 6
                            color: ScreenTools.graycolor
                            opacity: 0.6
                        }
                    }
                }

            }
        }
    }
}
