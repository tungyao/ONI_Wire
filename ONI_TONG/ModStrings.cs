using System.Collections.Generic;

namespace ONI_TONG
{
    // 建筑三件套（NAME/DESC/EFFECT）的多语言表。
    // 语言代码与游戏内一致：en（默认）、zh、ja、ko、ru。
    // 要新增语言时，只需在这里加一项即可，其他代码不用动。
    internal static class ModStrings
    {
        public struct Entry
        {
            public string Name;
            public string Desc;
            public string Effect;
        }

        private static readonly Entry English = new Entry
        {
            Name = "Super High Wattage Wire",
            Desc = "that's cool",
            Effect = "Golden Legend"
        };

        private static readonly Dictionary<string, Entry> Table = new Dictionary<string, Entry>
        {
            ["zh"] = new Entry
            {
                Name = "超级高压电线",
                Desc = "真酷",
                Effect = "金色传说"
            },
            ["ja"] = new Entry
            {
                Name = "超高圧電線",
                Desc = "かっこいい",
                Effect = "黄金伝説"
            },
            ["ko"] = new Entry
            {
                Name = "초고압 전선",
                Desc = "멋지다",
                Effect = "황금 전설"
            },
            ["ru"] = new Entry
            {
                Name = "Сверхвысоковольтный провод",
                Desc = "круто",
                Effect = "Золотая легенда"
            }
        };

        public static Entry Get(string lang)
        {
            if (!string.IsNullOrEmpty(lang))
            {
                string code = lang.ToLowerInvariant();
                // 兼容 zh-cn / zh-tw 这类变体
                foreach (var kv in Table)
                {
                    if (code.StartsWith(kv.Key))
                    {
                        return kv.Value;
                    }
                }
            }

            return English;
        }
    }
}
