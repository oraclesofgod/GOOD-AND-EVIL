#include "GoodAndEvilCharacter.h"
#include "Camera/CameraComponent.h"
#include "Components/CapsuleComponent.h"
#include "Engine/Engine.h"
#include "Engine/GameViewportClient.h"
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

FTouchInputControl MakeTouchButton(const FTouchInputControl& TextureSource,
                                   const FKey Key, const FVector2D Center,
                                   const FVector2D Size) {
    FTouchInputControl Button;
    Button.MainInputKey = Key;
    Button.bTreatAsButton = true;
    Button.Center = Center;
    Button.InteractionSize = Size;
    Button.VisualSize = Size;
    Button.ThumbSize = Size * 0.72f;
    Button.InputScale = FVector2D(1.0f, 1.0f);
    Button.Image1 = TextureSource.Image1;
    Button.Image2 = TextureSource.Image2;
    return Button;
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
}

void AGoodAndEvilCharacter::PawnClientRestart() {
    Super::PawnClientRestart();
    AddPlayerInputContext();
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
    if (!bTouchControlsEnabled) {
        return;
    }

    APlayerController* PlayerController = Cast<APlayerController>(Controller);
    if (!PlayerController) {
        return;
    }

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
            const FTouchInputControl TextureSource = RuntimeTouchInterface->Controls[0];

            // These visible controls feed the same Space/E mappings used by
            // keyboard and the corresponding semantic Enhanced Input actions.
            RuntimeTouchInterface->Controls.Add(
                MakeTouchButton(TextureSource, EKeys::SpaceBar,
                                FVector2D(0.84f, 0.78f), FVector2D(0.075f, 0.075f)));
            RuntimeTouchInterface->Controls.Add(
                MakeTouchButton(TextureSource, EKeys::E,
                                FVector2D(0.94f, 0.62f), FVector2D(0.075f, 0.075f)));
            RuntimeTouchInterface->InactiveOpacity = 0.58f;
            RuntimeTouchInterface->ActiveOpacity = 0.92f;
            RuntimeTouchInterface->StartupDelay = 0.0f;
            RuntimeTouchInterface->TimeUntilDeactive = 0.0f;
        }
    }

    if (RuntimeTouchInterface) {
        PlayerController->ActivateTouchInterface(RuntimeTouchInterface);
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
    } else {
        UE_LOG(LogTemp, Error, TEXT("GOOD AND EVIL requires EnhancedInputComponent; check DefaultInput.ini."));
    }

    Input->BindTouch(IE_Pressed, this, &AGoodAndEvilCharacter::TouchStarted);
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

    const FRotator YawRotation(0.0f, Controller->GetControlRotation().Yaw, 0.0f);
    const FRotationMatrix RotationMatrix(YawRotation);
    AddMovementInput(RotationMatrix.GetUnitAxis(EAxis::X), Value.Y);
    AddMovementInput(RotationMatrix.GetUnitAxis(EAxis::Y), Value.X);
}

void AGoodAndEvilCharacter::ApplyLookIntent(const FVector2D& Value) {
    AddControllerYawInput(Value.X);
    AddControllerPitchInput(Value.Y);
}

void AGoodAndEvilCharacter::HandleJumpStarted() {
    Jump();
}

void AGoodAndEvilCharacter::HandleJumpCompleted() {
    StopJumping();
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
    if (!bTouchControlsEnabled || bTouchGestureActive) {
        return;
    }

    const FVector2D Position(Location.X, Location.Y);
    FVector2D ViewportSize = FVector2D::ZeroVector;
    if (GEngine && GEngine->GameViewport) {
        GEngine->GameViewport->GetViewportSize(ViewportSize);
    }

    if (ViewportSize.X <= 0.0f || Position.X < ViewportSize.X * 0.5f) {
        return;
    }

    bTouchGestureActive = true;
    TouchGestureFinger = Finger;
    TouchGestureStart = Position;
    TouchGestureStartedAtSeconds = GetWorld() ? GetWorld()->GetTimeSeconds() : 0.0f;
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

    // A deliberate upward flick on the camera side is a quick jump gesture.
    // The visible Jump button remains the precise/accessibility alternative.
    if (Elapsed <= TouchGestureMaxDurationSeconds &&
        Delta.Y <= -TouchSwipeJumpDistance &&
        FMath::Abs(Delta.X) <= TouchSwipeJumpDistance * 0.8f) {
        Jump();
    }

    bTouchGestureActive = false;
}
