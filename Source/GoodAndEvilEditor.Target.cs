using UnrealBuildTool;
using System.Collections.Generic;

public class GoodAndEvilEditorTarget : TargetRules
{
    public GoodAndEvilEditorTarget(TargetInfo Target) : base(Target)
    {
        Type = TargetType.Editor;
        DefaultBuildSettings = BuildSettingsVersion.Latest;
        IncludeOrderVersion = EngineIncludeOrderVersion.Latest;
        ExtraModuleNames.Add("GoodAndEvil");
    }
}
