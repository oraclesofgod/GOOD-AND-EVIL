using UnrealBuildTool;

public class GoodAndEvil : ModuleRules
{
    public GoodAndEvil(ReadOnlyTargetRules Target) : base(Target)
    {
        PCHUsage = PCHUsageMode.UseExplicitOrSharedPCHs;

        PublicDependencyModuleNames.AddRange(new string[]
        {
            "Core",
            "CoreUObject",
            "Engine",
            "InputCore",
            "EnhancedInput",
            "ChaosVehicles",
            "UMG",
            "Slate",
            "SlateCore",
            "ApplicationCore"
        });
    }
}
