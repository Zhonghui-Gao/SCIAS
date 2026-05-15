import QtQuick 2.15
import QtQuick.Layouts 1.15
import QtQuick.Controls 2.15
import FluentUI 1.0

// 🌟 核心修改：弃用充满 Bug 的 FluScrollablePage，改用最稳健的原生 Rectangle
Rectangle {
    id: reportPage
    color: FluTheme.dark ? "#121212" : "#F5F6F8" // 适配深浅色背景

    // 🌟 核心属性：由上个页面 push 进来时传参 (1:教师, 0:学生)
    property int currentRole: 1

    property bool isAnalyzing: false
    property string reportContent: "点击下方按钮，唤醒 AI 专家进行多模态深度阅卷..."
    property string imageTimestamp: ""

    // 使用 ColumnLayout 撑满整个页面
    ColumnLayout {
        anchors.fill: parent
        anchors.margins: 20 // 页面四周留白
        spacing: 20

        // ==========================================
        // 1. 顶部导航与操作栏 (绝对居中设计)
        // ==========================================
        Item {
            Layout.fillWidth: true
            Layout.preferredHeight: 50

            // 🔙 左侧：返回按钮
            FluIconButton {
                anchors.left: parent.left
                anchors.verticalCenter: parent.verticalCenter
                iconSource: FluentIcons.Back
                iconSize: 20
                onClicked: {
                    stackView.pop() // 现在用 Rectangle，退栈绝对不会崩溃！
                }
            }

            // 🌟 绝对居中的动态标题
            Text {
                text: currentRole === 1 ? "👨‍🏫 教师端教学行为深度诊断" : "🎓 学生端课堂状态深度诊断"
                font.pixelSize: 22
                font.bold: true
                color: FluTheme.dark ? "white" : "black"
                anchors.centerIn: parent
            }

            // ➡️ 右侧：导出报告按钮
            FluButton {
                anchors.right: parent.right
                anchors.verticalCenter: parent.verticalCenter
                text: "导出诊断报告"
                disabled: reportContent.length < 50 || isAnalyzing
                onClicked: {
                    // 调用导出逻辑
                    showSuccess("准备导出报告...")
                }
            }
        }

        // ==========================================
        // 2. 主体展示区 (左图右文)
        // ==========================================
        RowLayout {
            Layout.fillWidth: true
            Layout.fillHeight: true // 占满下方剩余空间
            spacing: 20

            // --- 左侧：学术图谱卡片 ---
            FluRectangle {
                Layout.preferredWidth: 600
                Layout.fillHeight: true
                radius: 12
                color: FluTheme.dark ? Qt.rgba(1,1,1,0.03) : "#FFFFFF"

                ColumnLayout {
                    anchors.fill: parent
                    anchors.margins: 20

                    FluText {
                        text: currentRole === 1 ? "核心指标图谱：教学模式丰富度 (香农熵 H)" : "核心指标图谱：参与度均值 (E) 与 分化指数 (CDI)"
                        font.bold: true
                        font.pixelSize: 16
                    }

                    Rectangle {
                        Layout.fillWidth: true
                        Layout.fillHeight: true
                        color: FluTheme.dark ? "#1A1A1A" : "#F9F9F9"
                        radius: 8
                        clip: true

                        Image {
                            anchors.fill: parent
                            anchors.margins: 10
                            fillMode: Image.PreserveAspectFit
                            // 根据角色动态加载图片
                            source: imageTimestamp !== "" ?
                                    (currentRole === 1 ? "file:///E:/qtproject/class/CLSNet/agent/pic/Fig4_Teacher_Diversity.png?" + imageTimestamp :
                                                         "file:///E:/qtproject/class/CLSNet/agent/pic/Fig2_Student_Differentiation.png?" + imageTimestamp) : ""
                            cache: false
                        }
                    }
                }
            }

            // --- 右侧：AI 诊断建议卡片 ---
            FluRectangle {
                Layout.fillWidth: true
                Layout.fillHeight: true
                radius: 12
                color: FluTheme.dark ? Qt.rgba(0, 120, 212, 0.08) : "#F0F7FF"

                ColumnLayout {
                    anchors.fill: parent
                    anchors.margins: 25

                    RowLayout {
                        spacing: 12
                        FluIcon { iconSource: FluentIcons.ChatBot; color: FluTheme.primaryColor; iconSize: 24 }
                        FluText {
                            text: "专家诊断报告"
                            font.bold: true; font.pixelSize: 18
                            color: FluTheme.primaryColor
                        }
                    }

                    Item { Layout.preferredHeight: 15 }

                    // 诊断内容区域 (加了滑动功能，防止大模型话太多)
                    Flickable {
                        Layout.fillWidth: true
                        Layout.fillHeight: true
                        contentHeight: aiText.height
                        clip: true

                        FluProgressRing {
                            anchors.centerIn: parent
                            visible: isAnalyzing
                        }

                        FluText {
                            id: aiText
                            width: parent.width
                            text: reportContent
                            wrapMode: Text.WordWrap
                            font.pixelSize: 16
                            lineHeight: 1.6
                            visible: !isAnalyzing
                        }
                    }

                    Item { Layout.preferredHeight: 10 }

                    // 底部动作按钮
                    FluFilledButton {
                        Layout.alignment: Qt.AlignRight
                        Layout.preferredWidth: 180
                        Layout.preferredHeight: 45
                        text: isAnalyzing ? "专家阅卷中..." : "启动 AI 诊断"
                        disabled: isAnalyzing
                        onClicked: {
                            triggerAI()
                        }
                    }
                }
            }
        }
    }

    // ==========================================
    // 3. 逻辑处理
    // ==========================================
    function triggerAI() {
            isAnalyzing = true
            reportContent = "AI 专家正在深度阅卷，请稍候（约需 5-15 秒）..."
            imageTimestamp = new Date().getTime().toString()

            // 仅仅是下达指令，不再写 var result =
            backend.requestAgentReport(currentRole)
    }

    // ==========================================
    // 🌟 异步信号接收器
    // ==========================================
    Connections {
        target: backend // 确保你的 C++ 注册名是 backend

        function onAgentReportReady(report) {
            // 当收到 C++ 传来的报告时，更新文字并关闭动画
            reportContent = report
            isAnalyzing = false

            if(report.indexOf("❌") === -1) {
                showSuccess("✅ 智谱GLM-4V多模态诊断完成！")
            } else {
                showError("🔴 诊断失败，请检查模型连接！")
            }
        }
    }
}
