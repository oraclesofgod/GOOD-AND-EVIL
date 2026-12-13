#include "GoodAndEvilInteractableActor.h"

AGoodAndEvilInteractableActor::AGoodAndEvilInteractableActor()
{
    PrimaryActorTick.bCanEverTick = false;
}

bool AGoodAndEvilInteractableActor::CanInteract_Implementation(AActor* InteractingActor) const
{
    if (!IsValid(InteractingActor))
    {
        return false;
    }

    return FVector::DistSquared(GetActorLocation(), InteractingActor->GetActorLocation())
        <= FMath::Square(FMath::Max(0.0f, InteractionRange));
}

void AGoodAndEvilInteractableActor::Interact_Implementation(AActor* InteractingActor)
{
    if (CanInteract_Implementation(InteractingActor))
    {
        ReceiveInteraction(InteractingActor);
    }
}
