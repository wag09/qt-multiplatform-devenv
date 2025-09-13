#include <QApplication>
#include <QQmlApplicationEngine>
#include <QQmlContext>
#include <QDir>
#include <QStandardPaths>
#include <QLoggingCategory>

#include "mainwindow.h"
#include "videoprocessor.h"
#include "geoviewer.h"
#include "streamhandler.h"

// Platform-specific includes
#ifdef PLATFORM_LINUX_X64
    #include <QX11Info>
#elif defined(PLATFORM_WINDOWS_X64)
    #include <windows.h>
#endif

// Logging categories
Q_LOGGING_CATEGORY(main, "qt.multiplatform.main")

int main(int argc, char *argv[])
{
    // Set application attributes before creating QApplication
    QCoreApplication::setAttribute(Qt::AA_EnableHighDpiScaling);
    QCoreApplication::setAttribute(Qt::AA_UseHighDpiPixmaps);
    
#ifdef OPENGL_ES
    // Force OpenGL ES on ARM platforms
    QCoreApplication::setAttribute(Qt::AA_UseOpenGLES);
#elif defined(OPENGL_DESKTOP)
    // Use Desktop OpenGL on x86_64 platforms
    QCoreApplication::setAttribute(Qt::AA_UseDesktopOpenGL);
#endif

    QApplication app(argc, argv);
    
    // Set application metadata
    app.setApplicationName("Qt Multi-Platform Demo");
    app.setApplicationVersion("1.0.0");
    app.setOrganizationName("Development Team");
    app.setOrganizationDomain("example.com");
    
    qCInfo(main) << "Starting Qt Multi-Platform Demo Application";
    qCInfo(main) << "Platform:" << 
#ifdef PLATFORM_LINUX_X64
        "Linux x86_64";
#elif defined(PLATFORM_LINUX_ARM64)
        "Linux ARM64";
#elif defined(PLATFORM_WINDOWS_X64)
        "Windows x86_64";
#else
        "Unknown";
#endif

    qCInfo(main) << "OpenGL Support:" <<
#ifdef OPENGL_DESKTOP
        "Desktop OpenGL";
#elif defined(OPENGL_ES)
        "OpenGL ES 2.0";
#else
        "Unknown";
#endif

    // Platform-specific initialization
#ifdef PLATFORM_WINDOWS_X64
    // Windows-specific setup
    qCInfo(main) << "Windows platform detected - using MinGW toolchain";
#elif defined(PLATFORM_LINUX_X64) || defined(PLATFORM_LINUX_ARM64)
    // Linux-specific setup
    qCInfo(main) << "Linux platform detected - using musl libc";
    
    // Set up X11 display if available
    #ifdef QT_X11_EXTRAS_LIB
    if (QX11Info::isPlatformX11()) {
        qCInfo(main) << "X11 display detected";
    }
    #endif
#endif

    // Initialize core components
    VideoProcessor videoProcessor;
    GeoViewer geoViewer;
    StreamHandler streamHandler;
    
    // Create main window
    MainWindow mainWindow;
    mainWindow.setVideoProcessor(&videoProcessor);
    mainWindow.setGeoViewer(&geoViewer);
    mainWindow.setStreamHandler(&streamHandler);
    
    // Set up QML engine for advanced UI
    QQmlApplicationEngine qmlEngine;
    
    // Register C++ types with QML
    qmlRegisterType<VideoProcessor>("QtMultiPlatform", 1, 0, "VideoProcessor");
    qmlRegisterType<GeoViewer>("QtMultiPlatform", 1, 0, "GeoViewer");
    qmlRegisterType<StreamHandler>("QtMultiPlatform", 1, 0, "StreamHandler");
    
    // Expose C++ objects to QML
    qmlEngine.rootContext()->setContextProperty("videoProcessor", &videoProcessor);
    qmlEngine.rootContext()->setContextProperty("geoViewer", &geoViewer);
    qmlEngine.rootContext()->setContextProperty("streamHandler", &streamHandler);
    qmlEngine.rootContext()->setContextProperty("mainWindow", &mainWindow);
    
    // Set up resource paths
    QString resourcePath = QStandardPaths::locate(QStandardPaths::AppDataLocation, 
                                                  "resources", 
                                                  QStandardPaths::LocateDirectory);
    if (resourcePath.isEmpty()) {
        resourcePath = QDir(QCoreApplication::applicationDirPath()).absoluteFilePath("resources");
    }
    qmlEngine.rootContext()->setContextProperty("resourcePath", resourcePath);
    
    // Load main QML file
    const QUrl qmlUrl(QStringLiteral("qrc:/qml/main.qml"));
    QObject::connect(&qmlEngine, &QQmlApplicationEngine::objectCreated,
                     &app, [qmlUrl](QObject *obj, const QUrl &objUrl) {
        if (!obj && qmlUrl == objUrl) {
            qCCritical(main) << "Failed to load QML file:" << qmlUrl;
            QCoreApplication::exit(-1);
        }
    }, Qt::QueuedConnection);
    
    qmlEngine.load(qmlUrl);
    
    // Show main window
    mainWindow.show();
    
    qCInfo(main) << "Application initialized successfully";
    qCInfo(main) << "Libraries loaded:";
    qCInfo(main) << "  - Qt version:" << QT_VERSION_STR;
    qCInfo(main) << "  - OpenCV integration: Available";
    qCInfo(main) << "  - GStreamer integration: Available";
    qCInfo(main) << "  - GDAL integration: Available";
    
    // Run the application
    int result = app.exec();
    
    qCInfo(main) << "Application exiting with code:" << result;
    return result;
}
