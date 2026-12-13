using UnrealBuildTool;
using System.Collections.Generic;

public class GoodAndEvilTarget : TargetRules
{
    public GoodAndEvilTarget(TargetInfo Target) : base(Target)
    {
        Type = TargetType.Game;
        DefaultBuildSettings = BuildSettingsVersion.Latest;
        IncludeOrderVersion = EngineIncludeOrderVersion.Latest;
        ExtraModuleNames.Add("GoodAndEvil");
    }
}
