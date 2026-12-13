#include "GoodAndEvil/GestureRecognizer.h"

#include <cstdlib>
#include <iostream>

using namespace goodandevil;

#define CHECK(condition) do { if (!(condition)) { std::cerr << "CHECK failed at line " << __LINE__ << ": " #condition "\\n"; return EXIT_FAILURE; } } while (false)

int main() {
    GestureRecognizer recognizer;

    // A short, low-motion contact is a tap.
    CHECK(recognizer.Begin(1, {10.0f, 10.0f}, 100));
    const auto tap = recognizer.End(1, {13.0f, 12.0f}, 220);
    CHECK(tap.type == GestureType::Tap);
    CHECK(tap.pointer_id == 1);
    CHECK(!recognizer.IsTracking(1));

    // A directional swipe preserves its full vector; gameplay decides meaning.
    CHECK(recognizer.Begin(2, {0.0f, 0.0f}, 1000));
    const auto swipe = recognizer.End(2, {80.0f, -30.0f}, 1300);
    CHECK(swipe.type == GestureType::Swipe);
    CHECK(swipe.delta.x == 80.0f);
    CHECK(swipe.delta.y == -30.0f);

    // A swipe remains a swipe even when the platform reports intermediate move events.
    CHECK(recognizer.Begin(22, {0.0f, 0.0f}, 1400));
    CHECK(recognizer.Move(22, {60.0f, -20.0f}, 1500).type == GestureType::DragStarted);
    CHECK(recognizer.End(22, {80.0f, -30.0f}, 1550).type == GestureType::Swipe);

    // A hold is emitted once, then closed explicitly.
    CHECK(recognizer.Begin(3, {5.0f, 5.0f}, 2000));
    CHECK(recognizer.Update(3, 2420).type == GestureType::HoldStarted);
    CHECK(recognizer.Update(3, 2500).type == GestureType::None);
    CHECK(recognizer.End(3, {6.0f, 5.0f}, 2550).type == GestureType::HoldEnded);

    // Drag start/update/end are distinct, so consumers can track continuous input.
    CHECK(recognizer.Begin(4, {0.0f, 0.0f}, 3000));
    CHECK(recognizer.Move(4, {15.0f, 0.0f}, 3020).type == GestureType::DragStarted);
    CHECK(recognizer.Move(4, {25.0f, 5.0f}, 3040).type == GestureType::DragUpdated);
    CHECK(recognizer.End(4, {30.0f, 5.0f}, 3060).type == GestureType::DragEnded);

    // Pointer identities are independent and cancellation cannot become a tap.
    CHECK(recognizer.Begin(10, {0.0f, 0.0f}, 4000));
    CHECK(recognizer.Begin(11, {100.0f, 100.0f}, 4000));
    CHECK(!recognizer.Begin(10, {50.0f, 50.0f}, 4010));
    CHECK(recognizer.ActivePointerCount() == 2);
    CHECK(recognizer.Cancel(10, 4050).type == GestureType::Cancelled);
    CHECK(!recognizer.IsTracking(10));
    CHECK(recognizer.IsTracking(11));
    CHECK(recognizer.End(11, {102.0f, 100.0f}, 4100).type == GestureType::Tap);

    // Unknown pointers and duplicate pointer starts are safely ignored.
    CHECK(!recognizer.IsTracking(20));
    CHECK(recognizer.End(999, {0.0f, 0.0f}, 5000).type == GestureType::None);
    CHECK(recognizer.ActivePointerCount() == 0);

    std::cout << "GestureRecognizer tests passed\\n";
    return EXIT_SUCCESS;
}
