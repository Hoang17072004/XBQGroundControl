#ifndef AISERVER_H
#define AISERVER_H
#include<QObject>
#include <QtQml>
#include<QUdpSocket>
#include<QString>
#include<QNetworkAccessManager>
#include "YOLODetector.h"
#include <QVideoSink>
#include <QVideoFrame>
#include <gst/gst.h>
#include <gst/video/video.h>
#include <opencv2/opencv.hpp>
#include <QImage>
#include <QThread>

#pragma pack(push,1)
struct UdpFrameHeader {
    quint32 frameId;
    quint16 index;
    quint16 total;
};
#pragma pack(pop)
#pragma pack(push,1)
struct AiResultPacket {
    quint32 frameId;
    quint8  classId;
    float   confidence;
    float   cx;
    float   cy;
    float   w;
    float   h;
};
#pragma pack(pop)
class Rect: public QObject{
    Q_OBJECT
   public:
    Rect(QObject *parent = nullptr);
    Rect(double x, double y, double w, double h, QObject *parent = nullptr);



    Q_PROPERTY(double x READ x WRITE setX NOTIFY xChanged )
    Q_PROPERTY(double y READ y WRITE setY NOTIFY yChanged )
    Q_PROPERTY(double w READ w WRITE setW NOTIFY wChanged )
    Q_PROPERTY(double h READ h WRITE setH NOTIFY hChanged )

    double x() const;
    void setX(double newX);
    double y() const;
    void setY(double newY);



    double w() const;
    void setW(double newW);

    double h() const;
    void setH(double newH);

   signals:
    void xChanged();
    void yChanged();



    void wChanged();

    void hChanged();

   private:
    double m_x;
    double m_y;

    double m_w;
    double m_h;
};
class Detection:public QObject {
    Q_OBJECT
   public:
    Detection(QObject *parent = nullptr);
    Detection(const BoundingBox &box,QObject *parent=nullptr);

    Q_PROPERTY(QString label READ label WRITE setLabel NOTIFY labelChanged )
    Q_PROPERTY(float confidence READ confidence WRITE setConfidence NOTIFY confidenceChanged)
    Q_PROPERTY(Rect* rect READ rect WRITE setRect NOTIFY rectChanged )
    QString label() const;
    void setLabel(const QString &newLabel);
    float confidence() const;
    void setConfidence(float newConfidence);



    Rect *rect() const;
    void setRect(Rect *newRect);

   signals:
    void labelChanged();
    void confidenceChanged();

    void rectChanged();

   private:
    QString m_label;
    float m_confidence;

    Rect *m_rect = nullptr;
};

class AIServer : public QThread {
    Q_OBJECT
    // QML_ELEMENT
    // QML_SINGLETON
   public:
    explicit AIServer(QObject *parent = nullptr);
    ~AIServer();  // Cleanup YOLO detectors
    Q_INVOKABLE void toggleDetect(const QString &url);
    Q_INVOKABLE void startServer(int port);
    Q_INVOKABLE void pushFrame(const QImage &image,int idx=0);

            // Q_PROPERTY(QList<int> isRunning READ isRunning WRITE setIsRunning NOTIFY isRunningChanged )


    Q_PROPERTY(QString aiUrl READ aiUrl WRITE setAiUrl NOTIFY aiUrlChanged )
    Q_PROPERTY(int aiPort READ aiPort WRITE setAiPort NOTIFY aiPortChanged )
    Q_PROPERTY(QVideoSink* videoSink READ videoSink WRITE setVideoSink NOTIFY videoSinkChanged )
    quint16 localPort() const {
        return udp->localPort();
    }

    Q_INVOKABLE bool isRunning(int idx=0) const;
    Q_INVOKABLE void setIsRunning(int idx,bool newIsRunning);
    Q_INVOKABLE void turnOffAIAllVideos();
    Q_INVOKABLE bool isProcessing(int idx);


    QString aiUrl() const;
    void setAiUrl(const QString &newAiUrl);

    int aiPort() const;
    void setAiPort(int newAiPort);



    QVideoSink *videoSink() const;
    Q_INVOKABLE void setVideoSink(QVideoSink *newVideoSink);
    static AIServer* getInstance(){
        static AIServer* instance=new AIServer();
        return instance;
    }
    AIServer(const AIServer&)=delete;
    void operator=(const AIServer&)=delete;
    void processSample(GstSample* sample,int idx=0);
    void turnOffAIVideo(int idx);

   signals:
    void detectionReady(QVariantList detections,int idx=0);

    void isRunningChanged(int idx=0);

    void aiUrlChanged();

    void aiPortChanged();

    void videoSinkChanged();
   public slots:
    void handleFrame(const QVideoFrame &frame);

   private:
    QUdpSocket *udp;
    void parseDatagram(const QByteArray &data);
    QNetworkAccessManager *m_manager;

            // bool m_isRunning=false;
    QString m_aiUrl;
    int m_aiPort;
    QList<YOLOv9Detector*> m_yolo;  // One YOLODetector pointer per stream (avoids copying ONNX resources)

    QVideoSink *m_videoSink = nullptr;
    // int m_isProcessing=false;
    QList<bool> m_isRunning={0,0,0};
    QList<bool> m_isProcessing={0,0,0};

    QImage _lastimage;
    GstSample* _currentSample;
    QMutex _thread0Mutex;
            // QThread interface
   protected:
    void run();
};

#endif  // AISERVER_H
