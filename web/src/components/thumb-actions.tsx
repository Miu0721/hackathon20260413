type ThumbActionsProps = {
  onPrimary: () => void;
  onSecondary: () => void;
};

export function ThumbActions({ onPrimary, onSecondary }: ThumbActionsProps) {
  return (
    <section className="card p-5">
      <p className="text-xs font-semibold" style={{ color: "var(--text-secondary)" }}>
        クイックアクション
      </p>
      <div className="mt-3 grid grid-cols-2 gap-3">
        <button
          type="button"
          onClick={onPrimary}
          className="touch-scale rounded-2xl px-4 py-3.5 text-sm font-semibold text-white"
          style={{ background: "var(--primary)" }}
        >
          すぐ集中する
        </button>
        <button
          type="button"
          onClick={onSecondary}
          className="touch-scale rounded-2xl px-4 py-3.5 text-sm font-semibold"
          style={{ background: "var(--bg-soft)", color: "var(--text)" }}
        >
          ミニ休憩を取る
        </button>
      </div>
    </section>
  );
}
