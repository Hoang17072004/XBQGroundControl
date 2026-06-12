import QtQuick
import QtQuick.Controls

import QGroundControl
import QGroundControl.FlyView
import QGroundControl.FlightMap
import QGroundControl.Controls
//myown
import QGroundControl.Custom
//endmyown

Item {
    id:     root
    clip:   true

    property bool useSmallFont: true

    property double _ar:                QGroundControl.videoManager.gstreamerEnabled
                                            ? QGroundControl.videoManager.videoSize.width / QGroundControl.videoManager.videoSize.height
                                            : QGroundControl.videoManager.aspectRatio
    property bool   _showGrid:          QGroundControl.settingsManager.videoSettings.gridLines.rawValue
    property var    _dynamicCameras:    globals.activeVehicle ? globals.activeVehicle.cameraManager : null
    property bool   _connected:         globals.activeVehicle ? !globals.activeVehicle.communicationLost : false
    property int    _curCameraIndex:    _dynamicCameras ? _dynamicCameras.currentCamera : 0
    property bool   _isCamera:          _dynamicCameras ? _dynamicCameras.cameras.count > 0 : false
    property var    _camera:            _isCamera ? _dynamicCameras.cameras.get(_curCameraIndex) : null
    property bool   _hasZoom:           _camera && _camera.hasZoom
    property int    _fitMode:           QGroundControl.settingsManager.videoSettings.videoFit.rawValue

    property bool   _isMode_FIT_WIDTH:  _fitMode === 0
    property bool   _isMode_FIT_HEIGHT: _fitMode === 1
    property bool   _isMode_FILL:       _fitMode === 2
    property bool   _isMode_NO_CROP:    _fitMode === 3
    //myown
    property string videoobjectname: "videoContent"
    property alias novideosource:noVideo.source
    property alias _videoContent: videoLoader.item
    property string url: "http://127.0.0.1:5000/detect/toggle"
    property var aiserver: QGroundControl.aiserver
    property int idx: 0
    //endmyown

    function getWidth() {
        return videoBackground.getWidth()
    }
    function getHeight() {
        return videoBackground.getHeight()
    }

    property double _thermalHeightFactor: 0.85 //-- TODO
    property alias noVideoImage: noVideo.source

        Image {
            id:             noVideo
            anchors.fill:   parent
            source:         "/res/NoVideoBackground.jpg"
            fillMode:       Image.PreserveAspectCrop
            visible:        !(QGroundControl.videoManager.decoding)

            Rectangle {
                anchors.centerIn:   parent
                width:              noVideoLabel.contentWidth + ScreenTools.defaultFontPixelHeight
                height:             noVideoLabel.contentHeight + ScreenTools.defaultFontPixelHeight
                radius:             ScreenTools.defaultFontPixelWidth / 2
                color:              "black"
                opacity:            0.5
            }

            QGCLabel {
                id:                 noVideoLabel
                text:               QGroundControl.settingsManager.videoSettings.streamEnabled.rawValue ? qsTr("WAITING FOR VIDEO") : qsTr("VIDEO DISABLED")
                font.bold:          true
                color:              "white"
                font.pointSize:     useSmallFont ? ScreenTools.smallFontPointSize : ScreenTools.largeFontPointSize
                anchors.centerIn:   parent
            }
        }
    property var currentBoxes:[]
        // Tạo một danh sách các nhãn (labels) theo đúng thứ tự của model
        // Trong file QML của bạn
        readonly property var classNames: [
            "person", "bicycle", "car", "motorcycle", "airplane", "bus", "train", "truck", "boat", "traffic light",
            "fire hydrant", "stop sign", "parking meter", "bench", "bird", "cat", "dog", "horse", "sheep", "cow",
            "elephant", "bear", "zebra", "giraffe", "backpack", "umbrella", "handbag", "tie", "suitcase", "frisbee",
            "skis", "snowboard", "sports ball", "kite", "baseball bat", "baseball glove", "skateboard", "surfboard", "tennis racket", "bottle",
            "wine glass", "cup", "fork", "knife", "spoon", "bowl", "banana", "apple", "sandwich", "orange",
            "broccoli", "carrot", "hot dog", "pizza", "donut", "cake", "chair", "couch", "potted plant", "bed",
            "dining table", "toilet", "tv", "laptop", "mouse", "remote", "keyboard", "cell phone", "microwave", "oven",
            "toaster", "sink", "refrigerator", "book", "clock", "vase", "scissors", "teddy bear", "hair drier", "toothbrush"
        ]
    //myown
    // Timer{
    //     id: myTimer
    //     interval: 1000
    //     // running: aiserver.isRunning
    //     repeat: true
    //     onTriggered: {
    //         if (_videoContent && aiserver.isRunning) { // Kiểm tra isRunning trước khi chụp
    //                 _videoContent.grabToImage(function(result){
    //                     // Kiểm tra lại một lần nữa bên trong callback
    //                     if (aiserver.isRunning && result && result.image) {
    //                         console.log("Ban image");
    //                         aiserver.pushFrame(result.image);
    //                     }
    //                 })
    //             }
    //     }
    // }
    Component {
        id: boxComponent
        BoxItem { }
    }

    //end mywon
    Rectangle {
        id:             videoBackground
        anchors.fill:   parent
        color:          "black"
        visible:        QGroundControl.videoManager.decoding

        //myown
        function videoRect() {
            var vw = getWidth()
            var vh = getHeight()

            var ox = (width  - vw) / 2
            var oy = (height - vh) / 2

            return {
                x: ox,
                y: oy,
                w: vw,
                h: vh
            }
        }
        QGCColoredImage{
            id: iconAI
            width: 30
            height: 30
            source: "/res/icons/creative.png"
            fillMode: Image.PreserveAspectFit
            color: aiserver&& aiserver.isRunning(idx)?"green":"red"
            anchors.top: parent.top
            anchors.topMargin: 60
            anchors.right: parent.right
            anchors.rightMargin: 4
            z:3
            MouseArea{
                anchors.fill: parent
                onClicked: {
                    console.log("AI choose")
                    aiserver.setIsRunning(idx,!aiserver.isRunning(idx))
                    console.log("Tat chua ",aiserver.isRunning(idx))
                    // if (aiserver.isRunning) {
                    //         myTimer.start();
                    //     } else {
                    //         myTimer.stop();
                    //     }
                    // aiserver.toggleDetect(root.url)
                }
            }
        }
        Connections{
            target: aiserver
            function onDetectionReady(boxes,curidx) {
                if (curidx!==idx||!aiserver.isRunning(curidx)) return;
                console.log("Nhan roi nha",boxes.length, " Idx la ",idx)
                currentBoxes=[]
                currentBoxes=boxes
            }
            function onIsRunningChanged(curidx) {
                if (idx!==curidx) return;
                iconAI.color=aiserver&& aiserver.isRunning(idx)?"green":"red"
                if (!aiserver.isRunning(idx))currentBoxes=[]
                console.log("Idx change kia : ",curidx,",gia tri:",aiserver.isRunning(idx))
            }
        }

        // AIServer{
        //     id: aiserver
        //     aiUrl: "127.0.0.1"
        //     aiPort: 9001
        //     onDetectionReady: function(boxes ){
        //         console.log("Box length: ",boxes.length)
        //         for (let i=0;i<boxes.length;i++) {
        //             console.log("Box x haha: ",boxes[i].rect.x,boxes[i].rect.y,boxes[i].rect.width,boxes[i].rect.height)
        //         }

        //         currentBoxes=boxes
        //         // boxComponent.createObject(overlay, {
        //         //        x: box.x,
        //         //        y: box.y,
        //         //        w: box.w,
        //         //        h: box.h,
        //         //        label: box.label,
        //         //        conf: box.conf
        //         //    })
        //         // console.log("Haha co nha")
        //         // currentBoxes=rects
        //         // console.log(rects)
        //         // console.log("length=",rects.length)
        //         // for (let i=0;i<rects.length;i++) {
        //         //     console.log(rects[i])
        //         //     console.log("ahaha")
        //         //     console.log(rects[i].rect.x)
        //         // }
        //     }
        //     onIsRunningChanged: {
        //         if (!aiserver.isRunning) currentBoxes=[]
        //     }

        // }
        // Rectangle {
        //     x: 0
        //     y: 0
        //     width: getWidth()+4
        //     height: getHeight()+4
        //     anchors.centerIn: parent

        //     color: "transparent"
        //     border.color: "red"
        //     border.width: 2
        // }
        Item{
            id:overlay
            width: getWidth()
            height: getHeight()
            anchors.centerIn: parent
            z:3

            function createBox(box) {
                var comp = Qt.createComponent("BoxItem.qml")
                var obj = comp.createObject(overlay, {
                    x: box.rect.x,
                    y: box.rect.y,
                    w: box.rect.w,
                    h: box.rect.h,
                    label: box.label,
                    conf: box.confidence
                })
            }
            Repeater {
                model: currentBoxes

                Rectangle {
                    property var vr: videoBackground.videoRect()

                    x: modelData.rect.x * parent.width
                    y: modelData.rect.y * parent.height
                    width: modelData.rect.width * parent.width
                    height: modelData.rect.height * parent.height

                    border.width: 2
                    border.color: "red"
                    color: "transparent"
                    z: 1000//QGroundControl.zOrderWidgets+2

                    Text {
                        text: classNames[ modelData.index] + " " +
                              (modelData.confidence * 100).toFixed(1) + "%"
                        color: "red"
                        anchors.bottom: parent.top
                    }
                }
            }
        }


        //endmyown
        function getWidth() {
            if(_ar != 0.0){
                if(_isMode_FIT_HEIGHT
                        || (_isMode_FILL && (root.width/root.height < _ar))
                        || (_isMode_NO_CROP && (root.width/root.height > _ar))){
                    // This return value has different implications depending on the mode
                    // For FIT_HEIGHT and FILL
                    //    makes so the video width will be larger than (or equal to) the screen width
                    // For NO_CROP Mode
                    //    makes so the video width will be smaller than (or equal to) the screen width
                    return root.height * _ar
                }
            }
            return root.width
        }
        function getHeight() {
            if(_ar != 0.0){
                if(_isMode_FIT_WIDTH
                        || (_isMode_FILL && (root.width/root.height > _ar))
                        || (_isMode_NO_CROP && (root.width/root.height < _ar))){
                    // This return value has different implications depending on the mode
                    // For FIT_WIDTH and FILL
                    //    makes so the video height will be larger than (or equal to) the screen height
                    // For NO_CROP Mode
                    //    makes so the video height will be smaller than (or equal to) the screen height
                    return root.width * (1 / _ar)
                }
            }
            return root.height
        }
        Component {
            id: videoBackgroundComponent
            QGCVideoBackground {
                id:             videoContent
                objectName:     root.videoobjectname

                Connections {
                    target: QGroundControl.videoManager
                    function onImageFileChanged(filename) {
                        videoContent.grabToImage(function(result) {
                            if (!result.saveToFile(filename)) {
                                console.error('Error capturing video frame');
                            }
                        });
                    }
                }
                // Khi videoContent được load xong, gửi sink sang C++
                    // Component.onCompleted: {
                    //     if (aiserver) {
                    //         aiserver.videoSink = _videoContent.videoSink
                    //     }
                    // }

                Rectangle {
                    color:  Qt.rgba(1,1,1,0.5)
                    height: parent.height
                    width:  1
                    x:      parent.width * 0.33
                    visible: _showGrid && !QGroundControl.videoManager.fullScreen
                }
                Rectangle {
                    color:  Qt.rgba(1,1,1,0.5)
                    height: parent.height
                    width:  1
                    x:      parent.width * 0.66
                    visible: _showGrid && !QGroundControl.videoManager.fullScreen
                }
                Rectangle {
                    color:  Qt.rgba(1,1,1,0.5)
                    width:  parent.width
                    height: 1
                    y:      parent.height * 0.33
                    visible: _showGrid && !QGroundControl.videoManager.fullScreen
                }
                Rectangle {
                    color:  Qt.rgba(1,1,1,0.5)
                    width:  parent.width
                    height: 1
                    y:      parent.height * 0.66
                    visible: _showGrid && !QGroundControl.videoManager.fullScreen
                }
            }
        }
        Loader {
            // GStreamer is causing crashes on Lenovo laptop OpenGL Intel drivers. In order to workaround this
            // we don't load a QGCVideoBackground object when video is disabled. This prevents any video rendering
            // code from running. Hence the Loader to completely remove it.
            id: videoLoader
            height:             parent.getHeight()
            width:              parent.getWidth()
            anchors.centerIn:   parent
            visible:            QGroundControl.videoManager.decoding
            sourceComponent:    videoBackgroundComponent


            property bool videoDisabled: QGroundControl.settingsManager.videoSettings.videoSource.rawValue === QGroundControl.settingsManager.videoSettings.disabledVideoSource
            //myonw
            onLoaded: {
                if (aiserver&&_videoContent) {
                    // aiserver.videoSink = _videoContent.videoSink
                    console.log("Lam gi co nhi")
                }
            }

            //endmyown
        }

        //-- Thermal Image
        Item {
            id:                 thermalItem
            width:              height * QGroundControl.videoManager.thermalAspectRatio
            height:             _camera ? (_camera.thermalMode === MavlinkCameraControl.THERMAL_FULL ? parent.height : (_camera.thermalMode === MavlinkCameraControl.THERMAL_PIP ? ScreenTools.defaultFontPixelHeight * 12 : parent.height * _thermalHeightFactor)) : 0
            anchors.centerIn:   parent
            visible:            QGroundControl.videoManager.hasThermal && _camera.thermalMode !== MavlinkCameraControl.THERMAL_OFF
            function pipOrNot() {
                if(_camera) {
                    if(_camera.thermalMode === MavlinkCameraControl.THERMAL_PIP) {
                        anchors.centerIn    = undefined
                        anchors.top         = parent.top
                        anchors.topMargin   = mainWindow.header.height + (ScreenTools.defaultFontPixelHeight * 0.5)
                        anchors.left        = parent.left
                        anchors.leftMargin  = ScreenTools.defaultFontPixelWidth * 12
                    } else {
                        anchors.top         = undefined
                        anchors.topMargin   = undefined
                        anchors.left        = undefined
                        anchors.leftMargin  = undefined
                        anchors.centerIn    = parent
                    }
                }
            }
            Connections {
                target:                 _camera
                function onThermalModeChanged() { thermalItem.pipOrNot() }
            }
            onVisibleChanged: {
                thermalItem.pipOrNot()
            }
            QGCVideoBackground {
                id:             thermalVideo
                objectName:     "thermalVideo"
                anchors.fill:   parent
                opacity:        _camera ? (_camera.thermalMode === MavlinkCameraControl.THERMAL_BLEND ? _camera.thermalOpacity / 100 : 1.0) : 0
            }
        }
        //-- Zoom
        PinchArea {
            id:             pinchZoom
            enabled:        _hasZoom
            anchors.fill:   parent
            onPinchStarted: pinchZoom.zoom = 0
            onPinchUpdated: {
                if(_hasZoom) {
                    var z = 0
                    if(pinch.scale < 1) {
                        z = Math.round(pinch.scale * -10)
                    } else {
                        z = Math.round(pinch.scale)
                    }
                    if(pinchZoom.zoom != z) {
                        _camera.stepZoom(z)
                    }
                }
            }
            property int zoom: 0
        }
    }
}
