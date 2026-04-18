# SABORI RHINO Frontend Redesign Spec

## 1) 全体レイアウト設計

- **Mobile-first shell**: `max-width: 430px` の疑似ネイティブレイアウト
- **Visual hierarchy**:
  1. Hero（現在状態）
  2. Swipe Mission（主タスク）
  3. Context Panel（画面ごとの補助情報）
  4. Thumb Zone（即実行アクション）
  5. Bottom Nav（片手UI導線）
- **Persistent guide**: 右下固定のRhino Pet + 吹き出し

## 2) 画面ごとのワイヤー役割

- **Home**: 今日の状況把握 → すぐ1アクション実行
- **Focus**: 連続集中の実行画面（親指で開始・停止）
- **Insights**: 分析を「次の行動」に変換する画面
- **Profile**: 通知強度・キャラ挙動・目標設定を最短導線で調整

## 3) 必要コンポーネント一覧

- `HeroCard`: 第一印象と重要KPI
- `SwipeDeck`: Tinderライク操作の中核
- `ScreenPanels`: タブ別コンテキスト表示
- `ThumbActions`: 片手で押しやすい主CTA
- `BottomNav`: 迷わせない主導線
- `RhinoPet`: ブランドキャラ + ガイド + リアクション

## 4) デザインシステム

- **Color**:
  - Base: `#070b14`, `#10192a`
  - Neon: `#57e5ff`, `#9c7cff`
  - Friendly accent: `#58f1b3`
  - Feedback: `#ff6f8f`
- **Spacing**:
  - Base spacing: `4px` スケール
  - Section gap: `16px`
- **Radius**:
  - XL: `24px`（主カード）
  - LG: `18px`
  - MD: `14px`
- **Shadow**:
  - Soft depth + neon edge で「厚みと未来感」を両立
- **Typography**:
  - 見出し: Semibold
  - 本文: 14〜15px
  - 補助: 11〜12px

## 5) マイクロインタラクション設計

- **Tap scale**: 押下時 `scale(0.97)` で応答性を明確化
- **Swipe affordance**: 左右ドラッグでラベルを即表示
- **Rhino feedback**:
  - apply時: `success`
  - skip時: `warning`
  - tab切替時: `guide`
- **Ambient motion**:
  - Petの軽い浮遊
  - Heroのshine sweep

## 6) サイの抽象化ルール

- **重厚感**: 角丸の大きい厚めカード + 濃い陰影
- **強さ**: 直線的なタイトルタイポ + 高コントラスト
- **独自性**: Rhino Petを導線の中心に常駐
- **角のモチーフ**: シャープなハイライトとネオンエッジ
