#pragma once

#include "CoreMinimal.h"
#include "GameFramework/Actor.h"
#include "GoodAndEvilWorldInteractable.h"
#include "GoodAndEvilInteractableActor.generated.h"

UCLASS(Blueprintable)
class GOODANDEVIL_API AGoodAndEvilInteractableActor : public AActor, public IGoodAndEvilWorldInteractable
{
    GENERATED_BODY()

public:
    AGoodAndEvilInteractableActor();

    virtual bool CanInteract_Implementation(AActor* InteractingActor) const override;
    virtual void Interact_Implementation(AActor* InteractingActor) override;

protected:
    UPROPERTY(EditAnywhere, BlueprintReadOnly, Category = "Interaction", meta = (ClampMin = "0.0"))
    float InteractionRange = 300.0f;

    UFUNCTION(BlueprintImplementableEvent, Category = "Interaction")
    void ReceiveInteraction(AActor* InteractingActor);
};
