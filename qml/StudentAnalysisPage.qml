import QtQuick 2.15
import QtQuick.Controls 2.15
import QtQuick.Layouts 1.15
import FluentUI
import QtCharts 2.15

Rectangle {
    id: root
    color: FluTheme.dark ? "#121212" : "#F5F6F8"

    // Component.onCompleted: loadStudentData()

    // 顶部导航
    Rectangle {
        id: navBar
        width: parent.width; height: 60
        color: FluTheme.dark ? "#1E1E1E" : "#FFFFFF"
        anchors.top: parent.top

        FluIconButton {
            anchors.left: parent.left; anchors.verticalCenter: parent.verticalCenter; anchors.leftMargin: 20
            iconSource: FluentIcons.Back
            onClicked: stackView.pop()
        }
        FluText {
            text: "🎓 学生行为多维分析大屏"; font.pixelSize: 20; font.bold: true; anchors.centerIn: parent
        }
    }

    // 🌟 1. 懒加载定时器：等页面完全滑入（500毫秒）后，再去唤醒 C++
        Timer {
            id: lazyLoadTimer
            interval: 500
            running: true // 进页面自动启动
            repeat: false
            onTriggered: {
                loadingMask.visible = true // 显示加载动画
                loadStudentData()          // 触发耗时的 Python 算法 (教师页面改成 loadTeacherData)
                loadingMask.visible = false // 算完后隐藏加载动画
            }
        }

        // 🌟 2. 极简风全屏加载遮罩 (防止计算时用户乱点)
    Rectangle {
        id: loadingMask
        anchors.fill: parent
        color: FluTheme.dark ? Qt.rgba(0,0,0, 0.7) : Qt.rgba(1,1,1, 0.7)
        z: 999  // 保证它在最上层
        visible: false // 一开始隐藏

        ColumnLayout {
            anchors.centerIn: parent
            spacing: 20
            FluProgressRing {
                Layout.alignment: Qt.AlignHCenter
                strokeWidth: 5
            }
            FluText {
                text: "正在运行 SCIAS 深度学习算法与图表渲染...\n大概需要 3~5 秒，请稍候"
                font.pixelSize: 16
                color: FluTheme.primaryColor
                horizontalAlignment: Text.AlignHCenter
                Layout.alignment: Qt.AlignHCenter
            }
        }
    }

    RowLayout {
        anchors.top: navBar.bottom; anchors.bottom: parent.bottom; anchors.left: parent.left; anchors.right: parent.right
        anchors.margins: 20; spacing: 20

        // 🌟 左侧：原生 Donut 嵌套图
        FluRectangle {
            Layout.fillWidth: true; Layout.fillHeight: true; Layout.preferredWidth: 4
            radius: 10; color: FluTheme.dark ? "#1E1E1E" : "#FFFFFF"

            ChartView {
                id: hybridChart
                anchors.fill: parent; anchors.margins: 10
                title: "学生行为分布 (外圈:具体动作 / 内圈:SCIAS大类)"; titleColor: FluTheme.dark ? "#FFFFFF" : "#333333"
                backgroundColor: "transparent"; legend.labelColor: FluTheme.dark ? "#AAAAAA" : "#666666"; legend.alignment: Qt.AlignBottom
                antialiasing: true; theme: FluTheme.dark ? ChartView.ChartThemeDark : ChartView.ChartThemeLight

                PieSeries { id: behaviorPieSeries; size: 0.8; holeSize: 0.65 }
                PieSeries { id: sciasPieSeries; size: 0.55; holeSize: 0.3 }
            }
        }

        // 🌟 右侧：上下两张学术图
        ColumnLayout {
            Layout.fillWidth: true; Layout.fillHeight: true; Layout.preferredWidth: 5
            spacing: 20

            // 右上：Fig1 参与度
            FluRectangle {
                Layout.fillWidth: true; Layout.fillHeight: true
                radius: 10; color: FluTheme.dark ? "#1E1E1E" : "#FFFFFF"
                Image {
                    id: fig1Img
                    anchors.fill: parent; anchors.margins: 10
                    fillMode: Image.PreserveAspectFit; cache: false
                }
            }

            // 右下：Fig2 分化度
            FluRectangle {
                Layout.fillWidth: true; Layout.fillHeight: true
                radius: 10; color: FluTheme.dark ? "#1E1E1E" : "#FFFFFF"
                Image {
                    id: fig2Img
                    anchors.fill: parent; anchors.margins: 10
                    fillMode: Image.PreserveAspectFit; cache: false
                }
            }
        }
    }

    function loadStudentData() {
        showInfo("⚙️ 正在唤醒 Python 学术算法引擎...")
        var resultJson = backend.getAnalysisReport(0)
        if (JSON.parse(resultJson).error) { showError(JSON.parse(resultJson).error); return }

        // 加载图片
        var t = new Date().getTime()
        fig1Img.source = "file:///E:/qtproject/class/CLSNet/model/Fig1_Student_Engagement.png?t=" + t
        fig2Img.source = "file:///E:/qtproject/class/CLSNet/model/Fig2_Student_Differentiation.png?t=" + t

        // 加载 JSON
        var fullData = JSON.parse(backend.getFullSCIASReport(0))
        if (fullData.error) { showError(fullData.error); return }

        // 渲染外圈
        var bColors = ["#E57373", "#81C784", "#64B5F6", "#FFB74D", "#BA68C8", "#4DB6AC"]
        for (var i = 0; i < fullData.behaviorPieData.length; i++) {
            var item = fullData.behaviorPieData[i]
            var slice = behaviorPieSeries.append(item.name, item.value)
            slice.color = bColors[i % bColors.length]
            if (item.name + " (" + item.value + "次)" === fullData.topBehavior) { slice.exploded = true; slice.explodeDistanceFactor = 0.08 }
        }

        // 渲染内圈
        var sThemes = { "专注行为": Qt.rgba(0.1, 0.46, 0.82, 0.85), "分心行为": Qt.rgba(0.1, 0.46, 0.82, 0.5) }
        for (var j = 0; j < fullData.sciasPieData.length; j++) {
            var sItem = fullData.sciasPieData[j]
            if (sItem.value > 0) {
                var sSlice = sciasPieSeries.append(sItem.name, sItem.value)
                sSlice.color = sThemes[sItem.name] || "#AAAAAA"
                sSlice.labelVisible = true; sSlice.labelPosition = PieSlice.LabelInsideHorizontal; sSlice.labelColor = "white"
            }
        }
        showSuccess("✅ 学生全景渲染完成！")
    }
}
