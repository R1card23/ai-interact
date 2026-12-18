using System;
using HarmonyLib;
using DesktopCompanionMvp;
using UnityEngine;

namespace DesktopHeartAI
{
    internal static class SuppressionGate
    {
        /// <summary>True when AI mode is ON (and suppression is enabled) and the current call is not our own AI dialogue.</summary>
        public static bool BlockNative
        {
            get
            {
                try
                {
                    return Plugin.CfgAiMode.Value && Plugin.CfgSuppressNative.Value && !AIEmotionBehaviour.AllowAiDialogue;
                }
                catch { return false; }
            }
        }
    }

    // ---------- In-game dialogue bubble (text) ----------
    [HarmonyPatch(typeof(DesktopCompanionPresentationController), "ShowDialogue", new Type[] { typeof(string) })]
    public static class PresentationShowDialogueTextPatch
    {
        static bool Prefix() => !SuppressionGate.BlockNative;
    }

    [HarmonyPatch(typeof(DesktopCompanionPresentationController), "ShowDialogueFor", new Type[] { typeof(string), typeof(float) })]
    public static class PresentationShowDialogueForPatch
    {
        static bool Prefix() => !SuppressionGate.BlockNative;
    }

    [HarmonyPatch(typeof(DesktopCompanionPresentationController), "ShowDialogue",
        new Type[] { typeof(string), typeof(AudioClip), typeof(VoiceCategory), typeof(float) })]
    public static class PresentationShowDialogueVoicePatch
    {
        static bool Prefix(ref VoiceResult __result)
        {
            if (!SuppressionGate.BlockNative) return true;
            __result = VoiceResult.Blocked;
            return false;
        }
    }

    // ---------- Preset voice / speech lines ----------
    [HarmonyPatch(typeof(CompanionVoiceLine), "Say")]
    public static class CompanionVoiceLineSayPatch
    {
        static bool Prefix(ref VoiceResult __result)
        {
            if (!SuppressionGate.BlockNative) return true;
            __result = VoiceResult.Blocked;
            return false;
        }
    }

    [HarmonyPatch(typeof(CompanionVoiceLine), "SayShown")]
    public static class CompanionVoiceLineSayShownPatch
    {
        static bool Prefix(ref VoiceResult __result)
        {
            if (!SuppressionGate.BlockNative) return true;
            __result = VoiceResult.Blocked;
            return false;
        }
    }

    [HarmonyPatch(typeof(CompanionVoiceLine), "SayOneOf")]
    public static class CompanionVoiceLineSayOneOfPatch
    {
        static bool Prefix(ref string __result)
        {
            if (!SuppressionGate.BlockNative) return true;
            __result = "";
            return false;
        }
    }

    [HarmonyPatch(typeof(CharacterReactionAudioController), "RequestVoice",
        new Type[] { typeof(AudioClip), typeof(VoiceCategory), typeof(float) })]
    public static class PresetVoiceRequestPatch
    {
        static bool Prefix(ref VoiceResult __result)
        {
            if (!SuppressionGate.BlockNative) return true;
            __result = VoiceResult.Dropped;
            return false;
        }
    }

    // ---------- Preset conversation reaction lines ----------
    // bool Say(string text, ConversationReactionPriority priority, ref ConversationReactionFilter filter,
    //          DesktopCompanionPresentationController fallback, ConversationReactionParts parts, Nullable<VoiceCategory> category)
    // TargetMethod is used because a ref parameter type cannot be expressed in an attribute argument.
    [HarmonyPatch]
    public static class ConversationReactionSayFilterPatch
    {
        static System.Reflection.MethodBase TargetMethod()
        {
            return AccessTools.Method(typeof(ConversationReactionSpeaker), "Say",
                new Type[]
                {
                    typeof(string), typeof(ConversationReactionPriority), typeof(ConversationReactionFilter).MakeByRefType(),
                    typeof(DesktopCompanionPresentationController), typeof(ConversationReactionParts),
                    typeof(Il2CppSystem.Nullable<VoiceCategory>)
                });
        }

        static bool Prefix(ref bool __result)
        {
            if (!SuppressionGate.BlockNative) return true;
            __result = false;
            return false;
        }
    }

    // bool Say(string text, ConversationReactionPriority priority, ReactionEmotion emotion,
    //          DesktopCompanionPresentationController fallback, ConversationReactionParts parts, Nullable<VoiceCategory> category)
    [HarmonyPatch]
    public static class ConversationReactionSayEmotionPatch
    {
        static System.Reflection.MethodBase TargetMethod()
        {
            return AccessTools.Method(typeof(ConversationReactionSpeaker), "Say",
                new Type[]
                {
                    typeof(string), typeof(ConversationReactionPriority), typeof(ReactionEmotion),
                    typeof(DesktopCompanionPresentationController), typeof(ConversationReactionParts),
                    typeof(Il2CppSystem.Nullable<VoiceCategory>)
                });
        }

        static bool Prefix(ref bool __result)
        {
            if (!SuppressionGate.BlockNative) return true;
            __result = false;
            return false;
        }
    }

    // ---------- Idle monologue lottery ----------
    [HarmonyPatch(typeof(ReactionMonologueController), "TrySpeak")]
    public static class MonologueTrySpeakPatch
    {
        static bool Prefix(ref bool __result)
        {
            if (!SuppressionGate.BlockNative) return true;
            __result = false;
            return false;
        }
    }
}
