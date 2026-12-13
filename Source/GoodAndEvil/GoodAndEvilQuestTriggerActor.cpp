#include "GoodAndEvilQuestTriggerActor.h"

#include "GoodAndEvilQuestSubsystem.h"
#include "Engine/GameInstance.h"

void AGoodAndEvilQuestTriggerActor::Interact_Implementation(AActor* InteractingActor)
{
    if (!IsValid(InteractingActor) || !CanInteract_Implementation(InteractingActor))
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

    if (!QuestSubsystem || QuestId.IsNone())
    {
        return;
    }

    if (bTriggerOnlyOnce && QuestSubsystem->IsQuestCompleted(QuestId))
    {
        return;
    }

    if (QuestSubsystem->StartQuest(
        QuestId, QuestTitle, QuestDescription, ObjectiveDescriptions))
    {
        Super::Interact_Implementation(InteractingActor);
    }
}
