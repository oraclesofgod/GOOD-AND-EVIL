#pragma once

#include <cstdint>

#include "GoodAndEvil/VehicleInput.h"
#include "GoodAndEvil/RoadVehicleControl.h"

namespace goodandevil {

enum class VehicleSessionPhase : std::uint8_t {
    OnFoot, Entering, Occupying, Exiting
};

enum class VehicleSeatRole : std::uint8_t {
    None, Driver, Passenger, Pilot, PassengerAircraft, PassengerWatercraft
};

enum class VehicleTransitionResult : std::uint8_t {
    Accepted, Busy, InvalidVehicle, InvalidSeat, NotOccupying, NotDriver
};

// Portable lifecycle contract for vehicle possession. The Unreal adapter
// remains responsible for collision/seat checks, possession, camera and IMCs.
class VehicleSession final {
public:
    VehicleTransitionResult BeginEntry(VehicleKind kind, VehicleSeatRole seat) noexcept {
        if (phase_ != VehicleSessionPhase::OnFoot) return VehicleTransitionResult::Busy;
        if (static_cast<std::uint8_t>(kind) > static_cast<std::uint8_t>(VehicleKind::Watercraft))
            return VehicleTransitionResult::InvalidVehicle;
        if (!SeatMatches(kind, seat)) return VehicleTransitionResult::InvalidSeat;
        kind_ = kind;
        seat_ = seat;
        phase_ = VehicleSessionPhase::Entering;
        input_.kind = kind;
        input_.Neutralize();
        return VehicleTransitionResult::Accepted;
    }

    VehicleTransitionResult CompleteEntry() noexcept {
        if (phase_ != VehicleSessionPhase::Entering) return VehicleTransitionResult::NotOccupying;
        phase_ = VehicleSessionPhase::Occupying;
        return VehicleTransitionResult::Accepted;
    }

    VehicleTransitionResult BeginExit() noexcept {
        if (phase_ != VehicleSessionPhase::Occupying) return VehicleTransitionResult::NotOccupying;
        input_.Neutralize();
        phase_ = VehicleSessionPhase::Exiting;
        return VehicleTransitionResult::Accepted;
    }

    VehicleTransitionResult CompleteExit() noexcept {
        if (phase_ != VehicleSessionPhase::Exiting) return VehicleTransitionResult::NotOccupying;
        input_ = VehicleInput{};
        kind_ = VehicleKind::Road;
        seat_ = VehicleSeatRole::None;
        phase_ = VehicleSessionPhase::OnFoot;
        return VehicleTransitionResult::Accepted;
    }

    // Used for ejection, vehicle destruction or authoritative possession loss.
    // Unlike focus loss, this ends the session immediately.
    void ForceExit() noexcept {
        input_ = VehicleInput{};
        kind_ = VehicleKind::Road;
        seat_ = VehicleSeatRole::None;
        phase_ = VehicleSessionPhase::OnFoot;
    }

    // Focus loss/disconnect neutralises controls but preserves the occupied
    // seat; a separate authoritative event decides whether the player exits.
    void CancelAndNeutralize() noexcept {
        input_.Neutralize();
        if (phase_ == VehicleSessionPhase::Entering) ForceExit();
        else if (phase_ == VehicleSessionPhase::Exiting)
            phase_ = VehicleSessionPhase::Occupying;
    }

    bool CanDrive() const noexcept {
        return phase_ == VehicleSessionPhase::Occupying &&
            (seat_ == VehicleSeatRole::Driver || seat_ == VehicleSeatRole::Pilot);
    }

    VehicleInput& MutableInput() noexcept { return input_; }
    const VehicleInput& Input() const noexcept { return input_; }
    VehicleSessionPhase Phase() const noexcept { return phase_; }
    VehicleKind Kind() const noexcept { return kind_; }
    VehicleSeatRole Seat() const noexcept { return seat_; }

    // Returns neutral input unless the player is fully occupying a control seat.
    VehicleInput EffectiveInput() const noexcept {
        VehicleInput result = input_;
        if (!CanDrive()) result.Neutralize();
        else result.Sanitize();
        return result;
    }

    // Applies the road-car adapter only for an occupied road-vehicle control
    // seat. Passengers, transition phases and non-road vehicles stay neutral.
    RoadVehicleControlOutput EffectiveRoadControl(
        float speed_kmh,
        RoadVehicleControlTuning tuning = {}) const noexcept {
        if (!CanDrive() || kind_ != VehicleKind::Road) return {};
        return EvaluateRoadVehicleControl(EffectiveInput(), speed_kmh, tuning);
    }

private:
    static bool SeatMatches(VehicleKind kind, VehicleSeatRole seat) noexcept {
        if (seat == VehicleSeatRole::Passenger) return true;
        switch (kind) {
            case VehicleKind::Road:
            case VehicleKind::Motorcycle:
            case VehicleKind::Bicycle:
                return seat == VehicleSeatRole::Driver;
            case VehicleKind::Aircraft:
                return seat == VehicleSeatRole::Pilot || seat == VehicleSeatRole::PassengerAircraft;
            case VehicleKind::Watercraft:
                return seat == VehicleSeatRole::Driver || seat == VehicleSeatRole::PassengerWatercraft;
        }
        return false;
    }

    VehicleSessionPhase phase_ = VehicleSessionPhase::OnFoot;
    VehicleKind kind_ = VehicleKind::Road;
    VehicleSeatRole seat_ = VehicleSeatRole::None;
    VehicleInput input_{};
};

} // namespace goodandevil
