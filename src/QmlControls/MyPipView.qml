import QtQuick
import QtQuick.Window
import QGroundControl
import QGroundControl.Controls
import QGroundControl.FlyView

Item {
    id: _root

    property var    item1:                  null
    property var    item2:                  pipSource1
    property var item3: pipSource2
    property string item1IsFullSettingsKey
    property bool   show:                   true
    readonly property string _pipExpandedSettingsKey: "IsPIPVisible"

    property var    _fullItem:              null
    property real   _maxSize:               0.75
    property real   _minSize:               0.10
    visible: true
    property var mainwindow
    property var arr: [item1,item2,item3]
    height: pipContent1.height
    property alias video1: firstvideo
    property alias secondvideoheight: pipContain2.height
    property alias video2: secondvideo
    // property alias videoLoader1: _videoLoader1
    // property alias videoLoader2: _videoLoader2
    // Text{
    //     text: mainWindow.isflyview?"CO ":"khong"
    //     anchors.centerIn: parent
    // }

    // Rectangle{
    //     anchors.fill: parent
    //     color: "orange"
    // }

    // ============================================
    // VIDEO LIFECYCLE MANAGEMENT FOR MYPIPVIEW
    // ============================================
    Component.onCompleted: {
        console.log("MyPipView.qml: Component completed - starting dual videos")
        videoRestartDelay.restart()
    }

    Component.onDestruction: {
        console.log("MyPipView.qml: Component destroying - stopping videos")
        QGroundControl.videoManager.stopVideo()
    }

    onVisibleChanged: {
        if (visible) {
            console.log("MyPipView.qml: Became visible - restarting dual videos")
            QGroundControl.videoManager.stopVideo()
            videoRestartDelay.restart()
        } else {
            console.log("MyPipView.qml: Became hidden - stopping videos")
            QGroundControl.videoManager.stopVideo()
        }
    }

    Timer {
        id: videoRestartDelay
        interval: 3000  // 3s for dual receivers cleanup
        running: false
        repeat: false
        onTriggered: {
            console.log("MyPipView.qml: Video restart timer triggered - starting dual videos")
            QGroundControl.videoManager.startVideo()
        }
    }
    // ============================================

    // ==========================================
    // BỘ PIP 1 (Góc Dưới Bên Trái)
    // ==========================================
    // on_FullItemChanged: {
    //     _fullItem.pipView=pipContent1
    // }
    function swappip(index){
        for (let i=0;i<arr.length;i++) {

            let item=arr[i]
            if (item.pipState.state==item.pipState.fullState) {
                console.log("change from full")
                console.log("index: ",index)
                item.pipindex=index
                item.pipState.pipView=(index==0)?pipContent1: pipContent2
                item.pipState.state=item.pipState.pipState
                if (index==0) pipContent1._pipOrWindowItem=item;
                else pipContent2._pipOrWindowItem=item;
                // item.z= QGroundControl.zOrderWidgets+1000


            } else if (item.pipindex==index){
                console.log("Change from pip")
                item.pipState.state=item.pipState.fullState
                // item.pipView=(index==0)?pipContent1: pipContent2
                // item.z=0
            }

        }
    }

    Item {
        // z: QGroundControl.zOrderWidgets+1
        id: pipSource1
        property alias pipState: _pipState1
         property var mainwindow: _root.mainwindow
        property int pipindex: 0
        PipState {
            id:      _pipState1
            isDark:  true

            // pipView: pipContent1
            // state:   _pipState1.pipState

        }
        // Loader{
        //     id:_videoLoader1
        //     anchors.fill:  parent
        //     sourceComponent: mainWindow.video1
        // }
        // Connections{
        //     target: mainWindow
        //     function onIsflyviewChanged() {
        //         if (mainWindow.isflyview) {
        //             videoLoader1.sourceComponent = null
        //                 Qt.callLater(function() {
        //                     videoLoader1.sourceComponent = mainWindow.video1
        //                 })
        //         }
        //     }
        // }

        FlightDisplayViewVideo {
            id:              firstvideo
            anchors.fill:    parent
            noVideoImage:    "qrc:/res/icons/imagetree.jpg"
            videoobjectname: "videoContent"
            idx: 0
        }
    }
    // Rectangle{
    //     anchors.top: parent.top
    //     anchors.left: parent.left
    //     width: 300
    //     height: 30
    //     color: "red"
    // }
    function swap(a,b) {
        let c=a
        a=b
        b= c
    }

    Item {
        // z: QGroundControl.zOrderWidgets+1
        id: pipContent1
        property real _pipSize:     parent.width * 0.2
        property bool _isExpanded:  true
        property var  _pipOrWindowItem: item2
        property var _pipContentItem: pipContain1
        property alias  _windowContentItem: window1.contentItem


        // Vị trí góc trái
        Item{
            // z: QGroundControl.zOrderWidgets+1
            anchors.fill: parent
            id: pipContain1
        }

        anchors.left:   parent.left
        anchors.bottom: parent.bottom
        anchors.margins: 10

        width:  pipContent1._isExpanded ? Math.min(Math.max(_pipSize, _root.width * _root._minSize), _root.width * _root._maxSize) : showPip1.width
        height: pipContent1._isExpanded ? width * 9/16 : showPip1.height
        visible: true
        clip:    true
        // Rectangle{
        //     anchors.fill: parent
        //     color: "blue"
        // }


        MouseArea {
            id:           pipMouseArea1
            anchors.fill: parent
            enabled:      pipContent1._isExpanded
            hoverEnabled: true
            onClicked:    swappip(0)
            // z: QGroundControl.zOrderWidgets+1
        }

        function _setPipIsExpanded(isExpanded) { pipContent1._isExpanded = isExpanded }
        // function _swapPip() {
        //     console.log("Swap PiP 1 clicked")
        //     // swap(item2,item1)
        //     for (let i=0;i<arr.length;i++) {
        //         let item=arr[i]
        //         if (item.state.)
        //     }

        // }
        Component.onCompleted: {
            _pipState1.pipView=pipContent1
            _pipState1.state = _pipState1.pipState
        }

        // Resize cho PiP 1
        MouseArea {
            // z: QGroundControl.zOrderWidgets+1
            id:              pipResize1
            anchors.fill:    pipResizeIcon1
            cursorShape:     Qt.PointingHandCursor
            enabled:         pipContent1._isExpanded
            property real initialX: 0
            property real initialWidth: 0
            onPressed: (mouse) => {
                pipResize1.anchors.fill = undefined
                pipResize1.initialX = mouse.x
                pipResize1.initialWidth = pipContent1._pipSize
            }
            onReleased: pipResize1.anchors.fill = pipResizeIcon1
            onPositionChanged: (mouse) => {
                if (pipResize1.pressed) {
                    var newWidth = initialWidth + (mouse.x - initialX)
                    if (newWidth < _root.width * _root._maxSize && newWidth > _root.width * _root._minSize) {
                        pipContent1._pipSize = newWidth
                    }
                }
            }
        }
        function showWindow() {
                    window1.width = _root.width * 0.8
                    window1.height = window1.width * 9/16
                    window1.show()
                }


        Image {
            // z: QGroundControl.zOrderWidgets+1
            id:      pipResizeIcon1
            source:  "qrc:/qmlimages/pipResize.svg"
            anchors.right: parent.right
            anchors.top:   parent.top
            visible: pipContent1._isExpanded && (ScreenTools.isMobile || pipMouseArea1.containsMouse)
            height:  ScreenTools.defaultFontPixelHeight * 2.5
            width:   height
        }

        Window {
            id: window1
            visible: false
            onClosing: {
                var item = contentItem.children[0]
                if (item && item.pipState) {
                    item.pipState.windowAboutToClose()
                    item.pipState.state = item.pipState.pipState
                }
            }
        }

        Image {
            // z: QGroundControl.zOrderWidgets+1
            id:      popupPIP1
            source:  "qrc:/qmlimages/PiP.svg"
            anchors.left: parent.left
            anchors.top:  parent.top
            visible: pipContent1._isExpanded && !ScreenTools.isMobile && pipMouseArea1.containsMouse
            height:  ScreenTools.defaultFontPixelHeight * 2.5
            width:   height
            MouseArea {
                anchors.fill: parent
                onClicked: if (pipContent1._pipOrWindowItem) pipContent1._pipOrWindowItem.pipState.state = pipContent1._pipOrWindowItem.pipState.windowState
            }
        }

        Image {
            // z: QGroundControl.zOrderWidgets+1
            id:      hidePIP1
            source:  "qrc:/qmlimages/pipHide.svg"
            anchors.left:   parent.left
            anchors.bottom: parent.bottom
            visible:        pipContent1._isExpanded && (ScreenTools.isMobile || pipMouseArea1.containsMouse)
            height:         ScreenTools.defaultFontPixelHeight * 2.5
            width:          height
            MouseArea { anchors.fill: parent; onClicked: pipContent1._isExpanded=false//_setPipIsExpanded(false)
            }
        }

        Rectangle {
            // z: QGroundControl.zOrderWidgets+1
            id:      showPip1
            anchors.left: parent.left
            anchors.bottom: parent.bottom
            height:  ScreenTools.defaultFontPixelHeight * 2
            width:   height
            radius:  height / 3
            visible: !pipContent1._isExpanded
            color:   (_root._fullItem && _root._fullItem.pipState.isDark) ? Qt.rgba(0,0,0,0.75) : Qt.rgba(0,0,0,0.5)
            Image {
                anchors.centerIn: parent
                source: "qrc:/res/buttonRight.svg"
                width: parent.width * 0.75; height: width
            }
            MouseArea { anchors.fill: parent; onClicked: pipContent1._isExpanded=true//_setPipIsExpanded(true)
            }
        }
    }

    // ==========================================
    // BỘ PIP 2 (Góc Dưới Bên Phải)
    // ==========================================
    Item {
        id: pipSource2
        property alias pipState: _pipState2
        property var mainwindow: _root.mainwindow
        property int pipindex:1
        PipState {
            id:      _pipState2
            isDark:  true
            // pipView: pipContent2
            // state:   _pipState2.pipState

            // _viewControl: pipSource2
        }
        // Loader{
        //     id:_videoLoader2
        //     anchors.fill: parent
        //     sourceComponent: mainWindow.video2
        // }
        // Connections{
        //     target: mainWindow
        //     function onIsflyviewChanged() {
        //         if (mainWindow.isflyview) {
        //             videoLoader2.sourceComponent = null
        //                 Qt.callLater(function() {
        //                     videoLoader2.sourceComponent = mainWindow.video2
        //                 })
        //         }
        //     }
        // }


        FlightDisplayViewVideo {
            id:              secondvideo
            anchors.fill:    parent
            noVideoImage:    "qrc:/res/icons/imagececius.png"
            videoobjectname: "secondvideoContent"
            idx: 2
        }
    }

    Item {
        id: pipContent2
        // z: QGroundControl.zOrderWidgets+1
        property real _pipSize:     parent.width * 0.2
        property bool _isExpanded:  true
        property var  _pipOrWindowItem: item3
        property var _pipContentItem: pipContain2
        property alias  _windowContentItem: window2.contentItem

        Item{
            anchors.fill: parent
            id: pipContain2
            // z: QGroundControl.zOrderWidgets+1
        }
        // Vị trí góc phải
        anchors.right:  parent.right
        anchors.bottom: parent.bottom
        anchors.margins: 10

        width:  pipContent2._isExpanded ? Math.min(Math.max(_pipSize, _root.width * _root._minSize), _root.width * _root._maxSize) : showPip2.width
        height: pipContent2._isExpanded ? width * 9/16 : showPip2.height
        visible: true
        clip:    true
        Component.onCompleted: {
            _pipState2.pipView=pipContent2
            _pipState2.state = _pipState2.pipState
        }

        MouseArea {
            id:           pipMouseArea2
            anchors.fill: parent
            enabled:      pipContent2._isExpanded
            hoverEnabled: true
            onClicked:    {
                console.log("Change roi ma")
                // secondvideo.videoobjectname="secondvideoContent"

                swappip(1)
            }
        }

        function _setPipIsExpanded(isExpanded) { pipContent2._isExpanded = isExpanded }
        function _swapPip() {
            console.log("Swap PiP 2 clicked")
            swap(item3,item1)
        }

        MouseArea {
            id:                 pipResize2
            anchors.fill:       pipResizeIcon2
            cursorShape:        Qt.PointingHandCursor
            enabled:            pipContent2._isExpanded

            // Lưu tọa độ X tuyệt đối trên màn hình
            property real lastGlobalX: 0

            onPressed: (mouse) => {
                // mapToItem(null, x, y) sẽ trả về tọa độ so với cửa sổ chính (root window)
                var globalPos = mapToItem(null, mouse.x, mouse.y)
                lastGlobalX = globalPos.x
            }

            onPositionChanged: (mouse) => {
                if (pressed) {
                    var globalPos = mapToItem(null, mouse.x, mouse.y)
                    var currentGlobalX = globalPos.x

                    // Tính khoảng cách chuột đã di chuyển trên màn hình
                    var deltaX = currentGlobalX - lastGlobalX

                    // Vì neo lề phải:
                    // - Di chuyển sang trái (deltaX âm) -> Tăng width
                    // - Di chuyển sang phải (deltaX dương) -> Giảm width
                    var newWidth = pipContent2._pipSize - deltaX

                    // Kiểm tra giới hạn
                    var minW = _root.width * _root._minSize
                    var maxW = _root.width * _root._maxSize

                    if (newWidth >= minW && newWidth <= maxW) {
                        pipContent2._pipSize = newWidth
                        // Quan trọng: Cập nhật lại điểm tựa để lần di chuyển tiếp theo tính từ vị trí mới
                        lastGlobalX = currentGlobalX
                    }
                }
            }
        }

        Image {
            id:      pipResizeIcon2
            source:  "qrc:/qmlimages/pipResize.svg"
            anchors.left: parent.left
            rotation: -90
            anchors.top:   parent.top
            visible: pipContent2._isExpanded && (ScreenTools.isMobile || pipMouseArea2.containsMouse)
            height:  ScreenTools.defaultFontPixelHeight * 2.5
            width:   height
        }
        function showWindow() {
                    window2.width = _root.width * 0.8
                    window2.height = window2.width * 9/16
                    window2.show()
                }


        Window {
            id: window2
            visible: false
            onClosing: {
                var item = contentItem.children[0]
                if (item && item.pipState) {
                    item.pipState.windowAboutToClose()
                    item.pipState.state = item.pipState.pipState
                }
            }
        }

        Image {
            id:      popupPIP2
            source:  "qrc:/qmlimages/PiP.svg"
            anchors.right: parent.right
            anchors.top:  parent.top
            visible: pipContent2._isExpanded && !ScreenTools.isMobile && pipMouseArea2.containsMouse
            height:  ScreenTools.defaultFontPixelHeight * 2.5
            width:   height
            rotation: 90
            MouseArea {
                anchors.fill: parent
                onClicked: if (pipContent2._pipOrWindowItem) pipContent2._pipOrWindowItem.pipState.state = pipContent2._pipOrWindowItem.pipState.windowState
            }
        }

        Item {
            id: hidePIPWrapper

            anchors.right: parent.right
            anchors.bottom: parent.bottom

            width: ScreenTools.defaultFontPixelHeight * 2.5
            height: width

            visible: ScreenTools.isMobile || pipMouseArea2.containsMouse

            Image {
                id: hidePIP2
                anchors.fill: parent

                source: "qrc:/qmlimages/pipHide.svg"

                rotation: pipContent2._isExpanded ? -90 : 0
                transformOrigin: Item.Center

                MouseArea {
                    anchors.fill: parent
                    onClicked: pipContent2._isExpanded = false
                }
            }
        }


        Rectangle {
            id:      showPip2
            anchors.right: parent.right
            anchors.bottom: parent.bottom
            height:  ScreenTools.defaultFontPixelHeight * 2
            width:   height
            radius:  height / 3
            visible: !pipContent2._isExpanded
            color:   (_root._fullItem && _root._fullItem.pipState.isDark) ? Qt.rgba(0,0,0,0.75) : Qt.rgba(0,0,0,0.5)
            Image {
                anchors.centerIn: parent
                source: "qrc:/res/buttonRight.svg"
                rotation: 90
                width: parent.width * 0.75; height: width
            }
            MouseArea { anchors.fill: parent; onClicked: pipContent2._isExpanded=true// _setPipIsExpanded(true)
            }
        }
    }
}
