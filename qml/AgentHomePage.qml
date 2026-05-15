import QtQuick 2.15
import QtQuick.Controls 2.15
import QtQuick.Layouts 1.15
import FluentUI 1.0

Rectangle {
    id: root
    color: FluTheme.dark ? "#121212" : "#F5F6F8"

    // =========================================================
    // 🌟 核心数据源 (配置教师和学生入口)
    // =========================================================
    property var cardList: [
        {
            name: "教师端教学诊断",
            icon: FluentIcons.Lightbulb, // 换个更符合 AI/诊断 的图标
            targetMode: 1
        },
        {
            name: "学生端状态预警",
            icon: FluentIcons.KeyboardLeftHanded,
            targetMode: 0
        }
    ]

    // =========================================================
    // 顶部导航栏区域
    // =========================================================
    FluIconButton {
        id: backBtn
        anchors.left: parent.left
        anchors.top: parent.top
        anchors.margins: 20
        iconSource: FluentIcons.Back
        iconSize: 20
        onClicked: {
            stackView.pop()
        }
    }

    Text {
        id: mainTitle
        text: "✨ AI 多模态专家督导系统 ✨"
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
                color: hoverArea.containsMouse ? (FluTheme.dark ? "#262626" : "#EAEAEA") : "transparent"

                MouseArea {
                    id: hoverArea
                    anchors.fill: parent
                    hoverEnabled: true
                    cursorShape: Qt.PointingHandCursor

                    onClicked: {
                        // 🌟 把选中的模式作为行李，扔给专门的报告页面！
                        stackView.push("qrc:/qt/qml/CLSNet/qml/AgentReportPage.qml", {
                            "currentRole": modelData.targetMode
                        })
                    }
                }

                Item {
                    anchors.centerIn: parent
                    width: parent.width
                    height: 180

                    FluIcon {
                        iconSource: modelData.icon
                        iconSize: 120
                        anchors.horizontalCenter: parent.horizontalCenter
                        color: hoverArea.containsMouse ? FluTheme.primaryColor : (FluTheme.dark ? "#FFFFFF" : "#1A1A1A")
                        y: hoverArea.containsMouse ? 0 : 30
                        Behavior on y { NumberAnimation { duration: 250; easing.type: Easing.OutCubic } }
                        Behavior on color { ColorAnimation { duration: 250 } }
                    }

                    FluText {
                        text: modelData.name
                        font.pixelSize: 32
                        font.bold: true
                        anchors.horizontalCenter: parent.horizontalCenter
                        color: hoverArea.containsMouse ? FluTheme.primaryColor : (FluTheme.dark ? "#FFFFFF" : "#1A1A1A")
                        y: hoverArea.containsMouse ? 140 : 155
                        opacity: hoverArea.containsMouse ? 1 : 0
                        Behavior on y { NumberAnimation { duration: 250; easing.type: Easing.OutCubic } }
                        Behavior on opacity { NumberAnimation { duration: 250 } }
                        Behavior on color { ColorAnimation { duration: 250 } }
                    }
                }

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
