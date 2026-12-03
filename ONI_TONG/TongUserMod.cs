using HarmonyLib;
using KMod;

namespace ONI_TONG
{
    // 新版 mod 入口：APIVersion 2 要求 UserMod2.OnLoad(Harmony)，
    // 基类实现会自动 PatchAll 本程序集，全部 [HarmonyPatch] 由此生效。
    // 老版本没有这个类是 2020 年旧加载器时代的写法，新版必须有，否则所有 patch 不生效。
    public class TongUserMod : UserMod2
    {
        public override void OnLoad(Harmony harmony)
        {
            base.OnLoad(harmony);
        }
    }
}
