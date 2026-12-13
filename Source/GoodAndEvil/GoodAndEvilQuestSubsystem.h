#pragma once

#include "CoreMinimal.h"
#include "Subsystems/GameInstanceSubsystem.h"
#include "GameFramework/SaveGame.h"
#include "GoodAndEvilQuestSubsystem.generated.h"

UENUM(BlueprintType)
enum class EGoodAndEvilQuestStatus : uint8
{
    Inactive UMETA(DisplayName="Inactive"),
    Active UMETA(DisplayName="Active"),
    Completed UMETA(DisplayName="Completed")
};

USTRUCT(BlueprintType)
struct FGoodAndEvilObjectiveState
{
    GENERATED_BODY()

    UPROPERTY(BlueprintReadOnly, SaveGame, Category="Quest")
    FName ObjectiveId = NAME_None;

    UPROPERTY(BlueprintReadOnly, SaveGame, Category="Quest")
    FText Description;

    UPROPERTY(BlueprintReadOnly, SaveGame, Category="Quest")
    bool bCompleted = false;
};

USTRUCT(BlueprintType)
struct FGoodAndEvilQuestState
{
    GENERATED_BODY()

    UPROPERTY(BlueprintReadOnly, SaveGame, Category="Quest")
    FName QuestId = NAME_None;

    UPROPERTY(BlueprintReadOnly, SaveGame, Category="Quest")
    FText Title;

    UPROPERTY(BlueprintReadOnly, SaveGame, Category="Quest")
    FText Description;

    UPROPERTY(BlueprintReadOnly, SaveGame, Category="Quest")
    EGoodAndEvilQuestStatus Status = EGoodAndEvilQuestStatus::Inactive;

    UPROPERTY(BlueprintReadOnly, SaveGame, Category="Quest")
    TArray<FGoodAndEvilObjectiveState> Objectives;
};

UCLASS()
class GOODANDEVIL_API UGoodAndEvilProgressSaveGame : public USaveGame
{
    GENERATED_BODY()

public:
    UPROPERTY(SaveGame)
    int32 SaveVersion = 1;

    UPROPERTY(SaveGame)
    TArray<FGoodAndEvilQuestState> QuestStates;

    UPROPERTY(SaveGame)
    TArray<FName> CompletedQuestIds;
};

DECLARE_DYNAMIC_MULTICAST_DELEGATE_OneParam(
    FGoodAndEvilQuestStateChanged, const FGoodAndEvilQuestState&, QuestState);

DECLARE_DYNAMIC_MULTICAST_DELEGATE_TwoParams(
    FGoodAndEvilObjectiveCompleted, const FGoodAndEvilQuestState&, QuestState,
    const FGoodAndEvilObjectiveState&, ObjectiveState);

UCLASS()
class GOODANDEVIL_API UGoodAndEvilQuestSubsystem : public UGameInstanceSubsystem
{
    GENERATED_BODY()

public:
    virtual void Initialize(FSubsystemCollectionBase& Collection) override;
    virtual void Deinitialize() override;

    UFUNCTION(BlueprintCallable, Category="GOOD AND EVIL|Quests")
    bool StartQuest(FName QuestId, const FText& Title, const FText& Description,
                    const TArray<FText>& ObjectiveDescriptions);

    UFUNCTION(BlueprintCallable, Category="GOOD AND EVIL|Quests")
    bool CompleteObjective(FName QuestId, FName ObjectiveId);

    UFUNCTION(BlueprintCallable, Category="GOOD AND EVIL|Quests")
    bool AbandonQuest(FName QuestId);

    UFUNCTION(BlueprintPure, Category="GOOD AND EVIL|Quests")
    bool GetQuestState(FName QuestId, FGoodAndEvilQuestState& OutQuestState) const;

    UFUNCTION(BlueprintPure, Category="GOOD AND EVIL|Quests")
    TArray<FGoodAndEvilQuestState> GetActiveQuests() const;

    UFUNCTION(BlueprintPure, Category="GOOD AND EVIL|Quests")
    bool IsQuestCompleted(FName QuestId) const;

    UFUNCTION(BlueprintCallable, Category="GOOD AND EVIL|Quests|Save")
    bool SaveProgress();

    UFUNCTION(BlueprintCallable, Category="GOOD AND EVIL|Quests|Save")
    bool ReloadProgress();

    UPROPERTY(BlueprintAssignable, Category="GOOD AND EVIL|Quests|Events")
    FGoodAndEvilQuestStateChanged OnQuestStarted;

    UPROPERTY(BlueprintAssignable, Category="GOOD AND EVIL|Quests|Events")
    FGoodAndEvilObjectiveCompleted OnObjectiveCompleted;

    UPROPERTY(BlueprintAssignable, Category="GOOD AND EVIL|Quests|Events")
    FGoodAndEvilQuestStateChanged OnQuestUpdated;

    UPROPERTY(BlueprintAssignable, Category="GOOD AND EVIL|Quests|Events")
    FGoodAndEvilQuestStateChanged OnQuestCompleted;

    UPROPERTY(BlueprintAssignable, Category="GOOD AND EVIL|Quests|Events")
    FGoodAndEvilQuestStateChanged OnQuestAbandoned;

private:
    int32 FindQuestIndex(FName QuestId) const;
    void BroadcastQuestCompleted(const int32 QuestIndex);

    UPROPERTY()
    TArray<FGoodAndEvilQuestState> QuestStates;

    UPROPERTY()
    TArray<FName> CompletedQuestIds;

    static const TCHAR* ProgressSlotName;
};
