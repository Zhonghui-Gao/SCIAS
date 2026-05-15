import QtQuick
import FluentUI

FluLauncher{
    id: app

    Component.onCompleted: {
        FluApp.init(app)
        FluApp.useSystemAppBar = false
        FluTheme.animationEnabled = true
        FluTheme.nativeText = true

        FluRouter.routes = {
            "/": "qrc:/qt/qml/CLSNet/qml/MainWindow.qml",
            "/a": "qrc:/qt/qml/CLSNet/qml/AnotherWindow.qml",
        }
        FluRouter.navigate("/")
    }
}
