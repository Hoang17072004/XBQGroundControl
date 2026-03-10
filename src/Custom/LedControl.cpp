#include "LedControl.h"
#include "QGroundControlQmlGlobal.h"
#include "MultiVehicleManager.h"

#include "QGCApplication.h"

LedControl::LedControl(QObject* parent) : QObject{parent}
{
}

void LedControl::setLed(Vehicle* vehicle, int servo, bool on)
{
    if (!vehicle) return;

    vehicle->sendMavCommand(
        vehicle->defaultComponentId(),
        MAV_CMD_DO_SET_SERVO,
        false,          // ← KHÔNG chờ ACK
        5,              // servo number
        servo,            // PWM
        0, 0, 0, 0, 0
        );

}
