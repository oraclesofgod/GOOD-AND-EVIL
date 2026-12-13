#pragma once

#include "CoreMinimal.h"
#include "GoodAndEvilInteractableActor.h"
#include "GoodAndEvilQuestObjectiveActor.generated.h"

/**
 * World interaction that completes one configured objective in an active quest.
 * Place this actor on a meaningful story object or location in a level.
 */
UCLASS(Blueprintable)
class GOODANDEVIL_API AGoodAndEvilQuestObjectiveActor : public AGoodAndEvilInteractableActor
{
    GENERATED_BODY()

public:
    virtual void Interact_Implementation(AActor* InteractingActor) override;

protected:
    UPROPERTY(EditInstanceOnly, BlueprintReadOnly, Category="Quest Objective")
    FName QuestId = NAME_None;

    UPROPERTY(EditInstanceOnly, BlueprintReadOnly, Category="Quest Objective")
    FName ObjectiveId = NAME_None;
};
