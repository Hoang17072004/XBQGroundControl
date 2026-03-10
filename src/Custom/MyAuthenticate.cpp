#include "MyAuthenticate.h"
#include <QFile>
#include <QTextStream>
#include <QStandardPaths>
#include <QDir>
#include <QDebug>
#include <QJsonObject>
#include <QJsonDocument>
#include<AppSettings.h>
#include "QGCCorePlugin.h"
#include "SettingsManager.h"
MyAuthenticate::MyAuthenticate(QObject *parent) : QObject(parent)
{
    m_manager=new QNetworkAccessManager(this);
    initLoad();
    Fact *loginUrl=SettingsManager::instance()->appSettings()->loginUrl();
    m_loginUrl=loginUrl->rawValue().toString();
    Fact *authenticateUrl=SettingsManager::instance()->appSettings()->authenticateUrl();
    m_authenticateUrl=authenticateUrl->rawValue().toString();
    connect(loginUrl,&Fact::rawValueChanged,this,[this,loginUrl]{
        this->m_loginUrl=loginUrl->rawValue().toString();


    });
    connect(authenticateUrl,&Fact::rawValueChanged,this,[this,authenticateUrl]{
        this->m_authenticateUrl=authenticateUrl->rawValue().toString();
    });
}

void MyAuthenticate::login(const QString &username,const QString &password)
{
    if (m_loginUrl.isEmpty()) {
        emit loginFailed("Empty login url");
        return;
    }
    QUrl url(m_loginUrl);
    // "https://hoang.hoanghehe.fun/login"
    QNetworkRequest request(url);
    request.setHeader(QNetworkRequest::ContentTypeHeader,"application/json");
    QJsonObject json;
    setUsername(username);
    json["username"]=username;
    json["password"]=password;

    QNetworkReply *reply=m_manager->post(request,QJsonDocument(json).toJson());
    connect(reply,&QNetworkReply::finished,this,[this,reply]{
        if (reply->error()!=QNetworkReply::NoError){
            emit loginFailed("Login failed ");
            qWarning()<<"Login failed: "<<reply->errorString();
            reply->deleteLater();
            return;
        }
        QByteArray response=reply->readAll();
        QJsonDocument doc=QJsonDocument::fromJson(response);
        if (!doc.isObject()) {
            qWarning()<<"Invalid json";
            reply->deleteLater();
            return;
        }
        QJsonObject obj=doc.object();
        if (!obj.contains("token")) {
            qWarning()<<"No token";
            reply->deleteLater();
            return;
        }
        QString token=obj["token"].toString();
        QString role=obj["role"].toString();
        setToken(token);
        setRole(role);

        m_settings.setValue("auth/token", m_token);
        m_settings.setValue("auth/role", m_role);
        emit loginSuccessfully();

    });
}

QString MyAuthenticate::username() const
{
    return m_username;
}

void MyAuthenticate::setUsername(const QString &newUsername)
{
    if (m_username == newUsername)
        return;
    m_username = newUsername;
    m_settings.setValue("auth/username",m_username);
    emit usernameChanged();
}


QString MyAuthenticate::token() const
{
    return m_token;
}

void MyAuthenticate::setToken(const QString &newToken)
{
    if (m_token == newToken)
        return;
    m_token = newToken;
    emit tokenChanged();
}

QString MyAuthenticate::role() const
{
    return m_role;
}

void MyAuthenticate::setRole(const QString &newRole)
{
    if (m_role == newRole)
        return;
    m_role = newRole;
    emit roleChanged();
}

void MyAuthenticate::initLoad()
{

    QString token = m_settings.value("auth/token").toString();
    QString role  = m_settings.value("auth/role").toString();
    QString username = m_settings.value("auth/username").toString();
    if (token.isEmpty()||role.isEmpty()||username.isEmpty()) {
        // emit loginFailed();
        return;
    }
    setToken(token);
    setRole(role);
    setUsername(username);


}

void MyAuthenticate::authenticate()
{
    if(m_token.isEmpty()||m_username.isEmpty()||m_role.isEmpty()||m_authenticateUrl.isEmpty()) return;
    QUrl url(m_authenticateUrl);
    //"https://hoang.hoanghehe.fun/uav/connect"
    QNetworkRequest request(url);
    request.setRawHeader("Authorization",m_token.toUtf8());
    QNetworkReply *reply=m_manager->get(request);
    connect(reply,&QNetworkReply::finished,this,[this,reply]{
        if (reply->error()!=QNetworkReply::NoError) {
            qWarning()<<"Error: "<<reply->errorString();
            emit loginFailed("Login error");
            reply->deleteLater();
            return;
        }
        int status=reply->attribute(QNetworkRequest::HttpStatusCodeAttribute).toInt();
        if (status==401) {
            emit loginFailed("Token Expired");
            reply->deleteLater();
            return;
        }
        emit loginSuccessfully();
        reply->deleteLater();
    });
}
