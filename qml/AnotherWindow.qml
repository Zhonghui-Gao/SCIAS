import QtQuick
import FluentUI

FluWindow {
    width: 640
    height: 480
    visible: true
    title: qsTr("AnotherWindow")

    launchMode: FluWindowType.SingleInstance

    FluButton{
        text: "default"
        onClicked: text = "change"
    }

    FluButton{
        text: "jump"
        anchors.centerIn: parent
        onClicked: {
            FluRouter.navigate("/")
        }
    }
}
