import QtQuick
import QtQuick.Controls
import QtQuick.Layouts
import FluentUI

FluWindow {
    id: window
    width: 1280
    height: 800
    title: "       面向智慧课堂的师生行为智能检测与分析系统"
    launchMode: FluWindowType.SingleInstance
    // windowIcon: "qrc:/images/res/logo/logo16x16.ico"
    windowIcon: ""
    Image {
            // 核心魔法：跨越层级，强行把自己的父亲指定为窗口的标题栏！
            parent: window.appBar
            z: 999

            source: "qrc:/images/res/logo/logo.png"

            anchors.left: parent.left
            anchors.verticalCenter: parent.verticalCenter
            anchors.leftMargin: 12 // 如果图片和文字重叠了，就把文字标题前面加几个空格，或者调整这里

            width: 20
            height: 20
            sourceSize: Qt.size(64, 64) // 强制开启高清画质
            mipmap: true
            fillMode: Image.PreserveAspectFit
    }
    showStayTop: true
    showDark: true

    // 整个窗口的浅灰底色
    Rectangle {
        anchors.fill: parent
        color: FluTheme.dark ? "#121212" : "#F5F6F8"
    }

    // 配置：定义功能列表和对应的图标
    property var cardList: [
        { "name": "实时监控", "icon": FluentIcons.Video },
        { "name": "课堂考勤", "icon": FluentIcons.People },
        { "name": "数据分析", "icon": FluentIcons.DataSense },
        { "name": "AI专家督导", "icon": FluentIcons.Robot }
    ]

    // 加入路由引擎 StackView
    StackView {
        id: stackView
        anchors.fill: parent
        // 初始页面设置为咱们下面封装的 portalPage
        initialItem: portalPage

        // 可选：添加一点丝滑的切换动画
        pushEnter: Transition {
            PropertyAnimation { property: "opacity"; from: 0; to: 1; duration: 200 }
            PropertyAnimation { property: "x"; from: 50; to: 0; duration: 200; easing.type: Easing.OutCubic }
        }
        popEnter: Transition {
            PropertyAnimation { property: "opacity"; from: 0; to: 1; duration: 200 }
            PropertyAnimation { property: "x"; from: -50; to: 0; duration: 200; easing.type: Easing.OutCubic }
        }
    }

    Component{
        id: portalPage

        ColumnLayout {
            // anchors.fill: parent
            width: stackView.width
            height: stackView.height
            spacing: 0

            // =========================================================
            // 🌟 第一部分：顶部标题栏适配，并加入 SVG 图标
            // =========================================================
            Rectangle {
                id: topTitleBar
                Layout.fillWidth: true
                height: 100 // 加高一点，显得更大气
                color: FluTheme.dark ? "#1E1E1E" : "#4DB6E1" // 完美还原截图里的天蓝色

                // 底部分割线
                Rectangle {
                    anchors.bottom: parent.bottom
                    width: parent.width
                    height: 1
                    color: FluTheme.dark ? "#333333" : "transparent"
                }

                // 🌟 核心修改：使用 Row 将图标和文本包裹，并在蓝色顶栏内整体居中
                Row {
                    anchors.centerIn: parent
                    spacing: 20 // 图标和文字的间距

                    // // 新增：加载自定义白色 SVG 图标
                    // Image {
                    //     // 添加到你的 qml.qrc 资源文件的路径下
                    //     source: "qrc:/images/res/logo/logo.png"
                    //     width: 50; height: 50 // 图标大小
                    //     anchors.verticalCenter: parent.verticalCenter
                    //     fillMode: Image.PreserveAspectFit
                    //     smooth: true
                    //     mipmap: true
                    //     sourceSize.width: width * Screen.devicePixelRatio
                    //     sourceSize.height: height * Screen.devicePixelRatio
                    // }

                    // 新增：使用 Row 容器并排加载两个图标
                    Row {
                        anchors.verticalCenter: parent.verticalCenter
                        spacing: 15 // 🌟 两个图标之间的间距，你可以根据视觉效果微调
                        // 第一个图标 院徽
                        Image {
                            source: "qrc:/images/res/logo/logo1.svg"
                            width: 50; height: 50
                            anchors.verticalCenter: parent.verticalCenter
                            fillMode: Image.PreserveAspectFit
                            smooth: true
                            mipmap: true
                            // 高清渲染适配
                            sourceSize.width: width * Screen.devicePixelRatio
                            sourceSize.height: height * Screen.devicePixelRatio
                        }
                        // 第一个图标 院徽
                        Image {
                            source: "qrc:/images/res/logo/logo.png" //
                            width: 50; height: 50
                            anchors.verticalCenter: parent.verticalCenter
                            fillMode: Image.PreserveAspectFit
                            smooth: true
                            mipmap: true
                            // 高清渲染适配
                            sourceSize.width: width * Screen.devicePixelRatio
                            sourceSize.height: height * Screen.devicePixelRatio
                        }
                    }
                    // 🌟 保留：标题文本，移出 anchors.centerIn
                    FluText {
                        anchors.verticalCenter: parent.verticalCenter // 确保在行内垂直居中
                        text: "面向智慧课堂的师生行为智能检测与分析系统"
                        font.pixelSize: 32
                        font.bold: true
                        textColor: "#FFFFFF" // 标题文字保持纯白，与图标匹配
                        font.letterSpacing: 2 // 字间距拉开
                    }
                }
            }

            // =========================================================
            // 🌟 第二部分：一分四份的无边框功能区 (完全还原你的草图和交互！)
            // =========================================================
            RowLayout {
                Layout.fillWidth: true
                Layout.fillHeight: true
                // 外部不再留太多边距，使其看起来更通透
                Layout.topMargin: 0
                Layout.bottomMargin: 0
                Layout.leftMargin: 20
                Layout.rightMargin: 20
                spacing: 0 // 🛠️ 核心修改：项目之间没有间距，实现“无缝”切割

                Repeater {
                    model: cardList

                    // 🛠️ 核心修复：使用 delegate 来管理 1/4 的无缝区域
                    delegate: Rectangle {
                        id: delegate
                        Layout.fillWidth: true  // 自动等分 1/4 屏幕
                        Layout.fillHeight: true

                        radius: 0 // 🛠️ 核心修改：无圆角，完全扁平化
                        border.width: 0 // 🛠️ 核心修改：无边框

                        // 悬浮特效 1：当鼠标滑过时，整个区域背景色产生微妙的呼吸高亮
                        color: mouseArea.containsMouse ?
                               (FluTheme.dark ? "#262626" : "#EAEAEA") : "transparent"

                        // =========================================================
                        // 第三部分：鼠标响应和子页面跳转逻辑
                        // =========================================================
                        MouseArea {
                            id: mouseArea
                            anchors.fill: parent
                            hoverEnabled: true // 开启悬浮检测
                            cursorShape: Qt.PointingHandCursor

                            onClicked: {
                                //路由跳转逻辑
                                if (modelData.name === "实时监控") {
                                    // 压入咱们刚才写的新页面
                                    stackView.push("LiveHomePage.qml")
                                } else if (modelData.name === "课堂考勤"){
                                    stackView.push("AttendancePage.qml")
                                } else if (modelData.name === "数据分析"){
                                    stackView.push("DataHomePage.qml")
                                } else {
                                    // 其他模块还没开发，弹个提示
                                    // showInfo(modelData.name + " 模块正在开发中...")
                                    stackView.push("AgentHomePage.qml")
                                }
                            }
                        }
                        // =========================================================
                        // 放弃 ColumnLayout，使用绝对定位平移，彻底告别残影 Bug！
                        // =========================================================
                        Item {
                            anchors.centerIn: parent
                            width: parent.width
                            height: 160 // 固定一个足够容纳图标和文字的高度

                            // 1. 巨型图标
                            FluIcon {
                                iconSource: modelData.icon
                                iconSize: 110
                                anchors.horizontalCenter: parent.horizontalCenter

                                color: mouseArea.containsMouse ?
                                       FluTheme.primaryColor :
                                       (FluTheme.dark ? "#FFFFFF" : "#1A1A1A")

                                // 🌟 动画魔法 1：图标通过 Y 轴平移产生“呼吸感”
                                // 没悬浮时向下偏 (y:25) 居中，悬浮时向上升起 (y:0) 让出位置给文字
                                y: mouseArea.containsMouse ? 0 : 25
                                Behavior on y { NumberAnimation { duration: 250; easing.type: Easing.OutCubic } }
                            }

                            // 2. 文字标题
                            FluText {
                                text: modelData.name
                                font.pixelSize: 28
                                font.bold: true
                                anchors.horizontalCenter: parent.horizontalCenter

                                color: mouseArea.containsMouse ?
                                       FluTheme.primaryColor :
                                       (FluTheme.dark ? "#FFFFFF" : "#1A1A1A")

                                // 🌟 动画魔法 2：文字不仅淡入淡出，还带有一个微微上浮的滑入效果
                                y: mouseArea.containsMouse ? 120 : 135
                                opacity: mouseArea.containsMouse ? 1 : 0

                                Behavior on y { NumberAnimation { duration: 250; easing.type: Easing.OutCubic } }
                                Behavior on opacity { NumberAnimation { duration: 250 } }
                            }
                        }
                    }
                }
            }

            // =========================================================
            // 🌟 第四部分：底部版权信息 (完全还原你的草图布局)
            // =========================================================
            Column {
                Layout.alignment: Qt.AlignHCenter
                Layout.bottomMargin: 30
                spacing: 8

                FluText {
                    anchors.horizontalCenter: parent.horizontalCenter
                    text: "版权所有 计算机科学与技术学院"
                    font.pixelSize: 14
                    textColor: "#1F4E79"
                }

                FluText {
                    anchors.horizontalCenter: parent.horizontalCenter
                    text: "Copyright © 2026 School of Computer Science and Technology , DGUT"
                    font.pixelSize: 11
                    textColor: "#1F4E79"

                    // font.family: "Maple Mono NF" // 换成经典学术英文字体
                    // font.italic: true              // 开启斜体，版权声明常用做法
                    font.weight: Font.DemiBold    // 稍微加粗一点点（可选）
                    font.letterSpacing: 0.1        // 增加一点点字间距，更透气（可选）
                }
            }
        }
    }

}
