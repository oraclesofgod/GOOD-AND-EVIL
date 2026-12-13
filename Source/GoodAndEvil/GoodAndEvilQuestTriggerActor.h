#pragma once

#include "CoreMinimal.h"
#include "GoodAndEvilInteractableActor.h"
#include "GoodAndEvilQuestTriggerActor.generated.h"

UCLASS(Blueprintable)
class GOODANDEVIL_API AGoodAndEvilQuestTriggerActor : public AGoodAndEvilInteractableActor
{
    GENERATED_BODY()

public:
    virtual void Interact_Implementation(AActor* InteractingActor) override;

protected:
    UPROPERTY(EditInstanceOnly, BlueprintReadOnly, Category="Quest Trigger")
    FName QuestId = NAME_None;

    UPROPERTY(EditInstanceOnly, BlueprintReadOnly, Category="Quest Trigger")
    FText QuestTitle;

    UPROPERTY(EditInstanceOnly, BlueprintReadOnly, Category="Quest Trigger", meta=(MultiLine="true"))
    FText QuestDescription;

    UPROPERTY(EditInstanceOnly, BlueprintReadOnly, Category="Quest Trigger")
    TArray<FText> ObjectiveDescriptions;

    UPROPERTY(EditInstanceOnly, BlueprintReadOnly, Category="Quest Trigger")
    bool bTriggerOnlyOnce = true;
};
