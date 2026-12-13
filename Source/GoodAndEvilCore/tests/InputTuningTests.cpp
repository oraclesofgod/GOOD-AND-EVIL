#include "GoodAndEvil/InputTuning.h"

#include <cmath>
#include <cstdlib>
#include <iostream>

using namespace goodandevil;

#define CHECK(condition) do { if (!(condition)) { std::cerr << "CHECK failed at line " << __LINE__ << ": " #condition "\\n"; return EXIT_FAILURE; } } while (false)
#define NEAR(a, b) (std::fabs((a) - (b)) < 0.0001f)

int main() {
    const auto inside = InputTuning::ApplyRadialDeadZone({0.05f, 0.05f}, 0.16f);
    CHECK(NEAR(inside.x, 0.0f) && NEAR(inside.y, 0.0f));

    const auto outside = InputTuning::ApplyRadialDeadZone({0.5f, 0.0f}, 0.2f);
    CHECK(NEAR(outside.x, 0.375f));
    CHECK(NEAR(outside.y, 0.0f));

    InputTuning tuning;
    tuning.movement_dead_zone = 0.0f;
    tuning.look_dead_zone = 0.0f;
    tuning.look_sensitivity_x = 2.0f;
    tuning.look_sensitivity_y = 0.5f;
    tuning.invert_look_y = true;

    const auto movement = tuning.TuneMovement({0.3f, -0.4f});
    CHECK(NEAR(movement.x, 0.3f) && NEAR(movement.y, -0.4f));

    const auto look = tuning.TuneLook({0.25f, 0.5f});
    CHECK(NEAR(look.x, 0.5f));
    CHECK(NEAR(look.y, -0.25f));

    tuning.look_sensitivity_x = 100.0f;
    const auto clamped = tuning.TuneLook({0.1f, 0.0f});
    CHECK(NEAR(clamped.x, 0.5f));

    std::cout << "InputTuning tests passed\\n";
    return EXIT_SUCCESS;
}
