#pragma once

#include <cstddef>
#include <cstdint>
#include <unordered_map>

namespace goodandevil {

struct GesturePoint {
    float x = 0.0f;
    float y = 0.0f;
};

enum class GestureType {
    None,
    Tap,
    HoldStarted,
    HoldEnded,
    Swipe,
    DragStarted,
    DragUpdated,
    DragEnded,
    Cancelled
};

struct GestureEvent {
    GestureType type = GestureType::None;
    std::uint64_t pointer_id = 0;
    GesturePoint start;
    GesturePoint current;
    GesturePoint delta;
    std::uint64_t duration_ms = 0;
};

struct GestureConfig {
    float tap_max_distance = 14.0f;
    float drag_start_distance = 10.0f;
    float swipe_min_distance = 48.0f;
    float hold_max_drift = 18.0f;
    std::uint64_t tap_max_duration_ms = 280;
    std::uint64_t hold_min_duration_ms = 420;
    std::uint64_t swipe_max_duration_ms = 700;
};

// Engine-independent recogniser. It classifies intent only; it never executes
// gameplay actions or decides which world interaction is valid.
class GestureRecognizer final {
public:
    explicit GestureRecognizer(GestureConfig config = {});

    bool Begin(std::uint64_t pointer_id, GesturePoint position, std::uint64_t timestamp_ms);
    GestureEvent Move(std::uint64_t pointer_id, GesturePoint position, std::uint64_t timestamp_ms);
    GestureEvent Update(std::uint64_t pointer_id, std::uint64_t timestamp_ms);
    GestureEvent End(std::uint64_t pointer_id, GesturePoint position, std::uint64_t timestamp_ms);
    GestureEvent Cancel(std::uint64_t pointer_id, std::uint64_t timestamp_ms);

    bool IsTracking(std::uint64_t pointer_id) const noexcept;
    std::size_t ActivePointerCount() const noexcept { return pointers_.size(); }

private:
    struct PointerState {
        GesturePoint start;
        GesturePoint current;
        std::uint64_t started_at_ms = 0;
        bool dragging = false;
        bool holding = false;
    };

    GestureEvent MakeEvent(GestureType type, std::uint64_t pointer_id,
                           const PointerState& state, std::uint64_t timestamp_ms) const;
    static float Distance(GesturePoint a, GesturePoint b) noexcept;

    GestureConfig config_;
    std::unordered_map<std::uint64_t, PointerState> pointers_;
};

} // namespace goodandevil
