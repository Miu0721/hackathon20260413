export type NavTab = "home" | "focus" | "insights" | "profile";

export type SwipeCard = {
  id: string;
  title: string;
  body: string;
  minutes: number;
  energy: "high" | "normal" | "low";
  suggestion: string;
};

export const navItems: { key: NavTab; label: string; icon: string }[] = [
  { key: "home", label: "ホーム", icon: "🏠" },
  { key: "focus", label: "フォーカス", icon: "🎯" },
  { key: "insights", label: "分析", icon: "📊" },
  { key: "profile", label: "設定", icon: "⚙️" },
];

export const swipeCards: SwipeCard[] = [
  {
    id: "card-1",
    title: "寝る前スクロール",
    body: "23:20以降にSNSを開くと、翌朝の集中力が落ちやすい傾向。",
    minutes: 42,
    energy: "high",
    suggestion: "22:45にサイがやさしく退出リマインド",
  },
  {
    id: "card-2",
    title: "通知トリガー",
    body: "「いいね通知」直後に15分以上の連続閲覧が発生。",
    minutes: 31,
    energy: "normal",
    suggestion: "通知をまとめて受け取るモードへ",
  },
  {
    id: "card-3",
    title: "無目的な再起動",
    body: "アプリを閉じてから3分以内の再オープンが多め。",
    minutes: 19,
    energy: "low",
    suggestion: "1タップで3分リセット呼吸を開始",
  },
];

export const microTips = [
  "左スワイプ: 後で",
  "右スワイプ: 今すぐ実行",
  "下のボタンでも同じ操作",
];
