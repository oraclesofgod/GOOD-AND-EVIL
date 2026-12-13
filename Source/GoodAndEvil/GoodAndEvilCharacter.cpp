#include "GoodAndEvilCharacter.h"
#include "Camera/CameraComponent.h"
#include "Components/CapsuleComponent.h"
#include "EnhancedInputComponent.h"
#include "EnhancedInputSubsystems.h"
#include "Engine/LocalPlayer.h"
#include "GameFramework/CharacterMovementComponent.h"
#include "GameFramework/Controller.h"
#include "GameFramework/PlayerController.h"
#include "GameFramework/SpringArmComponent.h"
#include "InputAction.h"
#include "InputMappingContext.h"
#include "InputModifiers.h"
#include "InputCoreTypes.h"
#include "GoodAndEvilWorldInteractable.h"
namespace {
constexpr float TouchMoveRadius=110.0f, TouchLookSensitivity=0.12f, TouchDeadZone=12.0f, InteractionTraceDistance=300.0f;
UInputAction* MakeAxis(UObject* Outer,const FName Name){UInputAction* A=NewObject<UInputAction>(Outer,Name);A->ValueType=EInputActionValueType::Axis1D;return A;}
void MapNegated(UInputMappingContext* C,UInputAction* A,const FKey K){FEnhancedActionKeyMapping& M=C->MapKey(A,K);UInputModifierNegate* N=NewObject<UInputModifierNegate>(C);N->bX=true;N->bY=false;N->bZ=false;M.Modifiers.Add(N);}
}
AGoodAndEvilCharacter::AGoodAndEvilCharacter(){
 PrimaryActorTick.bCanEverTick=true; GetCapsuleComponent()->InitCapsuleSize(42.0f,96.0f);
 bUseControllerRotationPitch=false;bUseControllerRotationYaw=false;bUseControllerRotationRoll=false;
 UCharacterMovementComponent* M=GetCharacterMovement();M->bOrientRotationToMovement=true;M->RotationRate=FRotator(0,540,0);M->JumpZVelocity=520;M->AirControl=0.30f;M->MaxWalkSpeed=420;
 CameraBoom=CreateDefaultSubobject<USpringArmComponent>(TEXT("CameraBoom"));CameraBoom->SetupAttachment(RootComponent);CameraBoom->TargetArmLength=360;CameraBoom->SocketOffset=FVector(0,55,65);CameraBoom->bUsePawnControlRotation=true;CameraBoom->bEnableCameraLag=true;CameraBoom->CameraLagSpeed=10;CameraBoom->bDoCollisionTest=true;
 FollowCamera=CreateDefaultSubobject<UCameraComponent>(TEXT("FollowCamera"));FollowCamera->SetupAttachment(CameraBoom,USpringArmComponent::SocketName);FollowCamera->bUsePawnControlRotation=false;
 CreateRuntimeInputContext();
}
void AGoodAndEvilCharacter::CreateRuntimeInputContext(){
 PlayerMappingContext=NewObject<UInputMappingContext>(this,TEXT("IMC_PlayerOnFoot_Runtime"));
 MoveForwardAction=MakeAxis(this,TEXT("IA_MoveForward_Runtime"));MoveRightAction=MakeAxis(this,TEXT("IA_MoveRight_Runtime"));TurnAction=MakeAxis(this,TEXT("IA_Turn_Runtime"));LookUpAction=MakeAxis(this,TEXT("IA_LookUp_Runtime"));
 JumpAction=NewObject<UInputAction>(this,TEXT("IA_Jump_Runtime"));JumpAction->ValueType=EInputActionValueType::Boolean;
 InteractAction=NewObject<UInputAction>(this,TEXT("IA_Interact_Runtime"));InteractAction->ValueType=EInputActionValueType::Boolean;
 if(!PlayerMappingContext)return;
 PlayerMappingContext->MapKey(MoveForwardAction,EKeys::W);MapNegated(PlayerMappingContext,MoveForwardAction,EKeys::S);PlayerMappingContext->MapKey(MoveForwardAction,EKeys::Gamepad_LeftY);
 PlayerMappingContext->MapKey(MoveRightAction,EKeys::D);MapNegated(PlayerMappingContext,MoveRightAction,EKeys::A);PlayerMappingContext->MapKey(MoveRightAction,EKeys::Gamepad_LeftX);
 PlayerMappingContext->MapKey(TurnAction,EKeys::MouseX);PlayerMappingContext->MapKey(TurnAction,EKeys::Gamepad_RightX);
 MapNegated(PlayerMappingContext,LookUpAction,EKeys::MouseY);MapNegated(PlayerMappingContext,LookUpAction,EKeys::Gamepad_RightY);
 PlayerMappingContext->MapKey(JumpAction,EKeys::SpaceBar);PlayerMappingContext->MapKey(JumpAction,EKeys::Gamepad_FaceButton_Bottom);
 PlayerMappingContext->MapKey(InteractAction,EKeys::E);PlayerMappingContext->MapKey(InteractAction,EKeys::Gamepad_FaceButton_Right);
}
void AGoodAndEvilCharacter::PawnClientRestart(){Super::PawnClientRestart();AddPlayerInputContext();}
void AGoodAndEvilCharacter::AddPlayerInputContext(){
 APlayerController* PC=Cast<APlayerController>(Controller);if(!PC||!PlayerMappingContext)return;
 ULocalPlayer* LP=PC->GetLocalPlayer();UEnhancedInputLocalPlayerSubsystem* S=LP?ULocalPlayer::GetSubsystem<UEnhancedInputLocalPlayerSubsystem>(LP):nullptr;
 if(S){S->RemoveMappingContext(PlayerMappingContext);S->AddMappingContext(PlayerMappingContext,0);bPlayerInputContextAdded=true;}
}
void AGoodAndEvilCharacter::RemovePlayerInputContext(){
 APlayerController* PC=Cast<APlayerController>(Controller);ULocalPlayer* LP=PC?PC->GetLocalPlayer():nullptr;UEnhancedInputLocalPlayerSubsystem* S=LP?ULocalPlayer::GetSubsystem<UEnhancedInputLocalPlayerSubsystem>(LP):nullptr;
 if(S&&PlayerMappingContext&&bPlayerInputContextAdded)S->RemoveMappingContext(PlayerMappingContext);bPlayerInputContextAdded=false;
}
void AGoodAndEvilCharacter::UnPossessed(){RemovePlayerInputContext();Super::UnPossessed();}
void AGoodAndEvilCharacter::EndPlay(const EEndPlayReason::Type Reason){RemovePlayerInputContext();Super::EndPlay(Reason);}
void AGoodAndEvilCharacter::Tick(float DeltaSeconds){Super::Tick(DeltaSeconds);UpdateTouchControls();}
void AGoodAndEvilCharacter::SetupPlayerInputComponent(UInputComponent* Input){
 Super::SetupPlayerInputComponent(Input);check(Input);
 if(UEnhancedInputComponent* E=Cast<UEnhancedInputComponent>(Input)){
  E->BindAction(MoveForwardAction,ETriggerEvent::Triggered,this,&AGoodAndEvilCharacter::HandleMoveForward);
  E->BindAction(MoveRightAction,ETriggerEvent::Triggered,this,&AGoodAndEvilCharacter::HandleMoveRight);
  E->BindAction(TurnAction,ETriggerEvent::Triggered,this,&AGoodAndEvilCharacter::HandleTurn);
  E->BindAction(LookUpAction,ETriggerEvent::Triggered,this,&AGoodAndEvilCharacter::HandleLookUp);
  E->BindAction(JumpAction,ETriggerEvent::Started,this,&AGoodAndEvilCharacter::HandleJumpStarted);
  E->BindAction(JumpAction,ETriggerEvent::Completed,this,&AGoodAndEvilCharacter::HandleJumpCompleted);
  E->BindAction(JumpAction,ETriggerEvent::Canceled,this,&AGoodAndEvilCharacter::HandleJumpCompleted);
  E->BindAction(InteractAction,ETriggerEvent::Started,this,&AGoodAndEvilCharacter::HandleInteract);
 }else{UE_LOG(LogTemp,Error,TEXT("GOOD AND EVIL requires EnhancedInputComponent; check DefaultEngine.ini."));}
 Input->BindTouch(IE_Pressed,this,&AGoodAndEvilCharacter::TouchStarted);Input->BindTouch(IE_Released,this,&AGoodAndEvilCharacter::TouchEnded);
}
void AGoodAndEvilCharacter::HandleMoveForward(const FInputActionValue& V){ApplyMovementIntent(FVector2D(0,V.Get<float>()));}
void AGoodAndEvilCharacter::HandleMoveRight(const FInputActionValue& V){ApplyMovementIntent(FVector2D(V.Get<float>(),0));}
void AGoodAndEvilCharacter::HandleTurn(const FInputActionValue& V){ApplyLookIntent(FVector2D(V.Get<float>(),0));}
void AGoodAndEvilCharacter::HandleLookUp(const FInputActionValue& V){ApplyLookIntent(FVector2D(0,V.Get<float>()));}
void AGoodAndEvilCharacter::ApplyMovementIntent(const FVector2D& V){
 if(!Controller||V.IsNearlyZero())return;const FRotator R(0,Controller->GetControlRotation().Yaw,0);
 AddMovementInput(FRotationMatrix(R).GetUnitAxis(EAxis::X),V.Y);AddMovementInput(FRotationMatrix(R).GetUnitAxis(EAxis::Y),V.X);
}
void AGoodAndEvilCharacter::ApplyLookIntent(const FVector2D& V){AddControllerYawInput(V.X);AddControllerPitchInput(V.Y);}
void AGoodAndEvilCharacter::HandleJumpStarted(){Jump();}
void AGoodAndEvilCharacter::HandleJumpCompleted(){StopJumping();}
void AGoodAndEvilCharacter::HandleInteract(){
 if(!FollowCamera)return;const FVector Start=FollowCamera->GetComponentLocation(),End=Start+FollowCamera->GetForwardVector()*InteractionTraceDistance;FHitResult Hit;
 FCollisionQueryParams Params(SCENE_QUERY_STAT(PlayerInteraction),false,this);Params.AddIgnoredActor(this);
 if(GetWorld()->LineTraceSingleByChannel(Hit,Start,End,ECC_Visibility,Params)){AActor* Target=Hit.GetActor();if(IsValid(Target)&&Target->GetClass()->ImplementsInterface(UGoodAndEvilWorldInteractable::StaticClass())&&IGoodAndEvilWorldInteractable::Execute_CanInteract(Target,this))IGoodAndEvilWorldInteractable::Execute_Interact(Target,this);}
}
void AGoodAndEvilCharacter::TouchStarted(ETouchIndex::Type Finger,FVector Location){
 APlayerController* PC=Cast<APlayerController>(Controller);if(!PC)return;int32 W=0,H=0;PC->GetViewportSize(W,H);if(W<=0||H<=0)return;const FVector2D P(Location.X,Location.Y);
 if(P.X<float(W)*0.5f&&!bLeftTouchActive){bLeftTouchActive=true;LeftTouchFinger=Finger;LeftTouchOrigin=P;}
 else if(P.X>=float(W)*0.5f&&!bRightTouchActive){bRightTouchActive=true;RightTouchFinger=Finger;RightTouchPrevious=P;RightTouchStart=P;RightTouchStartedAtSeconds=GetWorld()?GetWorld()->GetTimeSeconds():0.0f;}
}
void AGoodAndEvilCharacter::TouchEnded(ETouchIndex::Type Finger,FVector Location){
 if(bLeftTouchActive&&Finger==LeftTouchFinger)bLeftTouchActive=false;
 if(bRightTouchActive&&Finger==RightTouchFinger){
  const FVector2D Released(Location.X,Location.Y);
  const float Elapsed=GetWorld()?GetWorld()->GetTimeSeconds()-RightTouchStartedAtSeconds:1.0f;
  if(FVector2D::Distance(RightTouchStart,Released)<=14.0f&&Elapsed<=0.28f)HandleInteract();
  bRightTouchActive=false;
 }
}
void AGoodAndEvilCharacter::UpdateTouchControls(){
 APlayerController* PC=Cast<APlayerController>(Controller);if(!PC)return;
 if(bLeftTouchActive){float X=0,Y=0;bool Pressed=false;PC->GetInputTouchState(LeftTouchFinger,X,Y,Pressed);if(Pressed){FVector2D Stick=(FVector2D(X,Y)-LeftTouchOrigin)/TouchMoveRadius;Stick.Y*=-1;Stick=Stick.GetClampedToMaxSize(1);if(Stick.Size()<TouchDeadZone/TouchMoveRadius)Stick=FVector2D::ZeroVector;ApplyMovementIntent(Stick);}else bLeftTouchActive=false;}
 if(bRightTouchActive){float X=0,Y=0;bool Pressed=false;PC->GetInputTouchState(RightTouchFinger,X,Y,Pressed);if(Pressed){const FVector2D P(X,Y),D=P-RightTouchPrevious;ApplyLookIntent(FVector2D(D.X*TouchLookSensitivity,-D.Y*TouchLookSensitivity));RightTouchPrevious=P;}else bRightTouchActive=false;}
}
