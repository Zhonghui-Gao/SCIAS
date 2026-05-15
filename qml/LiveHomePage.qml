import QtQuick 2.15
import QtQuick.Controls 2.15
import QtQuick.Layouts 1.15
import FluentUI

Rectangle {
    id: root
    color: FluTheme.dark ? "#121212" : "#F5F6F8"
    // =========================================================
    // 🌟 核心数据源
    // =========================================================
    property var cardList: [
        {
            name: "教师端监控",
            icon: FluentIcons.ContactInfo,
            targetMode: 1,
            videoPath: "E:/qtproject/class/CLSNet/model/liu.mp4"
        },
        {
            name: "学生端监控",
            icon: FluentIcons.ReadingMode,
            targetMode: 0,
            videoPath: "E:/qtproject/class/CLSNet/model/stu.mp4"
        }
    ]

    // =========================================================
    // 顶部导航栏区域
    // =========================================================

    // 返回键 (适配 StackView 逻辑)
    FluIconButton {
        id: backBtn
        anchors.left: parent.left
        anchors.top: parent.top
        anchors.margins: 20
        iconSource: FluentIcons.Back
        iconSize: 20
        onClicked: {
            stackView.pop() //返回上一页(主页)
        }
    }

    // 全局标题
    Text {
        id: mainTitle
        text: "✨重参数化与多分支算法——双端实时检测✨"
        font.pixelSize: 28
        font.bold: true
        color: FluTheme.dark ? "white" : "black"
        anchors.top: root.top
        anchors.topMargin: 40
        anchors.horizontalCenter: root.horizontalCenter
    }

    // =========================================================
    // 核心功能区：无边框呼吸悬浮卡片
    // =========================================================
    RowLayout {
        anchors.top: mainTitle.bottom
        anchors.topMargin: 60
        anchors.bottom: parent.bottom
        anchors.bottomMargin: 60
        anchors.left: parent.left
        anchors.right: parent.right
        Layout.leftMargin: 20
        Layout.rightMargin: 20
        spacing: 0

        Repeater {
            model: cardList

            delegate: Rectangle {
                Layout.fillWidth: true
                Layout.fillHeight: true
                radius: 0
                border.width: 0

                // 背景呼吸高亮
                color: hoverArea.containsMouse ?
                       (FluTheme.dark ? "#262626" : "#EAEAEA") : "transparent"

                MouseArea {
                    id: hoverArea
                    anchors.fill: parent
                    hoverEnabled: true
                    cursorShape: Qt.PointingHandCursor

                    onClicked: {
                        // 并且把用户选的“模式”和“视频路径”当作行李，扔给下一个页面！
                        stackView.push("qrc:/qt/qml/CLSNet/qml/LiveAnalysisPage.qml", {
                            "targetMode": modelData.targetMode,
                            "videoPath": modelData.videoPath
                        })
                    }
                }

                Item {
                    anchors.centerIn: parent
                    width: parent.width
                    height: 180

                    // 图标
                    FluIcon {
                        iconSource: modelData.icon
                        iconSize: 120
                        anchors.horizontalCenter: parent.horizontalCenter
                        color: hoverArea.containsMouse ?
                               FluTheme.primaryColor :
                               (FluTheme.dark ? "#FFFFFF" : "#1A1A1A")

                        y: hoverArea.containsMouse ? 0 : 30
                        Behavior on y { NumberAnimation { duration: 250; easing.type: Easing.OutCubic } }
                        Behavior on color { ColorAnimation { duration: 250 } }
                    }

                    // 文字
                    FluText {
                        text: modelData.name
                        font.pixelSize: 32
                        font.bold: true
                        anchors.horizontalCenter: parent.horizontalCenter
                        color: hoverArea.containsMouse ?
                               FluTheme.primaryColor :
                               (FluTheme.dark ? "#FFFFFF" : "#1A1A1A")

                        y: hoverArea.containsMouse ? 140 : 155
                        opacity: hoverArea.containsMouse ? 1 : 0

                        Behavior on y { NumberAnimation { duration: 250; easing.type: Easing.OutCubic } }
                        Behavior on opacity { NumberAnimation { duration: 250 } }
                        Behavior on color { ColorAnimation { duration: 250 } }
                    }
                }

                // 细微分割线
                Rectangle {
                    width: 1
                    height: parent.height * 0.6
                    anchors.right: parent.right
                    anchors.verticalCenter: parent.verticalCenter
                    color: FluTheme.dark ? "#333333" : "#DDDDDD"
                    visible: index === 0
                }
            }
        }
    }
}
