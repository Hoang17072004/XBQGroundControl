#pragma once
#include<QObject>
#include <QtQml>
#include<QString>
#include<QSettings>
#include<QNetworkAccessManager>
class MyAuthenticate:public QObject{
    Q_OBJECT
    QML_ELEMENT
    QML_SINGLETON

   public:
    Q_PROPERTY(QString username READ username WRITE setUsername NOTIFY usernameChanged )
    Q_PROPERTY(QString token READ token WRITE setToken NOTIFY tokenChanged )
    Q_PROPERTY(QString role READ role WRITE setRole NOTIFY roleChanged )

    explicit MyAuthenticate(QObject *parent = nullptr);
    Q_INVOKABLE void login(const QString &username,const QString &password);



    QString username() const;
    void setUsername(const QString &newUsername);

    QString token() const;
    void setToken(const QString &newToken);

    QString role() const;
    void setRole(const QString &newRole);
    void initLoad();
    Q_INVOKABLE void authenticate();

   signals:
    void usernameChanged();
    void tokenChanged();

    void roleChanged();
    void loginSuccessfully();
    void loginFailed(const QString &message="");

   private:
    QString m_username;
    QNetworkAccessManager *m_manager;
    QString m_loginUrl;
    QString m_authenticateUrl;

    QString m_token;
    QString m_role;
    QSettings m_settings;

};
