#ifndef YOLODETECTOR_H
#define YOLODETECTOR_H


#include <QImage>
#include <QRect>
#include <vector>
#include <optional>
#include <memory>
struct BoundingBox {
    QRectF rect;
    int index;
    float score;
    QString label;  // Class name (e.g. "person", "car")
};

class YOLOv9Detector {
   public:
    // Hàm lấy instance duy nhất
    // static YOLOv9Detector& instance() {
    //     if (!_instance) {
    //         _instance = new YOLOv9Detector();
    //     }
    //     return *_instance;
    // }
    // // Trong YOLOv9Detector.h
    // static void destroyInstance() {
    //     if (_instance) {
    //         delete _instance; // Sẽ gọi Destructor để dọn dẹp ONNX/GPU
    //         _instance = nullptr;
    //     }
    // }
    //         // Xóa các hàm copy để đảm bảo duy nhất
    // YOLOv9Detector(const YOLOv9Detector&) = delete;
    // YOLOv9Detector& operator=(const YOLOv9Detector&) = delete;


    YOLOv9Detector();
    ~YOLOv9Detector();
    bool loadModel(const std::string& modelPath);
    std::optional<std::vector<BoundingBox>> inference(const QImage& image);
    explicit operator bool() const;

   private:
    struct Private;
    Private* m;


    // static YOLOv9Detector* _instance; // Khai báo con trỏ static
};
#endif // YOLODETECTOR_H
