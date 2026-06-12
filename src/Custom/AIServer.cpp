#include "AIServer.h"
#include <QJsonDocument>
#include <QJsonObject>
#include <QJsonArray>
#include <QDebug>
#include<QNetworkReply>
#include<QNetworkRequest>
#include <QtConcurrent>
#include<SettingsManager.h>
#include<AppSettings.h>
#include "Fact.h"
#include "QGCLoggingCategory.h"
#include <excpt.h>

#ifdef Q_OS_WIN
#include <windows.h>
#endif

QGC_LOGGING_CATEGORY(AIServerLog, "AIServer")
// Trong AIServer.cpp (để ở đầu file)



AIServer::AIServer(QObject *parent) : QThread(parent) {
    qDebug()<<"Khoi tao AIServer";
    
#ifdef Q_OS_WIN
    // Check Windows version - YOLO/ONNX Runtime requires Win11
    bool isWin11 = false;
    HMODULE hNtdll = GetModuleHandleW(L"ntdll.dll");
    if (hNtdll) {
        typedef LONG (WINAPI* RtlGetVersionPtr)(PRTL_OSVERSIONINFOW);
        RtlGetVersionPtr RtlGetVersion = (RtlGetVersionPtr)GetProcAddress(hNtdll, "RtlGetVersion");
        if (RtlGetVersion) {
            RTL_OSVERSIONINFOW osvi = {};
            osvi.dwOSVersionInfoSize = sizeof(osvi);
            if (RtlGetVersion(&osvi) == 0) {
                isWin11 = (osvi.dwMajorVersion > 10) || 
                          (osvi.dwMajorVersion == 10 && osvi.dwBuildNumber >= 22000);
                qCDebug(AIServerLog) << "Windows version detected: Build" << osvi.dwBuildNumber 
                                      << (isWin11 ? "(Win11+)" : "(Win10)");
            }
        }
    }
    
    if (!isWin11) {
        qCWarning(AIServerLog) << "========================================";
        qCWarning(AIServerLog) << "Win10 detected - YOLO/AI features DISABLED";
        qCWarning(AIServerLog) << "ONNX Runtime 1.17.1 requires Windows 11+";
        qCWarning(AIServerLog) << "App will run normally but without AI detection";
        qCWarning(AIServerLog) << "========================================";
        // Do NOT create YOLODetectors - leave m_yolo empty
        // App will continue running without AI
        // return;// ← CHỈ CẦN COMMENT DÒNG NÀY!
    }
#endif
    
    // Initialize 3 YOLODetectors (one per video stream: idx 0, 1, 2)
    // Use pointers to avoid copying ONNX Runtime sessions
    qCDebug(AIServerLog) << "Creating 3 YOLO detectors for video streams...";
    for (int i = 0; i < 3; ++i) {
        m_yolo.append(new YOLOv9Detector());
        qDebug()<<"Khoi tao xong thu";
    }
    
    // udp = new QUdpSocket(this);
    // connect(qApp, &QCoreApplication::aboutToQuit, this, []() {
    //     qDebug() << "QGC about to quit, destroying AI instance...";
    //     YOLOv9Detector::destroyInstance();
    // });

    // if (!udp->bind(QHostAddress::Any, 0,
    //                QUdpSocket::ShareAddress | QUdpSocket::ReuseAddressHint)) {
    //     qDebug() << "UDP bind failed";
    //     return;
    // }

    // connect(udp, &QUdpSocket::readyRead, this, [this]() {
    //     while (udp->hasPendingDatagrams()) {
    //         QByteArray datagram;
    //         datagram.resize(int(udp->pendingDatagramSize()));
    //         udp->readDatagram(datagram.data(), datagram.size());
    //         parseDatagram(datagram);
    //     }
    // });
    // m_manager=new QNetworkAccessManager(this);
    // qDebug() << "UDP listening on port "<<udp->localPort();

    // 2. Load model (chỉ làm 1 lần khi ứng dụng bắt đầu hoặc nhấn nút)
    // if (detector->loadModel("C:/Users/XBStation/Downloads/yolov9-c.onnx")) {
    //     qDebug() << "Model loaded successfully!";

    // } else {
    //     qDebug() << "Failed to load model!";
    // }
    connect(SettingsManager::instance()->appSettings()->modelPath(),&Fact::valueChanged,this,[this](QVariant value){
        QString modelPath = value.toString();
        qDebug() << "AIServer: Model path changed to:" << modelPath;
        
        if (modelPath.isEmpty()) {
            qWarning() << "AIServer: Model path is empty, AI detection disabled";
            // turnOffAIAllVideos();
            turnOffAIVideo(0);
            return;
        }
        
        // Check if YOLO is available (Win11 only)
        if (m_yolo.isEmpty()) {
            qCWarning(AIServerLog) << "AIServer: YOLO not available (Win10 mode) - ignoring model path change";
            return;
        }
        
        // turnOffAIAllVideos();
        turnOffAIVideo(0);
        
        // Wrap DirectML/ONNX init in try-catch
        try {
            bool success = m_yolo[0]->loadModel(modelPath.toStdString());
            if (success) {
                qDebug() << "AIServer: YOLO model loaded successfully";
            } else {
                qCritical() << "AIServer: Failed to load YOLO model (check path and file)";
            }
        } catch (const std::exception& e) {
            qCritical() << "AIServer: Exception loading YOLO model:" << e.what();
        } catch (...) {
            qCritical() << "AIServer: Unknown exception loading YOLO model";
        }
    });
    
    // Load model on first run if modelPath is already set
    QString initialModelPath = SettingsManager::instance()->appSettings()->modelPath()->rawValue().toString();
    if (!initialModelPath.isEmpty() && !m_yolo.isEmpty()) {
        qDebug() << "AIServer: Initial model path from settings:" << initialModelPath;
        QMetaObject::invokeMethod(this, [this, initialModelPath]() {
            qDebug() << "AIServer: Loading initial YOLO model...";
            if (m_yolo.isEmpty()) return;  // Safety check
            try {
                bool success = m_yolo[0]->loadModel(initialModelPath.toStdString());
                if (success) {
                    qDebug() << "AIServer: Initial YOLO model loaded successfully";
                } else {
                    qCritical() << "AIServer: Failed to load initial YOLO model";
                    qCritical() << "AIServer: Check if model file exists at:" << initialModelPath;
                }
            } catch (const std::exception& e) {
                qCritical() << "AIServer: Exception during initial model load:" << e.what();
            } catch (...) {
                qCritical() << "AIServer: Unknown exception during initial model load";
            }
        }, Qt::QueuedConnection);  // Delay until event loop starts
    } else {
        qDebug() << "AIServer: No model path set in settings. AI detection will be disabled until model is configured.";
    }
    connect(SettingsManager::instance()->appSettings()->secondmodelPath(),&Fact::valueChanged,this,[this](QVariant value){
        QString modelPath = value.toString();
        qDebug() << "AIServer: Model path changed to:" << modelPath;

        if (modelPath.isEmpty()) {
            qWarning() << "AIServer: Model path is empty, AI detection disabled";
            // turnOffAIAllVideos();
            turnOffAIVideo(2);
            return;
        }

        // Check if YOLO is available (Win11 only)
        if (m_yolo.isEmpty() || m_yolo.size() < 3) {
            qCWarning(AIServerLog) << "AIServer: YOLO not available (Win10 mode) - ignoring second model path change";
            return;
        }

        // turnOffAIAllVideos();
        turnOffAIVideo(2);

        // Wrap DirectML/ONNX init in try-catch
        try {
            bool success = m_yolo[2]->loadModel(modelPath.toStdString());
            if (success) {
                qDebug() << "AIServer: YOLO model loaded successfully";
            } else {
                qCritical() << "AIServer: Failed to load YOLO model (check path and file)";
            }
        } catch (const std::exception& e) {
            qCritical() << "AIServer: Exception loading YOLO model:" << e.what();
        } catch (...) {
            qCritical() << "AIServer: Unknown exception loading YOLO model";
        }
    });

    // Load model on first run if modelPath is already set
     initialModelPath = SettingsManager::instance()->appSettings()->secondmodelPath()->rawValue().toString();
    if (!initialModelPath.isEmpty() && m_yolo.size() >= 3) {
        qDebug() << "AIServer: Initial model path from settings:" << initialModelPath;
        QMetaObject::invokeMethod(this, [this, initialModelPath]() {
            qDebug() << "AIServer: Loading initial YOLO model...";
            if (m_yolo.size() < 3) return;  // Safety check
            try {
                bool success = m_yolo[2]->loadModel(initialModelPath.toStdString());
                if (success) {
                    qDebug() << "AIServer: Initial YOLO model loaded successfully";
                } else {
                    qCritical() << "AIServer: Failed to load initial YOLO model";
                    qCritical() << "AIServer: Check if model file exists at:" << initialModelPath;
                }
            } catch (const std::exception& e) {
                qCritical() << "AIServer: Exception during initial model load:" << e.what();
            } catch (...) {
                qCritical() << "AIServer: Unknown exception during initial model load";
            }
        }, Qt::QueuedConnection);  // Delay until event loop starts
    } else {
        qDebug() << "AIServer: No model path set in settings. AI detection will be disabled until model is configured.";
    }
}

AIServer::~AIServer() {
    qDebug() << "AIServer: Destructor - cleaning up YOLO detectors";
    // Delete all YOLODetector pointers
    for (YOLOv9Detector* detector : m_yolo) {
        delete detector;
    }
    m_yolo.clear();
}

void AIServer::toggleDetect(const QString &url)
{
    // QUrl qurl("http://127.0.0.1:5000/detect/toggle");
    // QNetworkRequest request(qurl);
    // request.setHeader(QNetworkRequest::ContentTypeHeader,"application/json");
    // QJsonObject body;
    // body["url"]="rtsp://127.0.0.1:8554/live";
    // body["port"]=this->localPort();
    // QByteArray jsonData=QJsonDocument(body).toJson();
    // qDebug()<<"nhan url"<<url;
    // QNetworkReply *reply=m_manager->post(request,jsonData);
    // connect(reply,&QNetworkReply::finished,this,[reply,this](){
    //     if (reply->error()==QNetworkReply::NoError) {
    //         QByteArray bytes=reply->readAll();
    //         QJsonDocument doc=QJsonDocument::fromJson(bytes);
    //         if (doc.isObject()) {
    //             QJsonObject obj=doc.object();
    //             QString status=obj.value("status").toString();
    //             if (status=="started") setIsRunning(true);
    //             else setIsRunning(false);
    //             qDebug()<<"status ai="<<status;
    //         }
    //     } else {
    //         qWarning()<<"Error: "<<reply->errorString();
    //     }
    //     reply->deleteLater();
    // });
}

void AIServer::startServer(int port)
{

}

void AIServer::pushFrame(const QImage &inputImage,int idx)
{
    // Trong hàm pushFrame

    if (!m_isRunning.at(idx)||m_isProcessing.at(idx)) {
        return;
    }

    if (!inputImage.isNull()) {
        qDebug()<<"Da nhan ban pushframe ,idx="<<idx;
        m_isProcessing[idx]=true;
        (void)QtConcurrent::run([this, inputImage,idx](){
            qDebug() <<"Bat dau ne";
            // YOLOv9Detector& detector = YOLOv9Detector::instance();
            qint64 begin = QDateTime::currentMSecsSinceEpoch();
            // Check if YOLO is available (Win11 only)
            if (m_yolo.isEmpty() || idx >= m_yolo.size() || !m_yolo[idx]) {
                // Win10 mode or invalid index - skip AI inference
                return;
            }
            
            auto results = m_yolo[idx]->inference(inputImage);
            // QList<Detection*> detections;
            QVariantList detections; // Dùng danh sách kiểu Variant của Qt
            if (results.has_value()) {
                for (const auto& box : results.value()) {
                    qDebug() << "Detected Class:" << box.index
                             << "Score:" << box.score
                             << "Rect:" << box.rect;
                    // CHÌA KHÓA Ở ĐÂY: Chuyển đối tượng về luồng chính của ứng dụng
                    QVariantMap map;
                    map["index"] = box.index;
                    map["confidence"] = box.score;
                    map["rect"] = box.rect;
                    detections.append(map); // Copy dữ liệu vào list
                }
                qDebug()<<"Moi day xong: "<< QDateTime::currentMSecsSinceEpoch() - begin;
                emit detectionReady(detections,idx);


            }
            qDebug()<<"Ket thuc nhe";
            m_isProcessing[idx]=false;
        });
    }

    // static quint32 frameId = 0;
    // frameId++;

    // // 1️⃣ Encode QImage → JPG
    // QByteArray jpg;
    // QBuffer buffer(&jpg);
    // buffer.open(QIODevice::WriteOnly);
    // image.save(&buffer, "JPG", 75);

    // // 2️⃣ Split packet
    // const int MTU = 1300;
    // int totalPackets = (jpg.size() + MTU - 1) / MTU;

    // for (int i = 0; i < totalPackets; i++) {
    //     QByteArray packet;
    //     packet.resize(sizeof(UdpFrameHeader));

    //     UdpFrameHeader header;
    //     header.frameId = frameId;
    //     header.index   = i;
    //     header.total   = totalPackets;

    //     memcpy(packet.data(), &header, sizeof(header));

    //     int offset = i * MTU;
    //     int len = qMin(MTU, jpg.size() - offset);
    //     packet.append(jpg.mid(offset, len));

    //     udp->writeDatagram(
    //         packet,
    //         QHostAddress(m_aiUrl),
    //         m_aiPort   // port AI python
    //         );
    //     qDebug()<<"da gui image";
    // }
}

void AIServer::parseDatagram(const QByteArray &data) {
    if (data.size() != sizeof(AiResultPacket)) {
        qWarning() << "Invalid packet size:" << data.size();
        return;
    }

    const AiResultPacket *p =
        reinterpret_cast<const AiResultPacket*>(data.constData());

    qDebug() << "Recv"
             << p->classId
             << p->confidence
             << p->cx
             << p->cy
             << p->w
             << p->h;

    Detection *d = new Detection();
    d->setConfidence(p->confidence);
    d->setRect(new Rect(p->cx, p->cy, p->w, p->h));

    // emit detectionReady(d);
}

void AIServer::run()
{
    // while(true) {
    //     if (m_isRunning.at(0)&&!m_isProcessing.at(0)) {
    //         pushFrame()
    //     }
    // }
}
Detection::Detection(QObject *parent) : QObject(parent)
{}

Detection::Detection(const BoundingBox &box, QObject *parent)
{
    qDebug()<<"Contructor rect: "<<box.rect.width()<<","<<box.rect.height();
    this->m_rect=new Rect(box.rect.x(),box.rect.y(),box.rect.width(),box.rect.height(),this);
    this->m_confidence=box.score;
    this->m_label = box.label;  // Use class name from BoundingBox
}

QString Detection::label() const
{
    return m_label;
}

void Detection::setLabel(const QString &newLabel)
{
    if (m_label == newLabel)
        return;
    m_label = newLabel;
    emit labelChanged();
}

float Detection::confidence() const
{
    return m_confidence;
}

void Detection::setConfidence(float newConfidence)
{
    if (qFuzzyCompare(m_confidence, newConfidence))
        return;
    m_confidence = newConfidence;
    emit confidenceChanged();
}



Rect::Rect(QObject *parent) : QObject(parent)
{}

double Rect::x() const
{
    return m_x;
}

void Rect::setX(double newX)
{
    if (qFuzzyCompare(m_x, newX))
        return;
    m_x = newX;
    emit xChanged();
}

double Rect::y() const
{
    return m_y;
}

void Rect::setY(double newY)
{
    if (qFuzzyCompare(m_y, newY))
        return;
    m_y = newY;
    emit yChanged();
}





double Rect::w() const
{
    return m_w;
}

void Rect::setW(double newW)
{
    if (qFuzzyCompare(m_w, newW))
        return;
    m_w = newW;
    emit wChanged();
}

double Rect::h() const
{
    return m_h;
}

void Rect::setH(double newH)
{
    if (qFuzzyCompare(m_h, newH))
        return;
    m_h = newH;
    emit hChanged();
}

Rect *Detection::rect() const
{
    return m_rect;
}

void Detection::setRect(Rect *newRect)
{
    if (m_rect == newRect)
        return;
    m_rect = newRect;
    emit rectChanged();
}

Rect::Rect(double x, double y, double w, double h, QObject *parent) : QObject(parent),
                                                                      m_x(x),
                                                                      m_y(y),
                                                                      m_w(w),
                                                                      m_h(h)
{}

bool AIServer::isRunning(int idx) const
{
    if (m_isRunning.length()<=idx) {
        qDebug()<<"Index out of range ,length="<<m_isRunning.length()<<",idx="<<idx ;
        return false;
    }
    return m_isRunning.at(idx);
}

void AIServer::setIsRunning(int idx,bool newIsRunning)
{
    if (m_isRunning.length()<=idx) {
        qDebug()<<"Index out of range ,length="<<m_isRunning.length()<<",idx="<<idx ;
        return;
    }
    if (m_isRunning.at(idx) == newIsRunning)
        return;
    m_isRunning[idx] = newIsRunning;
    emit isRunningChanged(idx);
}

void AIServer::turnOffAIAllVideos()
{
    for (int i=0;i<m_isRunning.length();i++) {
        setIsRunning(i,0);
        m_isProcessing[i]=0;
    }
}

bool AIServer::isProcessing(int idx)
{
    if (idx>=m_isProcessing.length()) {
        qDebug()<<"Out of bound";
        return false;
    }
    return m_isProcessing[idx];
}

QString AIServer::aiUrl() const
{
    return m_aiUrl;
}

void AIServer::setAiUrl(const QString &newAiUrl)
{
    if (m_aiUrl == newAiUrl)
        return;
    m_aiUrl = newAiUrl;
    emit aiUrlChanged();
}

int AIServer::aiPort() const
{
    return m_aiPort;
}

void AIServer::setAiPort(int newAiPort)
{
    if (m_aiPort == newAiPort)
        return;
    m_aiPort = newAiPort;
    emit aiPortChanged();
}

QVideoSink *AIServer::videoSink() const
{
    return m_videoSink;
}

void AIServer::setVideoSink(QVideoSink *newVideoSink)
{
    if (m_videoSink == newVideoSink)
        return;
    m_videoSink = newVideoSink;
    if(m_videoSink) {
        connect(m_videoSink,&QVideoSink::videoFrameChanged,this,&AIServer::handleFrame);
    }
    emit videoSinkChanged();
}

void AIServer::handleFrame(const QVideoFrame &frame)
{
    qDebug()<<"CO vao day mo";
    // if (!m_isRunning.at()||m_isProcessing) {
    //     return;
    // }
    // QVideoFrame cloneFrame(frame);
    // if(!cloneFrame.map(QVideoFrame::ReadOnly)) return;
    // QImage img=cloneFrame.toImage();
    // cloneFrame.unmap();
    // pushFrame(img);



}
void AIServer::processSample(GstSample* sample,int idx) {
    if (!sample) return;
    qDebug()<<"Bat dau process";
    GstCaps* caps = gst_sample_get_caps(sample);
    GstVideoInfo info;
    
    if (!gst_video_info_from_caps(&info, caps)) {
        qWarning() << "Failed to get video info from caps!";
        return;
    }

    GstBuffer* buffer = gst_sample_get_buffer(sample);
    if (!buffer) {
        qWarning() << "Buffer is NULL!";
        return;
    }
    
    GstVideoFrame frame;

    if (gst_video_frame_map(&frame, &info, buffer, GST_MAP_READ)) {
        int width  = GST_VIDEO_FRAME_WIDTH(&frame);
        int height = GST_VIDEO_FRAME_HEIGHT(&frame);
        GstVideoFormat gst_format = GST_VIDEO_INFO_FORMAT(&info);

        cv::Mat rgbMat;
        
        if (gst_format == GST_VIDEO_FORMAT_NV12) {
            // NV12: Y plane (plane 0) + UV interleaved (plane 1)
            // OpenCV cần data liên tục nên tạo Mat từng plane
            
            uchar* yPlane = (uchar*)GST_VIDEO_FRAME_PLANE_DATA(&frame, 0);
            uchar* uvPlane = (uchar*)GST_VIDEO_FRAME_PLANE_DATA(&frame, 1);
            
            int yStride = GST_VIDEO_FRAME_PLANE_STRIDE(&frame, 0);
            int uvStride = GST_VIDEO_FRAME_PLANE_STRIDE(&frame, 1);
            
            // Tạo cv::Mat cho NV12 (height + height/2 để chứa Y + UV)
            cv::Mat yuvMat(height + height / 2, width, CV_8UC1);
            
            // Copy Y plane
            for (int i = 0; i < height; i++) {
                memcpy(yuvMat.data + i * width, yPlane + i * yStride, width);
            }
            
            // Copy UV plane (interleaved)
            for (int i = 0; i < height / 2; i++) {
                memcpy(yuvMat.data + (height + i) * width, 
                       uvPlane + i * uvStride, 
                       width);
            }
            
            // Convert NV12 to RGB
            cv::cvtColor(yuvMat, rgbMat, cv::COLOR_YUV2RGB_NV12);
            
        } else if (gst_format == GST_VIDEO_FORMAT_RGB) {
            uchar* data = (uchar*)GST_VIDEO_FRAME_PLANE_DATA(&frame, 0);
            int stride = GST_VIDEO_FRAME_PLANE_STRIDE(&frame, 0);
            cv::Mat temp(height, width, CV_8UC3, data, stride);
            rgbMat = temp.clone();
            
        } else if (gst_format == GST_VIDEO_FORMAT_BGR) {
            uchar* data = (uchar*)GST_VIDEO_FRAME_PLANE_DATA(&frame, 0);
            int stride = GST_VIDEO_FRAME_PLANE_STRIDE(&frame, 0);
            cv::Mat bgrMat(height, width, CV_8UC3, data, stride);
            cv::cvtColor(bgrMat, rgbMat, cv::COLOR_BGR2RGB);
            
        } else if (gst_format == GST_VIDEO_FORMAT_I420) {
            // I420: Y plane (plane 0) + U plane (plane 1) + V plane (plane 2)
            // Format phổ biến trên Win10 với glimagesink
            
            uchar* yPlane = (uchar*)GST_VIDEO_FRAME_PLANE_DATA(&frame, 0);
            uchar* uPlane = (uchar*)GST_VIDEO_FRAME_PLANE_DATA(&frame, 1);
            uchar* vPlane = (uchar*)GST_VIDEO_FRAME_PLANE_DATA(&frame, 2);
            
            int yStride = GST_VIDEO_FRAME_PLANE_STRIDE(&frame, 0);
            int uStride = GST_VIDEO_FRAME_PLANE_STRIDE(&frame, 1);
            int vStride = GST_VIDEO_FRAME_PLANE_STRIDE(&frame, 2);
            
            // Tạo cv::Mat cho I420 (height + height/2 để chứa Y + U + V)
            cv::Mat yuvMat(height + height / 2, width, CV_8UC1);
            
            // Copy Y plane (full resolution)
            for (int i = 0; i < height; i++) {
                memcpy(yuvMat.data + i * width, yPlane + i * yStride, width);
            }
            
            // Copy U plane (1/4 resolution, subsampled)
            for (int i = 0; i < height / 2; i++) {
                memcpy(yuvMat.data + (height + i) * width, 
                       uPlane + i * uStride, 
                       width / 2);
            }
            
            // Copy V plane (1/4 resolution, subsampled)
            for (int i = 0; i < height / 2; i++) {
                memcpy(yuvMat.data + (height + i) * width + width / 2, 
                       vPlane + i * vStride, 
                       width / 2);
            }
            
            // Convert I420 to RGB
            cv::cvtColor(yuvMat, rgbMat, cv::COLOR_YUV2RGB_I420);
            
        } else {
            qWarning() << "Unsupported video format:" << GST_VIDEO_FORMAT_INFO_NAME(info.finfo);
            gst_video_frame_unmap(&frame);
            return;
        }
        
        gst_video_frame_unmap(&frame);

        // Convert cv::Mat to QImage
        if (!rgbMat.empty()) {
            QImage qimg(rgbMat.data, rgbMat.cols, rgbMat.rows, 
                        rgbMat.step, QImage::Format_RGB888);
            QImage finalImg = qimg.copy(); // Deep copy vì rgbMat sẽ bị destroy
            
            if (!finalImg.isNull()) {
                this->pushFrame(finalImg, idx);
            }
        }
    } else {
        qWarning() << "FAILED to map video frame!";
    }
}

void AIServer::turnOffAIVideo(int idx)
{
    m_isProcessing[idx]=m_isRunning[idx]=0;
}
