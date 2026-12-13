#include "GoodAndEvil/InputDeviceState.h"

namespace goodandevil {

InputDeviceState::InputDeviceState(std::uint64_t switch_hysteresis_ms) noexcept
    : switch_hysteresis_ms_(switch_hysteresis_ms) {}

std::size_t InputDeviceState::Index(InputDeviceFamily family) noexcept {
    return static_cast<std::size_t>(family);
}

void InputDeviceState::ClearPending() noexcept {
    pending_family_ = InputDeviceFamily::Unknown;
    pending_since_ms_ = 0;
    has_pending_ = false;
}

void InputDeviceState::ObserveActivity(InputDeviceFamily family,
                                       std::uint64_t timestamp_ms) noexcept {
    if (suspended_ || family == InputDeviceFamily::Unknown) {
        return;
    }

    connected_[Index(family)] = true;

    if (active_family_ == family) {
        ClearPending();
        return;
    }

    // There is no previous active device to flicker away from on first input.
    if (active_family_ == InputDeviceFamily::Unknown) {
        active_family_ = family;
        ClearPending();
        return;
    }

    if (!has_pending_ || pending_family_ != family) {
        pending_family_ = family;
        pending_since_ms_ = timestamp_ms;
        has_pending_ = true;
        return;
    }

    const std::uint64_t elapsed = timestamp_ms >= pending_since_ms_
        ? timestamp_ms - pending_since_ms_ : 0;
    if (elapsed >= switch_hysteresis_ms_) {
        active_family_ = family;
        ClearPending();
    }
}

void InputDeviceState::SetConnected(InputDeviceFamily family, bool connected) noexcept {
    if (family == InputDeviceFamily::Unknown) {
        return;
    }

    connected_[Index(family)] = connected;
    if (connected) {
        return;
    }

    if (active_family_ == family) {
        active_family_ = InputDeviceFamily::Unknown;
        neutralize_requested_ = true;
    }
    if (has_pending_ && pending_family_ == family) {
        ClearPending();
    }
}

void InputDeviceState::SetSuspended(bool suspended) noexcept {
    if (suspended_ == suspended) {
        return;
    }

    suspended_ = suspended;
    ClearPending();
    if (suspended_) {
        active_family_ = InputDeviceFamily::Unknown;
        neutralize_requested_ = true;
    }
}

bool InputDeviceState::IsConnected(InputDeviceFamily family) const noexcept {
    if (family == InputDeviceFamily::Unknown) {
        return false;
    }
    return connected_[Index(family)];
}

bool InputDeviceState::ConsumeNeutralizeRequest() noexcept {
    const bool requested = neutralize_requested_;
    neutralize_requested_ = false;
    return requested;
}

} // namespace goodandevil
