type HeroCardProps = {
  streakDays: number;
  usageMinutes: number;
};

export function HeroCard({ streakDays, usageMinutes }: HeroCardProps) {
  return (
    <section className="card p-6">
      <p className="text-sm font-medium" style={{ color: "var(--primary)" }}>
        おかえり！今日も一緒にがんばろう
      </p>
      <h1 className="mt-2 text-xl font-bold" style={{ color: "var(--text)" }}>
        サイと一緒に、集中リズム
      </h1>
      <p className="mt-2 text-sm leading-relaxed" style={{ color: "var(--text-secondary)" }}>
        カードをスワイプして、次にやることを1つずつ決めていこう。
      </p>

      <div className="mt-5 grid grid-cols-2 gap-3">
        <div className="rounded-2xl p-4" style={{ background: "var(--bg-soft)" }}>
          <p className="text-xs font-medium" style={{ color: "var(--text-secondary)" }}>
            連続達成
          </p>
          <p className="mt-1 text-2xl font-bold" style={{ color: "var(--primary)" }}>
            {streakDays}
            <span className="ml-0.5 text-sm font-medium">日</span>
          </p>
        </div>
        <div className="rounded-2xl p-4" style={{ background: "var(--bg-soft)" }}>
          <p className="text-xs font-medium" style={{ color: "var(--text-secondary)" }}>
            本日の使用
          </p>
          <p className="mt-1 text-2xl font-bold" style={{ color: "var(--text)" }}>
            {usageMinutes}
            <span className="ml-0.5 text-sm font-medium">分</span>
          </p>
        </div>
      </div>
    </section>
  );
}
