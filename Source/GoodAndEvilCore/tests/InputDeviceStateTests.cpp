#include "GoodAndEvil/InputDeviceState.h"

#include <cstdlib>
#include <iostream>

using namespace goodandevil;

#define CHECK(condition) do { if (!(condition)) { std::cerr << "CHECK failed at line " << __LINE__ << ": " #condition "\\n"; return EXIT_FAILURE; } } while (false)

int main() {
    InputDeviceState state(200);

    // First activity selects a family immediately.
    state.ObserveActivity(InputDeviceFamily::Touch, 100);
    CHECK(state.ActiveFamily() == InputDeviceFamily::Touch);
    CHECK(state.IsConnected(InputDeviceFamily::Touch));

    // A one-off controller event cannot flicker the active prompts.
    state.ObserveActivity(InputDeviceFamily::Gamepad, 150);
    CHECK(state.ActiveFamily() == InputDeviceFamily::Touch);
    state.ObserveActivity(InputDeviceFamily::Gamepad, 300);
    CHECK(state.ActiveFamily() == InputDeviceFamily::Gamepad);

    // Disconnecting the active controller requests a one-shot neutralisation.
    state.SetConnected(InputDeviceFamily::Gamepad, false);
    CHECK(state.ActiveFamily() == InputDeviceFamily::Unknown);
    CHECK(state.ConsumeNeutralizeRequest());
    CHECK(!state.ConsumeNeutralizeRequest());

    // Keyboard activity can become active after disconnect.
    state.ObserveActivity(InputDeviceFamily::KeyboardMouse, 400);
    CHECK(state.ActiveFamily() == InputDeviceFamily::KeyboardMouse);

    // App suspension clears the active family and held-input state.
    state.SetSuspended(true);
    CHECK(state.IsSuspended());
    CHECK(state.ActiveFamily() == InputDeviceFamily::Unknown);
    CHECK(state.ConsumeNeutralizeRequest());
    state.ObserveActivity(InputDeviceFamily::Gamepad, 900);
    CHECK(state.ActiveFamily() == InputDeviceFamily::Unknown);

    // Resume does not invent an active device; real activity is required.
    state.SetSuspended(false);
    state.ObserveActivity(InputDeviceFamily::Gamepad, 1000);
    CHECK(state.ActiveFamily() == InputDeviceFamily::Gamepad);

    std::cout << "InputDeviceState tests passed\\n";
    return EXIT_SUCCESS;
}
