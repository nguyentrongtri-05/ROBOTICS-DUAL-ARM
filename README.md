# ROBOTICS DUAL-ARM: Phòng thí nghiệm MotoMINI & Teach Pendant INFORM III

Mô phỏng bằng MATLAB một **phòng thí nghiệm nhỏ có 2 robot Yaskawa MotoMINI** (R1, R2) và một **Teach Pendant kiểu YRC1000micro** để tập lập trình robot bằng ngôn ngữ **INFORM III** (file `.JBI`): jog, dạy điểm, soạn job, chạy TEACH/PLAY, I/O, alarm, an toàn.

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

Quy trình xử lý một mẫu xét nghiệm:

1. **Băng tải 1** đưa phôi mẫu tới cảm biến IN#1.
2. **R1** hút mẫu, đặt lên vòng mục tiêu trên **bàn xoay Trục A** (EXTA).
3. Trục A quay 90° sang trạm của R2.
4. **R2** hút mẫu, đặt lên **Băng tải 2**. Mẫu chạy qua **trạm quét mã vạch**: nhãn đọc được thì IN#9 = ON, nhãn lỗi thì IN#9 = OFF.
5. R2 gắp mẫu ở cuối băng tải 2:
   - mẫu tốt: xếp vào **khay 6 ô**;
   - mẫu lỗi nhãn: bỏ vào **thùng loại**.
6. Khay đầy 6/6: R2 hút **tay cầm khay**, đặt khay lên **ngăn kéo máy phân tích**, kích máy (OT#6). Phân tích xong, máy trả khay rỗng ra (IN#8 = ON) và R2 đưa khay về trạm.

Job mẫu [LAB_WORKCELL_AUTO.JBI](LAB_WORKCELL_AUTO.JBI) làm toàn bộ quy trình trên và chạy được ở chế độ AUTO liên tục. Bấm **MAU LAB** trong tab JOB INFORM để nạp job này. Hai robot chạy **song song**: job chính điều khiển R1 và Trục A, còn R2 chạy job [LAB_R2_SUB.JBI](LAB_R2_SUB.JBI) trên task con SUB1 (`PSTART JOB:LAB_R2_SUB SUB1`). Trong lúc R2 xử lý mẫu trước ở băng tải 2 / khay, R1 đã cấp và gắp mẫu tiếp theo. Hai task bắt tay qua biến `B001` để không robot nào vào vùng giao thoa Trục A khi robot kia đang ở đó.

Bản tuần tự cũ (một job, `SETROBOT 1` / `SETROBOT 2` thay phiên) nằm ở [LAB_WORKCELL_SEQ.JBI](LAB_WORKCELL_SEQ.JBI) và là job xuất phát của Bài 3. Một chu kỳ 3 mẫu ở OVR 100%: bản tuần tự 38,1 s, bản song song khoảng 26–32 s (tùy có mẫu lỗi nhãn hay không).

### Tín hiệu I/O

| Đầu ra | Thiết bị | Đầu vào | Cảm biến |
|---|---|---|---|
| OT#1 | Van hút R1 | IN#1 | Phôi tới cuối băng tải 1 |
| OT#2 | Van hút R2 | IN#2 | Hút OK R1 (mẫu hoặc khay) |
| OT#3 | Băng tải 1 | IN#3 | Hút OK R2 (mẫu hoặc khay) |
| OT#4 | Băng tải 2 | IN#4 | Mẫu nằm trên Trục A |
| OT#5 | Cấp phôi (xung) | IN#5 | Phôi tới cuối băng tải 2 |
| OT#6 | Kích máy phân tích | IN#6 | Khay rỗng nằm tại trạm |
| OT#7 | Đèn / còi báo | IN#7 | Cửa an toàn đóng |
| OT#8 | Dự phòng | IN#8 | Máy phân tích sẵn sàng (ngăn kéo mở) |
| | | IN#9 | Mã vạch OK |

## Tính năng chính

- **Teach Pendant**: E-STOP, SERVO ON/OFF, khóa TEACH/PLAY, START/HOLD, chọn robot R1/R2, hệ tọa độ JOINT/WORLD/TOOL/USER#1, tốc độ tay INCH–HIGH, override 10–100%, màn hình LCD.
- **Jog**: từng khớp S-L-U-R-B-T, jog Đề-các 6 trục, jog bằng bàn phím, bàn xoay EXTA.
- **Soạn job INFORM III**: danh sách dòng có con trỏ; dạy điểm +MOVJ/+MOVL/+MOVC; MODIFY POS; chèn, sửa, xóa, UNDO; chế độ TEXT; CHECK cú pháp có gợi ý sửa lỗi; NEW/LOAD/SAVE `.JBI`; nút **?** tra cứu lệnh.
- **Giao diện**: ẩn/hiện Teach Pendant (nút AN PENDANT hoặc phím F2) để khung 3D chiếm toàn cửa sổ.
- **Chạy job**: FWD/BWD từng lệnh (TEACH); STEP, 1 CYCLE, AUTO (PLAY); đếm chu kỳ và thời gian chu kỳ; đường dạy điểm hiển thị trong không gian 3D.
- **Tập lệnh**: `MOVJ`, `MOVL`, `MOVC`, `IMOV`, `SETROBOT`, `UF#`, `EXTA=`, `DOUT`, `PULSE`, `WAIT … T=`, `DIN`, `TIMER`, `SET/ADD/SUB/MUL/DIV/INC/DEC`, `JUMP … IF`, `CALL JOB:`, `RET`, `PAUSE`, `MSG`, `SFTON/SFTOFF`, `SETE/GETE`, `PSTART JOB: … SUBn` / `PWAIT SUBn` (2 robot chạy song song), nhãn `*LABEL`, ghi chú `'`.
- **Vật lý đơn giản**: hút/đặt mẫu và khay theo dung sai vị trí (lệch XY, Z, độ nghiêng), mẫu rơi đổ khi thả cao, băng tải, bàn xoay, máy phân tích có ngăn kéo, trạm quét mã vạch, thùng loại.
- **An toàn**: phát hiện va chạm R1–R2 và va chạm với môi trường (bàn, băng tải, khay, máy phân tích, vách kính…), vùng giao thoa quanh Trục A, cửa an toàn; hệ thống ALARM có mã lỗi.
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
PULSE OT#(5)               ' cap 1 phoi len bang tai 1
DOUT OT#(3) ON             ' chay bang tai 1
WAIT IN#(1)=ON T=5.00      ' cho phoi toi cam bien
DOUT OT#(3) OFF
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
END
```

Đây là phần lệnh (`//INST`) của job. Các điểm P000, P001 được khai báo trong phần `//POS`, hoặc dạy bằng nút + MOVJ / + MOVL.

## Cấu trúc thư mục

```
btl/
├── motomini_teach_pendant.m   # file khởi động
├── LAB_WORKCELL_AUTO.JBI      # job mẫu của phòng thí nghiệm (job chính: R1 + Trục A)
├── LAB_R2_SUB.JBI             # job của R2, chạy song song qua PSTART ... SUB1
├── LAB_WORKCELL_SEQ.JBI       # job mẫu bản tuần tự (xuất phát của Bài 3)
├── HUONG_DAN_SINH_VIEN.md     # hướng dẫn cho người mới (+ bản PDF HUONG_DAN_SINH_VIEN.pdf)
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

Danh sách đầy đủ các hàm nằm trong [src/app/buildTestApi.m](src/app/buildTestApi.m).

## Khác biệt với robot thật

Mô phỏng đã đơn giản hóa một số điểm. Khi chuyển sang robot Yaskawa thật, cần lưu ý:

- `SETROBOT`, `EXTA=` và cách ghi tọa độ trực tiếp trong lệnh (`MOVJ X=… Y=… Z=…`) là lệnh riêng của mô phỏng. Trên robot thật, nhiều robot hoặc trục ngoài được điều khiển qua nhóm điều khiển (control group) và điểm dạy.
- YRC1000micro thường điều khiển một robot. Hai cánh tay thật thường cần hai tủ điều khiển, mỗi tủ một job, phối hợp với nhau qua I/O.
- `PSTART` / `PWAIT` mô phỏng chức năng điều khiển độc lập (independent control) của tủ nhiều robot: một job chính và tối đa 2 task con (SUB1, SUB2) chạy song song, đồng bộ qua biến B / I dùng chung. Với hai tủ YRC1000micro thật, mỗi tủ chạy một job riêng và bắt tay qua I/O. Mô phỏng chỉ chạy task con ở PLAY (TEACH/FWD bỏ qua `PSTART`) và không mô phỏng nhóm điều khiển trong header job, chỉ đọc dòng `///GROUP1 RB1|RB2` để chọn robot ban đầu.
- Biến C lưu góc khớp (độ) thay cho xung encoder. Mô phỏng không có công tắc ENABLE ba vị trí.
- Trạm quét mã vạch không xử lý ảnh: mẫu lỗi được định sẵn (phôi thứ 5, 10, 15…, hoặc bấm nút **MAU KE TIEP** ở tab I/O).

Đối chiếu với tài liệu INFORM của Yaskawa cho đúng loại tủ điều khiển trước khi chạy trên robot thật.
