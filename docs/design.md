# お弁当日記 設計書

最終更新: 2026-11-13

何を作るかは `spec.md`、決まっていないことは `open-issues.md` に書く。この設計書には、決まった作り方だけを書く。

状態: 試作で確かめた部分を中心にまとめている。機能ごとの状態(検証済み・試作・未着手)は、10章にまとめた。

## 1. 技術構成

| 項目 | 内容 |
|---|---|
| 言語 | Swift |
| UI | SwiftUI |
| 保存 | SwiftData |
| 対象 OS | iOS 18 以上(iOS 17 から上げた。決定20) |

**SwiftData を選んだ理由**
- 永続化が標準で用意されている
- `@Model` により変更が追跡され、SQL を書かなくてよい
- 注意点: `@Model` は class なので、参照が意図せず共有されることがある

## 2. データモデル

```mermaid
erDiagram
    LunchBox }o--o| Who : "誰に(1つ)"
    LunchBox ||--o{ Event : "イベント名(複数)"
```

フレームは、別テーブルにせず、`LunchBox` の中に持つ(`Frame`)。

**LunchBox(1件の記録)**

| 項目 | 型 | 内容 |
|---|---|---|
| id | UUID | `@Attribute(.unique)` |
| title | String? | 料理名。任意。空は `nil` で保存し、表示で「お弁当」にする(決定19) |
| image | Data | 拡大表示用のメイン画像。`@Attribute(.externalStorage)` で外部ストレージに保存する |
| thumbnail | Data | カレンダーのマスやリスト用の小さい画像。小さいので、そのまま持つ |
| date | Date | 選んだ日付を、日本時間の0時(`startOfDay`)にそろえて保存する。読むときも `startOfDay` で、同じ日かどうかを判定する(4章) |
| memo | String? | 任意 |
| events | [Event]? | 複数(決定、2026-11-11)。任意(`nil` または空でもよい)。`LunchBox` が `Event` を複数持つ、1対多で実装済み(決定、2026-11-12)。`Event` 側に、逆向きの参照は持たない |
| who | Who? | 1つだけ。任意 |
| frame | Frame | テーマと色。必須 |

**Event / Who(名前だけを持つ)**

| 項目 | 型 | 内容 |
|---|---|---|
| id | UUID | `@Attribute(.unique)` |
| name | String | |

- 「誰に」とイベント名は、色を持たない(色を持つのはフレームだけ)
- 登録した名前から選ぶ。表記ゆれを防ぐ
- 名前を削除したとき、記録は残る。削除の前に、その名前が付いた記録から、自分で外す(「誰に」は `nil`、イベントは `events` から取り除く)。`.nullify` だけでは、記録が、消えた名前を指したままになり、画面に残ったため(決定23)
- 「誰に」は1つ、イベント名は複数
- 名前の並べ替えは、`Sequence+App.swift` の `sortedByName()`。`Who` と `Event` を、`Named`(`name` を持つ)として扱う。`@Query` の `sort:` では、名前の変更で、並びが動かなかったので、使う側で並べる

**Frame(`struct`、`Codable`)**

| 項目 | 型 | 内容 |
|---|---|---|
| theme | FrameTheme | `enum`。`String` の raw 値で保存される |
| color | String | `#RRGGBB`(16進数の文字列) |

**FrameTheme(`enum`)**
- いまの `case`(旧デモ): `def`(ほしの枠)、`stripe`、`autumn`、`polaroid`、`cloud`、`note`、`star`、`mascot`
- 作り直す予定の `case`(決定17。未実装): `def`、`stripe`、`autumn`、`mascot`(残す)、`hearts`、`sprig`、`moon`、`garland`、`watercolor`、`wavy`、`film`、`daisy`(足す)。`polaroid`、`cloud`、`note`、`star` は消す
- 保存されるのは、名前(raw 値)。後から `case` を消したり、名前を変えたりすると、保存済みのデータが読めなくなる
- フレームを別テーブルにしない理由: 記録が覚えるのは、テーマと色だけで足りる。ユーザーがフレームを追加する機能はない。テーブルにすると、規模が増える

## 3. 画面と部品

| 部品 | 役割 |
|---|---|
| ホーム | カレンダーとリストを切り替える |
| 詳細 | シート。複数件のときは横にスワイプして切り替える |
| 作成・編集 | 画面。1つで兼用する。写真の選択・縮小・エラー表示は、部品 `PhotosPickerSection` に分けた(2026-11-16)。`Views/Create/` に置き、作成画面でしか使わない。結果は `@Binding` で、メイン画像とサムネイルを、親に返す |
| `FrameView`(大) | フレーム付きの完成カード(横長)。詳細と、作成・編集のプレビューで共有する共通部品。写真は、窓に合わせて `scaledToFill` で表示する(端が切れる) |
| 写真の全体表示 | カードの写真を `PhotoLink`(`NavigationLink`)で包み、押すと写真の全体を見せる(`scaledToFit`)。ズーム遷移(iOS 18。`fullScreenCover` は、下から上がる動きが「拡大」に見えないため、やめた。決定20)。ツールバーに回転ボタン。ピンチ拡大は作らない(2026-11-23) |
| フレーム(小) | カレンダーのマス用の、縦長の小さいカード。`FrameView`(大)とは、別の View として作る(写真の窓の比率が違い、縮小では作れないため) |

**作成・編集の入力途中の扱い**
- `@Model` は class のため、入力欄を記録に直接つなぐと、キャンセルしても元のデータが書き換わる
- そのため、入力途中の内容は一時的な変数(`@State`)に持つ
- 保存ボタンを押したときに、記録へ書き込む
- 親から受け取るだけの値(例: `DayCellView` の `lunchesByDay`)は、`let` で受け取る。`@State` にすると、親が値を変えても、子は最初の値のまま残るため

## 4. カレンダー

**作り方**
- `UICalendarView` は、マス全体の見た目を変えられないため、採用しない
- 月ごとの表示は、`TabView`(`.page`)で切り替える
- 1か月は、42マス(7列×6行)を `LazyVGrid` で並べる。列は `.flexible()` を7つ(間隔 0)にして、画面の幅を7等分する。`Grid` は、列の幅が中身で決まり、7列が画面からはみ出したため使わない
- 1か月は、6行(42マス)に固定する。5行で終わる月は、6行目を空きマスで埋める
  - 以前の「35個以下なら7個足す」では、日曜始まりで28日の月(2026年2月)が、35マスのままだった。42マスに必ずそろうことを、`MonthGroupTests` で確かめた(2026-12-08。2月28日、5月31日、8月31日、12月31日)

**月の持ち方(プロトタイプで検証済み。`verification.md` の2)**
- 前月・今月・来月の3か月分だけを持つ(`[MonthGroup]`)。月を移動するときは、片側に1か月足して反対側を捨てる。今見ている月が、常に真ん中
- 日付は、日本時間の0時ちょうど(`startOfDay`)にそろえる。同じ日かどうかを `==` で比べられる
- 日付の計算には `Calendar.current` を使わず、タイムゾーンを `Asia/Tokyo` に固定した共通の `Calendar`(`Calendar.app`)だけを使う。端末の設定が変わっても、日付が動かないようにするため。画面側も、一番上の View で `calendar` と `timeZone` の環境を同じ値にそろえる(`DatePicker` などが、環境の値を見るため)(決定、2026-11-12)
- 月初の空きマスは、`date` が `nil` の `DayCell` で表す。数は、月初の曜日から決める

**マスの表示**
- 記録がある日: 先頭1件の写真を、フレーム付きの小さいカードで表示する。2件以上は、右下に件数のラベル「×N」を付ける(実装済み。`CountLabel`)
- マスに、タイトルは出さない(狭くて崩れたため。`spec.md` 3章)
- 記録がない日: 日付のみ(15pt)
- 今日: 記録がない日は、日付を青い丸で囲む(30×30、白い文字)。記録がある日は、カードの外側に青い輪を付ける(2026-12-09)
- 大きさ: マスの高さは 84pt、カードは 52×72pt(輪の分、上下に 4pt ずつ余裕を取る)
- カードの見た目: 細い枠線(黒 0.1、0.5pt)と、2枚重ねの影を `MiniCardView` に付けた。白い背景でも見えるようにするため(2026-12-08)

**カレンダーと記録の連携(検証済み。`verification.md` の6)**
- `@Query` で、記録を全件、日付順に取る
- `Dictionary(grouping:by:)` で、`startOfDay` を鍵にして、日ごとにまとめる(`[Date: [LunchBox]]`)
- `DayCellView` は、自分の日付で引いて、あれば先頭1件を出す
- 先頭1件は、タイトル順の先頭にする(仕様)。試作は `lunches.first`(日付順の先頭)のまま。`sorted` で直す予定

**日付を押したときの分岐**
- 件数が0: 何もしない
- 件数が1以上: 詳細シートを開く(複数件なら横にスワイプして切り替える)(実装済み)

## 5. 写真の保存

- 保存する写真は2種類。どちらも `Data` 型で持つ
  - メイン(拡大表示用): 画面の幅(pt)× 画面のスケールに収まる大きさ。`@Attribute(.externalStorage)` で外部ストレージに保存する
  - サムネイル(マスやリスト用): 200px に収まる大きさ
- どちらも JPEG 品質 0.5 で保存する
- 元画像は保存しない
- `Data` で持つ理由: SwiftData に保存できるのは `Data` で、`UIImage` はそのままでは保存できないため。表示するときに、`UIImage(data:)` で変換する

**保存の流れ**
1. `PhotosPicker` で選んだ写真を `Data` で読む
2. メイン用とサムネイル用の2つを、`shrinkAndComp` で作る(縮小 → JPEG 圧縮 → `Data`)。失敗したらアラートを出す(7章「画像のエラー処理」)
3. 2つを、記録に入れて保存する(元画像は捨てる)
- 記録を削除したときの写真ファイルの扱いは、SwiftData に任せる
- 容量の目安: 1日1件で、1年あたり約83.5MB(実測。`verification.md` の1-2)。元画像を残した場合は約1.2GB/年
- 縦向き写真の向きの確認は、まだ済んでいない

## 6. 検証の記録

試したこと、結果、そこから決めたことは `verification.md` に書く。この設計書には、決まった作り方だけを書く。

## 7. 主な関数

関数の中身(コード)は書かない。名前、受け取るもの、返すもの、役割、流れ、失敗したときの扱いを書く。コード側には、役割を `///` で1行書いておく。

**置き場所**
- `Logic/`: 画面に依存しない関数(例: `shrinkAndComp`)
- `Utils/`: 標準の型への拡張(例: `Calendar+App.swift`、`Date+App.swift`)
- 使い分けの目安(2026-11-15): 材料が `self` とアプリ共通の設定(`Calendar.app` など)だけで決まるものは、extension の計算プロパティにする。複数の型を組み立てるもの(`MonthGroup` を作る、など)や、ほかのデータが材料になるものは、`Logic/` の関数にする
- 変更(2026-12-08): 日付の計算は `Calendar` の extension に、`MonthGroup` を作る関数は `MonthGroup` の `static func` に移した。自由関数が複数のファイルに散らばっていたため。呼ぶ側は、`Calendar.app` を使う(`Calendar.current` だと端末のタイムゾーンになる)

**Date.startOfDay**

`extension Date { var startOfDay: Date }`

- 置き場所: `Utils/Date+App.swift`
- 役割: その日付を、日本時間の0時ちょうどにそろえて返す(`Calendar.app.startOfDay(for: self)`)
- 作った理由(2026-11-15): 保存するときと読むときの両方で使う。`Calendar.current`(端末のタイムゾーン)を、うっかり使うと、日付がずれるため、`Calendar.app` の指定を、1か所に閉じ込めた
- 使っている場所: `CreateView` の保存(`date.startOfDay` を `LunchBox` に渡す)。読む側(日ごとにまとめる処理)は、カレンダーを本体に入れるときに置き換える
- テスト: 書いていない。`Calendar.startOfDay(for:)` を包んだだけで、`Calendar.app` が日本時間であることは、`Calendar+AppTests` が確かめているため

**Calendar の拡張(`Utils/Calendar+App.swift`)**

以前の自由関数(`firstDate`、`getLastDate`、`getDestMonth`)を、`Calendar` の extension に移して、名前を変えた(2026-12-08)。

| 名前 | 受け取るもの | 返すもの | 役割 | 失敗したとき |
|---|---|---|---|---|
| `startOfMonth(for:)` | `Date` | `Date` | その月の月初の0時 | 受け取った日付を、そのまま返す |
| `endOfMonth(for:)` | `Date` | `Date` | 同じ月の最終日 | 受け取った日付を、そのまま返す |
| `monthByAdding(_:_:)` | `Date`、`Int`(月数) | `Date` | 月初に直したうえで、月数ずらした月初(矢印ボタンの移動先) | 月初を返す(動かない) |

- `endOfMonth` の流れ: 翌月を作り、その月の「0日」を作る(0日は、前の月の最終日になる)
- `monthByAdding` に、確認用の `print` が残っている(消す)
- 補足: 日付を `print` すると UTC で表示される。日にちは `calendar.component` で取り出す
- テスト: `Calendar+AppTests` は、`Calendar.app` が日本時間であることを確かめている。3つの拡張メソッドの個別のテストは、まだ書いていない

**MonthGroup / DayCell**(`Models/MonthGroup.swift`)

| 型 | 項目 | 内容 |
|---|---|---|
| MonthGroup | id: Date | 月初の0時 |
| MonthGroup | cells: [DayCell] | その月のマス。空きマスを含めて、必ず42個 |
| DayCell | id: UUID | 空きマスどうしで同じ `id` になる(`Array(repeating:)` で作るため。直す予定) |
| DayCell | date: Date? | 空きマスは `nil` |

**MonthGroup.make**

`static func make(_ date: Date) -> MonthGroup`

- 役割: その月の1日〜最終日と、前後の空きマス(`date` が `nil`)を入れた、42マスの `MonthGroup` を返す
- 流れ
  1. 月初と最終日を求める
  2. 1日〜最終日の日付を作る
  3. 月初の曜日を調べ、(曜日の番号 − 1)個の空きマスを、先頭に入れる(日曜始まり)
  4. 最終日の曜日から、(7 − 曜日の番号)個の空きマスを、後ろに入れる
  5. 42個に足りなければ、42個になるまで空きマスを足す(5行で終わる月の、6行目)
- 変更(2026-12-08): 以前は「35個以下なら7個足す」だった。28日の月が35個のままで、6行目が足りなかった。「42個になるまで足す」に直し、`MonthGroupTests` で確かめた
- 失敗したとき(仮。決め直す): 日付が作れない日は、`date` が `nil` になる

**MonthGroup.makeGroups**

`static func makeGroups(_ date: Date, _ currentGroups: [MonthGroup]?) -> [MonthGroup]`

- 役割: 前月・今月・来月の3つの `MonthGroup` を返す。今見ている月が、真ん中になる
- 流れ
  - `currentGroups` が `nil`(最初): `date` の前月・今月・来月を作って返す
  - `currentGroups` がある: `date` の月が、3つのうち何番目かを調べる
    - 先頭: 先頭に前月を足し、末尾を捨てる
    - 末尾: 末尾に来月を足し、先頭を捨てる
    - 真ん中: 何もしない
    - 見つからない: `firstIndex` が 0 になり、先月に移動した扱いになる(このままでよいか。`open-issues.md`)
- 失敗したとき(仮。決め直す): 月が作れなければ、そのまま返す
- `static` にした理由: `MonthGroup` を1つ作るために、先に `MonthGroup` を持っている必要がないため。`MonthGroup.makeGroups(...)` と呼ぶ

**shrinkAndComp**

`shrinkAndComp(_ data: Data, px: CGFloat = 200) throws -> Data`

- 置き場所: `Logic/ImageResize.swift`

- 役割: 写真を縮小し、JPEG(品質 0.5)に圧縮して、`Data` で返す
- 流れ(どの段階でも、失敗したらそこで `ImageResizeError` を投げて終わる)
  1. `px` が 0 より大きいか確かめる(0 以下なら `shrinkSize`)
  2. `Data` から `UIImage` を作る(作れなければ `notImage`)
  3. 画像の長い辺(幅と高さの大きい方)が `px` より大きければ、`preparingThumbnail(of:)` で、`px` 四方に収まる大きさに縮小する(できなければ `cantShrink`)。`px` 以下なら、縮小せず、元の画像のまま次へ進む
  4. `jpegData(compressionQuality: 0.5)` で `Data` にして返す(できなければ `cantCompre`)。圧縮は、縮小したかどうかにかかわらず、必ずかける
- 小さい画像は拡大しない(2026-11-14 に決定): `preparingThumbnail(of:)` は、小さい画像も `px` まで拡大するため、手順3で縮小自体を飛ばす。理由は、拡大しても画質は良くならず、データが増えるだけだから。実際に起きる場面: メインの `px` は画面の幅 × 倍率(約 1179)なので、それより小さい古い写真が入ることがある
- 縦横比は、縮小しても保たれる。短い辺は、整数に丸められる(実測: 1600×900 を `px: 100` にすると 100×56。56.25 が 56 になった)。丸め方は `preparingThumbnail(of:)` に任せていて、公式には決まっていない。テストは、縦横比の差が 0.05 未満であることで確かめる。丸めで 1px ずれても、差は約 0.008(1600×900 の場合)なので、この範囲に収まる
- 返す型を `Data` にした理由: 保存できるのが `Data` だけだから。表示のときに `UIImage` に直す
- 失敗したとき(2026-11-13 に決定): 値を返さず、`ImageResizeError` を投げる。以前の「縮小に失敗すると、元の大きさの画像を圧縮して返す」は、やめた(「元画像は保存しない」と食い違うため)。失敗した写真は、保存の対象にしない

**screenWidthPx**

`screenWidthPx(scale: CGFloat, pt: CGFloat) -> CGFloat`

- 置き場所: `Logic/ImageResize.swift`
- 名前の変更(2026-11-13): `detailPx` から変更。詳細画面専用に読めて、役割(画面の幅をpxにする)とずれていたため。画面の倍率と幅は、View から引数で渡す(`scale`、`pt`)
- 役割: メイン画像の大きさ(px)を返す。画面の幅(pt)× 画面の倍率
- 設計の変更(2026-11-10): `UIScreen.main` をやめた(非推奨のため)。画面の幅は、`.onGeometryChange` で取り、`@State var screenWidthPt` に入れる
- 設計の再変更(2026-11-15): 最初は、一番上の親の View(`ContentView`)で幅を取り、`CreateView` へ引数で渡していた。実機で、`CreateView` が受け取る幅が 0 になり、`shrinkSize` のアラートが出た(親は、ボタンを押す直前に、正しい値を持っていた)。そのため、`CreateView` が、自分で `.onGeometryChange` を使って測る形に変えた。使う場所が `CreateView` だけなので、この形で十分。原因は特定できていない(`open-issues.md`)
- 写真の部品を分けた後(2026-11-16): 幅は `CreateView` が測り、`PhotosPickerSection` へ引数(`screenWidthPt`)で渡す。子の中で測らないのは、`Form` の行の中は画面より狭く、値が小さくなるため。`CreateView` の中の `@State` を子へ渡すだけなので、`ContentView` から渡したときの 0 の問題とは別
- 倍率は、`@Environment(\.displayScale)` から取る(2026-11-11 に置き換え済み)
- 流れ: `displayScale × screenWidthPt`(たとえば 3 × 393 = 1179)
- global な変数には持たない(どこからでも書き換えられる。複数のウィンドウがあると、値が1つに決まらない)
- 動作確認: iOS 17 を対象にして、エラーなしで動いた(確認)
- 幅が 0 のとき(最初のレイアウトの前など): `px` が 0 になるので、`shrinkAndComp` が `shrinkSize` を投げる。`PhotosPickerSection` がアラートを出す(下の「画像のエラー処理」)。写真を選ぶのは、画面が出てからなので、通常は、幅が入っている

**画像のエラー処理**

エラーの型を2つに分ける。

| 型 | 置き場所 | 役割 |
|---|---|---|
| `ImageResizeError` | `Logic/ImageResize.swift` | `shrinkAndComp` が投げる失敗の種類。4ケース: `shrinkSize`(`px` が 0 以下)、`notImage`(画像として読めない)、`cantShrink`(縮小できない)、`cantCompre`(圧縮できない) |
| `ImageError` | `Views/Create/PhotosPickerSection.swift` | アラートに出す失敗の種類。`resize(ImageResizeError)`(変換の失敗)と `loadFailed`(写真の読み込みの失敗)の2つ |

- 分ける理由: `Logic/` は画面に依存しない。利用者向けの文言や、写真の読み込み(`loadTransferable`)の失敗は、画面側の事情なので、`ImageError` に持たせる
- 利用者向けの文言は、`ImageError.message` に持たせる(`switch` で全ケースを書くので、ケースを足し忘れるとビルドで気づける)
  - `notImage`、`loadFailed` → 「写真を読み込めませんでした」
  - `shrinkSize`、`cantShrink`、`cantCompre` → 「うまく処理できませんでした」
- 呼ぶ側の流れ(2026-11-23 に変更。以前は `PhotosPickerSection` の `.task(id: selectedImage)` で、メイン・サムネの `Data` まで作っていた)
  - `PhotosPickerSection`(`.onChange(of: selectedImage)` の中の `Task { }`)
    1. 先に、`uiImage` を `nil` に戻す(失敗したとき、前の写真を残さない)
    2. 写真を `Data` で読む
    3. 画面の幅に合わせて `shrinkAndComp` し、`UIImage` にして `uiImage` に入れる
    4. `ImageResizeError` は `.resize(error)` に包み、それ以外は `.loadFailed` にして、`imageAlert` に入れる(`Task` の中は投げられないので、最後は何でも受ける `catch` で終える)
  - `CreateView`(`.onChange(of: uiImage)`): `uiImage` から `Data`(圧縮率 1、途中用)を作り、`mainImage`(画面の幅)と `thumbImage`(200px)を `shrinkAndComp` で作る。失敗は `try?` で `nil` にする(保存のときの検査が、「写真を選択してください」を出す)。`uiImage` が、元の1つになった。写真の回転も、`uiImage` を書き換えるだけで、`Data` に反映される
  - `.task(id:)` をやめた理由: 画面に戻るたびに再実行され、回転が、元の写真に上書きされたため
- アラートは `imageAlert: ImageError?` の1つで管理する。`PhotosPickerSection` が持ち、`nil` でなければ表示し、閉じたら `nil` に戻す(`Binding(get:set:)` で `Bool` に変換)。親の `CreateView` は、写真のエラーを知らない
- 保存は、保存ボタンを押したときだけ行う。変換に失敗しても、保存データには影響しない
- 失敗後に、写真がない状態で保存ボタンを押したときは、入力の検証(下の「入力の検証」)が「写真を選択してください」を出す
- 未決
  - 写真をすばやく選び直したとき、前の処理の中断(`CancellationError`)が、`loadFailed` のアラートになるか(未確認)

**入力の検証(ValidationIssue)**

`ValidationIssue.validate(title: String, mainImage: Data?, thumbImage: Data?) -> [ValidationIssue]`(`static`)

- 置き場所: `Logic/Validation.swift`(型、検証、文言を1ファイルにまとめた。2026-11-17)
- 型: `enum ValidationIssue`。ケースは `charLimit`、`noImage` の2つ(`titleEmpty` は、決定19で消した)。値は持たない(「何が足りないか」だけを表す。問題がないときには、値が作られない)
- 役割: 必須の入力に、足りないものがないか調べ、**問題があるものだけを、配列に入れて返す**。問題がなければ空の配列
- 流れ: 1. 空の配列を用意 2. タイトルの重み付きの文字数(`validChar`)が `titleMaxLength`(48)を超えたら `charLimit` を足す 3. メイン画像かサムネイルのどちらかが `nil` なら `noImage` を足す 4. 返す
  - `throws` にしない。最初の1つで止めず、全部調べて、まとめて伝えるため
- 引数の `mainImage`、`thumbImage` は `Data?` のまま受ける(「ない」は `nil` で表され、そのまま渡せる)。2つ見るのは、1枚の写真から2つ作るため(どちらかが欠けたら、保存できない)
- タイトルのトリムは、呼ぶ側の仕事。`CreateView` の保存ボタンで、`normalizedString` を通し(前後の空白と改行を取り、空なら `nil`)、**その結果を、検証と保存の両方に使う**(検証には、`nil` を空文字にして渡す)。`validate` は、タイトルの長さだけを見る(タイトルは任意。決定19)
- 文言: `ValidationIssue.message`(`String`)。`switch` に `default:` は付けない。`ImageError` の文言を画面側に置いたのとは違い、検証は、すべて `Logic/` の中で完結するので、同じファイルに置いた(多言語にするときは、分ける)
- 呼ぶ側(`CreateView`)
  - `@State issues: [ValidationIssue]` に、保存ボタンを押したときの結果を入れる
  - `issues.isEmpty` なら保存して閉じる。空でなければ、保存しない
  - 保存ボタンは、押せないようにしない(押したあとに、足りない項目の下に、赤い文字で出す)
  - メッセージは、`@ViewBuilder` の関数で、タイトルと写真の下に出す(`issues` に含まれるときだけ)
- 検証しない項目: 日付(`DatePicker` は、必ず日付が入る)、フレーム(初期値があり、`Optional` ではない)。タイトル(長さのみ検査)、メモ、誰に、イベントは任意
- 任意の入力は、検証ではなく、保存の直前に形をそろえる: タイトルとメモは、`normalizedString` で、トリムして、空なら `nil`
  - `func normalizedString(_ str: String) -> String?`(`Logic/NormalizedString.swift`)。前後の空白と改行を取り、空なら `nil`。タイトルは、保存とプレビューの2か所で同じ変換が要るので、関数にした
- 最初の案(2026-11-17): `enum` の各ケースが値を持つ形(`case text(String)`、`case mainImg(Data)`)で、`message` が `String?` を返し、`nil` で「問題なし」を表した。やめた理由: 「写真がない」は `Data?` の `nil` で、`Data` を受けるケースに渡せない。問題がなくても、値が作れてしまう。写真が2つのケースで、同じ文言が2回並ぶ
- テスト: 書いた(`ValidationTests.swift`)。最初は、条件が2つだけで書かなかったが、タイトルの長さの判定で、不等号の向きと境界の間違いが2回あり、ビルドも `validChar` のテストも通ったので、`validate` の境界のテストを足した(重み48は `charLimit` を含まない、49は含む)
- タイトルの長さ(決定15)
  - `func validChar(_ title: String) -> Int`(`Logic/Validation.swift`)。全角・ASCII 以外を2、ASCII を1として、合計を返す(`Character.isASCII`)。半角カタカナは2として数える(安全側)。絵文字は2
  - 上限は、定数 `titleMaxLength`(48)。メッセージは「タイトルが長すぎます」だけ。件数は、`CreateView` が入力欄の右下に、`validChar(title) / titleMaxLength` で出す(グレー、超えたら赤)
- 動作の確認(2026-11-17): 入力を直しても、次に保存ボタンを押すまで、メッセージは残る。保存ボタンを押すと消える。この動きで、今は、困っていない

**Color(hex:)**

`Color` の拡張(`Utils/Color+App.swift`)。`init?(hex: String)`

- 役割: `#RRGGBB` の文字列から、`Color` を作る
- 流れ: 1. `#` を取り除く 2. 6桁で、全部が16進数の文字か確かめる 3. 16進数として `Int` にする 4. 赤・緑・青を、ビット演算で取り出し、255 で割る 5. `Color(red:green:blue:)` を作る
- 失敗したとき: `nil`。6桁以外(`#fff` も)と、16進数でない文字(全角を含む)は `nil`。呼ぶ側で、`?? .gray` などの代わりの色にする(`FrameView` は `.gray`)
- 大文字と小文字は、区別しない(`#f2a7b9` も読める)。`hexString` は、常に大文字で返す
- 決定(2026-11-20): 6桁以外は `nil`(`#fff` を6桁に広げる案は、採らなかった)。入力が外から来る関数なので、桁数と文字の種類を先に確かめる

**Color.hexString**

`Color` の拡張(`Utils/Color+App.swift`)。`var hexString: String`

- 役割: `Color` を `#RRGGBB` の文字列にする(`ColorPicker` の結果を、保存できる形にする)
- 流れ
  1. `resolve(in: EnvironmentValues())` で、赤・緑・青の値を取り出す(iOS 17 以上の API)
  2. `map` の中で、0〜1 に収め、255 を掛けて、四捨五入で整数に直し、`String(format: "%02X", ...)` で2桁の16進数にする(桁そろえ)
  3. `#` に、3つをつなげる
- 収める理由: 広い色域の色は、値が範囲を出ることがあり、`%02X` が3桁になって、文字列が壊れる
- 透明度は、使わない(`supportsOpacity: false`、6桁)。あとから8桁に増やせる(決定12)
- 保存の流れ: `ColorPicker` → `Color` → `hexString` → `String` で保存。表示は、`Color(hex:)` で戻す。呼ぶ側で、`Color(hex: frame.color) ?? .gray` と書く(`Frame` に変換用の拡張は作らない。呼ぶ場所が3か所以上に増えたら、まとめる)
- 変更の経緯(2026-11-19): 最初は、単独の関数 `colorToStr` の設計だった。`Color(hex:)` と対になるものを、同じ拡張に置くため、拡張に変えた(決定12)

**textColor**

`Color` の拡張(`Utils/Color+App.swift`)。`var textColor: Color`

- 役割: その色を背景にしたとき、上に置く、文字の色を返す(`frameColor.textColor`)
- 流れ: 1. `resolve(in:)` で、赤・緑・青を取り出す 2. 相対輝度を計算する(ガンマ補正し、0.2126・0.7152・0.0722 の重みで足す) 3. 0.35 より大きければ `#3A2E2E`(暗い色)、以下なら `#FFFFFF`
- 失敗: ない(入力が `Color` で、必ず色があるため。試作は、文字列を受け取っていたので、読めなければ黒を返していた)
- 変更の経緯(2026-11-20): 試作は、`textColor(_ bg: String)` の関数だった。`FrameView` が `Color` を受け取るので、`Color` の拡張のプロパティにした
- 補足: 0.35 は、モックを見て決めた値。実機で見て、調整してよい
- 未確認: `resolve` の `linearRed` などで、ガンマ補正の式を省けるか(今は、式を自分で書いている)

**mix(with:by:)**

`Color` の拡張(`Utils/Color+App.swift`)。`func mix(with other: Color, by ratio: Double) -> Color`

- 役割: その色を、別の色に近づけた色を返す(`frameColor.mix(with: .white, by: 0.78)`)。`static` は付けない(基準の色 `self` があるため。決定13)
- 式: 赤・緑・青のそれぞれに、`元 × (1 − 割合) + 相手 × 割合`。割合 0 は元の色のまま、1 は相手の色そのもの
- モックで使う3つ: 白と 0.78(薄い色A)、白と 0.5(薄い色B)、黒と 0.45(濃い色。各成分 ×0.55 と同じ)
- 流れ: 1. 両方の色を `resolve(in:)` で成分に分ける 2. 成分ごとに式を当てる 3. `Color(red:green:blue:)` で作り直す
- 比べ方: 計算で作った色は、`Color` 同士を `==` で比べず、`hexString` の文字列で比べる(決定13)

## 8. フレーム(`def` と `garland` を実装。デザインは決定16〜18、21)

- テーマごとに、別の View として作る(決定14)。ユーザーが選べるのは、テーマと色だけ
- 大きさは、全テーマで同じ(大: 326×256、小: 52×68)。高さは 244 から 256 に変えた(下の紙の帯が狭く、2行のタイトルが窮屈だったため。2026-11-24、決定21)
- デザインの方針(2026-11-22。決定16〜18)
  - 写真は、カード上部の全面(上・左・右は端まで、下は直線。上から176)。下の約80の帯に、文字を置く
  - 飾りは、写真の上に重ねる。飾り全体に、同じ濃さをかける(アプリ全体の設定。0〜1、ステップ 0.1)
  - 採用: 10案+候補2案(決定17)。色は、基本色1つから計算する(決定13)
- 実装の状況(2026-11-24): `def`(飾りなしの単色)と `garland`(19)。`garland` は、`FrameTheme` にケースを足して、`FrameView` の `switch` につなぐ作業が、まだ。ほかは未実装。キャンバスの数値は、高さ 244 のまま(実装するとき、256 に直して読む)

**`FrameView`**

- 入力: `theme`(`FrameTheme`)、`color`(`Color`)、`image`(`@Binding var image: UIImage?`。写真の回転を、作成画面の `uiImage` に書き戻すため)、`title`(`String?`。`nil` のときは `defaultTitle`)、`date`(`Date`)
- 役割: 背景の角丸(24)を色で塗り、`theme` で `switch` して、テーマの View を呼ぶ。大きさは 326×256 に固定
- `switch`: `default` は付けず、未実装のテーマは、並べて書き、仮に `DefFrameView` を出す(ケースを足すと、ビルドエラーで気づく)
- 色: 呼ぶ側が `Color` に直して渡す(保存済みの記録なら `Color(hex: frame.color) ?? .gray`)。`colorA`(白と 0.78)、`colorB`(白と 0.5)、`colorC`(黒と 0.45)は、置いてあるが、今は使っていない(`garland` は、自分の View の中で、必要な割合を `mix(with:by:)` で作っている)
- 拡縮は、別(`open-issues.md`)

**`DefFrameView`(def。飾りなし。背景はゆるいグラデーション)**

- 2026-11-24 に、星をすべて外した。`StarFrameView` から名前を変えた。星の版は、コミット 25bc61b までの履歴に残る
- 入力: `color`、`image`(`@Binding`)、`title`(`String?`)、`date`。326×256 に固定した `ZStack(alignment: .topLeading)`
- 写真: 326×176。上の角だけ丸み 24(`.clipShape(.rect(topLeadingRadius: 24, topTrailingRadius: 24))`)。`scaledToFill`、切り取りは中央(`alignment: .center`。`.topLeading` だと、縦長の写真の上だけが残った)。`image` が `nil` のときは、固定の淡い色(`#E3DBD3`)の四角
- 文字: 左から 43、上から 186。日付(12pt、不透明度 0.9)の下に、タイトル(19pt)。色は `textColor`。フォントは「ヒラギノ丸ゴ ProN W4」(iOS での名前の確認は、未)
- 日付: `date.displayDate(.dot)`
- タイトルの箱: 幅 240、`lineLimit(2)`、`minimumScaleFactor(0.8)`。重み付きの文字数の上限は、決定15

**`GarlandFrameView`(garland。キャンバス19。2026-11-23 に、Claude が下書きを作った)**

- 入力は `DefFrameView` と同じ。背景は、斜めのグラデーション(薄い色 `mix(白, 0.35)` → 基本色(55%)→ 濃い色 `mix(黒, 0.12)`)
- 写真は、`def` と同じ作り。写真と帯の境目に、白い線(幅3、y=174.5、薄い影)
- 飾り(紐と旗7枚): 1つの層にして、`.opacity(decorationOpacity)`(`@AppStorage`、初期値 0.7)と影をかける。`allowsHitTesting(false)`(写真のタップを邪魔しない)。旗の色は、基本色から `mix` で作る。座標は、キャンバスの値(カードの左上が原点)
- 文字: 帯の1行に、左にタイトル、右に日付(`displayDate`)。今は `.dot`(キャンバスの案は `.slash`。直す予定)

**`PhotoLink`、`ImagePreviewView`(写真のタップで全体表示。決定20)**

- `PhotoLink`: 写真の見た目(`@ViewBuilder` で受け取る)を `NavigationLink` で包み、ズーム遷移の出発点(`.matchedTransitionSource`)にする。`@Namespace` は、`PhotoLink` の中に持つ。`buttonStyle(.plain)`(青みがかるのを避ける)。別フォルダに置く予定(ほかの画面でも使うため)
- `ImagePreviewView`: 行き先。全体表示(`scaledToFit`)と、ツールバーの回転ボタン(`rotate90()`)。`.navigationTransition(.zoom)` は、`PhotoLink` の中で付ける
- 回転した画像は、`CreateView` の `uiImage` に書き戻され、`.onChange(of: uiImage)` で `mainImage`(画面の幅に縮小)と `thumbImage` の `Data` を作り直す。保存ボタンは、`Data` を見る
- `@Binding var image: UIImage?` にした理由: `Binding($image)` で外した `Binding<UIImage>` は、写真を選び直して `nil` になった瞬間に、読んでクラッシュした(`ForceUnwrapping`)
- 写真の読み込みは、`.task(id:)` ではなく `.onChange(of: selectedImage)` の中の `Task { }`。`.task` は、画面に戻るたびに再実行され、回転が元に戻ったため

**回転(`UIImage+App.swift`)**

- `UIImage.rotate90() -> UIImage`: `UIGraphicsImageRenderer`(`scale` は 1)で、縦横を入れ替えたキャンバスに描き直す。`translateBy`(キャンバスの中心へ)→ `rotate(by: .pi / 2)` → 元の大きさの半分を引いた位置に `draw`。時計回り
- テスト(`UIImage+AppTests.swift`): 900×1200 を、1回 → 1200×900、2回 → 900×1200、4回 → 900×1200。向きは、テストしていない(シミュレーターで目で確認)

**日付の表示(`Date+App.swift`)**

- `enum DateStyle { dot, slash, kanji }`、`Date.displayDate(_ style:) -> String`。年月日は `Calendar.app` で分ける
- 形式: dot `2026.11.05`、slash `2026/11/05`、kanji `2026年11月5日`(漢字は 0 埋めしない)
- テーマへの割り当て(決定21): 01・17・20・24・25 は dot、15・19・27 は slash、16・23・29・30 は kanji。筆記体のフォント(20・24・25)には、「年月日」の漢字がなく、英語の月は、お母さんが読めないため、数字にした
- テスト(`Date+AppTests.swift`): 2026年1月1日で、3形式(ゼロ埋めと、漢字のゼロなしを、同時に確かめる)

- 未決・直す予定
  - フォントを `fixedSize` にする(端末の文字サイズ設定の影響を受けないように)
  - 小さいカードの作り(別の View)
  - 写真の表示範囲(中央切り)の調整。縦長の写真は、約6割が切れる(`open-issues.md`)

## 9. テスト

- 方針: 関数を作るたびに、「どんな入力に、何が返るべきか」を考える
- 対象にしやすいのは、入力と出力が決まる関数(`Color(hex:)`、`Color.hexString`、`textColor`、`endOfMonth`、`MonthGroup.make` など)
- 考えておく入力の例
  - `Color(hex:)`: `#FFFFFF`、`FFFFFF`(`#` なし)、`#fff`(桁が足りない)、文字が混ざった文字列
  - `Color.hexString`: 黒、白、桁が1つ足りない色(赤 10、緑 161、青 15 → `#0AA10F`)。テストは書いた(`Color+AppTests.swift`)。往復(`hexString` → `Color(hex:)` → `hexString`)も、テストした
  - `textColor`: 黒 → `#FFFFFF`、白 → `#3A2E2E`、明るいピンク(`#F2A7B9`)→ `#3A2E2E`。比べ方は、`hexString` の文字列と、`Color` の両方で確かめ、どちらも通った(2026-11-20)
  - `mix(with:by:)`: モックの数値(`#F6C177` + 白 0.78 → `#FDF1E1`、`#4A6FA5` + 白 0.78 → `#D7DFEB`、`#F6C177` + 黒 0.45 → `#876A41`)と、割合 0・1。計算で作った色は、`Color` 同士の `==` が内部の小数の差で失敗したので、`hexString` の文字列で比べる(2026-11-21)
  - `endOfMonth`(まだ書いていない): 2026年2月(28日)、うるう年の2月、31日の月
  - `MonthGroup.make`(`MonthGroupTests`): どの月でも `cells` が42個になること、日付のあるマスの数が、その月の日数と同じこと(2月28日、5月31日、8月31日、12月31日。2026-12-08)
- `shrinkAndComp`(`ImageResizeTests.swift`): テスト用の画像は、ファイルを用意せず、`UIGraphicsImageRenderer` で作る(`scale` は 1。大きさが、そのままピクセル数になる)
  - `px` が 0、-1 → `shrinkSize`
  - 画像ではない `Data` → `notImage`
  - 1200×1200 を `px: 100` → 100×100
  - 1200×900、1600×900、600×900 を `px: 100` → 長い辺が 100、縦横比が元と 0.05 未満の差
  - 50×50 を `px: 100` → 50×50 のまま(拡大しない)
  - `cantShrink`、`cantCompre` は、普通の入力では起きないので、テストしない
- `validChar`(`ValidationTests.swift`): 空 → 0、`abc` → 3、`あいう` → 6、`aあ` → 3、絵文字 → 2、重み48と49の文字列(実測で、収まることを確かめた長さ)
- `ValidationIssue.validate`: タイトルの長さの境界だけ書いた(重み48は `charLimit` を含まない、49は含む。期待値は `Bool` にした。`nil` と `.charLimit` の配列は、型が決まらないため)。ほかの条件(画像なし)は、書いていない。「書く・書かない」は、条件の組み合わせの多さ、今後の変更の多さ、間違えた実績、書くコストで、関数ごとに決める
- `normalizedString`(`NormalizedStringTests.swift`): 空 → `nil`、空白だけ → `nil`、`お弁当` → `お弁当`、前後に空白つき → 空白が取れる(2026-11-22)
- まだ、テストコードを書いていない関数もある

## 10. 機能ごとの状態

この設計書は、試作で確かめた部分から書いている。まだ設計していない機能は、事実のとおり「未着手」と書く。

見た目(レイアウト、余白、色、アニメーション)は、機能がそろってから、全画面をまとめて決める。機能ごとには書かない。

| 機能 | 状態 | 設計書の場所 |
|---|---|---|
| 月のカレンダー(月の切り替え、マスの表示) | 実装済み。`LazyVGrid`、42マス固定、件数のラベル、今日の印、カードの枠線と影。先頭1件のタイトル順は未。年月ピッカー、上のバー(設定・切り替え・絞り込み)は未 | 4章 |
| 写真の縮小・圧縮・保存 | 検証済み。縦向きの写真の確認は未 | 5章 |
| フレーム | `def`(飾りなしの単色)と `garland`(19)を実装(`DefFrameView`、`GarlandFrameView`)。`garland` は、`FrameTheme` と `FrameView` への接続が未。デザインは、10案+候補2案が決まり(決定16〜18、21)、ほかは未実装。小さいカード、拡縮、飾りの濃さの設定画面は未 | 8章 |
| 作成画面 | タイトル(任意)、写真、日付、メモ、イベント、誰に、フレームの色の入力と、必須項目(写真)と、タイトルの長さの検証まで実装。タイトルの長さの検証(重み付き)と、入力欄の文字数カウンターも実装。作成画面の上のプレビュー(`FrameView`、def 固定)も実装。フレームのテーマの選択(`TabView(.page)`)は未 | 3章、7章、8章 |
| 詳細シート | 実装済み(`DetailView`)。日ごとの帯(`DayStripView`)から、ページを切り替えられる。右上の「編集」から作成・編集画面を開く。削除、イベント名の表示など、細かい範囲は未確認 | 3章 |
| 写真の全体表示 | 作成画面で実装(写真をタップ → ズーム遷移 → 回転ボタン。`PhotoLink`、`ImagePreviewView`。決定20)。詳細・編集画面での使用、回転ボタンの出し分け(詳細では隠す)は未 | 8章 |
| リスト表示 | 未着手。並び順(古い順)・月の見出しは決定済み。表示する範囲は未決 | 11章、`open-issues.md` |
| 検索・フィルター | 未着手。イベント名と「誰に」で絞ることは決定済み。絞り込み中の印の形などは未決 | 11章、`open-issues.md` |
| 「誰に」「イベント」の登録・編集 | 登録・削除・検索・選択・編集は実装(`EventManageView`、`WhoManageView`、`EditNameSheet`、`NameCheckResult`。決定8〜11、23)。設定画面から開く入口も実装 | `decisions.md`、`open-issues.md` |
| 削除 | 未着手。確認のアラートを出す方針 | `spec.md` 2章 |
| 設定画面 | 着手済み(2026-12-27)。骨組みは、管理(「誰に」・イベント)、フレーム(デフォルトのフレームの行)、サポート(使い方、お問い合わせ、レビュー、プライバシーポリシー、サポートページ)、このアプリについて(バージョン)の行まで。使い方、バージョンの行き先は、まだ空(デフォルトのフレームは、できた。次の行)。ページの URL は、公開してから、`SupportInfo` に入れる。方針は決定(2026-12-09)。ホームの左上の歯車から、全画面で開く(2026-12-27、シートから変更)。管理(「誰に」・イベント名。管理画面は実装済み)、フレーム(飾りの濃さ、標準の色)、サポート(使い方、お問い合わせ、レビュー、プライバシーポリシー、サポートページ)、このアプリについて。先に骨組みを作り、フレームの画面の中身は、別のブランチで作る。キーの文字列は、`Logic/StorageKey.swift` に、まとめた | `spec.md` 2章 |
| デフォルトのフレーム画面 | 実装(2026-12-31、決定24)。設定の「デフォルトのフレーム」から開く `DefaultFrameView`。中身は、`FrameCarousel`(横スワイプ、純正のページコントロール `PageControl`、最初の位置合わせ。作成画面と共通)と、テーマ名と説明文(`FrameTheme.summary`)。選んだテーマは、`@AppStorage(StorageKey.defaultFrameTheme)` に保存され、作成画面が最初に出すフレームになる。初期値(テーマ、色、飾りの濃さ)は、`Logic/FrameDefaults.swift` に集めた。見本の写真は `Assets` に入れた(`00_original`)。写真は押して開けるが、回転はできない(`canRotatePhoto`)。標準の色は、16進数の文字列を `@AppStorage(StorageKey.defaultFrameColor)` に保存し、作成画面が新しい記録の最初の色として読む。飾りの濃さは、スライダー(0〜100%の10%刻み。保存先は `StorageKey.decorationOpacity`)。「初期設定に戻す」は、テーマ・色・濃さの3つを `FrameDefaults` の値に戻す(確認のアラート付き)。作成画面の高さ、文字サイズは、`open-issues.md` | 決定24、`open-issues.md` |
| レビューのお願い | 実装(2027-01-01、決定25)。新規に保存した回数を `@AppStorage(StorageKey.savedCount)` に持ち(`CreateView.save()` の新規の枝で +1。編集と削除では変わらない)、`ContentView` が変化を見て、節目(3、10、以降30回ごと)なら `requestReview()` を呼ぶ。判定は `Logic/ReviewPrompt.swift` | 決定25 |

## 11. 未着手の機能の方針(仮)

試作はまだない。方針は、これから確かめるもの。決定した部分と、未決の部分を、分けて書く。

**リスト表示**
- 決定: ホームの中で、カレンダーと切り替える。1日に複数件ある日も、全件を表示する(`spec.md` 2章)
- 方針(仮): `@Query` で、記録を全件取り、並べる。1件ずつ、フレーム付きのカード(大または小)で表示する
- 決定(2026-11-11): 並び順は、初めは古い順(上が古い)。切り替えられる。リストを開いたとき、いま見ていた月の月初の位置まで移動する
- 決定(2026-11-11): 月ごとに見出し(区切り)を付ける
- 方針(仮): 移動先は、月の見出しの `id`(月初の日付)にする。`scrollTo` は、渡した `id` と一致する要素がないと動かないため、記録の有無に左右されない見出しを使う
- 未決: 表示する範囲(`open-issues.md`)

**検索・フィルター**
- 決定: 検索の機能を付ける(家族の要望。イベント名でも絞り込む)
- 方針(仮): 絞り込みの状態(選んだイベント、選んだ「誰に」)を、ホームの `@State` に持つ。`@Query` で取った記録を、先に絞り込んでから、カレンダー(`LunchesByDay`)とリストの両方に渡す。絞り込みのボタンは1つで、押すと選ぶシートが開く。絞り込み中は、画面に分かる印を出す
- 決定(2026-11-11): イベント名と「誰に」で絞り込む。カレンダーでも、リストでも使う(家族の要望)。メモは、対象にしない
- 未決: タイトルでの検索を付けるか(時間があれば)
- 方針(仮): 絞り込みの条件は、イベント名はどれか1つが一致すれば見つかる(複数選んだときも、どれか1つ)、「誰に」と組み合わせたときは、両方に合うものだけを出す
- 決定(2026-11-11): 日付では探さない(月の見出しへの移動で代わりにする)
- 未決: 絞り込み中の印の形。`@Query` の `Predicate` で絞るか、取得後に Swift で絞るか(複数の関連を使う条件が、`Predicate` で書けるかは、未確認)

**詳細シート**
- 決定: シートで表示する。上にフレーム付きのカード、下にイベント名・メモ・操作ボタン。その日に複数件あるときは、横にスワイプして切り替える(`spec.md` 2章)。カードの写真は、押すと全画面(`fullScreenCover`)で全体を見られる
- 方針(仮): その日の記録の配列(`LunchesByDay[日付]`)を、横にスワイプして切り替える部品に渡す(例: `TabView(.page)`)
- 未決: シートの中で、横スワイプが動くか(試作で確認)。「全部で何件か」の伝え方(ページの点、「1 / 3」など)
