#pragma once

#include "CoreMinimal.h"
#include "GameFramework/GameUserSettings.h"
#include "GoodAndEvilUserSettings.generated.h"

UCLASS(config=GameUserSettings)
class GOODANDEVIL_API UGoodAndEvilUserSettings : public UGameUserSettings
{
    GENERATED_BODY()

public:
    UFUNCTION(BlueprintPure, Category="GOOD AND EVIL|Input")
    static UGoodAndEvilUserSettings* Get();

    UFUNCTION(BlueprintCallable, Category="GOOD AND EVIL|Input")
    void SetTouchControlsEnabled(bool bEnabled);

    UFUNCTION(BlueprintCallable, Category="GOOD AND EVIL|Input")
    void SetLeftHandedLayout(bool bEnabled);

    UFUNCTION(BlueprintCallable, Category="GOOD AND EVIL|Input")
    void SetTouchControlScale(float NewScale);

    UFUNCTION(BlueprintCallable, Category="GOOD AND EVIL|Input")
    void SetTouchCameraSensitivity(float NewSensitivity);

    UFUNCTION(BlueprintCallable, Category="GOOD AND EVIL|Input")
    void SetTouchMovementDeadZone(float NewDeadZone);

    UFUNCTION(BlueprintCallable, Category="GOOD AND EVIL|Input")
    void SetInvertTouchLookY(bool bEnabled);

    UFUNCTION(BlueprintPure, Category="GOOD AND EVIL|Input")
    bool GetTouchControlsEnabled() const { return bTouchControlsEnabled; }

    UFUNCTION(BlueprintPure, Category="GOOD AND EVIL|Input")
    bool GetLeftHandedLayout() const { return bLeftHandedLayout; }

    UFUNCTION(BlueprintPure, Category="GOOD AND EVIL|Input")
    float GetTouchControlScale() const { return TouchControlScale; }

    UFUNCTION(BlueprintPure, Category="GOOD AND EVIL|Input")
    float GetTouchCameraSensitivity() const { return TouchCameraSensitivity; }

    UFUNCTION(BlueprintPure, Category="GOOD AND EVIL|Input")
    float GetTouchMovementDeadZone() const { return TouchMovementDeadZone; }

    UFUNCTION(BlueprintPure, Category="GOOD AND EVIL|Input")
    bool GetInvertTouchLookY() const { return bInvertTouchLookY; }

    UFUNCTION(BlueprintCallable, Category="GOOD AND EVIL|Input")
    void SaveInputPreferences();

private:
    UPROPERTY(Config)
    bool bTouchControlsEnabled = true;

    UPROPERTY(Config)
    bool bLeftHandedLayout = false;

    UPROPERTY(Config, meta=(ClampMin="0.75", ClampMax="1.35"))
    float TouchControlScale = 1.0f;

    UPROPERTY(Config, meta=(ClampMin="0.5", ClampMax="2.0"))
    float TouchCameraSensitivity = 1.0f;

    UPROPERTY(Config, meta=(ClampMin="0.05", ClampMax="0.30"))
    float TouchMovementDeadZone = 0.12f;

    UPROPERTY(Config)
    bool bInvertTouchLookY = false;
};
