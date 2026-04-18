"use client";

import { useMemo, useRef, useState } from "react";
import type { SwipeCard } from "@/lib/product-data";

type SwipeDeckProps = {
  cards: SwipeCard[];
  onDecision: (decision: "skip" | "apply", card: SwipeCard) => void;
};

const energyLabel = {
  high: "重め",
  normal: "ふつう",
  low: "軽い",
};

const energyColor = {
  high: { bg: "#fff3e0", text: "#e65100" },
  normal: { bg: "#e8f5e9", text: "#2e7d32" },
  low: { bg: "#e3f2fd", text: "#1565c0" },
};

export function SwipeDeck({ cards, onDecision }: SwipeDeckProps) {
  const [index, setIndex] = useState(0);
  const [dragX, setDragX] = useState(0);
  const [isDragging, setIsDragging] = useState(false);
  const startX = useRef<number | null>(null);

  const current = cards[index];
  const next = cards[index + 1];

  const badge = useMemo(() => {
    if (dragX > 80) return "やる！";
    if (dragX < -80) return "あとで";
    return null;
  }, [dragX]);

  const decide = (decision: "skip" | "apply") => {
    if (!current) return;
    onDecision(decision, current);
    setIndex((prev) => Math.min(prev + 1, cards.length));
    setDragX(0);
    setIsDragging(false);
  };

  if (!current) {
    return (
      <div className="card p-6 text-center">
        <p className="text-lg font-bold" style={{ color: "var(--primary)" }}>
          今日の提案はクリア！
        </p>
        <p className="mt-2 text-sm" style={{ color: "var(--text-secondary)" }}>
          サイが次のヒントを集めてるよ 🦏💭
        </p>
      </div>
    );
  }

  return (
    <div className="relative">
      {next ? (
        <div className="card absolute inset-0 translate-y-2 scale-[0.97] opacity-40" />
      ) : null}

      <article
        className="card relative overflow-hidden p-5 transition-transform duration-150"
        style={{ transform: `translateX(${dragX}px) rotate(${dragX * 0.04}deg)` }}
        onPointerDown={(event) => {
          setIsDragging(true);
          startX.current = event.clientX;
        }}
        onPointerMove={(event) => {
          if (!isDragging || startX.current === null) return;
          setDragX(event.clientX - startX.current);
        }}
        onPointerUp={() => {
          if (dragX > 95) decide("apply");
          else if (dragX < -95) decide("skip");
          else {
            setDragX(0);
            setIsDragging(false);
          }
          startX.current = null;
        }}
        onPointerCancel={() => {
          setDragX(0);
          setIsDragging(false);
          startX.current = null;
        }}
      >
        <div className="absolute right-4 top-4">
          <span
            className="rounded-full px-2.5 py-1 text-xs font-medium"
            style={{
              background: energyColor[current.energy].bg,
              color: energyColor[current.energy].text,
            }}
          >
            {energyLabel[current.energy]}
          </span>
        </div>

        {badge ? (
          <div
            className="absolute left-4 top-4 rounded-xl px-3 py-1 text-xs font-bold"
            style={{
              background: badge === "やる！" ? "#e8f5e9" : "#fff3e0",
              color: badge === "やる！" ? "#2e7d32" : "#e65100",
            }}
          >
            {badge}
          </div>
        ) : null}

        <h3 className="mt-1 text-lg font-bold" style={{ color: "var(--text)" }}>
          {current.title}
        </h3>
        <p className="mt-2 text-sm leading-relaxed" style={{ color: "var(--text-secondary)" }}>
          {current.body}
        </p>

        <div className="mt-4 rounded-xl p-3" style={{ background: "var(--bg-soft)" }}>
          <p className="text-xs font-medium" style={{ color: "var(--primary)" }}>
            サイからの提案
          </p>
          <p className="mt-1 text-sm" style={{ color: "var(--text)" }}>
            {current.suggestion}
          </p>
        </div>

        <div className="mt-4 flex items-end justify-between">
          <div>
            <p className="text-xs" style={{ color: "var(--text-secondary)" }}>想定削減</p>
            <p className="text-xl font-bold" style={{ color: "var(--primary)" }}>
              {current.minutes}分
            </p>
          </div>
          <p className="text-xs" style={{ color: "var(--muted)" }}>
            ← あとで ／ やる →
          </p>
        </div>
      </article>

      <div className="mt-3 grid grid-cols-2 gap-3">
        <button
          type="button"
          onClick={() => decide("skip")}
          className="touch-scale rounded-2xl px-4 py-3 text-sm font-semibold"
          style={{
            background: "#fff3e0",
            color: "#e65100",
          }}
        >
          あとで
        </button>
        <button
          type="button"
          onClick={() => decide("apply")}
          className="touch-scale rounded-2xl px-4 py-3 text-sm font-semibold"
          style={{
            background: "var(--primary)",
            color: "white",
          }}
        >
          やる！
        </button>
      </div>
    </div>
  );
}
