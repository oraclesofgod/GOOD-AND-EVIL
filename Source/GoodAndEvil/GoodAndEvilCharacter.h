#pragma once
#include "CoreMinimal.h"
#include "GameFramework/Character.h"
#include "GoodAndEvilCharacter.generated.h"

class UCameraComponent;
class USpringArmComponent;
class UInputAction;
class UInputMappingContext;
class UTouchInterface;
class UGoodAndEvilInputSettingsWidget;
class UGoodAndEvilTouchHUDWidget;
struct FInputActionValue;

UENUM(BlueprintType)
enum class EGoodAndEvilTouchGesture : uint8
{
    Tap,
    HoldStarted,
    HoldEnded,
    Swipe,
    DragStarted,
    DragUpdated,
    DragEnded,
    Cancelled
};

UENUM(BlueprintType)
enum class EGoodAndEvilInputFamily : uint8
{
    Unknown UMETA(DisplayName="Unknown"),
    Touch UMETA(DisplayName="Touch"),
    KeyboardMouse UMETA(DisplayName="Keyboard and Mouse"),
    Gamepad UMETA(DisplayName="Gamepad")
};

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
    UFUNCTION(BlueprintCallable, Category="Input|Touch")
    void RefreshTouchControls();
    UFUNCTION(BlueprintCallable, Category="Input|Touch")
    void SetTouchControlsSuspended(bool bSuspended);
    UFUNCTION(BlueprintCallable, Category="Input|Touch")
    void RequestJumpFromTouch();
    UFUNCTION(BlueprintCallable, Category="Input|Touch")
    void RequestInteractFromTouch();
    UFUNCTION(BlueprintCallable, Category="Input|Touch")
    void RequestSettingsFromTouch();
    UFUNCTION(BlueprintCallable, Category="Input|Lifecycle")
    void CancelTransientInput();

    UPROPERTY(BlueprintReadOnly, Category="Input")
    EGoodAndEvilInputFamily ActiveInputFamily = EGoodAndEvilInputFamily::Unknown;

    UFUNCTION(BlueprintImplementableEvent, Category="Input")
    void OnActiveInputFamilyChanged(EGoodAndEvilInputFamily NewFamily);

    UFUNCTION(BlueprintImplementableEvent, Category="Input|Touch")
    void OnTouchGestureRecognized(EGoodAndEvilTouchGesture Gesture, FVector2D Start,
                                  FVector2D Current, float DurationSeconds);

protected:
    virtual void SetupPlayerInputComponent(UInputComponent* PlayerInputComponent) override;

private:
    void CreateRuntimeInputContext();
    void AddPlayerInputContext();
    void RemovePlayerInputContext();
    void ActivatePlayerTouchInterface();
    void DeactivatePlayerTouchInterface();
    void ApplyTouchInterfaceLayout();
    float GetResponsiveTouchScale(float UserScale) const;
    void UpdateActiveInputFamily();
    void HandleMoveForward(const FInputActionValue& Value);
    void HandleMoveRight(const FInputActionValue& Value);
    void HandleTurn(const FInputActionValue& Value);
    void HandleLookUp(const FInputActionValue& Value);
    void ApplyMovementIntent(const FVector2D& Value);
    void ApplyLookIntent(const FVector2D& Value);
    void HandleJumpStarted();
    void HandleJumpCompleted();
    void HandleInteract();
    void HandleToggleSettings();
    void TouchStarted(ETouchIndex::Type FingerIndex, FVector Location);
    void TouchMoved(ETouchIndex::Type FingerIndex, FVector Location);
    void TouchEnded(ETouchIndex::Type FingerIndex, FVector Location);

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
    UPROPERTY(Transient) TObjectPtr<UTouchInterface> RuntimeTouchInterface;
    UPROPERTY(Transient) TObjectPtr<UGoodAndEvilInputSettingsWidget> InputSettingsWidget;
    UPROPERTY(Transient) TObjectPtr<UGoodAndEvilTouchHUDWidget> TouchHUDWidget;
    UPROPERTY(Transient) TObjectPtr<UInputAction> SettingsAction;

    UPROPERTY(EditDefaultsOnly, Category="Input|Touch")
    bool bTouchControlsEnabled = true;
    UPROPERTY(EditDefaultsOnly, Category="Input|Touch", meta=(ClampMin="4.0", ClampMax="40.0"))
    float TouchTapMaxDistance = 14.0f;
    UPROPERTY(EditDefaultsOnly, Category="Input|Touch", meta=(ClampMin="30.0", ClampMax="300.0"))
    float TouchSwipeJumpDistance = 90.0f;
    UPROPERTY(EditDefaultsOnly, Category="Input|Touch", meta=(ClampMin="0.08", ClampMax="0.8"))
    float TouchGestureMaxDurationSeconds = 0.45f;

    float DeviceFamilyPollAccumulator = 0.0f;
    bool bTouchGestureActive = false;
    bool bTouchGestureHolding = false;
    bool bTouchGestureDragging = false;
    bool bTouchControlsSuspended = false;
    ETouchIndex::Type TouchGestureFinger = ETouchIndex::Touch1;
    FVector2D TouchGestureStart = FVector2D::ZeroVector;
    FVector2D TouchGestureLast = FVector2D::ZeroVector;
    float TouchGestureStartedAtSeconds = 0.0f;
    bool bPlayerInputContextAdded = false;
};
