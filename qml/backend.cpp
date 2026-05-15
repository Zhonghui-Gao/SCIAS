#include "backend.h"
#include <QDebug>
#include <QFile>
#include <QCoreApplication>
#include <QDateTime>
#include <fstream>
#include <thread>
#include <QThread>
#include <QImage>
#include <QElapsedTimer>
#include <opencv2/opencv.hpp>
#include <yaml-cpp/yaml.h>
#include <iomanip>


#define FileDebug 0


// 构造函数的具体实现（如果有初始化工作可以写在这里）
Backend::Backend(QObject *parent) : QObject(parent)
{
    qDebug() << "SCIAS 后台大脑已启动！";
}


// 核心业务函数的具体实现
QString Backend::generateReport()
{
    // 这里未来可以接入你真实的 Python Agent 调用逻辑
    // 或者是复杂的 CSV 读取逻辑

    qDebug() << "正在生成 AI 诊断报告...";

    return QString("====== SCIAS 智慧课堂 AI 诊断报告 ======\n\n"
                   "【状态评级】: 🟡 亚健康 (波动型课堂)\n"
                   "【异常诊断】: 课堂在第 20-25 分钟出现隐性脱轨危机。\n"
                   "【数据证据】: 均值(E) = 0.55，分化指数(CDI)飙升至 1.27。\n"
                   "【AI 建议】: 教师授课手段单一，建议立即发起随堂提问！");
}

QString Backend::testYOLO()
{
    qDebug() << "正在前端界面触发 YOLO 目标检测测试...";
    QString resultText = "====== YOLO 推理测试结果 ======\n\n";

    try {
        //1.实例化YOLO
        YOLO_V11* yoloDetector = new YOLO_V11;
        yoloDetector->classes = {"person"};

        //配置初始化参数
        DL_INIT_PARAM params;
        params.rectConfidenceThreshold = 0.45;
        params.iouThreshold = 0.45;

        params.modelPath = "E:/qtproject/class/CLSNet/model/yolo11n.onnx";
#if FileDebug
        if (!QFile::exists(QString::fromStdString(params.modelPath))) {
            qDebug() << "🚨 严重警告：Qt 底层系统检测到，该路径下确确实实没有文件！";
            qDebug() << "请你去检查物理路径：" << QString::fromStdString(params.modelPath);
            return "模型文件物理路径错误！";
        }
#endif
        params.imgSize = {640, 640};
        params.cudaEnable = false;
        params.modelType = YOLO_DETECT_V11;

        // 3. 创建推理 Session
        char *ret = yoloDetector->CreateSession(params);

        if (ret != nullptr && QString(ret) != "RET_OK") {
            return resultText + "🔴 模型加载失败：" + QString(ret);
        }
        resultText += "🟢 YOLO 模型 session 创建成功！\n";

        //4. 读取测试图片
        QString imgPath = "E:/qtproject/class/CLSNet/model/bus.jpg";
#if FileDebug
        if (!QFile::exists(imgPath)) {
            qDebug() << "🚨 严重警告：Qt 底层系统检测到，该路径下确确实实没有文件！";
            qDebug() << "请你去检查物理路径：" << QString::fromStdString(params.modelPath);
            return "图片文件物理路径错误！";
        }
#endif
        cv::Mat img = cv::imread(imgPath.toStdString());
        if (img.empty()) {
            return resultText + "🔴 失败：找不到测试图片，请检查路径！\n" + imgPath;
        }

        //5. 推理
        std::vector<DL_RESULT> res;
        yoloDetector->RunSession(img, res);
        resultText += "🟢 图像前向推理完成！\n";
        resultText += QString("🟢 画面中共检测到 %1 个目标：\n\n").arg(res.size());

        for (const auto&re : res) {
            // 确保不越界
            QString label = "Unknown";
            if (re.classId >= 0 && re.classId < yoloDetector->classes.size()) {
                label = QString::fromStdString(yoloDetector->classes[re.classId]);
            }

            resultText += QString("- 发现目标: [%1] (置信度: %2)\n")
                          .arg(label)
                          .arg(re.confidence, 0, 'f', 2);

            // ==========================================
            // 在原图上画出检测框和标签
            // ==========================================
            cv::rectangle(img, re.box, cv::Scalar(0, 255, 0), 2);

            // 2. 准备文字内容 (标签 + 置信度)
            std::string text = label.toStdString() + " " + std::to_string(re.confidence).substr(0, 4);

            // 3. 将文字写在框的左上角 (红色，字体大小0.6)
            cv::putText(img, text, cv::Point(re.box.x, re.box.y - 5),
                        cv::FONT_HERSHEY_SIMPLEX, 0.6, cv::Scalar(0, 0, 255), 2);

            // ==========================================
            // 将画好框的图保存，供前端读取
            // ==========================================
            QString resultImgPath = "E:/qtproject/class/CLSNet/model/result.jpg";
            cv::imwrite(resultImgPath.toStdString(), img);

            resultText += "\n🖼️ 结果图已生成！";

        }
        delete yoloDetector;

    } catch (const std::exception& e) {
        resultText += QString("🔴 推理发生异常: %1").arg(e.what());
    } catch (...) {
        resultText += "🔴 发生未知崩溃！";
    }

    return resultText;
}

bool Backend::loadModelFromYaml(QString yamlpath, YOLO_V11 **detector)
{
    try {
        YAML::Node config = YAML::LoadFile(yamlpath.toStdString());
        DL_INIT_PARAM params;
        params.modelPath = config["model_settings"]["model_path"].as<std::string>();
        params.rectConfidenceThreshold = config["model_settings"]["conf_threshold"].as<float>();
        params.iouThreshold = config["model_settings"]["iou_threshold"].as<float>();
        params.cudaEnable = true;

        std::vector<std::string> names;
        YAML::Node classesNode = config["class_names"];
        for (auto it = classesNode.begin(); it != classesNode.end(); it++) {
            names.push_back(it->second.as<std::string>());
        }

        *detector = new YOLO_V11;
        (*detector)->classes = names;
        (*detector)->CreateSession(params);
        return true;
    } catch (const std::exception& e) {
        qDebug() << "加载模型失败: " << e.what();
        return false;
    }
}

bool Backend::initAttendAI()
{
    // 🌟 1. 检查 attendDetector 是否已经存在
    if (attendDetector != nullptr) {
        qDebug() << "Attend ONNX 引擎已在运行，无需重复加载！";
        return true;
    }

    qDebug() << "正在启动考勤专用 AI 引擎...";

    // 🌟 2. 为了防止显存溢出，我们可以选择在这里清理掉行为分析模型 (可选策略)
    // 如果你的显卡显存够大（比如 8G 以上），下面这几行可以注释掉
    if (teacherDetector != nullptr) {
        delete teacherDetector;
        teacherDetector = nullptr;
    }
    if (studentDetector != nullptr) {
        delete studentDetector;
        studentDetector = nullptr;
    }
    isEngineReady = false; // 既然清理了双核，就把它的标志位置为 false

    // 🌟 3. 加载考勤模型
    bool attend_status = loadModelFromYaml("E:/qtproject/class/CLSNet/model/config/attend.yaml", &attendDetector);

    if (attend_status) {
        qDebug() << "✅ Attend ONNX 模型加载完毕！";
        return true;
    }

    return false;
}

bool Backend::initClassroomAI()
{
    if (isEngineReady) {
        qDebug() << "ONNX引擎已在运行，无需重复加载！";
        return true;
    }

    qDebug() << "正在启动智慧课堂双核ONNX 引擎...";

    bool teacher_status = loadModelFromYaml("E:/qtproject/class/CLSNet/model/config/teacher.yaml", &teacherDetector);
    bool student_status = loadModelFromYaml("E:/qtproject/class/CLSNet/model/config/student.yaml", &studentDetector);

    if (teacher_status && student_status) {
        isEngineReady = true;
        qDebug() << "✅ 双模型加载完毕！";
        return true;
    }
    return false;
}

QString Backend::detectBehavior(QString imgPath, int targetMode)
{
    if (!isEngineReady) return "🔴 错误：请先点击初始化 AI 引擎！";

    cv::Mat img = cv::imread(imgPath.toStdString());
    if (img.empty()) return "🔴 错误：读取测试图片失败！";

    std::vector<DL_RESULT> res;
    QString resultText = "====== 智慧课堂实时分析 ======\n\n";

    YOLO_V11* currentDetector = (targetMode == 1) ? teacherDetector : studentDetector;
    cv::Scalar color = (targetMode == 1) ? cv::Scalar(0, 0, 255) : cv::Scalar(255, 0, 0); // 老师红框，学生蓝框

    resultText += (targetMode == 1) ? "🎯 模式：【教师行为分析】\n" :
                  "🎯 模式：【学生状态监测】\n";

    // 执行推理
    currentDetector->RunSession(img, res);

    // 遍历结果并画框
    for (const auto& re : res) {
        QString label = QString::fromStdString(currentDetector->classes[re.classId]);

        // OpenCV 画框与写字
        cv::rectangle(img, re.box, color, 2);
        cv::putText(img, label.toStdString(), cv::Point(re.box.x, re.box.y - 5),
                    cv::FONT_HERSHEY_SIMPLEX, 0.6, color, 2);

        resultText += QString("- 发现目标: [%1] 置信度: %2\n").arg(label).arg(re.confidence, 0, 'f', 2);
    }

    // 保存画好框的图片，供 QML 刷新显示
    QString resultImgPath = "E:/qtproject/class/CLSNet/model/result.jpg";
    cv::imwrite(resultImgPath.toStdString(), img);

    return resultText + "\n✅ 分析完成！";
}

// =========================================================
// 🚀 核心重构：支持断点续播的 processVideo
// =========================================================
QString Backend::processVideo(QString videoPath, int targetMode)
{
    if (!isEngineReady) return "🔴 错误：请先初始化 AI 引擎！";

    if (targetMode == 1) {
        if (isTeacherRunning) return "⚠️ 教师通道已在运行！";
        isTeacherRunning = true;
        stopTeacherRequested = false;
    } else {
        if (isStudentRunning) return "⚠️ 学生通道已在运行！";
        isStudentRunning = true;
        stopStudentRequested = false;
    }

    std::thread([this, videoPath, targetMode]() {
        cv::VideoCapture cap(videoPath.toStdString());
        if (!cap.isOpened()) {
            qDebug() << "🔴 错误：无法打开视频文件！";
            if (targetMode == 1) isTeacherRunning = false;
            else isStudentRunning = false;
            return;
        }

        int frameWidth = cap.get(cv::CAP_PROP_FRAME_WIDTH);
        int frameHeight = cap.get(cv::CAP_PROP_FRAME_HEIGHT);
        double fps = cap.get(cv::CAP_PROP_FPS);
        if (fps <= 0) fps = 30.0;
        int delayMs = 1000 / fps;

        QString modeName = (targetMode == 1) ? "Teacher" : "Student";

        // =========================================================
        // 🌟 核心魔法 1：读取进度书签，瞬间快进！
        // =========================================================
        int startFrame = (targetMode == 1) ? teacherSavedFrame.load() : studentSavedFrame.load();
        int frameCount = startFrame;

        if (startFrame > 0) {
            cap.set(cv::CAP_PROP_POS_FRAMES, startFrame);
            qDebug() << "🔄 [" << modeName << "] 检测到历史进度，跳跃至第" << startFrame << "帧续播！";
        } else {
            qDebug() << "🚀 [" << modeName << "] 开始全新分析任务！";
        }

        // =========================================================
        // 智能分配文件写入模式
        // =========================================================
        // CSV 文件去掉时间戳，固定名字，方便全剧终时画统计图表
        std::string csvPath = QString("E:/qtproject/class/CLSNet/model/Analysis_T%1.csv").arg(modeName).toStdString();
        std::ofstream csvFile;
        if (startFrame > 0) {
            csvFile.open(csvPath, std::ios::app); // 追加模式，保护旧数据
        } else {
            csvFile.open(csvPath); // 新建模式
            csvFile << "Frame,Time(s),Mode,Class_ID,Class_Name,Conf\n";
        }

        // 视频文件保留时间戳，每次暂停都会存下一个安全的“视频切片”
        QString timeStamp = QDateTime::currentDateTime().toString("yyyyMMdd_HHmmss");
        std::string outVideoPath = QString("E:/qtproject/class/CLSNet/model/Output_%1_%2.mp4").arg(modeName).arg(
                                       timeStamp).toStdString();
        cv::VideoWriter writer(outVideoPath, cv::VideoWriter::fourcc('m', 'p', '4', 'v'), fps, cv::Size(frameWidth,
                               frameHeight));

        cv::Mat frame;
        std::vector<DL_RESULT> res;
        YOLO_V11* currentDetector = (targetMode == 1) ? teacherDetector : studentDetector;
        cv::Scalar color = (targetMode == 1) ? cv::Scalar(0, 0, 255) : cv::Scalar(255, 0, 0);

        QElapsedTimer timer;

        while (cap.read(frame)) {
            if (targetMode == 1 && stopTeacherRequested) break;
            if (targetMode == 0 && stopStudentRequested) break;

            timer.start();
            frameCount++;
            double currentTime = frameCount / fps;
            res.clear();

            currentDetector->RunSession(frame, res);

            for (const auto& re : res) {
                QString class_name = QString::fromStdString(currentDetector->classes[re.classId]);

                if (frameCount % 30 == 0) {
                    csvFile << frameCount << "," << std::fixed << std::setprecision(2) << currentTime << ","
                            << modeName.toStdString() << "," << re.classId << ","
                            << class_name.toStdString() << ","
                            << std::fixed << std::setprecision(4) << re.confidence << "\n";

                    //发送信号给qml前端通知
                    emit newLogAdded(
                        QString::number(currentTime, 'f', 1) + "s", // 格式化时间
                        QString::fromStdString(class_name.toStdString()),         // 行为名称
                        QString::number(re.confidence * 100, 'f', 1) + "%" // 百分比置信度
                    );
                }

                int font_face = cv::FONT_HERSHEY_SIMPLEX;
                double font_scale = 0.8;
                int thickness = 2;
                int baseline = 0;

                cv::Size text_size = cv::getTextSize(class_name.toStdString(), font_face, font_scale, thickness, &baseline);
                int text_x = re.box.x;
                int text_y = re.box.y - 8;

                if (text_y - text_size.height < 0) {
                    text_y = re.box.y + text_size.height + 8;
                }

                // 你原版的纯白文字
                cv::putText(frame, class_name.toStdString(), cv::Point(text_x, text_y), font_face, font_scale, cv::Scalar(255, 255,
                            255), thickness, cv::LINE_AA);
                cv::rectangle(frame, re.box, color, 3, cv::LINE_AA);
            }

            writer.write(frame);

            cv::Mat displayFrame;
            cv::resize(frame, displayFrame, cv::Size(960, 540));
            cv::cvtColor(displayFrame, displayFrame, cv::COLOR_BGR2RGB);

            QImage qImg(displayFrame.data, displayFrame.cols, displayFrame.rows, displayFrame.step, QImage::Format_RGB888);

            if (targetMode == 1) {
                emit teacherFrameReady(qImg.copy());
            } else {
                emit studentFrameReady(qImg.copy());
            }

            int elapsed = timer.elapsed();
            int sleepTime = delayMs - elapsed;

            if (sleepTime > 0) {
                QThread::msleep(sleepTime);
            }
        }

        // =========================================================
        // 安全收尾与书签存留
        // =========================================================
        cap.release();
        writer.release();
        csvFile.close();

        if (targetMode == 1) {
            // 如果是被用户点按钮中断的，记下当前跑到第几帧了。如果是自然播完的，清零。
            teacherSavedFrame = stopTeacherRequested ? frameCount : 0;
            isTeacherRunning = false;
            stopTeacherRequested = false;
            qDebug() << "✅ [Teacher] 线程安全结束，进度已保存至第" << teacherSavedFrame.load() << "帧";
        } else {
            studentSavedFrame = stopStudentRequested ? frameCount : 0;
            isStudentRunning = false;
            stopStudentRequested = false;
            qDebug() << "✅ [Student] 线程安全结束，进度已保存至第" << studentSavedFrame.load() << "帧";
        }

    }).detach();

    return "✅ 视频分析引擎已在后台高速启动！";
}

QString Backend::stopVideo(int targetMode)
{
    if (targetMode == 1) { // 停止教师
        if (isTeacherRunning) {
            stopTeacherRequested = true;
            return "🛑 教师分析已发送停止指令...";
        }
    } else if (targetMode == 0) { // 停止学生
        if (isStudentRunning) {
            stopStudentRequested = true;
            return "🛑 学生监控已发送停止指令...";
        }
    }
    return "⚠️ 该通道当前未运行。";
}

void Backend::resetProgress(int targetMode)
{
    if (targetMode == 1) teacherSavedFrame = 0;
    else studentSavedFrame = 0;
}

QString Backend::runAttendance(QString imgPath)
{
    if (attendDetector == nullptr) return "🔴 引擎未就绪";

    cv::Mat img = cv::imread(imgPath.toStdString());
    if (img.empty()) return "🔴 读取照片失败";

    std::vector<DL_RESULT> res;
    // 使用学生模型进行人头/人体检测
    attendDetector->RunSession(img, res);

    int count = res.size(); // 检测到的目标总数
    int expected = 45;      // 假设班级总人数为 45
    int missing = expected - count;

    // 在图上画出所有检测到的学生（考勤确认图）
    for (const auto& re : res) {
        cv::rectangle(img, re.box, cv::Scalar(0, 255, 0), 2);
    }
    cv::imwrite("E:/qtproject/class/CLSNet/model/attend/attendance_result.jpg", img);

    // 返回考勤报告
    return QString("📊 【考勤报告】\n"
                   "━━━━━━━━━━━━━━\n"
                   "📅 时间：%1\n"
                   "👥 实到人数：%2 人\n"
                   "❌ 缺勤人数：%3 人\n"
                   "✅ 状态：%4")
           .arg(QDateTime::currentDateTime().toString("yyyy-MM-dd HH:mm"))
           .arg(count)
           .arg(missing > 0 ? missing : 0)
           .arg(missing <= 0 ? "全员齐至" : "存在缺勤");
}

// =========================================================
// 🐍 跨界调用：使用 QProcess 执行 Python 分析算法
// =========================================================
QString Backend::getAnalysisReport(int targetMode)
{
    qDebug() << "正在唤醒 Python 数据分析引擎...";

    QProcess process;
    // 设置工作目录到你的模型文件夹
    process.setWorkingDirectory("E:/qtproject/class/CLSNet/model");

    // 根据你的环境修改 python 的执行命令（如果用的是虚拟环境，请填入绝对路径，如 "C:/Anaconda3/python.exe"）
    QString pythonCommand = "D:/codeenv/Anaconda3/envs/yolov11/python.exe";
    QStringList params;
    QString scriptName = (targetMode == 1) ? "scias_analyzer_teacher.py" : "scias_analyzer_student.py";
    params << scriptName;

    process.start(pythonCommand, params);

    if (!process.waitForFinished(30000)) {
        return "{\"error\": \" Python 脚本执行超时！\"}";
    }

    QString output = process.readAllStandardOutput();
    QString error = process.readAllStandardError();

    if (!error.isEmpty() && !output.contains("完美收工")) {
        qDebug() << "Python 报错:" << error;
        return "{\"error\": \"算法执行异常。\"}";
    }
    return "{\"status\": \"success\"}";
}

QString Backend::getFullSCIASReport(int targetMode)
{
    QString modeName = (targetMode == 1) ? "teacher" : "student";
    QString jsonPath = QString("E:/qtproject/class/CLSNet/model/result_%1.json").arg(modeName);

    QFile file(jsonPath);
    if (!file.open(QIODevice::ReadOnly)) {
        return "{\"error\": \"分析数据未生成\"}";
    }

    //极速读取 Python 算好的结果，C++ 毫无压力
    return QString::fromUtf8(file.readAll());
}

#include <thread> // 确保顶部包含了 thread 头文件

// =========================================================
// 跨界调用：使用后台线程异步执行 Python 视觉智能体
// =========================================================
void Backend::requestAgentReport(int targetMode)
{
    qDebug() << "正在后台线程启动多模态分析，模式：" << (targetMode == 1 ? "教师端" : "学生端");

    // 🌟 核心魔法：开辟一个独立的后台线程，绝不卡顿主界面！
    std::thread([this, targetMode]() {
        QProcess process;
        process.setWorkingDirectory("E:/qtproject/class/CLSNet/agent");

        QString pythonCommand = "D:/codeenv/Anaconda3/envs/yolov11/python.exe";
        QStringList params;
        params << "call_agent.py" << QString::number(targetMode);

        process.start(pythonCommand, params);

        // 在子线程里死等是完全没问题的，主界面依然丝滑
        if (!process.waitForFinished(45000)) {
            qDebug() << "智能体请求超时！";
            emit agentReportReady("AI 诊断超时！\n1. 请检查网络\n2. 请检查智谱 API Key");
            return;
        }

        QByteArray outputBytes = process.readAllStandardOutput();
        QByteArray errorBytes = process.readAllStandardError();

        QString output = QString::fromUtf8(outputBytes);
        QString error = QString::fromUtf8(errorBytes);

        if (!error.isEmpty() && output.trimmed().isEmpty()) {
            qDebug() << "Python 报错:" << error;
            emit agentReportReady("❌ 智能体分析内部错误:\n" + error.trimmed());
            return;
        }

        qDebug() << "AI 诊断报告生成完毕，正在发回前端！";

        // 核心魔法：通过信号把数据发回给 QML
        emit agentReportReady(output.trimmed());

    }).detach(); // 分离线程，让它自己在后台默默干活
}


Backend::~Backend()
{
    if (teacherDetector) delete teacherDetector;
    if (studentDetector) delete studentDetector;
}
