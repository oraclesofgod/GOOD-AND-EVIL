#include "GoodAndEvilTouchHUDWidget.h"

#include "GoodAndEvilCharacter.h"
#include "Components/Button.h"
#include "Components/CanvasPanel.h"
#include "Components/CanvasPanelSlot.h"
#include "Components/SafeZone.h"
#include "Components/TextBlock.h"
#include "Blueprint/WidgetTree.h"
#include "GameFramework/PlayerController.h"

namespace
{
UButton* MakeActionButton(UWidgetTree* Tree, const FString& Label,
                          const FLinearColor Background, const float FontSize)
{
    UButton* Button = Tree->ConstructWidget<UButton>(UButton::StaticClass());
    Button->SetBackgroundColor(Background);
    Button->SetColorAndOpacity(FLinearColor(0.90f, 0.98f, 1.0f, 1.0f));

    UTextBlock* Text = Tree->ConstructWidget<UTextBlock>(UTextBlock::StaticClass());
    Text->SetText(FText::FromString(Label));
    Text->SetColorAndOpacity(FSlateColor(FLinearColor(0.94f, 0.98f, 1.0f, 1.0f)));
    Text->SetJustification(ETextJustify::Center);
    FSlateFontInfo Font = Text->GetFont();
    Font.Size = static_cast<int32>(FontSize);
    Text->SetFont(Font);
    Button->SetContent(Text);
    return Button;
}

void PositionButton(UCanvasPanelSlot* Slot, const bool bLeftHanded,
                    const float XDistance, const float YDistance,
                    const float Width, const float Height, const float Scale)
{
    if (!Slot) return;
    const float Direction = bLeftHanded ? 1.0f : -1.0f;
    const float AnchorX = bLeftHanded ? 0.0f : 1.0f;
    Slot->SetAnchors(FAnchors(AnchorX, 1.0f, AnchorX, 1.0f));
    Slot->SetAlignment(FVector2D(bLeftHanded ? 0.0f : 1.0f, 1.0f));

    // With identical anchors, offsets represent position (left/top) and size
    // (right/bottom), not four independent edge coordinates.
    Slot->SetOffsets(FMargin(Direction * XDistance * Scale,
                             -YDistance * Scale,
                             Width * Scale,
                             Height * Scale));
}
}

void UGoodAndEvilTouchHUDWidget::NativeConstruct()
{
    Super::NativeConstruct();
    if (!WidgetTree || WidgetTree->RootWidget) return;

    USafeZone* Safe = WidgetTree->ConstructWidget<USafeZone>(USafeZone::StaticClass());
    Safe->SetSidesToPad(true, true, true, true);
    WidgetTree->RootWidget = Safe;

    UCanvasPanel* Canvas = WidgetTree->ConstructWidget<UCanvasPanel>(UCanvasPanel::StaticClass());
    Safe->SetContent(Canvas);

    JumpButton = MakeActionButton(WidgetTree, TEXT("JUMP"),
        FLinearColor(0.02f, 0.30f, 0.42f, 0.88f), 15.0f);
    InteractButton = MakeActionButton(WidgetTree, TEXT("USE"),
        FLinearColor(0.10f, 0.19f, 0.30f, 0.90f), 14.0f);
    SettingsButton = MakeActionButton(WidgetTree, TEXT("SET"),
        FLinearColor(0.08f, 0.13f, 0.21f, 0.90f), 12.0f);

    JumpSlot = Canvas->AddChildToCanvas(JumpButton);
    InteractSlot = Canvas->AddChildToCanvas(InteractButton);
    SettingsSlot = Canvas->AddChildToCanvas(SettingsButton);

    JumpButton->OnClicked.AddDynamic(this, &UGoodAndEvilTouchHUDWidget::OnJumpClicked);
    InteractButton->OnClicked.AddDynamic(this, &UGoodAndEvilTouchHUDWidget::OnInteractClicked);
    SettingsButton->OnClicked.AddDynamic(this, &UGoodAndEvilTouchHUDWidget::OnSettingsClicked);

    ApplyLayout(false, 1.0f, true);
}

void UGoodAndEvilTouchHUDWidget::ApplyLayout(const bool bLeftHanded,
                                             const float Scale,
                                             const bool bShowGameplayControls)
{
    PositionButton(JumpSlot, bLeftHanded, 112.0f, 330.0f, 92.0f, 70.0f, Scale);
    PositionButton(InteractSlot, bLeftHanded, 212.0f, 235.0f, 88.0f, 66.0f, Scale);

    if (SettingsSlot) {
        SettingsSlot->SetAnchors(FAnchors(0.5f, 0.0f, 0.5f, 0.0f));
        SettingsSlot->SetAlignment(FVector2D(0.5f, 0.0f));
        SettingsSlot->SetOffsets(FMargin(-34.0f * Scale, 22.0f, 68.0f * Scale, 48.0f * Scale));
    }

    if (JumpButton) JumpButton->SetVisibility(bShowGameplayControls ? ESlateVisibility::Visible : ESlateVisibility::Collapsed);
    if (InteractButton) InteractButton->SetVisibility(bShowGameplayControls ? ESlateVisibility::Visible : ESlateVisibility::Collapsed);
    if (SettingsButton) SettingsButton->SetVisibility(ESlateVisibility::Visible);
}

void UGoodAndEvilTouchHUDWidget::OnJumpClicked()
{
    if (APlayerController* PC = GetOwningPlayer()) {
        if (AGoodAndEvilCharacter* Character = Cast<AGoodAndEvilCharacter>(PC->GetPawn())) {
            Character->RequestJumpFromTouch();
        }
    }
}

void UGoodAndEvilTouchHUDWidget::OnInteractClicked()
{
    if (APlayerController* PC = GetOwningPlayer()) {
        if (AGoodAndEvilCharacter* Character = Cast<AGoodAndEvilCharacter>(PC->GetPawn())) {
            Character->RequestInteractFromTouch();
        }
    }
}

void UGoodAndEvilTouchHUDWidget::OnSettingsClicked()
{
    if (APlayerController* PC = GetOwningPlayer()) {
        if (AGoodAndEvilCharacter* Character = Cast<AGoodAndEvilCharacter>(PC->GetPawn())) {
            Character->RequestSettingsFromTouch();
        }
    }
}
