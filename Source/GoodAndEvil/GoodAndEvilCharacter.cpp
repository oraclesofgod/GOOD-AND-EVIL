#include "GoodAndEvilCharacter.h"
#include "Camera/CameraComponent.h"
#include "Components/CapsuleComponent.h"
#include "Engine/Engine.h"
#include "Engine/GameViewportClient.h"
#include "GenericPlatform/GenericApplication.h"
#include "EnhancedInputComponent.h"
#include "EnhancedInputSubsystems.h"
#include "GameFramework/CharacterMovementComponent.h"
#include "GameFramework/Controller.h"
#include "GameFramework/InputDeviceSubsystem.h"
#include "GameFramework/InputSettings.h"
#include "GameFramework/PlayerController.h"
#include "GameFramework/SpringArmComponent.h"
#include "GameFramework/TouchInterface.h"
#include "InputAction.h"
#include "InputMappingContext.h"
#include "InputModifiers.h"
#include "InputCoreTypes.h"
#include "GoodAndEvilWorldInteractable.h"
#include "GoodAndEvilUserSettings.h"
#include "GoodAndEvilInputSettingsWidget.h"
#include "GoodAndEvilTouchHUDWidget.h"
#include "Blueprint/UserWidget.h"
#include "UObject/UObjectGlobals.h"

namespace {
constexpr float InteractionTraceDistance = 300.0f;
constexpr float DeviceFamilyPollInterval = 0.20f;
constexpr TCHAR DefaultTouchInterfacePath[] =
    TEXT("/Engine/MobileResources/HUD/DefaultVirtualJoysticks.DefaultVirtualJoysticks");

UInputAction* MakeAxis(UObject* Outer, const FName Name) {
    UInputAction* Action = NewObject<UInputAction>(Outer, Name);
    Action->ValueType = EInputActionValueType::Axis1D;
    return Action;
}

void MapNegated(UInputMappingContext* Context, UInputAction* Action, const FKey Key) {
    FEnhancedActionKeyMapping& Mapping = Context->MapKey(Action, Key);
    UInputModifierNegate* Negate = NewObject<UInputModifierNegate>(Context);
    Negate->bX = true;
    Negate->bY = false;
    Negate->bZ = false;
    Mapping.Modifiers.Add(Negate);
}

void MapWithDeadZone(UInputMappingContext* Context, UInputAction* Action,
                     const FKey Key, const float LowerThreshold) {
    FEnhancedActionKeyMapping& Mapping = Context->MapKey(Action, Key);
    UInputModifierDeadZone* DeadZone = NewObject<UInputModifierDeadZone>(Context);
    DeadZone->LowerThreshold = LowerThreshold;
    DeadZone->UpperThreshold = 1.0f;
    DeadZone->Type = EDeadZoneType::Axial;
    Mapping.Modifiers.Add(DeadZone);
}

}

AGoodAndEvilCharacter::AGoodAndEvilCharacter() {
    PrimaryActorTick.bCanEverTick = true;
    GetCapsuleComponent()->InitCapsuleSize(42.0f, 96.0f);

    bUseControllerRotationPitch = false;
    bUseControllerRotationYaw = false;
    bUseControllerRotationRoll = false;

    UCharacterMovementComponent* Movement = GetCharacterMovement();
    Movement->bOrientRotationToMovement = true;
    Movement->RotationRate = FRotator(0.0f, 540.0f, 0.0f);
    Movement->JumpZVelocity = 520.0f;
    Movement->AirControl = 0.30f;
    Movement->MaxWalkSpeed = 420.0f;

    CameraBoom = CreateDefaultSubobject<USpringArmComponent>(TEXT("CameraBoom"));
    CameraBoom->SetupAttachment(RootComponent);
    CameraBoom->TargetArmLength = 360.0f;
    CameraBoom->SocketOffset = FVector(0.0f, 55.0f, 65.0f);
    CameraBoom->bUsePawnControlRotation = true;
    CameraBoom->bEnableCameraLag = true;
    CameraBoom->CameraLagSpeed = 10.0f;
    CameraBoom->bDoCollisionTest = true;

    FollowCamera = CreateDefaultSubobject<UCameraComponent>(TEXT("FollowCamera"));
    FollowCamera->SetupAttachment(CameraBoom, USpringArmComponent::SocketName);
    FollowCamera->bUsePawnControlRotation = false;

    CreateRuntimeInputContext();
}

void AGoodAndEvilCharacter::CreateRuntimeInputContext() {
    PlayerMappingContext = NewObject<UInputMappingContext>(this, TEXT("IMC_PlayerOnFoot_Runtime"));
    MoveForwardAction = MakeAxis(this, TEXT("IA_MoveForward_Runtime"));
    MoveRightAction = MakeAxis(this, TEXT("IA_MoveRight_Runtime"));
    TurnAction = MakeAxis(this, TEXT("IA_Turn_Runtime"));
    LookUpAction = MakeAxis(this, TEXT("IA_LookUp_Runtime"));

    JumpAction = NewObject<UInputAction>(this, TEXT("IA_Jump_Runtime"));
    JumpAction->ValueType = EInputActionValueType::Boolean;
    InteractAction = NewObject<UInputAction>(this, TEXT("IA_Interact_Runtime"));
    InteractAction->ValueType = EInputActionValueType::Boolean;
    SettingsAction = NewObject<UInputAction>(this, TEXT("IA_Settings_Runtime"));
    SettingsAction->ValueType = EInputActionValueType::Boolean;

    if (!PlayerMappingContext) {
        return;
    }

    PlayerMappingContext->MapKey(MoveForwardAction, EKeys::W);
    MapNegated(PlayerMappingContext, MoveForwardAction, EKeys::S);
    MapWithDeadZone(PlayerMappingContext, MoveForwardAction, EKeys::Gamepad_LeftY, 0.16f);

    PlayerMappingContext->MapKey(MoveRightAction, EKeys::D);
    MapNegated(PlayerMappingContext, MoveRightAction, EKeys::A);
    MapWithDeadZone(PlayerMappingContext, MoveRightAction, EKeys::Gamepad_LeftX, 0.16f);

    PlayerMappingContext->MapKey(TurnAction, EKeys::MouseX);
    MapWithDeadZone(PlayerMappingContext, TurnAction, EKeys::Gamepad_RightX, 0.12f);
    MapNegated(PlayerMappingContext, LookUpAction, EKeys::MouseY);
    MapWithDeadZone(PlayerMappingContext, LookUpAction, EKeys::Gamepad_RightY, 0.12f);

    PlayerMappingContext->MapKey(JumpAction, EKeys::SpaceBar);
    PlayerMappingContext->MapKey(JumpAction, EKeys::Gamepad_FaceButton_Bottom);
    PlayerMappingContext->MapKey(InteractAction, EKeys::E);
    PlayerMappingContext->MapKey(InteractAction, EKeys::Gamepad_FaceButton_Right);
    PlayerMappingContext->MapKey(SettingsAction, EKeys::F1);
    PlayerMappingContext->MapKey(SettingsAction, EKeys::Gamepad_Special_Right);
}

void AGoodAndEvilCharacter::PawnClientRestart() {
    Super::PawnClientRestart();
    AddPlayerInputContext();
#if PLATFORM_ANDROID || PLATFORM_IOS
    if (ActiveInputFamily == EGoodAndEvilInputFamily::Unknown) {
        ActiveInputFamily = EGoodAndEvilInputFamily::Touch;
        OnActiveInputFamilyChanged(ActiveInputFamily);
    }
#endif
    ActivatePlayerTouchInterface();
}

void AGoodAndEvilCharacter::AddPlayerInputContext() {
    APlayerController* PlayerController = Cast<APlayerController>(Controller);
    if (!PlayerController || !PlayerMappingContext) {
        return;
    }

    ULocalPlayer* LocalPlayer = PlayerController->GetLocalPlayer();
    UEnhancedInputLocalPlayerSubsystem* Subsystem = LocalPlayer
        ? ULocalPlayer::GetSubsystem<UEnhancedInputLocalPlayerSubsystem>(LocalPlayer)
        : nullptr;

    if (Subsystem) {
        Subsystem->RemoveMappingContext(PlayerMappingContext);
        Subsystem->AddMappingContext(PlayerMappingContext, 0);
        bPlayerInputContextAdded = true;
    }
}

void AGoodAndEvilCharacter::RemovePlayerInputContext() {
    APlayerController* PlayerController = Cast<APlayerController>(Controller);
    ULocalPlayer* LocalPlayer = PlayerController ? PlayerController->GetLocalPlayer() : nullptr;
    UEnhancedInputLocalPlayerSubsystem* Subsystem = LocalPlayer
        ? ULocalPlayer::GetSubsystem<UEnhancedInputLocalPlayerSubsystem>(LocalPlayer)
        : nullptr;

    if (Subsystem && PlayerMappingContext && bPlayerInputContextAdded) {
        Subsystem->RemoveMappingContext(PlayerMappingContext);
    }
    bPlayerInputContextAdded = false;
}

void AGoodAndEvilCharacter::ActivatePlayerTouchInterface() {
    APlayerController* PlayerController = Cast<APlayerController>(Controller);
    if (!PlayerController) {
        return;
    }

    if (!InputSettingsWidget) {
        InputSettingsWidget = CreateWidget<UGoodAndEvilInputSettingsWidget>(
            PlayerController, UGoodAndEvilInputSettingsWidget::StaticClass());
        if (InputSettingsWidget) {
            InputSettingsWidget->AddToPlayerScreen(50);
            InputSettingsWidget->SetVisibility(ESlateVisibility::Collapsed);
        }
    }

    const UGoodAndEvilUserSettings* Preferences = UGoodAndEvilUserSettings::Get();
#if PLATFORM_ANDROID || PLATFORM_IOS
    if (!TouchHUDWidget) {
        TouchHUDWidget = CreateWidget<UGoodAndEvilTouchHUDWidget>(
            PlayerController, UGoodAndEvilTouchHUDWidget::StaticClass());
        if (TouchHUDWidget) {
            TouchHUDWidget->AddToPlayerScreen(40);
        }
    }
#endif

    const bool bEnabled = Preferences
        ? Preferences->GetTouchControlsEnabled()
        : bTouchControlsEnabled;
    if (bTouchControlsSuspended) {
        DeactivatePlayerTouchInterface();
        if (TouchHUDWidget) TouchHUDWidget->SetVisibility(ESlateVisibility::Collapsed);
        return;
    }
    if (!bEnabled) {
#if PLATFORM_ANDROID || PLATFORM_IOS
        if (TouchHUDWidget) {
            TouchHUDWidget->SetVisibility(ESlateVisibility::Visible);
            TouchHUDWidget->ApplyLayout(
                Preferences && Preferences->GetLeftHandedLayout(),
                GetResponsiveTouchScale(Preferences ? Preferences->GetTouchControlScale() : 1.0f),
                false);
        }
#endif
        DeactivatePlayerTouchInterface();
        return;
    }

#if !PLATFORM_ANDROID && !PLATFORM_IOS
    // The mobile touch overlay is intentionally not forced onto desktop.
    return;
#endif

    if (!RuntimeTouchInterface) {
        UTouchInterface* EngineTouchInterface =
            LoadObject<UTouchInterface>(nullptr, DefaultTouchInterfacePath);

        if (!EngineTouchInterface) {
            UE_LOG(LogTemp, Warning, TEXT("GOOD AND EVIL: default engine touch interface could not be loaded."));
            return;
        }

        RuntimeTouchInterface = DuplicateObject<UTouchInterface>(
            EngineTouchInterface, this, TEXT("GE_RuntimeTouchInterface"));

        if (RuntimeTouchInterface && RuntimeTouchInterface->Controls.Num() > 0) {
            // Keep only the two native analog sticks here. The styled UMG
            // action HUD owns Jump, Use and Settings touch affordances.
            RuntimeTouchInterface->InactiveOpacity = 0.64f;
            RuntimeTouchInterface->ActiveOpacity = 0.96f;
            RuntimeTouchInterface->StartupDelay = 0.0f;
            RuntimeTouchInterface->TimeUntilDeactive = 0.0f;
            ApplyTouchInterfaceLayout();
        }
    }

    if (RuntimeTouchInterface) {
        ApplyTouchInterfaceLayout();
        PlayerController->ActivateTouchInterface(RuntimeTouchInterface);
    }
#if PLATFORM_ANDROID || PLATFORM_IOS
    if (TouchHUDWidget) {
        TouchHUDWidget->SetVisibility(ESlateVisibility::Visible);
        TouchHUDWidget->ApplyLayout(
            Preferences && Preferences->GetLeftHandedLayout(),
            GetResponsiveTouchScale(Preferences ? Preferences->GetTouchControlScale() : 1.0f),
            true);
    }
#endif
}

void AGoodAndEvilCharacter::ApplyTouchInterfaceLayout() {
    if (!RuntimeTouchInterface || RuntimeTouchInterface->Controls.Num() < 2) {
        return;
    }

    const UGoodAndEvilUserSettings* Preferences = UGoodAndEvilUserSettings::Get();
    const bool bLeftHanded = Preferences && Preferences->GetLeftHandedLayout();
    const float UserScale = Preferences ? Preferences->GetTouchControlScale() : 1.0f;
    const float Scale = GetResponsiveTouchScale(UserScale);

    // Read platform safe-area padding and keep touch affordances inside it.
    // Conservative normalized margins remain as a fallback when the platform
    // reports no insets (or reports them late during startup).
    FDisplayMetrics Metrics;
    FDisplayMetrics::RebuildDisplayMetrics(Metrics);
    const float LeftInset = Metrics.PrimaryDisplayWidth > 0
        ? FMath::Clamp(Metrics.TitleSafePaddingSize.X / Metrics.PrimaryDisplayWidth, 0.0f, 0.12f)
        : 0.0f;
    const float RightInset = Metrics.PrimaryDisplayWidth > 0
        ? FMath::Clamp(Metrics.TitleSafePaddingSize.Z / Metrics.PrimaryDisplayWidth, 0.0f, 0.12f)
        : 0.0f;
    const float TopInset = Metrics.PrimaryDisplayHeight > 0
        ? FMath::Clamp(Metrics.TitleSafePaddingSize.Y / Metrics.PrimaryDisplayHeight, 0.0f, 0.12f)
        : 0.0f;
    const float BottomInset = Metrics.PrimaryDisplayHeight > 0
        ? FMath::Clamp(Metrics.TitleSafePaddingSize.W / Metrics.PrimaryDisplayHeight, 0.0f, 0.12f)
        : 0.0f;
    const float SafeWidth = 1.0f - LeftInset - RightInset;
    const float SafeHeight = 1.0f - TopInset - BottomInset;
    const float MovementX = LeftInset + SafeWidth * (bLeftHanded ? 0.82f : 0.18f);
    const float CameraX = LeftInset + SafeWidth * (bLeftHanded ? 0.18f : 0.82f);
    const float StickY = TopInset + SafeHeight * 0.78f;

    // Engine default touch interface supplies movement and camera sticks at
    // indices 0 and 1. Keep their key mappings; only adapt placement/scale.
    FTouchInputControl& MovementStick = RuntimeTouchInterface->Controls[0];
    FTouchInputControl& CameraStick = RuntimeTouchInterface->Controls[1];
    MovementStick.Center = FVector2D(MovementX, StickY);
    CameraStick.Center = FVector2D(CameraX, StickY);
    MovementStick.VisualSize = FVector2D(0.20f, 0.20f) * Scale;
    MovementStick.InteractionSize = FVector2D(0.28f, 0.28f) * Scale;
    MovementStick.ThumbSize = FVector2D(0.10f, 0.10f) * Scale;
    CameraStick.VisualSize = FVector2D(0.20f, 0.20f) * Scale;
    CameraStick.InteractionSize = FVector2D(0.28f, 0.28f) * Scale;
    CameraStick.ThumbSize = FVector2D(0.10f, 0.10f) * Scale;


}

float AGoodAndEvilCharacter::GetResponsiveTouchScale(const float UserScale) const {
    FVector2D ViewportSize(0.0f, 0.0f);
    if (GEngine && GEngine->GameViewport) {
        GEngine->GameViewport->GetViewportSize(ViewportSize);
    }
    const float ResponsiveScale = ViewportSize.Y > 0.0f
        ? FMath::Clamp(ViewportSize.Y / 900.0f, 0.80f, 1.20f)
        : 1.0f;
    return FMath::Clamp(UserScale, 0.75f, 1.35f) * ResponsiveScale;
}

void AGoodAndEvilCharacter::SetTouchControlsSuspended(const bool bSuspended) {
    bTouchControlsSuspended = bSuspended;
    if (bSuspended) {
        DeactivatePlayerTouchInterface();
        if (TouchHUDWidget) TouchHUDWidget->SetVisibility(ESlateVisibility::Collapsed);
    } else {
        RefreshTouchControls();
    }
}

void AGoodAndEvilCharacter::RefreshTouchControls() {
    if (bTouchControlsSuspended) {
        return;
    }
    const UGoodAndEvilUserSettings* Preferences = UGoodAndEvilUserSettings::Get();
    const bool bEnabled = Preferences
        ? Preferences->GetTouchControlsEnabled()
        : bTouchControlsEnabled;
    if (!bEnabled) {
        DeactivatePlayerTouchInterface();
#if PLATFORM_ANDROID || PLATFORM_IOS
        if (TouchHUDWidget) {
            TouchHUDWidget->SetVisibility(ESlateVisibility::Visible);
            TouchHUDWidget->ApplyLayout(
                Preferences && Preferences->GetLeftHandedLayout(),
                Preferences ? Preferences->GetTouchControlScale() : 1.0f,
                false);
        }
#endif
        return;
    }

    if (!RuntimeTouchInterface) {
        ActivatePlayerTouchInterface();
        return;
    }

    ApplyTouchInterfaceLayout();
    if (APlayerController* PlayerController = Cast<APlayerController>(Controller)) {
#if PLATFORM_ANDROID || PLATFORM_IOS
        PlayerController->ActivateTouchInterface(RuntimeTouchInterface);
        if (TouchHUDWidget) {
            TouchHUDWidget->SetVisibility(ESlateVisibility::Visible);
            TouchHUDWidget->ApplyLayout(
                Preferences && Preferences->GetLeftHandedLayout(),
                Preferences ? Preferences->GetTouchControlScale() : 1.0f,
                true);
        }
#endif
    }
}

void AGoodAndEvilCharacter::DeactivatePlayerTouchInterface() {
    if (APlayerController* PlayerController = Cast<APlayerController>(Controller)) {
        PlayerController->ActivateTouchInterface(nullptr);
    }
}

void AGoodAndEvilCharacter::UnPossessed() {
    DeactivatePlayerTouchInterface();
    RemovePlayerInputContext();
    Super::UnPossessed();
}

void AGoodAndEvilCharacter::EndPlay(const EEndPlayReason::Type EndPlayReason) {
    DeactivatePlayerTouchInterface();
    RemovePlayerInputContext();
    Super::EndPlay(EndPlayReason);
}

void AGoodAndEvilCharacter::Tick(const float DeltaSeconds) {
    Super::Tick(DeltaSeconds);

    // Emit a single hold-start event after the finger remains within the
    // configured drift radius. Gameplay meaning remains Blueprint-owned.
    if (bTouchGestureActive && !bTouchGestureHolding && !bTouchGestureDragging) {
        const float Elapsed = GetWorld()
            ? GetWorld()->GetTimeSeconds() - TouchGestureStartedAtSeconds
            : 0.0f;
        if (Elapsed >= 0.42f && FVector2D::Distance(TouchGestureStart, TouchGestureLast) <= 18.0f) {
            bTouchGestureHolding = true;
            OnTouchGestureRecognized(EGoodAndEvilTouchGesture::HoldStarted,
                                     TouchGestureStart, TouchGestureLast, Elapsed);
        }
    }

    DeviceFamilyPollAccumulator += DeltaSeconds;
    if (DeviceFamilyPollAccumulator >= DeviceFamilyPollInterval) {
        DeviceFamilyPollAccumulator = 0.0f;
        UpdateActiveInputFamily();
    }
}

void AGoodAndEvilCharacter::UpdateActiveInputFamily() {
    APlayerController* PlayerController = Cast<APlayerController>(Controller);
    if (!PlayerController || !PlayerController->GetPlatformUserId().IsValid()) {
        return;
    }

    UInputDeviceSubsystem* DeviceSubsystem = UInputDeviceSubsystem::Get();
    if (!DeviceSubsystem) {
        return;
    }

    const FHardwareDeviceIdentifier Hardware =
        DeviceSubsystem->GetMostRecentlyUsedHardwareDevice(PlayerController->GetPlatformUserId());

    EGoodAndEvilInputFamily NewFamily = EGoodAndEvilInputFamily::Unknown;
    switch (Hardware.PrimaryDeviceType) {
        case EHardwareDevicePrimaryType::Touch:
            NewFamily = EGoodAndEvilInputFamily::Touch;
            break;
        case EHardwareDevicePrimaryType::KeyboardAndMouse:
            NewFamily = EGoodAndEvilInputFamily::KeyboardMouse;
            break;
        case EHardwareDevicePrimaryType::Gamepad:
            NewFamily = EGoodAndEvilInputFamily::Gamepad;
            break;
        default:
            break;
    }

    if (NewFamily != EGoodAndEvilInputFamily::Unknown && NewFamily != ActiveInputFamily) {
        ActiveInputFamily = NewFamily;
        OnActiveInputFamilyChanged(NewFamily);
    }
}

void AGoodAndEvilCharacter::SetupPlayerInputComponent(UInputComponent* Input) {
    Super::SetupPlayerInputComponent(Input);
    check(Input);

    if (UEnhancedInputComponent* Enhanced = Cast<UEnhancedInputComponent>(Input)) {
        Enhanced->BindAction(MoveForwardAction, ETriggerEvent::Triggered, this, &AGoodAndEvilCharacter::HandleMoveForward);
        Enhanced->BindAction(MoveRightAction, ETriggerEvent::Triggered, this, &AGoodAndEvilCharacter::HandleMoveRight);
        Enhanced->BindAction(TurnAction, ETriggerEvent::Triggered, this, &AGoodAndEvilCharacter::HandleTurn);
        Enhanced->BindAction(LookUpAction, ETriggerEvent::Triggered, this, &AGoodAndEvilCharacter::HandleLookUp);
        Enhanced->BindAction(JumpAction, ETriggerEvent::Started, this, &AGoodAndEvilCharacter::HandleJumpStarted);
        Enhanced->BindAction(JumpAction, ETriggerEvent::Completed, this, &AGoodAndEvilCharacter::HandleJumpCompleted);
        Enhanced->BindAction(JumpAction, ETriggerEvent::Canceled, this, &AGoodAndEvilCharacter::HandleJumpCompleted);
        Enhanced->BindAction(InteractAction, ETriggerEvent::Started, this, &AGoodAndEvilCharacter::HandleInteract);
        Enhanced->BindAction(SettingsAction, ETriggerEvent::Started, this, &AGoodAndEvilCharacter::HandleToggleSettings);
    } else {
        UE_LOG(LogTemp, Error, TEXT("GOOD AND EVIL requires EnhancedInputComponent; check DefaultInput.ini."));
    }

    Input->BindTouch(IE_Pressed, this, &AGoodAndEvilCharacter::TouchStarted);
    Input->BindTouch(IE_Repeat, this, &AGoodAndEvilCharacter::TouchMoved);
    Input->BindTouch(IE_Released, this, &AGoodAndEvilCharacter::TouchEnded);
}

void AGoodAndEvilCharacter::HandleMoveForward(const FInputActionValue& Value) {
    ApplyMovementIntent(FVector2D(0.0f, Value.Get<float>()));
}

void AGoodAndEvilCharacter::HandleMoveRight(const FInputActionValue& Value) {
    ApplyMovementIntent(FVector2D(Value.Get<float>(), 0.0f));
}

void AGoodAndEvilCharacter::HandleTurn(const FInputActionValue& Value) {
    ApplyLookIntent(FVector2D(Value.Get<float>(), 0.0f));
}

void AGoodAndEvilCharacter::HandleLookUp(const FInputActionValue& Value) {
    ApplyLookIntent(FVector2D(0.0f, Value.Get<float>()));
}

void AGoodAndEvilCharacter::ApplyMovementIntent(const FVector2D& Value) {
    if (!Controller || Value.IsNearlyZero()) {
        return;
    }

    FVector2D Adjusted = Value;
    if (ActiveInputFamily == EGoodAndEvilInputFamily::Touch) {
        const UGoodAndEvilUserSettings* Preferences = UGoodAndEvilUserSettings::Get();
        const float DeadZone = Preferences ? Preferences->GetTouchMovementDeadZone() : 0.12f;
        const float Magnitude = Adjusted.Size();
        if (Magnitude <= DeadZone) {
            return;
        }
        Adjusted = Adjusted.GetSafeNormal() *
            FMath::Clamp((Magnitude - DeadZone) / FMath::Max(0.001f, 1.0f - DeadZone), 0.0f, 1.0f);
    }

    const FRotator YawRotation(0.0f, Controller->GetControlRotation().Yaw, 0.0f);
    const FRotationMatrix RotationMatrix(YawRotation);
    AddMovementInput(RotationMatrix.GetUnitAxis(EAxis::X), Adjusted.Y);
    AddMovementInput(RotationMatrix.GetUnitAxis(EAxis::Y), Adjusted.X);
}

void AGoodAndEvilCharacter::ApplyLookIntent(const FVector2D& Value) {
    FVector2D Adjusted = Value;
    if (ActiveInputFamily == EGoodAndEvilInputFamily::Touch) {
        const UGoodAndEvilUserSettings* Preferences = UGoodAndEvilUserSettings::Get();
        if (Preferences) {
            Adjusted *= Preferences->GetTouchCameraSensitivity();
            if (Preferences->GetInvertTouchLookY()) {
                Adjusted.Y *= -1.0f;
            }
        }
    }
    AddControllerYawInput(Adjusted.X);
    AddControllerPitchInput(Adjusted.Y);
}

void AGoodAndEvilCharacter::HandleJumpStarted() {
    Jump();
}

void AGoodAndEvilCharacter::HandleJumpCompleted() {
    StopJumping();
}

void AGoodAndEvilCharacter::HandleToggleSettings() {
    if (InputSettingsWidget) {
        InputSettingsWidget->ToggleSettings();
    }
}

void AGoodAndEvilCharacter::RequestJumpFromTouch() {
    Jump();
}

void AGoodAndEvilCharacter::RequestInteractFromTouch() {
    HandleInteract();
}

void AGoodAndEvilCharacter::RequestSettingsFromTouch() {
    HandleToggleSettings();
}

void AGoodAndEvilCharacter::CancelTransientInput() {
    // Clear transient pointer/action state whenever focus or a device is lost.
    if (bTouchGestureHolding) {
        OnTouchGestureRecognized(EGoodAndEvilTouchGesture::Cancelled,
                                 TouchGestureStart, TouchGestureLast, 0.0f);
    }
    bTouchGestureActive = false;
    bTouchGestureHolding = false;
    bTouchGestureDragging = false;
    TouchGestureStart = FVector2D::ZeroVector;
    TouchGestureLast = FVector2D::ZeroVector;
    TouchGestureStartedAtSeconds = 0.0f;
    StopJumping();
    ConsumeMovementInputVector();
}

void AGoodAndEvilCharacter::HandleInteract() {
    if (!FollowCamera) {
        return;
    }

    const FVector Start = FollowCamera->GetComponentLocation();
    const FVector End = Start + FollowCamera->GetForwardVector() * InteractionTraceDistance;
    FHitResult Hit;
    FCollisionQueryParams Params(SCENE_QUERY_STAT(PlayerInteraction), false, this);
    Params.AddIgnoredActor(this);

    if (GetWorld()->LineTraceSingleByChannel(Hit, Start, End, ECC_Visibility, Params)) {
        AActor* Target = Hit.GetActor();
        if (IsValid(Target) &&
            Target->GetClass()->ImplementsInterface(UGoodAndEvilWorldInteractable::StaticClass()) &&
            IGoodAndEvilWorldInteractable::Execute_CanInteract(Target, this)) {
            IGoodAndEvilWorldInteractable::Execute_Interact(Target, this);
        }
    }
}

void AGoodAndEvilCharacter::TouchStarted(ETouchIndex::Type Finger, FVector Location) {
    const UGoodAndEvilUserSettings* Preferences = UGoodAndEvilUserSettings::Get();
    const bool bTouchEnabled = Preferences
        ? Preferences->GetTouchControlsEnabled()
        : bTouchControlsEnabled;
    if (!bTouchEnabled || bTouchControlsSuspended || bTouchGestureActive) {
        return;
    }

    const FVector2D Position(Location.X, Location.Y);
    FVector2D ViewportSize = FVector2D::ZeroVector;
    if (GEngine && GEngine->GameViewport) {
        GEngine->GameViewport->GetViewportSize(ViewportSize);
    }

    // Reserve the left side for movement and the outer-right/lower side
    // for the camera stick. Gestures are accepted only in the clear central
    // strip so a normal camera-stick drag cannot accidentally become a jump.
    const bool bInsideGestureLane =
        ViewportSize.X > 0.0f && ViewportSize.Y > 0.0f &&
        Position.X >= ViewportSize.X * 0.54f &&
        Position.X <= ViewportSize.X * 0.66f &&
        Position.Y >= ViewportSize.Y * 0.16f &&
        Position.Y <= ViewportSize.Y * 0.66f;
    if (!bInsideGestureLane) {
        return;
    }

    bTouchGestureActive = true;
    bTouchGestureHolding = false;
    bTouchGestureDragging = false;
    TouchGestureFinger = Finger;
    TouchGestureStart = Position;
    TouchGestureLast = Position;
    TouchGestureStartedAtSeconds = GetWorld() ? GetWorld()->GetTimeSeconds() : 0.0f;
}

void AGoodAndEvilCharacter::TouchMoved(ETouchIndex::Type Finger, FVector Location) {
    if (!bTouchGestureActive || Finger != TouchGestureFinger) {
        return;
    }

    const FVector2D Position(Location.X, Location.Y);
    const FVector2D Delta = Position - TouchGestureStart;
    TouchGestureLast = Position;
    const float Drift = Delta.Size();
    const float Elapsed = GetWorld()
        ? GetWorld()->GetTimeSeconds() - TouchGestureStartedAtSeconds
        : 0.0f;

    if (bTouchGestureHolding && Drift > 18.0f) {
        bTouchGestureHolding = false;
        OnTouchGestureRecognized(EGoodAndEvilTouchGesture::HoldEnded,
                                 TouchGestureStart, Position, Elapsed);
    }

    if (!bTouchGestureDragging && !bTouchGestureHolding && Drift >= 10.0f) {
        bTouchGestureDragging = true;
        OnTouchGestureRecognized(EGoodAndEvilTouchGesture::DragStarted,
                                 TouchGestureStart, Position, Elapsed);
    } else if (bTouchGestureDragging) {
        OnTouchGestureRecognized(EGoodAndEvilTouchGesture::DragUpdated,
                                 TouchGestureStart, Position, Elapsed);
    }
}

void AGoodAndEvilCharacter::TouchEnded(ETouchIndex::Type Finger, FVector Location) {
    if (!bTouchGestureActive || Finger != TouchGestureFinger) {
        return;
    }

    const FVector2D Released(Location.X, Location.Y);
    const FVector2D Delta = Released - TouchGestureStart;
    const float Elapsed = GetWorld()
        ? GetWorld()->GetTimeSeconds() - TouchGestureStartedAtSeconds
        : 1.0f;

    if (bTouchGestureHolding) {
        OnTouchGestureRecognized(EGoodAndEvilTouchGesture::HoldEnded,
                                 TouchGestureStart, Released, Elapsed);
    } else if (bTouchGestureDragging) {
        if (Delta.Size() >= TouchSwipeJumpDistance &&
            Elapsed <= TouchGestureMaxDurationSeconds) {
            OnTouchGestureRecognized(EGoodAndEvilTouchGesture::Swipe,
                                     TouchGestureStart, Released, Elapsed);
            if (Delta.Y <= -TouchSwipeJumpDistance &&
                FMath::Abs(Delta.X) <= TouchSwipeJumpDistance * 0.8f) {
                Jump();
            }
        } else {
            OnTouchGestureRecognized(EGoodAndEvilTouchGesture::DragEnded,
                                     TouchGestureStart, Released, Elapsed);
        }
    } else if (Delta.Size() <= TouchTapMaxDistance && Elapsed <= 0.28f) {
        OnTouchGestureRecognized(EGoodAndEvilTouchGesture::Tap,
                                 TouchGestureStart, Released, Elapsed);
        RequestInteractFromTouch();
    } else if (Delta.Size() >= TouchSwipeJumpDistance &&
               Elapsed <= TouchGestureMaxDurationSeconds) {
        OnTouchGestureRecognized(EGoodAndEvilTouchGesture::Swipe,
                                 TouchGestureStart, Released, Elapsed);
        if (Delta.Y <= -TouchSwipeJumpDistance &&
            FMath::Abs(Delta.X) <= TouchSwipeJumpDistance * 0.8f) {
            Jump();
        }
    }

    bTouchGestureActive = false;
    bTouchGestureHolding = false;
    bTouchGestureDragging = false;
    TouchGestureStart = FVector2D::ZeroVector;
    TouchGestureLast = FVector2D::ZeroVector;
}
