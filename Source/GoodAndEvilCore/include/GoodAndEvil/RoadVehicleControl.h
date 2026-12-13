#pragma once

#include "GoodAndEvil/VehicleInput.h"

#include <algorithm>
#include <cmath>

namespace goodandevil {

struct RoadVehicleControlTuning final {
    float low_speed_steering_scale = 1.0f;
    float high_speed_steering_scale = 0.38f;
    float speed_for_high_speed_scale_kmh = 120.0f;
    float reverse_engagement_speed_kmh = 1.0f;

    void Sanitize() noexcept {
        low_speed_steering_scale = std::clamp(
            std::isfinite(low_speed_steering_scale) ? low_speed_steering_scale : 1.0f,
            0.0f, 1.5f);
        high_speed_steering_scale = std::clamp(
            std::isfinite(high_speed_steering_scale) ? high_speed_steering_scale : 0.38f,
            0.0f, 1.5f);
        speed_for_high_speed_scale_kmh = std::clamp(
            std::isfinite(speed_for_high_speed_scale_kmh) ? speed_for_high_speed_scale_kmh : 120.0f,
            1.0f, 400.0f);
        reverse_engagement_speed_kmh = std::clamp(
            std::isfinite(reverse_engagement_speed_kmh) ? reverse_engagement_speed_kmh : 1.0f,
            0.0f, 10.0f);
    }
};

struct RoadVehicleControlOutput final {
    float steering = 0.0f;
    float throttle = 0.0f;
    float brake = 0.0f;
    float reverse = 0.0f;
    float handbrake = 0.0f;
};

inline RoadVehicleControlOutput EvaluateRoadVehicleControl(
    const VehicleInput& raw_input,
    float speed_kmh,
    RoadVehicleControlTuning tuning = {}) noexcept {
    RoadVehicleControlOutput output;
    if (raw_input.kind != VehicleKind::Road) return output;

    VehicleInput input = raw_input;
    input.Sanitize();
    tuning.Sanitize();

    const float speed = std::fabs(std::isfinite(speed_kmh) ? speed_kmh : 0.0f);
    const float speed_alpha = std::clamp(
        speed / tuning.speed_for_high_speed_scale_kmh, 0.0f, 1.0f);
    const float steering_scale = tuning.low_speed_steering_scale +
        (tuning.high_speed_steering_scale - tuning.low_speed_steering_scale) * speed_alpha;

    output.steering = VehicleInput::Axis(input.steer * steering_scale);
    output.throttle = input.throttle;
    output.brake = input.brake;
    output.handbrake = input.handbrake;

    // Reverse is only accepted near a standstill. A moving vehicle must brake
    // first; this prevents a reverse command from abruptly fighting forward motion.
    if (speed <= tuning.reverse_engagement_speed_kmh) {
        output.reverse = input.reverse;
        if (output.reverse > 0.0f) output.throttle = 0.0f;
    }
    return output;
}

} // namespace goodandevil
