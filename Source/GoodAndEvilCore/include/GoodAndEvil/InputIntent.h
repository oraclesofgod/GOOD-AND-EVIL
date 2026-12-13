#pragma once

#include <cstdint>

namespace goodandevil {

enum class InputSource : std::uint8_t {
    Touch,
    KeyboardMouse,
    Gamepad
};

enum class GameplayAction : std::uint8_t {
    Jump,
    Interact,
    InteractAlternate,
    Cancel,
    Pause
};

struct InputVector2 {
    float x = 0.0f;
    float y = 0.0f;
};

struct MovementIntent {
    InputSource source = InputSource::Touch;
    InputVector2 value;
};

struct LookIntent {
    InputSource source = InputSource::Touch;
    InputVector2 value;
};

struct ActionIntent {
    InputSource source = InputSource::Touch;
    GameplayAction action = GameplayAction::Jump;
    bool pressed = false;
};

// Converts device-specific analogue values into a bounded semantic intent.
// It does not execute gameplay or choose a world interaction.
InputVector2 NormalizeAnalogueIntent(InputVector2 raw, float dead_zone) noexcept;

} // namespace goodandevil
