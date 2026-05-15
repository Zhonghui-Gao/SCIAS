#ifndef VIDEORENDERER_H
#define VIDEORENDERER_H

#include <QQuickPaintedItem>
#include <QImage>
#include <QPainter>

class VideoRenderer : public QQuickPaintedItem
{
    Q_OBJECT
public:
    // 明确声明构造函数，Qt 的 QML 注册机制非常依赖这个
    explicit VideoRenderer(QQuickItem *parent = nullptr);

public slots:
    // 接收图像的槽函数
    void updateImage(const QImage &image);

protected:
    // 绘制函数
    void paint(QPainter *painter) override;

private:
    QImage m_image;
};

#endif // VIDEORENDERER_H
