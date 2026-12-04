# ROBOTICS DUAL-ARM: Phòng thí nghiệm MotoMINI & Teach Pendant INFORM III

Mô phỏng bằng MATLAB một **phòng thí nghiệm nhỏ có 2 robot Yaskawa MotoMINI** (R1, R2), **mỗi robot một tủ điều khiển YRC1000micro và một Teach Pendant riêng**, để tập lập trình robot bằng ngôn ngữ **INFORM III** (file `.JBI`): jog, dạy điểm, soạn job, chạy TEACH/PLAY, I/O, alarm, an toàn.

Dự án chỉ chạy mô phỏng, không kết nối robot thật. Dự án không liên quan và không được Yaskawa xác nhận. INFORM III ở đây đã được đơn giản hóa cho việc học (xem [Khác biệt với robot thật](#khác-biệt-với-robot-thật)).

## Yêu cầu

- MATLAB, **không cần toolbox**. Đã chạy thử trên **R2025a**.
- Windows, macOS hoặc Linux có giao diện đồ họa.

## Chạy chương trình

```matlab
cd btl                          % thư mục chứa motomini_teach_pendant.m
motomini_teach_pendant          % mở giao diện
```

Người mới: mở tab **HUONG DAN** trong chương trình, hoặc đọc [HUONG_DAN_SINH_VIEN.md](HUONG_DAN_SINH_VIEN.md) (bản in: [HUONG_DAN_SINH_VIEN.pdf](HUONG_DAN_SINH_VIEN.pdf)). Làm theo mục 1–5 (khoảng 30 phút) là tự dạy và chạy được job đầu tiên.

## Phòng thí nghiệm mô phỏng

Phòng thí nghiệm sản xuất theo **lô** (mặc định 30 phôi) trên **một băng tải chung**. R1 và R2 đứng **đối diện nhau** qua băng tải và cả hai **quay lưng về băng tải**: mỗi robot có trạm gắp, khay, thùng loại và đầu vào máy phân tích riêng ở phía của mình.

| | Phía R1 (TỦ 1) | Phía R2 (TỦ 2) |
|---|---|---|
| Gắp mẫu | **trạm 1** giữa băng tải: chặn bật lên (OT#4), IN#1 | **trạm 2** cuối băng tải, IN#5 |
| Mẫu tốt | khay A1 ở **trạm xếp 1** | khay B1 ở **trạm xếp 2** |
| Mẫu lỗi nhãn | thùng loại 1 | thùng loại 2 |
| Khay rỗng dự phòng | khay A2 ở **cửa ra 1** máy phân tích | khay B2 ở **cửa ra 2** |
| Khay đầy | đầu vào 1 máy phân tích (OT#6) | đầu vào 2 máy phân tích (OT#8) |

Đường đi của một phôi:

1. TỦ 1 bật băng tải (OT#3) và giữ bộ cấp phôi (OT#5 ON): 1 phôi mỗi 0,9 s cho tới đủ lô.
2. Phôi chạy qua **cổng quét mã vạch**. IN#9 của mỗi tủ báo kết quả quét của phôi đang ở **trạm gắp của tủ đó**: nhãn đọc được thì ON, nhãn lỗi thì OFF.
3. **Chia phôi**: R1 rảnh thì TỦ 1 bật chặn trạm 1, phôi dừng cho R1 gắp. Gắp xong, nếu trạm 2 trống thì hạ chặn để phôi sau chạy tới trạm 2 cho R2; trạm 2 còn phôi chờ thì giữ chặn, phôi xếp hàng chờ R1. Nhờ vậy hai robot tự cân tải.
4. Khay đầy 6/6: robot hút **tay cầm khay**, đặt lên **ngăn kéo đầu vào** máy phân tích của mình, kích máy, rồi lấy khay rỗng dự phòng ở **cửa ra** đặt vào trạm xếp. Máy phân tích xong (đóng ngăn kéo 1,5 s + phân tích 4 s + mở 1,5 s) đẩy khay rỗng ra cửa ra, thành khay dự phòng cho lần sau.
5. Hết lô: IN#12 ON, hai tủ về Home và kết thúc.

### Hai tủ điều khiển

| | TỦ 1 | TỦ 2 |
|---|---|---|
| Điều khiển | R1, băng tải, chặn trạm 1, bộ cấp phôi, đầu vào 1 máy phân tích | R2, đầu vào 2 máy phân tích |
| Job mẫu | [LAB_WORKCELL_AUTO.JBI](LAB_WORKCELL_AUTO.JBI) | [LAB_R2_AUTO.JBI](LAB_R2_AUTO.JBI) |
| Bản tuần tự (Bài 3) | [LAB_WORKCELL_SEQ.JBI](LAB_WORKCELL_SEQ.JBI) | [LAB_SEQ_R2.JBI](LAB_SEQ_R2.JBI) |

Ô **TP TU 1 / TP TU 2** trên thanh hệ thống chọn pendant đang cầm. Mỗi tủ có job, chế độ TEACH/PLAY, OVR, chu kỳ và biến I/B/R/P riêng. Job của một tủ không điều khiển được robot hay I/O của tủ kia (**AL2008** / **AL2007**, CHECK báo trước). Hai tủ chỉ phối hợp qua **dây I/O liên động**: OT#9 / OT#10 của tủ này nối vào IN#10 / IN#11 của tủ kia.

Chạy job mẫu: bấm **MAU LAB** (nạp cho cả hai tủ) → **TP TU 2** → PLAY → START (TỦ 2 chạy nền) → **TP TU 1** → PLAY → START.

- OT#10 của mỗi tủ = "tủ của tôi đang chạy lô". TỦ 2 bật OT#10 rồi chờ TỦ 1 bắt đầu lô. Hết lô, TỦ 2 hạ OT#10; TỦ 1 chờ IN#11 OFF rồi mới tắt cấp phôi, băng tải và kết thúc, nên chu kỳ TỦ 1 là thời gian của cả phòng.
- OT#9 của TỦ 2 = "R2 sắp / đang đổi khay" (bật khi gắp mẫu tốt cho ô cuối khay, hạ khi đổi khay xong). TỦ 1 thấy IN#10 ON thì giữ chặn trạm 1, phôi chờ R1 thay vì nằm chờ ở trạm 2.
- Giữa lô hai tủ không chờ nhau. Số ô khay, số cột và bước ô (`I010`, `I011`, `R010`, `R011`) được chương trình ghi sẵn cho cả hai tủ trước mỗi START, job không viết cứng.

| Job (OVR 100 %) | Lô | Chu kỳ | Năng suất |
|---|---|---|---|
| **Job mẫu** `LAB_WORKCELL_AUTO` + `LAB_R2_AUTO` | 30 phôi (24 tốt, 6 lỗi nhãn, mỗi robot đổi khay 2 lần) | **39,9 s** | **~36 mẫu tốt / phút** |
| Job mẫu, cùng lô Bài 3 | 8 phôi (7 tốt) | ~10,0 s | |
| Bản tuần tự `LAB_WORKCELL_SEQ` + `LAB_SEQ_R2` (Bài 3) | 8 phôi (7 tốt) | 32,9 s | mục tiêu Bài 3: ≤ 18,0 s |

Băng tải chạy 0,30 m/s; cỡ lô, nhịp cấp phôi, tỉ lệ lỗi nhãn và kích thước khay nằm trong `S.prod` (`src/app/createInitialState.m`).

### Tín hiệu I/O

| Đầu ra | Thiết bị | Tủ | Đầu vào | Cảm biến | Tủ |
|---|---|---|---|---|---|
| OT#1 | Van hút R1 | 1 | IN#1 | Phôi ở trạm 1 | 1 |
| OT#2 | Van hút R2 | 2 | IN#2 | Hút OK R1 (mẫu hoặc khay) | 1 |
| OT#3 | Băng tải | 1 | IN#3 | Hút OK R2 (mẫu hoặc khay) | 2 |
| OT#4 | Chặn trạm 1 | 1 | IN#4 | Khay ở trạm xếp 1 rỗng | 1 |
| OT#5 | Bộ cấp phôi (giữ ON = tự động, sườn lên = 1 phôi) | 1 | IN#5 | Phôi ở trạm 2 (cuối băng tải) | cả 2 |
| OT#6 | Kích máy phân tích, đầu vào 1 | 1 | IN#6 | Khay ở trạm xếp 2 rỗng | 2 |
| OT#7 | Đèn / còi báo | mỗi tủ 1 | IN#7 | Cửa an toàn đóng | cả 2 |
| OT#8 | Kích máy phân tích, đầu vào 2 | 2 | IN#8 | Sẵn sàng đổi khay (đầu vào **của tủ** trống, cửa ra có khay rỗng) | mỗi tủ |
| OT#9 | Liên động → IN#10 tủ kia | mỗi tủ | IN#9 | Mã vạch OK (phôi ở trạm gắp **của tủ**) | mỗi tủ |
| OT#10 | Liên động → IN#11 tủ kia | mỗi tủ | IN#10 / 11 | OT#9 / 10 của tủ kia | mỗi tủ |
| | | | IN#12 | Hết lô | cả 2 |

## Tính năng chính

- **Hai tủ điều khiển**: mỗi robot một YRC1000micro + Teach Pendant (TỦ 1: R1, TỦ 2: R2), job / chế độ / biến riêng, phối hợp qua I/O liên động; TỦ 2 chạy nền trong lúc thao tác pendant TỦ 1.
- **Teach Pendant**: E-STOP, SERVO ON/OFF, khóa TEACH/PLAY, START/HOLD, chọn pendant TỦ 1 / TỦ 2, hệ tọa độ JOINT/WORLD/TOOL/USER#1, tốc độ tay INCH–HIGH, override 10–100%, màn hình LCD.
- **Jog**: từng khớp S-L-U-R-B-T, jog Đề-các 6 trục, jog bằng bàn phím.
- **Soạn job INFORM III**: danh sách dòng có con trỏ; dạy điểm +MOVJ/+MOVL/+MOVC; MODIFY POS; chèn, sửa, xóa, UNDO; chế độ TEXT; CHECK cú pháp có gợi ý sửa lỗi; NEW/LOAD/SAVE `.JBI`; nút **?** tra cứu lệnh.
- **Giao diện**: ẩn/hiện Teach Pendant (nút AN PENDANT hoặc phím F2) để khung 3D chiếm toàn cửa sổ.
- **Bảng động học** (nút DONG HOC hoặc phím F3): bảng DH, FK (ma trận T), IK (nhập điểm đích, giải và đi tới nghiệm), ma trận Jacobi 6×6 (det, cond), chỉ số gần điểm kỳ dị cổ tay / khuỷu / vai. MOVL/MOVC đi qua gần điểm kỳ dị báo **AL3003** như robot thật.
- **Chạy job**: FWD/BWD từng lệnh (TEACH); STEP, 1 CYCLE, AUTO (PLAY); đếm chu kỳ và thời gian chu kỳ; đường dạy điểm hiển thị trong không gian 3D.
- **Tập lệnh**: `MOVJ`, `MOVL`, `MOVC`, `IMOV`, `SETROBOT`, `UF#`, `DOUT`, `PULSE`, `WAIT … T=`, `DIN`, `TIMER`, `SET/ADD/SUB/MUL/DIV/INC/DEC`, `JUMP … IF`, `CALL JOB:`, `RET`, `PAUSE`, `MSG`, `SFTON/SFTOFF`, `SETE/GETE`, `PSTART JOB: … SUBn` / `PWAIT SUBn` (đa nhiệm trong một tủ), nhãn `*LABEL`, ghi chú `'`.
- **Vật lý đơn giản**: hút/đặt mẫu và khay theo dung sai vị trí (lệch XY, Z, độ nghiêng), mẫu rơi đổ khi thả cao, băng tải xếp hàng phôi sau chặn, bộ cấp phôi theo lô, bốn khay, máy phân tích hai đầu vào có ngăn kéo, cổng quét mã vạch, hai thùng loại.
- **An toàn**: phát hiện va chạm R1–R2 và va chạm với môi trường (bàn, băng tải, khay, máy phân tích, vách kính…), vùng giao thoa trên băng tải giữa hai trạm gắp, cửa an toàn; hệ thống ALARM có mã lỗi.
- **Dữ liệu**: ghi góc khớp, tọa độ TCP, I/O theo thời gian mô phỏng; vẽ đồ thị; xuất CSV.
- **Bài thí nghiệm có chấm điểm** (tab THI NGHIEM):

  | Bài | Nội dung |
  |---|---|
  | Bài 0 | Làm quen: dạy và chạy job đầu tiên |
  | Bài 1 | Jog và hệ tọa độ USER#1 |
  | Bài 2 | Dạy điểm gắp - đặt chính xác |
  | Bài 3 | Tối ưu thời gian chu kỳ |
  | Bài 4 | Xử lý sự cố cảm biến |

## Ví dụ job INFORM

```
NOP
SETROBOT 1
DOUT OT#(3) ON             ' chay bang tai
DOUT OT#(4) ON             ' bat chan tram 1
PULSE OT#(5)               ' cap 1 phoi
WAIT IN#(1)=ON T=5.00      ' cho phoi dung o tram 1
JUMP *LOI IF IN#(1)=OFF
MOVJ P000 VJ=50.00         ' tren phoi
MOVL P001 V=100.0          ' cham nap phoi
DOUT OT#(1) ON             ' hut
WAIT IN#(2)=ON T=1.00
MOVL P000 V=150.0
JUMP *FIN
*LOI
DOUT OT#(7) ON
MSG "Khong thay phoi tai IN#1"
*FIN
DOUT OT#(4) OFF            ' ha chan, tat bang tai
DOUT OT#(3) OFF
END
```

Đây là phần lệnh (`//INST`) của job. Các điểm P000, P001 được khai báo trong phần `//POS`, hoặc dạy bằng nút + MOVJ / + MOVL.

Thư mục `JOB_MAU/` là thư viện job theo bố trí hiện tại, xếp 4 bậc từ một robot lẻ lên cả phòng (mở bằng **LOAD .JBI** trên đúng pendant): bậc 1 chuyển động một robot (R1 hoặc R2, MOVC, USER#1, SFTON lưới khay, điểm kỳ dị); bậc 2 một robot + cảm biến / May PT (gắp – quét mã – xếp khay, đổi khay); bậc 3 job kỹ năng `KN_R1_*` / `KN_R2_*` ghép bằng CALL (R1 chạy một mình cả lô); bậc 4 phối hợp (bắt tay 2 tủ, R2 chạy một mình với TỦ 1 chỉ lo băng tải, PSTART, cả phòng ghép từ kỹ năng). Chi tiết và quy ước biến: `JOB_MAU/README.md`.

## Cấu trúc thư mục

```
btl/
├── motomini_teach_pendant.m   # file khởi động
├── LAB_WORKCELL_AUTO.JBI      # job mẫu TỦ 1 (R1, băng tải, cấp phôi, trạm 1)
├── LAB_R2_AUTO.JBI            # job mẫu TỦ 2 (R2, trạm 2)
├── LAB_WORKCELL_SEQ.JBI       # bản tuần tự TỦ 1 (xuất phát của Bài 3)
├── LAB_SEQ_R2.JBI             # bản tuần tự TỦ 2
├── HUONG_DAN_SINH_VIEN.md     # hướng dẫn cho người mới (+ bản PDF HUONG_DAN_SINH_VIEN.pdf)
├── JOB_MAU/                   # thư viện job mẫu VD01…VD16 + job kỹ năng KN_*
├── src/                       # mã nguồn, mỗi hàm một file, chia theo module
├── meshes/motomini/           # mesh STL của MotoMINI (visual, collision)
├── urdf/                      # mô tả robot và workcell (URDF / Xacro)
├── config/                    # tên khớp
└── backup/                    # các bản cũ
```

Chi tiết các module trong `src/` (app, ui, jog, kinematics, io, world, safety, interpreter, inform, motion, lab…) và cách thêm một chức năng mới: xem [src/README.md](src/README.md).

## Điều khiển bằng code (kiểm thử tự động)

```matlab
api = motomini_teach_pendant();   % mở giao diện và trả về API
api.setSimSpeed(Inf);             % chạy mô phỏng nhanh nhất
api.setMode('PLAY');
api.setCycle('1CYCLE');
api.setOvr(100);
api.setCursor(1);
api.start();                      % chạy job tới END
st = api.getState();              % trạng thái hệ thống (robot, I/O, khay, alarm...)
api.close();
```

Hai tủ: `api.loadSample()` nạp job mẫu cho cả hai tủ; `api.selectTP(2)` → `setMode('PLAY')` → `start()` (TỦ 2 chạy nền, trả về ngay); `api.selectTP(1)` → … → `start()` (chặn tới khi TỦ 1 xong); `api.runCell(tMax)` chạy tiếp các tủ còn chạy nền. Biến của tủ không đang hiện: `app.S.cabStore{k}`.

Danh sách đầy đủ các hàm nằm trong [src/app/buildTestApi.m](src/app/buildTestApi.m).

## Khác biệt với robot thật

Mô phỏng đã đơn giản hóa một số điểm. Khi chuyển sang robot Yaskawa thật, cần lưu ý:

- `SETROBOT` và cách ghi tọa độ trực tiếp trong lệnh (`MOVJ X=… Y=… Z=…`) là lệnh riêng của mô phỏng. Trên robot thật, nhiều robot được điều khiển qua nhóm điều khiển (control group) và điểm dạy.
- YRC1000micro điều khiển một robot, nên mô phỏng dùng hai tủ: TỦ 1 (R1) và TỦ 2 (R2), mỗi tủ một job, phối hợp qua I/O. Hai pendant dùng chung một khung màn hình (đổi bằng ô TP TU 1 / TP TU 2). Dây liên động OT#9/10 → IN#10/11 là giả định của bài lab.
- `PSTART` / `PWAIT` mô phỏng chức năng đa nhiệm (independent control) trong một tủ: job chính và tối đa 2 task con (SUB1, SUB2) chạy song song, đồng bộ qua biến B / I của tủ. Mô phỏng chỉ hỗ trợ ở TỦ 1, chỉ chạy task con ở PLAY (TEACH/FWD bỏ qua `PSTART`), không mô phỏng nhóm điều khiển trong header job. Chức năng này trên tủ thật là tùy chọn, cần kiểm tra theo tài liệu của tủ.
- Biến C lưu góc khớp (độ) thay cho xung encoder. Mô phỏng không có công tắc ENABLE ba vị trí.
- Trạm quét mã vạch không xử lý ảnh: mẫu lỗi được định sẵn (phôi thứ 5, 10, 15… của lô, hoặc bấm nút **MAU KE TIEP** ở tab I/O).

Đối chiếu với tài liệu INFORM của Yaskawa cho đúng loại tủ điều khiển trước khi chạy trên robot thật.
