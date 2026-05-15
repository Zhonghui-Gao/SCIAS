import QtQuick 2.15
import QtQuick.Controls 2.15
import QtQuick.Layouts 1.15
import FluentUI 1.0

Rectangle {
    id: root
    color: FluTheme.dark ? "#121212" : "#F5F6F8"

    // =========================================================
    // 🌟 核心数据源 (数据分析双维度)
    // =========================================================
    property var cardList: [
        {
            name: "教师教学全景分析",
            subText: "教学行为分布 / 教学模式丰富度", // 副标题
            icon: FluentIcons.Education,
            hoverColor: "#D32F2F", // 教师专属高亮红
            targetPage: "qrc:/qt/qml/CLSNet/qml/TeacherAnalysisPage.qml"
        },
        {
            name: "学生行为多维分析",
            subText: "课堂参与度 / 状态同步性预警", // 副标题
            icon: FluentIcons.GuestUser,
            hoverColor: "#1976D2", // 学生专属高亮蓝
            targetPage: "qrc:/qt/qml/CLSNet/qml/StudentAnalysisPage.qml"
        }
    ]

    // =========================================================
    // 顶部导航栏区域
    // =========================================================
    FluIconButton {
        id: backBtn
        anchors.left: root.left
        anchors.top: root.top
        anchors.margins: 20
        iconSource: FluentIcons.Back
        iconSize: 20
        onClicked: {
            stackView.pop()
        }
    }

    // 全局大标题
    Text {
        id: mainTitle
        text: "✨SCIAS 智能课堂——多维数据分析大屏✨"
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
                        // 🌟 跳转到各自专属的分析大屏
                        stackView.push(modelData.targetPage)
                    }
                }

                Item {
                    anchors.centerIn: parent
                    width: parent.width
                    height: 200 // 稍微调高一点点，用来放副标题

                    // 1. 图标动态上浮与变色
                    FluIcon {
                        iconSource: modelData.icon
                        iconSize: 120
                        anchors.horizontalCenter: parent.horizontalCenter

                        // 鼠标移入时，变成专属颜色；移出时恢复黑白
                        color: hoverArea.containsMouse ?
                               modelData.hoverColor :
                               (FluTheme.dark ? "#FFFFFF" : "#1A1A1A")

                        y: hoverArea.containsMouse ? 0 : 40
                        Behavior on y { NumberAnimation { duration: 250; easing.type: Easing.OutCubic } }
                        Behavior on color { ColorAnimation { duration: 250 } }
                    }

                    // 2. 主文字动态浮现与变色
                    FluText {
                        id: titleText
                        text: modelData.name
                        font.pixelSize: 32
                        font.bold: true
                        anchors.horizontalCenter: parent.horizontalCenter

                        color: hoverArea.containsMouse ?
                               modelData.hoverColor :
                               (FluTheme.dark ? "#FFFFFF" : "#1A1A1A")

                        y: hoverArea.containsMouse ? 140 : 160
                        opacity: hoverArea.containsMouse ? 1 : 0

                        Behavior on y { NumberAnimation { duration: 250; easing.type: Easing.OutCubic } }
                        Behavior on opacity { NumberAnimation { duration: 250 } }
                        Behavior on color { ColorAnimation { duration: 250 } }
                    }

                    // 3. 副标题动态浮现 (灰色描述)
                    FluText {
                        text: modelData.subText
                        font.pixelSize: 16
                        color: "#888888"
                        anchors.horizontalCenter: parent.horizontalCenter

                        y: hoverArea.containsMouse ? 190 : 205
                        opacity: hoverArea.containsMouse ? 1 : 0

                        // 稍微加一点点延迟感，让动画有层次
                        Behavior on y { NumberAnimation { duration: 300; easing.type: Easing.OutCubic } }
                        Behavior on opacity { NumberAnimation { duration: 300 } }
                    }
                }

                // 细微分割线 (只在第一个卡片右侧显示)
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
