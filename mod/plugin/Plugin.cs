using System;
using System.Diagnostics;
using System.IO;
using System.Net.Http;
using BepInEx;
using BepInEx.Configuration;
using BepInEx.Logging;
using BepInEx.Unity.IL2CPP;

namespace DesktopHeartAI
{
    [BepInPlugin(PluginGuid, PluginName, PluginVersion)]
    public class Plugin : BasePlugin
    {
        public const string PluginGuid = "com.pinkpenguin.desktopheart.aiemotion";
        public const string PluginName = "DesktopHeart AI Emotion";
        public const string PluginVersion = "1.0.0";

        public static ManualLogSource LogInstance;

        public static ConfigEntry<bool> CfgEnabled;
        public static ConfigEntry<string> CfgServerUrl;
        public static ConfigEntry<bool> CfgAutoStartSidecar;
        public static ConfigEntry<string> CfgPythonExe;
        public static ConfigEntry<string> CfgSidecarScript;
        public static ConfigEntry<string> CfgSidecarConfig;
        public static ConfigEntry<int> CfgTickIntervalMs;
        public static ConfigEntry<bool> CfgSelfTestTouch;
        public static ConfigEntry<bool> CfgAiMode;
        public static ConfigEntry<bool> CfgSuppressNative;
        public static ConfigEntry<bool> CfgToggleHotkey;

        public override void Load()
        {
            LogInstance = Log;

            CfgEnabled = Config.Bind("General", "Enabled", true, "Enable the AI emotion loop.");
            CfgServerUrl = Config.Bind("General", "ServerUrl", "http://127.0.0.1:8765", "Sidecar HTTP endpoint. API base/key/model are configured in the sidecar config.json.");
            CfgAutoStartSidecar = Config.Bind("General", "AutoStartSidecar", true, "Start the Python sidecar on plugin load when /health is unreachable.");
            CfgPythonExe = Config.Bind("General", "PythonExe", "python", "Python executable used to start the sidecar.");
            CfgSidecarScript = Config.Bind("General", "SidecarScript", "", "Path to emotion_server.py. Empty = <plugin dir>\\DesktopHeart.AIEmotion-sidecar\\emotion_server.py");
            CfgSidecarConfig = Config.Bind("General", "SidecarConfig", "", "Path to sidecar config.json. Empty = config.json next to emotion_server.py");
            CfgTickIntervalMs = Config.Bind("General", "TickIntervalMs", 100, "Event batch interval in milliseconds.");
            CfgSelfTestTouch = Config.Bind("Debug", "SelfTestTouch", false, "Fire one synthetic touch (Head/Click) once after the scene is ready; verifies the touch->sidecar->action chain.");
            CfgAiMode = Config.Bind("AI", "AiMode", true, "Master switch. true = AI takes over character language/behaviour; false = game presets untouched.");
            CfgSuppressNative = Config.Bind("AI", "SuppressNativeLanguage", true, "While AiMode is on, mute the game's preset reaction dialogue/voice/monologue and show only AI output.");
            CfgToggleHotkey = Config.Bind("AI", "ToggleHotkeyEnabled", true, "Press F9 in game to toggle AiMode at runtime (the value is saved back to this config file).");

            if (CfgAutoStartSidecar.Value)
                TryStartSidecar();

            try
            {
                var harmony = new HarmonyLib.Harmony(PluginGuid);
                harmony.PatchAll(typeof(Plugin).Assembly);
                Log.LogInfo("Harmony patches applied (CharacterTouchController.Emit).");
            }
            catch (Exception e)
            {
                Log.LogWarning("Harmony patch failed: " + e);
            }

            var behaviour = AddComponent<AIEmotionBehaviour>();
            Log.LogInfo("AIEmotion plugin loaded. ServerUrl=" + CfgServerUrl.Value + " behaviour=" + (behaviour != null));
        }

        private void TryStartSidecar()
        {
            try
            {
                string url = CfgServerUrl.Value.TrimEnd('/');
                using (var probe = new HttpClient { Timeout = TimeSpan.FromMilliseconds(500) })
                {
                    try
                    {
                        var resp = probe.GetAsync(url + "/health").GetAwaiter().GetResult();
                        if (resp.IsSuccessStatusCode)
                        {
                            Log.LogInfo("Sidecar already running at " + url);
                            return;
                        }
                    }
                    catch { }
                }

                string script = CfgSidecarScript.Value;
                if (string.IsNullOrEmpty(script))
                    script = Path.Combine(Path.GetDirectoryName(typeof(Plugin).Assembly.Location), "DesktopHeart.AIEmotion-sidecar", "emotion_server.py");
                if (!File.Exists(script))
                {
                    Log.LogWarning("Sidecar script not found: " + script);
                    return;
                }

                string args = "\"" + script + "\"";
                string cfg = CfgSidecarConfig.Value;
                if (!string.IsNullOrEmpty(cfg))
                    args += " --config \"" + cfg + "\"";

                var psi = new ProcessStartInfo
                {
                    FileName = CfgPythonExe.Value,
                    Arguments = args,
                    WorkingDirectory = Path.GetDirectoryName(script),
                    UseShellExecute = false,
                    CreateNoWindow = true
                };
                var p = Process.Start(psi);
                Log.LogInfo("Sidecar started pid=" + (p != null ? p.Id : -1) + " script=" + script);
            }
            catch (Exception e)
            {
                Log.LogWarning("Sidecar start failed: " + e.Message);
            }
        }
    }
}
