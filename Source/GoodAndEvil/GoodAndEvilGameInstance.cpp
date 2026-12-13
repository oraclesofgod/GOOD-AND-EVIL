#include "GoodAndEvilGameInstance.h"

#include "Engine/World.h"
#include "GameFramework/Character.h"
#include "GoodAndEvilCharacter.h"
#include "GameFramework/PlayerController.h"
#include "Misc/CoreDelegates.h"

void UGoodAndEvilGameInstance::Init()
{
    Super::Init();

    ApplicationDeactivateHandle = FCoreDelegates::ApplicationWillDeactivateDelegate.AddUObject(
        this, &UGoodAndEvilGameInstance::HandleApplicationDeactivated);
    ApplicationReactivateHandle = FCoreDelegates::ApplicationHasReactivatedDelegate.AddUObject(
        this, &UGoodAndEvilGameInstance::HandleApplicationReactivated);
    ApplicationBackgroundHandle = FCoreDelegates::ApplicationWillEnterBackgroundDelegate.AddUObject(
        this, &UGoodAndEvilGameInstance::HandleApplicationBackgrounded);
    ApplicationForegroundHandle = FCoreDelegates::ApplicationHasEnteredForegroundDelegate.AddUObject(
        this, &UGoodAndEvilGameInstance::HandleApplicationForegrounded);
}

void UGoodAndEvilGameInstance::Shutdown()
{
    FCoreDelegates::ApplicationWillDeactivateDelegate.Remove(ApplicationDeactivateHandle);
    FCoreDelegates::ApplicationHasReactivatedDelegate.Remove(ApplicationReactivateHandle);
    FCoreDelegates::ApplicationWillEnterBackgroundDelegate.Remove(ApplicationBackgroundHandle);
    FCoreDelegates::ApplicationHasEnteredForegroundDelegate.Remove(ApplicationForegroundHandle);

    Super::Shutdown();
}

void UGoodAndEvilGameInstance::HandleInputDeviceConnectionChange(
    const EInputDeviceConnectionState NewConnectionState,
    const FPlatformUserId PlatformUserId,
    const FInputDeviceId InputDeviceId)
{
    Super::HandleInputDeviceConnectionChange(NewConnectionState, PlatformUserId, InputDeviceId);

    if (NewConnectionState == EInputDeviceConnectionState::Disconnected) {
        NeutralizeLocalInput(&PlatformUserId);
    }
}

void UGoodAndEvilGameInstance::HandleApplicationDeactivated()
{
    NeutralizeLocalInput(nullptr);
}

void UGoodAndEvilGameInstance::HandleApplicationBackgrounded()
{
    NeutralizeLocalInput(nullptr);
}

void UGoodAndEvilGameInstance::HandleApplicationReactivated()
{
    RefreshLocalInputAfterResume();
}

void UGoodAndEvilGameInstance::HandleApplicationForegrounded()
{
    RefreshLocalInputAfterResume();
}

void UGoodAndEvilGameInstance::RefreshLocalInputAfterResume()
{
    NeutralizeLocalInput(nullptr);

    UWorld* World = GetWorld();
    if (!World) {
        return;
    }

    for (FConstPlayerControllerIterator It = World->GetPlayerControllerIterator(); It; ++It) {
        APlayerController* PlayerController = It->Get();
        if (!PlayerController) {
            continue;
        }
        if (AGoodAndEvilCharacter* Character = Cast<AGoodAndEvilCharacter>(PlayerController->GetPawn())) {
            Character->CancelTransientInput();
            Character->RefreshTouchControls();
        }
    }
}

void UGoodAndEvilGameInstance::NeutralizeLocalInput(const FPlatformUserId* OnlyPlatformUser)
{
    UWorld* World = GetWorld();
    if (!World) {
        return;
    }

    for (FConstPlayerControllerIterator It = World->GetPlayerControllerIterator(); It; ++It) {
        APlayerController* PlayerController = It->Get();
        if (!PlayerController) {
            continue;
        }

        if (OnlyPlatformUser && PlayerController->GetPlatformUserId() != *OnlyPlatformUser) {
            continue;
        }

        PlayerController->FlushPressedKeys();
        if (APawn* Pawn = PlayerController->GetPawn()) {
            Pawn->ConsumeMovementInputVector();
            if (ACharacter* Character = Cast<ACharacter>(Pawn)) {
                Character->StopJumping();
            }
            if (AGoodAndEvilCharacter* GameCharacter = Cast<AGoodAndEvilCharacter>(Pawn)) {
                GameCharacter->CancelTransientInput();
            }
        }
    }
}
