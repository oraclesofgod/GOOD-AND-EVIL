#pragma once

#include <array>
#include <cstddef>
#include <cstdint>
#include <string>
#include <vector>

#include "GoodAndEvil/InputDeviceState.h"
#include "GoodAndEvil/VehicleInput.h"

namespace goodandevil {

struct ControllerBinding final {
    InputDeviceFamily device = InputDeviceFamily::Unknown;
    VehicleAction action = VehicleAction::Steer;
    std::string physical_key;
};

enum class BindingResult : std::uint8_t {
    Added, Replaced, EmptyKey, InvalidDevice, InvalidAction, ReservedKey, DuplicateKey
};

// In-memory validation model only. Platform adapters must persist profiles and
// apply accepted changes through verified Unreal player-mappable APIs.
class ControllerMappingProfile final {
public:
    BindingResult Set(InputDeviceFamily device, VehicleAction action,
                      const std::string& physical_key) {
        if (device == InputDeviceFamily::Unknown) return BindingResult::InvalidDevice;
        if (static_cast<std::size_t>(action) >= static_cast<std::size_t>(VehicleAction::Count))
            return BindingResult::InvalidAction;
        if (physical_key.empty()) return BindingResult::EmptyKey;
        if (IsReserved(physical_key)) return BindingResult::ReservedKey;

        for (const auto& binding : bindings_) {
            if (binding.device == device && binding.physical_key == physical_key &&
                binding.action != action) return BindingResult::DuplicateKey;
        }
        for (auto& binding : bindings_) {
            if (binding.device == device && binding.action == action) {
                binding.physical_key = physical_key;
                return BindingResult::Replaced;
            }
        }
        bindings_.push_back({device, action, physical_key});
        return BindingResult::Added;
    }

    bool Remove(InputDeviceFamily device, VehicleAction action) {
        for (auto it = bindings_.begin(); it != bindings_.end(); ++it) {
            if (it->device == device && it->action == action) {
                bindings_.erase(it);
                return true;
            }
        }
        return false;
    }

    const std::vector<ControllerBinding>& Bindings() const noexcept { return bindings_; }
    void Reset() { bindings_.clear(); }

private:
    static bool IsReserved(const std::string& key) noexcept {
        return key == "Escape" || key == "SystemBack" || key == "SystemHome" ||
               key == "Power" || key == "VolumeUp" || key == "VolumeDown";
    }
    std::vector<ControllerBinding> bindings_;
};

} // namespace goodandevil
