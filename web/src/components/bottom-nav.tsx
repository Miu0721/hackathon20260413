"use client";

import type { NavTab } from "@/lib/product-data";
import { navItems } from "@/lib/product-data";

type BottomNavProps = {
  active: NavTab;
  onChange: (tab: NavTab) => void;
};

export function BottomNav({ active, onChange }: BottomNavProps) {
  return (
    <nav
      className="fixed inset-x-3 bottom-3 z-30 rounded-[24px] px-2 pb-2 pt-1 backdrop-blur-md sm:inset-x-auto sm:left-1/2 sm:w-[390px] sm:-translate-x-1/2"
      style={{
        background: "rgba(255, 255, 255, 0.92)",
        boxShadow: "var(--shadow-float)",
        border: "1px solid var(--card-border)",
      }}
    >
      <ul className="grid grid-cols-4 gap-1">
        {navItems.map((item) => {
          const isActive = item.key === active;
          return (
            <li key={item.key}>
              <button
                type="button"
                onClick={() => onChange(item.key)}
                className="touch-scale flex w-full flex-col items-center rounded-2xl px-2 py-2 text-[11px] font-medium transition-all"
                style={{
                  background: isActive ? "var(--primary-bg)" : "transparent",
                  color: isActive ? "var(--primary)" : "var(--muted)",
                }}
              >
                <span className="text-lg">{item.icon}</span>
                <span>{item.label}</span>
              </button>
            </li>
          );
        })}
      </ul>
    </nav>
  );
}
