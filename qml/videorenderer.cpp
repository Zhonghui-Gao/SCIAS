#include "VideoRenderer.h"

// 1. 构造函数实现
VideoRenderer::VideoRenderer(QQuickItem *parent) : QQuickPaintedItem(parent)
{
    // 初始化逻辑（目前留空即可）
}

// 2. 接收图像槽函数实现
void VideoRenderer::updateImage(const QImage &image)
{
    m_image = image;
    update(); // 触发 QML 重绘
}

// 3. 真正的绘制逻辑实现
void VideoRenderer::paint(QPainter *painter)
{
    if (!m_image.isNull()) {
        // 等比例缩放图像，适应控件大小，防止画面拉伸变形
        QImage scaled = m_image.scaled(boundingRect().size().toSize(),
                                       Qt::KeepAspectRatio,
                                       Qt::SmoothTransformation);
        // 居中计算
        int x = (boundingRect().width() - scaled.width()) / 2;
        int y = (boundingRect().height() - scaled.height()) / 2;
        painter->drawImage(x, y, scaled);
    } else {
        // 如果没图像，就画个纯黑的背景
        painter->fillRect(boundingRect(), Qt::black);
    }
}
