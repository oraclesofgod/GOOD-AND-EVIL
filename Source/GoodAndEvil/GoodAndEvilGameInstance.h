#pragma once

#include "CoreMinimal.h"
#include "Engine/GameInstance.h"
#include "GoodAndEvilGameInstance.generated.h"

UCLASS()
class GOODANDEVIL_API UGoodAndEvilGameInstance : public UGameInstance
{
    GENERATED_BODY()

public:
    virtual void Init() override;
    virtual void Shutdown() override;
    virtual void HandleInputDeviceConnectionChange(
        EInputDeviceConnectionState NewConnectionState,
        FPlatformUserId PlatformUserId,
        FInputDeviceId InputDeviceId) override;

private:
    void HandleApplicationDeactivated();
    void HandleApplicationReactivated();
    void HandleApplicationBackgrounded();
    void HandleApplicationForegrounded();
    void NeutralizeLocalInput(const FPlatformUserId* OnlyPlatformUser);
    void RefreshLocalInputAfterResume();

    FDelegateHandle ApplicationDeactivateHandle;
    FDelegateHandle ApplicationReactivateHandle;
    FDelegateHandle ApplicationBackgroundHandle;
    FDelegateHandle ApplicationForegroundHandle;
};
