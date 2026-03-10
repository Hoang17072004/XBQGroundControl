#ifndef LEDCONTROL_H
#define LEDCONTROL_H

#include <QObject>
#include <QQmlEngine>
#include "Vehicle.h"

class LedControl : public QObject
{
    Q_OBJECT
    QML_ELEMENT
    QML_SINGLETON
   public:
    explicit LedControl(QObject* parent = nullptr);
    Q_INVOKABLE void setLed(Vehicle* vehicle, int servo, bool on);

   signals:
};

#endif  // LEDCONTROL_H
