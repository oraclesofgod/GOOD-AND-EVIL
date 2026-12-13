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

protected:
    virtual void SetupPlayerInputComponent(UInputComponent* PlayerInputComponent) override;

private:
    void MoveForward(float Value);
    void MoveRight(float Value);
    void TurnCamera(float Value);
    void LookUpCamera(float Value);

    UPROPERTY(VisibleAnywhere, Category = "Camera")
    TObjectPtr<USpringArmComponent> CameraBoom;

    UPROPERTY(VisibleAnywhere, Category = "Camera")
    TObjectPtr<UCameraComponent> FollowCamera;
};
