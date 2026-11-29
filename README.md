# KKPhim — iOS Movie App (cá nhân)

App xem phim native iOS, nguồn dữ liệu từ phimapi.com (KKPhim/OPhim).
100% SwiftUI, không WebView, player in-app dùng KSPlayer.
Build unsigned IPA qua GitHub Actions, ký bằng eSign trên iPhone.

---

## 📋 Yêu cầu

- iPhone iOS 14.0+
- Tài khoản GitHub
- Cert P12 + mobileprovision (mày tự có, dùng cho eSign)
- App **Working Copy** (miễn phí trên App Store) — để push code lên GitHub
- App **eSign** (cài qua AltStore hoặc sideload riêng)
- App **Files** (có sẵn iOS) — để tải artifact

---

## 🚀 Quy trình build từ iPhone (không cần Mac)

### Bước 1 — Push source lên GitHub

1. Tạo repo mới trên GitHub (khuyến nghị **Public** — macOS runner miễn phí không giới hạn trên repo public. Repo private tốn 2000 phút/tháng free tier)
   - Vào github.com → dấu **+** góc trên phải → **New repository**
   - Đặt tên bất kỳ, ví dụ `kkphim-app`
   - Chọn **Public**, KHÔNG khởi tạo README/gitignore (để trống)
   - Bấm **Create repository**

2. Mở **Working Copy** trên iPhone
   - Bấm **+** → **Clone** → dán URL repo vừa tạo → Clone

3. Copy source code từ response này:
   - Trong Working Copy, mở repo vừa clone
   - Bấm **+** ở góc trên → **Create File** hoặc **Create Folder**
   - Tạo đúng cấu trúc:
   ```
   project.yml
   README.md
   LICENSE-NOTES.md
   .gitignore
   .github/
     workflows/
       build.yml
   Sources/
     Info.plist   ← file plist riêng, xem ghi chú bên dưới
     App/
       KKPhimApp.swift
       RootTabView.swift
       PlayerStore.swift
     Theme/
       Theme.swift
     Models/
       Movie.swift
       MovieDetail.swift
       Responses.swift
     Networking/
       APIClient.swift
       Endpoints.swift
     Persistence/
       LibraryStore.swift
     Components/
       MovieCard.swift
       Carousel.swift
       SectionRow.swift
     Features/
       Home/
         HomeView.swift
         HomeViewModel.swift
       Explore/
         ExploreView.swift
         ExploreViewModel.swift
         SeeAllView.swift
       Rankings/
         RankingsView.swift
         RankingsViewModel.swift
       Search/
         SearchView.swift
         SearchViewModel.swift
         SearchHistoryStore.swift
       Detail/
         DetailView.swift
         DetailViewModel.swift
       Library/
         LibraryView.swift
       Player/
         PlayerScreen.swift
         PlayerViewModel.swift
     Resources/
       Assets.xcassets/
         AppIcon.appiconset/
           Contents.json
           (các file PNG icon)
   ```

4. **Quan trọng — Info.plist**: XcodeGen generate Info.plist từ `project.yml` (phần `info.properties`), **KHÔNG cần** file `Info.plist` vật lý trong `Sources/`. Nhưng nếu mày thấy XcodeGen không tự sinh, thêm file `Sources/Info.plist` với nội dung:

   ```xml
   <?xml version="1.0" encoding="UTF-8"?>
   <!DOCTYPE plist PUBLIC "-//Apple//DTD PLIST 1.0//EN" "http://www.apple.com/DTDs/PropertyList-1.0.dtd">
   <plist version="1.0">
   <dict>
     <key>CFBundleDisplayName</key><string>KKPhim</string>
     <key>CFBundleIdentifier</key><string>com.nyx.kkphim</string>
     <key>CFBundleShortVersionString</key><string>1.0.0</string>
     <key>CFBundleVersion</key><string>1</string>
     <key>UILaunchScreen</key><dict/>
     <key>UIUserInterfaceStyle</key><string>Dark</string>
     <key>UISupportedInterfaceOrientations</key>
     <array>
       <string>UIInterfaceOrientationPortrait</string>
       <string>UIInterfaceOrientationLandscapeLeft</string>
       <string>UIInterfaceOrientationLandscapeRight</string>
     </array>
     <key>UIBackgroundModes</key><array><string>audio</string></array>
     <key>NSAppTransportSecurity</key>
     <dict><key>NSAllowsArbitraryLoads</key><true/></dict>
   </dict>
   </plist>
   ```

5. Push code:
   - Trong Working Copy, bấm **Commit** → ghi message → **Commit & Push**
   - Nếu repo mới, Working Copy hỏi authentication → dùng Personal Access Token
     - Tạo token: github.com → Settings → Developer settings → Personal access tokens → Tokens (classic) → Generate new token → check **repo** → copy
     - Dán token làm password khi push

### Bước 2 — GitHub Actions tự build IPA

1. Vào repo trên Safari (github.com/user/kkphim-app)
2. Tab **Actions** → workflow **Build unsigned IPA** sẽ tự chạy sau push đầu tiên
3. Nếu chưa chạy tự động: bấm workflow → **Run workflow** → **Run workflow** (nút xanh)
4. Chờ ~10–15 phút (lần đầu resolve SPM chậm hơn)
5. Khi workflow xanh ✅:
   - Bấm vào run đó
   - Kéo xuống dưới, mục **Artifacts**
   - Bấm **KKPhim-unsigned** để tải `.zip`
6. Tải về Files app → giải nén → được `KKPhim-unsigned.ipa`

### Bước 3 — Ký eSign và cài

1. Mở **eSign**
2. Tab **File** → **Import** → chọn `KKPhim-unsigned.ipa` từ Files
3. Bấm vào file IPA vừa import → chọn **Signature**
4. Trong màn hình signature:
   - **Certificate**: chọn cert P12 của mày (import trước nếu chưa có — tab Settings → Certificate → Import)
   - **Provisioning**: chọn mobileprovision tương ứng
   - **Bundle ID**: để nguyên `com.nyx.kkphim` hoặc đổi nếu cert mày yêu cầu (cert free Apple ID thường cần bundle id match với App ID đã register)
5. Bấm **Sign** → chờ ~30s
6. Sau khi sign xong, bấm vào file mới → **Install**
7. iOS sẽ hỏi trust: **Settings → General → VPN & Device Management → [Developer App của mày] → Trust**
8. Mở app KKPhim → thưởng thức

---

## 🔧 Troubleshooting

### Build workflow fail

**Lỗi: "xcodebuild: error: Unable to find a destination matching"**
- Nguyên nhân: macOS runner version mới không còn iOS 14 SDK
- Fix: sửa `project.yml` phần `deploymentTarget` từ `"14.0"` lên `"15.0"` (vẫn cover 99% iPhone hiện tại)

**Lỗi: "The package dependency 'KSPlayer' could not be resolved"**
- Nguyên nhân: version pin không tồn tại hoặc repo đổi tag
- Fix: vào `project.yml`, đổi `from: 2.1.0` thành `from: 2.0.0` hoặc bỏ pin hoàn toàn (dùng `branch: main`)

**Lỗi: "Cannot find KSPlayer in scope" trong PlayerScreen.swift**
- Nguyên nhân: package resolve fail nhưng archive vẫn tiếp tục
- Fix: kiểm tra log bước "Resolve Swift packages" — nếu bước đó fail, các bước sau cũng fail. Đọc log kỹ.

**Lỗi: "Invalid Bundle. The bundle at ... does not contain a bundle executable"**
- Nguyên nhân: archive fail một phần, thiếu binary
- Fix: rerun workflow (cache có thể hỏng lần đầu)

### App crash khi mở

**Crash ở splash, không vào được app**
- Kiểm tra Info.plist có `UILaunchScreen` không (nếu không sẽ bị iOS reject)
- Nếu mày đã dùng Info.plist vật lý, xóa `GENERATE_INFOPLIST_FILE: "NO"` trong project.yml hoặc để XcodeGen tự merge

**Crash ở PlayerScreen**
- KSPlayer API có thể khác version. Mở Xcode local (nếu có) hoặc đọc log eSign, xem dòng `fatalError` nào
- Thường gặp: `coordinator.playerLayer` nil, `.onStateChanged` không tồn tại → pin KSPlayer exact version và kiểm tra API trong repo GitHub của nó

### Stream không phát được

**Màn hình đen, chỉ loading**
- Nguyên nhân: CDN kkphim block request thiếu header, hoặc stream là m3u8 cần token dynamic
- Fix 1: kiểm tra header UA + Referer trong `makeOptions()` đã đúng chưa
- Fix 2: thử server khác trong app (nhiều phim có nhiều server, server đầu có thể hỏng)
- Fix 3: nếu stream là `.mp4` trực tiếp mà vẫn fail → kiểm tra ATS (`NSAllowsArbitraryLoads` đã có chưa)

**Lỗi 403 Forbidden**
- Đây là CDN require `Referer` header khớp domain gốc. Thử đổi Referer trong `makeOptions()` từ `https://kkphim.com/` thành `https://phimapi.com/` hoặc domain mà mày curl thấy response thành công

### eSign không cài được

**"Unable to install — invalid signature"**
- Cert P12 hết hạn → renew cert
- Bundle ID không khớp App ID trong mobileprovision → trong eSign phần signature, bật **Remove app limit** + **Change Bundle ID** thành một cái bất kỳ đã register

**"Untrusted Developer"**
- Chưa trust cert: Settings → General → VPN & Device Management → trust

**App mở rồi tắt ngay (< 1s)**
- Cert free Apple ID đã hết 7 ngày → re-sign
- Hoặc app crash thật → xem log eSign tab Console

---

## 📡 API endpoints reference (phimapi.com)

| Mục đích | Endpoint |
|---|---|
| Phim mới | `GET /danh-sach/phim-moi-cap-nhat?page=N` |
| Thể loại | `GET /the-loai` |
| Phim theo thể loại | `GET /v1/api/the-loai/{slug}?page=N` |
| Quốc gia | `GET /quoc-gia` |
| Phim theo quốc gia | `GET /v1/api/quoc-gia/{slug}?page=N` |
| Phim lẻ/bộ/hoạt hình | `GET /v1/api/danh-sach/{slug}?page=N` |
| Tìm kiếm | `GET /v1/api/tim-kiem?keyword=...&page=N` |
| Chi tiết phim | `GET /phim/{slug}` |

Nếu API đổi cấu trúc, sửa `Sources/Networking/Endpoints.swift` và `Sources/Models/*`.

---

## 🎯 Feature summary

- ✅ 5 tab: Trang chủ, Khám phá, Xếp hạng, Tìm kiếm, Của tôi
- ✅ Carousel hero + 4 section home
- ✅ Filter theo loại/thể loại/quốc gia
- ✅ Top ranking phim bộ / phim lẻ
- ✅ Tìm kiếm debounce + lịch sử 30 từ gần nhất
- ✅ Thư viện 4 mục: Đang xem / Đã xem / Xem sau / Yêu thích
- ✅ Player KSPlayer: seek, speed, server switch, episode picker, next/prev, landscape
- ✅ Auto-save progress 5s, resume đúng chỗ
- ✅ Dark mode, tiếng Việt toàn bộ, không quảng cáo, không tracking

---

## 📝 Roadmap (nếu mày muốn mở rộng)

- [ ] Download offline (HLS downloader — phức tạp, cần AVAssetDownloadTask)
- [ ] AirPlay explicit button (hiện tại dùng system Control Center)
- [ ] PiP explicit button
- [ ] Subtitle track selection (nếu stream có multi sub)
- [ ] Cast Chromecast (cần Google Cast SDK — không sideload được dễ)
- [ ] Widget "Tiếp tục xem" (WidgetKit)
- [ ] Shortcuts integration (AppIntents)

---

## 📄 License

Xem `LICENSE-NOTES.md`. Tóm tắt: dùng cá nhân → OK. Phân phối → KSPlayer GPL
buộc mày phải public source.

---

## 🙏 Credits

- Data: phimapi.com (KKPhim/OPhim public API)
- Player: KSPlayer (kingslay/KSPlayer)
- Image loading: SDWebImageSwiftUI
- Build: GitHub Actions macOS runner
