#include <QGuiApplication>
#include <QQmlApplicationEngine>
#include <QQmlContext>
#include <QQuickWindow>
#include <QQuickStyle>
#include <QFile>
#include <QTimer>
#include <QTextStream>
#include <QProcess>
#include <QStandardPaths>
#include <QDateTime>
#include <QSysInfo>
#include <QFileInfo>
#include <QDir>
#include <QCoreApplication>
#include <QRegularExpression>
#include <QImage>
#include <QDebug>
#include <algorithm>

class SystemInfo : public QObject {
    Q_OBJECT
    Q_PROPERTY(double cpu READ cpu NOTIFY changed)
    Q_PROPERTY(double memory READ memory NOTIFY changed)
    Q_PROPERTY(QString memoryText READ memoryText NOTIFY changed)
    Q_PROPERTY(QString clock READ clock NOTIFY changed)
    Q_PROPERTY(QString network READ network NOTIFY changed)
    Q_PROPERTY(QString kernel READ kernel CONSTANT)
    Q_PROPERTY(QString notice READ notice NOTIFY noticeChanged)
    Q_PROPERTY(bool lucyAvailable READ lucyAvailable CONSTANT)
    Q_PROPERTY(QString lucyStatus READ lucyStatus CONSTANT)
public:
    SystemInfo() { findLucy(); sample(); timer.setInterval(2000); connect(&timer,&QTimer::timeout,this,&SystemInfo::sample); timer.start(); }
    double cpu() const { return cpuValue; }
    double memory() const { return memValue; }
    QString memoryText() const { return memLabel; }
    QString clock() const { return QDateTime::currentDateTime().toString("ddd, dd MMM  HH:mm"); }
    QString network() const { return netLabel; }
    QString kernel() const { return QSysInfo::kernelVersion(); }
    QString notice() const { return message; }
    bool lucyAvailable() const { return !lucyCommand.isEmpty(); }
    QString lucyStatus() const { return lucyAvailable() ? "Lucy available" : "Lucy launcher missing"; }
    Q_INVOKABLE void launch(const QString &app) {
        QString program; QStringList args;
        if (app == "Terminal") program = "xfce4-terminal";
        else if (app == "Files") { program = "xdg-open"; args << QDirHome(); }
        else if (app == "Firefox") program = "firefox";
        else if (app == "Settings") program = "xfce4-settings-manager";
        else if (app == "Network Settings") program = "nm-connection-editor";
        else if (app == "Lucy") {
            if (lucyCommand.isEmpty()) { setNotice("Lucy launcher is not available."); return; }
            program = lucyCommand.first();
            args = lucyCommand.mid(1);
        }
        else { setNotice(app + " is not available in this session."); return; }
        const auto executable = QStandardPaths::findExecutable(program);
        if (executable.isEmpty()) { setNotice(program + " is not installed in this environment."); return; }
        if (!QProcess::startDetached(executable,args)) setNotice("Could not launch " + app);
        else setNotice("Opened " + app);
    }
    Q_INVOKABLE void switchWorkspace(int index) {
        const QString wmctrl = QStandardPaths::findExecutable("wmctrl");
        if (wmctrl.isEmpty()) { setNotice("Workspace switching requires wmctrl."); return; }
        if (index < 0 || index > 3) return;
        if (!QProcess::startDetached(wmctrl, {"-s", QString::number(index)}))
            setNotice("Could not switch workspace.");
    }
    Q_INVOKABLE void quitSession() { QCoreApplication::quit(); }
signals:
    void changed(); void noticeChanged();
private:
    static QString QDirHome() { return QStandardPaths::writableLocation(QStandardPaths::HomeLocation); }
    static QStringList parseCommand(const QString &command) {
        const QStringList parsed = QProcess::splitCommand(command);
        if (parsed.isEmpty()) return {};
        QStringList result = parsed;
        const QString candidate = result.first();
        if (candidate.contains('/')) {
            if (!QFileInfo(candidate).isExecutable()) return {};
        } else {
            const QString resolved = QStandardPaths::findExecutable(candidate);
            if (resolved.isEmpty()) return {};
            result[0] = resolved;
        }
        return result;
    }
    void findLucy() {
        const QString configured = qEnvironmentVariable("SNDE_LUCY_COMMAND");
        if (!configured.isEmpty()) lucyCommand = parseCommand(configured);
        if (!lucyCommand.isEmpty()) return;
        const QString home = QDir::homePath();
        const QStringList candidates = {
            QDir(home).filePath("Snake-Nexus/Lucy/start-lucy.sh"),
            QStandardPaths::findExecutable("snde-lucy"),
            QStandardPaths::findExecutable("lucy")
        };
        for (const QString &candidate : candidates) {
            if (!candidate.isEmpty()) {
                lucyCommand = parseCommand(candidate);
                if (!lucyCommand.isEmpty()) return;
            }
        }
    }
    void setNotice(const QString &s) { message=s; emit noticeChanged(); }
    void sample() {
        QFile stat("/proc/stat");
        if (stat.open(QIODevice::ReadOnly)) {
            const auto parts=QString::fromUtf8(stat.readLine()).simplified().split(' ');
            if(parts.size() >= 9 && parts[0]=="cpu") {
                quint64 total=0; for(int i=1;i<=8;++i) total+=parts[i].toULongLong();
                quint64 idle=parts[4].toULongLong()+parts[5].toULongLong();
                if(lastTotal && total>lastTotal && idle>=lastIdle) {
                    double busy=100.0*(1.0-double(idle-lastIdle)/double(total-lastTotal));
                    cpuValue=std::clamp(busy,0.0,100.0);
                }
                lastTotal=total; lastIdle=idle;
            }
        }
        QFile mem("/proc/meminfo");
        if(mem.open(QIODevice::ReadOnly)) {
            quint64 total=0,avail=0; bool found=false;
            for (;;) {
                const QByteArray raw=mem.readLine(); if(raw.isEmpty()) break;
                auto parts=QString::fromUtf8(raw).simplified().split(' ');
                if(parts.size()<2) continue;
                if(parts[0]=="MemTotal:") total=parts[1].toULongLong();
                if(parts[0]=="MemAvailable:") { avail=parts[1].toULongLong(); found=true; }
            }
            if(total && found && avail<=total) { memValue=100.0*double(total-avail)/double(total); memLabel=QString("%1 / %2 GiB (%3%)").arg(double(total-avail)/1048576.0,0,'f',1).arg(double(total)/1048576.0,0,'f',1).arg(memValue,0,'f',0); }
        }
        QFile net("/proc/net/dev");
        if(net.open(QIODevice::ReadOnly)) {
            quint64 rx=0,tx=0; bool found=false;
            for (;;) {
                const QByteArray raw=net.readLine(); if(raw.isEmpty()) break;
                QString line=QString::fromUtf8(raw); int colon=line.indexOf(':');
                if(colon<0 || line.left(colon).trimmed()=="lo") continue;
                const auto fields=line.mid(colon+1).simplified().split(' ');
                if(fields.size()>=16) { rx+=fields[0].toULongLong(); tx+=fields[8].toULongLong(); found=true; }
            }
            const qint64 now=QDateTime::currentMSecsSinceEpoch();
            if(found && lastTime && now>lastTime && rx>=lastRx && tx>=lastTx) {
                const double dt=double(now-lastTime)/1000.0;
                netLabel=QString("UP %1  DOWN %2 KiB/s").arg(double(tx-lastTx)/dt/1024.0,0,'f',1).arg(double(rx-lastRx)/dt/1024.0,0,'f',1);
            } else netLabel=found?"Sampling network...":"No non-loopback interface";
            lastTime=now; lastRx=rx; lastTx=tx;
        }
        emit changed();
    }
    QTimer timer; double cpuValue=0,memValue=0; quint64 lastTotal=0,lastIdle=0,lastRx=0,lastTx=0; qint64 lastTime=0;
    QString memLabel="Unavailable",netLabel="Unavailable",message="SNDE desktop session";
    QStringList lucyCommand;
};

int main(int argc,char **argv) {
    QGuiApplication app(argc,argv); QQuickStyle::setStyle("Basic");
    app.setApplicationName("Snake Nexus Desktop Environment");
    SystemInfo system; QQmlApplicationEngine engine;
    engine.rootContext()->setContextProperty("systemInfo",&system);
    engine.load(QUrl("qrc:/Main.qml"));
    if(engine.rootObjects().isEmpty()) return 1;
    const QStringList args=app.arguments(); const int shot=args.indexOf("--screenshot");
    if(shot>=0) {
        if(shot+1>=args.size()) return 2;
        auto *window=engine.rootObjects().first()->findChild<QQuickWindow*>("snde-desktop");
        if(!window) return 2;
        const QString path=args[shot+1];
        QTimer::singleShot(3500,&app,[&app,window,path](){ const QImage image=window->grabWindow(); if(image.isNull() || !image.save(path)) { qWarning()<<"Screenshot failed"; app.exit(3); } else { qInfo()<<"Screenshot saved:"<<path; app.exit(0); } });
    }
    return app.exec();
}
#include "main.moc"
