# Hướng dẫn nhanh: Lập trình robot Yaskawa MotoMINI trên Teach Pendant mô phỏng

Tài liệu dành cho người **chưa từng dùng robot Yaskawa**. Làm theo thứ tự từ mục 1 đến mục 5, khoảng 30 phút là bạn tự dạy được một job và chạy nó. Các mục còn lại dùng để tra cứu khi cần.

Trong chương trình cũng có tab **HƯỚNG DẪN** với cùng nội dung. Ở tab JOB INFORM, nút **?** mở đúng phần giải thích của lệnh bạn đang gõ.

---

## 1. Chạy chương trình

1. Mở MATLAB (không cần toolbox; đã chạy thử trên R2025a).
2. Chuyển thư mục làm việc tới `btl/`.
3. Gõ lệnh:

   ```matlab
   motomini_teach_pendant
   ```

Cửa sổ có hai nửa: bên trái là **phòng thí nghiệm 3D** với 2 robot MotoMINI (R1 bên trái, R2 bên phải), 2 băng tải, bàn xoay Trục A, khay mẫu và máy phân tích. Bên phải là **Teach Pendant**, bảng điều khiển cầm tay của robot.

Thao tác camera 3D: kéo chuột để xoay, lăn chuột để zoom, double-click để về góc nhìn ISO.

Muốn nhìn robot to hơn: bấm **AN PENDANT >>** (dưới khung 3D) hoặc phím `F2` để ẩn Teach Pendant, khung 3D sẽ chiếm toàn bộ cửa sổ và tự phóng to. Dòng trạng thái của LCD vẫn hiện ngay trên hàng nút. Bấm **<< HIEN PENDANT** hoặc `F2` lần nữa để hiện lại. Job vẫn chạy bình thường khi pendant đang ẩn; `ESC` vẫn là HOLD.

## 2. Teach Pendant gồm những gì

| Khu vực | Dùng để |
|---|---|
| **1. HỆ THỐNG** | E-STOP, SERVO ON/OFF, khóa **TEACH / PLAY**, START / HOLD, chọn robot R1 / R2, hệ tọa độ (COORD), tốc độ tay (SPD), override (OVR) |
| **2. LCD** | Thông báo trạng thái và alarm, 6 góc khớp, tọa độ TCP, I/O, thông tin chạy job. Nút **RESET** xóa alarm |
| **3. JOG** | Nút −/+ cho từng khớp S L U R B T, nút X− … Rz+ (jog Đề-các), bàn xoay EXTA, bật hút OT#1, HOME, băng tải |
| **Các tab** | JOB INFORM (soạn và chạy job), I/O, BIẾN, SETUP, DỮ LIỆU, THÍ NGHIỆM (bài tập có chấm điểm), ALARM / LOG, HƯỚNG DẪN |

> **TCP** (Tool Center Point) là điểm làm việc ở đầu hút của robot. Khi nói "đưa robot tới điểm X" là nói đưa TCP tới đó.

## 3. Hai chế độ và các quy tắc an toàn

| | **TEACH** (dạy) | **PLAY** (chạy tự động) |
|---|---|---|
| Ai điều khiển | Người vận hành | Chương trình (job) |
| Được làm gì | Jog, dạy điểm, sửa job, chạy thử từng lệnh bằng FWD / BWD | Bấm START để chạy job, HOLD để dừng |
| Tốc độ | Theo **SPD** (INCH / LOW / MED / HIGH) | Theo VJ / V trong lệnh, nhân với **OVR** |

- **SERVO OFF** hoặc **E-STOP** thì robot không thể chuyển động. Sau E-STOP: bấm RESET E-STOP, rồi SERVO ON.
- **ALARM** làm robot dừng ngay. Đọc mã lỗi trên LCD (xem mục 9), sửa nguyên nhân rồi bấm **RESET**.
- **Cửa an toàn** (IN#7) mở trong lúc PLAY sẽ gây alarm AL1001. Đóng cửa ở tab I/O.
- Mô phỏng có phát hiện va chạm giữa 2 robot, va chạm với bàn / băng tải / khay / vách kính, và vùng giao thoa quanh Trục A. Gặp va chạm thì jog bị chặn hoặc job báo alarm AL400x.
- **Thói quen tốt** (dùng cả trên robot thật): luôn chạy thử job bằng **FWD** ở SPD thấp trước. Lần PLAY đầu tiên để **OVR 10–25 %**.

## 4. Hệ tọa độ và cách jog

| COORD | Nút jog điều khiển | Khi nào dùng |
|---|---|---|
| **JOINT** | Từng khớp: S, L, U, R, B, T (= J1…J6) | Đưa robot về tư thế gần đúng, thoát tư thế khó |
| **WORLD** | TCP đi theo trục X Y Z của phòng (X đỏ, Y xanh lá, Z xanh dương); Rx Ry Rz xoay đầu hút | Di chuyển thẳng tới vị trí cần thiết |
| **TOOL** | Theo trục của đầu hút (Z tool là hướng hút) | Tiến / lùi vuông góc với vật |
| **USER#1** | Theo hệ tọa độ gắn với bàn làm việc (cài ở tab SETUP) | Bài 1, các điểm đo trên bàn |

Mỗi lần bấm, robot đi một bước theo **SPD**: INCH 0.2° / 0.5 mm, LOW 1° / 2 mm, MED 3° / 6 mm, HIGH 6° / 12 mm. Khi tinh chỉnh vị trí, dùng INCH.

Jog bằng bàn phím: tick **Jog phim** ở khung JOG, rồi giữ phím `1`…`6` để đi chiều +, `Q W E R T Y` để đi chiều −, `7` / `U` để xoay EXTA, `ESC` để HOLD. Phím `F2` ẩn/hiện Teach Pendant (luôn dùng được, không cần tick Jog phim).

## 5. Bài 0: dạy và chạy job đầu tiên (làm theo từng bước)

Vào tab **HƯỚNG DẪN**, bấm **BẮT ĐẦU BÀI 0** (hoặc vào tab THÍ NGHIỆM, chọn "BAI 0 - Lam quen", rồi bấm BẮT ĐẦU BÀI). Phòng thí nghiệm được reset và job trống `BAI0_LAM_QUEN` được nạp sẵn.

1. **Kiểm tra LCD**: chế độ TEACH, nút SERVO: ON màu xanh, ROBOT 1, COORD = JOINT, SPD = MED.
2. **Jog theo khớp**: ở khung JOG, bấm − / + của S, L, U vài lần. Robot R1 di chuyển và góc khớp trên LCD thay đổi theo.
3. **Dạy điểm 1**: vào tab JOB INFORM, bấm **+ MOVJ**. Job xuất hiện dòng `MOVJ C00000 VJ=50.00`. Biến `C00000` lưu lại 6 góc khớp hiện tại.
4. **Dạy điểm 2**: chọn COORD = WORLD, bấm X+ và Z+ vài lần (tổng cộng đi ít nhất 20 mm), rồi bấm **+ MOVL**. Job có thêm dòng `MOVL C00001 V=150.0`.
5. **Kiểm tra và chạy thử**: bấm **CHECK** (phải báo `CHECK OK`). Bấm **CON TRO → 0000**, rồi bấm **FWD** nhiều lần cho tới END. Mỗi lần FWD, robot chạy đúng 1 lệnh rồi dừng.
6. **Chạy tự động**: bấm **PLAY**, chọn CHU KY = **1 CYCLE**, bấm **START**. Robot chạy hết job tới END. Chuyển về TEACH và bấm **CHẤM ĐIỂM** ở tab THÍ NGHIỆM.

Đạt cả 6 tiêu chí là bạn đã đi hết vòng làm việc cơ bản trên robot công nghiệp: **jog → dạy điểm → kiểm tra → chạy thử từng bước → chạy tự động**.

## 6. Một job INFORM trông như thế nào

```
/JOB
//NAME BAI0_LAM_QUEN
//POS
C00000=5.40,28.90,43.70,0.10,-20.80,0.60      <- bien vi tri: 6 goc khop (deg)
C00001=12.00,31.50,40.20,0.10,-18.40,0.60
//INST
NOP                                           <- dong 0000, luon la NOP
MOVJ C00000 VJ=50.00                          <- di chuyen noi suy khop, 50% toc do
MOVL C00001 V=150.0                           <- di thang, 150 mm/s
END                                           <- dong cuoi, luon la END
```

- Danh sách trong tab JOB INFORM chỉ hiện phần lệnh, đánh số từ `0000`. Bật **CHE DO TEXT** để xem và sửa toàn bộ file.
- **Biến C** (`C00000`) lưu 6 góc khớp tính bằng độ. Được tạo khi bấm + MOVJ / + MOVL / + MOVC.
- **Biến P** (`P000`) lưu X, Y, Z (mm) và Rx, Ry, Rz (độ) của TCP. Được tạo khi bấm + MOVL P.
- Lệnh mới luôn được chèn **sau dòng con trỏ**, tức là dòng đang chọn trong danh sách.
- Muốn sửa một điểm đã dạy: đặt con trỏ vào dòng đó, jog robot tới vị trí mới, rồi bấm **MODIFY POS**.
- Muốn chèn lệnh khác: chọn mẫu ở ô "Mau lenh INFORM", sửa tham số trong ô soạn lệnh, rồi bấm **CHEN**. Bấm **?** để xem cú pháp lệnh.

## 7. Bảng lệnh INFORM III thường dùng

| Lệnh | Cú pháp | Ý nghĩa |
|---|---|---|
| MOVJ | `MOVJ C00001 VJ=50.00` | Di chuyển nội suy khớp, nhanh nhất. VJ = % tốc độ khớp tối đa (mặc định 25) |
| MOVL | `MOVL P001 V=150.0` | TCP đi theo đường thẳng. V = mm/s (mặc định 100; trong TEACH bị giới hạn 250) |
| MOVC | `MOVC C00002 V=100.0` rồi ngay sau là `MOVC C00003 V=100.0` | Cung tròn: vị trí hiện tại → điểm giữa → điểm cuối |
| IMOV | `IMOV Z=50.0 V=100.0` | Đi tương đối từ vị trí hiện tại (thêm `TF` để đi theo hệ TOOL) |
| SETROBOT | `SETROBOT 2` | Chọn robot cho các lệnh di chuyển phía sau (không có thì mặc định R1) |
| UF#(1) / UF#(0) | `UF#(1)` | Điểm P / X= … phía sau tính theo USER#1 / WORLD |
| EXTA= | `EXTA=90.0 VJ=50.00` | Xoay bàn xoay Trục A tới góc tuyệt đối |
| DOUT | `DOUT OT#(1) ON` | Bật / tắt đầu ra số |
| PULSE | `PULSE OT#(5) T=0.30` | Bật đầu ra T giây rồi tự tắt |
| WAIT | `WAIT IN#(1)=ON T=5.00` | Chờ tín hiệu, **tối đa T giây** |
| TIMER | `TIMER T=0.50` | Chờ T giây |
| SET / ADD / SUB / MUL / DIV | `ADD I001 1` | Phép toán thanh ghi I (số nguyên), B (byte), R (số thực), từ 000 đến 099 |
| INC / DEC | `INC I000` | Tăng / giảm 1 |
| *NHAN, JUMP | `*VONG` … `JUMP *VONG IF I001<3` | Nhãn và lệnh nhảy (có điều kiện) để tạo vòng lặp, rẽ nhánh |
| CALL / RET | `CALL JOB:LAB_HOME_ALL` | Gọi job con / quay về |
| PSTART / PWAIT | `PSTART JOB:LAB_R2_SUB SUB1` … `PWAIT SUB1` | Chạy job khác **song song** trên task con SUBn / chờ task con chạy xong (xem mục 7a) |
| PAUSE | `PAUSE IF IN#(8)=OFF` | Tạm dừng |
| MSG | `MSG "Loi cam bien"` | Hiện thông báo trên LCD |
| SFTON / SFTOFF | `SFTON P010` … `SFTOFF` | Dịch song song quỹ đạo theo vector X Y Z của biến P |
| DIN, SETE / GETE | `DIN B001 IN#(4)`, `SETE P010(1) 40` | Đọc đầu vào vào biến B; ghi / đọc 1 thành phần của biến P |
| `'` | `' Gap mau tu BT1` | Ghi chú |

**Điều kiện** dùng trong WAIT / IF: `IN#(n)=ON|OFF`, `OT#(n)=ON|OFF`, hoặc so sánh thanh ghi như `I001>=5`, `R002<1.5`, `B001=1`.

### 7a. Cho 2 robot chạy song song: PSTART / PWAIT

Một job chỉ chạy từng dòng một, nên `SETROBOT 1` / `SETROBOT 2` trong cùng job làm hai robot **thay phiên** nhau. Muốn hai robot làm việc cùng lúc, tách công việc của R2 sang một job riêng và khởi động nó bằng `PSTART`:

```
' Job chinh (R1)                       ' Job LAB_R2_SUB (R2, task con SUB1)
SET B001 0                              ///GROUP1 RB2      <- header: robot ban dau R2
PSTART JOB:LAB_R2_SUB SUB1              *CYCLE
SETROBOT 1                              WAIT B001=1        <- cho R1 dat mau
...  gap mau, dat len Truc A            ...  lay mau tren Truc A
MOVJ P000 VJ=60.00   <- ra khoi Truc A  MOVJ P006 VJ=60.00 <- ra khoi Truc A
SET B001 1           <- bao R2          SET B001 0         <- tra Truc A cho R1
...                                     ...
PWAIT SUB1           <- cho R2 xong     END
END
```

- `PSTART JOB:<TEN> SUB1` chạy job `<TEN>.JBI` trên **task con SUB1**; job chính chạy tiếp ngay dòng sau. Có thể dùng SUB1 và SUB2.
- Task con có con trỏ, CALL, `SETROBOT`, `UF#`, `SFTON` riêng. Robot ban đầu lấy từ dòng `///GROUP1 RB1|RB2` trong file job; không có thì SUB1 điều khiển R2.
- Hai task dùng **chung** thanh ghi I / B / R và biến P, nên bắt tay bằng biến: một bên `SET B001 1`, bên kia `WAIT B001=1` rồi `SET B001 0`. CHECK không cảnh báo WAIT theo biến không có `T=`, vì chờ bắt tay là bình thường.
- `PWAIT SUB1`: job chính chờ SUB1 chạy tới END. Job chính tới END cũng tự chờ mọi task con xong rồi mới kết thúc chu kỳ.
- Mỗi robot và Trục A chỉ do **một** task điều khiển tại một thời điểm. Hai task cùng di chuyển một robot sẽ báo **AL4004**.
- Vùng giao thoa Trục A vẫn được kiểm tra: robot vào vùng khi robot kia đang ở trong sẽ báo AL4002. Vì vậy chỉ báo cho robot kia (`SET B001 …`) **sau khi** robot của mình đã ra khỏi vùng.
- Task con chỉ chạy ở **PLAY**. Trong TEACH, FWD bỏ qua `PSTART` / `PWAIT`. Muốn chạy thử job của R2 từng bước, mở riêng job đó (LOAD .JBI) và FWD như job thường.
- Khi đang chạy, dòng màu tím dưới tab JOB INFORM hiện lệnh mà task con đang thực hiện. HOLD dừng cả hai task; START chạy tiếp cả hai.

Job mẫu `LAB_WORKCELL_AUTO` (nút MAU LAB) và `LAB_R2_SUB` làm đúng như trên. Bản tuần tự cũ là `LAB_WORKCELL_SEQ`.

## 8. Tín hiệu I/O của phòng thí nghiệm

| Đầu ra | Thiết bị | Đầu vào | Cảm biến |
|---|---|---|---|
| OT#1 | Van hút R1 | IN#1 | Phôi tới cuối băng tải 1 |
| OT#2 | Van hút R2 | IN#2 | Hút OK R1 |
| OT#3 | Băng tải 1 | IN#3 | Hút OK R2 |
| OT#4 | Băng tải 2 | IN#4 | Mẫu nằm trên Trục A |
| OT#5 | Cấp phôi (xung) | IN#5 | Phôi tới cuối băng tải 2 |
| OT#6 | Kích máy phân tích | IN#6 | Khay lab trống |
| OT#7 | Đèn / còi báo | IN#7 | Cửa an toàn đóng |
| OT#8 | Dự phòng | IN#8 | Máy phân tích sẵn sàng |
| | | IN#9 | Mã vạch OK (trạm quét trên băng tải 2) |

Ở tab I/O, bấm vào một đầu ra để bật / tắt nó (chỉ trong TEACH). Bấm vào một đầu vào để **FORCE** giả lập tín hiệu.

### Trạm quét mã vạch và thùng loại

Giữa băng tải 2 có một **cổng quét mã vạch**. Khi mẫu chạy qua cổng, máy quét đọc nhãn và giữ kết quả ở **IN#9** cho tới khi mẫu tiếp theo chạy qua cổng:

- Đèn trên cổng **xanh**, IN#9 = ON: nhãn đọc được, mẫu tốt, xếp vào khay như bình thường.
- Đèn **đỏ**, IN#9 = OFF: nhãn lỗi (thân phôi có nhãn màu tối). R2 bỏ mẫu vào **thùng loại** màu đỏ phía sau băng tải 2 (điểm P016).

Phôi thứ 5, 10, 15… tự động bị lỗi nhãn. Muốn tập nhánh loại mẫu ngay, bấm nút **MAU KE TIEP** ở tab I/O để phôi cấp tiếp theo bị lỗi. Job mẫu kiểm tra kết quả bằng `JUMP *LOAIMAU IF IN#(9)=OFF` sau khi R2 nhấc mẫu khỏi băng tải, đếm mẫu loại ở I001 và chỉ đếm mẫu tốt ở I000.

### Đưa khay mẫu vào máy phân tích

Khay mẫu có một **tay cầm màu cam**. Robot hút vào mặt trên tay cầm để nhấc cả khay, giống như hút phôi.

| Bước | Lệnh / tín hiệu | Ghi chú |
|---|---|---|
| 1. Hút khay tại trạm | `MOVL P013` rồi `DOUT OT#(2) ON`, chờ `IN#(3)=ON` | Đầu hút chạm mặt trên tay cầm: lệch ngang ≤ 5 mm, dọc tay cầm ≤ 40 mm, Z −4…+5 mm |
| 2. Đặt lên ngăn kéo máy PT | `MOVL P015` rồi `DOUT OT#(2) OFF` | Khay khớp chỗ khi lệch ≤ 6 mm, xoay ≤ 5°, thả ≤ 8 mm |
| 3. Kích máy | `PULSE OT#(6)` | Ngăn kéo đóng, máy phân tích, IN#8 = OFF |
| 4. Chờ xong | `WAIT IN#(8)=ON T=15.00` | Máy trả khay rỗng ra ngăn kéo |
| 5. Đưa khay rỗng về trạm | Hút lại ở P015, đặt ở P013 | IN#6 (khay trống) = ON |

Job `LAB_R2_SUB` (R2, chạy song song cùng job mẫu `LAB_WORKCELL_AUTO`) làm sẵn các bước này ở nhãn `*RACKFULL` (điểm P012…P015), nên chạy **AUTO** liên tục được mà không phải bấm XOA KHAY. Nếu khay bị đặt lệch hoặc rơi, hút lại tay cầm để chỉnh, hoặc bấm **XOA KHAY LAB** ở tab I/O để đặt khay mới tại trạm.

## 9. Mã alarm và cách xử lý

| Mã | Nguyên nhân | Cách sửa |
|---|---|---|
| AL1001 | Cửa an toàn mở khi PLAY | Đóng cửa ở tab I/O, rồi RESET |
| AL2001 | Lệnh hoặc điều kiện sai cú pháp | Bấm CHECK, đọc gợi ý "dang dung: …", bấm ? |
| AL2002 | JUMP tới nhãn không có | Thêm dòng `*NHAN` |
| AL2003 | Biến vị trí chưa khai báo | Dạy điểm bằng + MOVJ / + MOVL, hoặc khai báo trong `//POS` |
| AL2004 | Không tìm thấy job con của CALL | Kiểm tra tên và file `.JBI` |
| AL2005 | Chia cho 0 | Kiểm tra thanh ghi |
| AL3001 | Điểm ngoài tầm với của robot | Đưa điểm lại gần robot |
| AL3002 | Điểm vượt giới hạn mềm của khớp | Dạy lại điểm |
| AL4001 / 4002 / 4003 | Va chạm R1–R2 / vùng giao thoa Trục A / va chạm môi trường | Nâng điểm tiếp cận, đổi quỹ đạo, đợi robot kia rời Trục A |
| AL2006 | PSTART khi task con đó đang chạy, hoặc PSTART / PWAIT nằm trong job con | Thêm `PWAIT SUBn` trước khi PSTART lại; chỉ dùng PSTART / PWAIT trong job chính |
| AL4004 | Hai task cùng điều khiển một robot / Trục A | Mỗi robot chỉ do một job di chuyển; kiểm tra `SETROBOT` trong hai job |
| AL5001 | CALL lồng nhau quá 8 cấp | Kiểm tra CALL đệ quy |

## 10. Lỗi người mới hay gặp

| Hiện tượng | Nguyên nhân thường gặp |
|---|---|
| Bấm jog nhưng robot không chạy | Đang ở PLAY, SERVO OFF, còn alarm, hoặc bước jog sẽ gây va chạm (đọc dòng trạng thái trên LCD) |
| Không sửa được job | Đang ở PLAY, hoặc robot đang chạy (bấm HOLD trước) |
| START không chạy | Đang ở TEACH (TEACH chỉ dùng FWD), hoặc cửa an toàn mở |
| Job đứng mãi ở một dòng WAIT | Thiếu `T=` và tín hiệu không bao giờ đến. CHECK sẽ cảnh báo trường hợp này |
| `DOUT OT#1 ON` bị báo sai cú pháp | Phải có ngoặc: `DOUT OT#(1) ON` |
| MOVC chạy thẳng chứ không tạo cung | Cần 2 dòng MOVC liền nhau |
| Robot chạy rất chậm khi FWD | SPD đang ở INCH / LOW (đây là cố ý, để chạy thử an toàn) |

**CHECK** báo hai loại thông báo:

- **LỖI**: job sẽ không chạy được.
- **CẢNH BÁO**: job vẫn chạy nhưng dễ gặp sự cố, ví dụ WAIT thiếu `T=`, lệnh di chuyển thiếu tốc độ, MOVC đứng một mình.

Chi tiết từng thông báo nằm ở tab ALARM / LOG.

## 11. Các bài thí nghiệm

| Bài | Nội dung | Kỹ năng |
|---|---|---|
| **0 – Làm quen** | Dạy job 2 điểm, chạy thử FWD, chạy PLAY | Vòng làm việc cơ bản |
| **1 – Jog & hệ tọa độ USER#1** | Đưa TCP tới điểm đích với sai số ≤ 2 mm và ≤ 2° | Jog chính xác, đọc tọa độ |
| **2 – Gắp – đặt chính xác** | Gắp mẫu từ băng tải 1, đặt lên vòng mục tiêu trên Trục A | Điểm tiếp cận, MOVJ / MOVL, I/O, WAIT |
| **3 – Tối ưu chu kỳ** | Rút ngắn thời gian chu kỳ của job tuần tự `LAB_WORKCELL_SEQ` mà vẫn đạt chất lượng | Tốc độ, quỹ đạo, cho 2 robot chạy song song bằng PSTART, đọc đồ thị ở tab DỮ LIỆU |
| **4 – Xử lý sự cố cảm biến** | Sửa job để không bị treo khi IN#1 hỏng | WAIT có T=, JUMP … IF, báo lỗi |

Ở mỗi bài: chọn bài, bấm **BẮT ĐẦU BÀI**, đọc yêu cầu, làm bài, rồi bấm **CHẤM ĐIỂM**. Bấm **XUẤT BÁO CÁO** để lấy file kết quả nộp.

## 12. Khác biệt so với Teach Pendant thật

Mô phỏng đã lược bớt một số chi tiết để dễ học. Khi chuyển sang robot thật, cần lưu ý:

- Pendant thật có **công tắc ENABLE 3 vị trí** ở mặt sau. Phải giữ công tắc ở vị trí giữa thì mới jog hay FWD được. Mô phỏng không có công tắc này.
- Trên máy thật, thao tác dạy điểm gồm: chọn lệnh (MOVJ …) → chỉnh tốc độ → **INSERT** → **ENTER**. Ở đây các bước này được gộp vào nút + MOVJ / + MOVL.
- Điểm dạy trong job thật thường lưu theo **xung encoder**, còn ở đây lưu theo góc khớp (độ) cho dễ đọc. Trên máy thật, `P000…` là biến vị trí toàn cục.
- MOVC trên máy thật dùng 3 điểm MOVC liên tiếp. Ở đây, điểm đầu của cung là vị trí hiện tại.
- `PL` (độ mượt khi đi qua điểm) được chấp nhận nhưng chưa được mô phỏng: robot luôn dừng đúng tại điểm.
- Robot thật có quán tính và sai số. Hãy luôn chạy chậm (FWD, OVR thấp) trước khi tăng tốc.
