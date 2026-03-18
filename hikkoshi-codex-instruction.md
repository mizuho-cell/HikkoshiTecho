# Codex指示書: ひっこし手帖 MVP

> **対象**: Claude Code / Codex（Tab補完 + TODO駆動実装）
> **アーキテクチャ**: SwiftUI + SwiftData（ローカルオンリー）
> **最小対応OS**: iOS 17.0
> **言語**: Swift 5.9+

---

## 0. 本書の読み方

- `TODO:` コメントが実装指示。上から順に処理する。
- `// DECISION:` は確定済み設計判断。変更不要。
- `// IMPROVE:` は元仕様からの改善点。理由を併記。
- ファイル単位で完結するよう依存関係順に並べてある。

---

## 1. プロジェクト構成

```
HikkoshiTecho/
├── App/
│   ├── HikkoshiTechoApp.swift         // エントリポイント
│   └── AppState.swift                 // アプリ全体の状態管理
├── Models/
│   ├── UserProfile.swift              // オンボーディング入力データ
│   ├── MoveTask.swift                 // 引っ越しタスク
│   ├── TaskCategory.swift             // タスクカテゴリ enum
│   ├── OfferSlot.swift                // 提携枠
│   └── AffiliateOffer.swift           // アフィリエイトオファー
├── Services/
│   ├── TaskGenerator.swift            // 条件別タスク自動生成
│   ├── NotificationService.swift      // ローカル通知
│   ├── AnalyticsService.swift         // 匿名イベント送信
│   └── OfferProvider.swift            // 提携オファー静的定義
├── Views/
│   ├── Onboarding/
│   │   ├── OnboardingContainerView.swift
│   │   ├── MoveDateStepView.swift
│   │   ├── HouseholdStepView.swift
│   │   ├── VehiclePetStepView.swift
│   │   ├── AddressStepView.swift
│   │   └── NotificationStepView.swift
│   ├── Home/
│   │   ├── HomeView.swift             // 進捗サマリー + カテゴリ一覧
│   │   └── ProgressRingView.swift     // 完了率リング
│   ├── TaskList/
│   │   ├── TaskListView.swift         // カテゴリ別タスク一覧
│   │   └── TaskRowView.swift          // 個別タスク行
│   ├── TaskDetail/
│   │   ├── TaskDetailView.swift       // タスク詳細 + 収益枠
│   │   ├── OfficialLinkSection.swift  // 公式リンク区画
│   │   ├── OfferSlotSection.swift     // 提携枠区画
│   │   └── RequiredDocsView.swift     // 必要書類一覧
│   └── Components/
│       ├── CategoryBadge.swift
│       ├── DueDateLabel.swift
│       └── DisclaimerBanner.swift     // 信頼維持文言バナー
├── Resources/
│   ├── TaskTemplates.json             // タスクテンプレートデータ
│   └── OfferDefinitions.json          // 提携オファー静的データ
└── Extensions/
    ├── Date+Offset.swift
    └── Color+App.swift
```

---

## 2. モデル定義

### 2.1 UserProfile.swift

```swift
import SwiftData
import Foundation

// DECISION: SwiftData + ローカル保存。サーバー不要。
@Model
final class UserProfile {
    var moveDate: Date
    var householdType: HouseholdType
    var hasVehicle: Bool
    var hasBike: Bool          // IMPROVE: 原案は車・バイク一括だが、手続き先が異なるため分離
    var hasPet: Bool
    var petType: PetType?      // IMPROVE: ペット種別で手続きが変わる（犬は畜犬登録必須）
    var fromPrefecture: String
    var toPrefecture: String
    var notificationEnabled: Bool
    var createdAt: Date
    var onboardingCompleted: Bool

    // TODO: init を実装。createdAt = Date(), onboardingCompleted = false をデフォルトにする

    enum HouseholdType: String, Codable, CaseIterable {
        case single = "単身"
        case couple = "夫婦"
        case family = "家族"
        // IMPROVE: 「夫婦」を追加。単身/家族の2択では子なし夫婦の手続き（国保世帯主変更等）が漏れる
    }

    enum PetType: String, Codable, CaseIterable {
        case dog = "犬"
        case cat = "猫"
        case bird = "鳥"
        case other = "その他"
    }
}
```

### 2.2 TaskCategory.swift

```swift
import Foundation

enum TaskCategory: String, Codable, CaseIterable, Identifiable {
    case administrative = "行政手続"
    case postal = "郵便・転送"
    case utilities = "電気・ガス・水道"
    case internet = "ネット回線"
    case privateAddress = "民間住所変更"
    case vehicle = "車・バイク"        // IMPROVE: 独立カテゴリ化。車検証・自賠責・任意保険の手続きが多い
    case pet = "ペット関連"            // IMPROVE: 犬の畜犬登録変更は法的義務。独立させて漏れ防止
    case movingDay = "引っ越し当日"    // IMPROVE: 搬出入・掃除・鍵返却等の当日タスクを追加

    var id: String { rawValue }

    var iconName: String {
        // TODO: 各カテゴリに SF Symbols のアイコン名を返す
        // administrative -> "building.columns"
        // postal -> "envelope"
        // utilities -> "bolt.fill"
        // internet -> "wifi"
        // privateAddress -> "creditcard"
        // vehicle -> "car.fill"
        // pet -> "pawprint.fill"
        // movingDay -> "shippingbox.fill"
        fatalError("TODO")
    }

    var sortOrder: Int {
        // TODO: 表示順を返す。行政 → 郵便 → ライフライン → 回線 → 車 → ペット → 民間 → 当日
        fatalError("TODO")
    }
}
```

### 2.3 MoveTask.swift

```swift
import SwiftData
import Foundation

@Model
final class MoveTask {
    @Attribute(.unique) var id: String
    var category: TaskCategory
    var title: String
    var subtitle: String           // IMPROVE: 追加。「転出届を提出」だけでは不十分。補足説明を表示
    var dueOffsetDays: Int         // 引っ越し日からの相対日数（負=前、正=後）
    var absoluteDueDate: Date?     // moveDate + offset で算出
    var estimatedMinutes: Int
    var requiredDocuments: [String]
    var officialLinks: [OfficialLink]
    var status: TaskStatus
    var notes: String
    var hasOfferSlot: Bool         // この taskCategory == .internet のときだけ true
    var isConditional: Bool        // 条件付き生成されたタスクか
    var completedAt: Date?         // IMPROVE: 完了日時を記録。進捗分析に使える

    // TODO: init を実装

    enum TaskStatus: String, Codable {
        case notStarted = "未着手"
        case inProgress = "進行中"    // IMPROVE: 追加。「申請済み・結果待ち」のような中間状態
        case completed = "完了"
        case skipped = "スキップ"     // IMPROVE: 追加。該当しないタスクを明示的にスキップ可能に
    }
}

struct OfficialLink: Codable, Identifiable {
    let id: String
    let label: String
    let url: URL
    let isGovernment: Bool  // IMPROVE: 公的リンクと一般リンクを視覚的に区別するため
}
```

### 2.4 OfferSlot.swift / AffiliateOffer.swift

```swift
import Foundation

// DECISION: 収益枠は .internet カテゴリのタスクにのみ紐づく
struct OfferSlot: Codable, Identifiable {
    let id: String
    let taskCategory: TaskCategory   // 常に .internet
    let label: String                // 常に "スポンサー"
    let offers: [AffiliateOffer]
    let disclosureText: String       // "申込により当アプリが紹介料を受け取る場合があります"
}

struct AffiliateOffer: Codable, Identifiable {
    let id: String
    let providerName: String
    let summary: String              // 対象の目安
    let benefit: String              // 申込特典の短文
    let ctaLabel: String             // "外部サイトへ"
    let destinationURL: URL
    // IMPROVE: アフィリエイトURLにキャンペーンパラメータ付与用
    var trackedURL: URL {
        // TODO: destinationURL に utm_source=hikkoshi_app, utm_medium=affiliate を付与して返す
        fatalError("TODO")
    }
}
```

---

## 3. サービス層

### 3.1 TaskGenerator.swift

```swift
import Foundation

// DECISION: タスク定義は TaskTemplates.json から読み込み、UserProfile の条件でフィルタリング
struct TaskGenerator {

    // TODO: 以下のロジックを実装
    // 1. TaskTemplates.json を Bundle から読み込み、[TaskTemplate] にデコード
    // 2. UserProfile の各プロパティで条件フィルタリング:
    //    - hasVehicle == false → vehicle カテゴリのタスクを除外
    //    - hasBike == false → バイク関連タスクを除外
    //    - hasPet == false → pet カテゴリのタスクを除外
    //    - petType != .dog → 畜犬登録タスクを除外
    //    - householdType == .single → 世帯主変更系タスクを除外
    //    - fromPrefecture == toPrefecture → 転出届不要（同一市区町村の場合は転居届のみ）
    //      IMPROVE: 原案は都道府県単位だが、本来は市区町村単位の判定が必要。
    //      MVPでは都道府県が同じ場合に「同一市区町村ですか？」の確認ステップを追加
    // 3. dueOffsetDays + moveDate から absoluteDueDate を算出
    // 4. [MoveTask] を生成して返す

    static func generate(for profile: UserProfile) -> [MoveTask] {
        // TODO: 実装
        fatalError("TODO")
    }

    // TODO: 引っ越し日変更時の再計算メソッド
    // 既存タスクの absoluteDueDate を再計算し、通知も再スケジュール
    static func recalculateDueDates(tasks: [MoveTask], newMoveDate: Date) {
        // TODO: 実装
        fatalError("TODO")
    }
}
```

### 3.2 TaskTemplates.json 構造

```json
[
  {
    "id": "admin_tenshutsu",
    "category": "行政手続",
    "title": "転出届を提出する",
    "subtitle": "引っ越し14日前から届出可能。旧市区町村の役所で手続き",
    "dueOffsetDays": -14,
    "estimatedMinutes": 30,
    "requiredDocuments": ["本人確認書類", "印鑑", "マイナンバーカード（あれば）"],
    "officialLinks": [
      {
        "id": "link_mynaportal",
        "label": "マイナポータル（オンライン転出届）",
        "url": "https://myna.go.jp/",
        "isGovernment": true
      }
    ],
    "conditions": {
      "samePrefecture": false
    },
    "notes": ""
  }
]
```

```
// TODO: 以下のタスクテンプレートを全て定義する（最低限MVPに必要なもの）
//
// === 行政手続 ===
// - 転出届（異なる市区町村の場合）
// - 転入届（引っ越し後14日以内）
// - 転居届（同一市区町村の場合）
// - マイナンバーカード住所変更
// - 国民健康保険の資格喪失届（該当者）
// - 国民健康保険の加入届（転入先）
// - 国民年金の住所変更
// - 印鑑登録の廃止・再登録
// - 児童手当の認定請求（家族の場合）
//
// === 郵便・転送 ===
// - 郵便局 転居届（e転居 or 窓口）
// - 宅配ボックス/メール便の転送設定
//
// === 電気・ガス・水道 ===
// - 旧居の電気 解約連絡
// - 新居の電気 開通連絡
// - 旧居のガス 閉栓連絡（立ち会い要確認）
// - 新居のガス 開栓予約（立ち会い必須）
// - 旧居の水道 使用中止連絡
// - 新居の水道 使用開始連絡
//
// === ネット回線 ===
// - 旧居のインターネット回線 解約/移転手続き
// - 新居のネット回線を手配する ← hasOfferSlot: true
//
// === 車・バイク（条件: hasVehicle / hasBike） ===
// - 車庫証明の取得（警察署）
// - 車検証の住所変更（運輸支局）
// - 自動車保険の住所変更
// - 運転免許証の住所変更（警察署/免許センター）
// - バイクの住所変更（排気量別に手続き先が異なる旨注記）
//
// === ペット関連（条件: hasPet） ===
// - 犬の畜犬登録変更届（条件: petType == .dog）
// - かかりつけ動物病院の変更/新規探し
//
// === 民間住所変更 ===
// - 銀行口座の住所変更
// - クレジットカードの住所変更
// - 保険（生命/医療）の住所変更
// - 携帯電話の住所変更
// - サブスクリプション各種の住所変更
// - 勤務先への届出
//
// === 引っ越し当日 ===
// - 旧居の最終掃除
// - ガスメーター/電気メーター最終確認
// - 鍵の返却（賃貸の場合）
// - 新居の搬入確認
// - ライフラインの動作確認
```

### 3.3 NotificationService.swift

```swift
import UserNotifications
import Foundation

struct NotificationService {

    // TODO: 通知許可リクエスト
    static func requestAuthorization() async -> Bool {
        // TODO: UNUserNotificationCenter.current().requestAuthorization(options: [.alert, .badge, .sound])
        fatalError("TODO")
    }

    // TODO: タスクの期限に基づくリマインダースケジュール
    // - absoluteDueDate の3日前、1日前、当日の3回
    // - IMPROVE: 原案にはリマインダーの具体仕様がなかった。ユーザーが見逃さないよう3段階通知を採用
    // - 通知IDはタスクID + オフセットで一意にする（例: "admin_tenshutsu_-3"）
    static func scheduleReminders(for task: MoveTask) {
        // TODO: 実装
        fatalError("TODO")
    }

    // TODO: 引っ越し日変更時の通知一括キャンセル＆再スケジュール
    static func rescheduleAll(tasks: [MoveTask]) {
        // TODO: 実装
        fatalError("TODO")
    }

    // TODO: 全通知キャンセル
    static func cancelAll() {
        // TODO: 実装
        fatalError("TODO")
    }
}
```

### 3.4 AnalyticsService.swift

```swift
import Foundation

// DECISION: MVPでは匿名イベントのみ。個人情報は一切送信しない。
// DECISION: ネットワーク未接続ならローカルキュー保存 → 次回起動時送信。MVPではログのみでも可。
struct AnalyticsService {

    enum Event: String {
        case onboardingCompleted = "onboarding_completed"
        case taskCompleted = "task_completed"
        case taskSkipped = "task_skipped"       // IMPROVE: スキップも計測
        case offerViewed = "offer_viewed"
        case offerClicked = "offer_clicked"
        case moveDateChanged = "move_date_changed"  // IMPROVE: 日付変更頻度を把握
    }

    // TODO: イベント送信メソッド
    // MVPフェーズ1: os_log にローカル出力のみ。サーバー送信はフェーズ2以降
    // パラメータは [String: String] の辞書で受け取る
    static func track(_ event: Event, params: [String: String] = [:]) {
        // TODO: 実装
        fatalError("TODO")
    }
}
```

### 3.5 OfferProvider.swift

```swift
import Foundation

// DECISION: CMS不要。静的JSONから読み込み。
// DECISION: 表示順はランダムまたは定義順。恣意的な順位づけはしない。
struct OfferProvider {

    // TODO: OfferDefinitions.json から OfferSlot を読み込んで返す
    // - taskCategory == .internet のスロットのみ
    // - offers は最大3件まで
    // - 表示のたびに offers 配列を .shuffled() する（中立性担保）
    //   IMPROVE: 原案は「順位づけはしない」だが、固定順だと上位固定になるためシャッフル追加
    static func loadOffers() -> OfferSlot? {
        // TODO: 実装
        fatalError("TODO")
    }
}
```

---

## 4. ビュー層

### 4.1 HikkoshiTechoApp.swift（エントリポイント）

```swift
import SwiftUI
import SwiftData

@main
struct HikkoshiTechoApp: App {
    var body: some Scene {
        WindowGroup {
            // TODO: 実装
            // - SwiftData の modelContainer を .internet, UserProfile, MoveTask に設定
            // - UserProfile が存在しない or onboardingCompleted == false → OnboardingContainerView
            // - それ以外 → HomeView
            // - 初回起動時に DisclaimerBanner（「ひっこし手帖は手続き支援ツールです」）をシート表示
            ContentView()
        }
    }
}
```

### 4.2 オンボーディング

```swift
// OnboardingContainerView.swift
// DECISION: ステップ式UI。1画面1質問。3分以内完了が受入基準。
// IMPROVE: プログレスバー追加。全6ステップ中の現在位置を常時表示

// TODO: 以下のステップを TabView + .tabViewStyle(.page) または独自ナビで実装
// Step 1: MoveDateStepView - 引っ越し予定日（DatePicker, 最短=明日, 最長=1年後）
// Step 2: HouseholdStepView - 世帯構成（単身/夫婦/家族 の選択肢）
// Step 3: VehiclePetStepView - 車・バイク・ペット有無（トグル3つ + ペット種別条件表示）
// Step 4: AddressStepView - 旧住所/新住所の都道府県選択
//         IMPROVE: 同一都道府県の場合「同じ市区町村ですか？」の追加質問を表示
// Step 5: NotificationStepView - 通知許可（許可しなくても進める。強制しない）
// Step 6: 確認画面 → 「この内容で始める」ボタン
//         タップで TaskGenerator.generate() 実行 → HomeView へ遷移

// TODO: 各ステップで「戻る」ボタンを実装
// TODO: 入力途中でアプリを閉じても途中状態を保持する（@AppStorage or SwiftData）
```

### 4.3 ホーム画面

```swift
// HomeView.swift
// DECISION: 広告枠なし。チェックリスト体験最優先。

// TODO: 以下を実装
// - 上部: ProgressRingView（全タスク完了率）+ 引っ越しまであとX日
// - 中部: カテゴリ別セクション（各カテゴリのアイコン + 名前 + 完了数/全数）
//         タップで TaskListView(category:) へ遷移
// - 下部なし。広告・バナーは一切置かない
// - IMPROVE: 「次にやるべきこと」セクションを追加
//   期限が近い未完了タスク上位3件をホーム上部に表示。迷わず着手できる導線

// TODO: 引っ越し日変更ボタン（NavigationBar trailing）
// タップで DatePicker シート → 確定で recalculateDueDates + rescheduleAll 実行
```

### 4.4 タスク一覧

```swift
// TaskListView.swift

// TODO: 以下を実装
// - カテゴリでフィルタされた MoveTask の List
// - ソート: status（未着手 > 進行中 > 完了 > スキップ）→ absoluteDueDate 昇順
// - 各行は TaskRowView: チェックマーク + タイトル + 期限ラベル + ステータスバッジ
// - スワイプアクション: 左スワイプで「完了」、右スワイプで「スキップ」
//   IMPROVE: 原案にスキップ機能がなかった。「該当しない」タスクを消せないとUXが悪化する
// - タップで TaskDetailView へ遷移
```

### 4.5 タスク詳細画面（収益ハブ）

```swift
// TaskDetailView.swift
// DECISION: ここが唯一の収益導線配置場所

// TODO: 以下を実装
//
// Section 1: タスク情報
// - タイトル + subtitle
// - 期限（absoluteDueDate を「○月○日まで」形式で表示）
// - 所要時間目安
// - ステータス変更ボタン（未着手 → 進行中 → 完了）
// - メモ欄（自由入力、ローカル保存）
//
// Section 2: 必要書類（RequiredDocsView）
// - requiredDocuments をチェックリスト形式で表示
// - IMPROVE: 個別チェック可能に。「あれ持ったっけ？」の確認に使える
//
// Section 3: 公式リンク（OfficialLinkSection）
// - officialLinks を List 表示
// - isGovernment == true のリンクは盾アイコン付き（信頼性の視覚化）
// - タップで SFSafariViewController（アプリ内ブラウザ）で開く
//   IMPROVE: 外部Safari遷移だとアプリに戻りにくい。公式リンクはSFSafariViewControllerを使う
//
// Section 4: 提携枠（OfferSlotSection）← hasOfferSlot == true の場合のみ表示
// - OfferSlot のデータを表示
// - 見出し: label（"スポンサー"）を灰色小文字で
// - 各オファー: providerName, summary, benefit, ctaLabel ボタン
// - ctaLabel ボタンタップ → UIApplication.shared.open(trackedURL)（外部Safariへ）
//   DECISION: 提携リンクは外部Safari。アプリ内で個人情報入力が発生しないことを担保
// - 枠下部に disclosureText を灰色小文字で固定表示
// - 枠の下に「自分で調べる」リンク（Google検索 "インターネット回線 比較" 等の中立URL）
// - IMPROVE: OfferSlotSection 表示時に AnalyticsService.track(.offerViewed) を発火
// - IMPROVE: CTA タップ時に AnalyticsService.track(.offerClicked, params: ["offer_id": offer.id]) を発火
//
// 提携枠が無いタスクでは Section 4 を一切レンダリングしない
```

### 4.6 DisclaimerBanner.swift

```swift
// TODO: 信頼維持の文言を表示するバナーコンポーネント
//
// 表示する文言（固定）:
// 「ひっこし手帖は引っ越し手続きを整理する支援ツールです。
//   実際の申請・届出は各公式サイトまたは窓口で行ってください。」
//
// 表示タイミング:
// - 初回起動時にシートで表示（「わかりました」ボタンで閉じる）
// - 設定画面からいつでも再表示可能
```

---

## 5. オフライン対応

```
// DECISION: データはSwiftData（ローカル）なので基本オフラインで動作する
// 
// TODO: 以下を確認・実装
// - タスク一覧表示: オフラインで動作すること（SwiftDataなので自動的にOK）
// - タスク完了チェック: オフラインで動作すること
// - 公式リンクタップ: オフライン時にアラート表示
//   「インターネット接続が必要です。接続後に再度お試しください。」
// - 提携枠表示: オフラインでもオファー情報自体は表示する（JSONは同梱）
//   CTAタップ時のみオフラインアラート
// - IMPROVE: NWPathMonitor でネットワーク状態を監視し、オフライン時はリンク系ボタンを
//   グレーアウト + 「オフライン」ラベル表示。エラーアラートより事前回避が良いUX
```

---

## 6. 設定画面

```
// IMPROVE: 原案に設定画面がなかった。以下を追加

// TODO: SettingsView を作成
// - 引っ越し予定日の変更
// - 世帯構成の変更（変更時はタスク再生成。完了済みタスクは保持するか確認ダイアログ）
// - 通知 ON/OFF
// - 「このアプリについて」（DisclaimerBanner の内容 + バージョン情報）
// - 「データを全て削除」（アプリリセット。確認ダイアログ必須）
// - プライバシーポリシーリンク
//   IMPROVE: App Store提出に必要。MVPでも用意しておく
```

---

## 7. デザインガイドライン

```
// TODO: Color+App.swift にアプリカラーを定義

// IMPROVE: 原案にデザイン指定がなかったため追加

// カラーパレット:
// - primary: 引っ越しを連想させる暖色系（例: #E67E22 オレンジ系）
// - secondary: 信頼感のある青系（例: #2980B9）
// - background: システムデフォルト（ライト/ダーク対応）
// - offerSlotBg: 極薄グレー（#F8F8F8）← 提携枠の背景。目立たせすぎない
// - governmentBadge: 緑（#27AE60）← 公的リンクの信頼バッジ

// フォント:
// - システムフォント。カスタムフォントはMVPでは不要
// - タイトル: .title2.bold()
// - 本文: .body
// - 提携枠ラベル/開示文言: .caption.foregroundColor(.secondary)

// ダークモード:
// - TODO: 全画面でダークモード対応を確認。Color+App.swift で Color(UIColor { trait in }) を使う
```

---

## 8. テスト計画

```
// TODO: 以下の XCTest を作成

// === TaskGeneratorTests ===
// - test_単身_車なし_ペットなし → 車・ペットカテゴリのタスクが0件
// - test_家族_車あり_犬あり → 全カテゴリのタスクが生成される + 畜犬登録タスクあり
// - test_家族_猫あり → 畜犬登録タスクなし、かかりつけ病院タスクあり
// - test_同一都道府県 → 転出届なし、転居届あり（MVP: 同一都道府県フラグがtrueの場合）
// - test_引っ越し日変更 → absoluteDueDate が全タスクで再計算される

// === OfferSlotTests ===
// - test_回線タスクのみ提携枠あり → hasOfferSlot == true は .internet カテゴリだけ
// - test_提携枠にスポンサー表記あり → label == "スポンサー"
// - test_提携枠に開示文言あり → disclosureText が空でない
// - test_オファー最大3件 → offers.count <= 3

// === UserProfileTests ===
// - test_初期状態 → onboardingCompleted == false
// - test_オンボーディング完了 → onboardingCompleted == true, タスクが1件以上生成

// === OfflineTests ===
// - test_オフラインでタスク一覧表示可能
// - test_オフラインでタスク完了可能
// - test_オフラインでリンクタップ時エラーハンドリング

// === UITests ===
// - test_オンボーディング3分以内完了（計測）
// - test_ホーム画面に広告枠が存在しない
// - test_提携リンクタップで外部Safari遷移（アプリ内入力なし）
// - test_公式リンクにリンク切れ時の代替案内が出る
//   IMPROVE: URLSession.shared.data で HEAD リクエスト → 404なら「現在リンク先にアクセスできません」表示
```

---

## 9. 受入基準チェックリスト

| # | 基準 | 確認方法 |
|---|------|----------|
| 1 | 3分以内に初回設定完了 → ToDo一覧表示 | UITest計測 |
| 2 | アカウント作成なしで全主要機能利用可 | サインアップ画面が存在しないこと |
| 3 | 収益導線は関連タスク内のみ | 全画面スクリーンショットで広告枠がホーム/一覧に無いこと |
| 4 | 収益導線クリック前に広告/提携と判別可 | スポンサー表記 + 開示文言の目視確認 |
| 5 | アフィリエイト無しでも価値説明可 | 提携枠を非表示にしてもチェックリストとして完結すること |
| 6 | オフラインでタスク閲覧・完了可 | 機内モードで操作確認 |
| 7 | アプリ内で個人情報入力が発生しない | 提携リンク→外部Safari遷移、アプリ内フォーム不在 |

---

## 10. 改善点まとめ（原案からの変更一覧）

| # | 改善内容 | 理由 |
|---|----------|------|
| 1 | 車とバイクを分離（hasBike 追加） | 手続き先が異なる（運輸支局 vs 市区町村）|
| 2 | ペット種別（PetType）追加 | 犬のみ畜犬登録変更が法的義務 |
| 3 | 世帯構成に「夫婦」追加 | 子なし夫婦特有の手続き漏れ防止 |
| 4 | TaskStatus に「進行中」「スキップ」追加 | 未着手/完了の2択では実態に合わない |
| 5 | subtitle フィールド追加 | タイトルだけでは手続き内容が分かりにくい |
| 6 | completedAt フィールド追加 | 完了日時記録で進捗振り返りに対応 |
| 7 | 「引っ越し当日」カテゴリ追加 | 搬出入・鍵返却等の当日タスクが漏れていた |
| 8 | 「車・バイク」「ペット関連」カテゴリ独立化 | 元は条件付きタスクだが件数が多くカテゴリ化が妥当 |
| 9 | 提携オファーのシャッフル表示 | 固定順だと実質的な順位づけになり中立性が崩れる |
| 10 | 通知を3段階（3日前/1日前/当日）に具体化 | 原案は通知の詳細仕様が未定義だった |
| 11 | 「次にやるべきこと」セクション追加 | ホーム画面での行動優先順位を明確化 |
| 12 | 設定画面追加 | 日付変更・通知管理・データ削除の導線が無かった |
| 13 | プライバシーポリシーリンク追加 | App Store提出の必須要件 |
| 14 | ダークモード対応の明示 | 原案に記載なし。iOS標準として対応必須 |
| 15 | 公式リンクは SFSafariViewController | 外部Safari遷移だとアプリ復帰しにくい |
| 16 | NWPathMonitor でオフライン事前検知 | エラーアラートより事前グレーアウトの方がUXが良い |
| 17 | 同一市区町村判定の補足ステップ | 都道府県だけでは転出届/転居届の判定が不正確 |
| 18 | アフィリエイトURLにUTMパラメータ付与 | 成果計測にトラッキングパラメータが必要 |
| 19 | 公式リンクに isGovernment フラグ | 公的リンクと一般リンクの信頼度を視覚的に区別 |
| 20 | タスクスキップ時の分析イベント追加 | 「該当しない」タスクの把握でテンプレート改善に活用 |
