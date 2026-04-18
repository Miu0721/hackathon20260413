import type { NavTab } from "@/lib/product-data";

type ScreenPanelsProps = {
  activeTab: NavTab;
};

const tabs: Record<
  NavTab,
  { title: string; subtitle: string; points: string[]; cta: string }
> = {
  home: {
    title: "今日のコンディション",
    subtitle: "まずは1枚目のカードを右にスワイプして開始",
    points: ["連続集中 24分", "通知トリガー 3回", "目標達成率 78%"],
    cta: "フォーカス開始",
  },
  focus: {
    title: "片手フォーカスモード",
    subtitle: "親指の届く位置で「一時停止」「再開」を完結",
    points: ["残り 18分", "誘惑耐性 +12%", "サイ見守り ON"],
    cta: "3分だけ継続",
  },
  insights: {
    title: "気づきダイジェスト",
    subtitle: "データをまとめてサイがわかりやすく教えてくれるよ",
    points: ["夜間利用 -16%", "再起動回数 -21%", "平均セッション 9分"],
    cta: "改善案を適用",
  },
  profile: {
    title: "自分用に最適化",
    subtitle: "通知の強さ・サイの口調・達成目標をカスタマイズ",
    points: ["通知: ソフト", "キャラ反応: アクティブ", "週間目標: 4h未満"],
    cta: "保存して反映",
  },
};

export function ScreenPanels({ activeTab }: ScreenPanelsProps) {
  const panel = tabs[activeTab];

  return (
    <section className="card p-5">
      <p className="text-xs font-semibold uppercase tracking-wide" style={{ color: "var(--primary)" }}>
        {activeTab}
      </p>
      <h2 className="mt-2 text-lg font-bold" style={{ color: "var(--text)" }}>
        {panel.title}
      </h2>
      <p className="mt-1 text-sm" style={{ color: "var(--text-secondary)" }}>
        {panel.subtitle}
      </p>

      <ul className="mt-4 grid gap-2">
        {panel.points.map((point) => (
          <li
            key={point}
            className="chip px-4 py-2.5 text-sm"
          >
            {point}
          </li>
        ))}
      </ul>

      <button
        type="button"
        className="touch-scale mt-4 w-full rounded-2xl px-4 py-3 text-sm font-semibold text-white"
        style={{ background: "var(--primary)" }}
      >
        {panel.cta}
      </button>
    </section>
  );
}
