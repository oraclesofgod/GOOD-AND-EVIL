#pragma once

#include "CoreMinimal.h"
#include "GameFramework/Character.h"
#include "GoodAndEvilCharacter.generated.h"

class UCameraComponent;
class USpringArmComponent;

UCLASS()
class GOODANDEVIL_API AGoodAndEvilCharacter : public ACharacter
{
    GENERATED_BODY()

public:
    AGoodAndEvilCharacter();
    virtual void Tick(float DeltaSeconds) override;

protected:
    virtual void SetupPlayerInputComponent(UInputComponent* PlayerInputComponent) override;

private:
    void MoveForward(float Value);
    void MoveRight(float Value);
    void TurnCamera(float Value);
    void LookUpCamera(float Value);
    void TouchStarted(ETouchIndex::Type FingerIndex, FVector Location);
    void TouchEnded(ETouchIndex::Type FingerIndex, FVector Location);
    void UpdateTouchControls(float DeltaSeconds);

    UPROPERTY(VisibleAnywhere, Category = "Camera")
    TObjectPtr<USpringArmComponent> CameraBoom;

    UPROPERTY(VisibleAnywhere, Category = "Camera")
    TObjectPtr<UCameraComponent> FollowCamera;

    bool bLeftTouchActive = false;
    bool bRightTouchActive = false;
    FVector2D LeftTouchOrigin = FVector2D::ZeroVector;
    FVector2D RightTouchPrevious = FVector2D::ZeroVector;
    ETouchIndex::Type LeftTouchFinger = ETouchIndex::Touch1;
    ETouchIndex::Type RightTouchFinger = ETouchIndex::Touch2;
};
