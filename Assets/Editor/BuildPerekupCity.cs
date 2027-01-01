#if UNITY_EDITOR
using System.IO;
using UnityEditor;
using UnityEditor.SceneManagement;
using UnityEngine;
using UnityEngine.SceneManagement;

public static class BuildPerekupCity
{
    [MenuItem("Perekup City/Create Prototype Scene")]
    public static void CreateScene()
    {
        Directory.CreateDirectory("Assets/Scenes");
        var scene=EditorSceneManager.NewScene(NewSceneSetup.EmptyScene,NewSceneMode.Single);
        new GameObject("Prototype City Bootstrap").AddComponent<PrototypeCityBootstrap>();
        EditorSceneManager.SaveScene(scene,"Assets/Scenes/PrototypeCity.unity");
        EditorBuildSettings.scenes=new[]{new EditorBuildSettingsScene("Assets/Scenes/PrototypeCity.unity",true)};
        PlayerSettings.productName="Perekup: Big City";
        PlayerSettings.companyName="Perekup City";
        PlayerSettings.SetApplicationIdentifier(BuildTargetGroup.Android,"com.perekupcity.game");
        PlayerSettings.defaultInterfaceOrientation=UIOrientation.LandscapeLeft;
        PlayerSettings.Android.minSdkVersion=AndroidSdkVersions.AndroidApiLevel26;
        PlayerSettings.Android.targetArchitectures=AndroidArchitecture.ARM64;
        PlayerSettings.SetScriptingBackend(BuildTargetGroup.Android,ScriptingImplementation.IL2CPP);
        PlayerSettings.Android.buildSystem=AndroidBuildSystem.Gradle;
    }
    public static void BuildAndroid()
    {
        CreateScene();
        Directory.CreateDirectory("Builds/Android");
        var options=new BuildPlayerOptions{scenes=new[]{"Assets/Scenes/PrototypeCity.unity"},locationPathName="Builds/Android/PerekupCity.apk",target=BuildTarget.Android,options=BuildOptions.None};
        var report=BuildPipeline.BuildPlayer(options);
        if(report.summary.result!=UnityEditor.Build.Reporting.BuildResult.Succeeded) throw new System.Exception("Android build failed: "+report.summary.result);
    }
}
#endif
