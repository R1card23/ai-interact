using DesktopCompanionMvp;
using HarmonyLib;

namespace DesktopHeartAI
{
    /// <summary>
    /// CharacterTouchController.TouchRecognized is an Il2CppSystem.Action&lt;CharacterTouchEvent&gt;
    /// where CharacterTouchEvent is a non-blittable value type, so Il2CppInterop cannot convert a
    /// managed delegate to it. Patch the emitter (CharacterTouchController.Emit) instead; all its
    /// parameters are reference types or blittable primitives.
    /// </summary>
    [HarmonyPatch(typeof(CharacterTouchController), nameof(CharacterTouchController.Emit))]
    public static class CharacterTouchEmitPatch
    {
        static void Prefix(CharacterTouchController __instance, CharacterBodyPart bodyPart, CharacterTouchGesture gesture, float heldSeconds, float travelPixels, int clickCount)
        {
            try
            {
                string part = bodyPart != null ? bodyPart.BodyPart.ToString() : "Unknown";
                AIEmotionBehaviour.OnGameTouch(part, gesture.ToString(), heldSeconds, travelPixels, clickCount);
            }
            catch
            {
            }
        }
    }
}
