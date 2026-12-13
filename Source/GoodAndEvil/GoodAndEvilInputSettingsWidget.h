#pragma once

#include "CoreMinimal.h"
#include "Blueprint/UserWidget.h"
#include "GoodAndEvilInputSettingsWidget.generated.h"

class UButton;
class UCheckBox;
class USlider;
class UTextBlock;

UCLASS()
class GOODANDEVIL_API UGoodAndEvilInputSettingsWidget : public UUserWidget
{
    GENERATED_BODY()

public:
    virtual void NativeConstruct() override;

    UFUNCTION(BlueprintCallable, Category="GOOD AND EVIL|Input")
    void ToggleSettings();

private:
    void BuildSettingsPanel();
    void RefreshFromSavedSettings();

    UFUNCTION()
    void OnTouchEnabledChanged(bool bChecked);
    UFUNCTION()
    void OnLeftHandedChanged(bool bChecked);
    UFUNCTION()
    void OnInvertLookChanged(bool bChecked);
    UFUNCTION()
    void OnScaleChanged(float Value);
    UFUNCTION()
    void OnSensitivityChanged(float Value);
    UFUNCTION()
    void OnDeadZoneChanged(float Value);
    UFUNCTION()
    void OnCloseClicked();

    UPROPERTY(Transient)
    TObjectPtr<UCheckBox> TouchEnabledCheck;
    UPROPERTY(Transient)
    TObjectPtr<UCheckBox> LeftHandedCheck;
    UPROPERTY(Transient)
    TObjectPtr<UCheckBox> InvertLookCheck;
    UPROPERTY(Transient)
    TObjectPtr<USlider> ScaleSlider;
    UPROPERTY(Transient)
    TObjectPtr<USlider> SensitivitySlider;
    UPROPERTY(Transient)
    TObjectPtr<USlider> DeadZoneSlider;
    UPROPERTY(Transient)
    TObjectPtr<UTextBlock> ScaleValueText;
    UPROPERTY(Transient)
    TObjectPtr<UTextBlock> SensitivityValueText;
    UPROPERTY(Transient)
    TObjectPtr<UTextBlock> DeadZoneValueText;
    UPROPERTY(Transient)
    TObjectPtr<UButton> CloseButton;

    bool bRefreshing = false;
};
