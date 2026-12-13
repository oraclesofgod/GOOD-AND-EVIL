#pragma once

#include <algorithm>
#include <cmath>
#include <cstdint>

namespace goodandevil {

enum class VehicleKind : std::uint8_t { Road, Motorcycle, Bicycle, Aircraft, Watercraft };
enum class VehicleAction : std::uint8_t {
    Steer, Pitch, Roll, Yaw, Throttle, Brake, Reverse, Handbrake,
    GearUp, GearDown, CameraLook, CameraReset, RearView, Exit,
    Horn, Lights, IndicatorLeft, IndicatorRight, Count
};

struct VehicleInput final {
    VehicleKind kind = VehicleKind::Road;
    float steer = 0.0f;
    float pitch = 0.0f;
    float roll = 0.0f;
    float yaw = 0.0f;
    float throttle = 0.0f;
    float brake = 0.0f;
    float reverse = 0.0f;
    float handbrake = 0.0f;
    bool gear_up = false;
    bool gear_down = false;
    bool camera_reset = false;
    bool rear_view = false;
    bool exit = false;
    bool horn = false;

    static float Axis(float value) noexcept {
        return std::isfinite(value) ? std::clamp(value, -1.0f, 1.0f) : 0.0f;
    }
    static float Trigger(float value) noexcept {
        return std::isfinite(value) ? std::clamp(value, 0.0f, 1.0f) : 0.0f;
    }

    void Sanitize() noexcept {
        steer = Axis(steer); pitch = Axis(pitch); roll = Axis(roll); yaw = Axis(yaw);
        throttle = Trigger(throttle); brake = Trigger(brake);
        reverse = Trigger(reverse); handbrake = Trigger(handbrake);
    }

    void Neutralize() noexcept {
        const VehicleKind retained_kind = kind;
        *this = VehicleInput{};
        kind = retained_kind;
    }
};

struct VehicleInputCapabilities final {
    bool supports_flight_axes = false;
    bool supports_gears = false;
    bool supports_handbrake = false;
    bool supports_lights = false;
};

inline VehicleInputCapabilities CapabilitiesFor(VehicleKind kind) noexcept {
    switch (kind) {
        case VehicleKind::Road: return {false, true, true, true};
        case VehicleKind::Motorcycle: return {false, false, false, true};
        case VehicleKind::Bicycle: return {false, false, false, false};
        case VehicleKind::Aircraft: return {true, false, false, true};
        case VehicleKind::Watercraft: return {false, false, false, true};
    }
    return {};
}

} // namespace goodandevil
