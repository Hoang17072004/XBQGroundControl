import QtQuick
import QtQuick.Controls
import QtQuick.Layouts
import QGroundControl
import QGroundControl.Controls


Rectangle{
    anchors.fill: parent
    property var authenticate: MyAuthenticate
    color: "#0d111d"
    id:boxlogin
    MouseArea{
        anchors.fill: parent
        propagateComposedEvents: false
        hoverEnabled: true
        onClicked: {
            mouse.accepted=true
        }
    }

    Rectangle{
        height: mainlayout.implicitHeight+60
        width: mainlayout.implicitWidth+60
        anchors.centerIn: parent
        color: "#1a2333"
        radius: 8
        MouseArea{
            anchors.fill: parent
            onClicked: {
                mouse.accepted=true
            }
        }

        ColumnLayout{
            id:mainlayout
            anchors.centerIn: parent
            spacing: 10
            QGCColoredImage{
                Layout.alignment: Qt.AlignHCenter
                source: "/res/icons/heading.png"
                color: "#38bdf8"
                Layout.preferredHeight: 30
                Layout.preferredWidth: 30
                fillMode: Image.PreserveAspectFit
            }
            Text{
                Layout.alignment: Qt.AlignHCenter
                text: qsTr("Fennix GroundControl")
                font.pointSize: 12
                color: "white"
            }
            Text {
                Layout.alignment: Qt.AlignHCenter
                text: qsTr("Login to Control System")
                font.pointSize: 10
                color: "white"
            }
            ColumnLayout{
                spacing: 5
                Text{
                    text: qsTr("USERNAME")
                    color: "white"
                    font.bold: true
                    font.pointSize: 10
                }
                TextField {
                    id:control

                    // --- 1. Thuộc tính cơ bản ---
                    placeholderText: "Nhập dữ liệu..."
                    placeholderTextColor: "#888888"
                    color: "#ffffff" // Màu chữ chính
                    font.pointSize: 10
                    font.family: "Arial"
                    selectByMouse: true // Cho phép bôi đen bằng chuột
                    selectionColor: "#3498db" // Màu khi bôi đen văn bản

                    // Giới hạn nhập (ví dụ: chỉ nhập tối đa 20 ký tự)
                    maximumLength: 20

                    // Chế độ nhập (Password thì đổi thành TextField.Password)
                    echoMode: TextField.Normal

                    // --- 2. Căn chỉnh lề (Padding) ---
                    leftPadding: 15
                    rightPadding: 15
                    topPadding: 10
                    bottomPadding: 10

                    // --- 3. Tùy chỉnh Background (Cái này quan trọng nhất để edit giao diện) ---
                    background: Rectangle {
                        implicitWidth: 300
                        implicitHeight: 40
                        color: control.enabled ? "#2c3e50" : "#95a5a6" // Đổi màu khi bị disable
                        radius: 8 // Độ bo góc

                        border.color: {
                            if (control.visualFocus) return "#3498db" // Màu khi đang nhập
                            if (control.hovered) return "#5dade2"    // Màu khi di chuột qua
                            return "transparent"                     // Màu mặc định
                        }
                        border.width: control.visualFocus ? 2 : 1

                        // Hiệu ứng đổ bóng nhẹ hoặc animation có thể thêm ở đây
                        Behavior on border.color {
                            ColorAnimation { duration: 200 }
                        }
                    }

                    // --- 4. Tùy chỉnh con trỏ (Cursor) ---
                    cursorDelegate: Rectangle {
                        width: 2
                        color: "#3498db"
                        visible: control.visualFocus
                    }
                }
            }
            ColumnLayout{
                spacing:5


                Text{
                    text: qsTr("PASSWORD")
                    color: "white"
                    font.bold: true
                    font.pointSize: 10
                }
                TextField {
                    id:control1

                    // --- 1. Thuộc tính cơ bản ---
                    placeholderText: "Nhập dữ liệu..."
                    placeholderTextColor: "#888888"
                    echoMode: showPassword.checked ? TextInput.Normal : TextInput.Password

                    passwordCharacter: "●" // Bạn có thể đổi thành "*" nếu muốn
                    passwordMaskDelay: 500 // (ms) Hiện chữ trong nửa giây trước khi ẩn

                    color: "#ffffff" // Màu chữ chính
                    font.pointSize: 10
                    font.family: "Arial"
                    selectByMouse: true // Cho phép bôi đen bằng chuột
                    selectionColor: "#3498db" // Màu khi bôi đen văn bản

                    // Giới hạn nhập (ví dụ: chỉ nhập tối đa 20 ký tự)
                    maximumLength: 20

                    // Chế độ nhập (Password thì đổi thành TextField.Password)
                    // echoMode: TextField.Normal

                    // --- 2. Căn chỉnh lề (Padding) ---
                    leftPadding: 15
                    rightPadding: 15
                    topPadding: 10
                    bottomPadding: 10

                    // --- 3. Tùy chỉnh Background (Cái này quan trọng nhất để edit giao diện) ---
                    background: Rectangle {
                        implicitWidth: 300
                        implicitHeight: 40
                        color: control1.enabled ? "#2c3e50" : "#95a5a6" // Đổi màu khi bị disable
                        radius: 8 // Độ bo góc

                        border.color: {
                            if (control1.visualFocus) return "#3498db" // Màu khi đang nhập
                            if (control1.hovered) return "#5dade2"    // Màu khi di chuột qua
                            return "transparent"                     // Màu mặc định
                        }
                        border.width: control1.visualFocus ? 2 : 1

                        // Hiệu ứng đổ bóng nhẹ hoặc animation có thể thêm ở đây
                        Behavior on border.color {
                            ColorAnimation { duration: 200 }
                        }
                    }

                    // --- 4. Tùy chỉnh con trỏ (Cursor) ---
                    cursorDelegate: Rectangle {
                        width: 2
                        color: "#3498db"
                        visible: control1.visualFocus
                    }
                    // Nút Bật/Tắt hiển thị mật khẩu (Icon con mắt)
                    Button {
                        id: showPassword
                        anchors.right: parent.right
                        anchors.verticalCenter: parent.verticalCenter
                        width: 30
                        height: 30
                        checkable: true // Cho phép bấm giữ trạng thái on/off
                        flat: true

                        contentItem: Text {
                            text: showPassword.checked ? "Show️" : "Hide" // Bạn có thể thay bằng Image/Icon
                            font.pointSize: 6
                            horizontalAlignment: Text.AlignHCenter
                            verticalAlignment: Text.AlignVCenter
                            color: "white"
                        }

                        background: Item {} // Xóa nền nút mặc định
                    }
                }
            }
            Button{
                padding: 10
                Layout.preferredWidth: 300
                Layout.preferredHeight: 40
                contentItem: Text{
                    font.pointSize: 12
                    font.bold: true
                    color: "white"
                    text: qsTr("Login")
                    anchors.centerIn: parent
                    horizontalAlignment: Text.AlignHCenter
                    verticalAlignment: Text.AlignVCenter
                }
                background: Rectangle{
                    radius: 8
                    color: "#1e77ea"
                }
                onClicked: {
                    if(control.text!==""&&control1.text!=="")
                    authenticate.login(control.text,control1.text)
                }

            }
            Text{
                id:errortext
                font.weight: 400
                color: "red"
                font.pointSize: 12
            }


        }
    }
    Connections{
        target: authenticate
        function onLoginSuccessfully(){
            console.log("successfull login")
            boxlogin.visible=false
        }
        function onLoginFailed(message) {
            console.log("Login error: ",message)
            errortext.text=message

        }
    }
    Component.onCompleted: {
        authenticate.authenticate()
    }
}
