#include "GoodAndEvilGameInstance.h"

#include "Engine/World.h"
#include "GameFramework/Character.h"
#include "GameFramework/PlayerController.h"

void UGoodAndEvilGameInstance::HandleInputDeviceConnectionChange(
    const EInputDeviceConnectionState NewConnectionState,
    const FPlatformUserId PlatformUserId,
    const FInputDeviceId InputDeviceId)
{
    Super::HandleInputDeviceConnectionChange(NewConnectionState, PlatformUserId, InputDeviceId);

    if (NewConnectionState != EInputDeviceConnectionState::Disconnected) {
        return;
    }

    UWorld* World = GetWorld();
    if (!World) {
        return;
    }

    for (FConstPlayerControllerIterator It = World->GetPlayerControllerIterator(); It; ++It) {
        APlayerController* PlayerController = It->Get();
        if (!PlayerController || PlayerController->GetPlatformUserId() != PlatformUserId) {
            continue;
        }

        // Clear held keys and any movement request accumulated before the
        // device disappeared. The next connected device starts from neutral.
        PlayerController->FlushPressedKeys();
        if (APawn* Pawn = PlayerController->GetPawn()) {
            Pawn->ConsumeMovementInputVector();
            if (ACharacter* Character = Cast<ACharacter>(Pawn)) {
                Character->StopJumping();
            }
        }
    }
}
