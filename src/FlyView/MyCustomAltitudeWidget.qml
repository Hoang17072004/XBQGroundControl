/****************************************************************************
 *
 * (c) 2009-2019 QGROUNDCONTROL PROJECT <http://www.qgroundcontrol.org>
 *
 * QGroundControl is licensed according to the terms in the file
 * COPYING.md in the root of the source code directory.
 *
 * @file
 *   @author Gus Grubba <gus@auterion.com>
 */

import QtQuick

import QGroundControl
import QGroundControl.Controls


import QGroundControl.FlightMap
import Qt5Compat.GraphicalEffects
// import QGroundControl.FlightDisplay
Item {
    id: root

    property bool showPitch:    true
    property var  vehicle:      QGroundControl.multiVehicleManager.activeVehicle
    property real size
    property bool showHeading:  false

    property real _rollAngle:   vehicle ? vehicle.roll.rawValue  : 0
    property real _pitchAngle:  vehicle ? vehicle.pitch.rawValue : 0

    width:  size
    height: size

    Item {
        id:             instrument
        anchors.fill:   parent
        visible:        false

        //----------------------------------------------------
        //-- Artificial Horizon
        CustomArtificialHorizon {
            rollAngle:          _rollAngle
            pitchAngle:         _pitchAngle
            skyColor1:          "transparent"//"#0a2e50"
            skyColor2:          "transparent"//"#2f85d4"
            groundColor1:       "transparent"//"#897459"
            groundColor2:       "transparent"//"#4b3820"
            anchors.fill:       parent
        }
        Image{
            width: parent.width*2+50
            height: parent.height*2+50
            fillMode: Image.PreserveAspectFit
            rotation: -45
            anchors.centerIn: parent
            source: "/res/icons/output.png"
            anchors.horizontalCenterOffset: 10
        }

        //----------------------------------------------------
        //-- Instrument Dial
        // Image {
        //     id:                 instrumentDial
        //     visible: false
        //     source:             "/custom/img/attitude_dial.svg"
        //     mipmap:             true
        //     fillMode:           Image.PreserveAspectFit
        //     anchors.fill:       parent
        //     sourceSize.height:  parent.height
        //     transform: Rotation {
        //         origin.x:       root.width  / 2
        //         origin.y:       root.height / 2
        //         angle:          -_rollAngle
        //     }
        // }

        // CircleTopAltitudeWidget{
        //     anchors.centerIn: parent
        //     direction: -_rollAngle
        //     width: parent.width
        //     height: parent.height
        // }

        //----------------------------------------------------
        //-- Pointer
        QGCColoredImage {
            id:                 pointer
            height:             size * 0.0625
            width:              height
            source:             "/res/icons/attitude_pointer.svg"
            antialiasing:       true
            color: "white"
            fillMode:           Image.PreserveAspectFit
            sourceSize.height:  height
            anchors.top:        parent.top
            anchors.horizontalCenter: parent.horizontalCenter
            visible: false
        }
        //----------------------------------------------------
        //-- Pitch
        QGCPitchIndicator {
            id:                 pitchWidget
            visible:           root.showPitch
            size:               root.size //* 0.5
            anchors.verticalCenter: parent.verticalCenter
            pitchAngle:         _pitchAngle
            rollAngle:          _rollAngle
            color:              Qt.rgba(0,0,0,0)

            // visible: false
        }
        //----------------------------------------------------
        //-- Cross Hair

        Image {
            id:                 crossHair
            anchors.centerIn:   parent
            source:             "/res/icons/attitude_crosshair.svg"
            mipmap:             true
            width:              size * 0.75
            sourceSize.width:   width
            fillMode:           Image.PreserveAspectFit
            visible: false
        }
    }

    Rectangle {
        id:             mask
        anchors.fill:   instrument
        // radius:         width / 2
        color:          "black"
        visible:        false
    }

    OpacityMask {
        anchors.fill:   instrument
        source:         instrument
        maskSource:     mask
    }
    // Item{
    //     anchors.fill: parent
    //     Image{
    //         anchors.verticalCenter: parent.verticalCenter
    //         source: "/res/icons/angle1.png"
    //         height: parent.height
    //         width: height
    //         fillMode: Image.PreserveAspectFit
    //         anchors.right: parent.left
    //         // rotation: 180
    //     }

    //     Image{
    //         anchors.verticalCenter: parent.verticalCenter
    //         source: "/res/icons/angle2.png"
    //         // rotation: 0
    //         height: parent.height
    //         width: height
    //         fillMode: Image.PreserveAspectFit
    //         anchors.left: parent.right
    //     }
    //     // transform: [
    //     //         Rotation {
    //     //             origin.x: width  / 2
    //     //             origin.y: height / 2
    //     //             angle:    -_rollAngle
    //     //             }
    //     //     ]
    // }




    Rectangle {
        id:             borderRect
        anchors.fill:   parent
        radius:         width / 2
        color:          Qt.rgba(0,0,0,0)
        border.color:   "#000"
        border.width:   1
        visible: false
    }


    QGCLabel {
        anchors.bottomMargin:       Math.round(ScreenTools.defaultFontPixelHeight * 0.5)
        anchors.bottom:             parent.bottom
        anchors.horizontalCenter:   parent.horizontalCenter
        text:                       _headingString3
        color:                      "white"
        visible:                    showHeading
        font.pointSize:             ScreenTools.smallFontPointSize
        property string _headingString: vehicle ? vehicle.heading.rawValue.toFixed(0) : "OFF"
        property string _headingString2: _headingString.length  === 1 ? "0" + _headingString  : _headingString
        property string _headingString3: _headingString2.length === 2 ? "0" + _headingString2 : _headingString2
    }
}
