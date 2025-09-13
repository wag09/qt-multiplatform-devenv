#include "mainwindow.h"
#include "videoprocessor.h"
#include "geoviewer.h"
#include "streamhandler.h"

#include <QApplication>
#include <QScreen>
#include <QDateTime>
#include <QStandardPaths>
#include <QLoggingCategory>

Q_LOGGING_CATEGORY(mainwindow, "qt.multiplatform.mainwindow")

MainWindow::MainWindow(QWidget *parent)
    : QMainWindow(parent)
    , m_centralWidget(nullptr)
    , m_tabWidget(nullptr)
    , m_mainSplitter(nullptr)
    , m_videoTab(nullptr)
    , m_geoTab(nullptr)
    , m_streamTab(nullptr)
    , m_aboutTab(nullptr)
    , m_videoDisplay(nullptr)
    , m_videoStartButton(nullptr)
    , m_videoStopButton(nullptr)
    , m_videoLog(nullptr)
    , m_geoDisplay(nullptr)
    , m_geoStartButton(nullptr)
    , m_geoStopButton(nullptr)
    , m_geoLog(nullptr)
    , m_streamDisplay(nullptr)
    , m_streamStartButton(nullptr)
    , m_streamStopButton(nullptr)
    , m_streamLog(nullptr)
    , m_aboutText(nullptr)
    , m_statusBar(nullptr)
    , m_progressBar(nullptr)
    , m_statusLabel(nullptr)
    , m_menuBar(nullptr)
    , m_fileMenu(nullptr)
    , m_demoMenu(nullptr)
    , m_helpMenu(nullptr)
    , m_openAction(nullptr)
    , m_saveAction(nullptr)
    , m_exitAction(nullptr)
    , m_videoAction(nullptr)
    , m_geoAction(nullptr)
    , m_streamAction(nullptr)
    , m_aboutAction(nullptr)
    , m_videoProcessor(nullptr)
    , m_geoViewer(nullptr)
    , m_streamHandler(nullptr)
    , m_demoTimer(nullptr)
    , m_videoDemoRunning(false)
    , m_geoDemoRunning(false)
    , m_streamDemoRunning(false)
{
    qCInfo(mainwindow) << "Initializing MainWindow";
    
    // Set window properties
    setWindowTitle("Qt Multi-Platform Demo Application");
    setMinimumSize(800, 600);
    resize(1200, 800);
    
    // Center window on screen
    QScreen *screen = QApplication::primaryScreen();
    if (screen) {
        QRect screenGeometry = screen->availableGeometry();
        int x = (screenGeometry.width() - width()) / 2;
        int y = (screenGeometry.height() - height()) / 2;
        move(x, y);
    }
    
    // Gather platform and library information
    setupPlatformInfo();
    
    // Setup UI
    setupUI();
    
    // Setup demo timer
    m_demoTimer = new QTimer(this);
    connect(m_demoTimer, &QTimer::timeout, this, &MainWindow::onDemoTimer);
    
    qCInfo(mainwindow) << "MainWindow initialized successfully";
}

MainWindow::~MainWindow()
{
    qCInfo(mainwindow) << "Destroying MainWindow";
    stopAllDemos();
}

void MainWindow::setVideoProcessor(VideoProcessor *processor)
{
    m_videoProcessor = processor;
    if (m_videoProcessor) {
        connect(m_videoProcessor, &VideoProcessor::statusChanged,
                this, &MainWindow::onComponentStatusChanged);
    }
}

void MainWindow::setGeoViewer(GeoViewer *viewer)
{
    m_geoViewer = viewer;
    if (m_geoViewer) {
        connect(m_geoViewer, &GeoViewer::statusChanged,
                this, &MainWindow::onComponentStatusChanged);
    }
}

void MainWindow::setStreamHandler(StreamHandler *handler)
{
    m_streamHandler = handler;
    if (m_streamHandler) {
        connect(m_streamHandler, &StreamHandler::statusChanged,
                this, &MainWindow::onComponentStatusChanged);
    }
}

void MainWindow::setupPlatformInfo()
{
    // Platform information
    m_platformInfo = QString("Platform: %1\n").arg(
#ifdef PLATFORM_LINUX_X64
        "Linux x86_64"
#elif defined(PLATFORM_LINUX_ARM64)
        "Linux ARM64"
#elif defined(PLATFORM_WINDOWS_X64)
        "Windows x86_64"
#else
        "Unknown"
#endif
    );
    
    m_platformInfo += QString("OpenGL: %1\n").arg(
#ifdef OPENGL_DESKTOP
        "Desktop OpenGL"
#elif defined(OPENGL_ES)
        "OpenGL ES 2.0"
#else
        "Unknown"
#endif
    );
    
    m_platformInfo += QString("Toolchain: %1\n").arg(
#ifdef PLATFORM_WINDOWS_X64
        "MinGW/Zig (No MSVC)"
#else
        "Clang/Zig with musl libc"
#endif
    );
    
    // Library information
    m_libraryInfo = QString("Qt Version: %1\n").arg(QT_VERSION_STR);
    m_libraryInfo += "OpenCV: Available\n";
    m_libraryInfo += "GStreamer: Available\n";
    m_libraryInfo += "GDAL: Available\n";
    m_libraryInfo += "LGPL Compliance: Enabled\n";
}

void MainWindow::setupUI()
{
    setupMenuBar();
    setupCentralWidget();
    setupStatusBar();
}

void MainWindow::setupMenuBar()
{
    m_menuBar = menuBar();
    
    // File menu
    m_fileMenu = m_menuBar->addMenu("&File");
    
    m_openAction = new QAction("&Open...", this);
    m_openAction->setShortcut(QKeySequence::Open);
    connect(m_openAction, &QAction::triggered, this, &MainWindow::openFile);
    m_fileMenu->addAction(m_openAction);
    
    m_saveAction = new QAction("&Save...", this);
    m_saveAction->setShortcut(QKeySequence::Save);
    connect(m_saveAction, &QAction::triggered, this, &MainWindow::saveFile);
    m_fileMenu->addAction(m_saveAction);
    
    m_fileMenu->addSeparator();
    
    m_exitAction = new QAction("E&xit", this);
    m_exitAction->setShortcut(QKeySequence::Quit);
    connect(m_exitAction, &QAction::triggered, this, &MainWindow::exitApplication);
    m_fileMenu->addAction(m_exitAction);
    
    // Demo menu
    m_demoMenu = m_menuBar->addMenu("&Demo");
    
    m_videoAction = new QAction("Start &Video Demo", this);
    connect(m_videoAction, &QAction::triggered, this, &MainWindow::startVideoDemo);
    m_demoMenu->addAction(m_videoAction);
    
    m_geoAction = new QAction("Start &Geo Demo", this);
    connect(m_geoAction, &QAction::triggered, this, &MainWindow::startGeoDemo);
    m_demoMenu->addAction(m_geoAction);
    
    m_streamAction = new QAction("Start &Stream Demo", this);
    connect(m_streamAction, &QAction::triggered, this, &MainWindow::startStreamDemo);
    m_demoMenu->addAction(m_streamAction);
    
    m_demoMenu->addSeparator();
    
    QAction *stopAllAction = new QAction("&Stop All Demos", this);
    connect(stopAllAction, &QAction::triggered, this, &MainWindow::stopAllDemos);
    m_demoMenu->addAction(stopAllAction);
    
    // Help menu
    m_helpMenu = m_menuBar->addMenu("&Help");
    
    m_aboutAction = new QAction("&About", this);
    connect(m_aboutAction, &QAction::triggered, [this]() {
        m_tabWidget->setCurrentWidget(m_aboutTab);
    });
    m_helpMenu->addAction(m_aboutAction);
}

void MainWindow::setupCentralWidget()
{
    m_centralWidget = new QWidget;
    setCentralWidget(m_centralWidget);
    
    QVBoxLayout *mainLayout = new QVBoxLayout(m_centralWidget);
    
    // Create main splitter
    m_mainSplitter = new QSplitter(Qt::Horizontal);
    mainLayout->addWidget(m_mainSplitter);
    
    // Setup demo tabs
    setupDemoTabs();
    
    m_mainSplitter->addWidget(m_tabWidget);
    m_mainSplitter->setSizes({800, 400});
}

void MainWindow::setupDemoTabs()
{
    m_tabWidget = new QTabWidget;
    
    // Video demo tab
    m_videoTab = new QWidget;
    QVBoxLayout *videoLayout = new QVBoxLayout(m_videoTab);
    
    QGroupBox *videoControlGroup = new QGroupBox("Video Processing Demo");
    QHBoxLayout *videoControlLayout = new QHBoxLayout(videoControlGroup);
    
    m_videoStartButton = new QPushButton("Start Video Demo");
    m_videoStopButton = new QPushButton("Stop Video Demo");
    m_videoStopButton->setEnabled(false);
    
    connect(m_videoStartButton, &QPushButton::clicked, this, &MainWindow::startVideoDemo);
    connect(m_videoStopButton, &QPushButton::clicked, [this]() {
        m_videoDemoRunning = false;
        m_videoStartButton->setEnabled(true);
        m_videoStopButton->setEnabled(false);
        updateStatus("Video demo stopped");
    });
    
    videoControlLayout->addWidget(m_videoStartButton);
    videoControlLayout->addWidget(m_videoStopButton);
    videoControlLayout->addStretch();
    
    m_videoDisplay = new QLabel("Video display area");
    m_videoDisplay->setMinimumHeight(200);
    m_videoDisplay->setStyleSheet("border: 1px solid gray; background-color: black; color: white;");
    m_videoDisplay->setAlignment(Qt::AlignCenter);
    
    m_videoLog = new QTextEdit;
    m_videoLog->setMaximumHeight(150);
    m_videoLog->setPlainText("OpenCV Video Processing Log:\n");
    
    videoLayout->addWidget(videoControlGroup);
    videoLayout->addWidget(m_videoDisplay);
    videoLayout->addWidget(m_videoLog);
    
    m_tabWidget->addTab(m_videoTab, "Video Processing");
    
    // Geo demo tab
    m_geoTab = new QWidget;
    QVBoxLayout *geoLayout = new QVBoxLayout(m_geoTab);
    
    QGroupBox *geoControlGroup = new QGroupBox("Geospatial Data Demo");
    QHBoxLayout *geoControlLayout = new QHBoxLayout(geoControlGroup);
    
    m_geoStartButton = new QPushButton("Start Geo Demo");
    m_geoStopButton = new QPushButton("Stop Geo Demo");
    m_geoStopButton->setEnabled(false);
    
    connect(m_geoStartButton, &QPushButton::clicked, this, &MainWindow::startGeoDemo);
    connect(m_geoStopButton, &QPushButton::clicked, [this]() {
        m_geoDemoRunning = false;
        m_geoStartButton->setEnabled(true);
        m_geoStopButton->setEnabled(false);
        updateStatus("Geo demo stopped");
    });
    
    geoControlLayout->addWidget(m_geoStartButton);
    geoControlLayout->addWidget(m_geoStopButton);
    geoControlLayout->addStretch();
    
    m_geoDisplay = new QLabel("Geospatial data display area");
    m_geoDisplay->setMinimumHeight(200);
    m_geoDisplay->setStyleSheet("border: 1px solid gray; background-color: darkgreen; color: white;");
    m_geoDisplay->setAlignment(Qt::AlignCenter);
    
    m_geoLog = new QTextEdit;
    m_geoLog->setMaximumHeight(150);
    m_geoLog->setPlainText("GDAL Geospatial Processing Log:\n");
    
    geoLayout->addWidget(geoControlGroup);
    geoLayout->addWidget(m_geoDisplay);
    geoLayout->addWidget(m_geoLog);
    
    m_tabWidget->addTab(m_geoTab, "Geospatial Data");
    
    // Stream demo tab
    m_streamTab = new QWidget;
    QVBoxLayout *streamLayout = new QVBoxLayout(m_streamTab);
    
    QGroupBox *streamControlGroup = new QGroupBox("Media Streaming Demo");
    QHBoxLayout *streamControlLayout = new QHBoxLayout(streamControlGroup);
    
    m_streamStartButton = new QPushButton("Start Stream Demo");
    m_streamStopButton = new QPushButton("Stop Stream Demo");
    m_streamStopButton->setEnabled(false);
    
    connect(m_streamStartButton, &QPushButton::clicked, this, &MainWindow::startStreamDemo);
    connect(m_streamStopButton, &QPushButton::clicked, [this]() {
        m_streamDemoRunning = false;
        m_streamStartButton->setEnabled(true);
        m_streamStopButton->setEnabled(false);
        updateStatus("Stream demo stopped");
    });
    
    streamControlLayout->addWidget(m_streamStartButton);
    streamControlLayout->addWidget(m_streamStopButton);
    streamControlLayout->addStretch();
    
    m_streamDisplay = new QLabel("Media stream display area");
    m_streamDisplay->setMinimumHeight(200);
    m_streamDisplay->setStyleSheet("border: 1px solid gray; background-color: darkblue; color: white;");
    m_streamDisplay->setAlignment(Qt::AlignCenter);
    
    m_streamLog = new QTextEdit;
    m_streamLog->setMaximumHeight(150);
    m_streamLog->setPlainText("GStreamer Media Streaming Log:\n");
    
    streamLayout->addWidget(streamControlGroup);
    streamLayout->addWidget(m_streamDisplay);
    streamLayout->addWidget(m_streamLog);
    
    m_tabWidget->addTab(m_streamTab, "Media Streaming");
    
    // About tab
    m_aboutTab = new QWidget;
    QVBoxLayout *aboutLayout = new QVBoxLayout(m_aboutTab);
    
    m_aboutText = new QTextEdit;
    m_aboutText->setReadOnly(true);
    
    QString aboutContent = QString(
        "<h2>Qt Multi-Platform Demo Application</h2>"
        "<p>This application demonstrates cross-platform development using:</p>"
        "<ul>"
        "<li><b>Qt 5.15</b> - GUI framework with QML support</li>"
        "<li><b>OpenCV</b> - Computer vision and image processing</li>"
        "<li><b>GStreamer</b> - Multimedia framework for streaming</li>"
        "<li><b>GDAL</b> - Geospatial data abstraction library</li>"
        "</ul>"
        "<h3>Platform Information</h3>"
        "<pre>%1</pre>"
        "<h3>Library Information</h3>"
        "<pre>%2</pre>"
        "<h3>Build System</h3>"
        "<p>Built with:</p>"
        "<ul>"
        "<li>CMake build system</li>"
        "<li>Conan package management</li>"
        "<li>Zig/Clang compiler toolchain</li>"
        "<li>Cross-compilation support</li>"
        "<li>LGPL compliance</li>"
        "</ul>"
        "<h3>Development Environment</h3>"
        "<p>Containerized development with WSL2/WSLg support</p>"
    ).arg(m_platformInfo, m_libraryInfo);
    
    m_aboutText->setHtml(aboutContent);
    aboutLayout->addWidget(m_aboutText);
    
    m_tabWidget->addTab(m_aboutTab, "About");
}

void MainWindow::setupStatusBar()
{
    m_statusBar = statusBar();
    
    m_statusLabel = new QLabel("Ready");
    m_statusBar->addWidget(m_statusLabel);
    
    m_progressBar = new QProgressBar;
    m_progressBar->setVisible(false);
    m_statusBar->addPermanentWidget(m_progressBar);
    
    updateStatus("Application initialized");
}

// Slot implementations
void MainWindow::openFile()
{
    QString fileName = QFileDialog::getOpenFileName(this,
        "Open File", QStandardPaths::writableLocation(QStandardPaths::DocumentsLocation));
    
    if (!fileName.isEmpty()) {
        updateStatus(QString("Opened file: %1").arg(fileName));
    }
}

void MainWindow::saveFile()
{
    QString fileName = QFileDialog::getSaveFileName(this,
        "Save File", QStandardPaths::writableLocation(QStandardPaths::DocumentsLocation));
    
    if (!fileName.isEmpty()) {
        updateStatus(QString("Saved file: %1").arg(fileName));
    }
}

void MainWindow::exitApplication()
{
    stopAllDemos();
    QApplication::quit();
}

void MainWindow::startVideoDemo()
{
    if (m_videoDemoRunning) return;
    
    m_videoDemoRunning = true;
    m_videoStartButton->setEnabled(false);
    m_videoStopButton->setEnabled(true);
    
    m_videoLog->append(QString("[%1] Starting OpenCV video processing demo...")
                      .arg(QDateTime::currentDateTime().toString()));
    
    if (m_videoProcessor) {
        m_videoProcessor->startDemo();
    }
    
    m_demoTimer->start(100); // Update every 100ms
    updateStatus("Video demo started");
}

void MainWindow::startGeoDemo()
{
    if (m_geoDemoRunning) return;
    
    m_geoDemoRunning = true;
    m_geoStartButton->setEnabled(false);
    m_geoStopButton->setEnabled(true);
    
    m_geoLog->append(QString("[%1] Starting GDAL geospatial data demo...")
                    .arg(QDateTime::currentDateTime().toString()));
    
    if (m_geoViewer) {
        m_geoViewer->startDemo();
    }
    
    m_demoTimer->start(100);
    updateStatus("Geo demo started");
}

void MainWindow::startStreamDemo()
{
    if (m_streamDemoRunning) return;
    
    m_streamDemoRunning = true;
    m_streamStartButton->setEnabled(false);
    m_streamStopButton->setEnabled(true);
    
    m_streamLog->append(QString("[%1] Starting GStreamer media streaming demo...")
                       .arg(QDateTime::currentDateTime().toString()));
    
    if (m_streamHandler) {
        m_streamHandler->startDemo();
    }
    
    m_demoTimer->start(100);
    updateStatus("Stream demo started");
}

void MainWindow::stopAllDemos()
{
    m_videoDemoRunning = false;
    m_geoDemoRunning = false;
    m_streamDemoRunning = false;
    
    m_videoStartButton->setEnabled(true);
    m_videoStopButton->setEnabled(false);
    m_geoStartButton->setEnabled(true);
    m_geoStopButton->setEnabled(false);
    m_streamStartButton->setEnabled(true);
    m_streamStopButton->setEnabled(false);
    
    if (m_videoProcessor) m_videoProcessor->stopDemo();
    if (m_geoViewer) m_geoViewer->stopDemo();
    if (m_streamHandler) m_streamHandler->stopDemo();
    
    m_demoTimer->stop();
    updateStatus("All demos stopped");
}

void MainWindow::updateStatus(const QString &message)
{
    m_statusLabel->setText(message);
    qCInfo(mainwindow) << "Status:" << message;
}

void MainWindow::updateProgress(int value)
{
    if (value < 0) {
        m_progressBar->setVisible(false);
    } else {
        m_progressBar->setVisible(true);
        m_progressBar->setValue(value);
    }
}

void MainWindow::onDemoTimer()
{
    // Update demo displays with simulated data
    static int counter = 0;
    counter++;
    
    if (m_videoDemoRunning) {
        m_videoDisplay->setText(QString("Video Frame: %1\nOpenCV Processing Active").arg(counter));
        if (counter % 50 == 0) {
            m_videoLog->append(QString("[%1] Processed %2 frames")
                              .arg(QDateTime::currentDateTime().toString("hh:mm:ss"))
                              .arg(counter));
        }
    }
    
    if (m_geoDemoRunning) {
        m_geoDisplay->setText(QString("Geo Data Point: %1\nGDAL Processing Active").arg(counter));
        if (counter % 30 == 0) {
            m_geoLog->append(QString("[%1] Processed %2 geo points")
                            .arg(QDateTime::currentDateTime().toString("hh:mm:ss"))
                            .arg(counter));
        }
    }
    
    if (m_streamDemoRunning) {
        m_streamDisplay->setText(QString("Stream Buffer: %1\nGStreamer Active").arg(counter));
        if (counter % 40 == 0) {
            m_streamLog->append(QString("[%1] Streamed %2 buffers")
                               .arg(QDateTime::currentDateTime().toString("hh:mm:ss"))
                               .arg(counter));
        }
    }
    
    updateProgress(counter % 100);
}

void MainWindow::onComponentStatusChanged(const QString &component, const QString &status)
{
    updateStatus(QString("%1: %2").arg(component, status));
}
