#include "GoodAndEvilGameMode.h"
#include "GoodAndEvilCharacter.h"

AGoodAndEvilGameMode::AGoodAndEvilGameMode()
{
    DefaultPawnClass = AGoodAndEvilCharacter::StaticClass();
}
