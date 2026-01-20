import QtQuick
import QGroundControl
// Used to manage state for itesm using with QGCPipOveral
Item {
    id:     control
    state:  initState

    readonly property string initState:             "init"
    readonly property string pipState:              "pip"
    readonly property string fullState:             "full"
    readonly property string windowState:           "window"
    readonly property string hiddenState: "hidden"

    property var  pipView           // PipView control
    property bool isDark:   true    // true: Use dark overlay visuals

    signal windowAboutToOpen    // Catch this signal to do something special prior to the item transition to windowed mode
    signal windowAboutToClose   // Catch this signal to do special processing prior to the item transition back to pip mode
    // property int visibleindex: 1
    property int pipindex: 0
    property var _viewControl: control.parent

    states: [
        State {
            name: pipState

            AnchorChanges {
                target:         _viewControl
                anchors.top:    pipView._pipContentItem.top
                anchors.bottom: pipView._pipContentItem.bottom
                anchors.left:   pipView._pipContentItem.left
                anchors.right:  pipView._pipContentItem.right
            }

            ParentChange {
                target: _viewControl
                parent: pipView._pipContentItem
            }
            // PropertyChanges {
            //         target: _viewControl
            //         // Đảm bảo khi làm PiP, nó phải nổi lên trên (z cao)
            //         z: QGroundControl.zOrderWidgets+1000
            //     }
        },
        State {
            name: fullState

            AnchorChanges {
                target:         _viewControl
                anchors.top:    _viewControl.mainwindow.top
                anchors.bottom: _viewControl.mainwindow.bottom
                anchors.left:   _viewControl.mainwindow.left
                anchors.right:  _viewControl.mainwindow.right
            }

            ParentChange {
                target: _viewControl
                parent: _viewControl.mainwindow
            }
            // PropertyChanges {
            //     target: _viewControl
            //     // Gán z thấp (bằng 0 hoặc bằng z của Map) để nó chui xuống dưới các PiP khác
            //     z: 0
            //     visible: true
            // }
        },
        State {
            name: windowState

            AnchorChanges {
                target:         _viewControl
                anchors.top:    pipView._windowContentItem.top
                anchors.bottom: pipView._windowContentItem.bottom
                anchors.left:   pipView._windowContentItem.left
                anchors.right:  pipView._windowContentItem.right
            }

            ParentChange {
                target: _viewControl
                parent: pipView._windowContentItem
            }

            StateChangeScript {
                script: {
                    control.windowAboutToOpen()
                    pipView.showWindow()
                }
            }
        }
        // ,
        // State{
        //     name : hiddenState
        //     PropertyChanges{
        //         target: _viewControl
        //         visible: false
        //     }
        // }

    ]
}
