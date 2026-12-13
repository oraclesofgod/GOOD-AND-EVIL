#pragma once

#include "GoodAndEvil/VehicleInput.h"

#include <algorithm>
#include <cmath>

namespace goodandevil {

struct AircraftControlTuning final {
    float pitch_sensitivity = 1.0f;
    float roll_sensitivity = 1.0f;
    float yaw_sensitivity = 0.65f;
    float throttle_sensitivity = 1.0f;
    float stability_assist = 0.15f;

    void Sanitize() noexcept {
        pitch_sensitivity = std::clamp(std::isfinite(pitch_sensitivity) ? pitch_sensitivity : 1.0f, 0.0f, 2.0f);
        roll_sensitivity = std::clamp(std::isfinite(roll_sensitivity) ? roll_sensitivity : 1.0f, 0.0f, 2.0f);
        yaw_sensitivity = std::clamp(std::isfinite(yaw_sensitivity) ? yaw_sensitivity : 0.65f, 0.0f, 2.0f);
        throttle_sensitivity = std::clamp(std::isfinite(throttle_sensitivity) ? throttle_sensitivity : 1.0f, 0.0f, 2.0f);
        stability_assist = std::clamp(std::isfinite(stability_assist) ? stability_assist : 0.15f, 0.0f, 1.0f);
    }
};

struct AircraftControlOutput final {
    float pitch = 0.0f;
    float roll = 0.0f;
    float yaw = 0.0f;
    float throttle = 0.0f;
    float brake = 0.0f;
};

inline AircraftControlOutput EvaluateAircraftControl(
    const VehicleInput& raw_input, AircraftControlTuning tuning = {}) noexcept {
    AircraftControlOutput output;
    if (raw_input.kind != VehicleKind::Aircraft) return output;
    VehicleInput input = raw_input;
    input.Sanitize();
    tuning.Sanitize();
    output.pitch = VehicleInput::Axis(input.pitch * tuning.pitch_sensitivity);
    output.roll = VehicleInput::Axis(input.roll * tuning.roll_sensitivity);
    output.yaw = VehicleInput::Axis(input.yaw * tuning.yaw_sensitivity);
    output.throttle = VehicleInput::Trigger(input.throttle * tuning.throttle_sensitivity);
    output.brake = input.brake;
    // Stability assist gently damps control authority near neutral; it never
    // invents an axis command or substitutes for actual flight dynamics.
    const float damping = 1.0f - tuning.stability_assist * 0.25f;
    output.pitch *= damping;
    output.roll *= damping;
    output.yaw *= damping;
    return output;
}

} // namespace goodandevil
