#include "GoodAndEvilQuestSubsystem.h"

#include "Kismet/GameplayStatics.h"

const TCHAR* UGoodAndEvilQuestSubsystem::ProgressSlotName = TEXT("GOODANDEVIL_PROGRESS_V1");

void UGoodAndEvilQuestSubsystem::Initialize(FSubsystemCollectionBase& Collection)
{
    Super::Initialize(Collection);
    ReloadProgress();
}

void UGoodAndEvilQuestSubsystem::Deinitialize()
{
    SaveProgress();
    Super::Deinitialize();
}

int32 UGoodAndEvilQuestSubsystem::FindQuestIndex(const FName QuestId) const
{
    return QuestStates.IndexOfByPredicate(
        [QuestId](const FGoodAndEvilQuestState& State)
        {
            return State.QuestId == QuestId;
        });
}

bool UGoodAndEvilQuestSubsystem::StartQuest(
    const FName QuestId,
    const FText& Title,
    const FText& Description,
    const TArray<FText>& ObjectiveDescriptions)
{
    if (QuestId.IsNone() || Title.IsEmpty() || ObjectiveDescriptions.IsEmpty() ||
        FindQuestIndex(QuestId) != INDEX_NONE || CompletedQuestIds.Contains(QuestId))
    {
        return false;
    }

    FGoodAndEvilQuestState NewState;
    NewState.QuestId = QuestId;
    NewState.Title = Title;
    NewState.Description = Description;
    NewState.Status = EGoodAndEvilQuestStatus::Active;

    for (int32 Index = 0; Index < ObjectiveDescriptions.Num(); ++Index)
    {
        if (ObjectiveDescriptions[Index].IsEmpty())
        {
            continue;
        }

        FGoodAndEvilObjectiveState Objective;
        Objective.ObjectiveId = FName(*FString::Printf(TEXT("Objective_%02d"), Index + 1));
        Objective.Description = ObjectiveDescriptions[Index];
        NewState.Objectives.Add(MoveTemp(Objective));
    }

    if (NewState.Objectives.IsEmpty())
    {
        return false;
    }

    QuestStates.Add(MoveTemp(NewState));
    const FGoodAndEvilQuestState& AddedState = QuestStates.Last();
    OnQuestStarted.Broadcast(AddedState);
    SaveProgress();
    return true;
}

bool UGoodAndEvilQuestSubsystem::CompleteObjective(
    const FName QuestId,
    const FName ObjectiveId)
{
    const int32 QuestIndex = FindQuestIndex(QuestId);
    if (QuestIndex == INDEX_NONE || ObjectiveId.IsNone())
    {
        return false;
    }

    FGoodAndEvilQuestState& Quest = QuestStates[QuestIndex];
    if (Quest.Status != EGoodAndEvilQuestStatus::Active)
    {
        return false;
    }

    const int32 ObjectiveIndex = Quest.Objectives.IndexOfByPredicate(
        [ObjectiveId](const FGoodAndEvilObjectiveState& State)
        {
            return State.ObjectiveId == ObjectiveId;
        });

    if (ObjectiveIndex == INDEX_NONE || Quest.Objectives[ObjectiveIndex].bCompleted)
    {
        return false;
    }

    Quest.Objectives[ObjectiveIndex].bCompleted = true;
    OnObjectiveCompleted.Broadcast(Quest, Quest.Objectives[ObjectiveIndex]);

    const bool bAllObjectivesComplete = !Quest.Objectives.ContainsByPredicate(
        [](const FGoodAndEvilObjectiveState& State)
        {
            return !State.bCompleted;
        });

    if (bAllObjectivesComplete)
    {
        BroadcastQuestCompleted(QuestIndex);
    }
    else
    {
        OnQuestStarted.Broadcast(Quest);
        SaveProgress();
    }

    return true;
}

void UGoodAndEvilQuestSubsystem::BroadcastQuestCompleted(const int32 QuestIndex)
{
    if (!QuestStates.IsValidIndex(QuestIndex))
    {
        return;
    }

    FGoodAndEvilQuestState& Quest = QuestStates[QuestIndex];
    Quest.Status = EGoodAndEvilQuestStatus::Completed;
    CompletedQuestIds.AddUnique(Quest.QuestId);
    OnQuestCompleted.Broadcast(Quest);
    SaveProgress();
}

bool UGoodAndEvilQuestSubsystem::AbandonQuest(const FName QuestId)
{
    const int32 QuestIndex = FindQuestIndex(QuestId);
    if (QuestIndex == INDEX_NONE ||
        QuestStates[QuestIndex].Status != EGoodAndEvilQuestStatus::Active)
    {
        return false;
    }

    FGoodAndEvilQuestState AbandonedState = QuestStates[QuestIndex];
    AbandonedState.Status = EGoodAndEvilQuestStatus::Inactive;
    QuestStates.RemoveAt(QuestIndex);
    OnQuestAbandoned.Broadcast(AbandonedState);
    SaveProgress();
    return true;
}

bool UGoodAndEvilQuestSubsystem::GetQuestState(
    const FName QuestId,
    FGoodAndEvilQuestState& OutQuestState) const
{
    const int32 QuestIndex = FindQuestIndex(QuestId);
    if (QuestIndex == INDEX_NONE)
    {
        return false;
    }

    OutQuestState = QuestStates[QuestIndex];
    return true;
}

TArray<FGoodAndEvilQuestState> UGoodAndEvilQuestSubsystem::GetActiveQuests() const
{
    TArray<FGoodAndEvilQuestState> ActiveStates;
    for (const FGoodAndEvilQuestState& State : QuestStates)
    {
        if (State.Status == EGoodAndEvilQuestStatus::Active)
        {
            ActiveStates.Add(State);
        }
    }
    return ActiveStates;
}

bool UGoodAndEvilQuestSubsystem::IsQuestCompleted(const FName QuestId) const
{
    return CompletedQuestIds.Contains(QuestId);
}

bool UGoodAndEvilQuestSubsystem::SaveProgress()
{
    UGoodAndEvilProgressSaveGame* SaveObject =
        Cast<UGoodAndEvilProgressSaveGame>(
            UGameplayStatics::CreateSaveGameObject(UGoodAndEvilProgressSaveGame::StaticClass()));

    if (!SaveObject)
    {
        return false;
    }

    SaveObject->QuestStates = QuestStates;
    SaveObject->CompletedQuestIds = CompletedQuestIds;
    return UGameplayStatics::SaveGameToSlot(SaveObject, ProgressSlotName, 0);
}

bool UGoodAndEvilQuestSubsystem::ReloadProgress()
{
    if (!UGameplayStatics::DoesSaveGameExist(ProgressSlotName, 0))
    {
        QuestStates.Reset();
        CompletedQuestIds.Reset();
        return true;
    }

    UGoodAndEvilProgressSaveGame* SaveObject =
        Cast<UGoodAndEvilProgressSaveGame>(
            UGameplayStatics::LoadGameFromSlot(ProgressSlotName, 0));

    if (!SaveObject || SaveObject->SaveVersion != 1)
    {
        return false;
    }

    QuestStates = SaveObject->QuestStates;
    CompletedQuestIds = SaveObject->CompletedQuestIds;
    return true;
}
