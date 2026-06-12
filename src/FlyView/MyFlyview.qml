import QtQuick
import QtQuick.Controls
import QtQuick.Dialogs
import QtQuick.Layouts

import QtLocation
import QtPositioning
import QtQuick.Window
import QtQml.Models

import QGroundControl
import QGroundControl.Controls
import QGroundControl.FlyView
import QGroundControl.FlightMap
import QGroundControl.UTMSP
import QGroundControl.Viewer3D
import QtQuick.Shapes
import QGroundControl.Custom

Item {
    id: _root

    // These should only be used by MainRootWindow
    property var planController:    _planController
    property var guidedController:  _guidedController

    // Properties of UTM adapter
    property bool utmspSendActTrigger: false
    // property rect _centerViewport: Qt.rect(0, 0, width, height)
    property alias video1: mypipview.video1
    property alias video2: mypipview.video2

    PlanMasterController {
        id:                     _planController
        flyView:                true
        Component.onCompleted:  start()
    }

    property bool   _mainWindowIsMap:       mapControl.pipState.state === mapControl.pipState.fullState
    property bool   _isFullWindowItemDark:  _mainWindowIsMap ? mapControl.isSatelliteMap : true
    property var    _activeVehicle:         QGroundControl.multiVehicleManager.activeVehicle
    property var    _missionController:     _planController.missionController
    property var    _geoFenceController:    _planController.geoFenceController
    property var    _rallyPointController:  _planController.rallyPointController
    property real   _margins:               ScreenTools.defaultFontPixelWidth / 2
    property var    _guidedController:      guidedActionsController
    property var    _guidedValueSlider:     guidedValueSlider
    property var    _widgetLayer:           widgetLayer
    property real   _toolsMargin:           ScreenTools.defaultFontPixelWidth * 0.75
    property rect   _centerViewport:        Qt.rect(0, 0, width, height)
    property real   _rightPanelWidth:       ScreenTools.defaultFontPixelWidth * 30
    property var    _mapControl:            mapControl
    property real   _widgetMargin:          ScreenTools.defaultFontPixelWidth * 0.75

    property real   _fullItemZorder:    0
    property real   _pipItemZorder:     QGroundControl.zOrderWidgets
    // property var arr: [mapControl,videoControl]
    property alias pipView: mypipview

    function _calcCenterViewPort() {
        var newToolInset = Qt.rect(0, 0, width, height)
        toolstrip.adjustToolInset(newToolInset)
    }

    function dropMainStatusIndicatorTool() {
        toolbar.dropMainStatusIndicatorTool();
    }

    QGCToolInsets {
        id:                     _toolInsets
        topEdgeLeftInset:       toolbar.height
        topEdgeCenterInset:     topEdgeLeftInset
        topEdgeRightInset:      topEdgeLeftInset
        // leftEdgeBottomInset:    _pipView.leftEdgeBottomInset
        // bottomEdgeLeftInset:    _pipView.bottomEdgeLeftInset
    }

    Item {
        id:                 mapHolder
        anchors.fill:       parent

        FlyViewMap {
            id:                     mapControl
            planMasterController:   _planController
            rightPanelWidth:        ScreenTools.defaultFontPixelHeight * 9
            // pipView:                _pipView
            pipMode:                !_mainWindowIsMap
            toolInsets:             customOverlay.totalToolInsets
            mapName:                "FlightDisplayView"
            enabled:                !viewer3DWindow.isOpen
            pipState.state: pipState.fullState
            mainwindow: fullHolder
            MyCustomAltitudeWidget{
                size: Math.min(140,parent.height*0.3)
                anchors.left: parent.left
                anchors.top: parent.top
                anchors.leftMargin: 60
                anchors.topMargin: 76
            }


        }
        Item{
            anchors.fill: parent
            id: fullHolder
        }

        MyPipView{
            id:mypipview
            anchors.left: parent.left
            anchors.right: parent.right
            anchors.bottom: parent.bottom
            item1: mapControl
            // _fullItem: mapControl
            // z: QGroundControl.zOrderWidgets+1
            mainwindow: fullHolder
        }
        // Rectangle{
        //     anchors.fill: parent
        //     color: "green"
        //        // z:                      QGroundControl.zOrderWidgets+1000
        // }

        FlyViewWidgetLayer {
            id:                     widgetLayer
            anchors.top:            parent.top
            anchors.bottom:         parent.bottom
            anchors.left:           parent.left
            anchors.right:         parent.right// guidedValueSlider.visible ? guidedValueSlider.left : parent.right
            anchors.margins:        _widgetMargin
            // anchors.
            anchors.topMargin:      toolbar.height + _widgetMargin
            z:                      _fullItemZorder + 2 // we need to add one extra layer for map 3d viewer (normally was 1)
            parentToolInsets:       _toolInsets
            mapControl:             _mapControl
            visible:                !QGroundControl.videoManager.fullScreen
            isViewer3DOpen:         viewer3DWindow.isOpen
            planMasterController:   _planController
            secondvideoheight: mypipview.secondvideoheight
        }

        FlyViewCustomLayer {
            id:                 customOverlay
            anchors.fill:       widgetLayer
            z:                  _fullItemZorder + 2
            parentToolInsets:   widgetLayer.totalToolInsets
            mapControl:         _mapControl
            visible:            !QGroundControl.videoManager.fullScreen
        }

        // Development tool for visualizing the insets for a paticular layer, show if needed
        // FlyViewInsetViewer {
        //     id:                     widgetLayerInsetViewer
        //     anchors.top:            parent.top
        //     anchors.bottom:         parent.bottom
        //     anchors.left:           parent.left
        //     anchors.right:          guidedValueSlider.visible ? guidedValueSlider.left : parent.right
        //     z:                      widgetLayer.z + 1
        //     insetsToView:           widgetLayer.totalToolInsets
        //     visible:                false
        // }

        GuidedActionsController {
            id:                 guidedActionsController
            missionController:  _missionController
            guidedValueSlider:     _guidedValueSlider
        }

        //-- Guided value slider (e.g. altitude)
        MyGuidedValueSlider {
            id:                 guidedValueSlider
            anchors.left:      parent.left
            anchors.leftMargin: 34
            anchors.top:        parent.top
            anchors.bottom:     mypipview.top//parent.bottom//choosemap.visible?choosemap.top: _pipView.top
            anchors.bottomMargin: 20
            anchors.topMargin:  toolbar.height
            z:                  QGroundControl.zOrderTopMost
            visible:            false

        }
        ChooseMapFlyview {
            id: choosemap

            anchors.left: parent.left
            anchors.leftMargin: 20
            property bool expand: false
            anchors.bottom:mypipview.top//+60
            anchors.bottomMargin:64//mypipview.height+20
            // anchors.bottomMargin: mypipview.top+10//_pipView.bottomEdgeLeftInset

            z: QGroundControl.zOrderWidgets + 1
            visible: arrowmap.expand
            onOpendarkmap:{
                console.log("Dark map click")
                choosemap.expand=!choosemap.expand
                widgetLayer._smallmap.visible=choosemap.expand//!widgetLayer._smallmap.visible

            }
        }

        Viewer3D {
            id: viewer3DWindow
            anchors.fill: parent
        }

    }

    UTMSPActivationStatusBar {
        activationStartTimestamp:   UTMSPStateStorage.startTimeStamp
        activationApproval:         UTMSPStateStorage.showActivationTab && QGroundControl.utmspManager.utmspVehicle.vehicleActivation
        flightID:                   UTMSPStateStorage.flightID
        anchors.fill:               parent

        function onActivationTriggered(value) {
            _root.utmspSendActTrigger = value
        }
    }

    MyFlyviewToolBar {
        id:                 toolbar
        guidedValueSlider:  _guidedValueSlider
        utmspSliderTrigger: utmspSendActTrigger
        visible:            !QGroundControl.videoManager.fullScreen
    }

    ArrowMapFlyview{
        id:arrowmap
        anchors.left: parent.left
        anchors.verticalCenter: parent.verticalCenter
        anchors.leftMargin: 4
        // anchors.bottom: parent.bottom//mypipview.top+10

    }



    // SmallMapFlyview{
    //     width: 400
    //     height: 600
    //     anchors.centerIn: parent
    // }

    // Rectangle{
    //     anchors.fill: parent
    //     color:"blue"
    // }




}
