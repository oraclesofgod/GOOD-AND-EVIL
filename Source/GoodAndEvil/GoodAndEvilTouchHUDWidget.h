#pragma once

#include "CoreMinimal.h"
#include "Blueprint/UserWidget.h"
#include "GoodAndEvilTouchHUDWidget.generated.h"

class UButton;
class UCanvasPanelSlot;

UCLASS()
class GOODANDEVIL_API UGoodAndEvilTouchHUDWidget : public UUserWidget
{
    GENERATED_BODY()

public:
    virtual void NativeConstruct() override;

    void ApplyLayout(bool bLeftHanded, float Scale, bool bShowGameplayControls);

private:
    UFUNCTION()
    void OnJumpClicked();
    UFUNCTION()
    void OnInteractClicked();
    UFUNCTION()
    void OnSettingsClicked();

    UPROPERTY(Transient)
    TObjectPtr<UButton> JumpButton;
    UPROPERTY(Transient)
    TObjectPtr<UButton> InteractButton;
    UPROPERTY(Transient)
    TObjectPtr<UButton> SettingsButton;

    UPROPERTY(Transient)
    TObjectPtr<UCanvasPanelSlot> JumpSlot;
    UPROPERTY(Transient)
    TObjectPtr<UCanvasPanelSlot> InteractSlot;
    UPROPERTY(Transient)
    TObjectPtr<UCanvasPanelSlot> SettingsSlot;
};
