# Hướng dẫn sử dụng: Lập trình robot Yaskawa MotoMINI trên Teach Pendant mô phỏng

Tài liệu dành cho người **chưa từng dùng robot Yaskawa**.

**Cách đọc tài liệu này**

- **Phần A – Bắt đầu** (mục 1 → 5): đọc lần lượt, khoảng 30 phút. Cuối phần A bạn sẽ tự dạy và chạy được một job.
- **Phần B – Lập trình** (mục 6 → 11): cách soạn job INFORM, bảng lệnh, 2 tủ điều khiển phối hợp qua I/O, bảng động học (DH, FK, IK, Jacobi, điểm kỳ dị), job mẫu.
- **Phần C – Phòng thí nghiệm** (mục 12 → 14): dây chuyền và tín hiệu I/O, xi lanh đẩy mẫu, trạm quét mã vạch, khay mẫu, các bài thí nghiệm.
- **Phần D – Tra cứu** (mục 15 → 18): mã alarm, lỗi hay gặp, khác biệt với robot thật, thuật ngữ.

Trong chương trình có tab **HƯỚNG DẪN** với nội dung tương tự. Ở tab JOB INFORM, nút **?** mở đúng phần giải thích của lệnh bạn đang gõ.

> **Quy ước:** chữ **IN ĐẬM** là tên nút / tab / ô chọn trên màn hình (trên giao diện viết không dấu, ví dụ **CHEN**, **CON TRO -> 0000**). `Chữ đơn cách` là lệnh INFORM hoặc phím bấm.

---

# Phần A – Bắt đầu

## 1. Chạy chương trình

1. Mở MATLAB (không cần toolbox; đã chạy thử trên R2025a).
2. Chuyển thư mục làm việc tới `btl/`.
3. Gõ lệnh:

   ```matlab
   motomini_teach_pendant
   ```

Cửa sổ chia làm hai nửa:

- **Bên trái – phòng thí nghiệm 3D**: 2 robot MotoMINI (R1 bên trái, R2 bên phải), 2 băng tải, bàn xoay Trục A, xi lanh đẩy mẫu, khay mẫu, máy phân tích, thùng loại.
- **Bên phải – Teach Pendant**: bảng điều khiển cầm tay của robot.

**Thao tác với khung 3D**

| Thao tác | Tác dụng |
|---|---|
| Kéo chuột | Xoay góc nhìn |
| Lăn chuột | Phóng to / thu nhỏ |
| Double-click | Về góc nhìn ISO |
| Nút **AN PENDANT >>** hoặc phím `F2` | Ẩn Teach Pendant, khung 3D chiếm toàn cửa sổ. Bấm **<< HIEN PENDANT** hoặc `F2` để hiện lại |
| Nút **DONG HOC** (góc trên phải) hoặc phím `F3` | Bật / tắt bảng động học: DH, FK, IK, Jacobi, điểm kỳ dị (mục 10) |

Khi pendant đang ẩn, dòng trạng thái LCD vẫn hiện trên hàng nút, job vẫn chạy bình thường và `ESC` vẫn là HOLD.

Trục tọa độ trong cảnh: **X đỏ, Y xanh lá, Z xanh dương**.

## 2. Teach Pendant gồm những gì

| Khu vực | Dùng để |
|---|---|
| **1. HỆ THỐNG** | E-STOP, SERVO ON/OFF, khóa **TEACH / PLAY**, START / HOLD, chọn pendant **TP TU 1** (R1 + Trục A) / **TP TU 2** (R2), hệ tọa độ (**COORD**), tốc độ tay (**SPD**), override (**OVR**) |
| **2. LCD** | Thông báo trạng thái và alarm, 6 góc khớp, tọa độ TCP, I/O, thông tin chạy job. Nút **RESET** xóa alarm |
| **3. JOG** | Nút − / + cho từng khớp S L U R B T, nút X− … Rz+ (jog Đề-các), bàn xoay EXTA, bật hút OT#1, HOME, băng tải, cấp phôi |

Phía dưới là các **tab**:

| Tab | Dùng để |
|---|---|
| **JOB INFORM** | Soạn, kiểm tra, chạy job (mục 6) |
| **I/O** | Xem / bật đầu ra, FORCE đầu vào, cửa an toàn, máy phân tích, khay (mục 12) |
| **BIẾN** | Xem / sửa biến vị trí C, P và thanh ghi I, B, R; đưa robot tới một điểm đã dạy |
| **SETUP** | Cài TOOL, USER#1, HOME, bật / tắt kiểm tra va chạm, reset cả phòng thí nghiệm |
| **DỮ LIỆU** | Ghi góc khớp / tốc độ khi chạy job, vẽ đồ thị, xuất CSV |
| **THÍ NGHIỆM** | Chọn bài, bắt đầu, chấm điểm, xuất báo cáo (mục 14) |
| **ALARM / LOG** | Lịch sử alarm và sự kiện, chi tiết thông báo của CHECK |
| **HƯỚNG DẪN** | Tra cứu nhanh, tra cứu từng lệnh INFORM |

> **TCP** (Tool Center Point) là điểm làm việc ở đầu hút của robot. "Đưa robot tới điểm X" nghĩa là đưa TCP tới đó.

> **Hai tủ điều khiển.** Giống phòng thí nghiệm thật, **mỗi robot có một tủ điều khiển YRC1000micro và một Teach Pendant riêng**: **TỦ 1** điều khiển R1 và Trục A (trục ngoài), **TỦ 2** điều khiển R2. Ô **TP TU 1 / TP TU 2** chọn pendant bạn đang cầm. Mỗi tủ có job, chế độ TEACH / PLAY, OVR, chu kỳ và biến I / B / R / P riêng. Hai tủ chỉ nói chuyện với nhau qua dây I/O liên động (mục 9).

## 3. Hai chế độ và quy tắc an toàn

| | **TEACH** (dạy) | **PLAY** (chạy tự động) |
|---|---|---|
| Ai điều khiển | Người vận hành | Chương trình (job) |
| Được làm gì | Jog, dạy điểm, sửa job, chạy thử từng lệnh bằng **FWD** / **BWD** | Bấm **START** để chạy job, **HOLD** để dừng |
| Không được làm | Bấm START | Jog, sửa job, bật đầu ra bằng tay |
| Tốc độ | Theo **SPD** (INCH / LOW / MED / HIGH); MOVL tối đa 250 mm/s | Theo VJ / V trong lệnh, nhân với **OVR** |

**Các tình huống dừng robot**

| Tình huống | Hậu quả | Cách khôi phục |
|---|---|---|
| **E-STOP** | Dừng mọi thứ, ngắt servo | Bấm RESET E-STOP, rồi SERVO ON |
| **SERVO OFF** | Robot không thể chuyển động | Bấm SERVO ON |
| **ALARM** | Robot dừng ngay | Đọc mã lỗi trên LCD (mục 15), sửa nguyên nhân, bấm **RESET** |
| **Cửa an toàn** (IN#7) mở khi PLAY | Alarm AL1001 | Đóng cửa ở tab I/O, rồi RESET |
| **Va chạm** | Jog bị chặn, hoặc job báo AL400x | Đổi quỹ đạo (mục 15) |

Mô phỏng phát hiện va chạm giữa 2 robot; va chạm với bàn, băng tải, khay, ngăn kéo máy phân tích, vách kính; và vùng giao thoa quanh Trục A. Có thể bật / tắt ở tab SETUP.

**Thói quen tốt** (dùng cả trên robot thật): luôn chạy thử job bằng **FWD** ở SPD thấp trước. Lần PLAY đầu tiên để **OVR 10–25 %**.

## 4. Hệ tọa độ và cách jog

Chọn hệ tọa độ ở ô **COORD**:

| COORD | Nút jog điều khiển | Khi nào dùng |
|---|---|---|
| **JOINT** | Từng khớp S, L, U, R, B, T (= J1 … J6) | Đưa robot về tư thế gần đúng, thoát tư thế khó |
| **WORLD** | TCP đi theo trục X Y Z của phòng; Rx Ry Rz xoay đầu hút quanh TCP | Di chuyển thẳng tới vị trí cần thiết |
| **TOOL** | Theo trục của đầu hút (Z tool là hướng hút) | Tiến / lùi vuông góc với vật |
| **USER#1** | Theo hệ tọa độ gắn với bàn làm việc (cài ở tab SETUP) | Bài 1, các điểm đo trên bàn |

Mỗi lần bấm, robot đi một bước theo **SPD**:

| SPD | Bước khớp | Bước Đề-các |
|---|---|---|
| INCH | 0.2° | 0.5 mm |
| LOW | 1° | 2 mm |
| MED | 3° | 6 mm |
| HIGH | 6° | 12 mm |

Khi tinh chỉnh vị trí, dùng **INCH**.

**Jog bằng bàn phím**: tick **Jog phim** ở khung JOG, rồi giữ phím:

| Phím | Tác dụng |
|---|---|
| `1` `2` `3` `4` `5` `6` | Trục 1 … 6 theo chiều + (JOINT: J1…J6; hệ khác: X Y Z Rx Ry Rz) |
| `Q` `W` `E` `R` `T` `Y` | Trục 1 … 6 theo chiều − |
| `7` / `U` | Xoay EXTA + / − |
| `ESC` | HOLD |
| `F2` | Ẩn / hiện Teach Pendant (luôn dùng được, không cần tick Jog phim) |
| `F3` | Bật / tắt bảng động học (luôn dùng được) |

Nút **HOME** đưa robot đang chọn về tư thế Home `[0 15 25 0 -10 0]`.

## 5. Bài 0: dạy và chạy job đầu tiên

Vào tab **HƯỚNG DẪN**, bấm **BAT DAU BAI 0 (LAM QUEN)**. Hoặc vào tab THÍ NGHIỆM, chọn "BAI 0 - Lam quen", rồi bấm **BAT DAU BAI**. Phòng thí nghiệm được reset và job trống `BAI0_LAM_QUEN` được nạp sẵn.

**Bước 1 – Kiểm tra LCD.** Chế độ TEACH, nút SERVO: ON màu xanh, ROBOT 1, COORD = JOINT, SPD = MED.

**Bước 2 – Jog theo khớp.** Ở khung JOG, bấm − / + của S, L, U vài lần. Robot R1 di chuyển, góc khớp trên LCD thay đổi theo.

**Bước 3 – Dạy điểm 1.** Vào tab JOB INFORM, bấm **+ MOVJ**. Job xuất hiện dòng:

```
MOVJ C00000 VJ=50.00
```

Biến `C00000` lưu lại 6 góc khớp hiện tại của robot.

**Bước 4 – Dạy điểm 2.** Chọn COORD = WORLD, bấm X+ và Z+ vài lần (tổng cộng đi ít nhất 20 mm), rồi bấm **+ MOVL**. Job có thêm dòng:

```
MOVL C00001 V=150.0
```

**Bước 5 – Kiểm tra và chạy thử.** Bấm **CHECK** (phải báo `CHECK OK`). Bấm **CON TRO -> 0000**, rồi bấm **FWD >>** nhiều lần cho tới END. Mỗi lần FWD robot chạy đúng 1 lệnh rồi dừng.

**Bước 6 – Chạy tự động.** Bấm **PLAY**, chọn CHU KY = **1 CYCLE**, bấm **START**. Robot chạy hết job tới END. Chuyển về TEACH, vào tab THÍ NGHIỆM bấm **CHAM DIEM**.

Bài 0 chấm 6 tiêu chí: có ≥ 2 lệnh di chuyển; các điểm cách nhau ≥ 20 mm; CHECK không lỗi; đã FWD ≥ 2 lần; PLAY chạy tới END; không có alarm.

Đạt cả 6 là bạn đã đi hết vòng làm việc cơ bản trên robot công nghiệp:

> **jog → dạy điểm → kiểm tra → chạy thử từng bước → chạy tự động**

---

# Phần B – Lập trình

## 6. Soạn job ở tab JOB INFORM

### 6.1 Một job INFORM trông như thế nào

```
/JOB
//NAME BAI0_LAM_QUEN
//POS
C00000=5.40,28.90,43.70,0.10,-20.80,0.60     <- bien vi tri: 6 goc khop (deg)
C00001=12.00,31.50,40.20,0.10,-18.40,0.60
//INST
NOP                                          <- dong 0000, luon la NOP
MOVJ C00000 VJ=50.00                         <- noi suy khop, 50% toc do
MOVL C00001 V=150.0                          <- di thang, 150 mm/s
END                                          <- dong cuoi, luon la END
```

- Danh sách trong tab JOB INFORM chỉ hiện phần lệnh, đánh số từ `0000`. Bật **CHE DO TEXT** để xem và sửa toàn bộ file.
- **Biến C** (`C00000`): 6 góc khớp (độ). Tạo khi bấm **+ MOVJ** / **+ MOVL** / **+ MOVC**.
- **Biến P** (`P000`): X, Y, Z (mm) và Rx, Ry, Rz (độ) của TCP. Tạo khi bấm **+ MOVL P**.
- Chữ hoa / thường đều được. Mỗi dòng một lệnh.

### 6.2 Quản lý file job

| Nút | Tác dụng |
|---|---|
| **NEW** | Tạo job mới (trống) |
| **LOAD .JBI** | Mở file job từ đĩa |
| **SAVE .JBI** | Lưu job ra file `.JBI` (mặc định ở thư mục `btl/`) |
| **MAU LAB** | Nạp job mẫu cho cả 2 tủ: TỦ 1 `LAB_WORKCELL_AUTO`, TỦ 2 `LAB_R2_AUTO` (toàn bộ quy trình, 2 robot song song) |
| **CHECK** | Kiểm tra cú pháp và các lỗi thường gặp (mục 16) |

> Nhớ **SAVE .JBI** trước khi tắt chương trình, nếu không job sẽ mất.

### 6.3 Dạy điểm và sửa job

| Nút | Tác dụng |
|---|---|
| **+ MOVJ** / **+ MOVL** / **+ MOVC** | Ghi tư thế hiện tại vào biến C mới và chèn lệnh di chuyển |
| **+ MOVL P** | Ghi vị trí TCP hiện tại vào biến P mới và chèn `MOVL P…` |
| **MODIFY POS (ghi de diem)** | Ghi đè điểm của dòng đang chọn bằng tư thế hiện tại |
| **XOA DONG** / **UNDO** | Xóa dòng đang chọn / hoàn tác |
| **DONG LEN** / **DONG XUONG** | Chuyển dòng đang chọn lên / xuống |
| **CON TRO -> 0000** | Đưa con trỏ về đầu job |

- Lệnh mới luôn được chèn **sau dòng con trỏ**, tức là dòng đang chọn trong danh sách.
- **Sửa một điểm đã dạy**: đặt con trỏ vào dòng đó, jog robot tới vị trí mới, bấm **MODIFY POS**.
- **Chèn lệnh khác** (DOUT, WAIT, TIMER…): chọn mẫu ở ô "Mau lenh INFORM", sửa tham số trong ô soạn lệnh, bấm **CHEN**. Bấm **SUA** để thay dòng đang chọn bằng nội dung ô soạn lệnh. Bấm **?** để xem cú pháp.

### 6.4 Chạy job

| Nút | Chế độ | Tác dụng |
|---|---|---|
| **FWD >>** / **<< BWD** | TEACH | Chạy tiến / lùi đúng 1 lệnh tại con trỏ |
| CHU KY | PLAY | **1 CYCLE**: chạy tới END rồi dừng. **AUTO (lien tuc)**: chạy lặp lại |
| **START (PLAY)** | PLAY | Bắt đầu / chạy tiếp từ con trỏ |
| **HOLD** | Cả hai | Tạm dừng (bấm START để chạy tiếp) |

Khi đang chạy, dòng dưới danh sách lệnh hiện lệnh đang thực hiện; dòng màu tím hiện lệnh của task con (mục 9).

## 7. Bảng lệnh INFORM III thường dùng

### Di chuyển

| Lệnh | Ví dụ | Ý nghĩa |
|---|---|---|
| MOVJ | `MOVJ C00001 VJ=50.00` | Nội suy khớp, nhanh nhất. VJ = % tốc độ khớp tối đa (mặc định 25) |
| MOVL | `MOVL P001 V=150.0` | TCP đi theo đường thẳng. V = mm/s (mặc định 100; trong TEACH tối đa 250) |
| MOVC | `MOVC C00002 V=100.0` rồi ngay sau là `MOVC C00003 V=100.0` | Cung tròn: vị trí hiện tại → điểm giữa → điểm cuối |
| IMOV | `IMOV Z=50.0 V=100.0` | Đi tương đối từ vị trí hiện tại (thêm `TF` để đi theo hệ TOOL) |
| SETROBOT | `SETROBOT 1` | Ghi rõ robot của tủ (TỦ 1: R1, TỦ 2: R2). Chọn robot của tủ kia → **AL2008** |
| UF#(1) / UF#(0) | `UF#(1)` | Điểm P / `X=…` phía sau tính theo USER#1 / WORLD |
| EXTA= | `EXTA=90.0 VJ=50.00` | Xoay bàn xoay Trục A tới góc tuyệt đối (chỉ job TỦ 1) |
| SFTON / SFTOFF | `SFTON P010` … `SFTOFF` | Dịch song song quỹ đạo theo vector X Y Z của biến P |

### Vào / ra và chờ

| Lệnh | Ví dụ | Ý nghĩa |
|---|---|---|
| DOUT | `DOUT OT#(1) ON` | Bật / tắt đầu ra số (chỉ đầu ra nối vào tủ của job, bảng mục 12) |
| PULSE | `PULSE OT#(5) T=0.30` | Bật đầu ra T giây rồi tự tắt |
| WAIT | `WAIT IN#(1)=ON T=5.00` | Chờ tín hiệu, **tối đa T giây** |
| TIMER | `TIMER T=0.50` | Chờ T giây |
| DIN | `DIN B001 IN#(4)` | Đọc đầu vào vào biến B |

Mỗi tủ chỉ dùng được I/O nối vào tủ đó (bảng ở mục 12). Dùng I/O của tủ kia → **AL2007**; CHECK báo trước.

### Biến, rẽ nhánh, job con

| Lệnh | Ví dụ | Ý nghĩa |
|---|---|---|
| SET / ADD / SUB / MUL / DIV | `ADD I001 1` | Phép toán trên thanh ghi I (số nguyên), B (byte), R (số thực), số 000 … 099 |
| INC / DEC | `INC I000` | Tăng / giảm 1 |
| SETE / GETE | `SETE P010(1) 40` | Ghi / đọc 1 thành phần của biến P |
| *NHAN, JUMP | `*VONG` … `JUMP *VONG IF I001<3` | Nhãn và lệnh nhảy (có điều kiện): vòng lặp, rẽ nhánh |
| CALL / RET | `CALL JOB:LAB_HOME` | Gọi job con / quay về (`LAB_HOME` có sẵn: đưa robot của tủ về Home) |
| PSTART / PWAIT | `PSTART JOB:LAB_TRUCA_SUB SUB1` … `PWAIT SUB1` | Chạy job khác **song song trong cùng tủ** / chờ nó xong (mục 9.3) |
| PAUSE | `PAUSE IF IN#(8)=OFF` | Tạm dừng |
| MSG | `MSG "Loi cam bien"` | Hiện thông báo trên LCD |
| `'` | `' Gap mau tu BT1` | Ghi chú |

**Điều kiện** dùng trong WAIT / JUMP IF / PAUSE IF: `IN#(n)=ON|OFF`, `OT#(n)=ON|OFF`, hoặc so sánh thanh ghi như `I001>=5`, `R002<1.5`, `B001=1`.

> Lệnh `SETROBOT`, `EXTA=` và tọa độ trực tiếp `MOVJ X=…` là lệnh riêng của mô phỏng, không có trên robot thật.

Điều kiện `IN#(10)`, `IN#(11)` đọc dây liên động từ tủ kia; `DOUT OT#(9)`, `OT#(10)` bật dây liên động sang tủ kia (mục 9).

## 8. Ví dụ: gắp mẫu từ băng tải 1

Đoạn job dưới đây cho R1 lấy một mẫu ở cuối băng tải 1, có xử lý khi cảm biến không báo:

```
SETROBOT 1
' Cap phoi, chay bang tai 1, cho phoi toi cuoi BT1 (toi da 5 s)
PULSE OT#(5) T=0.30
DOUT OT#(3) ON
WAIT IN#(1)=ON T=5.00
JUMP *LOI IF IN#(1)=OFF
DOUT OT#(3) OFF
' Diem tiep can (cao hon mau) -> ha thang xuong -> hut
MOVJ P000 VJ=60.00
MOVL P001 V=150.0
DOUT OT#(1) ON
WAIT IN#(2)=ON T=1.00
' Nhac mau len
MOVL P000 V=250.0
END
' Xu ly loi: khong co phoi sau 5 s
*LOI
DOUT OT#(3) OFF
DOUT OT#(7) ON
MSG "Khong co phoi tren BT1"
END
```

(`P000` = điểm phía trên mẫu, `P001` = điểm gắp; dạy bằng **+ MOVL P** hoặc khai báo trong `//POS`.)

Ba ý quan trọng:

1. **Điểm tiếp cận**: luôn đi tới một điểm phía trên vật bằng MOVJ, rồi mới hạ thẳng xuống bằng MOVL.
2. **WAIT luôn có `T=`**: nếu không, job sẽ đứng mãi khi tín hiệu không đến.
3. **Sau WAIT có T= nên kiểm tra lại tín hiệu** bằng `JUMP … IF` để biết là chờ thành công hay hết giờ.

## 9. Hai tủ điều khiển phối hợp: dây I/O liên động, PSTART / PWAIT

### 9.1 Mỗi robot một tủ, một pendant

| | TỦ 1 | TỦ 2 |
|---|---|---|
| Điều khiển | R1 + Trục A (trục ngoài) | R2 |
| Job mẫu | `LAB_WORKCELL_AUTO` (+ task con `LAB_TRUCA_SUB`) | `LAB_R2_AUTO` |
| Đầu ra riêng | OT#1, 3, 5, 8 | OT#2, 4, 6 |
| Đầu vào riêng | IN#1, 2, 4 | IN#3, 5, 6, 8, 9 |
| Mỗi tủ đều có | OT#7 (đèn / còi), OT#9 / OT#10 (liên động), IN#7 (cửa an toàn), IN#10 / IN#11 (liên động) | |

Mỗi tủ có job, chế độ, OVR, chu kỳ và **biến riêng**: `I000` của TỦ 1 khác `I000` của TỦ 2. Job của một tủ không điều khiển được robot, Trục A hay I/O của tủ kia (`SETROBOT 2` trong job TỦ 1 → **AL2008**, `DOUT OT#(2)` trong job TỦ 1 → **AL2007**).

**Chạy 2 tủ:**

1. Chọn **TP TU 2** → nạp job của R2 → **PLAY**, **1 CYCLE**, **START**. TỦ 2 chạy nền, giao diện vẫn dùng được.
2. Chọn **TP TU 1** → nạp job của R1 → **PLAY**, **START**.
3. **HOLD** chỉ dừng tủ đang cầm pendant. Không đổi pendant được khi TỦ 1 đang chạy (bấm HOLD trước). Alarm, E-STOP, cửa an toàn dừng cả hai tủ.

Nút **MAU LAB** nạp job mẫu cho **cả hai tủ**.

### 9.2 Bắt tay qua dây I/O

Hai tủ nối bằng 2 cặp dây: **OT#9 / OT#10 của tủ này nối vào IN#10 / IN#11 của tủ kia**. Ý nghĩa do job tự đặt. Cách an toàn là **bắt tay 4 bước**:

| Bước | Tủ A | Tủ B |
|---|---|---|
| 1 | `DOUT OT#(9) ON` (yêu cầu) | |
| 2 | | thấy `IN#(10)=ON`, làm việc, `DOUT OT#(9) ON` (đã nhận / xong) |
| 3 | thấy `IN#(10)=ON`, `DOUT OT#(9) OFF` | |
| 4 | | thấy `IN#(10)=OFF`, `DOUT OT#(9) OFF` → sẵn sàng lần sau |

Ví dụ ngắn: `JOB_MAU/VD08_TU1_LIEN_DONG` + `VD08_TU2_LIEN_DONG`.

Trong job mẫu:

- **TỦ 2** bật `OT#(10)` khi bắt đầu, tắt khi đủ 3 mẫu tốt. **TỦ 1** chờ `WAIT IN#(11)=ON T=5.00` lúc đầu (TỦ 2 chưa chạy thì báo lỗi, PAUSE), kết thúc khi `IN#(11)` OFF.
- Mẫu lỗi nhãn: **TỦ 2** bỏ vào thùng loại rồi bật `OT#(9)` xin cấp thêm 1 phôi. **TỦ 1** thấy `IN#(10)` ON → `INC I000` (số phôi cần cấp) → bật `OT#(9)` báo đã nhận.
- **Băng tải 2 là hàng đợi** giữa hai tủ: R1 đẩy mẫu vào đầu băng, R2 lấy ở cuối băng khi `IN#(5)` ON. Không cần bắt tay cho từng mẫu.

```
' TU 1 (LAB_WORKCELL_AUTO)                ' TU 2 (LAB_R2_AUTO)
WAIT IN#(11)=ON T=5.00   <- TU 2 chay?    DOUT OT#(10) ON          <- bao TU 1: dang chay
PSTART JOB:LAB_TRUCA_SUB SUB1             *CYCLE
*CYCLE                                    WAIT IN#(5)=ON T=2.00    <- mau o cuoi BT2
JUMP *KOYC IF IN#(10)=OFF                 ...                      <- gap, xep khay
JUMP *XETCAP IF OT#(9)=ON                 JUMP *CYCLE IF I000<3
INC I000                 <- them 1 phoi   DOUT OT#(10) OFF         <- du 3 mau tot
DOUT OT#(9) ON           <- da nhan       END
...                                       *LOAIMAU
JUMP *CAPPHOI IF I006<I000                ...                      <- bo vao thung loai
JUMP *FIN IF IN#(11)=OFF                  WAIT IN#(10)=OFF
                                          DOUT OT#(9) ON           <- xin them phoi
```

Không có biến dùng chung giữa hai tủ, nên không cần lo "task kia chen giữa hai lệnh đọc biến". Nhưng tín hiệu I/O cũng chỉ là **mức** ON / OFF: muốn đếm sự kiện (nhiều mẫu loại) phải bắt tay đủ 4 bước, nếu không tủ kia có thể bỏ sót một lần bật.

### 9.3 Đa nhiệm trong một tủ: PSTART / PWAIT

Trong **cùng một tủ**, `PSTART` chạy một job khác **song song** trên task con. TỦ 1 dùng cách này để Trục A quay và đẩy mẫu trong lúc R1 quay lại băng tải 1:

**Job `LAB_WORKCELL_AUTO` (R1, job chính của TỦ 1):**

```
PSTART JOB:LAB_TRUCA_SUB SUB1    <- khoi dong job cua Truc A + xi lanh
*CYCLE
...                              <- gap mau BT1
MOVJ P002 VJ=100.00              <- tren Truc A
WAIT B010=0                      <- Truc A da ve 0 deg va trong
MOVL P003 V=400.0
DOUT OT#(1) OFF                  <- tha mau len Truc A
MOVL P002 V=400.0                <- rut len, ra khoi Truc A
SET B010 1                       <- bao SUB1: quay + day mau
JUMP *CYCLE
*FIN
SET B010 2                       <- bao SUB1 ket thuc
PWAIT SUB1
END
```

**Job `LAB_TRUCA_SUB` (Trục A, task con SUB1 của TỦ 1):**

```
*CHO
WAIT B010<>0                     <- cho R1 dat mau (1) hoac ket thuc (2)
JUMP *KT IF B010=2
EXTA=90.0 VJ=100.00              <- dua mau toi dau BT2
PULSE OT#(8) T=0.30              <- xi lanh day mau sang BT2
EXTA=0.0 VJ=100.00
SET B010 0                       <- bao R1: Truc A san sang
JUMP *CHO
*KT
END
```

**Quy tắc**

- `PSTART JOB:<TEN> SUB1` chạy job `<TEN>.JBI` trên **task con SUB1** của cùng tủ; job chính chạy tiếp ngay dòng sau. Có thể dùng SUB1 và SUB2. Mô phỏng chỉ hỗ trợ PSTART ở TỦ 1 (job TỦ 2 dùng PSTART → **AL2006**).
- Task con chỉ điều khiển được robot / trục của **tủ mình** (TỦ 1: R1, Trục A). Không thể PSTART một job để điều khiển R2: R2 thuộc TỦ 2.
- Task con có con trỏ, CALL, `UF#`, `SFTON` riêng, nhưng dùng **chung** thanh ghi I / B / R và biến P với job chính của tủ, nên bắt tay bằng biến: một bên `SET B001 1`, bên kia `WAIT B001=1` rồi `SET B001 0`. CHECK không cảnh báo WAIT theo biến thiếu `T=`, vì chờ bắt tay là bình thường.
- Task kia có thể chen vào giữa hai lệnh đọc biến dùng chung. Sắp thứ tự đọc sao cho nếu bị chen thì kết quả chỉ lệch về phía an toàn.
- `PWAIT SUB1`: job chính chờ SUB1 chạy tới END. Job chính tới END cũng tự chờ mọi task con xong rồi mới kết thúc chu kỳ.
- Mỗi trục chỉ do **một** task điều khiển tại một thời điểm. Hai task cùng di chuyển R1 (hoặc Trục A) sẽ báo **AL4004**.
- Task con chỉ chạy ở **PLAY**. Trong TEACH, FWD bỏ qua `PSTART` / `PWAIT`. Ví dụ ngắn: `JOB_MAU/VD10_PSTART_TRUCA`.

Vùng giao thoa Trục A vẫn được kiểm tra giữa hai robot: robot vào vùng khi robot kia đang ở trong sẽ báo **AL4002**. Vì vậy chỉ báo cho tủ kia (`DOUT OT#(9) ON`) **sau khi** robot của mình đã ra khỏi vùng.

## 10. Bảng động học: DH, FK, IK, Jacobi và điểm kỳ dị

Bấm nút **DONG HOC** ở góc trên phải khung 3D (hoặc phím `F3`) để mở bảng động học của robot đang chọn. Bảng cập nhật liên tục khi robot chuyển động. Tọa độ hiển thị theo USER#1 nếu COORD = USER#1, còn lại theo WORLD. Thanh dưới cùng luôn cho biết robot đang xa / gần / ở điểm kỳ dị.

| Tab | Nội dung |
|---|---|
| **DH** | Bảng Denavit–Hartenberg chuẩn của MotoMINI, θ cập nhật theo góc khớp. Chọn A₁ … A₆ để xem từng ma trận. Có dòng kiểm tra FK theo DH trùng với FK của mô phỏng |
| **FK** | Góc khớp q, ma trận T của TCP (4×4), vị trí X Y Z (mm) và hướng Rx Ry Rz (độ) |
| **IK** | Nhập điểm đích (hoặc **LAY TCP HIEN TAI**), bấm **GIAI IK** để có q. Kèm kiểm tra lại FK(q). **DI TOI (MOVJ)** đưa robot tới nghiệm (chế độ TEACH) |
| **JACOBI** | Ma trận J(q) 6×6 tại TCP: [v; ω] = J · q̇. Kèm det(J), w = √det(J·Jᵀ), cond(J) |
| **KY DI** | Chỉ số gần điểm kỳ dị cổ tay, khuỷu, vai; ô xanh / vàng / đỏ = xa / gần / tại điểm kỳ dị |

### 10.1 Bảng DH

Mỗi khâu: Aᵢ = Rz(θᵢ) · Tz(dᵢ) · Tx(aᵢ) · Rx(αᵢ), và T_TCP = T_base · A₁ · A₂ ⋯ A₆ · T_tool.

| i | Khớp | θᵢ | d (mm) | a (mm) | α (độ) |
|---|---|---|---|---|---|
| 1 | S | q₁ | 103 | 20 | −90 |
| 2 | L | q₂ − 90° | 0 | 165 | 0 |
| 3 | U | −q₃ + 180° | 0 | 0 | +90 |
| 4 | R | −q₄ + 180° | 165 | 0 | +90 |
| 5 | B | −q₅ + 90° | 0 | 0 | −90 |
| 6 | T | −q₆ | 40 | 0 | 0 |

T_tool = tịnh tiến 50 mm theo z (đầu hút TOOL#0, đổi ở tab SETUP).

θ lệch so với q vì hai lý do: góc 0 của Yaskawa (theo URDF) khác góc 0 theo quy ước DH, và một số khớp quay ngược chiều trục z_(i−1) của DH (dấu "−").

### 10.2 Điểm kỳ dị

Điểm kỳ dị là tư thế mà det(J) = 0: robot mất một bậc tự do theo không gian Đề-các. Gần đó, muốn TCP đi một đoạn nhỏ thì có khớp phải quay rất nhanh.

| Loại | Khi nào | Chỉ số trong tab KY DI |
|---|---|---|
| **Cổ tay** | Trục R và trục T thẳng hàng: **B = 90°** (theo quy ước góc của mô phỏng, đầu hút cùng hướng cẳng tay) | sin góc giữa 2 trục (cảnh báo khi < 0.26) |
| **Khuỷu** | Cánh tay trên và cánh tay dưới thẳng hàng: **U = 90°** (sát giới hạn khớp) | sin góc giữa 2 đoạn tay (< 0.26) |
| **Vai** | Tâm cổ tay nằm trên trục S | khoảng cách tới trục S (< 40 mm) |

- **MOVL / MOVC** tính IK cho từng điểm trên đường đi. Đi qua gần điểm kỳ dị, một khớp phải quay vượt tốc độ tối đa → alarm **AL3003** (robot thật cũng dừng).
- **MOVJ** nội suy góc khớp, không tính IK dọc đường nên đi qua điểm kỳ dị bình thường. Đổi lại, đường đi của TCP là đường cong.
- Cách tránh: đi xa / đổi tư thế lớn bằng MOVJ; dùng MOVL cho đoạn ngắn sát vật; giữ B xa 90°. Đầu hút thẳng đứng xuống (cách gắp thông thường) có B ≈ q₂ − q₃, thường trong khoảng −40° … +60°, cách xa 90°.

Xem minh họa: job `VD09_KY_DI_MOVL` (báo AL3003) và `VD09_KY_DI_MOVJ` (chạy được), mục 11.

## 11. Job mẫu (thư mục JOB_MAU)

Thư mục `JOB_MAU/` có sẵn các job chạy được ngay cho những trường hợp hay gặp. Mở bằng **LOAD .JBI** ở tab JOB INFORM, rồi **CHECK** → **CON TRO -> 0000** → **FWD** từng bước → **PLAY / 1 CYCLE / START**. Đầu mỗi file có ghi chú giải thích.

| File | Nội dung | Lệnh chính |
|---|---|---|
| `VD01_DI_CHUYEN` | Di chuyển cơ bản, không I/O | MOVJ, MOVL, IMOV |
| `VD02_GAP_DAT` | Gắp mẫu từ BT1 đặt lên Trục A, xử lý lỗi cảm biến và lỗi hút | PULSE, DOUT, WAIT … T=, JUMP … IF, MSG |
| `VD03_VONG_LAP` | Đi 4 góc hình vuông, lặp 3 lần có đếm | SET, INC, *NHAN, JUMP … IF |
| `VD04_MOVC_CUNG_TRON` | Vẽ đường tròn bằng 2 cung | MOVC (2 dòng liền nhau) |
| `VD05_USER_FRAME` | Hình chữ nhật theo hệ USER#1 trên bàn | UF#(1), UF#(0) |
| `VD06_SFTON_DICH_QUY_DAO` | Vẽ 1 hình vuông 3 lần, mỗi lần lệch 50 mm | SFTON, SFTOFF, SETE, ADD R |
| `VD07_CALL_JOB_CON` | Gọi job con `VD07_CHAM_DIEM` ở 3 điểm, rồi về HOME (job có sẵn `LAB_HOME`) | CALL, RET |
| `VD08_TU1_LIEN_DONG` + `VD08_TU2_LIEN_DONG` | R1 (TỦ 1) và R2 (TỦ 2) chạy cùng lúc, bắt tay 4 bước qua dây I/O. Nạp `TU2` trên pendant TỦ 2, START TỦ 2 trước | DOUT OT#(9), WAIT IN#(10) |
| `VD09_KY_DI_MOVL` | MOVL qua gần điểm kỳ dị cổ tay → **AL3003** (cố ý) | MOVL |
| `VD09_KY_DI_MOVJ` | Cùng 2 điểm nhưng dùng MOVJ → chạy bình thường | MOVJ |
| `VD10_PSTART_TRUCA` | Đa nhiệm trong TỦ 1: R1 di chuyển trong lúc task con `VD10_TRUCA_SUB` quay Trục A | PSTART, PWAIT, WAIT B |

- Job con (`VD07_CHAM_DIEM`, `VD10_TRUCA_SUB`) nằm cùng thư mục; chương trình tìm job con trong thư mục của job vừa mở.
- Thử nhánh xử lý lỗi của `VD02`: tab I/O → FORCE IN#1 = OFF, rồi chạy lại.
- Các job này phục vụ tham khảo. `VD02` gần giống lời giải Bài 2 và Bài 4: khi làm bài, hãy tự viết job của mình.

---

# Phần C – Phòng thí nghiệm

## 12. Dây chuyền và tín hiệu I/O

Đường đi của một mẫu trong job mẫu (TỦ 1 `LAB_WORKCELL_AUTO` + TỦ 2 `LAB_R2_AUTO`):

1. **Băng tải 1** đưa phôi tới cảm biến IN#1.
2. **R1** gắp phôi, đặt lên vòng mục tiêu của **Trục A** (góc 0°).
3. Trục A quay 90°, đưa mẫu tới thẳng hàng đầu băng tải 2. **Xi lanh đẩy** (OT#8) đẩy mẫu sang **băng tải 2** (mục 13.1).
4. Băng tải 2 chở mẫu qua **trạm quét mã vạch** (IN#9) tới cuối băng (IN#5). Các mẫu tới sau xếp hàng chờ.
5. **R2** gắp mẫu ở cuối băng tải 2: mẫu tốt xếp vào **khay 6 ô**, mẫu lỗi nhãn bỏ vào **thùng loại**. Khay đầy thì R2 đưa khay vào **máy phân tích**.

Mỗi robot chỉ gắp / đặt **một lần** cho mỗi mẫu. R1, Trục A (kèm xi lanh, task con của TỦ 1) và R2 (TỦ 2) chạy **song song**. Ở OVR 100 %, khoảng 1,3 s ra một mẫu; chu kỳ 3 mẫu khoảng 8,2 s (9,9 s nếu có một mẫu lỗi nhãn).

| Đầu ra | Thiết bị | Tủ | Đầu vào | Cảm biến | Tủ |
|---|---|---|---|---|---|
| OT#1 | Van hút R1 | 1 | IN#1 | Phôi tới cuối băng tải 1 | 1 |
| OT#2 | Van hút R2 | 2 | IN#2 | Hút OK R1 | 1 |
| OT#3 | Băng tải 1 | 1 | IN#3 | Hút OK R2 | 2 |
| OT#4 | Băng tải 2 | 2 | IN#4 | Mẫu nằm trên Trục A | 1 |
| OT#5 | Cấp phôi (xung) | 1 | IN#5 | Phôi tới cuối băng tải 2 | 2 |
| OT#6 | Kích máy phân tích | 2 | IN#6 | Khay lab trống | 2 |
| OT#7 | Đèn / còi báo | mỗi tủ 1 cái | IN#7 | Cửa an toàn đóng | cả 2 |
| OT#8 | Xi lanh đẩy mẫu (Trục A → băng tải 2) | 1 | IN#8 | Máy phân tích sẵn sàng | 2 |
| OT#9 | Liên động A → IN#10 tủ kia | mỗi tủ | IN#9 | Mã vạch OK của mẫu ở cuối băng tải 2 | 2 |
| OT#10 | Liên động B → IN#11 tủ kia | mỗi tủ | IN#10 / IN#11 | = OT#9 / OT#10 của tủ kia | mỗi tủ |

Ở tab I/O:

- Tab I/O hiện I/O nhìn từ **tủ đang cầm pendant**. I/O nối vào tủ kia vẽ mờ, ghi `[TU k]`, không bấm được.
- Bấm vào một **đầu ra** để bật / tắt nó (chỉ trong TEACH).
- Bấm vào một **đầu vào** để **FORCE** (giả lập) tín hiệu, dùng khi muốn thử nhánh xử lý lỗi.
- Các nút **CUA AN TOAN**, **MAY PT**, **MAU KE TIEP**, **XOA KHAY LAB** điều khiển thiết bị trong phòng.

## 13. Xi lanh đẩy, trạm quét mã vạch, khay mẫu và máy phân tích

### 13.1 Xi lanh đẩy mẫu sang băng tải 2 (OT#8)

Khi Trục A ở **90°**, vòng mục tiêu nằm thẳng hàng với băng tải 2 (X = 290, Y = 260 mm). Xi lanh đặt phía sau Trục A, đẩy mẫu theo chiều +X qua tấm chuyển tiếp lên đầu băng tải 2.

| Lệnh / tín hiệu | Ý nghĩa |
|---|---|
| `EXTA=90.0` | Đưa mẫu tới trước đầu xi lanh |
| `PULSE OT#(8) T=0.30` | Xi lanh đẩy ra rồi thu về. Đẩy hết hành trình mất 0,25 s, nên giữ OT#8 ON **≥ 0,25 s** |
| `IN#(4)` | ON = mẫu còn trên Trục A. Sau khi đẩy, IN#4 phải về OFF |
| `EXTA=0.0` | Quay Trục A về phía R1 để nhận mẫu tiếp theo |

Nếu đầu băng tải 2 còn mẫu (băng tải tắt hoặc hàng đợi đầy), xi lanh dừng lại khi vừa chạm mẫu và mẫu vẫn nằm trên Trục A (IN#4 vẫn ON). Job mẫu kiểm tra bằng `JUMP *LOIDAY IF IN#(4)=ON`: bật đèn báo và PAUSE.

R2 vẫn có thể lấy mẫu trực tiếp trên Trục A như trước (job tuần tự `LAB_WORKCELL_SEQ`, Bài 3).

### 13.2 Trạm quét mã vạch và thùng loại

Giữa băng tải 2 có một **cổng quét mã vạch**. Khi mẫu chạy qua cổng, máy quét đọc nhãn của mẫu đó. **IN#9** báo kết quả của **mẫu đang nằm ở cuối băng tải 2** (IN#5 = ON), kể cả khi các mẫu phía sau đã chạy qua cổng quét. Khi cuối băng tải trống (ví dụ R2 vừa nhấc mẫu lên), IN#9 giữ kết quả của lần quét gần nhất.

| Đèn trên cổng | IN#9 | Ý nghĩa | Xử lý |
|---|---|---|---|
| **Xanh** | ON | Đọc nhãn được, mẫu tốt | Xếp vào khay như bình thường |
| **Đỏ** | OFF | Nhãn lỗi (thân phôi có nhãn màu tối) | R2 bỏ mẫu vào **thùng loại** màu đỏ sau băng tải 2 (điểm P016) |

Phôi thứ 5, 10, 15… tự động bị lỗi nhãn. Muốn tập nhánh loại mẫu ngay, bấm **MAU KE TIEP** ở tab I/O để phôi cấp tiếp theo bị lỗi.

Job mẫu đọc kết quả khi mẫu vừa tới cuối băng tải (trước khi gắp) bằng `DIN B002 IN#(9)`, nhấc mẫu lên rồi rẽ nhánh bằng `JUMP *LOAIMAU IF B002=0`. Mẫu loại được đếm ở I001, mẫu tốt ở I000.

### 13.3 Đưa khay mẫu vào máy phân tích

Khay chứa 6 mẫu. Khay có một **tay cầm màu cam**; robot hút vào mặt trên tay cầm để nhấc cả khay, giống như hút phôi.

| Bước | Lệnh / tín hiệu | Ghi chú |
|---|---|---|
| 1. Hút khay tại trạm | `MOVL P013`, `DOUT OT#(2) ON`, chờ `IN#(3)=ON` | Đầu hút phải chạm mặt trên tay cầm: lệch ngang ≤ 5 mm, dọc tay cầm ≤ 40 mm, Z −4 … +5 mm |
| 2. Đặt lên ngăn kéo máy PT | `MOVL P015`, `DOUT OT#(2) OFF` | Khay khớp chỗ khi lệch ≤ 6 mm, xoay ≤ 5°, thả ≤ 8 mm |
| 3. Kích máy | `PULSE OT#(6)` | Ngăn kéo đóng, máy phân tích, IN#8 = OFF |
| 4. Chờ xong | `WAIT IN#(8)=ON T=15.00` | Máy trả khay rỗng ra ngăn kéo |
| 5. Đưa khay rỗng về trạm | Hút lại ở P015, đặt ở P013 | IN#6 (khay trống) = ON |

Job `LAB_R2_AUTO` (TỦ 2) làm sẵn các bước này ở nhãn `*RACKFULL` (điểm P012 … P015), nên chế độ **AUTO** chạy liên tục được. Nếu khay bị đặt lệch hoặc rơi: hút lại tay cầm để chỉnh, hoặc bấm **XOA KHAY LAB** ở tab I/O để đặt khay mới tại trạm.

## 14. Các bài thí nghiệm

**Cách làm mỗi bài** (tab THÍ NGHIỆM):

1. Chọn bài trong danh sách, bấm **BAT DAU BAI**. Phòng thí nghiệm được reset, job khởi đầu (nếu có) được nạp.
2. Đọc yêu cầu trong khung mô tả, làm bài.
3. Bấm **CHAM DIEM**. Bảng kết quả hiện từng tiêu chí đạt / chưa đạt.
4. Bấm **XUAT BAO CAO** để lưu file `.txt` nộp bài. Bấm **KET THUC BAI** khi xong.

Từ Bài 2 trở đi, phải **chạy job ở PLAY** sau khi bắt đầu bài thì mới chấm được.

### Bài 0 – Làm quen

Xem mục 5.

### Bài 1 – Jog và hệ tọa độ USER#1

- **Mục tiêu**: chỉ dùng jog, đưa TCP của R1 tới điểm đích (trục tọa độ màu vàng "DICH" trong khung 3D).
- **Điểm đích** (hệ USER#1): X = 40.0, Y = −60.0, Z = 90.0 mm; đầu hút thẳng đứng (Rx = 180, Ry = 0, Rz = 0 trong USER#1).
- **Gợi ý**: chọn COORD = USER#1 để đọc tọa độ trên LCD; khi còn cách vài mm thì chuyển SPD = INCH.
- **Tiêu chí**: sai số vị trí ≤ 2.0 mm; sai số hướng ≤ 2.0°; không có alarm.

### Bài 2 – Gắp – đặt chính xác

- **Mục tiêu**: lập trình R1 gắp mẫu từ băng tải 1 và đặt đúng vòng mục tiêu trên Trục A.
- **Tọa độ gợi ý**: mẫu ở cuối băng tải 1 tại X = 220, Y = −100 mm, đỉnh nắp ở Z = 49 mm. Vòng mục tiêu (Trục A ở 0°) tại X = 220, Y = 190 mm; thả khi TCP ở Z = 49 mm.
- **Hút được khi**: lệch XY ≤ 6 mm, lệch Z −4 … +5 mm so với đỉnh nắp, đầu hút nghiêng ≤ 15°. Độ lệch lúc hút sẽ mang theo tới điểm đặt.
- **Các bước**: cấp phôi và chờ IN#1 (xem mục 8) → điểm tiếp cận, hạ xuống, bật hút, chờ IN#2 → nâng lên, tới trên vòng mục tiêu, hạ xuống, tắt hút, nâng lên, về Home.
- **Tiêu chí**: chạy tới END không alarm; mẫu nằm trên Trục A; sai số đặt ≤ 5 mm; độ cao thả ≤ 5 mm; job có `WAIT IN#(1)`.

### Bài 3 – Tối ưu thời gian chu kỳ

- **Mục tiêu**: rút ngắn chu kỳ của cặp job tuần tự (3 mẫu: BT1 → Trục A → BT2 → khay) mà vẫn đạt chất lượng. **BAT DAU BAI** nạp `LAB_WORKCELL_SEQ` cho TỦ 1 và `LAB_SEQ_R2` cho TỦ 2: mỗi lần chỉ một mẫu trên dây chuyền, TỦ 1 đặt mẫu lên Trục A rồi bắt tay I/O và chờ TỦ 2 làm xong mẫu đó.
- **Chạy**: pendant TỦ 2 → PLAY → START, rồi pendant TỦ 1 → PLAY → START. Thời gian chu kỳ tính theo job TỦ 1.
- **Điều kiện**: PLAY, 1 CYCLE, OVR = 100 %. Thời gian tính theo **đồng hồ mô phỏng** (bước 20 ms), không phụ thuộc tốc độ máy tính.
- **Gợi ý**: tăng VJ / V hợp lý, hạ thấp điểm tiếp cận, bỏ lệnh chờ thừa, xem đồ thị ở tab DỮ LIỆU để tìm đoạn tốn thời gian. Trong cặp job tuần tự R1 đứng yên khi R2 làm việc: cho TỦ 1 cấp mẫu kế tiếp ngay, dùng băng tải 2 làm hàng đợi, đổi cách bắt tay I/O (mục 9.2), cho Trục A chạy trên task con (mục 9.3).
- **Tiêu chí**: tới END không alarm / va chạm; 3 mẫu vào đúng 3 ô khay (sai số ≤ 5 mm, thả ≤ 5 mm); chu kỳ **≤ 27.2 s** (job mẫu: 32.4 s).

### Bài 4 – Xử lý sự cố cảm biến

- **Tình huống**: cảm biến IN#1 bị hỏng, luôn OFF (đèn I/O ghi "(LOI)"). Job `BAI4_SU_CO` có sẵn sẽ treo ở lệnh WAIT.
- **Mục tiêu**: sửa job để phát hiện lỗi: thêm `T=` cho WAIT, rồi `JUMP *LOI IF IN#(1)=OFF`. Trong `*LOI`: tắt băng tải 1 (OT#3), bật đèn cảnh báo OT#(7), MSG thông báo, rồi kết thúc (END) hoặc PAUSE.
- **Tiêu chí**: không bị treo (dừng bằng END / PAUSE trong ≤ 20 s mô phỏng); robot không bật hút OT#(1); OT#(7) được bật; băng tải 1 đã tắt; không có alarm.

---

# Phần D – Tra cứu

## 15. Mã alarm và cách xử lý

| Mã | Nguyên nhân | Cách sửa |
|---|---|---|
| **AL1001** | Cửa an toàn mở khi PLAY | Đóng cửa ở tab I/O, rồi RESET |
| **AL2001** | Lệnh hoặc điều kiện sai cú pháp | Bấm CHECK, đọc gợi ý "dang dung: …", bấm ? |
| **AL2002** | JUMP tới nhãn không có | Thêm dòng `*NHAN` |
| **AL2003** | Biến vị trí chưa khai báo | Dạy điểm bằng + MOVJ / + MOVL, hoặc khai báo trong `//POS` |
| **AL2004** | Không tìm thấy job con của CALL / PSTART | Kiểm tra tên và file `.JBI` |
| **AL2005** | Chia cho 0 | Kiểm tra thanh ghi |
| **AL2006** | PSTART khi task con đó đang chạy, hoặc PSTART / PWAIT nằm trong job con / job TỦ 2 | Thêm `PWAIT SUBn` trước khi PSTART lại; chỉ dùng PSTART / PWAIT trong job chính của TỦ 1 |
| **AL2007** | Job dùng I/O không nối vào tủ của nó (vd job TỦ 1 bật `OT#(2)` van hút R2) | Trao đổi với tủ kia qua `OT#9/10` → `IN#10/11` (mục 9.2) |
| **AL2008** | Job điều khiển robot / trục của tủ kia (`SETROBOT 2` trong job TỦ 1, `EXTA=` trong job TỦ 2) | Viết job riêng cho tủ đó |
| **AL3001** | Điểm ngoài tầm với của robot | Đưa điểm lại gần robot |
| **AL3002** | Điểm vượt giới hạn mềm của khớp | Dạy lại điểm |
| **AL3003** | MOVL / MOVC đi qua gần điểm kỳ dị: một khớp phải quay vượt tốc độ tối đa | Dùng MOVJ cho đoạn đó, hoặc đổi tư thế / quỹ đạo (xem bảng động học, mục 10) |
| **AL4001** | Va chạm R1 – R2 | Đổi quỹ đạo, cho một robot chờ |
| **AL4002** | Vào vùng giao thoa Trục A khi robot kia đang ở trong | Đợi robot kia rời Trục A (bắt tay bằng biến) |
| **AL4003** | Va chạm môi trường (bàn, băng tải, khay…) | Nâng điểm tiếp cận, đổi quỹ đạo |
| **AL4004** | Hai task của TỦ 1 cùng điều khiển R1 / Trục A | Mỗi trục chỉ do một task di chuyển |
| **AL5001** | CALL lồng nhau quá 8 cấp | Kiểm tra CALL đệ quy |

Giới hạn khớp của MotoMINI (độ): S ±170, L −85 … 90, U −50 … 90, R ±140, B −30 … 210, T ±360.

## 16. Lỗi người mới hay gặp

| Hiện tượng | Nguyên nhân thường gặp |
|---|---|
| Bấm jog nhưng robot không chạy | Đang ở PLAY, SERVO OFF, còn alarm, hoặc bước jog sẽ gây va chạm (đọc dòng trạng thái trên LCD) |
| Không sửa được job | Đang ở PLAY, hoặc robot đang chạy (bấm HOLD trước) |
| START không chạy | Đang ở TEACH (TEACH chỉ dùng FWD), hoặc cửa an toàn mở |
| Job đứng mãi ở một dòng WAIT | Thiếu `T=` và tín hiệu không bao giờ đến. CHECK sẽ cảnh báo |
| `DOUT OT#1 ON` bị báo sai cú pháp | Phải có ngoặc: `DOUT OT#(1) ON` |
| MOVC chạy thẳng chứ không tạo cung | Cần 2 dòng MOVC liền nhau |
| Robot chạy rất chậm khi FWD | SPD đang ở INCH / LOW (cố ý, để chạy thử an toàn) |
| Robot R2 không chạy trong job | Thiếu `SETROBOT 2` (mặc định là R1) |
| Chấm điểm báo "chua chay" | Chưa chạy job ở PLAY sau khi bấm BAT DAU BAI |
| MOVL báo AL3003, MOVJ cùng điểm thì chạy được | Đường thẳng đi qua gần điểm kỳ dị (thường là cổ tay, B ≈ 90°) |

**CHECK** báo hai loại thông báo:

- **LỖI**: job sẽ không chạy được.
- **CẢNH BÁO**: job vẫn chạy nhưng dễ gặp sự cố, ví dụ WAIT thiếu `T=`, lệnh di chuyển thiếu tốc độ, MOVC đứng một mình.

Chi tiết từng thông báo nằm ở tab ALARM / LOG.

## 17. Khác biệt so với Teach Pendant thật

Mô phỏng đã lược bớt một số chi tiết để dễ học. Khi chuyển sang robot thật, cần lưu ý:

- Pendant thật có **công tắc ENABLE 3 vị trí** ở mặt sau. Phải giữ công tắc ở vị trí giữa thì mới jog hay FWD được. Mô phỏng không có công tắc này.
- Trên máy thật, dạy điểm gồm: chọn lệnh (MOVJ …) → chỉnh tốc độ → **INSERT** → **ENTER**. Ở đây các bước này gộp vào nút + MOVJ / + MOVL.
- Điểm dạy trong job thật thường lưu theo **xung encoder**; ở đây lưu theo góc khớp (độ) cho dễ đọc. Trên máy thật, `P000…` là biến vị trí toàn cục.
- MOVC trên máy thật dùng 3 điểm MOVC liên tiếp. Ở đây, điểm đầu của cung là vị trí hiện tại.
- `PL` (độ mượt khi đi qua điểm) được chấp nhận nhưng chưa mô phỏng: robot luôn dừng đúng tại điểm.
- `SETROBOT`, `EXTA=` và `MOVJ X=…` chỉ có trong mô phỏng.
- Mỗi tủ thật có pendant riêng. Ở đây hai pendant dùng chung một khung màn hình, đổi bằng ô **TP TU 1 / TP TU 2**. Dây liên động OT#9/10 → IN#10/11 là giả định của bài lab (phòng thật có thể nối khác).
- Robot thật có quán tính và sai số. Luôn chạy chậm (FWD, OVR thấp) trước khi tăng tốc.

## 18. Thuật ngữ

| Thuật ngữ | Nghĩa |
|---|---|
| **Teach Pendant** | Bảng điều khiển cầm tay để dạy và vận hành robot |
| **Job** | Chương trình robot, lưu thành file `.JBI` |
| **INFORM III** | Ngôn ngữ lập trình robot của Yaskawa |
| **TCP** | Tool Center Point, điểm làm việc ở đầu dụng cụ (đầu hút) |
| **Jog** | Di chuyển robot bằng tay qua các nút trên pendant |
| **Dạy điểm** (teach) | Ghi lại tư thế hiện tại của robot vào job |
| **SERVO ON** | Cấp điện cho động cơ; khi OFF robot không thể chuyển động |
| **E-STOP** | Nút dừng khẩn cấp |
| **Override (OVR)** | Phần trăm tốc độ áp lên toàn bộ job khi PLAY |
| **MOVJ / MOVL / MOVC** | Di chuyển nội suy khớp / đường thẳng / cung tròn |
| **USER frame** (USER#1) | Hệ tọa độ người dùng gắn với bàn làm việc |
| **TOOL frame** | Hệ tọa độ gắn với dụng cụ |
| **Trục A** (EXTA) | Bàn xoay, trục ngoài của robot |
| **Xi lanh đẩy** | Cơ cấu khí nén (OT#8) đẩy mẫu từ Trục A sang băng tải 2 |
| **Hàng đợi** (buffer) | Chỗ chứa tạm giữa hai trạm; ở đây băng tải 2 giữ các mẫu chờ R2, nhờ vậy R1 và R2 ít phải chờ nhau |
| **Task con** (SUB1, SUB2) | Job chạy song song với job chính **trong cùng tủ**, khởi động bằng PSTART |
| **Tủ điều khiển** (YRC1000micro) | Bộ điều khiển của một robot, kèm Teach Pendant riêng. TỦ 1: R1 + Trục A, TỦ 2: R2 |
| **Liên động I/O** (interlock) | Dây nối đầu ra của tủ này vào đầu vào của tủ kia (OT#9/10 → IN#10/11) để hai tủ phối hợp |
| **Alarm** | Lỗi làm robot dừng, cần RESET sau khi sửa |
| **FK / IK** | Động học thuận (góc khớp → vị trí TCP) / động học nghịch (vị trí TCP → góc khớp) |
| **Bảng DH** | Bảng tham số Denavit–Hartenberg (θ, d, a, α) mô tả hình học các khâu |
| **Jacobi** (J) | Ma trận liên hệ tốc độ khớp với vận tốc TCP: [v; ω] = J · q̇ |
| **Điểm kỳ dị** | Tư thế có det(J) = 0; MOVL qua đó gây alarm AL3003 |
| **Chu kỳ** (cycle time) | Thời gian chạy hết một lượt job |
