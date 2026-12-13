#pragma once

#include <algorithm>
#include <cmath>

namespace goodandevil {

struct InputVector2 {
    float x = 0.0f;
    float y = 0.0f;
};

struct InputTuning final {
    float movement_dead_zone = 0.16f;
    float look_dead_zone = 0.12f;
    float look_sensitivity_x = 1.0f;
    float look_sensitivity_y = 1.0f;
    bool invert_look_y = false;

    static InputVector2 ApplyRadialDeadZone(InputVector2 value, float dead_zone) noexcept {
        const float zone = std::clamp(dead_zone, 0.0f, 0.95f);
        const float magnitude = std::sqrt(value.x * value.x + value.y * value.y);
        if (magnitude <= zone || magnitude <= 0.0f) {
            return {};
        }

        const float scaled_magnitude = std::clamp((magnitude - zone) / (1.0f - zone), 0.0f, 1.0f);
        const float scale = scaled_magnitude / magnitude;
        return {value.x * scale, value.y * scale};
    }

    InputVector2 TuneMovement(InputVector2 value) const noexcept {
        return ApplyRadialDeadZone(value, movement_dead_zone);
    }

    InputVector2 TuneLook(InputVector2 value) const noexcept {
        value = ApplyRadialDeadZone(value, look_dead_zone);
        const float x_sensitivity = std::clamp(look_sensitivity_x, 0.1f, 5.0f);
        const float y_sensitivity = std::clamp(look_sensitivity_y, 0.1f, 5.0f);
        return {
            value.x * x_sensitivity,
            value.y * y_sensitivity * (invert_look_y ? -1.0f : 1.0f)
        };
    }
};

} // namespace goodandevil
