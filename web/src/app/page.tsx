"use client";

import { useMemo, useState } from "react";
import { BottomNav } from "@/components/bottom-nav";
import { HeroCard } from "@/components/hero-card";
import { RhinoPet } from "@/components/rhino-pet";
import { ScreenPanels } from "@/components/screen-panels";
import { SwipeDeck } from "@/components/swipe-deck";
import { ThumbActions } from "@/components/thumb-actions";
import { microTips, swipeCards, type NavTab } from "@/lib/product-data";

type RhinoMood = "idle" | "guide" | "success" | "warning" | "error";

export default function Home() {
  const [activeTab, setActiveTab] = useState<NavTab>("home");
  const [guideMessage, setGuideMessage] = useState("やっほー！カードを1枚スワイプしてみてサイ。");
  const [rhinoMood, setRhinoMood] = useState<RhinoMood>("guide");
  const [streakDays, setStreakDays] = useState(6);
  const [usageMinutes, setUsageMinutes] = useState(74);

  const hint = useMemo(() => {
    return microTips[Math.floor((usageMinutes + streakDays) % microTips.length)];
  }, [streakDays, usageMinutes]);

  return (
    <div className="mx-auto min-h-screen w-full max-w-[430px] pb-28 pt-6">
      <main className="space-y-4 px-4">
        <HeroCard streakDays={streakDays} usageMinutes={usageMinutes} />

        <section className="card p-5">
          <div className="flex items-center justify-between">
            <p className="text-xs font-semibold" style={{ color: "var(--primary)" }}>
              スワイプミッション
            </p>
            <span className="chip px-2.5 py-1 text-[11px] font-medium">{hint}</span>
          </div>

          <div className="mt-3">
            <SwipeDeck
              cards={swipeCards}
              onDecision={(decision, card) => {
                if (decision === "apply") {
                  setRhinoMood("success");
                  setGuideMessage(`ナイス！「${card.title}」を実行に入れたサイ！`);
                  setUsageMinutes((prev) => Math.max(prev - 7, 0));
                  setStreakDays((prev) => prev + 1);
                  return;
                }

                setRhinoMood("warning");
                setGuideMessage(`了解、「${card.title}」は後で見返せるようにしたサイ。`);
              }}
            />
          </div>
        </section>

        <ScreenPanels activeTab={activeTab} />

        <ThumbActions
          onPrimary={() => {
            setRhinoMood("success");
            setGuideMessage("フォーカスセッション開始！角のように一点集中サイ！");
          }}
          onSecondary={() => {
            setRhinoMood("idle");
            setGuideMessage("30秒だけ深呼吸しよう。戻る場所はここにあるサイ。");
          }}
        />
      </main>

      <RhinoPet
        mood={rhinoMood}
        message={guideMessage}
        onTap={() => {
          setRhinoMood("guide");
          setGuideMessage("なにか困ったことある？いつでも聞いてサイ！");
        }}
      />

      <BottomNav
        active={activeTab}
        onChange={(tab) => {
          setActiveTab(tab);
          setRhinoMood("guide");
          setGuideMessage(`「${tab}」に来たサイ！ここではこんなことができるよ。`);
        }}
      />
    </div>
  );
}
