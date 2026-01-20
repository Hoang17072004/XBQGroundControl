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

    property var planMasterController: null

    // Loader {
    //     id: mapLoader
    //     anchors.fill: parent
    //     // Kiểm tra kỹ điều kiện load
    //     sourceComponent: (root.planMasterController !== null) ? mapcomponent : null

    //     onStatusChanged: {
    //         if (mapLoader.status === Loader.Error) {
    //             console.log("Lỗi load component bản đồ!");
    //         }
    //     }
    // }

    // Component {
    //     id: mapcomponent
        CustomDarkMapView {
            // Không cần anchors.fill ở đây nếu Loader đã quản lý,
            // nhưng để cho chắc chắn bạn có thể giữ lại
            anchors.fill: parent
            planMasterController: root.planMasterController
        }
    // }
}
