#include "GoodAndEvilCharacter.h"

#include "Camera/CameraComponent.h"
#include "Components/CapsuleComponent.h"
#include "GameFramework/CharacterMovementComponent.h"
#include "GameFramework/SpringArmComponent.h"
#include "GameFramework/Controller.h"
#include "Components/InputComponent.h"
#include "GameFramework/PlayerController.h"

namespace
{
    constexpr float TouchMoveRadius = 110.0f;
    constexpr float TouchLookSensitivity = 0.12f;
    constexpr float TouchDeadZone = 12.0f;
}

AGoodAndEvilCharacter::AGoodAndEvilCharacter()
{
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
}

void AGoodAndEvilCharacter::Tick(float DeltaSeconds)
{
    Super::Tick(DeltaSeconds);
    UpdateTouchControls(DeltaSeconds);
}

void AGoodAndEvilCharacter::SetupPlayerInputComponent(UInputComponent* PlayerInputComponent)
{
    Super::SetupPlayerInputComponent(PlayerInputComponent);

    check(PlayerInputComponent);

    PlayerInputComponent->BindAxis(TEXT("MoveForward"), this, &AGoodAndEvilCharacter::MoveForward);
    PlayerInputComponent->BindAxis(TEXT("MoveRight"), this, &AGoodAndEvilCharacter::MoveRight);
    PlayerInputComponent->BindAxis(TEXT("Turn"), this, &AGoodAndEvilCharacter::TurnCamera);
    PlayerInputComponent->BindAxis(TEXT("LookUp"), this, &AGoodAndEvilCharacter::LookUpCamera);
    PlayerInputComponent->BindAction(TEXT("Jump"), IE_Pressed, this, &ACharacter::Jump);
    PlayerInputComponent->BindAction(TEXT("Jump"), IE_Released, this, &ACharacter::StopJumping);

    PlayerInputComponent->BindTouch(IE_Pressed, this, &AGoodAndEvilCharacter::TouchStarted);
    PlayerInputComponent->BindTouch(IE_Released, this, &AGoodAndEvilCharacter::TouchEnded);
}

void AGoodAndEvilCharacter::MoveForward(float Value)
{
    if (Controller && !FMath::IsNearlyZero(Value))
    {
        const FRotator YawRotation(0.0f, Controller->GetControlRotation().Yaw, 0.0f);
        AddMovementInput(FRotationMatrix(YawRotation).GetUnitAxis(EAxis::X), Value);
    }
}

void AGoodAndEvilCharacter::MoveRight(float Value)
{
    if (Controller && !FMath::IsNearlyZero(Value))
    {
        const FRotator YawRotation(0.0f, Controller->GetControlRotation().Yaw, 0.0f);
        AddMovementInput(FRotationMatrix(YawRotation).GetUnitAxis(EAxis::Y), Value);
    }
}

void AGoodAndEvilCharacter::TurnCamera(float Value)
{
    AddControllerYawInput(Value);
}

void AGoodAndEvilCharacter::LookUpCamera(float Value)
{
    AddControllerPitchInput(Value);
}

void AGoodAndEvilCharacter::TouchStarted(ETouchIndex::Type FingerIndex, FVector Location)
{
    APlayerController* PlayerController = Cast<APlayerController>(Controller);
    if (!PlayerController)
    {
        return;
    }

    int32 ViewportWidth = 0;
    int32 ViewportHeight = 0;
    PlayerController->GetViewportSize(ViewportWidth, ViewportHeight);
    if (ViewportWidth <= 0 || ViewportHeight <= 0)
    {
        return;
    }

    const FVector2D TouchPosition(Location.X, Location.Y);
    if (TouchPosition.X < static_cast<float>(ViewportWidth) * 0.5f && !bLeftTouchActive)
    {
        bLeftTouchActive = true;
        LeftTouchFinger = FingerIndex;
        LeftTouchOrigin = TouchPosition;
    }
    else if (TouchPosition.X >= static_cast<float>(ViewportWidth) * 0.5f && !bRightTouchActive)
    {
        bRightTouchActive = true;
        RightTouchFinger = FingerIndex;
        RightTouchPrevious = TouchPosition;
    }
}

void AGoodAndEvilCharacter::TouchEnded(ETouchIndex::Type FingerIndex, FVector Location)
{
    if (bLeftTouchActive && FingerIndex == LeftTouchFinger)
    {
        bLeftTouchActive = false;
    }
    if (bRightTouchActive && FingerIndex == RightTouchFinger)
    {
        bRightTouchActive = false;
    }
}

void AGoodAndEvilCharacter::UpdateTouchControls(float DeltaSeconds)
{
    APlayerController* PlayerController = Cast<APlayerController>(Controller);
    if (!PlayerController)
    {
        return;
    }

    if (bLeftTouchActive)
    {
        float X = 0.0f;
        float Y = 0.0f;
        bool bPressed = false;
        PlayerController->GetInputTouchState(LeftTouchFinger, X, Y, bPressed);
        if (bPressed)
        {
            const FVector2D Current(X, Y);
            FVector2D Stick = (Current - LeftTouchOrigin) / TouchMoveRadius;
            Stick.Y *= -1.0f;
            Stick = Stick.GetClampedToMaxSize(1.0f);
            if (Stick.Size() < (TouchDeadZone / TouchMoveRadius))
            {
                Stick = FVector2D::ZeroVector;
            }
            MoveForward(Stick.Y);
            MoveRight(Stick.X);
        }
        else
        {
            bLeftTouchActive = false;
        }
    }

    if (bRightTouchActive)
    {
        float X = 0.0f;
        float Y = 0.0f;
        bool bPressed = false;
        PlayerController->GetInputTouchState(RightTouchFinger, X, Y, bPressed);
        if (bPressed)
        {
            const FVector2D Current(X, Y);
            const FVector2D Delta = Current - RightTouchPrevious;
            AddControllerYawInput(Delta.X * TouchLookSensitivity);
            AddControllerPitchInput(-Delta.Y * TouchLookSensitivity);
            RightTouchPrevious = Current;
        }
        else
        {
            bRightTouchActive = false;
        }
    }
}
