# Hướng dẫn sử dụng: Lập trình robot Yaskawa MotoMINI trên Teach Pendant mô phỏng

Tài liệu dành cho người **chưa từng dùng robot Yaskawa**.

**Cách đọc tài liệu này**

- **Phần A – Bắt đầu** (mục 1 → 5): đọc lần lượt, khoảng 30 phút. Cuối phần A bạn sẽ tự dạy và chạy được một job.
- **Phần B – Lập trình** (mục 6 → 11): cách soạn job INFORM, bảng lệnh, 2 tủ điều khiển phối hợp qua I/O, bảng động học (DH, FK, IK, Jacobi, điểm kỳ dị), job mẫu.
- **Phần C – Phòng thí nghiệm** (mục 12 → 14): dây chuyền một băng tải chung sản xuất theo lô, tín hiệu I/O, cấp phôi và chia phôi, cổng quét mã vạch, bốn khay mẫu, máy phân tích hai đầu vào, các bài thí nghiệm.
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

- **Bên trái – phòng thí nghiệm 3D**: 2 robot MotoMINI đối diện nhau qua **một băng tải chung** (R1 bên trái, R2 bên phải, cả hai quay lưng về băng tải), bộ cấp phôi và cổng quét mã vạch trên băng tải, 4 khay mẫu (A1 / A2 phía R1, B1 / B2 phía R2), máy phân tích 2 đầu vào ở phía sau, 2 thùng loại.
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
| **1. HỆ THỐNG** | E-STOP, SERVO ON/OFF, khóa **TEACH / PLAY**, START / HOLD, chọn pendant **TP TU 1** (R1) / **TP TU 2** (R2), hệ tọa độ (**COORD**), tốc độ tay (**SPD**), override (**OVR**) |
| **2. LCD** | Thông báo trạng thái và alarm, 6 góc khớp, tọa độ TCP, I/O, thông tin chạy job. Nút **RESET** xóa alarm |
| **3. JOG** | Nút − / + cho từng khớp S L U R B T, nút X− … Rz+ (jog Đề-các), bật hút OT#1, HOME, **BANG TAI** (OT#3), **CHAN T1** (chặn trạm 1, OT#4), **CAP PHOI** (1 phôi); dòng chữ vàng ghi số mẫu và vị trí của 4 khay, số phôi đã cấp trong lô (`LO 12/30`) |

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

> **Hai tủ điều khiển.** Giống phòng thí nghiệm thật, **mỗi robot có một tủ điều khiển YRC1000micro và một Teach Pendant riêng**: **TỦ 1** điều khiển R1 cùng băng tải, chặn trạm 1, bộ cấp phôi và đầu vào 1 máy phân tích; **TỦ 2** điều khiển R2 và đầu vào 2 máy phân tích. Ô **TP TU 1 / TP TU 2** chọn pendant bạn đang cầm. Mỗi tủ có job, chế độ TEACH / PLAY, OVR, chu kỳ và biến I / B / R / P riêng. Hai tủ chỉ nói chuyện với nhau qua dây I/O liên động (mục 9).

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

Mô phỏng phát hiện va chạm giữa 2 robot; va chạm với bàn, băng tải, khay, ngăn kéo máy phân tích, vách kính; và vùng giao thoa trên băng tải giữa hai trạm gắp (nơi cả hai robot cùng với tới). Có thể bật / tắt ở tab SETUP.

**Thói quen tốt** (dùng cả trên robot thật): luôn chạy thử job bằng **FWD** ở SPD thấp trước. Lần PLAY đầu tiên để **OVR 10–25 %**.

## 4. Hệ tọa độ và cách jog

Chọn hệ tọa độ ở ô **COORD**:

| COORD | Nút jog điều khiển | Khi nào dùng |
|---|---|---|
| **JOINT** | Từng khớp S, L, U, R, B, T (= J1 … J6) | Đưa robot về tư thế gần đúng, thoát tư thế khó |
| **WORLD** | TCP đi theo trục X Y Z của phòng; Rx Ry Rz xoay đầu hút quanh TCP | Di chuyển thẳng tới vị trí cần thiết |
| **TOOL** | Theo trục của đầu hút (Z tool là hướng hút) | Tiến / lùi vuông góc với vật |
| **USER#1** | Theo hệ tọa độ gắn với bàn làm việc (cài ở tab SETUP) | Bài 1, các điểm đo trên bàn |

Nhấp nút jog một lần thì robot đi **một bước**. **Nhấn giữ** nút quá 0,35 s thì robot đi liên tục, nhả chuột là dừng. Robot cũng tự dừng khi chạm giới hạn khớp, ngoài tầm với hoặc sắp va chạm. Bước và tốc độ khi giữ đều theo **SPD**:

| SPD | Bước khớp | Bước Đề-các | Giữ nút: khớp | Giữ nút: Đề-các |
|---|---|---|---|---|
| INCH | 0.2° | 0.5 mm | 4°/s | 10 mm/s |
| LOW | 1° | 2 mm | 20°/s | 40 mm/s |
| MED | 3° | 6 mm | 60°/s | 120 mm/s |
| HIGH | 6° | 12 mm | 120°/s | 240 mm/s |

Khi tinh chỉnh vị trí, dùng **INCH** và nhấp từng bước.

**Jog bằng bàn phím**: tick **Jog phim** ở khung JOG, rồi giữ phím:

| Phím | Tác dụng |
|---|---|
| `1` `2` `3` `4` `5` `6` | Trục 1 … 6 theo chiều + (JOINT: J1…J6; hệ khác: X Y Z Rx Ry Rz) |
| `Q` `W` `E` `R` `T` `Y` | Trục 1 … 6 theo chiều − |
| `ESC` | HOLD |
| `F2` | Ẩn / hiện Teach Pendant (luôn dùng được, không cần tick Jog phim) |
| `F3` | Bật / tắt bảng động học (luôn dùng được) |

Nút **HOME** đưa robot đang chọn về tư thế Home `[0 15 25 0 -10 0]`.

## 5. Bài 0: dạy và chạy job đầu tiên

Vào tab **HƯỚNG DẪN**, bấm **BAT DAU BAI 0 (LAM QUEN)**. Hoặc vào tab THÍ NGHIỆM, chọn "BAI 0 - Lam quen", rồi bấm **BAT DAU BAI**. Phòng thí nghiệm được reset và job trống `BAI0_LAM_QUEN` được nạp sẵn.

**Bước 1 – Kiểm tra LCD.** Chế độ TEACH, nút SERVO: ON màu xanh, ROBOT 1, COORD = JOINT, SPD = MED.

**Bước 2 – Jog theo khớp.** Ở khung JOG, bấm − / + của S, L, U vài lần (hoặc nhấn giữ để robot đi liên tục). Robot R1 di chuyển, góc khớp trên LCD thay đổi theo.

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
| PSTART / PWAIT | `PSTART JOB:VD15_CAPPHOI_SUB SUB1` … `PWAIT SUB1` | Chạy job khác **song song trong cùng tủ** / chờ nó xong (mục 9.3) |
| PAUSE | `PAUSE IF IN#(8)=OFF` | Tạm dừng |
| MSG | `MSG "Loi cam bien"` | Hiện thông báo trên LCD |
| `'` | `' Gap mau o tram 1` | Ghi chú |

**Điều kiện** dùng trong WAIT / JUMP IF / PAUSE IF: `IN#(n)=ON|OFF`, `OT#(n)=ON|OFF`, hoặc so sánh thanh ghi như `I001>=5`, `R002<1.5`, `B001=1`.

> Lệnh `SETROBOT` và tọa độ trực tiếp `MOVJ X=…` là lệnh riêng của mô phỏng, không có trên robot thật.

Điều kiện `IN#(10)`, `IN#(11)` đọc dây liên động từ tủ kia; `DOUT OT#(9)`, `OT#(10)` bật dây liên động sang tủ kia (mục 9).

## 8. Ví dụ: gắp mẫu ở trạm 1

Đoạn job dưới đây cho R1 lấy một mẫu ở trạm 1 trên băng tải, có xử lý khi cảm biến không báo:

```
SETROBOT 1
' Chay bang tai, bat chan tram 1, cap 1 phoi, cho phoi dung o tram 1 (toi da 5 s)
DOUT OT#(3) ON
DOUT OT#(4) ON
PULSE OT#(5) T=0.10
WAIT IN#(1)=ON T=5.00
JUMP *LOI IF IN#(1)=OFF
' Diem tiep can (cao hon mau) -> ha thang xuong -> hut
MOVJ P000 VJ=60.00
MOVL P001 V=150.0
DOUT OT#(1) ON
WAIT IN#(2)=ON T=1.00
' Nhac mau len, tat chan va bang tai
MOVL P000 V=250.0
DOUT OT#(4) OFF
DOUT OT#(3) OFF
END
' Xu ly loi: khong co phoi sau 5 s
*LOI
DOUT OT#(3) OFF
DOUT OT#(4) OFF
DOUT OT#(7) ON
MSG "Khong co phoi o tram 1"
END
```

(`P000` = điểm phía trên mẫu, ví dụ `P000=220.0,-120.0,110.0,180.0,0.0,0.0`; `P001` = điểm gắp, cùng X Y, Z = 49 mm; dạy bằng **+ MOVL P** hoặc khai báo trong `//POS`. Không bật chặn OT#4 thì phôi chạy qua trạm 1 tới cuối băng tải, IN#1 không bao giờ ON.)

Ba ý quan trọng:

1. **Điểm tiếp cận**: luôn đi tới một điểm phía trên vật bằng MOVJ, rồi mới hạ thẳng xuống bằng MOVL.
2. **WAIT luôn có `T=`**: nếu không, job sẽ đứng mãi khi tín hiệu không đến.
3. **Sau WAIT có T= nên kiểm tra lại tín hiệu** bằng `JUMP … IF` để biết là chờ thành công hay hết giờ.

## 9. Hai tủ điều khiển phối hợp: dây I/O liên động, PSTART / PWAIT

### 9.1 Mỗi robot một tủ, một pendant

| | TỦ 1 | TỦ 2 |
|---|---|---|
| Điều khiển | R1, băng tải, chặn trạm 1, bộ cấp phôi, đầu vào 1 máy phân tích | R2, đầu vào 2 máy phân tích |
| Job mẫu | `LAB_WORKCELL_AUTO` | `LAB_R2_AUTO` |
| Đầu ra riêng | OT#1, 3, 4, 5, 6 | OT#2, 8 |
| Đầu vào riêng | IN#1, 2, 4 | IN#3, 6 |
| Cả hai tủ cùng đọc | IN#5 (phôi ở trạm 2), IN#7 (cửa an toàn), IN#12 (hết lô) | |
| Mỗi tủ một bộ | OT#7 (đèn / còi), OT#9 / OT#10 (liên động), IN#8 (sẵn sàng đổi khay ở đầu vào máy phân tích **của tủ**), IN#9 (mã vạch của phôi ở trạm gắp **của tủ**), IN#10 / IN#11 (liên động) | |

Mỗi tủ có job, chế độ, OVR, chu kỳ và **biến riêng**: `I000` của TỦ 1 khác `I000` của TỦ 2. Job của một tủ không điều khiển được robot hay I/O của tủ kia (`SETROBOT 2` trong job TỦ 1 → **AL2008**, `DOUT OT#(2)` trong job TỦ 1 → **AL2007**).

**Chạy 2 tủ:**

1. Chọn **TP TU 2** → nạp job của R2 → **PLAY**, **1 CYCLE**, **START**. TỦ 2 chạy nền, giao diện vẫn dùng được.
2. Chọn **TP TU 1** → nạp job của R1 → **PLAY**, **START**.
3. **HOLD** chỉ dừng tủ đang cầm pendant. Alarm, E-STOP, cửa an toàn dừng cả hai tủ.
4. Đổi pendant được cả khi TỦ 1 đang chạy: job TỦ 1 chuyển sang **chạy nền** (như TỦ 2), chạy tiếp từ lệnh đang làm dở — lệnh chuyển động đó đi tiếp từ vị trí hiện tại tới đích. Quay lại **TP TU 1** thì thấy job đang chạy; **HOLD** rồi **START** để chạy tiếp (vẫn nền). Không đổi được khi đang FWD/BWD/jog, ở chu kỳ **STEP**, hoặc khi job TỦ 1 đang có task con **PSTART** — khi đó bấm HOLD trước.

Nút **MAU LAB** nạp job mẫu cho **cả hai tủ**.

### 9.2 Bắt tay qua dây I/O

Hai tủ nối bằng 2 cặp dây: **OT#9 / OT#10 của tủ này nối vào IN#10 / IN#11 của tủ kia**. Ý nghĩa do job tự đặt. Cách an toàn là **bắt tay 4 bước**:

| Bước | Tủ A | Tủ B |
|---|---|---|
| 1 | `DOUT OT#(9) ON` (yêu cầu) | |
| 2 | | thấy `IN#(10)=ON`, làm việc, `DOUT OT#(9) ON` (đã nhận / xong) |
| 3 | thấy `IN#(10)=ON`, `DOUT OT#(9) OFF` | |
| 4 | | thấy `IN#(10)=OFF`, `DOUT OT#(9) OFF` → sẵn sàng lần sau |

Ví dụ ngắn: `JOB_MAU/VD13_TU1_LIEN_DONG` + `VD13_TU2_LIEN_DONG`.

Trong job mẫu:

- **OT#(10) của mỗi tủ = "tủ của tôi đang chạy lô".** TỦ 2 bật `OT#(10)` rồi chờ `IN#(11)` (TỦ 1 bắt đầu lô). TỦ 1 chờ `WAIT IN#(11)=ON T=5.00` lúc đầu (TỦ 2 chưa chạy thì báo lỗi, PAUSE), rồi bật băng tải `OT#(3)`, bộ cấp phôi `OT#(5)` và `OT#(10)`.
- **Hết lô** (`IN#(12)` ON): TỦ 2 về Home, tắt `OT#(10)`. TỦ 1 chờ `IN#(11)` OFF (TỦ 2 xong) rồi mới tắt cấp phôi, băng tải và kết thúc, nên chu kỳ TỦ 1 là thời gian của cả phòng.
- **OT#(9) của TỦ 2 = "R2 sắp / đang đổi khay".** TỦ 2 bật khi vừa gắp mẫu tốt cho ô cuối của khay, tắt khi đổi khay xong. Trong lúc đó TỦ 1 thấy `IN#(10)` ON thì giữ chặn trạm 1, phôi xếp hàng chờ R1 thay vì nằm chờ ở trạm 2.
- Giữa lô hai tủ **không chờ nhau**: mỗi robot có khay, thùng loại và đầu vào máy phân tích riêng. Phôi được chia bằng chặn trạm 1 (mục 12.2).

```
' TU 1 (LAB_WORKCELL_AUTO)                ' TU 2 (LAB_R2_AUTO)
WAIT IN#(11)=ON T=5.00   <- TU 2 chay?    DOUT OT#(10) ON          <- bao TU 1: dang chay
DOUT OT#(3) ON           <- bang tai      WAIT IN#(11)=ON T=30.00  <- cho TU 1 bat lo
DOUT OT#(5) ON           <- cap phoi      *CYCLE
DOUT OT#(10) ON                           JUMP *DOIKHAY IF I002>=I010
*CYCLE                                    *CHOPHOI
JUMP *DOIKHAY IF I002>=I010               JUMP *GAP IF IN#(5)=ON
DOUT OT#(4) ON           <- chan tram 1   JUMP *FIN IF IN#(12)=ON
*CHOPHOI                                  ...
JUMP *GAP IF IN#(1)=ON                    *GAP
JUMP *FIN IF IN#(12)=ON  <- het lo        ...   (mau tot cho o cuoi khay)
...                                       DOUT OT#(9) ON           <- sap doi khay
*GAP                                      ...
...   (hut mau)                           *DOIKHAY
JUMP *GIUCHAN IF IN#(5)=ON                ...
JUMP *GIUCHAN IF IN#(10)=ON               DOUT OT#(9) OFF          <- doi khay xong
DOUT OT#(4) OFF          <- chia cho R2   ...
*GIUCHAN                                  *FIN
...                                       DOUT OT#(10) OFF         <- TU 2 xong lo
*FIN
WAIT IN#(11)=OFF T=60.00 <- cho TU 2 xong
```

Không có biến dùng chung giữa hai tủ, nên không cần lo "task kia chen giữa hai lệnh đọc biến". Tín hiệu I/O chỉ là **mức** ON / OFF. Báo một **trạng thái** kéo dài (đang chạy, đang đổi khay) thì một dây là đủ, như job mẫu. Muốn báo một **sự kiện** chắc chắn tới nơi (yêu cầu → đã làm xong) thì phải bắt tay đủ 4 bước, nếu không tủ kia có thể bỏ sót một lần bật.

### 9.3 Đa nhiệm trong một tủ: PSTART / PWAIT

Trong **cùng một tủ**, `PSTART` chạy một job khác **song song** trên task con. Ví dụ `JOB_MAU/VD15_PSTART_CAPPHOI`: task con lo băng tải, chặn trạm 1 và cấp phôi, còn R1 (job chính) chỉ gắp mẫu. Hai bên bắt tay bằng biến `B010`:

**Job `VD15_PSTART_CAPPHOI` (R1, job chính của TỦ 1):**

```
SET B010 0
PSTART JOB:VD15_CAPPHOI_SUB SUB1   <- khoi dong task con cap phoi
*LAP
MOVJ P000 VJ=60.00                 <- R1 toi tren tram 1 trong luc SUB1 cap phoi
WAIT B010=1 T=10.00                <- SUB1 bao: phoi da toi IN#1
MOVL P001 V=200.0
DOUT OT#(1) ON
WAIT IN#(2)=ON T=1.00
MOVL P000 V=250.0
SET B010 0                         <- bao SUB1: da gap xong, cap phoi tiep
MOVJ P004 VJ=60.00                 <- bo mau vao thung loai 1
DOUT OT#(1) OFF
INC I031
JUMP *LAP IF I031<2
PWAIT SUB1                         <- cho SUB1 chay toi END
END
```

**Job `VD15_CAPPHOI_SUB` (task con SUB1 của TỦ 1, chỉ dùng I/O):**

```
DOUT OT#(4) ON                     <- bat chan tram 1
DOUT OT#(3) ON                     <- chay bang tai
*LAP
PULSE OT#(5) T=0.10                <- cap 1 phoi
WAIT IN#(1)=ON T=8.00
SET B010 1                         <- bao R1: co phoi
WAIT B010=0 T=30.00                <- cho R1 gap xong
INC I030
JUMP *LAP IF I030<2
DOUT OT#(3) OFF
DOUT OT#(4) OFF
END
```

**Quy tắc**

- `PSTART JOB:<TEN> SUB1` chạy job `<TEN>.JBI` trên **task con SUB1** của cùng tủ; job chính chạy tiếp ngay dòng sau. Có thể dùng SUB1 và SUB2. Mô phỏng chỉ hỗ trợ PSTART ở TỦ 1 (job TỦ 2 dùng PSTART → **AL2006**).
- Task con chỉ điều khiển được robot và I/O của **tủ mình** (TỦ 1: R1). Không thể PSTART một job để điều khiển R2: R2 thuộc TỦ 2.
- Task con có con trỏ, CALL, `UF#`, `SFTON` riêng, nhưng dùng **chung** thanh ghi I / B / R và biến P với job chính của tủ, nên bắt tay bằng biến: một bên `SET B001 1`, bên kia `WAIT B001=1` rồi `SET B001 0`. CHECK không cảnh báo WAIT theo biến thiếu `T=`, vì chờ bắt tay là bình thường.
- Task kia có thể chen vào giữa hai lệnh đọc biến dùng chung. Sắp thứ tự đọc sao cho nếu bị chen thì kết quả chỉ lệch về phía an toàn.
- `PWAIT SUB1`: job chính chờ SUB1 chạy tới END. Job chính tới END cũng tự chờ mọi task con xong rồi mới kết thúc chu kỳ.
- Mỗi trục chỉ do **một** task điều khiển tại một thời điểm. Hai task cùng di chuyển R1 sẽ báo **AL4004**.
- Task con chỉ chạy ở **PLAY**. Trong TEACH, FWD bỏ qua `PSTART` / `PWAIT`. Ví dụ: `JOB_MAU/VD15_PSTART_CAPPHOI`.

Vùng giao thoa là khoảng **trên băng tải giữa hai trạm gắp** (X = 220 mm, Y −60 … 60 mm), nơi cả hai robot cùng với tới. Robot vào vùng khi robot kia đang ở trong sẽ báo **AL4002**. Job mẫu không cần vùng này vì mỗi robot chỉ gắp ở trạm của mình (trạm 1 ở Y = −120, trạm 2 ở Y = 120, đều nằm ngoài vùng).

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

Xem minh họa: job `VD07_KY_DI_MOVL` (báo AL3003) và `VD07_KY_DI_MOVJ` (chạy được), mục 11.

## 11. Job mẫu (thư mục JOB_MAU)

Thư mục `JOB_MAU/` là **thư viện job** theo bố trí hiện tại (1 băng tải chung, R1 / R2 đối diện, 4 khay, May PT 2 đầu vào). Các job xếp theo 4 bậc, **từ một robot lẻ lên cả phòng**. Mở bằng **LOAD .JBI** ở tab JOB INFORM, trên **đúng pendant** (job R1 → TP TỦ 1, job R2 → TP TỦ 2), rồi **CHECK** → **CON TRO -> 0000** → **FWD** từng bước → **PLAY / 1 CYCLE / START**. Đầu mỗi file có ghi chú; `JOB_MAU/README.md` mô tả chi tiết.

**Bậc 1 – Một robot, chuyển động (không I/O)**

| File | Tủ | Nội dung | Lệnh chính |
|---|---|---|---|
| `VD01_R1_DI_CHUYEN` | 1 | R1: HOME → trạm 1 → ô 0 khay trạm xếp 1 → HOME | MOVJ, MOVL, IMOV |
| `VD02_R2_DI_CHUYEN` | 2 | Như VD01 cho R2, chỉ dùng TP TỦ 2 (TỦ 1 để TEACH) | SETROBOT 2 |
| `VD03_VONG_LAP` | 1 | Hình vuông, lặp 3 lần có đếm | SET, INC, JUMP … IF |
| `VD04_MOVC_CUNG_TRON` | 1 | Đường tròn bằng 2 cung | MOVC |
| `VD05_USER_FRAME` | 1 | Hình chữ nhật theo USER#1 trên bàn | UF#(1), UF#(0) |
| `VD06_SFTON_LUOI_KHAY` | 1 | Chạm lần lượt mọi ô khay, chỉ dạy ô 0, ô khác tính từ I010/I011/R010/R011 | SFTON, SETE, DIV/MUL |
| `VD07_KY_DI_MOVL` / `_MOVJ` | 1 | MOVL qua gần điểm kỳ dị cổ tay → **AL3003** (cố ý); cùng 2 điểm bằng MOVJ → chạy được | MOVL / MOVJ |

**Bậc 2 – Một robot + cảm biến / thiết bị**

| File | Tủ | Nội dung | Lệnh chính |
|---|---|---|---|
| `VD08_R1_GAP_DAT` | 1 | Cấp 1 phôi, chặn trạm 1, gắp, đọc mã vạch → khay hoặc thùng loại, xử lý lỗi | PULSE, WAIT … T=, DIN, JUMP … IF |
| `VD09_R1_DOI_KHAY` | 1 | Đổi khay với May PT: trạm xếp 1 → đầu vào 1, lấy khay rỗng ở cửa ra 1 | WAIT IN#(8), PULSE OT#(6) |
| `VD10_R2_DOI_KHAY` | 2 | Như VD09 cho R2 (đầu vào 2, OT#8), mang khay sát máy bằng MOVL | WAIT IN#(8), PULSE OT#(8) |

**Bậc 3 – Job con (kỹ năng) và ghép job con**

| File | Nội dung |
|---|---|
| `VD11_CALL_JOB_CON` + `VD11_CHAM_DIEM` | CALL / RET đơn giản, job có sẵn `LAB_HOME` |
| `KN_R1_GAP_TRAM1`, `KN_R1_DAT_KHAY`, `KN_R1_BO_THUNG`, `KN_R1_DOI_KHAY` | Kỹ năng của R1 (TỦ 1) |
| `KN_R2_GAP_TRAM2`, `KN_R2_DAT_KHAY`, `KN_R2_BO_THUNG`, `KN_R2_DOI_KHAY` | Kỹ năng của R2 (TỦ 2) |
| `VD12_R1_TRAM_DON` | R1 **chạy một mình cả lô** chỉ bằng CALL các `KN_R1_*` (TỦ 2 để TEACH) |

**Bậc 4 – Phối hợp**

| File | Nội dung |
|---|---|
| `VD13_TU1_LIEN_DONG` + `VD13_TU2_LIEN_DONG` | Hai tủ bắt tay 4 bước qua dây OT#9 → IN#10 |
| `VD14_TU2_R2_TRAM2` + `VD14_TU1_BANGTAI` | R2 chạy một mình cả lô; TỦ 1 chỉ chạy băng tải (R1 đứng yên) vì băng tải thuộc TỦ 1 |
| `VD15_PSTART_CAPPHOI` + `VD15_CAPPHOI_SUB` | Đa nhiệm trong TỦ 1: task con lo băng tải + cấp phôi, R1 gắp |
| `VD16_TU1_TOAN_PHONG` + `VD14_TU2_R2_TRAM2` | **Cả phòng** ghép từ kỹ năng, cùng chức năng với `LAB_WORKCELL_AUTO`. Job TỦ 2 giữ nguyên như VD14 |

**Quy ước của thư viện kỹ năng** (để ghép job con không giẫm lên nhau):

- Job con dùng chung thanh ghi và biến P với job gọi trong cùng tủ (CALL chưa có tham số), nên truyền dữ liệu qua biến:
  - vào: `B023` = 1 thì R1 chia phôi cho R2 (gắp xong, trạm 2 trống thì hạ chặn);
  - ra: `B020` = 1 đã hút phôi / 0 hết lô; `B021` = kết quả mã vạch (1 tốt, 0 lỗi);
  - trạng thái: `I001` mẫu loại, `I002` ô khay tiếp theo, `I003` mẫu tốt; `I010`/`I011`/`R010`/`R011` (số ô, số cột, bước ô) do chương trình ghi sẵn trước mỗi START (mục 13.3).
- Vùng riêng: job chính dùng `P000`–`P049`, kỹ năng R1 `P100`–`P120`, kỹ năng R2 `P150`–`P170`; biến tạm của kỹ năng `I024`–`I026`, `R024`–`R025`. Dạy lại điểm trong kỹ năng thì mở và lưu chính job kỹ năng đó.
- Nhánh lỗi trong kỹ năng (không có phôi, hút hỏng, May PT chưa sẵn sàng) bật đèn OT#7, hiện MSG rồi **PAUSE**: sửa xong nhấn START để thử lại.
- `CALL JOB:... IF B021=1` gọi có điều kiện, nên job chính rất ngắn: xem `VD12_R1_TRAM_DON`.

**Chạy cặp 2 tủ**: nạp job TỦ 2 trên TP TỦ 2 → PLAY + START (chạy nền), rồi nạp job TỦ 1 trên TP TỦ 1 → PLAY + START.

Số đo tham khảo (OVR 100, lô 30 = 24 tốt + 6 loại): `VD12` (R1 một mình) ~59 s, `VD14` (R2 một mình) ~58 s, `VD16` (cả phòng) ~36 s.

- Job con nằm cùng thư mục với job gọi; chương trình tìm job con trong thư mục của job vừa mở.
- Thử nhánh lỗi của `VD08`: tab I/O → FORCE IN#1 = OFF (hoặc IN#2 = OFF), rồi chạy lại.
- Các job này để tham khảo. `VD08` gần giống lời giải Bài 2 và Bài 4: khi làm bài, hãy tự viết job của mình.

---

# Phần C – Phòng thí nghiệm

## 12. Dây chuyền và tín hiệu I/O

### 12.1 Bố trí

Phòng thí nghiệm sản xuất theo **lô** (mặc định 30 phôi) trên **một băng tải chung**. Job mẫu: TỦ 1 `LAB_WORKCELL_AUTO` + TỦ 2 `LAB_R2_AUTO` (nút **MAU LAB**).

- **Băng tải** chạy dọc +Y tại X = 220 mm, từ Y = −480 tới 160 mm, tốc độ 0,30 m/s. Trên băng tải theo chiều chạy: **bộ cấp phôi** (Y = −450), **cổng quét mã vạch** (Y = −330), **trạm 1** (Y = −120, có chặn bật lên khi OT#4 ON, cảm biến IN#1, R1 gắp), **trạm 2** (Y = 120, cuối băng tải, cảm biến IN#5, R2 gắp).
- **R1** đặt ở gốc WORLD, đế xoay 180° (S = 0 hướng −X). **R2** đặt ở (440, 0) mm, không xoay (S = 0 hướng +X). Cả hai **quay lưng về băng tải**: muốn gắp phôi thì robot quay ra sau lưng.
- Mỗi robot có 3 trạm khay và 1 thùng loại **ở phía của mình**, không robot nào với sang phía kia:

| | Phía R1 (TỦ 1) | Phía R2 (TỦ 2) |
|---|---|---|
| Trạm gắp | trạm 1 (220, −120) | trạm 2 (220, 120) |
| Trạm xếp (khay đang xếp) | trạm xếp 1 (−20, −240), khay A1 | trạm xếp 2 (380, 240), khay B1 |
| Cửa ra máy phân tích (khay rỗng dự phòng) | cửa ra 1 (−170, 100), khay A2 | cửa ra 2 (660, 60), khay B2 |
| Đầu vào máy phân tích (ngăn kéo) | đầu vào 1 (−20, 240) | đầu vào 2 (580, 240) |
| Thùng loại | thùng loại 1 (−170, −130) | thùng loại 2 (600, −180) |

(tọa độ WORLD, mm, là tâm khay / thùng). **Máy phân tích** nằm ở phía sau phòng (Y 310 … 490 mm, X −120 … 680 mm), có 2 đầu vào độc lập.

### 12.2 Đường đi của một phôi, chia phôi

1. TỦ 1 bật băng tải (`DOUT OT#(3) ON`) và giữ bộ cấp phôi (`DOUT OT#(5) ON`): cứ 0,9 s một phôi được thả vào đầu băng tải cho tới đủ lô.
2. Phôi chạy qua **cổng quét mã vạch**: đèn xanh = nhãn tốt, đỏ = nhãn lỗi.
3. **R1 rảnh** → TỦ 1 bật chặn trạm 1 (`OT#(4)`), phôi dừng ở trạm 1 (IN#1), R1 đọc mã vạch (`DIN B002 IN#(9)`) rồi gắp.
4. **Chia phôi**: R1 gắp xong, nếu trạm 2 trống (IN#5 OFF) và R2 không đang đổi khay (IN#10 OFF) thì TỦ 1 hạ chặn, phôi sau chạy qua trạm 1 tới trạm 2 cho R2. Ngược lại giữ chặn, phôi sau xếp hàng chờ R1. Nhờ vậy không robot nào bị dồn phôi (**tự cân tải**).
5. Mẫu tốt vào ô tiếp theo của khay ở **trạm xếp** của robot; mẫu lỗi nhãn vào **thùng loại** của robot.
6. **Khay đầy** (6/6): robot đặt khay lên ngăn kéo **đầu vào** máy phân tích của mình, kích máy, lấy khay rỗng dự phòng ở **cửa ra** đặt vào trạm xếp, xếp tiếp từ ô 1 (mục 13.3).
7. **Hết lô**: đã cấp đủ và không còn phôi trên băng tải → IN#12 ON, hai tủ về Home và kết thúc.

Ở OVR 100 %, job mẫu làm xong lô 30 phôi (24 mẫu tốt + 6 mẫu lỗi nhãn, mỗi robot đổi khay 2 lần) trong khoảng **39,9 s**, tức ~36 mẫu tốt / phút, không alarm.

### 12.3 Bảng I/O

| Đầu ra | Thiết bị | Tủ | Đầu vào | Cảm biến | Tủ |
|---|---|---|---|---|---|
| OT#1 | Van hút R1 | 1 | IN#1 | Phôi ở trạm 1 | 1 |
| OT#2 | Van hút R2 | 2 | IN#2 | Hút OK R1 (mẫu hoặc khay) | 1 |
| OT#3 | Băng tải | 1 | IN#3 | Hút OK R2 (mẫu hoặc khay) | 2 |
| OT#4 | Chặn trạm 1 (bật lên = phôi dừng cho R1) | 1 | IN#4 | Khay ở trạm xếp 1 rỗng | 1 |
| OT#5 | Bộ cấp phôi tự động | 1 | IN#5 | Phôi ở trạm 2 (cuối băng tải) | cả 2 |
| OT#6 | Kích máy phân tích, đầu vào 1 | 1 | IN#6 | Khay ở trạm xếp 2 rỗng | 2 |
| OT#7 | Đèn / còi báo | mỗi tủ 1 cái | IN#7 | Cửa an toàn đóng | cả 2 |
| OT#8 | Kích máy phân tích, đầu vào 2 | 2 | IN#8 | Sẵn sàng đổi khay: đầu vào **của tủ** mở và trống, cửa ra có khay rỗng | mỗi tủ |
| OT#9 | Liên động A → IN#10 tủ kia | mỗi tủ | IN#9 | Mã vạch OK của phôi ở trạm gắp **của tủ** | mỗi tủ |
| OT#10 | Liên động B → IN#11 tủ kia | mỗi tủ | IN#10 / IN#11 | = OT#9 / OT#10 của tủ kia | mỗi tủ |
| | | | IN#12 | Hết lô | cả 2 |

Ở tab I/O:

- Tab I/O hiện I/O nhìn từ **tủ đang cầm pendant**. I/O nối vào tủ kia vẽ mờ, ghi `[TU k]`, không bấm được.
- Bấm vào một **đầu ra** để bật / tắt nó (chỉ trong TEACH).
- Bấm vào một **đầu vào** để **FORCE** (giả lập) tín hiệu, dùng khi muốn thử nhánh xử lý lỗi.
- Các nút **CUA AN TOAN**, **MAY PT**, **MAU KE TIEP**, **XOA 4 KHAY LAB** điều khiển thiết bị trong phòng.

## 13. Cấp phôi, cổng quét mã vạch, khay mẫu và máy phân tích

### 13.1 Cấp phôi theo lô (OT#5, IN#12)

| Lệnh | Ý nghĩa |
|---|---|
| `DOUT OT#(5) ON` (giữ) | Cấp tự động: 1 phôi mỗi 0,9 s cho tới đủ lô (30 phôi) |
| `PULSE OT#(5) T=0.10` | Mỗi sườn lên cấp ngay đúng 1 phôi |
| `WAIT IN#(12)=ON` / `JUMP *FIN IF IN#(12)=ON` | Hết lô: đã cấp đủ lô và không còn phôi trên băng tải |

- Bộ cấp phôi nối vào TỦ 1. Nếu đầu băng tải còn phôi chưa chạy đi, hoặc đã có 10 phôi trên dây chuyền, bộ cấp không thả thêm.
- Băng tải phải chạy (OT#3 ON) thì phôi mới đi. Phôi tới sau xếp hàng sau phôi đang dừng (cách nhau 40 mm).
- Hết lô mà bật lại OT#5 (sườn lên) thì bắt đầu **lô mới**.
- Dòng chữ vàng ở khung JOG ghi số phôi đã cấp của lô (`LO 12/30`). Nút **CAP PHOI** ở khung JOG cấp 1 phôi.

### 13.2 Cổng quét mã vạch và thùng loại

Băng tải có một **cổng quét mã vạch**. Khi phôi chạy qua cổng, máy quét đọc nhãn của phôi đó. **IN#9** của mỗi tủ báo kết quả của **phôi đang dừng ở trạm gắp của tủ đó**: TỦ 1 → phôi ở trạm 1 (IN#1 = ON), TỦ 2 → phôi ở trạm 2 (IN#5 = ON), kể cả khi các phôi phía sau đã chạy qua cổng quét. Khi trạm trống (ví dụ robot vừa nhấc mẫu lên), IN#9 giữ kết quả của lần quét gần nhất.

| Đèn trên cổng | IN#9 | Ý nghĩa | Xử lý |
|---|---|---|---|
| **Xanh** | ON | Đọc nhãn được, mẫu tốt | Xếp vào khay như bình thường |
| **Đỏ** | OFF | Nhãn lỗi (thân phôi có nhãn màu tối) | Bỏ mẫu vào **thùng loại** màu đỏ: R1 → thùng loại 1 (điểm P004), R2 → thùng loại 2 (điểm P015) |

Phôi thứ 5, 10, 15… của lô tự động bị lỗi nhãn. Muốn tập nhánh loại mẫu ngay, bấm **MAU KE TIEP** ở tab I/O để phôi cấp tiếp theo bị lỗi.

Job mẫu đọc kết quả khi phôi vừa dừng ở trạm (trước khi gắp) bằng `DIN B002 IN#(9)`, nhấc mẫu lên rồi rẽ nhánh bằng `JUMP *LOAIMAU IF B002=0`. Mỗi tủ đếm mẫu loại ở I001, mẫu tốt ở I003.

### 13.3 Bốn khay mẫu và máy phân tích

| Khay | Vị trí ban đầu | Vai trò |
|---|---|---|
| **A1** | trạm xếp 1 | R1 đang xếp mẫu; IN#4 = khay ở trạm xếp 1 rỗng |
| **A2** | cửa ra 1 | khay rỗng dự phòng của R1 |
| **B1** | trạm xếp 2 | R2 đang xếp mẫu; IN#6 = khay ở trạm xếp 2 rỗng |
| **B2** | cửa ra 2 | khay rỗng dự phòng của R2 |

Mỗi khay chứa 6 mẫu (2 hàng × 3 cột). Khay có một **tay cầm màu cam**; robot hút vào mặt trên tay cầm để nhấc cả khay, giống như hút phôi.

**Ô khay.** Job chỉ dạy ô 1 rồi tính các ô khác bằng `SFTON`. Trước mỗi START chương trình ghi sẵn cho cả hai tủ: `I010` = số ô (6), `I011` = số cột (3), `R010` / `R011` = bước ô theo X / Y (mm). Ô thứ I002 (đếm từ 0): cột = I002 mod I011, hàng = I002 / I011.

| Trạm xếp | Ô 1 (X, Y mm, WORLD) | R010 / R011 |
|---|---|---|
| Trạm xếp 1 (R1, điểm P003) | −65, −265 | 45 / 50 |
| Trạm xếp 2 (R2, điểm P014) | 425, 265 | −45 / −50 (khay quay 180°) |

Thả mẫu khi TCP ở Z = 30 mm.

**Đổi khay** (job mẫu, nhãn `*DOIKHAY`; điểm của R1 / R2):

| Bước | Lệnh / tín hiệu | Ghi chú |
|---|---|---|
| 1. Chờ máy sẵn sàng | `WAIT IN#(8)=ON T=20.00` | Đầu vào của tủ mở và trống, cửa ra có khay rỗng |
| 2. Hút khay đầy ở trạm xếp | P005 / P006 (R1), P016 / P017 (R2); `DOUT OT#(1)` / `OT#(2) ON`, chờ `IN#(2)` / `IN#(3)` | Đầu hút phải chạm mặt trên tay cầm: lệch ngang ≤ 5 mm, dọc tay cầm ≤ 40 mm, Z −4 … +5 mm |
| 3. Đặt lên ngăn kéo đầu vào | P007 / P008 (R1), P018 / P019 (R2), tắt hút | Khay khớp chỗ khi lệch ≤ 6 mm, xoay ≤ 5°, thả ≤ 8 mm. R2 phải mang khay bằng **MOVL** (MOVJ quanh đế R2 phình về phía máy, khay cắt vào máy → AL4003) |
| 4. Kích máy | `PULSE OT#(6)` (TỦ 1) / `PULSE OT#(8)` (TỦ 2) | Ngăn kéo đóng 1,5 s, phân tích 4 s, mở 1,5 s; khay đã phân tích (rỗng) được đẩy sang cửa ra |
| 5. Lấy khay dự phòng | Hút ở P009 / P010 (R1), P021 / P022 (R2), đặt ở trạm xếp, `SET I002 0` | Robot không phải chờ máy phân tích xong |

Nếu khay bị đặt lệch hoặc rơi: hút lại tay cầm để chỉnh, hoặc bấm **XOA 4 KHAY LAB** ở tab I/O để đặt lại cả 4 khay rỗng ở vị trí ban đầu. Nút **MAY PT** giả lập máy phân tích bận (IN#8 OFF).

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

- **Mục tiêu**: lập trình R1 gắp mẫu ở trạm 1 trên băng tải và đặt đúng vào ô 1 của khay A1 ở trạm xếp 1 (sau lưng R1).
- **Tọa độ gợi ý** (WORLD): chặn trạm 1 (OT#4 ON) giữ mẫu tại X = 220, Y = −120 mm, đỉnh nắp ở Z = 49 mm. Ô 1 khay ở trạm xếp 1 tại X = −65, Y = −265 mm; thả khi TCP ở Z = 30 mm (đỉnh nắp khi mẫu nằm trong ô).
- **Hút được khi**: lệch XY ≤ 6 mm, lệch Z −4 … +5 mm so với đỉnh nắp, đầu hút nghiêng ≤ 15°. Độ lệch lúc hút sẽ mang theo tới điểm đặt.
- **Các bước**: chạy băng tải, bật chặn trạm 1, cấp 1 phôi, chờ IN#1 (xem mục 8) → điểm tiếp cận, hạ xuống, bật hút, chờ IN#2 → nâng lên, tới trên ô 1 của khay, hạ xuống, tắt hút, nâng lên, về Home, tắt băng tải.
- **Tiêu chí**: chạy tới END không alarm; mẫu nằm trong ô khay A1; sai số đặt ≤ 5 mm; độ cao thả ≤ 5 mm; job có `WAIT IN#(1)`.

### Bài 3 – Tối ưu thời gian chu kỳ

- **Mục tiêu**: rút ngắn chu kỳ của cặp job tuần tự mà vẫn đạt chất lượng. **BAT DAU BAI** nạp `LAB_WORKCELL_SEQ` cho TỦ 1 và `LAB_SEQ_R2` cho TỦ 2, và đặt **lô 8 phôi** (phôi thứ 5 lỗi nhãn, còn 7 mẫu tốt). **KET THUC BAI** trả lại cỡ lô cũ.
- **Bản tuần tự**: TỦ 1 cấp **từng phôi** bằng xung `OT#(5)`, phôi lẻ cho R1 (bật chặn trạm 1), phôi chẵn cho R2 (hạ chặn), và chỉ cấp phôi tiếp khi phôi trước đã được gắp xong. Hai robot chạy chậm (VJ = 50, V = 200) và về Home sau mỗi mẫu, nên lúc nào cũng có một robot đứng chờ.
- **Chạy**: pendant TỦ 2 → PLAY → START, rồi pendant TỦ 1 → PLAY → START. Thời gian chu kỳ tính theo job TỦ 1 (TỦ 1 chờ TỦ 2 xong lô).
- **Điều kiện**: PLAY, 1 CYCLE, OVR = 100 %. Thời gian tính theo **đồng hồ mô phỏng** (bước 20 ms), không phụ thuộc tốc độ máy tính.
- **Gợi ý**: tăng VJ / V hợp lý, hạ thấp điểm tiếp cận, bỏ lệnh chờ thừa, xem đồ thị ở tab DỮ LIỆU để tìm đoạn tốn thời gian. Lớn nhất là cho **hai robot làm song song**: giữ bộ cấp phôi `OT#(5) ON` (cấp liên tục), chia phôi bằng chặn trạm 1 như mục 12.2, và đợi sẵn phía trên trạm gắp thay vì về Home sau mỗi mẫu. Tham khảo `LAB_WORKCELL_AUTO` / `LAB_R2_AUTO`.
- **Tiêu chí**: tới END không alarm / va chạm; ≥ 6 mẫu vào đúng ô khay (sai số ≤ 5 mm, thả ≤ 5 mm); chu kỳ **≤ 18.0 s** (bản tuần tự: 32.9 s; cặp job AUTO cùng lô: ~10 s).

### Bài 4 – Xử lý sự cố cảm biến

- **Tình huống**: cảm biến IN#1 (phôi ở trạm 1) bị hỏng, luôn OFF (đèn I/O ghi "(LOI)"). Job `BAI4_SU_CO` có sẵn sẽ treo ở lệnh WAIT.
- **Mục tiêu**: sửa job để phát hiện lỗi: thêm `T=` cho WAIT, rồi `JUMP *LOI IF IN#(1)=OFF`. Trong `*LOI`: tắt băng tải (OT#3), bật đèn cảnh báo OT#(7), MSG thông báo, rồi kết thúc (END) hoặc PAUSE.
- **Tiêu chí**: không bị treo (dừng bằng END / PAUSE trong ≤ 20 s mô phỏng); robot không bật hút OT#(1); OT#(7) được bật; băng tải OT#(3) đã tắt; không có alarm.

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
| **AL2008** | Job điều khiển robot / trục của tủ kia (`SETROBOT 2` trong job TỦ 1, `SETROBOT 1` trong job TỦ 2) | Viết job riêng cho tủ đó |
| **AL3001** | Điểm ngoài tầm với của robot | Đưa điểm lại gần robot |
| **AL3002** | Điểm vượt giới hạn mềm của khớp | Dạy lại điểm |
| **AL3003** | MOVL / MOVC đi qua gần điểm kỳ dị: một khớp phải quay vượt tốc độ tối đa | Dùng MOVJ cho đoạn đó, hoặc đổi tư thế / quỹ đạo (xem bảng động học, mục 10) |
| **AL4001** | Va chạm R1 – R2 | Đổi quỹ đạo, cho một robot chờ |
| **AL4002** | Vào vùng giao thoa trên băng tải giữa hai trạm gắp khi robot kia đang ở trong | Mỗi robot chỉ gắp ở trạm của mình; nếu buộc phải vào vùng thì đợi robot kia ra (báo qua I/O liên động) |
| **AL4003** | Va chạm môi trường (bàn, băng tải, khay…) | Nâng điểm tiếp cận, đổi quỹ đạo |
| **AL4004** | Hai task của TỦ 1 cùng điều khiển R1 | Mỗi trục chỉ do một task di chuyển |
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
| Phôi chạy qua trạm 1, job đứng ở `WAIT IN#(1)` | Chưa bật chặn trạm 1 `DOUT OT#(4) ON` trước khi phôi tới |
| TỦ 2 kết thúc ngay khi START | IN#12 (hết lô) còn ON từ lô trước: START TỦ 1 (bật lại cấp phôi OT#5 mở lô mới) |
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
- `SETROBOT` và `MOVJ X=…` chỉ có trong mô phỏng.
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
| **Lô** (batch) | Một đợt sản xuất gồm số phôi cố định (mặc định 30). Hết lô: IN#12 ON |
| **Bộ cấp phôi** | Thiết bị thả phôi vào đầu băng tải: giữ OT#5 ON thì cấp đều theo nhịp, mỗi sườn lên cấp 1 phôi |
| **Chặn** (stopper) | Chốt bật lên giữa băng tải (OT#4) để giữ phôi đứng lại ở trạm 1 cho R1 |
| **Chia phôi / cân tải** | Quyết định phôi nào cho robot nào sao cho không robot nào bị dồn việc hay đứng chờ |
| **Hàng đợi** (buffer) | Chỗ chứa tạm giữa hai trạm; ở đây các phôi xếp hàng trên băng tải sau chặn, nhờ vậy robot ít phải chờ phôi |
| **Task con** (SUB1, SUB2) | Job chạy song song với job chính **trong cùng tủ**, khởi động bằng PSTART |
| **Tủ điều khiển** (YRC1000micro) | Bộ điều khiển của một robot, kèm Teach Pendant riêng. TỦ 1: R1, TỦ 2: R2 |
| **Liên động I/O** (interlock) | Dây nối đầu ra của tủ này vào đầu vào của tủ kia (OT#9/10 → IN#10/11) để hai tủ phối hợp |
| **Alarm** | Lỗi làm robot dừng, cần RESET sau khi sửa |
| **FK / IK** | Động học thuận (góc khớp → vị trí TCP) / động học nghịch (vị trí TCP → góc khớp) |
| **Bảng DH** | Bảng tham số Denavit–Hartenberg (θ, d, a, α) mô tả hình học các khâu |
| **Jacobi** (J) | Ma trận liên hệ tốc độ khớp với vận tốc TCP: [v; ω] = J · q̇ |
| **Điểm kỳ dị** | Tư thế có det(J) = 0; MOVL qua đó gây alarm AL3003 |
| **Chu kỳ** (cycle time) | Thời gian chạy hết một lượt job |
