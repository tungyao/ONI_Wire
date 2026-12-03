using System;
using System.Collections.Generic;
using Database;
using HarmonyLib;
using STRINGS;
using UnityEngine;

namespace ONI_TONG
{
    // 原版电线：统一刷新 MaxWattageRating 并补上 Effect 描述
    // （BaseWireConfig.DoPostConfigureComplete 在新版是 protected 普通方法，Harmony 照样可 patch）
    [HarmonyPatch(typeof(BaseWireConfig), nameof(BaseWireConfig.DoPostConfigureComplete),
        new Type[] { typeof(Wire.WattageRating), typeof(GameObject) })]
    internal class EnumWire
    {
        static void Postfix(BaseWireConfig __instance, Wire.WattageRating rating, GameObject go)
        {
            switch (rating)
            {
                case Wire.WattageRating.Max500:
                    break;
                case Wire.WattageRating.Max1000:
                    break;
                case Wire.WattageRating.Max2000:
                    break;
                case Wire.WattageRating.Max20000:
                    break;
                case Wire.WattageRating.Max50000:
                    break;
                case Wire.WattageRating.Max4000:
                    // U59 新增的绝缘导线（4kW），保持原值
                    break;
                default:
                    rating = Wire.WattageRating.Max50000;
                    break;
            }

            Wire component = go.GetComponent<Wire>();
            component.MaxWattageRating = rating;
            float maxWattageAsFloat = Wire.GetMaxWattageAsFloat(rating);
            Descriptor item = default(Descriptor);
            item.SetupDescriptor(
                string.Format(UI.BUILDINGEFFECTS.MAX_WATTAGE,
                    GameUtil.GetFormattedWattage(maxWattageAsFloat, GameUtil.WattageFormatterUnit.Automatic)),
                string.Format(UI.BUILDINGEFFECTS.TOOLTIPS.MAX_WATTAGE),
                Descriptor.DescriptorType.Effect);
            Building component2 = go.GetComponent<Building>();
            BuildingDef def = component2.Def;
            if (def.EffectDescription == null)
            {
                def.EffectDescription = new List<Descriptor>();
            }

            def.EffectDescription.Add(item);
        }
    }

    [HarmonyPatch(typeof(Wire), nameof(Wire.GetMaxWattageAsFloat),
        new Type[] { typeof(Wire.WattageRating) })]
    internal class SuperToilet
    {
        static void Postfix(ref float __result, Wire.WattageRating rating)
        {
            switch (rating)
            {
                case Wire.WattageRating.Max500:
                    __result = 500f;
                    break;
                case Wire.WattageRating.Max1000:
                    __result = 1000f;
                    break;
                case Wire.WattageRating.Max2000:
                    // 原 mod 行为：普通电线 2kW -> 20kW
                    __result = 20000f;
                    break;
                case Wire.WattageRating.Max20000:
                    __result = 20000f;
                    break;
                case Wire.WattageRating.Max50000:
                    __result = 100000f;
                    break;
                case Wire.WattageRating.Max4000:
                    // 绝缘导线保持 4kW，否则会掉进 default 被抬到 100kW
                    __result = 4000f;
                    break;
                default:
                    // NumRatings 及以后新增的档位：超级高压线 100kW
                    __result = 100000f;
                    break;
            }
        }
    }

    // 新增超级高压线：注册建筑字符串 + 进电力规划屏
    [HarmonyPatch(typeof(GeneratedBuildings), nameof(GeneratedBuildings.LoadGeneratedBuildings))]
    internal class SuperWire
    {
        static void Prefix()
        {
            AddBuildingStrings(SuperHighWattageWireConfig.Id,
                SuperHighWattageWireConfig.DisplayName,
                SuperHighWattageWireConfig.Description,
                SuperHighWattageWireConfig.Description);
            ModUtil.AddBuildingToPlanScreen("Power", SuperHighWattageWireConfig.Id);
        }

        static void AddBuildingStrings(string buildingId, string name, string description, string effect)
        {
            Strings.Add(new string[]
            {
                "STRINGS.BUILDINGS.PREFABS." + buildingId.ToUpperInvariant() + ".NAME",
                UI.FormatAsLink(name, buildingId)
            });
            Strings.Add(new string[]
            {
                "STRINGS.BUILDINGS.PREFABS." + buildingId.ToUpperInvariant() + ".DESC",
                description
            });
            Strings.Add(new string[]
            {
                "STRINGS.BUILDINGS.PREFABS." + buildingId.ToUpperInvariant() + ".EFFECT",
                effect
            });
        }
    }

    [HarmonyPatch(typeof(Techs), nameof(Techs.Init))]
    internal class DbInitializePatch
    {
        [HarmonyPostfix]
        public static void Postfix()
        {
            Tech tech = Db.Get().Techs.Get("AdvancedPowerRegulation");
            if (!tech.unlockedItemIDs.Contains(SuperHighWattageWireConfig.Id))
            {
                tech.unlockedItemIDs.Add(SuperHighWattageWireConfig.Id);
            }
        }
    }
}
