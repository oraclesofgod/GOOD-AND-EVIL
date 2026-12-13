#pragma once
#include "CoreMinimal.h"
#include "UObject/Interface.h"
#include "GoodAndEvilWorldInteractable.generated.h"

UINTERFACE(BlueprintType)
class GOODANDEVIL_API UGoodAndEvilWorldInteractable : public UInterface
{
    GENERATED_BODY()
};

class GOODANDEVIL_API IGoodAndEvilWorldInteractable
{
    GENERATED_BODY()

public:
    UFUNCTION(BlueprintNativeEvent, BlueprintCallable, Category="GOOD AND EVIL|Interaction")
    bool CanInteract(AActor* InteractingActor) const;

    UFUNCTION(BlueprintNativeEvent, BlueprintCallable, Category="GOOD AND EVIL|Interaction")
    void Interact(AActor* InteractingActor);
};
