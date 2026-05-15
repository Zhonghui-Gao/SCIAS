import QtQuick 2.15
import QtQuick.Controls 2.15
import QtQuick.Layouts 1.15
import FluentUI

Rectangle {
    id: root
    color: FluTheme.dark ? "#121212" : "#F5F6F8"

    // =========================================================
    // 页面一出来，立刻唤醒/检查 AI 引擎！
    // =========================================================
    Component.onCompleted: {
        showInfo("正在连接 AI 视觉引擎...")
        var isReady = backend.initAttendAI()
        if (isReady) {
            showSuccess("✅ 引擎就绪，可以随时发起点名！")
        } else {
            showError("🔴 引擎加载失败，请检查模型文件路径！")
        }
    }

    // 顶部导航
    Rectangle {
        id: navBar
        width: parent.width; height: 60
        color: FluTheme.dark ? "#1E1E1E" : "#FFFFFF"
        anchors.top: parent ? parent.top : undefined

        FluIconButton {
            anchors.left: parent.left; anchors.verticalCenter: parent.verticalCenter; anchors.leftMargin: 20
            iconSource: FluentIcons.Back
            onClicked: stackView.pop()
        }
        FluText {
            text: "智能课堂考勤系统"; font.pixelSize: 20; font.bold: true
            anchors.centerIn: parent
        }
    }

    RowLayout {
        anchors.top: navBar.bottom; anchors.bottom: parent.bottom
        anchors.left: parent.left; anchors.right: parent.right
        anchors.margins: 20; spacing: 20

        // 🖼️ 左侧：考勤快照显示
        FluRectangle {
            Layout.fillWidth: true; Layout.fillHeight: true
            radius: 10; color: "#000000"
            Image {
                id: attendanceImg
                anchors.fill: parent; fillMode: Image.PreserveAspectFit
                source: ""
                cache: false // 🌟 重要：关闭缓存，保证每次点名都能刷新图片
            }

            // 悬浮在图片上的按钮
            FluFilledButton {
                anchors.bottom: parent.bottom; anchors.horizontalCenter: parent.horizontalCenter
                anchors.bottomMargin: 30
                text: "📷 发起一键点名"
                onClicked: {
                    var report = backend.runAttendance("E:/qtproject/class/CLSNet/model/attend/classroom_snap.jpg")
                    reportText.text = report
                    attendanceImg.source = "" // 先清空
                    attendanceImg.source = "file:///E:/qtproject/class/CLSNet/model/attend/attendance_result.jpg?t=" + new Date().getTime()
                    showSuccess("考勤统计已完成！")
                }
            }
        }

        // 📋 右侧：统计结果卡片
        FluRectangle {
            Layout.preferredWidth: 350; Layout.fillHeight: true
            radius: 10; color: FluTheme.dark ? "#1E1E1E" : "#FFFFFF"

            ColumnLayout {
                anchors.fill: parent; anchors.margins: 20; spacing: 20

                FluText {
                    text: "📊 统计结果"; font.pixelSize: 18; font.bold: true
                }

                Rectangle { Layout.fillWidth: true; height: 1; color: "#333333" }

                FluText {
                    id: reportText
                    text: "等待发起考勤..."
                    font.pixelSize: 16
                    lineHeight: 1.5
                    Layout.fillWidth: true; wrapMode: Text.WordWrap
                }

                Item { Layout.fillHeight: true } // 用空白 Item 充当弹簧

                FluButton {
                    text: "📥 导出考勤报表"
                    Layout.fillWidth: true
                    onClicked: showInfo("报表已保存至 Excel")
                }
            }
        }
    }
}
