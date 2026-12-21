# 學測衝刺 RMGSAT

原生 SwiftUI iOS app，黑白簡約。116 學測（2027-01-22～24）32 天排程打卡＋歷屆分數記錄，
計時以 YPT 為主、app 內備用計時。桌面小工具以大字倒數為主視覺（小/中/大），
不依賴 App Group，小工具自行依日期算倒數與今日任務。

- bundle id：com.cpmrm.RMGSAT（小工具 com.cpmrm.RMGSAT.Widgets）
- 資料本機保存：UserDefaults（打勾、分數）
- 編譯：GitHub Actions（.github/workflows/build.yml）產出未簽名 IPA artifact，
  用自己的證書簽名安裝。推版用手機瀏覽器上傳到 GitHub repo 後自動觸發，
  或在 Actions 頁手動 workflow_dispatch。
