#include "GoodAndEvil/InputIntent.h"

#include <cmath>
#include <cstdlib>
#include <iostream>
#include <limits>

using namespace goodandevil;

#define CHECK(condition) do { if (!(condition)) { std::cerr << "CHECK failed at line " << __LINE__ << ": " #condition "\n"; return EXIT_FAILURE; } } while (false)

int main() {
    const auto neutral = NormalizeAnalogueIntent({0.05f, -0.05f}, 0.15f);
    CHECK(neutral.x == 0.0f && neutral.y == 0.0f);

    const auto partial = NormalizeAnalogueIntent({0.575f, 0.0f}, 0.15f);
    CHECK(std::fabs(partial.x - 0.5f) < 0.0001f);
    CHECK(partial.y == 0.0f);

    const auto full = NormalizeAnalogueIntent({1.0f, 0.0f}, 0.15f);
    CHECK(std::fabs(full.x - 1.0f) < 0.0001f);

    const auto overrange = NormalizeAnalogueIntent({3.0f, 4.0f}, 0.0f);
    CHECK(std::fabs(overrange.x - 0.6f) < 0.0001f);
    CHECK(std::fabs(overrange.y - 0.8f) < 0.0001f);

    const auto diagonal = NormalizeAnalogueIntent({1.0f, 1.0f}, 0.0f);
    CHECK(std::fabs(diagonal.x - 0.7071067f) < 0.0001f);
    CHECK(std::fabs(diagonal.y - 0.7071067f) < 0.0001f);

    const auto invalid = NormalizeAnalogueIntent(
        {std::numeric_limits<float>::quiet_NaN(), 0.5f}, 0.1f);
    CHECK(invalid.x == 0.0f && invalid.y == 0.0f);

    const auto bad_dead_zone = NormalizeAnalogueIntent({0.5f, 0.0f},
        std::numeric_limits<float>::quiet_NaN());
    CHECK(std::fabs(bad_dead_zone.x - 0.5f) < 0.0001f);

    std::cout << "InputIntent tests passed\n";
    return EXIT_SUCCESS;
}
