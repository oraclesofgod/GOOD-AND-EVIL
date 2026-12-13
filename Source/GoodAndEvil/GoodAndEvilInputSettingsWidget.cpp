#include "GoodAndEvilInputSettingsWidget.h"

#include "GoodAndEvilUserSettings.h"
#include "Components/Border.h"
#include "Components/Button.h"
#include "Components/CheckBox.h"
#include "Components/HorizontalBox.h"
#include "Components/HorizontalBoxSlot.h"
#include "Components/Overlay.h"
#include "Components/OverlaySlot.h"
#include "Components/ScrollBox.h"
#include "Components/ScrollBoxSlot.h"
#include "Components/SafeZone.h"
#include "Components/SizeBox.h"
#include "Components/Slider.h"
#include "Components/TextBlock.h"
#include "Components/VerticalBox.h"
#include "Components/VerticalBoxSlot.h"
#include "Blueprint/WidgetTree.h"
#include "GameFramework/PlayerController.h"
#include "GoodAndEvilCharacter.h"

namespace
{
UTextBlock* AddText(UWidgetTree* Tree, UVerticalBox* Box, const FString& Text,
                    const float FontSize, const FMargin Padding = FMargin(0.0f))
{
    UTextBlock* Label = Tree->ConstructWidget<UTextBlock>(UTextBlock::StaticClass());
    Label->SetText(FText::FromString(Text));
    Label->SetColorAndOpacity(FSlateColor(FLinearColor(0.91f, 0.94f, 1.0f, 1.0f)));
    FSlateFontInfo Font = Label->GetFont();
    Font.Size = static_cast<int32>(FontSize);
    Label->SetFont(Font);
    UVerticalBoxSlot* Slot = Box->AddChildToVerticalBox(Label);
    Slot->SetPadding(Padding);
    return Label;
}

UCheckBox* AddCheck(UWidgetTree* Tree, UVerticalBox* Box, const FString& Text)
{
    UHorizontalBox* Row = Tree->ConstructWidget<UHorizontalBox>(UHorizontalBox::StaticClass());
    UTextBlock* Label = Tree->ConstructWidget<UTextBlock>(UTextBlock::StaticClass());
    Label->SetText(FText::FromString(Text));
    Label->SetColorAndOpacity(FSlateColor(FLinearColor(0.91f, 0.94f, 1.0f, 1.0f)));
    UHorizontalBoxSlot* LabelSlot = Row->AddChildToHorizontalBox(Label);
    LabelSlot->SetSize(FSlateChildSize(ESlateSizeRule::Fill));
    LabelSlot->SetVerticalAlignment(VAlign_Center);

    UCheckBox* Check = Tree->ConstructWidget<UCheckBox>(UCheckBox::StaticClass());
    UHorizontalBoxSlot* CheckSlot = Row->AddChildToHorizontalBox(Check);
    CheckSlot->SetVerticalAlignment(VAlign_Center);
    UVerticalBoxSlot* RowSlot = Box->AddChildToVerticalBox(Row);
    RowSlot->SetPadding(FMargin(0.0f, 7.0f));
    return Check;
}

USlider* AddSlider(UWidgetTree* Tree, UVerticalBox* Box, const FString& LabelText,
                   UTextBlock*& ValueText)
{
    AddText(Tree, Box, LabelText, 13.0f, FMargin(0.0f, 8.0f, 0.0f, 2.0f));
    UHorizontalBox* Row = Tree->ConstructWidget<UHorizontalBox>(UHorizontalBox::StaticClass());
    USlider* Slider = Tree->ConstructWidget<USlider>(USlider::StaticClass());
    Slider->SetMinValue(0.0f);
    Slider->SetMaxValue(1.0f);
    Slider->SetStepSize(0.01f);
    UHorizontalBoxSlot* SliderSlot = Row->AddChildToHorizontalBox(Slider);
    SliderSlot->SetSize(FSlateChildSize(ESlateSizeRule::Fill));
    ValueText = Tree->ConstructWidget<UTextBlock>(UTextBlock::StaticClass());
    ValueText->SetColorAndOpacity(FSlateColor(FLinearColor(0.45f, 0.82f, 1.0f, 1.0f)));
    ValueText->SetJustification(ETextJustify::Right);
    UHorizontalBoxSlot* ValueSlot = Row->AddChildToHorizontalBox(ValueText);
    ValueSlot->SetPadding(FMargin(12.0f, 0.0f, 0.0f, 0.0f));
    Box->AddChildToVerticalBox(Row)->SetPadding(FMargin(0.0f, 0.0f, 0.0f, 3.0f));
    return Slider;
}
}

void UGoodAndEvilInputSettingsWidget::NativeConstruct()
{
    Super::NativeConstruct();
    BuildSettingsPanel();
    RefreshFromSavedSettings();
    SetVisibility(ESlateVisibility::Collapsed);
}

void UGoodAndEvilInputSettingsWidget::BuildSettingsPanel()
{
    if (!WidgetTree || WidgetTree->RootWidget) {
        return;
    }

    UOverlay* Root = WidgetTree->ConstructWidget<UOverlay>(UOverlay::StaticClass());
    WidgetTree->RootWidget = Root;

    USafeZone* SafeZone = WidgetTree->ConstructWidget<USafeZone>(USafeZone::StaticClass());
    SafeZone->SetSidesToPad(true, true, true, true);
    UOverlaySlot* RootSlot = Root->AddChildToOverlay(SafeZone);
    RootSlot->SetHorizontalAlignment(HAlign_Fill);
    RootSlot->SetVerticalAlignment(VAlign_Fill);

    USizeBox* PanelSize = WidgetTree->ConstructWidget<USizeBox>(USizeBox::StaticClass());
    PanelSize->SetMaxDesiredWidth(470.0f);
    PanelSize->SetMaxDesiredHeight(620.0f);
    SafeZone->SetContent(PanelSize);

    UBorder* Panel = WidgetTree->ConstructWidget<UBorder>(UBorder::StaticClass());
    Panel->SetBrushColor(FLinearColor(0.025f, 0.045f, 0.075f, 0.97f));
    Panel->SetPadding(FMargin(26.0f));
    PanelSize->SetContent(Panel);

    UScrollBox* Scroll = WidgetTree->ConstructWidget<UScrollBox>(UScrollBox::StaticClass());
    Panel->SetContent(Scroll);
    UVerticalBox* Content = WidgetTree->ConstructWidget<UVerticalBox>(UVerticalBox::StaticClass());
    Scroll->AddChild(Content);

    AddText(WidgetTree, Content, TEXT("CONTROL SETTINGS"), 23.0f, FMargin(0.0f, 0.0f, 0.0f, 3.0f));
    AddText(WidgetTree, Content, TEXT("Changes take effect when you close this panel and save automatically."), 12.0f,
            FMargin(0.0f, 0.0f, 0.0f, 16.0f));

    TouchEnabledCheck = AddCheck(WidgetTree, Content, TEXT("Show mobile touch controls"));
    LeftHandedCheck = AddCheck(WidgetTree, Content, TEXT("Left-handed layout"));
    InvertLookCheck = AddCheck(WidgetTree, Content, TEXT("Invert vertical camera look"));

    ScaleSlider = AddSlider(WidgetTree, Content, TEXT("Touch control size"), ScaleValueText);
    SensitivitySlider = AddSlider(WidgetTree, Content, TEXT("Camera sensitivity"), SensitivityValueText);
    DeadZoneSlider = AddSlider(WidgetTree, Content, TEXT("Movement dead zone"), DeadZoneValueText);

    CloseButton = WidgetTree->ConstructWidget<UButton>(UButton::StaticClass());
    UTextBlock* CloseText = WidgetTree->ConstructWidget<UTextBlock>(UTextBlock::StaticClass());
    CloseText->SetText(FText::FromString(TEXT("CLOSE")));
    CloseText->SetColorAndOpacity(FSlateColor(FLinearColor::White));
    CloseButton->SetContent(CloseText);
    Content->AddChildToVerticalBox(CloseButton)->SetPadding(FMargin(0.0f, 18.0f, 0.0f, 0.0f));

    TouchEnabledCheck->OnCheckStateChanged.AddDynamic(this, &UGoodAndEvilInputSettingsWidget::OnTouchEnabledChanged);
    LeftHandedCheck->OnCheckStateChanged.AddDynamic(this, &UGoodAndEvilInputSettingsWidget::OnLeftHandedChanged);
    InvertLookCheck->OnCheckStateChanged.AddDynamic(this, &UGoodAndEvilInputSettingsWidget::OnInvertLookChanged);
    ScaleSlider->OnValueChanged.AddDynamic(this, &UGoodAndEvilInputSettingsWidget::OnScaleChanged);
    SensitivitySlider->OnValueChanged.AddDynamic(this, &UGoodAndEvilInputSettingsWidget::OnSensitivityChanged);
    DeadZoneSlider->OnValueChanged.AddDynamic(this, &UGoodAndEvilInputSettingsWidget::OnDeadZoneChanged);
    CloseButton->OnClicked.AddDynamic(this, &UGoodAndEvilInputSettingsWidget::OnCloseClicked);
}

void UGoodAndEvilInputSettingsWidget::RefreshFromSavedSettings()
{
    const UGoodAndEvilUserSettings* Settings = UGoodAndEvilUserSettings::Get();
    if (!Settings || !TouchEnabledCheck) {
        return;
    }

    bRefreshing = true;
    TouchEnabledCheck->SetIsChecked(Settings->GetTouchControlsEnabled());
    LeftHandedCheck->SetIsChecked(Settings->GetLeftHandedLayout());
    InvertLookCheck->SetIsChecked(Settings->GetInvertTouchLookY());
    ScaleSlider->SetValue((Settings->GetTouchControlScale() - 0.75f) / 0.60f);
    SensitivitySlider->SetValue((Settings->GetTouchCameraSensitivity() - 0.5f) / 1.5f);
    DeadZoneSlider->SetValue((Settings->GetTouchMovementDeadZone() - 0.05f) / 0.25f);
    bRefreshing = false;

    OnScaleChanged(ScaleSlider->GetValue());
    OnSensitivityChanged(SensitivitySlider->GetValue());
    OnDeadZoneChanged(DeadZoneSlider->GetValue());
}

void UGoodAndEvilInputSettingsWidget::ToggleSettings()
{
    const bool bOpening = GetVisibility() != ESlateVisibility::Visible;
    SetVisibility(bOpening ? ESlateVisibility::Visible : ESlateVisibility::Collapsed);
    if (APlayerController* PC = GetOwningPlayer()) {
        if (AGoodAndEvilCharacter* Character = Cast<AGoodAndEvilCharacter>(PC->GetPawn())) {
            Character->SetTouchControlsSuspended(bOpening);
        }
        if (bOpening) {
            FInputModeUIOnly Mode;
            Mode.SetWidgetToFocus(TakeWidget());
            PC->SetInputMode(Mode);
            PC->bShowMouseCursor = true;
            if (CloseButton) CloseButton->SetKeyboardFocus();
        } else {
            FInputModeGameOnly Mode;
            PC->SetInputMode(Mode);
            PC->bShowMouseCursor = false;
        }
    }
    if (!bOpening) {
        if (UGoodAndEvilUserSettings* Settings = UGoodAndEvilUserSettings::Get()) {
            Settings->SaveInputPreferences();
        }
    }
    if (bOpening) {
        RefreshFromSavedSettings();
    }
}

void UGoodAndEvilInputSettingsWidget::OnTouchEnabledChanged(const bool bChecked)
{
    if (bRefreshing) return;
    if (UGoodAndEvilUserSettings* Settings = UGoodAndEvilUserSettings::Get()) {
        Settings->SetTouchControlsEnabled(bChecked);
    }
    if (APlayerController* PC = GetOwningPlayer()) {
        if (AGoodAndEvilCharacter* Character = Cast<AGoodAndEvilCharacter>(PC->GetPawn())) Character->RefreshTouchControls();
    }
}

void UGoodAndEvilInputSettingsWidget::OnLeftHandedChanged(const bool bChecked)
{
    if (bRefreshing) return;
    if (UGoodAndEvilUserSettings* Settings = UGoodAndEvilUserSettings::Get()) {
        Settings->SetLeftHandedLayout(bChecked);
    }
    if (APlayerController* PC = GetOwningPlayer()) {
        if (AGoodAndEvilCharacter* Character = Cast<AGoodAndEvilCharacter>(PC->GetPawn())) Character->RefreshTouchControls();
    }
}

void UGoodAndEvilInputSettingsWidget::OnInvertLookChanged(const bool bChecked)
{
    if (bRefreshing) return;
    if (UGoodAndEvilUserSettings* Settings = UGoodAndEvilUserSettings::Get()) {
        Settings->SetInvertTouchLookY(bChecked);
    }
}

void UGoodAndEvilInputSettingsWidget::OnScaleChanged(const float Value)
{
    const float Actual = 0.75f + Value * 0.60f;
    FNumberFormattingOptions Format;
    Format.SetMaximumFractionalDigits(2);
    if (ScaleValueText) ScaleValueText->SetText(FText::AsNumber(Actual, &Format));
    if (!bRefreshing) {
        if (UGoodAndEvilUserSettings* Settings = UGoodAndEvilUserSettings::Get()) Settings->SetTouchControlScale(Actual);
        if (APlayerController* PC = GetOwningPlayer()) {
            if (AGoodAndEvilCharacter* Character = Cast<AGoodAndEvilCharacter>(PC->GetPawn())) Character->RefreshTouchControls();
        }
    }
}

void UGoodAndEvilInputSettingsWidget::OnSensitivityChanged(const float Value)
{
    const float Actual = 0.5f + Value * 1.5f;
    FNumberFormattingOptions Format;
    Format.SetMaximumFractionalDigits(2);
    if (SensitivityValueText) SensitivityValueText->SetText(FText::AsNumber(Actual, &Format));
    if (!bRefreshing) {
        if (UGoodAndEvilUserSettings* Settings = UGoodAndEvilUserSettings::Get()) Settings->SetTouchCameraSensitivity(Actual);
    }
}

void UGoodAndEvilInputSettingsWidget::OnDeadZoneChanged(const float Value)
{
    const float Actual = 0.05f + Value * 0.25f;
    FNumberFormattingOptions Format;
    Format.SetMaximumFractionalDigits(2);
    if (DeadZoneValueText) DeadZoneValueText->SetText(FText::AsNumber(Actual, &Format));
    if (!bRefreshing) {
        if (UGoodAndEvilUserSettings* Settings = UGoodAndEvilUserSettings::Get()) Settings->SetTouchMovementDeadZone(Actual);
    }
}

void UGoodAndEvilInputSettingsWidget::OnCloseClicked()
{
    ToggleSettings();
}
