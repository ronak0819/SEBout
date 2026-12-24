using HarmonyLib;
using SafeExamBrowser.Monitoring.Keyboard;

namespace SEBoutCore.patch
{
    [HarmonyPatch(typeof(KeyboardInterceptor), "Start")]
    static class KeyboardInterceptorPatch
    {
        static bool Prefix() => false;
    }
}
