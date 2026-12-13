#include "GoodAndEvil/GestureRecognizer.h"

#include <algorithm>
#include <cmath>

namespace goodandevil {

GestureRecognizer::GestureRecognizer(GestureConfig config)
    : config_(config) {
    config_.tap_max_distance = std::max(0.0f, config_.tap_max_distance);
    config_.drag_start_distance = std::max(0.0f, config_.drag_start_distance);
    config_.swipe_min_distance = std::max(config_.drag_start_distance, config_.swipe_min_distance);
    config_.hold_max_drift = std::max(0.0f, config_.hold_max_drift);
}

bool GestureRecognizer::Begin(std::uint64_t pointer_id, GesturePoint position,
                              std::uint64_t timestamp_ms) {
    PointerState state;
    state.start = position;
    state.current = position;
    state.started_at_ms = timestamp_ms;
    return pointers_.emplace(pointer_id, state).second;
}

GestureEvent GestureRecognizer::Move(std::uint64_t pointer_id, GesturePoint position,
                                     std::uint64_t timestamp_ms) {
    const auto found = pointers_.find(pointer_id);
    if (found == pointers_.end()) {
        return {};
    }

    PointerState& state = found->second;
    state.current = position;

    if (state.holding && Distance(state.start, position) > config_.hold_max_drift) {
        state.holding = false;
        if (Distance(state.start, position) >= config_.drag_start_distance) {
            state.dragging = true;
            return MakeEvent(GestureType::DragStarted, pointer_id, state, timestamp_ms);
        }
        return {};
    }

    if (!state.dragging && !state.holding &&
        Distance(state.start, position) >= config_.drag_start_distance) {
        state.dragging = true;
        return MakeEvent(GestureType::DragStarted, pointer_id, state, timestamp_ms);
    }

    if (state.dragging) {
        return MakeEvent(GestureType::DragUpdated, pointer_id, state, timestamp_ms);
    }
    return {};
}

GestureEvent GestureRecognizer::Update(std::uint64_t pointer_id, std::uint64_t timestamp_ms) {
    const auto found = pointers_.find(pointer_id);
    if (found == pointers_.end()) {
        return {};
    }

    PointerState& state = found->second;
    const std::uint64_t elapsed = timestamp_ms >= state.started_at_ms
        ? timestamp_ms - state.started_at_ms : 0;
    if (!state.dragging && !state.holding &&
        elapsed >= config_.hold_min_duration_ms &&
        Distance(state.start, state.current) <= config_.hold_max_drift) {
        state.holding = true;
        return MakeEvent(GestureType::HoldStarted, pointer_id, state, timestamp_ms);
    }
    return {};
}

GestureEvent GestureRecognizer::End(std::uint64_t pointer_id, GesturePoint position,
                                    std::uint64_t timestamp_ms) {
    const auto found = pointers_.find(pointer_id);
    if (found == pointers_.end()) {
        return {};
    }

    PointerState state = found->second;
    pointers_.erase(found);
    state.current = position;

    if (state.dragging) {
        const std::uint64_t elapsed = timestamp_ms >= state.started_at_ms
            ? timestamp_ms - state.started_at_ms : 0;
        if (Distance(state.start, position) >= config_.swipe_min_distance &&
            elapsed <= config_.swipe_max_duration_ms) {
            return MakeEvent(GestureType::Swipe, pointer_id, state, timestamp_ms);
        }
        return MakeEvent(GestureType::DragEnded, pointer_id, state, timestamp_ms);
    }
    if (state.holding) {
        return MakeEvent(GestureType::HoldEnded, pointer_id, state, timestamp_ms);
    }

    const float distance = Distance(state.start, position);
    const std::uint64_t elapsed = timestamp_ms >= state.started_at_ms
        ? timestamp_ms - state.started_at_ms : 0;
    if (distance >= config_.swipe_min_distance &&
        elapsed <= config_.swipe_max_duration_ms) {
        return MakeEvent(GestureType::Swipe, pointer_id, state, timestamp_ms);
    }
    if (distance <= config_.tap_max_distance &&
        elapsed <= config_.tap_max_duration_ms) {
        return MakeEvent(GestureType::Tap, pointer_id, state, timestamp_ms);
    }
    return {};
}

GestureEvent GestureRecognizer::Cancel(std::uint64_t pointer_id,
                                       std::uint64_t timestamp_ms) {
    const auto found = pointers_.find(pointer_id);
    if (found == pointers_.end()) {
        return {};
    }
    const PointerState state = found->second;
    pointers_.erase(found);
    return MakeEvent(GestureType::Cancelled, pointer_id, state, timestamp_ms);
}

bool GestureRecognizer::IsTracking(std::uint64_t pointer_id) const noexcept {
    return pointers_.find(pointer_id) != pointers_.end();
}

GestureEvent GestureRecognizer::MakeEvent(GestureType type, std::uint64_t pointer_id,
                                          const PointerState& state,
                                          std::uint64_t timestamp_ms) const {
    GestureEvent event;
    event.type = type;
    event.pointer_id = pointer_id;
    event.start = state.start;
    event.current = state.current;
    event.delta = {state.current.x - state.start.x, state.current.y - state.start.y};
    event.duration_ms = timestamp_ms >= state.started_at_ms
        ? timestamp_ms - state.started_at_ms : 0;
    return event;
}

float GestureRecognizer::Distance(GesturePoint a, GesturePoint b) noexcept {
    const float dx = b.x - a.x;
    const float dy = b.y - a.y;
    return std::sqrt(dx * dx + dy * dy);
}

} // namespace goodandevil
