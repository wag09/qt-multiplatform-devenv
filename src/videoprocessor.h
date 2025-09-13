#ifndef VIDEOPROCESSOR_H
#define VIDEOPROCESSOR_H

#include <QObject>
#include <QTimer>
#include <QLoggingCategory>

// OpenCV includes
#include <opencv2/opencv.hpp>
#include <opencv2/imgproc.hpp>
#include <opencv2/highgui.hpp>

Q_DECLARE_LOGGING_CATEGORY(videoprocessor)

class VideoProcessor : public QObject
{
    Q_OBJECT

public:
    explicit VideoProcessor(QObject *parent = nullptr);
    ~VideoProcessor();

    // Demo control
    void startDemo();
    void stopDemo();
    bool isDemoRunning() const { return m_demoRunning; }

    // OpenCV functionality
    bool initializeCamera(int deviceId = 0);
    void releaseCamera();
    cv::Mat processFrame(const cv::Mat &inputFrame);
    
    // Image processing operations
    cv::Mat applyGaussianBlur(const cv::Mat &image, int kernelSize = 15);
    cv::Mat applyEdgeDetection(const cv::Mat &image);
    cv::Mat applyColorConversion(const cv::Mat &image, int conversionCode = cv::COLOR_BGR2HSV);
    cv::Mat applyMorphology(const cv::Mat &image);

signals:
    void statusChanged(const QString &component, const QString &status);
    void frameProcessed(const cv::Mat &frame);
    void errorOccurred(const QString &error);

private slots:
    void processNextFrame();

private:
    // OpenCV objects
    cv::VideoCapture m_camera;
    cv::Mat m_currentFrame;
    cv::Mat m_processedFrame;
    
    // Demo state
    bool m_demoRunning;
    bool m_cameraInitialized;
    QTimer *m_frameTimer;
    
    // Processing parameters
    int m_frameCount;
    int m_processingMode;
    
    // Helper methods
    void logOpenCVInfo();
    QString matTypeToString(int type);
};

#endif // VIDEOPROCESSOR_H
