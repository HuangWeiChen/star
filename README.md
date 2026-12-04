# 星星點擊挑戰 ⭐️

這是一個使用 SwiftUI 製作的簡單點擊小遊戲，適合剛開始學習 iOS App 開發的學生。

玩家需要在倒數時間結束前，不斷點擊畫面中移動的黃色星星。每成功點擊一次就能獲得 1 分，遊戲結束後可以查看分數或再玩一次。

## 遊戲功能

- 點擊移動的星星獲得分數
- 遊戲倒數計時
- 遊戲結束後可以重新挑戰
- 點擊與星星移動動畫
- 點擊及結束音效
- 遊戲教學頁面
- 遊戲設定頁面
- 可選擇 15、30 或 45 秒遊戲時間
- 可開啟或關閉音效
- 保存最高 10 筆成績
- 排行榜顯示分數與遊玩時間

## 使用技術

- Swift
- SwiftUI
- Observation framework
- `@Observable`
- `@Environment`
- `@State`
- `sheet`
- `fullScreenCover`
- Swift Concurrency 與 `Task.sleep`
- `UserDefaults`
- `AudioToolbox`

## Observation 狀態管理

遊戲使用 `GameModel` 統一管理以下狀態：

- 目前分數
- 剩餘時間
- 星星位置
- 遊戲是否結束
- 遊戲時間設定
- 音效設定
- 排行榜紀錄

`GameModel` 使用 `@Observable` 宣告，並在 App 進入點透過：

```swift
.environment(game)
```

傳入畫面。其他 View 再使用：

```swift
@Environment(GameModel.self) private var game
```

取得同一份遊戲資料。

## 如何遊玩

1. 啟動 App。
2. 可先進入「教學」查看規則。
3. 在「設定」選擇遊戲時間與音效。
4. 按下「開始遊戲」。
5. 快速點擊畫面中移動的黃色星星。
6. 倒數結束後查看分數。
7. 選擇「再玩一次」或回到首頁。
8. 在「排行榜」查看過去的成績。

## 專案檔案

- `MyApp.swift`：建立並注入共用的遊戲狀態。
- `ContentView.swift`：包含遊戲資料模型及所有主要畫面。
- `Assets.xcassets`：App 的圖片與顏色資源。

## 執行需求

- Xcode
- 支援 SwiftUI 與 Observation framework 的 iOS 版本
- iPhone 模擬器或實體 iPhone

## 執行方式

1. 使用 Xcode 開啟專案。
2. 選擇一台 iPhone 模擬器。
3. 按下 Xcode 上方的 Run 按鈕，或使用快捷鍵 `Command + R`。
4. App 啟動後即可遊玩。

## 學習重點

這個專案示範了如何使用簡單的 SwiftUI 元件完成一個小遊戲，也能練習：

- 將共用資料放進 Observable model
- 在不同畫面之間共享狀態
- 使用 sheet 切換頁面
- 使用非同步 Task 製作倒數
- 儲存簡單的本機資料
- 為按鈕與遊戲物件加入動畫和音效
