import QtQuick
import QtQuick.Controls
import QGroundControl
import QGroundControl.Controls
Button{

    icon.color: !hovered? "white":ScreenTools.greencolor

    icon.width: width*0.5
    icon.height: width
    hoverEnabled: true

    property alias color: bg.color
    background: Rectangle{
        color: ScreenTools.blurgraycolor
        radius: width/2
        id:bg

    }


}
