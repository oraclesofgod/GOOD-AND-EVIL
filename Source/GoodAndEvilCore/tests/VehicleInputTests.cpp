#include "GoodAndEvil/VehicleInput.h"
#include "GoodAndEvil/ControllerMappingProfile.h"

#include <cmath>
#include <cstdlib>
#include <iostream>

using namespace goodandevil;
#define CHECK(x) do { if (!(x)) { std::cerr << "CHECK failed line " << __LINE__ << ": " #x "\n"; return EXIT_FAILURE; } } while (false)
#define NEAR(a,b) (std::fabs((a)-(b)) < 0.0001f)

int main() {
    VehicleInput input;
    input.kind = VehicleKind::Aircraft;
    input.steer = 1.8f; input.pitch = -0.4f; input.roll = NAN;
    input.throttle = 1.4f; input.brake = -0.2f;
    input.Sanitize();
    CHECK(NEAR(input.steer, 1.0f));
    CHECK(NEAR(input.pitch, -0.4f));
    CHECK(NEAR(input.roll, 0.0f));
    CHECK(NEAR(input.throttle, 1.0f));
    CHECK(NEAR(input.brake, 0.0f));
    input.exit = true;
    input.Neutralize();
    CHECK(input.kind == VehicleKind::Aircraft);
    CHECK(NEAR(input.steer, 0.0f) && !input.exit);

    const auto car = CapabilitiesFor(VehicleKind::Road);
    const auto aircraft = CapabilitiesFor(VehicleKind::Aircraft);
    const auto bicycle = CapabilitiesFor(VehicleKind::Bicycle);
    CHECK(car.supports_gears && car.supports_handbrake);
    CHECK(aircraft.supports_flight_axes && !aircraft.supports_gears);
    CHECK(!bicycle.supports_gears && !bicycle.supports_handbrake);

    ControllerMappingProfile profile;
    CHECK(profile.Set(InputDeviceFamily::Gamepad, VehicleAction::Throttle, "RT") == BindingResult::Added);
    CHECK(profile.Set(InputDeviceFamily::Gamepad, VehicleAction::Brake, "RT") == BindingResult::DuplicateKey);
    CHECK(profile.Set(InputDeviceFamily::Gamepad, VehicleAction::Throttle, "R2") == BindingResult::Replaced);
    CHECK(profile.Set(InputDeviceFamily::KeyboardMouse, VehicleAction::Exit, "Escape") == BindingResult::ReservedKey);
    CHECK(profile.Set(InputDeviceFamily::Unknown, VehicleAction::Exit, "X") == BindingResult::InvalidDevice);
    CHECK(profile.Bindings().size() == 1);
    CHECK(profile.Remove(InputDeviceFamily::Gamepad, VehicleAction::Throttle));
    CHECK(profile.Bindings().empty());
    profile.Set(InputDeviceFamily::Gamepad, VehicleAction::Steer, "LeftStickX");
    profile.Reset();
    CHECK(profile.Bindings().empty());

    std::cout << "Vehicle input and mapping profile tests passed\n";
    return EXIT_SUCCESS;
}
