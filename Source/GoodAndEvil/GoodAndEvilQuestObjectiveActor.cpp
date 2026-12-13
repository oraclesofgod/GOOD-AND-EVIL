#include "GoodAndEvilQuestObjectiveActor.h"

#include "GoodAndEvilQuestSubsystem.h"
#include "Engine/GameInstance.h"

void AGoodAndEvilQuestObjectiveActor::Interact_Implementation(AActor* InteractingActor)
{
    if (!IsValid(InteractingActor) || !CanInteract_Implementation(InteractingActor) ||
        QuestId.IsNone() || ObjectiveId.IsNone())
    {
        return;
    }

    UGameInstance* GameInstance = GetGameInstance();
    if (!GameInstance)
    {
        return;
    }

    UGoodAndEvilQuestSubsystem* QuestSubsystem =
        GameInstance->GetSubsystem<UGoodAndEvilQuestSubsystem>();

    if (QuestSubsystem && QuestSubsystem->CompleteObjective(QuestId, ObjectiveId))
    {
        Super::Interact_Implementation(InteractingActor);
    }
}
