#include <QApplication>
#include <QQmlApplicationEngine>
#include <QQmlContext>
#include <QIcon>
#include "qml/backend.h"
#include "qml/VideoRenderer.h"

int main(int argc, char *argv[])
{
    QApplication app(argc, argv);
    app.setWindowIcon(QIcon(":/images/res/logo/logo.png"));
    //注册自定义组件
    qmlRegisterType<VideoRenderer>("SCIAS.Components", 1, 0, "VideoRenderer");

    QQmlApplicationEngine engine;
    engine.addImportPath("D:/QT/6.7.3/msvc2019_64/qml");

    // 2. 实例化封装类
    Backend sciasBackend;

    //注册给QML当组件
    engine.rootContext()->setContextProperty("backend", &sciasBackend);

    QObject::connect(
        &engine,
        &QQmlApplicationEngine::objectCreationFailed,
        &app,
    []() {
        QCoreApplication::exit(-1);
    },
    Qt::QueuedConnection);
    engine.loadFromModule("CLSNet", "App");

    return app.exec();
}
