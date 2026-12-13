#include "GoodAndEvilUserSettings.h"
#include "Engine/Engine.h"

UGoodAndEvilUserSettings* UGoodAndEvilUserSettings::Get()
{
    return Cast<UGoodAndEvilUserSettings>(GEngine ? GEngine->GetGameUserSettings() : nullptr);
}

void UGoodAndEvilUserSettings::SetTouchControlsEnabled(const bool bEnabled)
{
    bTouchControlsEnabled = bEnabled;
}

void UGoodAndEvilUserSettings::SetLeftHandedLayout(const bool bEnabled)
{
    bLeftHandedLayout = bEnabled;
}

void UGoodAndEvilUserSettings::SetTouchControlScale(const float NewScale)
{
    TouchControlScale = FMath::Clamp(NewScale, 0.75f, 1.35f);
}

void UGoodAndEvilUserSettings::SetTouchCameraSensitivity(const float NewSensitivity)
{
    TouchCameraSensitivity = FMath::Clamp(NewSensitivity, 0.5f, 2.0f);
}

void UGoodAndEvilUserSettings::SetTouchMovementDeadZone(const float NewDeadZone)
{
    TouchMovementDeadZone = FMath::Clamp(NewDeadZone, 0.05f, 0.30f);
}

void UGoodAndEvilUserSettings::SetInvertTouchLookY(const bool bEnabled)
{
    bInvertTouchLookY = bEnabled;
}

void UGoodAndEvilUserSettings::SaveInputPreferences()
{
    SaveSettings();
    SaveConfig();
}
