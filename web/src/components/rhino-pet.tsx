"use client";

import { useEffect, useState } from "react";

type RhinoMood = "idle" | "guide" | "success" | "warning" | "error";

type RhinoPetProps = {
  mood: RhinoMood;
  message: string;
  onTap: () => void;
};

const moodFace: Record<RhinoMood, { eyes: string; cheeks: boolean }> = {
  idle: { eyes: "● ●", cheeks: false },
  guide: { eyes: "◕ ◕", cheeks: true },
  success: { eyes: "^ ^", cheeks: true },
  warning: { eyes: "◑ ◑", cheeks: false },
  error: { eyes: "> <", cheeks: false },
};

const moodColor: Record<RhinoMood, string> = {
  idle: "#e8f5e9",
  guide: "#c8e6c9",
  success: "#a5d6a7",
  warning: "#fff3e0",
  error: "#ffebee",
};

export function RhinoPet({ mood, message, onTap }: RhinoPetProps) {
  const [showBubble, setShowBubble] = useState(true);
  const [wiggle, setWiggle] = useState(false);
  const face = moodFace[mood];

  useEffect(() => {
    setShowBubble(true);
    setWiggle(true);
    const timer = setTimeout(() => setWiggle(false), 400);
    return () => clearTimeout(timer);
  }, [message]);

  return (
    <div className="fixed bottom-28 right-3 z-40 flex flex-col items-end gap-2 sm:right-5">
      {showBubble && (
        <div
          className="bubble-appear relative max-w-[240px] rounded-2xl px-4 py-3 text-sm leading-relaxed"
          style={{
            background: "white",
            boxShadow: "var(--shadow-bubble)",
            color: "var(--text)",
          }}
        >
          {message}
          <div
            className="absolute -bottom-2 right-6 h-4 w-4 rotate-45"
            style={{ background: "white" }}
          />
        </div>
      )}

      <button
        type="button"
        onClick={() => {
          setWiggle(true);
          setTimeout(() => setWiggle(false), 400);
          onTap();
        }}
        className={`touch-scale float-bounce relative flex h-[72px] w-[72px] flex-col items-center justify-center rounded-full border-2 border-white ${wiggle ? "rhino-wiggle" : ""}`}
        style={{
          background: moodColor[mood],
          boxShadow: "var(--shadow-float)",
        }}
        aria-label="サイに話しかける"
      >
        <span className="text-[10px] font-medium" style={{ color: "var(--text-secondary)" }}>
          {face.eyes}
        </span>
        <span className="text-2xl leading-none">🦏</span>
        {face.cheeks && (
          <span className="absolute bottom-3 left-3 h-2 w-2 rounded-full bg-pink-200 opacity-70" />
        )}
        {face.cheeks && (
          <span className="absolute bottom-3 right-3 h-2 w-2 rounded-full bg-pink-200 opacity-70" />
        )}
      </button>
    </div>
  );
}
