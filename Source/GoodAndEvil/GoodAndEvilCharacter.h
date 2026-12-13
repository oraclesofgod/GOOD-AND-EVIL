#pragma once
#include "CoreMinimal.h"
#include "GameFramework/Character.h"
#include "GoodAndEvilCharacter.generated.h"
class UCameraComponent;
class USpringArmComponent;
class UInputAction;
class UInputMappingContext;
struct FInputActionValue;
UCLASS()
class GOODANDEVIL_API AGoodAndEvilCharacter : public ACharacter
{
    GENERATED_BODY()
public:
    AGoodAndEvilCharacter();
    virtual void Tick(float DeltaSeconds) override;
    virtual void PawnClientRestart() override;
    virtual void UnPossessed() override;
    virtual void EndPlay(const EEndPlayReason::Type EndPlayReason) override;
protected:
    virtual void SetupPlayerInputComponent(UInputComponent* PlayerInputComponent) override;
private:
    void CreateRuntimeInputContext();
    void AddPlayerInputContext();
    void RemovePlayerInputContext();
    void HandleMoveForward(const FInputActionValue& Value);
    void HandleMoveRight(const FInputActionValue& Value);
    void HandleTurn(const FInputActionValue& Value);
    void HandleLookUp(const FInputActionValue& Value);
    void ApplyMovementIntent(const FVector2D& Value);
    void ApplyLookIntent(const FVector2D& Value);
    void HandleJumpStarted();
    void HandleJumpCompleted();
    void HandleInteract();
    void TouchStarted(ETouchIndex::Type FingerIndex, FVector Location);
    void TouchEnded(ETouchIndex::Type FingerIndex, FVector Location);
    void UpdateTouchControls();
    UPROPERTY(VisibleAnywhere, Category="Camera")
    TObjectPtr<USpringArmComponent> CameraBoom;
    UPROPERTY(VisibleAnywhere, Category="Camera")
    TObjectPtr<UCameraComponent> FollowCamera;
    UPROPERTY(Transient) TObjectPtr<UInputMappingContext> PlayerMappingContext;
    UPROPERTY(Transient) TObjectPtr<UInputAction> MoveForwardAction;
    UPROPERTY(Transient) TObjectPtr<UInputAction> MoveRightAction;
    UPROPERTY(Transient) TObjectPtr<UInputAction> TurnAction;
    UPROPERTY(Transient) TObjectPtr<UInputAction> LookUpAction;
    UPROPERTY(Transient) TObjectPtr<UInputAction> JumpAction;
    UPROPERTY(Transient) TObjectPtr<UInputAction> InteractAction;
    bool bLeftTouchActive=false;
    bool bRightTouchActive=false;
    FVector2D LeftTouchOrigin=FVector2D::ZeroVector;
    FVector2D RightTouchPrevious=FVector2D::ZeroVector;
    FVector2D RightTouchStart=FVector2D::ZeroVector;
    float RightTouchStartedAtSeconds=0.0f;
    ETouchIndex::Type LeftTouchFinger=ETouchIndex::Touch1;
    ETouchIndex::Type RightTouchFinger=ETouchIndex::Touch2;
    bool bPlayerInputContextAdded=false;
};
