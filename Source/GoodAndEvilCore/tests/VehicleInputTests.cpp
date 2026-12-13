#include "GoodAndEvil/VehicleInput.h"
#include "GoodAndEvil/RoadVehicleControl.h"
#include "GoodAndEvil/TwoWheelVehicleControl.h"
#include "GoodAndEvil/AircraftControl.h"
#include "GoodAndEvil/ControllerMappingProfile.h"
#include "GoodAndEvil/VehicleSession.h"

#include <cmath>
#include <cstdlib>
#include <iostream>
#include <vector>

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

    // First road-vehicle control adapter: speed-sensitive steering and safe reverse.
    VehicleInput car_input;
    car_input.kind = VehicleKind::Road;
    car_input.steer = 1.0f;
    car_input.throttle = 0.75f;
    car_input.brake = 0.25f;
    car_input.reverse = 1.0f;
    car_input.handbrake = 0.5f;
    const auto low_speed = EvaluateRoadVehicleControl(car_input, 0.0f);
    const auto high_speed = EvaluateRoadVehicleControl(car_input, 120.0f);
    CHECK(NEAR(low_speed.steering, 1.0f));
    CHECK(NEAR(high_speed.steering, 0.38f));
    CHECK(NEAR(low_speed.throttle, 0.0f));
    CHECK(NEAR(low_speed.reverse, 1.0f));
    CHECK(NEAR(high_speed.throttle, 0.75f));
    CHECK(NEAR(high_speed.reverse, 0.0f));
    CHECK(NEAR(high_speed.brake, 0.25f));
    CHECK(NEAR(high_speed.handbrake, 0.5f));

    car_input.kind = VehicleKind::Aircraft;
    const auto wrong_vehicle = EvaluateRoadVehicleControl(car_input, 0.0f);
    CHECK(NEAR(wrong_vehicle.throttle, 0.0f) && NEAR(wrong_vehicle.steering, 0.0f));

    car_input.kind = VehicleKind::Road;
    RoadVehicleControlTuning safe_tuning;
    safe_tuning.low_speed_steering_scale = NAN;
    safe_tuning.high_speed_steering_scale = 3.0f;
    safe_tuning.speed_for_high_speed_scale_kmh = 0.0f;
    const auto safe_output = EvaluateRoadVehicleControl(car_input, NAN, safe_tuning);
    CHECK(NEAR(safe_output.steering, 1.0f));

    // Motorcycle and bicycle adapters keep throttle/brake independent,
    // reduce steering response at speed and bound optional balance assistance.
    VehicleInput motorcycle_input;
    motorcycle_input.kind = VehicleKind::Motorcycle;
    motorcycle_input.steer = 0.8f;
    motorcycle_input.throttle = 0.6f;
    motorcycle_input.brake = 0.2f;
    const auto motorcycle_slow = EvaluateMotorcycleControl(motorcycle_input, 0.0f);
    const auto motorcycle_fast = EvaluateMotorcycleControl(motorcycle_input, 100.0f);
    CHECK(NEAR(motorcycle_slow.steering, 0.8f));
    CHECK(NEAR(motorcycle_fast.steering, 0.44f));
    CHECK(NEAR(motorcycle_slow.throttle, 0.6f));
    CHECK(NEAR(motorcycle_slow.brake, 0.2f));
    CHECK(std::fabs(motorcycle_slow.assisted_lean) <= 0.25f);

    VehicleInput bicycle_input = motorcycle_input;
    bicycle_input.kind = VehicleKind::Bicycle;
    bicycle_input.reverse = 1.0f;
    bicycle_input.handbrake = 1.0f;
    const auto bicycle_output = EvaluateBicycleControl(bicycle_input, 0.0f);
    CHECK(NEAR(bicycle_output.steering, 0.8f));
    CHECK(NEAR(bicycle_output.throttle, 0.6f));
    CHECK(NEAR(bicycle_output.brake, 0.2f));
    const auto wrong_two_wheel_kind = EvaluateBicycleControl(motorcycle_input, 0.0f);
    CHECK(NEAR(wrong_two_wheel_kind.throttle, 0.0f));

    TwoWheelControlTuning bounded_two_wheel;
    bounded_two_wheel.balance_assist = 8.0f;
    bounded_two_wheel.max_assist_lean = NAN;
    const auto bounded_assist = EvaluateMotorcycleControl(motorcycle_input, NAN, bounded_two_wheel);
    CHECK(std::fabs(bounded_assist.assisted_lean) <= 0.25f);

    // Aircraft axes stay distinct, bounded and isolated to aircraft sessions.
    VehicleInput aircraft_input;
    aircraft_input.kind = VehicleKind::Aircraft;
    aircraft_input.pitch = 0.8f;
    aircraft_input.roll = -0.6f;
    aircraft_input.yaw = 0.5f;
    aircraft_input.throttle = 0.7f;
    aircraft_input.brake = 0.1f;
    const auto aircraft_control = EvaluateAircraftControl(aircraft_input);
    CHECK(NEAR(aircraft_control.pitch, 0.77f));
    CHECK(NEAR(aircraft_control.roll, -0.5775f));
    CHECK(NEAR(aircraft_control.yaw, 0.3128125f));
    CHECK(NEAR(aircraft_control.throttle, 0.7f));
    CHECK(NEAR(aircraft_control.brake, 0.1f));
    const auto wrong_aircraft_kind = EvaluateAircraftControl(car_input);
    CHECK(NEAR(wrong_aircraft_kind.throttle, 0.0f));
    AircraftControlTuning flight_tuning;
    flight_tuning.pitch_sensitivity = NAN;
    flight_tuning.roll_sensitivity = 8.0f;
    flight_tuning.stability_assist = 8.0f;
    const auto bounded_flight = EvaluateAircraftControl(aircraft_input, flight_tuning);
    CHECK(std::isfinite(bounded_flight.pitch));
    CHECK(std::fabs(bounded_flight.roll) <= 1.0f);

    ControllerMappingProfile profile;
    CHECK(profile.Set(InputDeviceFamily::Gamepad, VehicleAction::Throttle, "RT") == BindingResult::Added);
    CHECK(profile.Set(InputDeviceFamily::Gamepad, VehicleAction::Brake, "RT") == BindingResult::DuplicateKey);
    CHECK(profile.Set(InputDeviceFamily::Gamepad, VehicleAction::Throttle, "R2") == BindingResult::Replaced);
    CHECK(profile.Set(InputDeviceFamily::KeyboardMouse, VehicleAction::Exit, "Escape") == BindingResult::ReservedKey);
    CHECK(profile.Set(InputDeviceFamily::Unknown, VehicleAction::Exit, "X") == BindingResult::InvalidDevice);
    CHECK(profile.Bindings().size() == 1);
    CHECK(profile.Remove(InputDeviceFamily::Gamepad, VehicleAction::Throttle));
    CHECK(profile.Bindings().empty());

    // A profile round-trips with deterministic, bounded binary encoding.
    CHECK(profile.Set(InputDeviceFamily::Gamepad, VehicleAction::Steer, "LeftStickX") == BindingResult::Added);
    CHECK(profile.Set(InputDeviceFamily::KeyboardMouse, VehicleAction::Throttle, "W") == BindingResult::Added);
    CHECK(profile.Set(InputDeviceFamily::Touch, VehicleAction::Brake, "RightPedal") == BindingResult::Added);
    std::vector<std::uint8_t> encoded;
    CHECK(profile.Serialize(encoded));
    CHECK(encoded.size() > 7 && encoded.size() <= ControllerMappingProfile::MaxSerializedSize);

    ControllerMappingProfile restored;
    CHECK(restored.Deserialize(encoded.data(), encoded.size()));
    CHECK(restored.Bindings().size() == 3);
    std::vector<std::uint8_t> encoded_again;
    CHECK(restored.Serialize(encoded_again));
    CHECK(encoded == encoded_again);

    // Reject corruption, truncation, unsupported versions and trailing bytes.
    const auto preserved = restored.Bindings().size();
    auto malformed = encoded;
    malformed[4] = 99;
    CHECK(!restored.Deserialize(malformed.data(), malformed.size()));
    CHECK(restored.Bindings().size() == preserved);
    CHECK(!restored.Deserialize(encoded.data(), encoded.size() - 1));
    malformed = encoded;
    malformed.push_back(0);
    CHECK(!restored.Deserialize(malformed.data(), malformed.size()));
    CHECK(!restored.Deserialize(nullptr, 0));

    // Invalid device IDs and zero-length keys are rejected without mutation.
    malformed = encoded;
    malformed[7] = 0xff;
    CHECK(!restored.Deserialize(malformed.data(), malformed.size()));
    malformed = encoded;
    malformed[9] = 0;
    malformed[10] = 0;
    CHECK(!restored.Deserialize(malformed.data(), malformed.size()));
    CHECK(restored.Bindings().size() == preserved);

    // Vehicle possession lifecycle: inputs are disabled until a control seat
    // is fully occupied, and are neutralised during transitions and suspension.
    VehicleSession session;
    CHECK(session.Phase() == VehicleSessionPhase::OnFoot);
    CHECK(!session.CanDrive());
    CHECK(session.BeginEntry(VehicleKind::Road, VehicleSeatRole::Passenger) == VehicleTransitionResult::Accepted);
    CHECK(session.CompleteEntry() == VehicleTransitionResult::Accepted);
    CHECK(!session.CanDrive());
    const auto passenger_car_control = session.EffectiveRoadControl(0.0f);
    CHECK(NEAR(passenger_car_control.throttle, 0.0f));
    CHECK(NEAR(passenger_car_control.steering, 0.0f));
    session.ForceExit();
    CHECK(session.Phase() == VehicleSessionPhase::OnFoot);
    CHECK(session.BeginEntry(VehicleKind::Road, VehicleSeatRole::Driver) == VehicleTransitionResult::Accepted);
    CHECK(session.Phase() == VehicleSessionPhase::Entering);
    CHECK(!session.CanDrive());
    CHECK(session.CompleteEntry() == VehicleTransitionResult::Accepted);
    CHECK(session.CanDrive());
    session.MutableInput().steer = 0.7f;
    session.MutableInput().throttle = 0.8f;
    auto effective = session.EffectiveInput();
    CHECK(NEAR(effective.steer, 0.7f) && NEAR(effective.throttle, 0.8f));
    const auto driving_control = session.EffectiveRoadControl(0.0f);
    CHECK(NEAR(driving_control.steering, 0.7f));
    CHECK(NEAR(driving_control.throttle, 0.8f));
    CHECK(NEAR(driving_control.reverse, 0.0f));
    CHECK(session.BeginExit() == VehicleTransitionResult::Accepted);
    CHECK(!session.CanDrive());
    effective = session.EffectiveInput();
    CHECK(NEAR(effective.steer, 0.0f) && NEAR(effective.throttle, 0.0f));
    CHECK(session.CompleteExit() == VehicleTransitionResult::Accepted);
    CHECK(session.Phase() == VehicleSessionPhase::OnFoot);

    CHECK(session.BeginEntry(VehicleKind::Aircraft, VehicleSeatRole::PassengerAircraft) == VehicleTransitionResult::Accepted);
    CHECK(session.CompleteEntry() == VehicleTransitionResult::Accepted);
    CHECK(!session.CanDrive());
    session.MutableInput().pitch = 1.0f;
    CHECK(NEAR(session.EffectiveInput().pitch, 0.0f));
    CHECK(session.BeginExit() == VehicleTransitionResult::Accepted);
    session.CancelAndNeutralize();
    CHECK(session.Phase() == VehicleSessionPhase::Occupying);
    CHECK(!session.CanDrive());
    CHECK(NEAR(session.Input().pitch, 0.0f));

    CHECK(session.BeginExit() == VehicleTransitionResult::Accepted);
    CHECK(session.CompleteExit() == VehicleTransitionResult::Accepted);
    CHECK(session.BeginEntry(VehicleKind::Aircraft, VehicleSeatRole::Pilot) == VehicleTransitionResult::Accepted);
    CHECK(session.CompleteEntry() == VehicleTransitionResult::Accepted);
    CHECK(session.CanDrive());
    session.MutableInput().roll = -0.6f;
    CHECK(NEAR(session.EffectiveInput().roll, -0.6f));
    session.ForceExit();
    CHECK(session.Phase() == VehicleSessionPhase::OnFoot);
    CHECK(session.Seat() == VehicleSeatRole::None);
    CHECK(NEAR(session.Input().roll, 0.0f));

    profile.Reset();
    CHECK(profile.Bindings().empty());

    std::cout << "Vehicle input and mapping profile tests passed\n";
    return EXIT_SUCCESS;
}
