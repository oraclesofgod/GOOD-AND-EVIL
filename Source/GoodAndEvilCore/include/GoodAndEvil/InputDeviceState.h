#pragma once

#include <array>
#include <cstddef>
#include <cstdint>

namespace goodandevil {

enum class InputDeviceFamily : std::uint8_t {
    Unknown = 0,
    Touch = 1,
    KeyboardMouse = 2,
    Gamepad = 3
};

// Platform-neutral state machine for active-input presentation and lifecycle.
// The Unreal adapter supplies activity/connection events; this class never
// probes hardware or executes gameplay.
class InputDeviceState final {
public:
    explicit InputDeviceState(std::uint64_t switch_hysteresis_ms = 180) noexcept;

    void ObserveActivity(InputDeviceFamily family, std::uint64_t timestamp_ms) noexcept;
    void SetConnected(InputDeviceFamily family, bool connected) noexcept;
    void SetSuspended(bool suspended) noexcept;

    InputDeviceFamily ActiveFamily() const noexcept { return active_family_; }
    bool IsConnected(InputDeviceFamily family) const noexcept;
    bool IsSuspended() const noexcept { return suspended_; }

    // Returns true once after disconnect/suspend so the platform adapter can
    // zero movement/look values and release any held gameplay actions.
    bool ConsumeNeutralizeRequest() noexcept;

private:
    static std::size_t Index(InputDeviceFamily family) noexcept;
    void ClearPending() noexcept;

    std::array<bool, 4> connected_{{false, false, false, false}};
    InputDeviceFamily active_family_ = InputDeviceFamily::Unknown;
    InputDeviceFamily pending_family_ = InputDeviceFamily::Unknown;
    std::uint64_t pending_since_ms_ = 0;
    std::uint64_t switch_hysteresis_ms_ = 180;
    bool has_pending_ = false;
    bool suspended_ = false;
    bool neutralize_requested_ = false;
};

} // namespace goodandevil
