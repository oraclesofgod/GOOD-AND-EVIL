#pragma once

#include "GoodAndEvil/VehicleInput.h"

#include <algorithm>
#include <cmath>

namespace goodandevil {

struct TwoWheelControlTuning final {
    float steering_scale = 1.0f;
    float high_speed_steering_scale = 0.55f;
    float speed_for_high_speed_scale_kmh = 100.0f;
    float balance_assist = 0.35f;
    float max_assist_lean = 0.25f;

    void Sanitize() noexcept {
        steering_scale = std::clamp(std::isfinite(steering_scale) ? steering_scale : 1.0f, 0.0f, 1.5f);
        high_speed_steering_scale = std::clamp(std::isfinite(high_speed_steering_scale) ? high_speed_steering_scale : 0.55f, 0.0f, 1.5f);
        speed_for_high_speed_scale_kmh = std::clamp(std::isfinite(speed_for_high_speed_scale_kmh) ? speed_for_high_speed_scale_kmh : 100.0f, 1.0f, 250.0f);
        balance_assist = std::clamp(std::isfinite(balance_assist) ? balance_assist : 0.35f, 0.0f, 1.0f);
        max_assist_lean = std::clamp(std::isfinite(max_assist_lean) ? max_assist_lean : 0.25f, 0.0f, 0.75f);
    }
};

struct TwoWheelControlOutput final {
    float steering = 0.0f;
    float throttle = 0.0f;
    float brake = 0.0f;
    float assisted_lean = 0.0f;
};

inline TwoWheelControlOutput EvaluateMotorcycleControl(
    const VehicleInput& raw_input, float speed_kmh,
    TwoWheelControlTuning tuning = {}) noexcept {
    TwoWheelControlOutput output;
    if (raw_input.kind != VehicleKind::Motorcycle) return output;
    VehicleInput input = raw_input;
    input.Sanitize();
    tuning.Sanitize();
    const float speed = std::fabs(std::isfinite(speed_kmh) ? speed_kmh : 0.0f);
    const float alpha = std::clamp(speed / tuning.speed_for_high_speed_scale_kmh, 0.0f, 1.0f);
    const float steering_scale = tuning.steering_scale +
        (tuning.high_speed_steering_scale - tuning.steering_scale) * alpha;
    output.steering = VehicleInput::Axis(input.steer * steering_scale);
    output.throttle = input.throttle;
    output.brake = input.brake;
    output.assisted_lean = std::clamp(
        -output.steering * tuning.balance_assist, -tuning.max_assist_lean, tuning.max_assist_lean);
    return output;
}

inline TwoWheelControlOutput EvaluateBicycleControl(
    const VehicleInput& raw_input, float speed_kmh,
    TwoWheelControlTuning tuning = {}) noexcept {
    TwoWheelControlOutput output;
    if (raw_input.kind != VehicleKind::Bicycle) return output;
    VehicleInput input = raw_input;
    input.Sanitize();
    tuning.Sanitize();
    const float speed = std::fabs(std::isfinite(speed_kmh) ? speed_kmh : 0.0f);
    const float alpha = std::clamp(speed / tuning.speed_for_high_speed_scale_kmh, 0.0f, 1.0f);
    const float steering_scale = tuning.steering_scale +
        (tuning.high_speed_steering_scale - tuning.steering_scale) * alpha;
    output.steering = VehicleInput::Axis(input.steer * steering_scale);
    // Bicycle throttle represents pedal effort. Reverse and handbrake are not
    // supported; ordinary braking remains independent.
    output.throttle = input.throttle;
    output.brake = input.brake;
    output.assisted_lean = std::clamp(
        -output.steering * tuning.balance_assist, -tuning.max_assist_lean, tuning.max_assist_lean);
    return output;
}

} // namespace goodandevil
