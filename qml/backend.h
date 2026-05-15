#ifndef BACKEND_H
#define BACKEND_H

#include <QObject>
#include <QString>
#include <QProcess>
#include <QDir>
#include <QJsonObject>
#include <QJsonArray>
#include <QJsonDocument>
#include "yolo_infer.h"


class Backend : public QObject
{
    Q_OBJECT

public:
    // 构造函数声明
    explicit Backend(QObject *parent = nullptr);
    ~Backend();

    // 核心业务函数声明（暴露给 QML）
    Q_INVOKABLE QString generateReport();
    Q_INVOKABLE QString testYOLO();

    Q_INVOKABLE bool initClassroomAI();// 1. 初始化引擎
    Q_INVOKABLE QString detectBehavior(QString imgPath, int targetMode);// 2. 单图检测
    Q_INVOKABLE QString processVideo(QString videoPath, int targetMode);// 3. 视频流处理与 CSV 导出
    Q_INVOKABLE QString stopVideo(int targetMode); //4.停止视频检测
    Q_INVOKABLE void resetProgress(int targetMode); //5.重置/视频
    Q_INVOKABLE QString runAttendance(QString imgPath);//6.传入图片路径，返回考勤统计结果字符串
    Q_INVOKABLE bool initAttendAI();// 7. 初始化考勤引擎
    //8.分析数据
    Q_INVOKABLE QString getAnalysisReport(int targetMode);
    Q_INVOKABLE QString getFullSCIASReport(int targetMode);
    //agent调用
    Q_INVOKABLE void requestAgentReport(int targetMode);

private:
    //解析yaml文件
    bool loadModelFromYaml(QString yamlpath, YOLO_V11 **detector);

    YOLO_V11 *teacherDetector = nullptr;
    YOLO_V11 *studentDetector = nullptr;
    YOLO_V11 *attendDetector = nullptr;

    // 引擎就绪状态锁
    bool isEngineReady = false;

    // 彻底分离的原子锁：互不干扰的双通道
    std::atomic<bool> isTeacherRunning{false};
    std::atomic<bool> isStudentRunning{false};
    std::atomic<bool> stopTeacherRequested{false};
    std::atomic<bool> stopStudentRequested{false};

    // 记忆书签（记录上一次播放到了第几帧）
    std::atomic<int> teacherSavedFrame{0};
    std::atomic<int> studentSavedFrame{0};


signals:
    // 解耦：分流输出
    void teacherFrameReady(const QImage &image);
    void studentFrameReady(const QImage &image);

    //日志：时间， 行为名称， 置信度
    void newLogAdded(QString time, QString label, QString conf);

    // 新增：当 AI 诊断完成后，发射这个信号通知 QML
    void agentReportReady(QString report);
};

#endif // BACKEND_H
