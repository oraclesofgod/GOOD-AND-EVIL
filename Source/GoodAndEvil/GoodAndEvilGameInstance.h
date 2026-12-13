#pragma once

#include "CoreMinimal.h"
#include "Engine/GameInstance.h"
#include "GoodAndEvilGameInstance.generated.h"

UCLASS()
class GOODANDEVIL_API UGoodAndEvilGameInstance : public UGameInstance
{
    GENERATED_BODY()

public:
    virtual void HandleInputDeviceConnectionChange(
        EInputDeviceConnectionState NewConnectionState,
        FPlatformUserId PlatformUserId,
        FInputDeviceId InputDeviceId) override;
};
