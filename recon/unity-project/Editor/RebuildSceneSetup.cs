using System;
using System.Collections.Generic;
using System.IO;
using UnityEditor;
using UnityEditor.Build.Reporting;
using UnityEditor.SceneManagement;
using UnityEngine;
using UnityEngine.SceneManagement;

namespace DesktopHeart.Rebuild
{
    /// <summary>
    /// Batch-mode entry points for the AI rebuild scene:
    ///   unity run <project> -- -batchmode -quit -executeMethod DesktopHeart.Rebuild.EditorSetup.BuildSceneAndSelfTest
    ///   unity build <project> --target StandaloneWindows64 --execute-method DesktopHeart.Rebuild.EditorSetup.BuildPlayer --output-path ...\DesktopHeartAI.exe
    /// </summary>
    public static class EditorSetup
    {
        public const string ScenePath = "Assets/Scenes/AIRebuild.unity";
        public const string CharacterPrefabPath = "Assets/GameObject/DH_milltina_Game.prefab";
        public const string DefaultBuildOutput = "H:/F261216R3-rework/recon/Build/DesktopHeartAI.exe";

        // ------------------------------------------------------------------
        // scene
        // ------------------------------------------------------------------

        public static void BuildScene()
        {
            try
            {
                BuildSceneInternal();
                Debug.Log("[RebuildSceneSetup] RESULT PASS scene=" + ScenePath + " buildSettingsScenes=1");
            }
            catch (Exception ex)
            {
                Debug.LogError("[RebuildSceneSetup] RESULT FAIL " + ex);
                if (Application.isBatchMode) EditorApplication.Exit(1);
                throw;
            }
        }

        public static void BuildSceneInternal()
        {
            if (!AssetDatabase.IsValidFolder("Assets/Scenes"))
                AssetDatabase.CreateFolder("Assets", "Scenes");

            Scene scene = EditorSceneManager.NewScene(NewSceneSetup.EmptyScene, NewSceneMode.Single);

            // --- camera ---
            var camGo = new GameObject("Main Camera");
            camGo.tag = "MainCamera";
            var cam = camGo.AddComponent<Camera>();
            cam.transform.position = new Vector3(0f, 1.15f, -3.4f);
            cam.transform.LookAt(new Vector3(0f, 1.0f, 0f));
            cam.fieldOfView = 35f;
            cam.nearClipPlane = 0.05f;
            cam.farClipPlane = 100f;
            cam.clearFlags = CameraClearFlags.SolidColor;
            cam.backgroundColor = new Color(0.09f, 0.10f, 0.14f, 1f);
            camGo.AddComponent<AudioListener>();

            // --- light ---
            var lightGo = new GameObject("Directional Light");
            var light = lightGo.AddComponent<Light>();
            light.type = LightType.Directional;
            light.intensity = 1.1f;
            light.color = new Color(1f, 0.96f, 0.9f, 1f);
            lightGo.transform.rotation = Quaternion.Euler(45f, -30f, 0f);

            // --- character: try the exported prefab first, fall back to a primitive mannequin ---
            GameObject character = TryInstantiateCharacterPrefab();
            string characterSource = character != null ? "prefab " + CharacterPrefabPath : "primitive mannequin";
            if (character == null)
                character = CreateMannequin();

            // --- AI host ---
            var hostGo = new GameObject("AIHost");
            var bootstrap = hostGo.AddComponent<AIGameBootstrap>();
            bootstrap.AiMode = true;
            bootstrap.SuppressNative = true;
            bootstrap.EnableLlm = true;
            bootstrap.EnableTts = false;
            bootstrap.characterObjectName = character.name;
            bootstrap.characterRoot = character.transform;
            bootstrap.viewCamera = cam;

            EditorSceneManager.MarkSceneDirty(scene);
            bool saved = EditorSceneManager.SaveScene(scene, ScenePath);
            AssetDatabase.SaveAssets();
            AssetDatabase.Refresh();

            // Only the lightweight AIRebuild scene goes into Build Settings. The original
            // exported scenes (Loading / DesktopCompanionMvp) are no longer playable because
            // the AssetRipper placeholder scripts have no bodies; keeping them out also keeps
            // the player build small.
            EditorBuildSettings.scenes = new[] { new EditorBuildSettingsScene(ScenePath, true) };
            AssetDatabase.SaveAssets();

            Debug.Log(string.Format(
                "[RebuildSceneSetup] scene={0} saved={1} character={2} source={3} renderers={4} bones={5} camera={6}",
                ScenePath, saved, character.name, characterSource,
                character.GetComponentsInChildren<Renderer>(true).Length,
                character.GetComponentsInChildren<Transform>(true).Length - 1,
                camGo.name));
        }

        private static GameObject TryInstantiateCharacterPrefab()
        {
            try
            {
                GameObject prefab = AssetDatabase.LoadAssetAtPath<GameObject>(CharacterPrefabPath);
                if (prefab == null)
                {
                    Debug.LogWarning("[RebuildSceneSetup] character prefab not found: " + CharacterPrefabPath);
                    return null;
                }
                GameObject instance = PrefabUtility.InstantiatePrefab(prefab) as GameObject;
                if (instance == null) return null;
                instance.name = "Character";
                instance.transform.position = Vector3.zero;
                instance.transform.rotation = Quaternion.identity;
                Renderer[] renderers = instance.GetComponentsInChildren<Renderer>(true);
                if (renderers.Length == 0)
                {
                    Debug.LogWarning("[RebuildSceneSetup] character prefab has no renderers; falling back to mannequin");
                    UnityEngine.Object.DestroyImmediate(instance);
                    return null;
                }
                Debug.Log("[RebuildSceneSetup] instantiated character prefab: renderers=" + renderers.Length);
                return instance;
            }
            catch (Exception ex)
            {
                Debug.LogWarning("[RebuildSceneSetup] character prefab instantiate failed: " + ex.Message);
                return null;
            }
        }

        private static GameObject CreateMannequin()
        {
            var root = new GameObject("Character");

            Shader shader = Shader.Find("Standard");
            if (shader == null) shader = Shader.Find("Sprites/Default");
            Material skin = null;
            if (shader != null)
            {
                skin = new Material(shader);
                skin.name = "MannequinSkin";
                skin.color = new Color(0.93f, 0.78f, 0.68f, 1f);
            }

            AddPrimitive(root.transform, PrimitiveType.Capsule, "Body", new Vector3(0f, 0.90f, 0f), new Vector3(0.72f, 0.56f, 0.42f), new Vector3(0f, 0f, 0f), skin);
            AddPrimitive(root.transform, PrimitiveType.Sphere, "Head", new Vector3(0f, 1.72f, 0f), new Vector3(0.42f, 0.44f, 0.42f), Vector3.zero, skin);
            AddPrimitive(root.transform, PrimitiveType.Sphere, "Chest", new Vector3(0f, 1.25f, -0.20f), new Vector3(0.52f, 0.34f, 0.30f), Vector3.zero, skin);
            AddPrimitive(root.transform, PrimitiveType.Sphere, "Belly", new Vector3(0f, 1.00f, -0.22f), new Vector3(0.44f, 0.36f, 0.30f), Vector3.zero, skin);
            AddPrimitive(root.transform, PrimitiveType.Sphere, "Crotch", new Vector3(0f, 0.72f, -0.16f), new Vector3(0.26f, 0.24f, 0.26f), Vector3.zero, skin);
            AddPrimitive(root.transform, PrimitiveType.Capsule, "Arm_L", new Vector3(0.42f, 1.20f, 0f), new Vector3(0.14f, 0.30f, 0.14f), new Vector3(0f, 0f, -20f), skin);
            AddPrimitive(root.transform, PrimitiveType.Capsule, "Arm_R", new Vector3(-0.42f, 1.20f, 0f), new Vector3(0.14f, 0.30f, 0.14f), new Vector3(0f, 0f, 20f), skin);
            AddPrimitive(root.transform, PrimitiveType.Sphere, "Hand_L", new Vector3(0.55f, 0.85f, 0f), new Vector3(0.16f, 0.16f, 0.16f), Vector3.zero, skin);
            AddPrimitive(root.transform, PrimitiveType.Sphere, "Hand_R", new Vector3(-0.55f, 0.85f, 0f), new Vector3(0.16f, 0.16f, 0.16f), Vector3.zero, skin);
            AddPrimitive(root.transform, PrimitiveType.Capsule, "Thigh_L", new Vector3(0.17f, 0.38f, 0f), new Vector3(0.18f, 0.32f, 0.18f), Vector3.zero, skin);
            AddPrimitive(root.transform, PrimitiveType.Capsule, "Thigh_R", new Vector3(-0.17f, 0.38f, 0f), new Vector3(0.18f, 0.32f, 0.18f), Vector3.zero, skin);
            return root;
        }

        private static void AddPrimitive(Transform parent, PrimitiveType type, string name, Vector3 localPos, Vector3 localScale, Vector3 localEuler, Material sharedMaterial)
        {
            GameObject go = GameObject.CreatePrimitive(type);
            go.name = name;
            go.transform.SetParent(parent, false);
            go.transform.localPosition = localPos;
            go.transform.localScale = localScale;
            go.transform.localEulerAngles = localEuler;
            if (sharedMaterial != null)
            {
                Renderer r = go.GetComponent<Renderer>();
                if (r != null) r.sharedMaterial = sharedMaterial;
            }
        }

        // ------------------------------------------------------------------
        // self test (works in edit mode / batch mode)
        // ------------------------------------------------------------------

        public static void RunSelfTestAndExit()
        {
            bool ok = RunSelfTest();
            Debug.Log("[RebuildSelfTest] RESULT " + (ok ? "PASS" : "FAIL"));
            if (Application.isBatchMode) EditorApplication.Exit(ok ? 0 : 1);
        }

        public static void BuildSceneAndSelfTest()
        {
            BuildSceneInternal();
            bool ok = RunSelfTest();
            Debug.Log("[RebuildSceneSetup] BuildSceneAndSelfTest scene=" + ScenePath + " selftest=" + (ok ? "PASS" : "FAIL"));
            AssetDatabase.SaveAssets();
            if (Application.isBatchMode) EditorApplication.Exit(ok ? 0 : 1);
        }

        public static bool RunSelfTest()
        {
            int passed = 0, failed = 0;
            Action<bool, string> check = (cond, name) =>
            {
                if (cond) { passed++; Debug.Log("[RebuildSelfTest] PASS " + name); }
                else { failed++; Debug.LogError("[RebuildSelfTest] FAIL " + name); }
            };

            var go = new GameObject("AIHost_SelfTest");
            try
            {
                var boot = go.AddComponent<AIGameBootstrap>();
                check(boot.AiMode, "AiMode defaults to true");
                // The exported character only exposes a couple of blend shapes, so give the
                // self-test the canonical expression catalog to exercise the rule tier.
                boot.Engine.SetAvailableExpressions(new[] { "Normal", "Shy", "Angry", "Aroused", "Happy", "Tired" });
                check(boot.Policy.BlockNative, "TakeoverPolicy blocks native while AI mode is on");

                string lineHead = boot.SimulateTouch("Head", "Stroke", 1.5, 300.0, 8);
                string state1 = boot.DescribeState();
                Debug.Log("[RebuildSelfTest] 1 Head/Stroke -> line=" + lineHead + " | " + state1);
                check(!string.IsNullOrEmpty(lineHead), "Head Stroke produced a dialogue line");
                check(boot.Engine["affection"] > 0.3, "Head Stroke raised affection above baseline");
                check(boot.Engine["shyness"] >= 0.5, "Head Stroke raised shyness to rule threshold");
                check(boot.LastExpression == "Shy", "rule tier picked expression 'Shy'");

                string lineCrotch = boot.SimulateTouch("Crotch", "Stroke", 1.5, 300.0, 8);
                string state2 = boot.DescribeState();
                Debug.Log("[RebuildSelfTest] 2 Crotch/Stroke -> line=" + lineCrotch + " | " + state2);
                check(!string.IsNullOrEmpty(lineCrotch), "Crotch Stroke produced a dialogue line");
                check(boot.Engine["arousal"] > 0.5, "Crotch Stroke raised arousal");
                check(boot.Engine["pleasure"] > 0.5, "Crotch Stroke raised pleasure");
                check(boot.LastExpression == "Aroused", "rule tier picked expression 'Aroused'");

                string lineHand = boot.SimulateTouch("Hand", "Click", 0.2, 4.0, 1);
                Debug.Log("[RebuildSelfTest] 3 Hand/Click -> line=" + lineHand + " | " + boot.DescribeState());
                check(!string.IsNullOrEmpty(lineHand), "Hand Click produced a dialogue line");

                // part name mapping
                check(AIGameBootstrap.PartFromName("Head") == "Head", "PartFromName(Head) == Head");
                check(AIGameBootstrap.PartFromName("Breast_L") == "Breast", "PartFromName(Breast_L) == Breast");
                check(AIGameBootstrap.PartFromName("Crotch") == "Crotch", "PartFromName(Crotch) == Crotch");
                check(AIGameBootstrap.PartFromName("Thigh_R") == "Thigh", "PartFromName(Thigh_R) == Thigh");
                check(AIGameBootstrap.PartFromName("Arm_L") == "Arm", "PartFromName(Arm_L) == Arm");
                check(AIGameBootstrap.PartFromName("Hand_R") == "Hand", "PartFromName(Hand_R) == Hand");
                check(AIGameBootstrap.PartFromName("SomeRandomBone") == "Body", "PartFromName(unknown) == Body");

                // LLM config is absent -> offline mode
                check(boot.Status == "offline", "no ai_config.json -> offline status");
                Debug.Log("[RebuildSelfTest] state=" + boot.DescribeState());
            }
            catch (Exception ex)
            {
                failed++;
                Debug.LogError("[RebuildSelfTest] EXCEPTION " + ex);
            }
            finally
            {
                UnityEngine.Object.DestroyImmediate(go);
            }

            Debug.Log("[RebuildSelfTest] summary passed=" + passed + " failed=" + failed);
            return failed == 0;
        }

        // ------------------------------------------------------------------
        // player build
        // ------------------------------------------------------------------

        public static void BuildPlayer()
        {
            string output = GetArg("-buildOutput");
            if (string.IsNullOrEmpty(output)) output = DefaultBuildOutput;
            output = Path.GetFullPath(output);

            if (!File.Exists(ScenePath))
                BuildSceneInternal();

            Directory.CreateDirectory(Path.GetDirectoryName(output));
            var options = new BuildPlayerOptions
            {
                scenes = new[] { ScenePath },
                locationPathName = output,
                target = BuildTarget.StandaloneWindows64,
                options = BuildOptions.None,
            };

            Debug.Log("[RebuildBuild] starting build output=" + output + " scenes=" + ScenePath);
            BuildReport report = BuildPipeline.BuildPlayer(options);
            BuildSummary s = report.summary;
            Debug.Log(string.Format(
                "[RebuildBuild] RESULT {0} result={1} totalSize={2} totalTime={3} totalErrors={4} totalWarnings={5} output={6}",
                s.result == BuildResult.Succeeded ? "PASS" : "FAIL", s.result, s.totalSize, s.totalTime, s.totalErrors, s.totalWarnings, output));

            if (Application.isBatchMode)
                EditorApplication.Exit(s.result == BuildResult.Succeeded ? 0 : 1);
        }

        private static string GetArg(string name)
        {
            string[] args = Environment.GetCommandLineArgs();
            for (int i = 0; i < args.Length - 1; i++)
                if (string.Equals(args[i], name, StringComparison.OrdinalIgnoreCase))
                    return args[i + 1];
            return null;
        }
    }
}
