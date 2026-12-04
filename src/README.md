# Mã nguồn Teach Pendant MotoMINI (`src/`)

Chạy chương trình bằng file khởi động ở thư mục gốc `btl/`:

```matlab
motomini_teach_pendant          % mo giao dien
api = motomini_teach_pendant;   % mo giao dien + tra ve API dieu khien bang code
```

`motomini_teach_pendant.m` tự `addpath` toàn bộ thư mục `src/`, tạo đối tượng `app`, dựng giao diện, dựng cảnh 3D rồi khởi động timer mô phỏng.

## Quy ước chung

- **Mỗi hàm một file**, đặt trong thư mục module tương ứng. Hàm phụ chỉ dùng nội bộ (vd: `numericJacobianMotoMINI`) được để làm local function ngay trong file của hàm gọi nó.
- **Trạng thái dùng chung nằm trong `app`** (lớp handle `PendantApp`, xem `app/PendantApp.m`). Mọi hàm cần trạng thái đều nhận `app` làm tham số đầu tiên:

  | Thuộc tính | Nội dung |
  |---|---|
  | `app.S` | Trạng thái hệ thống: robot, job, I/O, biến, alarm… (các trường được khai báo trong `app/createInitialState.m`) |
  | `app.UI` | Handle các điều khiển giao diện (tạo trong `ui/build*.m`) |
  | `app.G` | Handle đồ họa 3D: robot, phôi, đường dạy điểm… (tạo trong `scene/build3DLabScene.m`) |
  | `app.fig`, `app.ax` | Figure chính và trục 3D |
  | `app.worldTimer` | Timer chạy băng tải khi robot đứng yên |

  `PendantApp` là lớp handle, nên khi ghi `app.S.x = ...` ở bất kỳ hàm nào, mọi hàm khác đều thấy ngay giá trị mới. Không cần trả `app` về.
- **Callback giao diện** có dạng `function onXxx(app, src, evt)` và được gắn như sau:

  ```matlab
  mkBtn(t, 'HOLD', pos, color, @(src, evt) onHold(app, src, evt), 8.5);
  ```
- Các hàm thuần (toán học, phân tích cú pháp INFORM, tiện ích) **không** nhận `app`.

## Các module

| Thư mục | Nội dung |
|---|---|
| `app/` | `PendantApp` (trạng thái dùng chung), `createInitialState` (trạng thái ban đầu), `buildTestApi` (API kiểm thử), `onCloseFigure` |
| `ui/` | `buildUI` và các tab (`buildJogPanel`, `buildJobTab`, `buildIOTab`, `buildVarTab`, `buildSetupTab`, `buildDataTab`, `buildLabTab`, `buildLogTab`, `buildHelpTab`), `updateAll` (vẽ lại toàn bộ cảnh 3D và giao diện), widget `mkBtn/mkTxt/mkEdit/mkChk` |
| `status/` | Thanh trạng thái (`showStatus`), ALARM, LOG, kiểm tra điều kiện (`checkReady`, `isBusy`, `canJog`, `canEdit`) |
| `controls/` | E-STOP, SERVO, TEACH/PLAY, chọn pendant TỦ 1 / TỦ 2 (`onChangeRobot` → `cab/switchPendant`), hệ tọa độ, tốc độ tay, override, chế độ chu kỳ |
| `view3d/` | Xoay/zoom camera bằng chuột, tùy chọn hiển thị, xóa vết TCP |

| `jog/` | Jog khớp / Đề-các / bàn phím |
| `kinematics/` | Động học thuận / nghịch MotoMINI (`fkR`, `ikR` theo TOOL hiện tại) |
| `io/` | Đầu ra OT#, đầu vào IN# (cảm biến mô phỏng + FORCE), cửa an toàn, máy phân tích |
| `world/` | Một băng tải chung (`stepWorld`: chạy băng, chặn trạm 1 khi OT#4 ON, trạm 2 cuối băng), bộ cấp phôi theo lô OT#5 (`spawnSample`, `S.prod`, `S.lotFed`, `applyProdParams` ghi I010/I011/R010/R011 cho cả 2 tủ), phôi mẫu, vật lý gắp - đặt mẫu, 4 khay A1/A2/B1/B2 (`S.racks`, `newRacks`, bảng trạm F/M/D mỗi phía trong `rackGeom().st`, `rackStation`, `rackAt`, `rackPoseAt`; hút tay cầm, đặt lên ngăn kéo), máy phân tích 2 đầu vào độc lập (`S.an`, `startAnalyzer`, `stepAnalyzer`: xong thì đẩy khay rỗng ra cửa ra), cổng quét mã vạch (`scanSample(app, k)`, `S.scan`) và hai thùng loại (`binGeom`, `S.binN`) |
| `setup/` | HOME, TOOL#0, USER#1 (nhập số / dạy 3 điểm), bật tắt an toàn, reset cell |
| `job/` | Job Editor INFORM III (danh sách dòng + con trỏ, chèn/sửa/xóa, UNDO, TEXT, NEW/LOAD/SAVE), CHECK lỗi / cảnh báo (`collectJobIssues`), dạy điểm, đường dạy điểm 3D |
| `vars/` | Tab BIẾN: biến vị trí C/P, thanh ghi I/B/R |
| `program/` | START / HOLD / FWD / BWD, vòng lặp chạy chương trình (`runProgram`, `execStep`) |
| `cab/` | Hai tủ điều khiển (TỦ 1: R1, TỦ 2: R2): đổi pendant (`switchPendant`, `refreshPendantView`; TỦ 1 đang chạy → `detachMainToCab` chuyển job sang chạy nền), trạng thái riêng mỗi tủ (`cabFields`, `S.cabStore`), job tủ kia chạy nền (`startCabTask`, `holdCabTask`, `cellStep`, `cellTick`), I/O nối vào tủ nào (`ioWired`) |
| `task/` | Đa nhiệm `PSTART` / `PWAIT`: task con chạy song song với job chính (`startSubTask`, `runSubTasks`, `stepSubTask`), giữ quyền điều khiển trục (`claimAxis`, AL4004) |
| `interpreter/` | Bộ thông dịch một dòng lệnh INFORM III (`execInstr`, kể cả `PSTART` / `PWAIT`), WAIT/TIMER, điều kiện, biến |
| `inform/` | Biên dịch & kiểm tra cú pháp job, job mẫu, thư viện job con, mẫu lệnh, bảng tra cứu lệnh (`getInstructionHelp`) và gợi ý sửa lỗi (`syntaxHint`) |
| `motion/` | Giải điểm đích, nội suy MOVJ / MOVL / MOVC / IMOV |
| `safety/` | Mô hình khối cầu robot, va chạm robot-robot / môi trường, vùng giao thoa |
| `sim/` | Đồng hồ mô phỏng cố định (20 ms) & điều tốc thời gian thực |
| `data/` | Ghi dữ liệu, xuất CSV, vẽ đồ thị |
| `lab/` | Bài thí nghiệm ảo (Bài 0 làm quen → Bài 4 xử lý sự cố): thiết lập - chấm điểm - báo cáo. Mỗi bài có `key` cố định (`intro`, `jog`, `pick`, `cycle`, `fault`) dùng trong `onLabStart` / `gradeExercise`. Bài 3 đặt lô ngắn `S.lab3Lot` (trả lại bằng `restoreLabLot`), chấm theo `S.lab3Baseline` / `S.lab3Target` |
| `scene/` | Dựng cảnh 3D phòng thí nghiệm từ mesh STL |
| `math/` | Ma trận biến đổi, RPY, trục-góc, cung tròn 3 điểm |
| `util/` | Đọc/ghi file dòng, `onOff` |
| `help/` | Tab HƯỚNG DẪN cho người mới (`getHelpTopics`), nút `?` tra cứu lệnh (`onInstrHelp`), bắt đầu nhanh Bài 0 |

Ẩn/hiện Teach Pendant: `ui/onTogglePendant` (nút AN PENDANT, phím F2, `api.showPendant(tf)`) → `ui/applyPendantLayout` đặt lại vị trí panel theo `S.pendantVisible`; `status/mirrorStatus3D` sao chép dòng LCD xuống khung 3D khi pendant ẩn.

## Chạy song song: PSTART / PWAIT (`src/task/`)

- Job chính chạy kiểu **chặn** như trước (`runProgram` → `execStep` → `execInstr`; chuyển động lặp `simTick`). Mỗi `simTick` (và cứ 5 lệnh không chuyển động của job chính, trong `advanceInstr`) gọi `runSubTasks`, chạy các task con thêm một nhịp 20 ms.
- Mỗi task con (`S.tasks{i}`) có ngữ cảnh riêng: `ctx`, CALL `stack`, robot, `runFrame`, SFTON. `runSubTasks` nạp ngữ cảnh đó vào `app.S`, chạy, rồi trả lại cho job chính, nên `execInstr` / `execMotion` dùng chung cho cả hai.
- Trong task con `S.noBlock = true`: lệnh cần thời gian (MOVx, WAIT, TIMER, PULSE) không lặp mà trả `'op'` kèm “lệnh chờ” `S.pendingOp`; `stepSubTask` tiến lệnh chờ mỗi nhịp một bước (`motionOpStep`, `taskOpStep`). `moveRobot` của job chính dùng chung hàm bước này.
- Job chính dừng (HOLD, alarm, PAUSE, STEP): `suspendSubTasks` hủy lệnh chờ, task con chạy lại từ dòng đó khi START. Đặt lại con trỏ / nạp job / reset cell: `resetTasks`.
- `S.axisOwner` (R1, R2, ô 3 dự phòng) ghi task đang điều khiển robot; hai task cùng di chuyển một robot → AL4004. Task không có lệnh chuyển động (vd `VD15_CAPPHOI_SUB` trên SUB1 của TỦ 1) được gắn nhãn `I/O` (`t.label` trong `startSubTask`) thay cho `R<n>` ở log / dòng SUB.
- Phôi mẫu là mảng `S.smp` (tối đa `S.maxSamples`), nên hai robot xử lý được hai phôi cùng lúc; băng tải xếp hàng phôi cách nhau `S.convGap` (mẫu robot vừa hút mà còn thấp trong làn băng tải cũng chặn hàng phía sau). Mỗi phôi lưu kết quả quét riêng (`scanned`, `good`), nên IN#9 (theo `S.curCab`: TỦ 1 → phôi ở trạm 1, TỦ 2 → phôi ở trạm 2) báo đúng mẫu đang ở trạm dù phía sau còn mẫu xếp hàng.

## Hai tủ điều khiển (`src/cab/`)

- `app.S` luôn chứa trạng thái của tủ **đang hiện trên pendant** (`S.viewCab`). Các trường riêng của mỗi tủ liệt kê trong `cabFields` (job, con trỏ, chế độ, OVR, chu kỳ, thanh ghi I/B/R, biến P, `lastRun`…); tủ kia nằm trong `S.cabStore{k}`. `switchPendant` hoán đổi hai bộ trường (chỉ khi tủ đang hiện không chạy kiểu chặn). Đọc / ghi trường của một tủ bất kỳ: `cabGetField` / `cabSetField`.
- TỦ 1 chạy job kiểu chặn như cũ (`runProgram`). START trên pendant TỦ 2 tạo task kiểu `'cab'` (`startCabTask`, `slot = 10 + tủ`) chạy nền: trong vòng lặp của TỦ 1 (`simTick` → `runSubTasks`) hoặc bằng bộ định thời (`onWorldTick` → `cellTick` → `cellStep`) khi TỦ 1 đứng yên. Task `'sub'` (PSTART) chỉ chạy khi job chính của tủ đang PLAY; task `'cab'` chạy độc lập.
- `runSubTasks` đặt `S.curCab` = tủ của task và nạp biến / OVR của tủ đó (`cabEnterVars` / `cabLeaveVars`) trong lúc task chạy. `execInstr`, `evalCond`, `getInput`, `setOutput` dùng `S.curCab` để chặn robot / I/O của tủ kia (AL2007 / AL2008) và để đọc / ghi dây liên động: `S.xout(tủ, 1:2)` = OT#9/10 của mỗi tủ, đọc bên kia thành IN#10/11 (`S.inForceX` để FORCE); OT#7 mỗi tủ một đèn (`S.lamp`).
- Alarm, E-STOP, servo, cửa an toàn vẫn chung cho cả phòng: dừng cả hai tủ (`suspendSubTasks` → `holdCabTask`). HOLD chỉ dừng tủ đang hiện.
- CHECK (`collectJobIssues/cabIssue`) báo lỗi trước khi chạy nếu job dùng robot / I/O của tủ kia.

## Thêm một chức năng mới (ví dụ: nút mới)

1. Tạo file callback trong module phù hợp, vd `src/io/onPulseAll.m`:

   ```matlab
   function onPulseAll(app, ~, ~)
       if isBusy(app), return; end
       for n = 1:8, setOutput(app, n, true); end
       showStatus(app, '[I/O] Da bat tat ca OT#.', 'ok');
   end
   ```
2. Gắn nút trong tab tương ứng (vd `src/ui/buildIOTab.m`):

   ```matlab
   mkBtn(t, 'BAT TAT CA', pos, color, @(src, evt) onPulseAll(app, src, evt), 8);
   ```
3. Nếu cần trường trạng thái mới, khai báo giá trị ban đầu trong `app/createInitialState.m`.
