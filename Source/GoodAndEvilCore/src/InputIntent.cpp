#include "GoodAndEvil/InputIntent.h"

#include <algorithm>
#include <cmath>

namespace goodandevil {

InputVector2 NormalizeAnalogueIntent(InputVector2 raw, float dead_zone) noexcept {
    if (!std::isfinite(raw.x) || !std::isfinite(raw.y)) {
        return {};
    }

    const float safe_dead_zone = std::clamp(
        std::isfinite(dead_zone) ? dead_zone : 0.0f, 0.0f, 0.99f);
    const float magnitude = std::sqrt(raw.x * raw.x + raw.y * raw.y);
    if (!std::isfinite(magnitude) || magnitude <= safe_dead_zone) {
        return {};
    }

    const float bounded_magnitude = std::min(magnitude, 1.0f);
    const float remapped_magnitude =
        (bounded_magnitude - safe_dead_zone) / (1.0f - safe_dead_zone);
    const float scale = remapped_magnitude / magnitude;
    return {raw.x * scale, raw.y * scale};
}

} // namespace goodandevil
