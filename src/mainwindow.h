#ifndef MAINWINDOW_H
#define MAINWINDOW_H

#include <QMainWindow>
#include <QVBoxLayout>
#include <QHBoxLayout>
#include <QGridLayout>
#include <QTabWidget>
#include <QLabel>
#include <QPushButton>
#include <QTextEdit>
#include <QProgressBar>
#include <QStatusBar>
#include <QMenuBar>
#include <QAction>
#include <QFileDialog>
#include <QMessageBox>
#include <QTimer>
#include <QSplitter>
#include <QGroupBox>

// Forward declarations
class VideoProcessor;
class GeoViewer;
class StreamHandler;

class MainWindow : public QMainWindow
{
    Q_OBJECT

public:
    MainWindow(QWidget *parent = nullptr);
    ~MainWindow();

    // Component setters
    void setVideoProcessor(VideoProcessor *processor);
    void setGeoViewer(GeoViewer *viewer);
    void setStreamHandler(StreamHandler *handler);

public slots:
    // File operations
    void openFile();
    void saveFile();
    void exitApplication();
    
    // Demo operations
    void startVideoDemo();
    void startGeoDemo();
    void startStreamDemo();
    void stopAllDemos();
    
    // Status updates
    void updateStatus(const QString &message);
    void updateProgress(int value);

private slots:
    // Internal slots
    void onDemoTimer();
    void onComponentStatusChanged(const QString &component, const QString &status);

private:
    // UI setup methods
    void setupUI();
    void setupMenuBar();
    void setupStatusBar();
    void setupCentralWidget();
    void setupDemoTabs();
    
    // Component integration
    void connectComponents();
    
    // UI components
    QWidget *m_centralWidget;
    QTabWidget *m_tabWidget;
    QSplitter *m_mainSplitter;
    
    // Demo tabs
    QWidget *m_videoTab;
    QWidget *m_geoTab;
    QWidget *m_streamTab;
    QWidget *m_aboutTab;
    
    // Video demo UI
    QLabel *m_videoDisplay;
    QPushButton *m_videoStartButton;
    QPushButton *m_videoStopButton;
    QTextEdit *m_videoLog;
    
    // Geo demo UI
    QLabel *m_geoDisplay;
    QPushButton *m_geoStartButton;
    QPushButton *m_geoStopButton;
    QTextEdit *m_geoLog;
    
    // Stream demo UI
    QLabel *m_streamDisplay;
    QPushButton *m_streamStartButton;
    QPushButton *m_streamStopButton;
    QTextEdit *m_streamLog;
    
    // About tab UI
    QTextEdit *m_aboutText;
    
    // Status and progress
    QStatusBar *m_statusBar;
    QProgressBar *m_progressBar;
    QLabel *m_statusLabel;
    
    // Menu and actions
    QMenuBar *m_menuBar;
    QMenu *m_fileMenu;
    QMenu *m_demoMenu;
    QMenu *m_helpMenu;
    
    QAction *m_openAction;
    QAction *m_saveAction;
    QAction *m_exitAction;
    QAction *m_videoAction;
    QAction *m_geoAction;
    QAction *m_streamAction;
    QAction *m_aboutAction;
    
    // Component references
    VideoProcessor *m_videoProcessor;
    GeoViewer *m_geoViewer;
    StreamHandler *m_streamHandler;
    
    // Demo state
    QTimer *m_demoTimer;
    bool m_videoDemoRunning;
    bool m_geoDemoRunning;
    bool m_streamDemoRunning;
    
    // Platform info
    QString m_platformInfo;
    QString m_libraryInfo;
};

#endif // MAINWINDOW_H
