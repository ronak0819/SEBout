using HarmonyLib;
using System;
using System.Diagnostics;
using System.Reflection;

namespace SEBoutCore
{
    public static class InitSEBoutCore
    {
        public static int SEBout(string unused)
        {
            try
            {
                var seboutcore = new Harmony("sebout.core");
                seboutcore.PatchAll(Assembly.GetExecutingAssembly());

                patch.IntegrityResponsibility.Apply(seboutcore);

                using (var currentProcess = Process.GetCurrentProcess())
                {
                    if (string.Equals(currentProcess.ProcessName, "safeexambrowser.client", StringComparison.OrdinalIgnoreCase))
                    {
                        patch.InternalContextMenuHandler.Apply(seboutcore);
                    }
                }

                return 7;
            }
            catch (Exception ex)
            {
                Trace.WriteLine($"[SEBoutCore::Error] Initialization failed: {ex.Message}");
                return -1;
            }
        }
    }
}
