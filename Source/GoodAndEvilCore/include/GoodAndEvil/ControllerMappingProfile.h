#pragma once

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

// Portable profile validation and bounded binary persistence. This is not an
// Unreal player-mappable adapter and does not encrypt or authenticate profiles.
class ControllerMappingProfile final {
public:
    static constexpr std::size_t MaxBindings = 128;
    static constexpr std::size_t MaxKeyLength = 128;
    static constexpr std::size_t MaxSerializedSize = 16384;
    static constexpr std::uint8_t FormatVersion = 1;

    BindingResult Set(InputDeviceFamily device, VehicleAction action,
                      const std::string& physical_key) {
        if (!IsValidDevice(device)) return BindingResult::InvalidDevice;
        if (static_cast<std::size_t>(action) >= static_cast<std::size_t>(VehicleAction::Count))
            return BindingResult::InvalidAction;
        if (physical_key.empty() || physical_key.size() > MaxKeyLength)
            return BindingResult::EmptyKey;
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
        if (bindings_.size() >= MaxBindings) return BindingResult::InvalidAction;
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

    // Format: 4-byte magic, 1-byte version, 2-byte count, then entries
    // (device, action, 2-byte key length, UTF-8 key bytes), all integers LE.
    bool Serialize(std::vector<std::uint8_t>& output) const {
        if (bindings_.size() > MaxBindings) return false;
        std::vector<std::uint8_t> encoded{'G', 'E', 'M', 'P', FormatVersion};
        WriteU16(encoded, static_cast<std::uint16_t>(bindings_.size()));
        for (const auto& binding : bindings_) {
            if (!IsValidDevice(binding.device) ||
                static_cast<std::size_t>(binding.action) >= static_cast<std::size_t>(VehicleAction::Count) ||
                binding.physical_key.empty() || binding.physical_key.size() > MaxKeyLength ||
                IsReserved(binding.physical_key)) return false;
            encoded.push_back(static_cast<std::uint8_t>(binding.device));
            encoded.push_back(static_cast<std::uint8_t>(binding.action));
            WriteU16(encoded, static_cast<std::uint16_t>(binding.physical_key.size()));
            encoded.insert(encoded.end(), binding.physical_key.begin(), binding.physical_key.end());
            if (encoded.size() > MaxSerializedSize) return false;
        }
        output.swap(encoded);
        return true;
    }

    // Decodes into a temporary profile first. Invalid, truncated, duplicate or
    // unsupported data leaves the current profile unchanged.
    bool Deserialize(const std::uint8_t* data, std::size_t size) {
        if (!data || size < 7 || size > MaxSerializedSize) return false;
        if (data[0] != 'G' || data[1] != 'E' || data[2] != 'M' || data[3] != 'P' ||
            data[4] != FormatVersion) return false;

        std::size_t offset = 5;
        std::uint16_t count = 0;
        if (!ReadU16(data, size, offset, count) || count > MaxBindings) return false;

        ControllerMappingProfile decoded;
        for (std::uint16_t i = 0; i < count; ++i) {
            if (offset + 4 > size) return false;
            const auto device = static_cast<InputDeviceFamily>(data[offset++]);
            const auto action = static_cast<VehicleAction>(data[offset++]);
            std::uint16_t key_length = 0;
            if (!ReadU16(data, size, offset, key_length) ||
                key_length == 0 || key_length > MaxKeyLength ||
                offset + key_length > size) return false;
            const std::string key(reinterpret_cast<const char*>(data + offset), key_length);
            offset += key_length;
            const BindingResult result = decoded.Set(device, action, key);
            if (result != BindingResult::Added) return false;
        }
        if (offset != size) return false;
        bindings_.swap(decoded.bindings_);
        return true;
    }

private:
    static bool IsValidDevice(InputDeviceFamily device) noexcept {
        return device == InputDeviceFamily::Touch ||
               device == InputDeviceFamily::KeyboardMouse ||
               device == InputDeviceFamily::Gamepad;
    }

    static bool IsReserved(const std::string& key) noexcept {
        return key == "Escape" || key == "SystemBack" || key == "SystemHome" ||
               key == "Power" || key == "VolumeUp" || key == "VolumeDown";
    }

    static void WriteU16(std::vector<std::uint8_t>& out, std::uint16_t value) {
        out.push_back(static_cast<std::uint8_t>(value & 0xff));
        out.push_back(static_cast<std::uint8_t>((value >> 8) & 0xff));
    }

    static bool ReadU16(const std::uint8_t* data, std::size_t size,
                        std::size_t& offset, std::uint16_t& value) noexcept {
        if (offset + 2 > size) return false;
        value = static_cast<std::uint16_t>(data[offset]) |
                static_cast<std::uint16_t>(data[offset + 1] << 8);
        offset += 2;
        return true;
    }

    std::vector<ControllerBinding> bindings_;
};

} // namespace goodandevil
