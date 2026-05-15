import QtQuick 2.15
import QtQuick.Controls 2.15
import QtQuick.Layouts 1.15
import FluentUI 1.0
import SCIAS.Components 1.0

Rectangle {
    id: root
    color: FluTheme.dark ? "#121212" : "#F5F6F8"

    // =========================================================
    // 接收来自大厅的参数
    // =========================================================
    property int targetMode: 0
    property string videoPath: ""
    // 新增：记录当前是否正在播放
    property bool isPlaying: true

    // =========================================================
    // 生命周期全自动管理 (懒加载与安全销毁)
    // =========================================================
    Component.onCompleted: {
        // 页面刚加载出来时，全自动执行！
        showInfo("正在连接 AI 引擎，准备分析...")

        // 1. 确保引擎已初始化 (C++ 那边最好做一下防重复初始化的判断)
        backend.initClassroomAI()

        // 2. 带着参数，直接唤醒推理引擎！
        backend.processVideo(root.videoPath, root.targetMode)
        showSuccess("✅ 视频流已接通，开始实时检测！")
    }

    //日志
    ListModel{ id: logModel}

    // 当页面被销毁(或者被 pop 掉)时，强制刹车！
    Component.onDestruction: {
        backend.stopVideo(root.targetMode)
    }

    ColumnLayout {
        anchors.fill: parent
        spacing: 0

        // =========================================================
        // 顶部导航栏
        // =========================================================
        Rectangle {
            Layout.fillWidth: true
            height: 60
            color: FluTheme.dark ? "#1E1E1E" : "#FFFFFF"

            Rectangle {
                anchors.bottom: parent.bottom
                width: parent.width
                height: 1
                color: FluTheme.dark ? "#333333" : "#E0E0E0"
            }

            RowLayout {
                anchors.fill: parent
                anchors.leftMargin: 20
                spacing: 15

                FluIconButton {
                    iconSource: FluentIcons.Back
                    iconSize: 20
                    onClicked: {
                        //退回大厅：仅仅停下引擎并保存进度，不清零！
                        // 这样用户下次再进来，还能从刚才的地方接着看！
                        backend.stopVideo(root.targetMode)
                        root.StackView.view.pop()
                    }
                }

                FluText {
                    // 根据模式动态显示标题
                    text: root.targetMode === 1 ? "👨‍🏫 教师行为实时分析工作台" : "🎓 学生状态实时监控工作台"
                    font.pixelSize: 20
                    font.bold: true
                    textColor: FluTheme.dark ? "#FFFFFF" : "#1A1A1A"
                }
            }
        }

        // =========================================================
        // 2. 核心工作区
        // =========================================================
        RowLayout {
            Layout.fillWidth: true
            Layout.fillHeight: true
            Layout.margins: 20
            spacing: 20

            // 🎥 左侧：视频渲染区
            VideoRenderer {
                id: videoScreen
                Layout.fillWidth: true
                Layout.fillHeight: true
                Layout.preferredWidth: 7
                layer.enabled: true

                // =========================================================
                // 底部优雅的运行状态栏 (替代原来杂乱的按钮)
                // =========================================================
                Rectangle {
                    anchors.bottom: parent.bottom
                    anchors.horizontalCenter: parent.horizontalCenter
                    anchors.bottomMargin: 30
                    width: 320
                    height: 50
                    radius: 25 //  完美的半圆角胶囊形状
                    color: FluTheme.dark ? Qt.rgba(0.15, 0.15, 0.15, 0.9) : Qt.rgba(1, 1, 1, 0.9)
                    border.width: 1
                    border.color: FluTheme.dark ? "#333333" : "#E0E0E0"

                    RowLayout {
                        anchors.fill: parent
                        anchors.leftMargin: 20
                        anchors.rightMargin: 10
                        spacing: 15

                        // 1. 🔴 状态呼吸指示灯
                        Rectangle {
                            width: 10
                            height: 10
                            radius: 5
                            color: root.isPlaying ? "#4CAF50" : "#E6A23C" // 播放时绿灯，暂停时黄灯

                            // 魔法：播放时带呼吸闪烁特效
                            SequentialAnimation on opacity {
                                running: root.isPlaying
                                loops: Animation.Infinite
                                NumberAnimation { to: 0.2; duration: 800; easing.type: Easing.InOutQuad }
                                NumberAnimation { to: 1.0; duration: 800; easing.type: Easing.InOutQuad }
                            }
                        }

                        // 2. 📝 状态文字
                        FluText {
                            text: root.isPlaying ? "AI 引擎实时侦测中..." : "推理已安全暂停"
                            font.pixelSize: 14
                            font.bold: true
                            color: FluTheme.dark ? "#FFFFFF" : "#333333"
                            Layout.fillWidth: true // 把后面的按钮挤到最右边去
                        }

                        // 3. 📏 竖向分割线
                        Rectangle {
                            width: 1
                            height: 20
                            color: FluTheme.dark ? "#444444" : "#CCCCCC"
                        }

                        // 4. ⏯️ 暂停/继续 精致图标按钮
                        FluIconButton {
                            // 🌟 抛弃 Emoji，使用原生的 Fluent UI 高级图标！
                            iconSource: root.isPlaying ? FluentIcons.Pause : FluentIcons.Play
                            iconSize: 18
                            onClicked: {
                                if (root.isPlaying) {
                                    backend.stopVideo(root.targetMode)
                                    root.isPlaying = false
                                    showInfo("已暂停检测，进度已保存。")
                                } else {
                                    backend.processVideo(root.videoPath, root.targetMode)
                                    root.isPlaying = true
                                    showSuccess("正在从断点处继续推理...")
                                }
                            }
                        }

                        // 5. ⏹️ 彻底停止 精致图标按钮
                        FluIconButton {
                            iconSource: FluentIcons.Stop
                            iconSize: 18
                            // 🌟 危险操作用微红色警示，悬停时变红
                            iconColor: "#D32F2F"
                            onClicked: {
                                backend.stopVideo(root.targetMode)
                                backend.resetProgress(root.targetMode)
                                root.StackView.view.pop()
                            }
                        }
                    }
                }
            }


            // 📋 右侧：实时行为分析日志区
            Rectangle {
                Layout.fillWidth: true
                Layout.fillHeight: true
                Layout.preferredWidth: 3
                color: FluTheme.dark ? "#1E1E1E" : "#FFFFFF"
                radius: 8
                border.width: 1
                border.color: FluTheme.dark ? "#333333" : "#E0E0E0"
                clip: true // 🌟 必须开启裁剪，防止内容溢出圆角

                ColumnLayout {
                    anchors.fill: parent
                    spacing: 0

                    // 日志表头
                    Rectangle {
                        Layout.fillWidth: true
                        height: 40
                        color: FluTheme.dark ? "#252525" : "#F8F8F8"
                        FluText {
                            anchors.centerIn: parent
                            text: "📊 实时行为识别流水"
                            font.bold: true
                        }
                    }

                    // 🌟 核心：实时滚动列表
                    ListView {
                        id: logListView
                        Layout.fillWidth: true
                        Layout.fillHeight: true
                        model: logModel
                        spacing: 5
                        topMargin: 10
                        bottomMargin: 10

                        // 自动滚动到底部魔法
                        onCountChanged: logListView.currentIndex = count - 1
                        highlightMoveDuration: 200

                        delegate: RowLayout {
                            // 🌟 修复 1：把这行罪魁祸首直接删掉或注释掉！
                            // anchors.horizontalCenter: parent.horizontalCenter

                            // 🌟 修复 2：改用 x 坐标平移来实现左右留白的居中效果
                            x: 10
                            width: logListView.width - 20

                            // --- 下面的代码保持原样完全不变 ---
                            // 时间标签
                            FluText {
                                text: "[" + model.time + "]"
                                textColor: "#888888"
                                font.pixelSize: 12
                                Layout.preferredWidth: 60 // 稍微给宽一点，防止时间挤在一起
                            }
                            // 行为内容
                            FluText {
                                text: model.label
                                font.bold: true
                                textColor: root.targetMode === 1 ? "#D32F2F" : "#1976D2"
                                Layout.fillWidth: true
                            }
                            // 置信度
                            FluText {
                                text: model.conf
                                font.pixelSize: 12
                                textColor: "#4CAF50"
                            }
                        }
                    }
                }
            }
        }
    }

    // =========================================================
    // 监听双通道信号
    // =========================================================
    Connections {
        target: backend

        // 接收教师画面
        function onTeacherFrameReady(image) {
            if (root.targetMode === 1) {
                videoScreen.updateImage(image)
            }
        }

        // 接收学生画面
        function onStudentFrameReady(image) {
            if (root.targetMode === 0) {
                videoScreen.updateImage(image)
            }
        }

        //接受日志函数
        function onNewLogAdded(time, label, conf) {
            logModel.append({ "time": time, "label": label, "conf": conf })
            // 限制日志条数，防止跑太久内存溢出 (比如只保留最近 50 条)
            if (logModel.count > 50) logModel.remove(0)
        }
    }
}
